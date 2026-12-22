# CI and the gates

How CI decides what to run for your PR, what each gate proves, and the one behavior that surprises newcomers most: derived artifacts are yours to commit, and CI fails a PR whose committed stamps are stale.

## One classifier decides what runs

CI's gate selection lives in exactly one script: [`scripts/ci-classify.sh`](../../scripts/ci-classify.sh). The workflow's `changes` job pipes your PR's changed-file list into it; `/preflight` runs the same script with `--local` on your working tree. That is why the local "would CI pass?" answer cannot drift from what CI actually does — and why, when you want to know what your PR will run, you can just ask:

```bash
./scripts/ci-classify.sh --local
```

The script's header documents its outputs, and its case arms (pinned by its own `--selftest`) are the authoritative tier membership — the shapes below are the map, with examples, not the inventory:

- **Docs-only PRs** (`docs/` and nothing else) select exactly one job: `docs-standards` — a light presence/wiring gate over the architecture docs and the site's How-it-works page ([`scripts/docs-standards-check.sh`](../../scripts/docs-standards-check.sh)). No render toolchain spins up. A PR touching only `CLAUDE.md` or `README.md` selects *nothing* — those paths match no classifier case. Either way the always-on jobs (lint, regen, design-docs, site-build, smart-ci) still appear on the PR's checks tab; they just do no heavy work.
- **Design PRs** gate the designs they touch, plus the *blast radius*: derivative descendants (via `./scripts/lineage.sh blast-radius`) and, for a style edit, every design declaring that style in its `style.conf` (a design that includes the pack without declaring it is gated only as a derivative of one that does). Archived designs are dropped unless the PR touched their own files, and a full-catalog run skips them even then.
- **Soft infra** — paths that can't move geometry but must stay honest (most of `scripts/`, `site/`, the non-geometry `tools/` trees the classifier lists, workflow files other than `ci.yml`…) — makes the required contexts *run* but gate an empty design list. That is deliberate: a check reported as "skipped" does not satisfy branch protection (the PR #50 lesson recorded at the top of [`ci.yml`](../../.github/workflows/ci.yml)), so required jobs run as fast formalities instead of skipping.
- **Geo infra** — anything that can move an exported STL or the gate's own scope (`lib/`, `gate.sh`, `lineage.sh`, `ci-classify.sh` itself, `tools/printcheck`, `tools/lineage`, `ci.yml`, `.github/actions/`…) — gates the **entire design catalog**. Expect a slow CI run; that is the point.

The consequence for you: **a new top-level directory must be taught to the classifier**, or PRs touching only it either strand or merge untested, depending on the branch-protection regime — the recipe (and both failure modes) is in [Extending the platform](extending.md#a-new-top-level-directory).

## What the gates prove

Each gate exists because a cheaper signal was proven insufficient. In rough pipeline order:

| Gate | Proves | Where |
|---|---|---|
| `check.sh` (stable + nightly jobs) | every `.scad` evaluates clean, shared-library demos still render, every guard still refuses, every declared fit still assembles, docs match the tree | [`scripts/check.sh`](../../scripts/check.sh) |
| `gate.sh --slice` | each printable part renders, scores through [printcheck](../../tools/printcheck/README.md), survives a real PrusaSlicer test-slice, and every derivative's claimed override actually changed the mesh | [`scripts/gate.sh`](../../scripts/gate.sh) |
| `readme-gate.sh` | every design ships a complete product page (the full requirement list is in the script header) | [`scripts/readme-gate.sh`](../../scripts/readme-gate.sh) |
| `style-check.sh` | style packs are internally consistent and styled designs obey their pack's rules | [`scripts/style-check.sh`](../../scripts/style-check.sh) |
| `site-build` | the site's unit tests pass and the same build Vercel runs resolves every local reference | [`scripts/site.sh`](../../scripts/site.sh) |
| `lint` (always on) | shellcheck, actionlint, and a Python-3.10 syntax parse of every first-party `.py` — the safety net for paths no classifier case selects | [`ci.yml`](../../.github/workflows/ci.yml) |
| `geo-diff` (advisory) | a geometric STL diff of merge-base vs head whenever designs are gated, posted as a sticky comment; job-level `continue-on-error`, so it can never block a merge | [`ci.yml`](../../.github/workflows/ci.yml) |

Everything funnels into **`ci-ok`**, the summary context branch protection is *designed* to require — whether it actually does is a live GitHub setting no in-repo check can verify, and [`scripts/ci-ok-guard.sh`](../../scripts/ci-ok-guard.sh)'s header says exactly that; `ci.yml`'s own CAUTION still names five required job contexts, which is why the "run but gate nothing" formality modes exist and why job `name:` strings must stay stable. `ci-ok`'s `needs:` list is hand-maintained, so a new gating job must be added to it in the same PR that creates the job — the guard (run by `check.sh`) fails on the omission. In `ci-ok`, a *skipped* job counts as passing by design: a skip is the classifier's verdict that the job had nothing to judge.

## You commit derived artifacts; CI checks them

Anything **derived** from a design — preview PNGs, animation GIFs, product shots, assembly views, the README gallery — comes from the generators, never a hand edit, and you commit it yourself: the `regen` job never pushes to a PR branch, fork or not (issue #869). For each design whose stamped inputs your change moves (its own non-prose files, `lib/`, a generator script, `tools/photoshot/` if it ships a `shots.conf`, or anything under `styles/` if it declares a style, every pack and not only its own; the list is in `scripts/regen-stamp.sh`'s header), run the generators its manifests call for, stage the design, refresh its stamp, and commit everything together. Do the same for two kinds of design whose stamp can still match, so CI may not catch them: each derivative of a design you changed or of one that includes a style pack you edited (`./scripts/lineage.sh descendants <name>`: a derivative's stamp does not hash its parent), and each design that includes a pack you edited but has no `style.conf` (`grep -l 'styles/<pack>/' designs/*/*.scad`: its stamp does not hash `styles/`). For every design in all three groups:

```bash
./scripts/render.sh <name> --previews   # previews/cameras.conf
./scripts/animate.sh <name>             # animations.conf
./scripts/product-shot.sh <name>        # shots.conf (needs bpy)
./scripts/assembly.sh <name>            # assembly.conf
./scripts/gallery.sh
git add designs/<name> README.md
./scripts/regen-stamp.sh <name> > designs/<name>/previews/.regen-stamp
git add designs/<name>/previews/.regen-stamp
```

Run this on exactly the tree you will commit. The stamp hashes its inputs as they are on disk (and looks on disk for the `shots.conf`, `style.conf` or `assembly.conf` that adds some of them), and the generators read the disk too, so before you run the generators, stage everything you will push, new files included, then set aside every other change under the stamp and generator roots — unstaged edits, untracked files, **and ignored files** — with `git stash push --keep-index --all -- designs styles lib scripts tools/photoshot` (`-u` alone leaves ignored files on disk, so a locally-ignored `style.conf` would still change your stamp; a repo-wide `--all` without those pathspecs would also stash unrelated ignored trees like `.venv/` or `node_modules/`; a plain `git stash -u` would set the staged work aside too): otherwise your images or your stamp include it and CI's do not.

The `regen` job is the check. For every design your PR touches — blast radius included, and the whole non-archived catalog when `lib/` or a generator script moves — it compares the input fingerprint from [`scripts/regen-stamp.sh`](../../scripts/regen-stamp.sh) with the committed `.regen-stamp` (the full rationale is in [CLAUDE.md](../../CLAUDE.md) and [docs/architecture/ci-platform.md](../architecture/ci-platform.md)):

- A matching stamp skips the design. Re-rendering a Cycles shot costs minutes and its output is not byte-identical across machines, so a current stamp is what stops CI comparing its render with yours. Refresh the stamp only after the generators run — it hashes the design's inputs, never its previews. The one exception is a change to stamp inputs that no stamped generator reads (`catalog.conf`, `ci.parts`, `printcheck.args`, the AI-tier manifests, …): there a stamp refresh alone is right, if the stamp matched before your edit (CLAUDE.md, "What CI generates, and what you write").
- For a design that ships a `previews/cameras.conf`, `animations.conf`, `shots.conf` or `assembly.conf`, a missing or stale stamp fails the PR: CI re-renders the design and writes a fresh stamp, so at least the stamp differs from your commit. The failure lists the files and the generator commands, but not the stamp step: refresh each listed design's stamp after running them, as above. The stamp also hashes all of `lib/` and the preview generators, so a change to either stales every stamp in the non-archived catalog; `tools/photoshot/` stales every design with a `shots.conf`, all of `styles/` every design with a `style.conf` (though CI checks only the designs that declare the edited style and their derivatives, so refresh the other styled designs' stamps in the same PR: a stamp refresh alone when the stamp matched before your edit and the design does not include the edited pack, directly or through a parent; otherwise run its generators first), and `scripts/assembly.sh` every design with an `assembly.conf`.
- The gallery is rebuilt whenever any design is a candidate, and a gallery diff fails the PR the same way.
- CI drafts no product page on a PR; the page is yours to write (`./scripts/product-page.sh <name>` drafts one locally if you have `ANTHROPIC_API_KEY`).

## Smart CI: gates that don't exist yet

On top of the deterministic classifier sits [`tools/ci-gates`](../../tools/ci-gates/README.md): detectors propose checks that would apply to your PR (a shell script with no shellcheck gate, a directory the classifier doesn't cover), and the committed registry [`.github/ci-gates/registry.conf`](../../.github/ci-gates/registry.conf) records each gate's decision and tier. **Advisory** gates run automatically and only warn; **gating** gates stay proposals in a sticky PR comment until a maintainer crosses one with a PR comment — `/ci-gate approve <id>` (also `decline`, `list`). The registry, not any prose summary, is the source of truth for what is currently enforced — gates get crossed over time, so check the file, and treat the sticky comment on your PR as live state.

## Before you push

Run `/preflight` (or its command set by hand — [`.claude/skills/preflight/SKILL.md`](../../.claude/skills/preflight/SKILL.md)). It classifies your working tree exactly as CI will and runs the same checks in fastest-failure-first order. A stale gallery or a missing preview is a real failure, not one CI fixes for you: run the generators above and commit their output. One validated push beats three speculative ones.
