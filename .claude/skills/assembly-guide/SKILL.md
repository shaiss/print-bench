---
name: assembly-guide
description: Give a design a LEGO-style assembly guide — an animated, wordless, full-colour, numbered build (previews/assembly-guide.gif) and its step sheet (previews/assembly-steps.png) — by writing the guide-* lines of its assembly.conf. Use when a design has more than one piece to put together and its product page needs to show how, when asked for an assembly guide, build instructions, an exploded/assembly animation or LEGO-style instructions, or when invoked as /assembly-guide [name].
---

# Assembly guide — LEGO, not IKEA

A builder holding a bag of printed pieces should be able to put the thing
together from the pictures alone, the way a LEGO booklet works: each step is
a number, a box of exactly the pieces it needs ("2x" when there are two), and
the build so far with those pieces going on. No words in the pictures, full
colour, and nothing left to guess. That is the bar. An IKEA-style sheet —
black line art, arrows and a hand — is not what this bench ships.

The split is the method: **you write the plan; the tool draws it.**
`designs/<name>/assembly.conf` says which pieces arrive at which step, from
where, and seen from which camera. `scripts/assembly.sh` owns the look — the
step numbers, the parts box, the outlines, the rotate mark, the sub-build
frame, the timing — identically for every design. The grammar is in the header
of `scripts/assembly.sh`; this skill is the judgement the grammar can't hold.

This is an authoring skill: run by a human or a design session, never on a
schedule. It writes the design's `assembly.conf`, its README embeds, and (if
the design lacks one) a geometry-free `part` value in its entry `.scad`.

## 0. Read the build before you draw it

- **The README's assembly section** and **NOTES.md**: the order a person
  really assembles it in, which way each piece goes on, what is keyed, what
  must happen before what. The guide follows that text, step for step; it does
  not invent an order.
- **The entry `.scad`**: the module that draws the finished assembly (usually
  `assembly()`), because each piece's statement is lifted from it, in its
  assembled pose. Note the frame (which way is the hilt's axis, which side is
  the front) before you write a single offset.
- **The part list** (`ci.parts`, `ci.plate`, the BOM): every piece the builder
  handles, printed or bought, appears in some step.

## 1. The design must be able to draw nothing

The guide `include`s the entry `.scad`, so every variable and module is in
reach of a piece's statement, then places each piece itself. For that the
entry must draw nothing under the guide's `guide-define:` overrides. The tool
proves the entry is blank before it renders anything, and refuses it if not.

Try what the design already has first: a `part` value that draws nothing (a
fit proof that renders empty, say) is a blank, and needs no `.scad` edit.
Only if none exists, add one geometry-free value to the dispatcher:

```openscad
else if (part == "none") { }
```

and `guide-define: part="none"`. Put it before any catch-all `else` (an
`else assert(...)` that refuses unknown values would otherwise catch it
first). The branch changes no other value's geometry, but prove it anyway:
export every configuration the design's preview manifests render (each
`ci.parts` value, and each `-D` set and `src=` file in `previews/cameras.conf`,
`animations.conf` and `shots.conf`), before and after, and compare the bytes.
A `.scad` edit moves the design's regen stamp, and the proof is what lets you
refresh that stamp without re-rendering every other preview.

## 2. Plan the steps

- **Small steps.** One to five new pieces each, one idea per step. Two of the
  same piece going in the same way is one step ("2x"); a lever, its stud and
  its rivets can be one step if they all go on from the same side.
- **Number them as the text does.** If the README numbers its assembly steps,
  the guide's step N is the README's step N; give `assembly.conf` one `step:`
  line per guide step (the tool enforces the count) so ASSEMBLY.md agrees too.
  Where the README's prose runs on unnumbered, say on the page how the guide's
  later numbers map to it.
- **The build never moves.** Keep the big anchor still and bring everything to
  it, even when a person would lift the anchor: the base rises to the hilt,
  not the hilt into the base. A reader tracks new pieces against a build that
  stays put.
- **Sub-builds.** Pieces joined to each other before they meet the build
  (a hub and its pin, a spool and its roll) are built in a sub-build
  (`guide-step: <n> | <view> | sub=<group>`, drawn alone in a tinted frame)
  and brought in whole with `guide-attach:`.
- **Bought pieces are pieces.** A tape roll, bumper feet or a battery goes in
  the parts box like anything printed. If the design doesn't model it, give it
  a plain stand-in statement (a cylinder at the recess) rather than skipping
  the step. A fill-type item (ballast, a bag of washers) gets one stand-in
  piece, as it has one line in the parts list: the shape it takes where it
  ends up (bags laid in the bays). The amount goes in the step text.
- **Real colours.** Each piece in the colour it prints in (the design's own
  colour tokens, as R,G,B), the same colour for every piece of a kind.

## 3. Paths: where each piece comes from

A path is where the piece starts, as offsets from its seat, and the way it
travels home. It must be the way the piece really goes on:

- Sleeves slide along their axis, from the end they go on from. A piece part
  way along a slide is a real position, so the start can be well short of
  "clear of everything" if the motion still reads.
- A piece that drops in and then slides (a spool into its channels, then
  forward onto its seat) gets two legs: `-7,0,50 > -7,0,0`.
- A piece that travels on a tilted axis (a blade down a 10° land) gets the
  tilted vector, not the nearest axis.
- Nothing passes through solid geometry on the way. Check the motion frames,
  not just the end state: a pin that starts inside a wall reads as wrong even
  if it ends right.
- Start offsets should put the piece where the camera can see it, in front of
  or beside the build, never hidden behind it.

## 4. Cameras

- **One camera for as long as it can see the work.** The rotate mark appears
  automatically whenever the camera's angle changes between main steps; a
  guide that spins every step is not a guide.
- **Zoom for small pieces.** A view with the same angles and a closer distance
  (rivets, a dowel, a strip in a groove) gets no rotate mark, as in LEGO's
  close-ups. Turn only when the new pieces can't be seen from the current
  angle (the back trims, the underside).
- **End on the whole model.** The last step's camera shows the finished thing.
- Cameras are frozen once a reviewer has seen them, like `previews/cameras.conf`:
  add a view, never re-aim one.

## 5. Draw, look, fix

```bash
./scripts/assembly.sh --check <name>            # validates, prints the plan and loop length
ASSEMBLY_KEEP=1 ./scripts/assembly.sh <name>    # draws, and prints where it kept the frames
```

`--check` prints one line per step: its view, `turn` where the rotate mark
will show, `sub=<group>` for a sub-build, and the parts box. Each run draws
in its own private directory, `build/.assembly-guide-<name>-*/`
(`ASSEMBLY_WORK_DIR` moves it), deleted afterwards unless `ASSEMBLY_KEEP=1`,
which prints its path.

Two things in a piece's statement trip people. Only the first four `|` split
the fields, so the statement itself may use `||`; but `#` starts a comment
anywhere on a line, so a statement can't hold one (no `#` debug modifier, no
hex colour). And `guide-size:` has a width floor, so that the step number and
the widest parts box fit; the tool names the minimum when it refuses one.

Then **look**, the step you cannot skip:

- `previews/assembly-steps.png`: does each step read without words? Can you
  tell what is new in it? Is anything cropped or hidden behind the build?
- A few motion frames per step (`frame-NNNN.gif` in the kept work directory):
  does every piece travel the way it really goes on, through nothing?
- The loop length `--check` prints: a guide over a minute is too many small
  arrivals; fold same-kind pieces into one wave, or cut `guide-frames`.

Fix the manifest, not the pictures. The GIF must stay within `MAX_GIF_BYTES`
and the sheet within `MAX_SHOT_BYTES` (the tool refuses either over budget).

## 6. Ship it

- Embed both on the README's assembly section, the GIF first:
  `![...](previews/assembly-guide.gif)` and `![...](previews/assembly-steps.png)`.
  `readme-gate.sh` requires both once `assembly.conf` has guide-* lines (and
  no longer requires `previews/exploded.png`, which guide mode does not draw).
  On the product site they stay where you put them, beside the steps and in
  colour, and show in the page's image carousel too (`isInlineMedia` in
  `site/lib/media.mjs`). So place each with the text that refers to it.
- You draw and commit the artifacts: the GIF, the sheet and `ASSEMBLY.md`,
  with a fresh `previews/.regen-stamp`. On a pull request CI's regen job
  does not push (issue #869; the note in `ci.yml`, which is newer than
  CLAUDE.md's "What CI generates" section): it re-draws any design whose
  stamp is stale and fails the job if the result differs from what you
  committed. So draw with the build CI uses where you can
  (`OPENSCAD_BIN=openscad-nightly OPENSCAD_ARGS=--backend=manifold`), then
  `git add` everything first, because `regen-stamp.sh` hashes only tracked
  files, and only then `./scripts/regen-stamp.sh <name> >
  designs/<name>/previews/.regen-stamp`.
- A change to `scripts/assembly.sh` moves the stamp of every design that
  ships an `assembly.conf`, guide or not. A fresh stamp makes CI skip that
  design, so never refresh one you have not redrawn. For each of them (skip
  an `ARCHIVED` one), run `./scripts/assembly.sh <name>` with the changed
  script and the build CI uses, then compare with what is committed.
  `ASSEMBLY.md` must be byte-identical, or you commit the new one. For the
  images, `git add` them and run `./scripts/preview-diff.sh`: a file it
  classes `noise` goes back to the committed bytes (`git restore --staged
  --worktree <file>`); anything else you commit. Then `git add` and refresh
  each stamp, in the same commit as any artifact that changed.
- Converting a plain manifest to a guide: delete `previews/exploded.png` and
  its embed. Guide mode never draws it again, so `readme-gate.sh` refuses a
  page that still shows it.
- Record the guide in NOTES.md: why the step order, which steps are zoomed or
  turned and why, and anything the guide shows that the model doesn't (a
  stand-in for a bought part).

## What not to do

- No text in the frames beyond what the tool draws. A sentence a step needs
  goes in its `step:` line and the README.
- No exploded paths for show: a path is an instruction.
- No piece the builder never handles, and no step that only moves the camera.
- No re-aiming a reviewed view or reordering reviewed lines: add, don't move.
