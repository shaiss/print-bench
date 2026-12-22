# Pull requests

The lifecycle of a PR here — what CI will check on your branch, who reviews what, and where the process differs from an ordinary repo.

## Opening

Open PRs as **drafts**. Branch names are free for humans; the `claude/issue-<N>-*` shape is a claim signal the autonomy selector reads, so don't use it for unrelated work. Before pushing, run `/preflight` (or its command set — see [CI and the gates](ci-and-gates.md)); a red gate is a stop, not a nuance.

## What CI does on your PR

Expect CI to judge your derived artifacts as well as your source, and to comment on the PR:

- **The regen job fails the PR if a touched design's `.regen-stamp` is missing or stale, or the gallery is out of date** — it never pushes to your branch. A change to `lib/`, `render.sh`, `animate.sh`, `product-shot.sh`, `preview-budget.sh` or `regen-stamp.sh` stales every design's stamp, so it reaches the whole non-archived catalog (`scripts/assembly.sh` and `tools/photoshot/` stale only the designs that use them). Commit the generators' output with each design's refreshed `.regen-stamp` ([CI and the gates](ci-and-gates.md) has the commands and the stamp rule); a missing or stale stamp turns `regen` red, and its failure message lists the files and the generator commands, but not the stamp step, so refresh each design's stamp after running them.
- **Sticky comments** accumulate on the PR: the printcheck gate report, smart-CI's gate selection (with any proposed gates a maintainer can cross via `/ci-gate approve <id>`), and — whenever designs are gated — the advisory geometric diff.
- **Everything funnels into `ci-ok`**, the summary context branch protection is designed to require; today `ci.yml`'s own CAUTION still names five required job contexts, so treat every job `name:` string as load-bearing — renaming one can strand PRs, and rewiring a job id breaks `ci-ok`'s `needs:` list, which [`scripts/ci-ok-guard.sh`](../../scripts/ci-ok-guard.sh) catches in `check.sh`. Job selection per change class is the classifier's business ([CI and the gates](ci-and-gates.md)).

## Mentions on PR threads

Agent display names can collide with real GitHub logins. **Never `@`-mention** an agent name on a PR or issue when that happens — GitHub will subscribe the unrelated human, and there is no API to unsubscribe them for you. Deny-list starts with **`wright`** (case-insensitive): use `toolwright`, `/wright`, "platform SA burn-down", or "eng prioritizer" instead, and keep eng SA routing off the public thread. See [docs/agent-forge.md](../agent-forge.md#github-mention-hygiene-agent-display-names) and issue #822.

## Reviews

- **Design PRs** get the reviewer personas automatically ([docs/reviewer-personas.md](../reviewer-personas.md)): Jane (printability experience) and Drik (fitness-for-purpose) post tagged findings, and the design's PM triages every tagged finding — act-now, queue, or decline with a cited reason. The reviewers are feedback; the PM is the gate; CI holds the numbers. `/design-coach` can drive the rounds.
- **Autonomy PRs** (`claude/*` heads) get one advisory Oracle review from the vendor that didn't ship the change — see [The autonomy loop](autonomy.md).
- **Platform PRs** are reviewed by humans against the charter ([PM.md](../../PM.md)) and the conventions ([Conventions](conventions.md)). The likeliest review asks: where is the negative control, which check enforces this, and which authoritative doc did you update instead of duplicating.

A PR that needs a human call an agent can't make gets parked with `needs-decision`; a maintainer answers with `/decide yes|no <id>` ([docs/decision-gate.md](../decision-gate.md)), and the label flip is what unblocks the work.

## PRs from forks

Three things invert on a fork, all for the same reason — CI cannot push to your branch and repo variables/secrets don't follow the fork:

1. **`/ci-gate approve` can't commit to your branch** — the reply tells you to edit `.github/ci-gates/registry.conf` in the PR yourself.
2. **The sticky comments are not posted** (fork PR tokens are read-only) — the printcheck report, smart-CI selection and geo-diff results are still in each job's log and summary, just not on the thread.
3. **No scheduled routine can arm itself** on your fork; the arming variables are deliberately uninherited.

The `regen` job is the same on a fork as on any PR: you run the generators and commit their output yourself.

## Merging

Merge when `ci-ok` is green and review is done. If your change added a gating CI job, the guard already forced you to wire it into `ci-ok`'s `needs:` — but remember the honest limitation recorded in [`scripts/ci-ok-guard.sh`](../../scripts/ci-ok-guard.sh): no in-repo check can prove branch protection actually requires `ci-ok`; that is a repository setting a maintainer owns.
