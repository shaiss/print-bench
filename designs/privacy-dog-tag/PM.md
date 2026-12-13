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
| N1 | Closed, the tag shows the name and nothing else | no part of a digit shows in the window, also where the door settles shut at the loose end of the fit; no part of an address line is outside the body (`fit-number-hidden`, `fit-number-hidden-loose`, `fit-address-hidden`) | owner: "I like the privacy idea" | never |
| N2 | How to open it is written on the tag | every instruction ≥ 1.8 mm cap height (`min_cap_h`, asserted per line) | owner: "it also needs to be obvious should someone need to open it" | owner accepts a symbol instead of words |
| N3 | Opening is not hard, and opening shows all of it | door ≤ 4 N at the tight end of the pad fit, card ≤ 5 N by the model (asserted; defaults 2.0 N and 3.2 N); every digit and every address line fully uncovered (`fit-number-shown`, `fit-address-shown`) | owner: "It should also not be hard" | a field test shows the model is off by more than 2× |
| N4 | The reveal is mechanical and it clicks | across a pad-fit window of at least ± 0.05 mm the door is bistable, needs ≥ 1 N to open, holds open with ≥ 0.35 N (rigid-wall model) and parks on its own second rest with the digits clear (all asserted); card has a detent at each end | owner: "something mechanical that reveals it" | never |
| N5 | Phone number behind the door at the top; address on a pull-tab card that slides into the bottom edge; no phone number on the card | — | owner's redirect ("forget the latch … pull tab … slide into the bottom of the tag") | owner |
| N6 | Nothing comes off in use | card captive (`fit-captive`), door printed in place (`ci.fusecheck`), clip latched (`fit-clip-latch`) | a tag that sheds parts on a dog is litter and a choking hazard | never |
| N7 | Multi-colour, multi-material, 0.2 mm nozzle | lettering as flush colour bodies; TPU bumper; 0.45 mm arches | owner: "take advantage of multi color and multi material … a .2 nozzle" | owner |
| N8 | No supports, every part prints flat | 45° chamfers and V grooves only; printcheck 100/100 on all eight gated parts | repo FDM rules | never |
| N9 | The printed springs stay inside PETG's working strain | arches ≤ 2.6 % mid-snap (the stem's tip included) and ≤ 2.0 % parked, at the tight end of their fit; card and clip fingers ≤ 2.0 % (all asserted). Printed PETG yields at 3.1 – 5.9 % | NOTES, decision 4 and "Strain limits" | a material with measured data replaces PETG |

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
      test-sliced, 29 fit checks and 3 motion sweeps (each with its negative control
      included), the fuse check with its fused control.
- [ ] Coupon printed; `pad_squeeze`, `card_gap`, `det_e`, `clip_fit` tuned
      and logged in NOTES.md with the real collar's width × thickness, the
      mud-and-dry check and the dusk torch check.
- [ ] Someone who has never seen the tag reveals the number in under five
      seconds with no hint (N2, N3), and which control they touch first,
      the door bar or the ADDRESS tab, is logged (Drik, review round 8).
- [ ] 200 door cycles with no crack, and the door still parks open after a
      night left open.
- [ ] A week on a real collar, after a 30-second twist check (flex the
      collar hard both ways under the tag: no play, no whitening at the
      rail roots; Drik, review round 4): the clip has not walked, nothing
      has come off, the clip still holds a firm tug on the tag at the end of
      the week (Drik, review round 8: the clip is the one part whose quiet
      failure loses the dog's ID; Jane, review round 8: a mount that loosens
      is a lost tag), ADDRESS on the tab still reads, the dog's coat is noted
      and the card's mouth, the gaps round the grip pad and the open window
      above the closed door, where the bar travels, are checked for packed
      fur (Drik, review round 5), as is the channel between the collar and
      the tag, where packed fur would wedge the clip's V-nosed edges in the
      rail grooves (Drik, review round 7), and every time the door was
      found open or snagged is logged, beside the times a person opened it
      and a rough daily count of the dog's scratches at the tag, shakes and
      rolls (Drik, review round 2: a scratching dog loads the grip pad
      thousands of times a year), with one word a day for which way the tag
      was facing, front out or back out (Drik, review round 6: the dog, not
      the stranger, supplies nearly every load cycle).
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
| B1 | Print the coupon, tune the four knobs, log a FIELD-TEST: the real collar's width and thickness, the forces felt, where the door parks (and whether bare eyes tell parked-in-span from parked-out on the first try, at bench distance and again from across the room, in the light the tuning is really done in; if not, a drop of paint in the notch span); read every coupon piece's engraved label by bare eye once, before tuning, and if one will not read, photograph it and zoom in before calling it unreadable (Drik, review round 10; one that still will not read is coupon-label geometry for B8's round); with the coupon's slider pressed into its tray, door shut and again parked open, shake it by your ear and log any buzz and where it comes from (Drik, review round 9: the slider in its tray is the coupon's door assembly, and no coupon step listens to it yet, the clip's rattle in the rail piece being step 3's; the coupon's card head is held down only by your finger, and in the tag the address card floats in its pocket by design, so the tag's own rattle listen stays the one after the mud below); log the slicer, its wall generator and line widths, and whether its preview showed each arch as two clean lines (only PrusaSlicer has been checked: Arachne is clean there, and Classic only with both wall widths and the first layer at 0.24 or 0.25 mm); log the bed and first-layer temperatures, whether the printer's door and lid were shut, and whether any arch lifted or curled mid-span on the first layer (if one did: re-level, then a warmer bed and first layer, then a draft shield where the slicer offers one, which stands outside the frame's closed ring and so cannot reach the 0.45 mm gaps; the README names a temperature or a shield only once the coupon has shown it); then smear the tag with mud worked through with a pinch of the dog's own shed fur, let it dry and check the door and card still work, whether SLIDE / UP and ADDRESS still read on a one-colour print, and whether the digits still read after one thumb-wipe, the way a stranger would clean them (if not, file a deeper cut, a raised hint as Jane suggested in review round 2, or a stroke floor near 0.5 mm as she suggested in round 3, as a backlog item; whatever it changes, the fill-the-digits line stays as loud as it is now); then rinse it, listen for a rattle and look for a ghost of the digits (the well floor and the door's inner face, door open and shut, and the closed face's gap edges); optionally dunk it wet and freeze it, and check it thaws free; pull the address card a few millimetres, let go, and check that no address line peeks past the body; and rake a phone torch across the closed face at dusk, held by someone who does not know the number, to see whether any digit glints through the door's gaps; then put it on a real dog and have a tall person read the number standing, not crouching, with the dog moving and once with a cold or gloved finger, noting which way a first-timer's first push goes (if it goes sideways, the candidate fixes are fatter chevrons, or a cue on the grip pad itself, a chevron at its top or its upper ridge row only, since the pad is symmetric up and down today), and give it to a curious ten-year-old for two minutes to see where the door ends up | nothing has been printed; every force on the page is a prediction, the collar size is assumed, and dirt and glancing light are the two leaks no gate can see (Drik, review round 1); a standing reader looks down past the 30° the grip pad allows, and a click that is fun to press gets played with (Drik, review round 2); the halfway card, the mud ghost, the rattle and the stranger's real conditions are the round-3 checks (Drik); the door bar reads sideways while the words say up, and the gauge is a shadow read on a one-colour coupon (Drik, review round 4); fur is the contaminant the dog supplies, the grip pad itself gives no up-cue, and the coupon's labels are read by shadow on a one-colour print (Drik, review round 5); each arch's first layer is a 0.45 mm two-line wall on the bed, where no brim is allowed (Jane, review round 5); a torch held by someone who knows the number sees it whether or not it shows, and the gauge gets read in the garage's light, not the bench lamp's (Drik, review round 6); the wall generator decides whether each arch prints as two clean lines, and only PrusaSlicer has been sliced (measured, review round 6); a lost dog on a wet day is a muddy dog, and a thumb-wipe pushes dried mud into one-colour digits (Drik, review round 7); an owner takes off a collar tag that rattles (Drik, review round 9) | ~12 g and about 4½ h for the first coupon on the 0.2 mm nozzle (budget the half-day), then about 40 min to reprint the slider, 50 min for the pocket and card head and nearly 2 h for the rail piece and clip; tune all three steps in a day, then leave the door open overnight |
| B2 | Hold-closed robustness: make the closed door harder to knock or snag open, and go through the other snag levers: the grip pad, the slider's ends standing proud of the face, the ADDRESS tab at the bottom edge (its rigid outer corners are the one feature outside the tag's soft outline: a larger outer-corner radius, or the bumper standing proud of the tab, Jane, review round 10; if the tag can be mounted upside down, the tab then sits at the top edge, where it snags most, Drik, review round 10, a hunch NOTES settles), and the clip's two pinch ears on the tag's back, at the clip's end (Drik, review round 7) | the closed state is what the tag spends its life in, its daily operating mode, not polish: when B1's numbers land, they go here first (Drik, review round 3); a door knocked open shows the number to everyone until someone notices; it needs about 1.7 N on a print (about 1.5 at the loose end of the fit) on the grip pad's edge (Drik, review round 1, promoted from B7) | first, the guard that is already there: the TPU bumper's lip stands 0.2 mm above the pad and its ridges, so a tag face down on a floor rides on TPU, though a paw, a twig or a finger still reaches the pad (Drik, review round 6); then the options: shield the pad's lower edge, a detent at closed, or a stiffer door (`plate_t`, a fifth arch); for the ADDRESS tab, a TPU tab guard printed in the bumper's job, which guards only a tag that carries the optional bumper (Drik, review round 9); decide after B1's numbers; a firmer closed door must stay inside the asserted open-force window (≥ 1 N, ≤ 4 N at the tight end of the pad fit): harder to knock open must not become harder to open (PM triage, review round 2) |
| B3 | Cycle and creep test of the door (200 cycles, overnight open); afterwards check that SLIDE / UP (under the door's path), MY NUMBER (on the grip pad) and the address card's face, I LIVE AT and the address lines, still read (Drik, review round 10: the card is handled on every read and rides its rails with the dog's vibration between reads); after the overnight, check where the shut door comes back to as well as the click, and in the first FIELD-TEST add a month on the collar: log how often and for how long the door was found open, and any hot day or car, then click it open and let go (it must stay open) and push it shut (the bar right down, no sliver of window below it) (Jane, review round 10) | the one failure that would make the tag useless; 200 cycles is about one busy month of dog-park attention (Drik, review round 3); parked open the arches carry about 1.3 % strain and PETG relaxes faster warm, and by the model a set lifts the shut rest toward showing the window as it weakens the click (NOTES, Use) | the coupon from B1 |
| B4 | Multi-colour 3MF with filaments assigned | saves the per-part import step, which is the fiddliest part of the print | tooling: `plate.sh` has no notion of bodies within an object |
| B5 | Multi-colour studio shot | the hero would show the product as printed | tooling: `product-shot.sh` renders one mesh, one colour |
| B10 | A glow-in-the-dark or retroreflective TPU bumper: one README line and one shot, beside B5 (ranked here, numbered last so the earlier numbers keep their references) | being found at night is the product's one priceless session, and nothing on the tag catches a torch at thirty feet; the bumper carries no load, so it is the free home for it (Drik, review round 10) | only after a real print shows the filament works: the page says nothing has been printed, so it does not recommend an untested filament effect; the shot rides B5's tooling |
| B6 | Strap-mount variant | the mount the owner liked in the concept round; fits any collar thickness. Demoted (Drik): the clip only moves when the collar is washed or swapped | a derivative: new back plate and a TPU strap |
| B7 | Small-dog size (tag under 50 mm wide) | at the default 2.9 mm digits the arches need about 45 mm of span at this strain (51.2 mm passes, 51.1 is refused); 50 mm already works with 2.6 mm digits, and 48 mm is refused even at 2.4 mm; if B1 measures the real collar narrower than 20 mm, the deferred size for collars under 20 mm goes back to the owner as a scope call, and if it is taken this item moves above B4 and B5: on a small dog a 52 mm tag is a chest plate (Drik, review round 5) | a different arch layout |
| B8 | A dovetail slice on the coupon beside the clip rails, the next time the coupon changes | `dt_fit` is one of the two fits the coupon does not test; today a back plate that will not slide home is a small reprint with `dt_fit` +0.05 (Jane, review round 2) | new coupon geometry, its fit checks and body count |
| B9 | A camera on the clip's ear side, as a new line, when the clip or its page section next changes; that edit also adds to the `clip-out` caption that the ears are pinched first, then the clip slides out (Drik, review round 5) | the two pinch ears are never both clearly in frame, but they are findable by feel and the words are clear (Jane, review round 4) | one cameras.conf line |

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
| 2026-12-13 | Mount built as a printed click-on clip, not the ratchet strap | all-rigid, one material, no threading; strap deferred to B3 (now B6) and flagged to the owner |
| 2026-12-13 | Door parks on the arches' own second rest, no stop | an arch held against a stop stays loaded and creeps |
| 2026-12-13 | Digits 2.9 mm instead of 3.2 mm, 0.7 mm sill below them | reading angle from below went from about 8° to about 14° (at the 2.2 mm slider) |
| 2026-12-13 | Colour bodies kept out of `ci.parts`, proven by `fit-ink` instead | a glyph-only body is all thin wall to printcheck |
| 2026-12-13 | Force limits asserted (door 1 to 4 N, card ≤ 5 N) and hidden / shown checks added to the fit gate (N1, N3, N4) | a non-negotiable should fail the render, not wait for a reviewer |
| 2026-12-13 | Arch lean (`arch_bias`) set to 0; door model corrected for the stem against a finite-element run (`arch_fe.py`) | the lean cost two thirds of the hold-open force, and the stem alone already makes every arch snap the same way |
| 2026-12-13 | Coupon tray floor made as thick as the shell's skin; gussets in the frame's top corners with push-out holes under them | the tray should lean like the shell does, and the old push-out hole pushed on the springs |
| 2026-12-13 | Review round 1: door model refitted in the printed frame, the pad-fit window derived and asserted (± 0.05 mm at least), the stem's tip counted (× 1.25 strain); tag 48 → 52 mm wide, slider 2.0 → 2.2 mm | an independent finite-element check showed the old window's loose end held open with 0.34 N, not 0.5, and the peak strain was 2.7 % at nominal; 52 mm is the round width above the narrowest that meets the strain caps with the window (51.2 mm; 51.1 is refused) (NOTES, decisions 4 and 21) |
| 2026-12-13 | Hold-closed robustness promoted to B2, strap mount demoted to B6 | Drik: the closed door is the daily state; the clip moves a few times a year |
| 2026-12-13 | Review round 1 triaged: 16 findings landed, 2 queued (address-tab snag → B2, hint depth → B1) | PM triage on f258e68 |
| 2026-12-13 | Review round 2: two landed items changed on evidence. Coupon times now come from the slicer (4 h 31 min for the first coupon, then only the piece under test), not "half an hour a round". The slider's seam is painted onto the frame's straight walls with Aligned or Nearest, not Back | a slice gave 4 h 31 min, and showed Rear/Back starting all 108 arch-bay loops on an arch root (Jane, round 2) |
| 2026-12-13 | The coupon is scoped to the fit; a 0.6 mm colour test of the shell and number card comes before the colour plates | the coupon prints in one colour and cannot show the inks (Jane, round 2) |
| 2026-12-13 | Review round 2 triaged: 9 findings, 5 act-now (all landed), 4 queued into B1 and the v1 checklist, none declined | PM triage on 7805ff4 |
| 2026-12-13 | Review round 3 triaged: 27 findings, 8 act-now (landed: dry the PETG, zoom the one-colour preview, budget the coupon's half-day, "nothing meant to jingle", let an iced door thaw, post-reveal open recorded as meant, a new park-gauge camera, B2's framing), 4 queued into B1 (the halfway card, the mud ghost and rattle, the stranger's real conditions; the deboss stroke floor's geometry half joins B1's one-colour contingency), 15 agreements with nothing to change | PM triage on 2b8b151 |
| 2026-12-13 | Review round 4 triaged (attended re-run: the automated triage posted no ruling; it later ruled round 4 on 9305e3a with the same counts, filing the click video as an agreement rather than outside this PR): 21 rulings, 5 act-now (landed: mouse ears on both cards, an arch-root close-up camera, the gauge photos' preview-colour clause, `coupon-gauge-sight` frozen, the `dt_fit` row kept), 6 queued (three into B1: the bar's sideways read, the bare-eye park read, the loud fill-the-digits line; the collar-twist pre-check into the v1 week; the lettering-wear reads into B3 and the v1 week, SLIDE / UP and MY NUMBER after the cycles and ADDRESS after the week; the clip-ear camera as B9, lowest) plus the `dt_fit` coupon piece as B8, 10 declined (8 agreements, 1 factually wrong, 1 outside this PR) | PM triage on 41c5810 |
| 2026-12-13 | Review round 5 triaged (attended; the automated triage on 9305e3a re-ruled round 4 and ruled no round-5 finding): 18 rulings, 4 act-now (landed: the tag's print time from a slice at the design's settings, the one-card update story, a prime-tower check with the purge kept in the tower, `arch-root` frozen), 6 queued (four into B1: fur in the mud and at the end of the v1 week, a candidate up-cue on the grip pad, the coupon's labels read by eye, the arches' first-layer log and its levers, with the coupon paragraph's "one thin line" fixed now; B7's 20 mm collar trigger, a scope call for the owner; the `clip-out` caption into B9), 8 declined (5 agreements, 1 already on the page: smooth PEI for the cards, 1 in part: flush into object or infill, whose tower-cap half joins the prime-tower check, 1 outside this PR) | PM triage on 9305e3a |
| 2026-12-13 | Review round 6 triaged: 20 rulings, 3 act-now (landed: the bumper's lip above the grip pad, in the parts table and Honest limits, with its B2 half as the guard already there; the 0.2 mm nozzle swap and PETG's clog risk in Honest limits; and the wall-generator step in the slider's preview check, landed as measured rather than as ruled (the ruling: Classic, then walls at about 0.22 mm): a PrusaSlicer 2.7.2 slice of the slider gives two clean lines per arch under Arachne and a gap-fill line down every arch under Classic at 0.22 mm, so the page puts Arachne first and Classic with both wall widths and the first layer at 0.24 or 0.25 mm as the fallback, says to leave thin-wall detection off, and B1 logs the slicer, its wall generator and line widths, and what its preview showed), 4 queued (the dog's scratches, shakes and rolls and the tag's facing into the v1 week; the torch held by someone who does not know the number and the gauge read across the room into B1), 13 declined (11 agreements, 1 already on the page: the crayon, 1 already queued: the rattle) | PM triage on 0fe929e; the wall-generator reversal rests on a PrusaSlicer 2.7.2 slice (NOTES, Print settings) and was confirmed by the round-7 triage on b692787, which withdrew the Classic-first half of its ruling |
| 2026-12-13 | Review round 7 triaged: 17 rulings, 3 act-now (landed: the reveal GIF's caption says the door snaps between two rests and will not stay half-open; the coupon and the six rigid parts on the same printer, nozzle, flow calibration and brand of dried PETG, or the whole coupon again, tray included (ruled as the same dried spool; landed as the same brand, since the colour plates run several spools); shallow or fuzzy coupon values mean an over-squished first layer, fixed with the Z offset or the flow and a fresh coupon, never elephant-foot compensation, ruled only as "fix that" and named by checking the line against the page), 3 queued (the digits read after a stranger's thumb-wipe of dried mud into B1; the clip's pinch ears into B2's snag levers; packed fur in the collar channel into the v1 week), 11 declined (10 agreements, 1 already queued: reading the coupon's mark) | PM triage on b692787 |
| 2026-12-13 | Review round 8 triaged (attended; the automated triage on e483f1c ruled the round-1 pair and no round-8 finding, and its proposed log row, that rounds 2–6 have no reviewer posts, is wrong and not committed): 14 rulings, 3 act-now (landed: the first-layer line-width field named for Bambu Studio and Orca; shallow lettering despite a clean preview means a first layer gone down too wide, its line width first, then the Z offset or the flow; the coupon-to-parts total in What you get), 3 queued (the first touch logged in the stranger test; a firm tug at the clip at the end of the v1 week; Jane's loosening mount, first read by the same tug, with her clamp half declined because the strap is not clamped), 8 declined (7 agreements, 1 already queued: whether the tag always faces out, which the v1 week's facing word decides) | PM triage on e483f1c |
| 2026-12-13 | Review round 9 triaged (the reviewers titled it round 8; it is the pair on ee64a68, the earlier pair having been ruled by the attended round-8 triage): 17 rulings, 6 act-now (landed: the flat-strap line in Honest limits, with the play a 19 mm collar has at the default width; the dog-size sentence; the assembly steps' check for each card, since the file does not key the number card and keys the address card only end for end, measured: the number card fits the shell any way round and only one way lets the address card lie flat, and the address card goes in lettering up unchecked; ears from the start on the coupon's tray and pocket piece, as ruled, and on its card head too, cut from the address card; taking the slider off the bed, landed as measured rather than as ruled: cool, flex the sheet, a blade only from the grip-pad end, since the door bar and stem hold about 2.5 times the frame's bond and a blade under the side wall pulls the door through the arches; filled-in coupon values, landed as measured rather than as ruled (ruled: gap fill to Nowhere): a PrusaSlicer 2.7.2 slice puts no line, gap fill included, in any engraved groove, so gap fill stays on and the fix is the squash fix already there), 3 queued (a TPU tab guard in B2's options, printed in the bumper's job; a by-ear shake of the coupon's slider in its tray into B1, landed for the coupon's door assembly, which no coupon step listens to yet, since the coupon is not one assembled object; the blank back to the v1 week's facing word, recorded in NOTES as meant, since on a flat collar the back faces the dog), 8 declined (7 agreements, 1 already on the page: the crayon) | PM triage on ee64a68; the two landings that differ from the ruling rest on a slice and the file (NOTES, Print this first for the slice, Print settings for the bed removal), for the next triage to confirm |
