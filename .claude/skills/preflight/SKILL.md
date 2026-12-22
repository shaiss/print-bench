---
name: preflight
description: Answer "would CI pass?" before pushing — run the exact checks CI runs, scoped the same way CI scopes them. Use before any push of design or tooling changes, when asked to preflight, pre-check, or verify a branch is green, or when invoked as /preflight.
---

# Preflight — run CI locally before pushing

Mirror `.github/workflows/ci.yml` on the working tree, so a push never
discovers a failure CI could have told you about locally. The contract:
**what you run here is what CI runs there** — same scripts, same scoping
rules. This is now literal, not aspirational: the scoping decision is one
script, `scripts/ci-classify.sh`, that both this skill and the workflow's
`changes` job run — so they cannot drift. If a *check* (the run list in §2)
ever disagrees with the workflow, the workflow is right; follow it and fix
this skill.

## 0. Match the tree you will push

Do this **before** §1 classification and every §2 check. An unstaged edit
that fixes a staged SCAD error can make `check.sh` pass locally, then
disappear when you stash later — the staged tree fails CI despite a green
preflight. Stage everything you will push (new files included), then set
aside every other change under the stamp and generator input roots —
unstaged edits, untracked files, **and ignored files** — while keeping the
index:

```bash
git add <paths you will push>
git stash push --keep-index --all -- designs styles lib scripts tools/photoshot
```

Those pathspecs are the roots `regen-stamp.sh` and the preview generators
read. `--all` (not `-u`) is required: `-u` leaves ignored files on disk, so
a locally-ignored `designs/<name>/style.conf` still changes the stamp even
though CI never sees it. Keep the pathspecs; a repo-wide
`git stash push --keep-index --all` would also stash unrelated ignored trees
(`.venv/`, `build/`, `node_modules/`, …). A plain `git stash -u` (no
`--keep-index`) would set the staged work aside too.

## 1. Scope — what changed?

Don't reason about scope by hand — **run the classifier CI runs**:

```bash
./scripts/ci-classify.sh --local
```

It computes the same diff this section used to describe (merge-base with the
default branch — which already covers committed, staged and unstaged tracked
work — plus untracked files) and prints CI's decision as `key=value` lines. It is the *same* `scripts/ci-classify.sh`
that ci.yml's `changes` job pipes its diff to on the server — so what it says
here is what CI does there, by construction rather than by a prose copy that
drifts. Read the outputs and run §2 accordingly:

| output | when `true`, run |
|---|---|
| `gate` | the render gate (§2), scoped to `gate_designs` — a space-separated list, `ALL` for the whole catalog, or empty for "run but gate nothing" |
| `scad` | `check.sh` |
| `styles` | `style-check.sh` |
| `docs_standards` | `docs-standards-check.sh` (selftest first, then the gate) |
| `printcheck_tests` | `pytest tools/printcheck/tests` |
| `stylelift_tests` | `pytest tools/stylelift/tests` |
| `lineage_tests` | `pytest tools/lineage/tests` |
| `cogcheck_tests` | `pytest tools/cogcheck/tests` |
| `backlog_burn_tests` | `pytest tools/backlog-burn/tests` |
| `backlog_groomer_tests` | `pytest tools/backlog-groomer/tests` |
| `model_registry_tests` | `pytest tools/model-registry/tests` |
| `reeve_tests` | `pytest tools/reeve/tests` |
| `brief_sources_tests` | `pytest tools/brief-sources/tests` |
| `growth_tests` | `pytest tools/growth/tests` |
| `telemetry_tests` | `pytest tools/telemetry/tests` |
| `ci_gates_tests` | `pytest tools/ci-gates/tests` |
| `growth_tests` | `pytest tools/growth/tests` |
| `andon_tests` | `pytest tools/andon/tests` |
| `concept_preview_tests` | `pytest tools/concept-preview/tests` |
| `agent_memory_tests` | `pytest tools/agent-memory/tests` |
| `provenance_tests` | `pytest tools/provenance` |
| `provenance_read_lens` | `pytest tools/provenance/tests/test_read_lens.py` plus the four scan-root pins ci.yml lists (`test_selftest.py::test_check_sh_runs_the_selftest`, `test_conf.py::test_watched_workflows_exist`, `test_freeze.py::test_reeve_mirrors_the_deferral_reasons`, `test_gitstore.py::test_reeve_mirrors_the_mark_order_slack`) — redundant when `provenance_tests` is true |

The classifier already applies everything this section used to spell out by
hand — the geo/soft-infra split, blast radius (a changed design drags in its
derivatives), the style-conf reverse map, and the archived-design skip — so
`gate_designs` is already the exact set CI would gate. It prints the
changed-file list it classified to stderr if you want to see why it chose a
scope.

Two outputs are *not* in the table. `regen`/`regen_designs` name the designs
CI considers for regeneration: it re-renders the ones whose committed
`previews/.regen-stamp` is missing or stale, reruns the gallery, and fails on
any difference — §3 says what to run for them. And
`readme-gate.sh` is missing on purpose: CI runs it on **every** PR
regardless of scope (the `design-docs` job needs no installs and takes
seconds), so it is always in the §2 run list, never conditional.

## 2. Run (in this order — fastest failure first)

```bash
# lint (CI runs these on every PR; locally, run when scripts/hooks/workflow changed)
shellcheck --severity=warning scripts/*.sh .claude/hooks/*.sh
actionlint .github/workflows/*.yml   # if missing: install pinned, same as ci.yml's lint job

./scripts/readme-gate.sh                             # product pages + committed GIFs + configured product shots (every PR)
./scripts/docs-standards-check.sh --selftest && ./scripts/docs-standards-check.sh   # if docs_standards=true: docs/page wiring (selftest proves the gate still fires)
./scripts/check.sh                                   # if scad=true
./scripts/lineage.sh selftest                        # before any gate run: proves the derivative check still fires
./scripts/gate.sh --slice <gate_designs...>          # if gate=true: pass the gate_designs list; no args when it is ALL; skip entirely when it is empty ("run but gate nothing")
./scripts/style-check.sh                             # if styles=true
python -m pytest tools/printcheck/tests -q           # if printcheck_tests=true
python -m pytest tools/stylelift/tests -q            # if stylelift_tests=true
python -m pytest tools/lineage/tests -q              # if lineage_tests=true
python -m pytest tools/cogcheck/tests -q             # if cogcheck_tests=true
python -m pytest tools/backlog-burn/tests -q         # if backlog_burn_tests=true
python -m pytest tools/backlog-groomer/tests -q      # if backlog_groomer_tests=true
python -m pytest tools/model-registry/tests -q       # if model_registry_tests=true
python -m pytest tools/reeve/tests -q                # if reeve_tests=true
python -m pytest tools/brief-sources/tests -q        # if brief_sources_tests=true
python -m pytest tools/growth/tests -q               # if growth_tests=true
python -m pytest tools/telemetry/tests -q            # if telemetry_tests=true
python -m pytest tools/ci-gates/tests -q             # if ci_gates_tests=true
python -m pytest tools/growth/tests -q               # if growth_tests=true
python -m pytest tools/andon/tests -q                # if andon_tests=true
python -m pytest tools/concept-preview/tests -q      # if concept_preview_tests=true
python -m pytest tools/agent-memory/tests -q         # if agent_memory_tests=true
python -m pytest tools/provenance -q                 # if provenance_tests=true
python -m pytest tools/provenance/tests/test_read_lens.py \
  'tools/provenance/tests/test_selftest.py::test_check_sh_runs_the_selftest' \
  'tools/provenance/tests/test_conf.py::test_watched_workflows_exist' \
  'tools/provenance/tests/test_freeze.py::test_reeve_mirrors_the_deferral_reasons' \
  'tools/provenance/tests/test_gitstore.py::test_reeve_mirrors_the_mark_order_slack' -q   # if provenance_read_lens=true (and provenance_tests is not)
```

The `if <output>=true` conditions above are exactly §1's table — read them off
`./scripts/ci-classify.sh --local`, don't re-derive them from the diff.

The pytest lines presume the suite's package is importable. CI pip-installs each
one before running it; locally the SessionStart hook installs only `printcheck`
and `stylelift`. Of the rest, the suites whose tests bootstrap `src/` into
`sys.path` themselves (`lineage`, `stylelift`, `model-registry`, `ci-gates`,
`backlog-burn`, `cogcheck`, `concept-preview`, `provenance`) collect with no install, while `reeve`, `backlog-groomer`,
`telemetry`, `brief-sources` and `growth` die at collection with
`ModuleNotFoundError` in a fresh session — run `pip install -e 'tools/<t>[test]'`
on those first (the same command CI's job uses).

Missing tools (openscad, prusa-slicer, printcheck, stylelift) mean the SessionStart
hook hasn't run — run `.claude/hooks/session-start.sh` first, don't skip
the gate.

## 3. Derived artifacts — regenerate them before you push

CI's `regen` job never commits to a pull request. It re-renders any design
the PR reaches whose committed `previews/.regen-stamp` is missing or stale, reruns
`gallery.sh`, and fails the job — listing the files — if anything then
differs from what you committed. When `regen=true`, check the stamp of each
design in `regen_designs` that ships a `previews/cameras.conf`,
`animations.conf`, `shots.conf` or `assembly.conf`. When `regen_designs` is
`ALL` that means every non-archived design, which leaves out an archived
design whose own non-prose files the PR edits: check that one too. §0 already
matched the working tree to what you will push (staged index kept; unstaged,
untracked, and ignored inputs under the stamp/generator roots set aside). Keep
it that way here: a new file left untracked is missing from the stamp you
compute but present in CI's, and a change you will not push is in yours but
not in CI's — either way the check could say `fresh` for a design CI finds
stale. For each:

```bash
git add designs/<name>
git status --short   # nothing you will not push in a stamp or generator input
[ "$(./scripts/regen-stamp.sh <name>)" = "$(cat designs/<name>/previews/.regen-stamp)" ] && echo fresh
```

A missing or stale stamp always fails the PR: CI rewrites the stamp, and that
alone is a difference. So run the generators the design's manifests call for
— `./scripts/render.sh <name> --previews`, `./scripts/animate.sh <name>`,
`./scripts/product-shot.sh <name>` (needs `bpy`:
`.claude/hooks/session-start.sh --force --with-bpy`),
`./scripts/assembly.sh <name>` — then `git add designs/<name>`, refresh the
stamp with `./scripts/regen-stamp.sh <name> > designs/<name>/previews/.regen-stamp`,
`git add` the stamp too (the first `git add` ran before it was written),
and commit the artifacts and the stamp together. Never refresh a stamp without
regenerating first: a fresh stamp makes CI skip the design, so it would pass
images that no longer match the source. The one exception is an edit that
touches only inputs the stamp hashes but no stamped generator (`render.sh`,
`animate.sh`, `product-shot.sh`, `assembly.sh`) reads, such as `catalog.conf`,
`ci.parts`, `ci.fitchecks`, `printcheck.args`, `team.conf`,
`product-still.conf`, `lifestyle.conf` or `motion.conf`: there a stamp refresh
alone is correct, provided the stamp matched before your edit (`gallery.sh`
below still reads `catalog.conf`).

The stamp and CI's scope do not line up exactly, so check three cases
yourself (CLAUDE.md, "What CI generates, and what you write"):

- **Derivatives.** A derivative's stamp does not hash its parent, so after
  changing a design, or a style pack the design includes, regenerate and
  restamp every derivative of that design
  (`./scripts/lineage.sh descendants <name>`); a derivative's stamp can
  still read fresh.
- **Style edits.** A styled design's stamp hashes all of `styles/`, but CI
  checks only the designs that declare the edited pack and their
  derivatives. After editing a
  style, refresh the stamps of the designs that declare the others too (a
  stamp refresh alone when the stamp matched before your edit and the design
  does not include the edited pack, directly or through a parent; otherwise
  run its generators first). A design that includes the edited pack but has
  no `style.conf` (`grep -l 'styles/<pack>/' designs/*/*.scad`) hashes no
  `styles/` file, so its stamp can still read fresh: regenerate it
  yourself.
- **Already-stale stamps.** A PR that touches any file of a design whose
  committed stamp is already stale fails, a prose edit included, so compare
  each touched design's stamp before you start (some archived designs are
  stale today).

Then run `./scripts/gallery.sh` and commit the root `README.md` if it
changed; `check.sh`'s "README gallery is stale" is the same failure seen
locally.

After §3 updates images, the gallery, or a stamp, **rerun every §2 check
whose inputs changed** — at least `./scripts/readme-gate.sh` when previews or
README embeds moved, and `./scripts/check.sh` when the root gallery
`README.md` changed — before you trust the §4 verdict.

The product page is yours too: CI's `product-page.sh` drafting step runs only
on a push to the default branch, never on a pull request, so a missing or
thin page fails "Design product pages" until you write it.

None of this has a fork exception: a PR from a fork fails the same way.

## 4. Verdict

Report a one-line verdict first: **"CI would pass"** or **"CI would fail:
<step>"**, then per-part printcheck scores (capture the gate output with
`tee` to a log file and run `python3 scripts/gate-summary.py <log>` for the
same table CI posts). A gate
failure is a stop: fix and re-run preflight before pushing. Never soften a
red result — a failed step with output beats a green summary that lies.
