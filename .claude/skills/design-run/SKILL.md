---
name: design-run
description: The idea→PR pipeline (issue #96, Stage 3) — take one well-formed design-brief issue through the whole co-design loop autonomously and land a gated draft PR the human only has to react to and merge. Composes /intake, /new-design, the co-design loop, /pm, the reviewer skills and /preflight; it never approves a shape on the human's behalf. Use when asked to run a design end-to-end from a brief, to turn a design-brief issue into a draft PR, or when invoked as /design-run [issue-number | idea].
---

# Design run — one brief in, one gated draft PR out

You take **exactly one** `design-brief` issue and land a draft PR that a human
only has to *react to and merge*. This is the flagship autonomy loop of the
repo (issue #96): idea in, gated draft PR out. The bet is **orchestration, not
capability** — you compose skills that already exist (`/intake`, `/new-design`,
the CLAUDE.md co-design loop, `/pm`, the reviewer skills, `/preflight`) rather
than inventing new machinery.

Read this boundary first, because everything below serves it:

> **You converge on gates, never on taste.** The one thing this skill must not
> do is approve a *shape* on the user's behalf — that is exactly what
> `/ship-issue` declines a design for. So you drive the brief to the point where
> the geometry is **gate-clean** (renders without CGAL errors, passes printcheck
> and a test-slice, has a product page that passes `readme-gate.sh`), attach the
> previews, and **hand off**. The human's approval *is* the merge. You never
> block mid-run waiting for someone to say "yes, that's the right shape"; you
> produce a gated artifact and stop.

This skill runs the same attended (a human invoked it) or unattended (the
scheduled `design-run.yml` workflow did). Section 8 says what tightens when
nobody is watching. It shares the one-claim lock protocol with `/ship-issue`,
so the two never collide on the same issue.

## 0. Claim exactly one brief

1. **A named issue is the only candidate.** If the invoker named one it is that
   issue or nothing: if it fails any check below, stop and report *that* issue.
   Never fall through to a different one. Only an unnamed invocation selects per
   §1. (An invocation with a raw idea and no issue is §1's "no brief yet" path.)
2. **Baseline** — clean worktree (`git status --porcelain` empty, untracked
   included) on a branch freshly based on the current default branch. The
   contract's timestamp only proves it predates the diff if there was no diff
   when you posted it.
3. **Lock check** — the issue is taken if any of these hold, and the protocol is
   byte-for-byte the one `/ship-issue` §0 uses so a burn and a hand-run cannot
   both claim it:
   - **an active claim marker** — read the *latest authentic* `🚢 SHIP-LOCK`
     comment (it must carry the HTML marker
     `<!-- design-run-ship-lock:v1 -->` **and** be authored by one of
     `github-actions[bot]` (settle) or `shaiss` (attended/PAT); attended
     runs post as `shaiss` or not at all — never `cursor[bot]`, the shared
     Cursor App login; a bare `🚢 SHIP-LOCK` first line is never a lock,
     nor is marker + `cursor[bot]` / `claude[bot]`) and act on that one.
     An authentic `🚢 SHIP-LOCK` is
     active and the issue is taken; `🚢 SHIP-LOCK WITHDRAWN` is released
     and blocks nothing.
     An active claim more than a few hours old with **no**
     `claude/issue-<N>-*` branch carrying unmerged work and **no** open PR
     closing the issue is *stale* — take it over, naming the one you
     superseded.
   - **an open PR closes it** — read the issue's linked-PR metadata (GitHub's
     nine closing keywords, case-insensitive), don't grep the body.
   - **a remote branch `claude/issue-<N>-*` carrying unmerged work** — at least
     one commit the default branch lacks (`git rev-list --count
     origin/<default>..origin/<branch>` > 0). A matching branch with **zero**
     commits ahead is an orphan whose work is already on the default branch: it
     blocks nothing. When you cannot tell, treat it as a claim. Same rule as
     `/ship-issue` §0.3, the selector and `scripts/routine-lock-cleanup.sh`.
4. **Claim it** **before you scaffold a single part**. Keep **one active
   claim** per issue at a time — never delete a claim comment (the timestamps
   are the record), withdraw it instead. The timestamp is the proof the
   contract predates the diff.
   - **Attended** (your own credentials): post the §2 contract as a comment
     led by `🚢 SHIP-LOCK`, and include the authenticity marker
     `<!-- design-run-ship-lock:v1 -->` in the body (readers require it).
   - **Unattended** (no `issues: write`, issue #862): do **not** put any
     ship-lock form in intents — settle posts the claim itself from a
     constant body with the HTML marker. Write the §2 contract as a plain
     comment intent (no `SHIP-LOCK` / `ship-lock` / `ship lock` line) in
     `.design-run-intents.json` per §8.
5. **Re-read after claiming.** Check-then-post is not atomic. Re-read the
   comments; if another *active* claim predates yours, withdraw (edit your
   comment so its first line reads `🚢 SHIP-LOCK WITHDRAWN` — never delete it)
   and stop. Last writer yields.
6. **Release on a terminal stop.** If you stop for any reason *before* a
   `claude/issue-<N>-*` branch with unmerged work or an open closing PR exists
   — a §1 decline, a §4 non-convergence, any §8 stop — **withdraw your claim**
   the same way (edit the first line to `🚢 SHIP-LOCK WITHDRAWN`). A run that
   claimed then walked away must not leave the brief frozen until it ages into a
   stale takeover; the branch/PR is what carries the claim forward once real
   work exists.

If the issue is taken, say so and stop. Never work two.

## 1. Select — can this brief be run to a gated PR?

The input to this pipeline is a **well-formed `design-brief` issue** (the
`templates/design-brief.md` shape `/intake` and the issue form produce). Judge
the brief, not the idea:

**No brief yet** (invoked with a raw idea, or a bare idea-issue with no brief
body): this skill does not model from a one-liner. Run `/intake` to produce the
brief issue first, then either continue from that issue (attended) or stop and
let the scheduled run pick it up (unattended). Filing the brief is a legitimate
outcome; guessing the measurements is not.

**Take it** when the brief is well-formed by `/intake` §6's bar: every
*Must fit / hold* row is given-with-source or assumed-with-a-stated-default, the
*Style* line is a decision (a pack, `none`, or `new — lift …`), and *Open
questions* has **no blocking entry**. You can name the finished state — the
parts, their fits, the gates that must pass — from the brief text alone.

**Decline it** — comment saying why, don't half-do it:
- **A blocking open question.** The brief itself says modeling can't start until
  it's answered. Ask it on the issue and stop. Non-blocking questions are fine;
  proceed on the stated assumption and note it.
- **A bare number of unknown provenance**, or a *Must fit / hold* dimension
  marked neither given nor assumed. A fit you can't source is a shape you'd be
  guessing. Send it back to `/intake`.
- **`Style: new — lift from <ref>`** with no style pack yet. The lift is a
  human-taste step (`/style-spec`); it is not this skill's to run blind. Stop
  and say the lift must land first.
- **Bigger than one reviewable design PR** — several independent parts that are
  really separate designs. Propose the split (the briefs you'd file) and stop.

A brief nobody can run in one PR is a triage result, not a failure. Reporting it
is the deliverable.

## 2. Freeze the scope contract — before scaffolding

Written from the **brief thread only** (body plus comments; an owner comment
settling an open question is part of the spec — quote it). What must stay out is
the *geometry you're about to write*: decide the done-state from the brief, not
from the shape you already have in mind.

```markdown
🚢 SHIP-LOCK — running this design to a gated draft PR.

<!-- design-run-ship-lock:v1 -->

**Design name:** <kebab-case>
**Brief parts:** <the First-pass part breakdown, as the contract's part list>
**Style:** <the pack, or `none`>

**Gate contract** (done = every box passes a command, not a reading)
- [ ] G1 — `render.sh <name>` completes, no CGAL errors, bottom-iso inspected
- [ ] G2 — `gate.sh --slice <name>` exits 0 (printcheck + test-slice) for every
        printable part, including any tuned-fit coupon
- [ ] G3 — `readme-gate.sh <name>` passes (product page: title, pitch, preview,
        Print settings, Parameters)
- [ ] G4 — every *Must fit / hold* dimension is realised in a parameter with
        its unit, and the built mesh measures within tolerance of the brief's
        number (measure the export, not the variable)
- [ ] G5 — `/preflight` green

**Touches:** designs/<name>/** (and lib/ only if a fit genuinely belongs there)
**Explicitly not in scope:** <adjacent designs, look changes beyond the named
style, anything the brief left to Open questions — each with where it goes>
```

Every gate is a command or a measurement. "Looks right" is never a gate — that
is the human's merge decision, by construction.

## 3. Scaffold

Run `/new-design <name>` — entry `.scad` from `templates/design.scad`,
`NOTES.md` recording the brief's goal / given measurements / print orientation,
`README.md` from `templates/README.md`, and `ci.parts` / `printcheck.args` when
the design has distinct printable parts. If the brief names a style, wire it in
now (`designs/<name>/style.conf` + `include <styles/<style-name>/style.scad>`,
where `<style-name>` is the pack the brief named — independent of the design
name) —
retrofitting a look later means redoing the geometry (CLAUDE.md, co-design
step 1). Record the brief's given numbers as parametric variables with units.

## 4. Iterate to gates-green — the reactor is the gate, not a person

This is the CLAUDE.md co-design loop (step 3) run with the *gate* as the thing
you react to, because the human isn't in the loop yet:

Each iteration:
1. `render.sh <name>` → **look at the bottom-iso view yourself** for overhang /
   bed-contact problems, and check the shape against the brief's numbers. If
   `render.sh` itself *fails* (a CGAL/geometry error), that error **is** this
   iteration's finding: fix the `.scad` and re-render — don't run `gate.sh` or
   capture telemetry on a render that never produced a mesh to inspect.
2. `gate.sh --slice <name>` for the printable parts.
3. **Capture the iteration as telemetry** (this is the #93 consumer #96
   anticipated — it turns "is this converging?" from a vibe into a reading).
   Pick a fresh per-run log path once (`RUN_NDJSON=$(mktemp)`, reused every
   iteration so the records accumulate in order) and a per-iteration gate log,
   and **fail closed** — `pipefail` so a `gate.sh` failure isn't masked by the
   `tee`, and a capture failure stops the run rather than letting convergence
   read stale data:
   ```bash
   set -o pipefail
   ITER_LOG=$(mktemp)                       # one per iteration
   # RUN_NDJSON set once at the start of the run: RUN_NDJSON=$(mktemp)
   ./scripts/gate.sh --slice <name> 2>&1 | tee "$ITER_LOG"; gate_status=${PIPESTATUS[0]}
   ./scripts/telemetry.sh capture --gate-log "$ITER_LOG" \
     --out "$RUN_NDJSON" --meta event=design-run --meta iter=<n> --meta design=<name> \
     || { echo "telemetry capture failed — stop, don't trust the trend"; exit 1; }
   ```
   A non-zero `gate_status` is a failing gate (expected while iterating — it is
   the signal you're converging on), not an error to abort on; a failed
   *capture* is, because the convergence rule below would then read missing or
   stale telemetry. Read the trend across the accumulated records —
   `gate.parts[].score` rising and `criticals` / `fail_lines` falling is
   **progress**; the same failure reproduced with no score movement is
   **thrashing**.
4. Adjust the `.scad` and go again.

**Convergence — bounded so a bad run costs one stalled PR, not an infinite
loop:**
- **Progress → keep going.** Any iteration that clears a gate that was failing,
  or moves a printcheck score up while criticals fall, is progress.
- **Thrashing → stop.** If **3 consecutive** iterations produce no telemetry
  progress on the blocking gate (same criticals, no score gain), you are not
  converging. Stop; do **not** push a half-green PR. Comment the current state,
  the telemetry trend, and the specific gate you're stuck on (§8 governs the
  unattended stop).
- **Hard cap.** Never exceed **8** gate iterations regardless — the cap is the
  backstop for a trend that oscillates without repeating exactly. Hitting it is
  a stop-and-report, same as thrashing.

A design whose brief was well-formed but whose geometry won't come clean in the
bound is telling you the brief under-specified something. Report *that*, with the
telemetry, rather than forcing green.

## 5. Product page + PM / reviewer checkpoints

- **Product page.** Complete the README scaffolded in §3 so `readme-gate.sh`
  passes: the pitch, **Print settings**, **Parameters** worth tuning, and a
  preview. Declare the hero shot in `shots.conf` and the frozen previews in
  `previews/cameras.conf`, then **render and commit the images yourself**
  (CLAUDE.md: "What CI generates, and what you write"). CI's `regen` job never
  commits to a pull request: it re-renders any design the PR reaches whose
  committed `previews/.regen-stamp` is missing or stale, and fails the PR if
  anything then differs from what you committed — the stamp it rewrites always does.
  - **The preview handoff (read this unattended) — a preview is a
    prerequisite, not a nice-to-have.** `readme-gate.sh` requires an embedded
    preview, and it runs inside `/preflight` (§6), which is a hard stop — so a
    design with no preview never reaches §7 anyway. Get every declared image
    to exist *before* you ship, in this order:
    1. **Generate everything the manifests declare.** Make any `lib/`
       change, and `git add` any new `lib/` file, first (step 2 says why).
       Frozen
       `previews/cameras.conf` shots render with `render.sh <name> --previews`
       (plain OpenSCAD, no `bpy`), `animations.conf` GIFs with
       `./scripts/animate.sh <name>`, path-traced `shots.conf` product shots
       with `./scripts/product-shot.sh <name>` (needs `bpy`:
       `.claude/hooks/session-start.sh --force --with-bpy`), and an
       `assembly.conf` with `./scripts/assembly.sh <name>`. Then run
       `./scripts/gallery.sh` for the root README gallery row.
    2. **Stamp last, and commit it all together.**
       `git add designs/<name> README.md` first (the stamp hashes tracked
       files only, as they are on disk), then refresh the stamp with
       `./scripts/regen-stamp.sh <name> > designs/<name>/previews/.regen-stamp`,
       `git add` the stamp too, and commit the images, the stamp and the root
       `README.md` in one commit. The delivery step commits only leftover dirty files under
       `designs/` and `lib/`, so a gallery row you did not commit is dropped
       and `regen` fails the draft on it. Delivery pushes with the repo
       secret `GH_TOKEN` — a push by the default `github.token` would not
       trigger `ci.yml` — and refuses to push when it is empty.
       If the branch also touches `lib/`, which the contract's Touches line
       allows, every design's stamp hashes `lib/` and CI checks every
       non-archived design: each one with a manifest would have to be
       regenerated and restamped, and `/preflight` stays red until it is. In
       an unattended run keep the module in `designs/<name>/` and record the
       `lib/` move as a follow-up. Either way, make any `lib/` change, and
       `git add` a new `lib/` file, before the generators in step 1 run:
       a stamp taken after a `lib/` edit vouches for images rendered
       before it.
    3. **Cannot run a generator a manifest needs** (no `bpy` for a
       `shots.conf`, no OpenSCAD in this run)? Then `/preflight` is red and
       §8's hard stop applies: **do not open an image-less draft PR** that
       fails its own gate — stop, withdraw the claim (§0.6), and report on the
       issue which generator could not run so a maintainer can run it
       attended. Never hand-fake an image, and never write a stamp for images
       you did not regenerate.
- **`/pm` checkpoint.** Run `/pm <name>` against the brief before you push:
  scope not crept past the brief's parts, the named non-negotiables honoured.
  Cheap, and it catches the design drifting off the brief.
- **Reviewer self-pass (optional, recommended).** `/jane-review` on the design
  directory catches the printability foot-guns (bed exclusion, seams, bridge
  angles) a gate score alone misses. Fold in what it finds; it is not a merge
  gate here.

## 6. Verify — two independent passes

**Pass A — would CI pass?** Run `/preflight`. It owns the check set and the
scoping; do not keep a competing list. Red is a stop.

**Pass B — brief audit, both directions.** Over every path this branch touches:

| direction | question | failure it catches |
|---|---|---|
| diff → brief | does every changed file serve a named part / gate in the contract? | creep — a second design, an unrelated lib edit |
| brief → diff | does every *Must fit / hold* row map to a parameter, and every gate pass with **measured** evidence? | under-delivery — a dimension silently dropped, a gate asserted not run |

Evidence means a re-derivation from the exported mesh (facet measurements,
printcheck output, slice result), never the parameter you just typed — issue
#37's lesson. Anything unmapped: revert it, or file it, before the PR exists.

## 7. Ship — leave a branch. A fresh runner delivers it.

Gate-green is not delivery. `design-run.yml`'s agent step exits 0 when you
end the turn, and nothing you type in a comment creates a branch. The agent
job does not push. Its next step writes a git bundle of the commits on
`claude/issue-<N>-*`. A later job, on a fresh runner, checks out the commit
the job started from, verifies that bundle, and only then runs
`scripts/design-run-deliver.sh` from that checkout to push and open the
draft PR. Nothing in the bundle is executed. The success comment is posted
only after both of these are true:

- `git ls-remote` returns the tip of your local `claude/issue-<N>-*` branch
- an open **draft** pull request in this repository, whose `headRefOid` is that tip, has a body that closes `#<N>`

Until both hold, do not post a comment that says the gates are green, the
run succeeded, or a pull request exists. A mid-run note, if you need one on
the thread, starts with `🚢 design-run progress` and ends with this line,
exactly: `Not delivered — no remote branch or draft PR has been verified.`

Before you end the turn:

1. Check out `claude/issue-<N>-<design>` (create it from the default branch
   if you have not already). Any other name, including the default branch,
   is not pushed.
2. Commit the design. The delivery step commits dirty files under `designs/`
   and first-party `lib/` that you left behind, and it does not commit
   `scripts/`, `.github/`, `.claude/`, `tools/`, or the vendored trees. It
   refuses the push entirely when any commit since the job's start SHA
   touches `.github/`, `scripts/`, `.claude/`, or `tools/`. A non-draft PR
   already open on the branch is also a hard stop (`auto-arm.yml` arms
   auto-merge on non-draft `claude/*` PRs). A tree with no commit ahead of
   the job's start SHA and no safe dirty files is not delivered.
3. Do not `git push` and do not `gh pr create`. This job's token cannot
   push, those two commands are denied, and a pull request opened here
   would not trigger CI. The delivery step pushes the branch and opens the
   draft. Its body is `Closes #<N>` plus a pointer at the branch, so the
   frozen contract, the claim-comment link, the §6 audit table with
   measured numbers, and the `/preflight` verdict belong in the branch
   (the design's NOTES) where a reviewer can read them.
4. Stop. Do not post the success comment. The delivery step posts
   `🚢 design-run delivered — branch and draft PR verified` with the branch
   tip and the PR URL, and only after the two checks above pass. A failed
   push posts nothing that reads as success. A `🚢 DECLINED`,
   `🚦 DECISION NEEDED`, or `🚢 DEFERRED` comment from this run is a hard
   stop: the delivery step does not bundle that work, does not push it,
   and does not post success. Unattended, the same markers in your intents
   file are that hard stop — the bundle step reads them before writing
   anything.

Do not call `subscribe_pr_activity`. You do not open the draft PR in step 3.
The delivery workflow opens it, and that PR does not exist yet when your turn ends.

The human's job from here is what #96 promised: react to the previews and merge.

## 8. Unattended mode (the scheduled workflow invoked this)

Same skill, three tightenings — nobody is there to catch a wrong guess:

- **Never guess past an ambiguity, and never approve a shape.** Attended, a
  judgement call can wait for the human; unattended, if the fork is a binary
  yes/no a human can settle, raise it through the HITL gate (§9) — a
  `🚦 DECISION NEEDED` that is machine-resumable — and stop; otherwise it is a
  `🚢 DECLINED — needs a decision` comment naming what's unresolved, and a
  clean stop. Taste — "is this the right shape?" — is *always* the human's, so
  unattended you ship only what the gates certify and stop; you never invent a
  design decision the brief didn't make.
- **Hard stop conditions:** a blocking open question (§1); the geometry not
  converging inside §4's bound; `/preflight` red after one honest fix attempt;
  the diff outgrowing `Touches` in a way that isn't a legitimate consequence of
  the brief; a `Style: new` brief whose lift never landed. Stop and comment —
  never push a design you'd have to apologise for.
- **The issue thread is the only log.** Assume nobody reads the run output.
  Claim, amendments, the telemetry trend at a stop, and declines all land as
  comments, each readable cold. The success comment is not one of these:
  §7 reserves it for the delivery step, which posts it only after the remote
  branch and the draft PR have both been verified.

**The intents protocol (unattended).** Your job token has no `issues: write`
(issue #862): a prompt-injected turn must not be able to label or comment ANY
issue. Every comment and label you owe the thread goes into
`.design-run-intents.json` at the repo root — gitignored, never `git add`ed
(the bundle path check refuses it, and a committed copy would ride the
delivered PR to main and poison later runs). The trusted post-agent step
carries the file out; the settle job applies it:

```json
{"version":1,"intents":[
 {"issue":862,"action":"comment","body":"…the §2 contract (no ship-lock line)…"},
 {"issue":862,"action":"comment","body":"Amendment: …"},
 {"issue":862,"action":"label","label":"needs-decision"}
]}
```

What the applier enforces (nothing you write can loosen it): settle posts
the SHIP-LOCK claim first from a constant body carrying
`<!-- design-run-ship-lock:v1 -->` — never from intent text. An intent then
posts only when its `issue` is the **selected** one, and a `label` intent
only when the label is `needs-decision` — the one label the HITL gate needs.
Anything else (an off-issue comment, an `autonomy-ok` on the selected issue)
is dropped with a workflow warning and never posted. Caps: 32 intents, 8
comments, 2 labels, 8 KiB per comment body, 64 KiB for the whole intents
file. Every comment body is NFKC-normalized (Cf / zero-width stripped,
whitespace collapsed) before checks; any line matching `/ship[\s_-]*lock/i`
is rejected (intents cannot author a lock; burn residual in #872), and so is any body containing HTML
comment markers (`<!--` / `-->`). A malformed or oversize file, or a
normalizer failure, applies nothing (fail closed).

Consequences for the sections above:

- **§0's claim is settle's, not yours.** Do not write a SHIP-LOCK intent —
  settle posts the authentic claim. Put the §2 contract (without any
  ship-lock line) as your first comment intent before scaffolding. The
  claim lands only when settle runs — after your whole turn — so the §0.5
  re-read is the one you do *before* writing intents (the design-run
  concurrency group serializes design-runs against each other; a burn
  racing the same both-labels issue is the residual window, and delivery
  still refuses to move a branch a sibling run got to first). A run that
  dies before the trusted step never posts a claim at all — nothing to
  freeze the brief.
- **Withdrawal is a stop intent, not a SHIP-LOCK rewrite.** Nothing has
  been posted yet, so §0.6's withdrawal is: omit any claim-shaped intent
  (settle will still post its lock, then lock-cleanup withdraws it on a
  dead/declined outcome) and write a stop intent (below) when you are
  walking away. Do not try to post `SHIP-LOCK WITHDRAWN` via intents — it
  is rejected like every other ship-lock form.
- **Stops are comment intents.** A `🚢 DECLINED`, `🚦 DECISION NEEDED`, or
  `🚢 DEFERRED` first line in a comment intent is a hard stop the bundle step
  honors: no bundle, no push — but the intents still travel, so settle posts
  your stop and the thread keeps its record.
- **§9's label is a label intent.** Skip the `ensure-label`/`gh issue edit`
  dance; write `{"action":"label","label":"needs-decision"}` and settle
  ensures and adds it.

Attended runs (a human invoked `/design-run` in a session with their own
credentials) post directly as before — the intents protocol is the unattended
job's constraint, not the skill's.

A stopped run costs nothing; a confidently wrong design PR costs a review and,
worse, teaches the human to distrust the pipeline. When unsure, decline.

## 9. Decisions that need a human (the HITL decision gate)

A design run hits forks the brief did not settle — a fit ambiguous between two
readings, a scope edge the charter is silent on, a choice between two ways to
realize a *Must fit / hold* row. Section 8's `🚢 DECLINED — needs a decision` is
the human-readable form of that stop; the repo's HITL gate
(`docs/decision-gate.md`, issue #161) gives its **binary** form a single
findable place and an authoritative answer, so a parked decision is
*machine-resumable* instead of a dead-end comment. Use it for a yes/no a human
can settle; **not** for taste — "is this the right shape?" is always the
human's merge decision, never a `/decide` — and not for anything with more than
two live answers (decline and ask, don't enumerate).

**Raise** — at the fork, before anything else:

1. Pick a stable **kebab-case id** unique on this thread
   (`[a-z0-9][a-z0-9-]*`, e.g. `bay-width-42-vs-44`). The id is the key the
   resuming run looks up.
2. **Ensure + add the `needs-decision` label** with the `ensure-label` idiom
   (enumerate with `gh api --paginate repos/<repo>/labels`, create only if
   absent — **not** `gh label list`, which caps at 30 and would fall through to
   a 422), then add it:
   ```bash
   .claude/skills/chunk-issue/chunk-helper.sh ensure-label needs-decision
   gh issue edit <N> --add-label needs-decision
   ```
   **Unattended** you have no `issues: write`: write a label intent
   (`{"action":"label","label":"needs-decision"}`) per §8 instead — `needs-decision`
   is exactly the one label the applier's allowlist admits, and settle ensures
   and adds it. The label is unspoofable (write access to set) and is what the
   backlog-burn selector keys its durable pause on.
3. Post a **`🚦 DECISION NEEDED — \`<id>\``** comment with **exactly two**
   options — the yes and the no — each saying what ships if chosen, enough
   context (what the gates/telemetry say) to answer without scrolling, and the
   resolve line:
   ```markdown
   🚦 DECISION NEEDED — `bay-width-42-vs-44`

   **Question:** <the fork, phrased as a yes/no>

   **yes** → <what ships if yes>
   **no**  → <what ships if no>

   **Context:** <one or two lines — gates/telemetry, why this is a human call>

   Resolve with `/decide yes bay-width-42-vs-44` or `/decide no bay-width-42-vs-44`.
   ```
4. **Halt cleanly.** This is a terminal stop before a branch/PR exists, so
   **withdraw the claim** per §0.6 (edit the SHIP-LOCK's first line to
   `🚢 SHIP-LOCK WITHDRAWN`); the `needs-decision` label is the durable pause
   now. Then stop. Do not push a half-resolved design PR.

**Consume** — a later run that reclaims this brief resumes by reading the
verdict, not by re-asking:

1. Scan the thread for `🚦 DECISION NEEDED` comments; collect the ids.
2. For the id you are resuming at, read its verdict. The
   `decision-approved` / `decision-rejected` **label** is the authoritative,
   unforgeable verdict (`decide.yml` sets it); the **ledger**
   (`.github/decisions/ledger.conf` — `<id> | approved|rejected | #<issue> |
   <login> | <iso8601>`) is how you look up a *specific* id, since the label is
   per-thread and reflects only the latest:
   ```bash
   grep "^<id> |" .github/decisions/ledger.conf
   ```
   If label and ledger disagree, the **label wins** — flag it and take that
   branch.
3. **Take the chosen branch** and proceed. `rejected` picks the "no" branch
   (often "leave the default" or "file as backlog item N"), a real outcome the
   run continues from.
