---
name: ship-issue
description: Pick ONE open issue and ship the draft PR that closes it — scope contract frozen on the issue before any code is read, diff audited against it in both directions, CI mirrored locally. Use when asked to work/close/ship an issue, to burn down the issue backlog, to turn an issue into a PR, or when invoked as /ship-issue [issue-number].
---

# Ship Issue — one issue in, one PR out

You take **exactly one** open issue and land a draft PR that closes it. The
whole point is the boundary: the PR does what the issue asked, all of it, and
nothing else. Everything below exists to make that claim checkable by someone
who reads only the issue and the diff.

This skill runs the same attended (a human invoked it) or unattended (a
workflow did). Section 7 says what changes when nobody is watching.

## 0. Claim exactly one issue

1. **A named issue is the only candidate.** If the invoker named one it is
   that issue or nothing: if it fails any check below, stop and report *that
   issue*. Never fall through to a different one — shipping a PR for an issue
   nobody asked about is the worst thing this skill can do, and it looks like
   success. Only an unnamed invocation selects per §1.
2. **Baseline** — clean worktree (`git status --porcelain` empty, untracked
   included) on a branch freshly based on the current default branch. The
   contract's timestamp only proves it predates the diff if there was no diff
   when you posted it.
3. **Lock check** — an issue is taken if any of these hold:
   - **an active claim marker.** The marker is a state, not a flag: read the
     *latest authentic* `🚢 SHIP-LOCK` comment and act on that one.
     Authentic means the body carries `<!-- design-run-ship-lock:v1 -->`
     and the author login is `github-actions[bot]` (settle) or `shaiss`
     (attended/PAT) — attended runs post as `shaiss` or not at all; never
     `cursor[bot]` (shared Cursor App). A bare `🚢 SHIP-LOCK` first line
     is never enough, nor is marker + `cursor[bot]` / `claude[bot]`. An
     authentic `🚢 SHIP-LOCK` is active, and the issue is taken.
     `🚢 SHIP-LOCK WITHDRAWN` is released, and blocks nothing.
     An active claim more than a few hours old with **no**
     `claude/issue-<N>-*` branch carrying unmerged work and **no** open PR
     closing the issue is *stale* — a run that died between posting its lock
     and pushing a branch must not freeze the issue forever. Take a stale
     claim over, naming the one you superseded in your own.
   - **an open PR closes it.** Don't grep for `Closes #N`: GitHub honours
     nine keywords — `close`/`closes`/`closed`, `fix`/`fixes`/`fixed`,
     `resolve`/`resolves`/`resolved` — case-insensitively, each optionally
     followed by `:`. Read the issue's linked-PR metadata instead, so
     `Resolved: #38` doesn't read as unclaimed.
   - **a remote branch `claude/issue-<N>-*` carrying unmerged work** — at
     least one commit the default branch lacks (`git rev-list --count
     origin/<default>..origin/<branch>` > 0, or the compare API's
     `ahead_by`). A matching branch with **zero** commits ahead is an orphan,
     not a claim: every commit on it is already on the default branch (a PR
     closed with head == base, the work landed through another commit), so it
     blocks nothing — base your work on the default branch as usual. When you
     cannot tell (the count fails), treat the branch as a claim. The burn's
     selector (`tools/backlog-burn`) and its lock cleanup
     (`scripts/routine-lock-cleanup.sh`) read the same rule.
4. Claim it by posting the §2 contract as a comment led by `🚢 SHIP-LOCK`,
   including the authenticity marker `<!-- design-run-ship-lock:v1 -->` in
   the body (readers require marker + trusted author — a bare first line is
   never enough). One per issue, ever. The comment's timestamp is the proof
   the contract predates the diff — that is the whole anti-retrofit
   mechanism, so post it **before** you read a line of implementation code.
5. **Re-read after claiming.** Check-then-post is not atomic: two runs can
   both pass step 3 and both post. So re-read the comments afterwards, and if
   another *active* claim predates yours, withdraw and stop — last writer
   yields. Withdraw by **editing your comment so its first line reads
   `🚢 SHIP-LOCK WITHDRAWN`**; never delete it, since the timestamps are the
   record of who claimed what and when. Withdrawing by any other wording
   leaves a comment that still matches the marker, and the issue stays locked
   by a run that walked away. (GitHub offers no atomic claim for an issue. If
   this ever needs to be airtight, push a claim ref first: creating a remote
   branch fails when it already exists, which a comment cannot.)
6. **Release on a terminal stop.** If this run stops for any reason *before*
   a `claude/issue-<N>-*` branch with unmerged work or an open closing PR
   exists — a §1 decline, a parked decision (§8), any stop — **withdraw your
   claim** the same way (edit the first line to `🚢 SHIP-LOCK WITHDRAWN`).
   A run that claimed then walked away must not leave the issue frozen until
   it ages into a stale takeover; the branch/PR is what carries the claim
   forward once real work exists.

If the issue is taken, say so and stop. Never work two.

## 1. Select — is this closeable by one PR?

Rank the free candidates by shippability, not by age:

**Take it** when the issue states a defect or a bounded change, and you can
name the finished state from the issue text alone. Best signals: a
reproduction, a measured number, an explicit deliverable list, "decisions
locked", or an owner comment picking between named options.

**Decline it** — comment saying why, don't half-do it:
- **`design request` label, or any new `designs/<name>/`.** A design is a
  co-design session with a human reacting to previews (`/new-design`, then
  the CLAUDE.md loop). This skill cannot approve a shape on the user's
  behalf. Say that and leave it.
- **Open question inside the scope.** If the issue offers options and nobody
  picked one, and the choice changes what ships, ask on the issue and stop.
  (#37-style issues that *recommend* an option — "A is the better fix" — are
  decided; take the recommendation and record it in the contract.)
- **Bigger than one reviewable PR.** Multiple independent deliverables that
  could merge separately → propose the split as a comment listing the
  sub-issues you'd file, apply the `declined-too-big` label (create it with
  `gh label create` if missing) so the chunker routine
  (`.github/workflows/chunker.yml` → `/chunk-issue`) can turn it into those
  sub-issues, and stop.

An issue nobody can close in one PR is a triage result, not a failure.
Reporting it is the deliverable.

## 2. Freeze the scope contract — before reading code

Written from the **issue thread only** — the body plus its comments. An
owner comment picking an option is part of the spec, not outside it (§1
treats it as the decision that makes an issue takeable); quote it in the
contract so the reader knows which text you built from. What must stay out
is the *implementation*: read it first and you start writing criteria that
describe the fix you already have in mind instead of the outcome the issue
asked for.

```markdown
🚢 SHIP-LOCK — shipping this as one PR.

<!-- design-run-ship-lock:v1 -->

**Chosen approach:** <the option the issue picked, or the only one on offer>

**Acceptance criteria** (done = every box checked, verified not asserted)
- [ ] AC1 — <outcome, with the number the issue names>
- [ ] AC2 — …
  (mine the issue's own "the deliverable includes" list — those are ACs,
  not extras; that list is the author telling you where the blast radius ends)

**Touches:** <path globs — every file this PR may change>
**Explicitly not in scope:** <adjacent things a reader might expect; say
where each goes instead — usually "follow-up issue">
```

Every AC must be checkable by a command or a measurement, not by reading the
diff and agreeing with it. "`flank_add` derivation corrected" is not an AC;
"exported flank facet normals measure |nz| = 0.707 ± 0.005" is.

## 3. Build

Branch: the session's designated branch if the harness assigned one,
otherwise `claude/issue-<N>-<slug>` off the current default branch. Commit in
steps that map to ACs; message body ends with `Refs #<N>`.

Follow the repo's conventions from CLAUDE.md — they are not optional extras
you can defer to a follow-up: parametric variables with units, `$fn`
declared, first-party lib change ⇒ its `lib/<name>-demo.scad` exercises the
change, docs-drift assertions in `scripts/docs-check.sh` stay true.

## 4. Blast radius is not scope creep — but adjacent defects are

Know the difference, because getting it backwards is how this skill fails in
both directions:

- **Consequence of the fix ⇒ in scope, ship it.** A `lib/` geometry change
  moves every design that includes it. Find them rather than guessing — grep
  for the `use`/`include` of the file you changed (for a `styles/` token
  change, `grep -l 'styles/<pack>/' designs/*/*.scad`, whether or not a
  `style.conf` names the pack) and add each match's derivatives
  (`./scripts/lineage.sh descendants <name>`) — and update what those
  designs assert in **prose**, which no generator can redo for you:
  - the design's NOTES.md derivation, which is now arithmetic about a shape
    that changed
  - any number the product page quotes — a clearance, a footprint, a fit

  The images are yours too. CI's `regen` job never commits to a pull
  request: it re-renders every design in the blast radius whose
  `previews/.regen-stamp` is missing or stale (an archived one only when
  the PR edits its own files, and not even then when the PR also changes
  `lib/`, a generator script, `tools/photoshot/` or anything else that makes
  CI check the whole non-archived catalog instead, so regenerate such a
  design yourself) and fails the PR. The stamp
  hashes all of `lib/` and the generator scripts `render.sh`, `animate.sh`,
  `product-shot.sh`, `preview-budget.sh` and `regen-stamp.sh`, so a change
  to any of them stales the stamp of every non-archived design that ships a
  preview manifest, not only the ones that include the file you changed.
  `tools/photoshot/` stales every design with a `shots.conf`,
  `scripts/assembly.sh` every design with an `assembly.conf`, and anything
  under `styles/` every design with a `style.conf`. CI checks only the
  designs that declare the edited pack and their derivatives, so refresh
  the other styled
  designs' stamps yourself (a stamp refresh alone for each whose stamp
  matched before your edit and that does not include the edited pack,
  directly or through a parent). Designs that include the edited pack but
  have no `style.conf`, and derivatives of a design you changed or of one
  that includes the pack, can keep matching stamps (a stamp hashes no
  parent, and `styles/` only with a `style.conf`), so CI may skip them
  although their geometry moved. For every affected design, these included,
  except the styled ones that need only a stamp refresh, run the
  generators its manifests call for (`./scripts/render.sh <name> --previews`,
  `./scripts/animate.sh <name>`, `./scripts/product-shot.sh <name>`,
  `./scripts/assembly.sh <name>`), then `./scripts/gallery.sh`; `git add`
  the results and any new `lib/` file (the stamp hashes tracked files
  only, as they are on disk), refresh each stamp with
  `./scripts/regen-stamp.sh <name> > designs/<name>/previews/.regen-stamp`,
  `git add` the stamps too, and commit images and stamps together (see
  `/preflight` §3). Cameras stay
  **frozen** either way: a manifest entry is never reframed to make a diff
  look better — add a new line instead.

  Stale prose still ships a repo that contradicts itself, and the product
  page is the one a stranger sees first.
- **Defect you noticed on the way ⇒ out of scope, file it.** Open a new
  issue with the reproduction you already have, link it from the PR, move
  on. This is the single most common creep: the fix is done, the file is
  open, and the adjacent wart is *right there*.
- **Refactor, rename, tidy ⇒ out of scope.** Always. Even one line.
- **Contract wrong?** Amend it on the issue thread as a new comment saying
  what changed and why. Amending in the open is legitimate; silently drifting
  is not. But sort the amendment first, because the two kinds are not alike:
  - **Non-material** — the deliverable is unchanged and you are correcting
    how it gets verified: a measurement the issue got wrong, an evidence
    command that cannot work, a criterion that restates rather than tests.
    Post it and keep going.
  - **Material** — it changes an outcome, an option, or a deliverable. That
    is rewriting the request. Post the reason and **stop for a decision**,
    unattended always and attended unless the invoker is there to answer.
    An AC turning out to be impossible is exactly when a skill is most
    tempted to redefine the goal to something it can hit.

## 5. Verify — two independent passes

**Pass A — would CI pass?** Run `/preflight`. It owns the check set and the
scoping rules; do not maintain a competing list here. A red result is a stop.

**Pass B — scope audit.** Both directions, over every path this branch
touches — `git diff --name-only $(git merge-base origin/<default-branch>
HEAD)` for tracked files **plus `git status --porcelain`** for untracked
ones. The diff alone cannot see a file that was never added, which is
precisely the shape a stray script or a leftover build artifact takes:

| direction | question | failure mode it catches |
|---|---|---|
| diff → contract | does every changed file match a `Touches` glob and serve a named AC? | creep, drive-by edits, stray build artifacts |
| contract → diff | does every AC have a diff hunk **and** evidence it holds? | under-delivery, ACs quietly dropped |

Evidence means a re-derivation, not a restatement. Issue #37's third
consequence is the cautionary tale: the demo echoed the algebraic identity
that *defines* the constant and printed "should equal 0.3" while the built
geometry measured 0.2794. **Measure the exported artifact** — facet-normal
histograms, printcheck output, render logs — never the formula you just
typed. If an AC's evidence can only be produced by hand today, add the check
to the lib demo so the next session gets it for free.

Anything unmapped: revert it, or file it, before the PR exists.

## 6. Ship

Draft PR, base = default branch, title stating the outcome (not "fix #37").
Body:

1. `Closes #<N>` on its own line.
2. The frozen contract with boxes now checked, **linking the claim comment**
   so a reader can see it predates the diff.
3. The scope-audit table from Pass B — file → AC, and AC → evidence with the
   actual numbers.
4. Preflight verdict, and anything deliberately left out with its follow-up
   issue link.

Then `subscribe_pr_activity` and drive it to green per the PR-ownership
rules — a PR you opened is yours until it merges or closes.

## 7. Unattended mode (a workflow invoked this)

Same skill, three tightenings — nobody is there to catch a wrong guess:

- **Never guess past an ambiguity.** Attended, a judgement call is a
  question. Unattended, if the fork is a binary yes/no a human can settle,
  raise it through the HITL gate (§8) — a `🚦 DECISION NEEDED` that is
  machine-resumable — and stop; otherwise it is a
  `🚢 DECLINED — needs a decision` comment naming what's unresolved, and a
  clean stop. A stopped run costs nothing; a confidently wrong PR costs a
  review.
- **Hard stop conditions:** preflight red after one honest fix attempt; the
  diff outgrowing `Touches` in a way that isn't §4 blast radius; the issue
  turning out to need a human's taste (any shape, any look, any "is this
  what you meant"). Stop and comment — never push a PR you'd have to
  apologise for.
- **The issue thread is the only log.** Assume nobody reads the run output.
  Claim, amendments, declines, and the final verdict all land as comments,
  each one readable cold.

### Shipping in the scheduled burn — leave a branch, a fresh runner delivers it

When the invoker is `backlog-burn.yml`, §6's "Draft PR … then
`subscribe_pr_activity`" is not yours to do. The agent job runs with
`github.token` and cannot push; a PAT could have steered more than the
issue it was handed, so it holds none (issue #863, the #859/#861
pattern). Issue #1022 also denies Bash `gh issue comment`, `gh issue
edit` (including `--add-label`/`--remove-label`), `gh label …`, and
non-GET `gh api`/`curl` writes to issue comments/labels — including
`gh api …/issues/… -f …` with no method (gh's implicit POST) and every
other body-flag form — do **not** attempt those verbs. Absolute-path /
`gh -R` / env-prefixed spellings and `.claude/skills/chunk-issue/chunk-helper.sh`
are denied too, so §8's `ensure-label` / comment path is unavailable here:
a taste fork or missing contract becomes a `🚢 DEFERRED` stop (trusted
intents transport is the #862 follow-up), not a helper write. Issues reads
that need params use the query string (`?per_page=100`), not `-f`. The
workflow concurrency group, the lock artifact, and a `claude/issue-<N>-*`
branch claim carry the claim, and `backlog-burn-ship-check.sh` posts an
explicit `🚢 DEFERRED` stop when the walk ends with no branch. The agent job's next step writes a git
bundle of the commits on `claude/issue-<N>-*`; a separate deliver
workflow, running no agent code, checks out the commit the job started
from, verifies that bundle, and only then pushes the branch and opens
the draft PR. Nothing in the bundle is executed. The success comment is
posted only after both of these are true:

- `git ls-remote` returns the tip of your local `claude/issue-<N>-*` branch
- an open **draft** pull request in this repository, whose `headRefOid` is
  that tip, has a body that closes `#<N>`

Before you end the turn:

1. Check out `claude/issue-<N>-<slug>` (create it from the default branch
   if you have not already — `git checkout -b` / `git switch -c` are
   allowed; local only). Any other name, including the default branch,
   is not pushed.
2. Commit the work. The delivery step commits the dirty files you left
   behind too — but only outside the protected prefixes. Both backlog-burn
   and design-run refuse `.github/**`, `.claude/**`, `scripts/**` and
   `tools/**` (issue #869); backlog-burn may still deliver `docs/`,
   `designs/`, `lib/`, `people/` and other non-protected paths, while
   design-run stays designs-only. A non-draft PR already open on the
   branch is a hard stop (`auto-arm.yml` arms auto-merge on non-draft
   `claude/*` PRs). A tree with no commit ahead of the job's start SHA and
   no dirty files is not delivered.
3. Do not `git push` and do not `gh pr create`. This job's token cannot
   push, those two commands are denied, and a pull request opened here
   would not trigger CI. The delivery step pushes the branch and opens the
   draft. Its body is `Closes #<N>` plus a pointer at the branch, so the
   frozen contract, the claim-comment link, the §5 audit table with
   measured numbers, and the `/preflight` verdict belong on the issue
   thread, where a reviewer can read them.
4. Stop. Do not post the success comment. The delivery step posts
   `🚢 backlog-burn delivered — branch and draft PR verified` with the
   branch tip and the PR URL, and only after the two checks above pass. A
   failed push posts nothing that reads as success. A `🚢 DECLINED`,
   `🚦 DECISION NEEDED`, or `🚢 DEFERRED` comment from this run is a hard
   stop: the delivery step does not bundle that work, does not push it,
   and does not post success.

**Hard terminal rule (issue #962):** ending the turn is not itself an
outcome. Before you stop you MUST have either (a) HEAD on
`claude/issue-<N>-*` with the commits to deliver, or (b) posted an
explicit first-line stop (`🚢 DECLINED` / `🚦 DECISION NEEDED` /
`🚢 DEFERRED`). Finishing on `main` (or any other branch) with no stop
is a failed ship. claude-code-action's `subtype: success` only means
the model ended without an API error; it does not mean the burn
delivered. The burn's post-agent check (`backlog-burn-ship-check.sh`)
maps a subtype=success walk that left no branch and no stop to an
explicit `🚢 DEFERRED` (permission-denial or no-ship-outcome) so settle
sees declined — never the opaque "neither delivered nor declined"
failure. Prefer posting the stop yourself; the check is the backstop.

**Permission denial → `🚢 DEFERRED` (issue #962):** if any tool call is
denied by the permission backstop (for example `WebFetch`, or any other
tool not on the allow list), do **not** keep walking and do **not** end
quietly on `main`. Immediately post a stop whose first line is
`🚢 DEFERRED — permission denial: <tool-name>` (tool name only — never
inputs, args, URLs, or command text), withdraw any claim you posted
(§0.6), and stop. Never ask to widen the allow list mid-run — that
needs a separate security clearance.

Do not call `subscribe_pr_activity`. You do not open the draft PR in step 3.
The delivery workflow opens it, and that PR does not exist yet when your
turn ends.

## 8. Decisions that need a human (the HITL decision gate)

Some forks are not yours to take: a taste call, a requirement the issue states
two ways, an option where the choice changes what ships. Section 7's
`🚢 DECLINED — needs a decision` is the human-readable form of that stop; the
repo's HITL gate (`docs/decision-gate.md`, issue #161) gives its **binary** form
a single findable place and an authoritative answer, so a parked decision is
*machine-resumable* instead of a dead-end comment. Use it whenever the fork is a
yes/no a human can settle; for anything with more than two live answers the gate
is wrong — decline and ask, don't enumerate.

**Raise** — at the fork, before anything else:

1. Pick a stable **kebab-case id** unique on this thread
   (`[a-z0-9][a-z0-9-]*`, e.g. `tol-default-loosen`). The id is the key the
   resuming run looks up — make it descriptive.
2. **Ensure + add the `needs-decision` label** with the `ensure-label` idiom
   (enumerate with `gh api --paginate repos/<repo>/labels`, create only if
   absent — **not** `gh label list`, which caps at 30 and would fall through to
   a 422), then add it to the issue. The shared helper does the ensure in one
   step:
   ```bash
   .claude/skills/chunk-issue/chunk-helper.sh ensure-label needs-decision
   gh issue edit <N> --add-label needs-decision
   ```
   The label is unspoofable (write access to set) and is what the backlog-burn
   selector keys its durable pause on.
3. Post a **`🚦 DECISION NEEDED — \`<id>\``** comment with **exactly two**
   options — the yes and the no — each saying what ships if chosen, enough
   context to answer without scrolling, and the resolve line:
   ```markdown
   🚦 DECISION NEEDED — `tol-default-loosen`

   **Question:** <the fork, phrased as a yes/no>

   **yes** → <what ships if yes>
   **no**  → <what ships if no>

   **Context:** <one or two lines — what the gates say, why this is a human call>

   Resolve with `/decide yes tol-default-loosen` or `/decide no tol-default-loosen`.
   ```
4. **Halt cleanly.** A parked decision is a terminal stop with no branch or
   PR, so withdraw the SHIP-LOCK per §0.6 — the `needs-decision` label is the
   durable pause now, not the lock. Then stop. Do not push a half-resolved PR.

**Consume** — a later run that reclaims this issue resumes by reading the
verdict, not by re-asking:

1. Scan the thread for `🚦 DECISION NEEDED` comments; collect the ids.
2. For the id you are resuming at, read its verdict. The
   `decision-approved` / `decision-rejected` **label** is the authoritative,
   unforgeable verdict (`decide.yml` sets it); the **ledger**
   (`.github/decisions/ledger.conf` — one row per id:
   `<id> | approved|rejected | #<issue> | <login> | <iso8601>`) is how you look
   up a *specific* id, because the label is per-thread and reflects only the
   latest. Read the row:
   ```bash
   grep "^<id> |" .github/decisions/ledger.conf
   ```
   If label and ledger disagree, the **label wins** — flag it and take that
   branch.
3. **Take the chosen branch** and proceed. `rejected` is not a failure: it picks
   the "no" branch (often "leave it as-is" or "file as backlog"), a real outcome
   the run continues from.
