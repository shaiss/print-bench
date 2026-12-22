---
name: product-shots
description: Give a design's product page real-world-looking product shots — path-traced studio renders of the printed part (deterministic, CI-gated), plus optional AI-restyled lifestyle shots and motion clips via the CI-wired manifests. Use when asked for product shots, hero images, photoreal/real-world renders, motion or video previews, or when invoked as /product-shots [name].
---

# Product shots — real-world-looking images for the product page

A product page sells the print. The 4-view contact sheet proves geometry;
the **product shot** is what makes a stranger want the thing: the part as
it would look printed, sitting under studio light. Every design's README
should lead with one.

**You render and commit tier 1; CI generates the AI tiers.** What you own
is the *manifest*, the *embed* and the tier-1 *image*: `shots.conf` says
which shot exists and how it is framed, README.md places it, and
`./scripts/product-shot.sh <name>` renders it. The `regen` job in
`.github/workflows/ci.yml` never commits to a pull request: it re-renders
the shots of any design the PR reaches whose committed `previews/.regen-stamp` is missing
or stale, and fails the PR if anything then differs from what you
committed — the stamp it rewrites always does. So render the design's previews locally — every generator its manifests
declare, `product-shot.sh` included (it needs `bpy` — the install line is
under §"Judge the framing") — and commit them with a refreshed stamp. The stamp hashes every non-prose file in
the design directory except the generated `previews/` outputs, so the PR
that adds a `product-still.conf`, `lifestyle.conf` or `motion.conf` has to
refresh the design's stamp too: `git add` the new manifest before stamping
(the stamp hashes tracked files only, as they are on disk) and the stamp after. No stamped
generator reads those manifests,
so that is a stamp refresh only, with no re-render, provided the stamp
matched before the edit (the same rule CLAUDE.md gives for `catalog.conf`). The AI workflows fire on a
`product-still.conf` (bare-part still), `lifestyle.conf` (staged still) or
`motion.conf` (clip) landing on main, and each opens a draft PR.

Three tiers, in order:

1. **Studio render (always — this is the geometry-true deliverable).**
   `./scripts/product-shot.sh <name>` exports the geometry-true STL with
   OpenSCAD and path-traces it with Blender's Cycles: seamless backdrop,
   soft key/fill/rim lighting, glossy floor with contact shadows, plastic
   material with FDM layer lines. Re-rendering an unchanged design
   reproduces the committed PNG pixel for pixel **on the same machine**, so
   shots diff cleanly across review rounds: hold the manifest, the scene
   code and the toolchain still, and a shot that moves means the geometry
   moved. Expect roughly a minute per shot. One caveat before trusting a
   byte-level comparison across machines: Cycles dispatches an SSE4.2 or
   AVX2 CPU kernel by what the host supports, and their rounding differs,
   so compare renders from different hardware perceptually, not byte-wise.
2. **AI product still (tier 1.5 — optional, CI-wired).** The **bare part**,
   photoreal, in isolation — no scene — image-to-image seeded from a tier-1
   render (`product-still.conf`). It sits between the deterministic raytrace
   and the staged lifestyle scene: more photographic than the raytrace but
   still about the part alone. Unlike the lifestyle shot it **is shown as a
   primary product image** and is gated like any preview — but it is AI, so it
   ships the same disclosure. See "Tier 1.5" below.
3. **AI-restyled lifestyle shot (optional — only when the session has an
   image-generation tool), and optionally an AI motion clip via CI.**
   Restyle the committed raytrace into a real-world scene — or animate it
   with the motion-clip pipeline (see the subsection at the end of Tier 2).
   This tier is **purely supplemental and cosmetic** — a general real-world
   impression for the reader, not a geometry-true render: assume it may be
   geometrically off. Never a substitute for tier 1, never the only image on
   the page, and it always ships with a visible warning note directly below
   it (see below).

## Tier 1 workflow

1. **Write the manifest** `designs/<name>/shots.conf` (format documented in
   `scripts/product-shot.sh`), one line per shot:

   ```text
   product-hero | e8734a | satin | 35,18,0.85 | 1280x960 | part="assembled"
   ```

   - Name the lead shot `product-hero`. Colors are `rrggbb` **without**
     `#` (a `#` starts a manifest comment). Pick a plausible filament
     color that flatters the part; vary colors across a repo so pages
     don't all look alike.
   - Camera is `rotz,elev,zoom`: three-quarter views (rotz 25–45,
     elev 12–25) read as product photography; flat wide parts want more
     elevation. Start at `35,18,0.85` and iterate.
   - `zoom` scales an automatic fit, so it means the same thing on every
     design regardless of size: 1.0 frames the part's bounding box with a
     small margin, below 1.0 pulls back for more room, above 1.0 crops in.
     The fit solves both the horizontal and vertical field of view, so a
     tall part cannot silently lose its top edge — you do not have to
     hand-check framing per design, only judge it.
   - Like `animations.conf`, entries are FIXED across review rounds so
     before/after images align — add a new entry rather than moving one.

2. **Embed it** near the top of the README (above the contact sheet), with
   descriptive alt text naming the material/color:

   ```markdown
   ![Product shot: the assembled board in charcoal PLA](previews/product-hero.png)
   ```

   Write the embed and render the PNG before you push — `readme-gate.sh` is
   what proves manifest, file and embed all line up (within the size budget
   in `scripts/preview-budget.sh`), and CI no longer renders a missing shot
   into the branch for you. A local readme-gate failure on a not-yet-rendered
   shot means run `product-shot.sh`, not push past it.

3. **Judge the framing** — the one part CI cannot do for you. A machine can
   confirm a PNG exists and is under budget; it cannot tell you the part is
   crushed against the frame edge or that you're selling its dull face. You
   render the shot locally anyway, to commit it — so look at it:

   ```bash
   # once; bpy is not installed by default. --force too: without it the hook
   # no-ops outside Claude Code on the web, so --with-bpy alone does nothing.
   .claude/hooks/session-start.sh --force --with-bpy
   ./scripts/product-shot.sh <name>
   ```

   Then actually view `designs/<name>/previews/<shot>.png` (Read it) and
   send it to the user with SendUserFile like any other preview. Iterate on
   the manifest's camera line, not on the committed file.

   Once the framing is right, run the design's other generators too,
   `git add designs/<name>` (the stamp hashes tracked files only, as they are on disk), refresh
   the stamp with
   `./scripts/regen-stamp.sh <name> > designs/<name>/previews/.regen-stamp`,
   `git add` the stamp too, and commit the images and the stamp together. On a new `shots.conf` entry,
   look hard; on a re-render of a frozen camera after a geometry change, the
   camera is by definition unchanged, so checking that the part is still in
   frame is enough.

Multi-part scenes: `tools/photoshot/photoshot.py` accepts multiple STLs
with per-mesh `--color` for two-tone assemblies; the manifest drives one
geometry per shot, so compose multi-STL shots manually and name the output
to match a manifest entry only if it is reproducible from source noted in
NOTES.md.

## Tier 1.5: AI product still

The bare part, photoreal, in isolation — no scene, no props, just the piece
under studio-clean light from whatever angle sells its form. It sits between
the deterministic studio raytrace (tier 1) and the staged lifestyle scene
(tier 2): more photographic than the raytrace, but still about *the part
alone*, not a world around it. Unlike the lifestyle shot it **is shown as a
primary product image**, and it is gated like any preview.

It is CI-wired exactly like the lifestyle shot. Write
`designs/<name>/product-still.conf`, one line per still:

```text
hero | seed=product-hero | matte black PLA, front three-quarter, seamless studio sweep
```

- `<still>` is the filename stem: the line above writes
  `previews/product-still-hero.png`.
- `seed=<ref>` names the committed **tier-1** render it starts from
  (`previews/<ref>.png`). This is the crux: an image-to-image still has **no
  camera of its own**, so its angle *is* the tier-1 shot it seeds. To add a new
  angle, add a `shots.conf` row for that view first, then a still that seeds it.
- The prompt describes the finish, material and lighting of the *part*, not a
  setting.

Landing a `product-still.conf` on main fires the **AI product still** workflow
(`.github/workflows/product-still.yml`), which runs
`scripts/lifestyle-shot.sh --kind product-still` — the *same* generator as the
lifestyle shot, parameterized by `--kind` (default `lifestyle`), so no new
script. It generates the image image-to-image from the seed via the Z.AI
GLM-Image API (`ZAI_KEY`), sizes it to budget, embeds it with the disclosure
below, runs `readme-gate.sh`, and opens a **draft PR** to approve — writing the
manifest *is* the request. Dispatch the workflow by hand only to re-roll.

Because it is AI, it carries the **same canonical disclosure as every AI tier**
— and this section is the single place to copy that block from (lifestyle shots
and motion clips reuse it verbatim, only the filename changing). Commit as
`previews/product-still-<still>.png`, embed it **only as an inline markdown
image** (never an `<img>` tag or reference-style link), put the label
`AI-styled scene` in the alt text, and directly below it a **visible caption**
carrying the verbatim phrase `geometry is approximate`:

```markdown
![AI-styled scene: the bare part, front three-quarter](previews/product-still-hero.png)

*AI-generated impression for general illustration only — geometry is
approximate and may not exactly match the printed part; see the studio
render above and the STL for the true shape.*
```

## Tier 2: AI-restyled lifestyle shot

Two ways to generate one, both landing the same disclosed
`previews/lifestyle-<shot>.png`:

- **In CI (the wired path).** Write `designs/<name>/lifestyle.conf` (one
  `<shot> | <prompt>` line, or `<shot> | seed=<ref> | <prompt>` — describe the
  *scene*, not fake detail) and land it on main. That is the whole trigger: the
  **Lifestyle shot (tier-2, AI)** workflow (`.github/workflows/lifestyle-shot.yml`,
  `scripts/lifestyle-shot.sh`) fires on the manifest itself, so writing the
  prompt *is* the request — no button to press. It calls the Z.AI GLM-Image
  API with the `ZAI_KEY` secret in **image-to-image** mode, **seeded from a
  committed geometry-true render** (`seed=<ref>` → `previews/<ref>.png`,
  defaulting to the shot's own name), sizes the result to budget, embeds it
  with the disclosure below, runs `readme-gate.sh`, and opens a **draft PR** to
  approve. On this provider the seed does **not** constrain the part's shape to
  the real mesh (issue #302) — the model follows the prompt, not the reference
  geometry — so the scene, lighting, materials *and* the geometry are all AI and
  approximate. It is disclosed as approximate, and the *disclosure*, not any
  fidelity guarantee, is what keeps it honest. Dispatch the workflow by hand
  only to re-roll a shot you don't like, or to override the size.
- **In-session**, only when the session actually has an image-generation tool
  (check your available tools; do not shell out to external image APIs that
  aren't configured). If none is available, skip this tier silently — tier 1
  is the deliverable — and leave the idea in NOTES.md for a session that has
  one.

- **Prompt for the scene.** Describe the same object in a real setting
  relevant to the design's use (the battleship board on a dinner table set
  with sushi; the desiccant capsule beside a filament dry-box), natural
  lighting, shallow depth of field. The CI path runs **image-to-image seeded
  from the committed tier-1 raytrace** (issue #66, previously a tabled backlog
  item), but on this provider the seed does **not** constrain the geometry to
  the real mesh (issue #302) — the model follows the prompt, so treat the
  scene's geometry as an impression, not a restyle of the true shape. The seed
  defaults to the shot's own name (`previews/<shot>.png`); add `seed=<ref>` to
  start from a different render — a hero shot, a frozen `cameras.conf` view, a
  custom-angle tier-1 render you add, or a **tier-1.5 product still**
  (`seed=product-still-<x>`) — so you can choose the angle that sells the
  scene. It is disclosed as approximate (the model repaints and can reshape the
  part), and the *disclosure*, not any fidelity guarantee, is what keeps it
  honest.
- **It is cosmetic, so assume it is geometrically off.** Image generators
  add, drop, and reshape features, and we do **not** reject a lifestyle shot
  for that — chasing pixel-faithful geometry out of a restyle is a losing
  game, and the studio render (tier 1) and the STL are already the
  geometry-true artifacts on the page. What keeps the lifestyle shot honest
  is the *disclosure*, not a fidelity check. `readme-gate.sh` enforces the
  disclosure in a fixed, **canonical** form (it checks structure, not prose —
  the reviewers judge whether the words are honest), so follow it exactly:
  - Commit as `previews/lifestyle-<shot>.png`, where `<shot>` is the exact
    tier-1 manifest name it restyles (so `product-hero` becomes
    `lifestyle-product-hero.png`).
  - Embed it **only as an inline markdown image** — `![alt](path)` — never an
    HTML `<img>` tag or a reference-style link, and if the file appears more
    than once, *every* embed must be disclosed. (The gate refuses any other
    form so an undisclosed hero can't hide beside a disclosed decoy.)
  - The alt text must carry the label `AI-styled scene`.
  - Directly below the image, a **visible caption** that a reader of the
    rendered page sees (alt text is invisible there). It must contain the
    canonical phrase **`geometry is approximate`** verbatim — the gate keys on
    that fixed phrase, so a paraphrase won't pass; write the full sentence:

    ```markdown
    ![AI-styled scene: the board on a set dinner table](previews/lifestyle-product-hero.png)

    *AI-generated impression for general illustration only — geometry is
    approximate and may not exactly match the printed part; see the studio
    render above and the STL for the true shape.*
    ```
- The tier-1 shot stays on the page as the geometry-true reference; the
  lifestyle shot only augments it — never the hero or the only image —
  giving the reader a general real-world feel for the piece.

### Motion clips (tier-2 video)

The motion sibling of the lifestyle shot, and CI-wired the same way: write
`designs/<name>/motion.conf` (one `<shot> | <prompt>` line, or `<shot> |
seed=<ref> | <prompt>`) and land it on main — the **Lifestyle clip (tier-2,
AI motion)** workflow (`.github/workflows/lifestyle-clip.yml`,
`scripts/lifestyle-clip.sh`) fires on the manifest, animates the seeded shot
image-to-video with the Z.AI Vidu 2 API — a committed tier-1 shot by default, or
a lifestyle still via the explicit `seed=<ref>` field — transcodes the result to
a GIF within the animation budget, embeds it with the disclosure, runs
`readme-gate.sh`, and opens a draft PR to approve.

- **Name `<shot>` after the exact `animations.conf` or `shots.conf` entry it
  restyles** (so `turntable` becomes `previews/lifestyle-turntable.gif`) —
  the clip must sit beside its deterministic counterpart, never replace it.
- The disclosure rules above apply verbatim (inline embed only, `AI-styled
  scene` label, `geometry is approximate` caption) — the gate treats a
  `lifestyle-*.gif` exactly like a `lifestyle-*.png`, judged against the
  animation-GIF budget. Write the caption's motion clause too: the motion is
  illustrative.
- **A clip is doubly cosmetic**: the geometry is an impression *and the
  motion is invented by the model* — it can show a mechanism the print
  cannot perform. The `animations.conf` GIF is the motion-true artifact; a
  clip may only ever augment it, below it on the page.

Product shots follow the same freeze policy as `previews/CAMERAS.md`
cameras, `animations.conf` and `motion.conf`: once reviewers have compared
against a shot, don't silently re-frame it. The freeze lives in the manifest line, so
re-rendering a shot never breaks it — same camera in, same framing out.

Keeping a shot current after a geometry change used to be a manual step in
the design's definition of done, and it failed exactly the way manual steps
do (issue #69: three previews with no generator went stale through a thread
redesign, and every check stayed green). CI now enforces the stamp, not the pixels: `regen`
re-renders the shots of every design in a change's blast radius whose
`previews/.regen-stamp` is missing or stale, and fails the PR — so a shot
whose stamp no longer matches its inputs fails the first PR whose scope
reaches its design (an archived design is reached only by a PR that edits
its own files). The re-render is
yours: run every generator the design's manifests declare, `product-shot.sh`
included, refresh the stamp only after them, and commit it all. The stamp is your claim that the PNG is current; the
judgement about framing is the part no gate can make.

Because renders are reproducible, staleness is *checkable* even though the
gate doesn't check it: re-run the shot on an unchanged design and the PNG
should come back byte-identical (`git status` stays clean). A shot that
moves without a geometry change means something else drifted — the
manifest, the scene code, or the Blender version — and is worth
understanding before committing. Across two different machines, expect a
near-identical but not byte-identical image; that is the CPU-kernel caveat
above, not drift.
