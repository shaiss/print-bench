# privacy-dog-tag — product charter

## The product, in one paragraph

A collar ID tag for an owner who prints their own and does not want every
passer-by reading their phone number and address off their dog. The buyer is
that owner, with a multi-colour printer and a 0.2 mm nozzle. The *user who
must succeed first time, with no instructions* is a stranger holding a lost
dog. The one thing it must do well: **that stranger sees how to reveal the
number at a glance, does it with one finger, and feels it click.**

## Non-negotiables

| # | Constraint | Number | Source | Reopens if |
|---|---|---|---|---|
| N1 | Closed, the tag shows the name and nothing else | no part of a digit shows in the window, no part of an address line is outside the body (`fit-number-hidden`, `fit-address-hidden`) | owner: "I like the privacy idea" | never |
| N2 | How to open it is written on the tag | every instruction ≥ 1.8 mm cap height (`min_cap_h`, asserted per line) | owner: "it also needs to be obvious should someone need to open it" | owner accepts a symbol instead of words |
| N3 | Opening is not hard, and opening shows all of it | door ≤ 4 N, card ≤ 5 N by the model (asserted; defaults 2.3 N and 3.2 N); every digit and every address line fully uncovered (`fit-number-shown`, `fit-address-shown`) | owner: "It should also not be hard" | a field test shows the model is off by more than 2× |
| N4 | The reveal is mechanical and it clicks | door is bistable (rise / thickness ≥ 2.3, ≥ 1 N to open, both asserted) and parks open on its own second rest; card has a detent at each end | owner: "something mechanical that reveals it" | never |
| N5 | Phone number behind the door at the top; address on a pull-tab card that slides into the bottom edge; no phone number on the card | — | owner's redirect ("forget the latch … pull tab … slide into the bottom of the tag") | owner |
| N6 | Nothing comes off in use | card captive (`fit-captive`), door printed in place (`ci.fusecheck`), clip latched (`fit-clip-latch`) | a tag that sheds parts on a dog is litter and a choking hazard | never |
| N7 | Multi-colour, multi-material, 0.2 mm nozzle | lettering as flush colour bodies; TPU bumper; 0.45 mm arches | owner: "take advantage of multi color and multi material … a .2 nozzle" | owner |
| N8 | No supports, every part prints flat | 45° chamfers and V grooves only; printcheck 100/100 on all eight gated parts | repo FDM rules | never |
| N9 | The printed springs stay inside PETG's working strain | arches ≤ 2.6 % at the tight end of their fit; card and clip fingers ≤ 2.0 % (all asserted) | NOTES, decision 4 | a material with measured data replaces PETG |

N2 and N3 are the two no gate can check: only a person who has never seen
the tag can say whether it is obvious and easy. That verdict is a v1 item.

## Out of scope

**Deferred** — a strap mount (the ratchet-cinch strap from the concept
round); a multi-colour 3MF with the filaments already assigned; a size for
collars under 20 mm; QR / NFC on the back; other outlines (bone, disc).

**Never** — a leash point (it is an ID tag; the clip is meant to let go
before a collar would); PLA for the six rigid parts (the arches creep and
crack); a lock, a magnet or a tool to open it (N2, N3); a real phone number
or address committed to the repo (the defaults are placeholders, and stay so).

## v1 — definition of done

- [x] Gate green on both geometry kernels: eight parts 100/100 and
      test-sliced, 21 fit checks and 6 motion sweeps (their negative controls
      included), the fuse check with its fused control.
- [ ] Coupon printed; `pad_squeeze`, `card_gap`, `det_e`, `clip_fit` tuned
      and the values logged in NOTES.md.
- [ ] Someone who has never seen the tag reveals the number in under five
      seconds with no hint (N2, N3).
- [ ] 200 door cycles with no crack, and the door still parks open after a
      night left open.
- [ ] A week on a real collar: the clip has not walked, nothing has come off.
- [ ] The owner approves the shape.

## Product page & shots (art direction)

**Page promise.** A stranger sees only the name; one push shows the number,
one pull shows the address, and the tag itself says how.

**Mechanism honesty.** The default render is the assembled tag, which is a
picture and not a printable part, so the page must also show what comes off
the bed: `plate` (all seven parts as printed), `slider` (the print-in-place
door with its arches free) and `coupon`. The studio shots are one colour
because the shot manifest renders one mesh in one colour; the page says so
and shows the four-colour previews next to them. No AI imagery.

**Shot list — tier 1.**

| Shot | What it sells | View | Look (color / finish) | Pose (`-D`, if any) |
|---|---|---|---|---|
| product-hero | the closed tag: only a name | front 3/4 from the left (-20,60,1.0) | teal `18a5a5`, satin | `part="posed"` |
| product-revealed | both reveals at once | front 3/4 from the right (25,72,1.0) | teal `18a5a5`, satin | `part="posed" door_open=1 card_out=1` |
| contact-sheet | the assembled tag, four ways | fixed 2×2 | preview colours | default |
| plate | as-printed truth: every part on the bed | frozen cameras.conf line | preview colours | `part="plate"` |
| slider | the print-in-place door, arches free | frozen cameras.conf line | preview colours | `part="slider"` |

## Backlog, ranked by user value

| # | Item | Why this rank | Cost |
|---|---|---|---|
| B1 | Print the coupon, tune the four knobs, log a FIELD-TEST | nothing has been printed; every force on the page is a prediction | ~11 g, about half an hour |
| B2 | Cycle and creep test of the door (200 cycles, overnight open) | the one failure that would make the tag useless | the coupon from B1 |
| B3 | Strap-mount variant | the mount the owner liked in the concept round; fits any collar thickness | a derivative: new back plate and a TPU strap |
| B4 | Multi-colour 3MF with filaments assigned | saves the per-part import step, which is the fiddliest part of the print | tooling: `plate.sh` has no notion of bodies within an object |
| B5 | Multi-colour studio shot | the hero would show the product as printed | tooling: `product-shot.sh` renders one mesh, one colour |
| B6 | Small-dog size (tag under 48 mm wide) | the arches need 42 mm of span at this strain | a different arch layout |
| B7 | Firmer hold-open click | 0.5 N expected is the soft spot of the door | a fifth arch (tag 35.6 mm tall) or deeper arches (`plate_t`), decided on the coupon |

## Open decisions

| Question | Blocking? | Assumption if unanswered |
|---|---|---|
| Collar width and thickness? | no | 25 × 3 mm (`collar_w`, `collar_t`) |
| Printed clip, or the strap mount from the concept? | no | printed clip (NOTES, decision 9) |
| Colours? | no | teal body, white lettering, orange door and tab, black digits; TPU bumper as its own job |
| Is `privacy-dog-tag` the name? | no | yes |

## Decision log

| Date | Decision | Reason |
|---|---|---|
| 2026-12-13 | Concept A chosen: sliding privacy door on a snap arch | owner |
| 2026-12-13 | Address moved to a pull-tab card in the bottom edge; no flip-up, no phone number on the card | owner's redirect |
| 2026-12-13 | Mount built as a printed click-on clip, not the ratchet strap | all-rigid, one material, no threading; strap deferred to B3 and flagged to the owner |
| 2026-12-13 | Door parks on the arches' own second rest, no stop | an arch held against a stop stays loaded and creeps |
| 2026-12-13 | Digits 2.9 mm instead of 3.2 mm, 0.7 mm sill below them | reading angle from below went from about 9° to about 15° |
| 2026-12-13 | Colour bodies kept out of `ci.parts`, proven by `fit-ink` instead | a glyph-only body is all thin wall to printcheck |
| 2026-12-13 | Force limits asserted (door 1 to 4 N, card ≤ 5 N) and hidden / shown checks added to the fit gate (N1, N3, N4) | a non-negotiable should fail the render, not wait for a reviewer |
| 2026-12-13 | Arch lean (`arch_bias`) set to 0; door model corrected for the stem against a finite-element run (`arch_fe.py`) | the lean cost two thirds of the hold-open force, and the stem alone already makes every arch snap the same way |
| 2026-12-13 | Coupon tray floor made as thick as the shell's skin; gussets in the frame's top corners with push-out holes under them | the tray should lean like the shell does, and the old push-out hole pushed on the springs |
