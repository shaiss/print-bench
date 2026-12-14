# privacy-dog-tag — engineering notes

## Goal

A collar tag that shows a passer-by only the dog's name. The phone number is
behind a small door that clicks open on printed snap arches, and the address
is on a captive card that pulls out of the bottom edge; both moves are written
on the tag and take one finger. It clips to the collar with a printed latch,
and is made for a multi-colour printer with a 0.2 mm nozzle.

## Given / assumed measurements

| Quantity | Value | Status |
|---|---|---|
| Phone number behind a door on the front; address on a pull-out card at the bottom | — | given |
| The reveal is mechanical, obvious to a stranger, and not hard | — | given |
| Multi-colour and multi-material print | — | given |
| Nozzle | 0.2 mm | given ("we could use a .2 nozzle") |
| Layer height | 0.1 mm | assumed (what a 0.2 mm nozzle normally runs) |
| Collar width | 25 mm | **assumed** — asked, not answered yet (`collar_w`) |
| Collar thickness | 3.0 mm | **assumed** (`collar_t`) |
| Colours | teal body, white cards, orange for the two things that move, black digits, a dark TPU bumper | **assumed** |
| Rigid material | PETG | assumed (the door, the card's detents and the latches are springs) |
| Name, number, address | `MAX`, `555-123-4567`, `42 MAPLE STREET` / `SPRINGFIELD` | placeholders |
| Mount | a printed clip behind the collar | **my choice**, see decision 9; the concept sketch showed a ratchet strap |

Nothing here has been printed. Every force and strain below is a prediction.

## The stack

Seven parts. Everything loads into the shell from the back and the back plate
closes it. Depths are measured from the front face.

| Depth (mm) | What is there |
|---|---|
| 0 – 1.0 | shell skin: the name is set into its front face; the door window is cut through it |
| 1.0 – 3.2 | slider: frame, four snap arches, door. The moving parts are 1.4 – 3.2, so they run 0.4 clear of the skin |
| 3.2 – 4.2 | number card: digits and the SLIDE / UP hint on its front |
| 4.2 – 5.4 | address pocket, formed by rails on the back of the number card; the 1.0 mm address card floats in it |
| 5.4 – 5.6 | spare depth, so the back plate always slides home |
| 5.6 – 7.2 | back plate, dovetailed into the shell on three sides |
| 7.2 – 12.9 | the two collar rails: 3.4 mm tunnel for the collar, 1.8 mm clip, 0.5 mm of rail over the clip |

Body 52 × 33 × 7.2 mm, 12.9 mm at the rails, 55.2 × 36.2 mm with the bumper.
The six rigid parts weigh about 15.5 g in PETG (shell 3.2, slider 1.6, number
card 1.9, address card 1.8, back plate 4.5, clip 2.5), the TPU bumper 1.7 g.
(The first version was 48 mm wide and 7.0 mm thick; decision 21 says why it
grew.)

## Key decisions

1. **A rigid shell printed face down, with flat plates stacked inside it.**
   Each part is a flat print with no supports. The name and both cards'
   lettering lie in the face on the bed, which is the crispest face a printer
   makes and confines the colour changes to the first four layers. The
   mechanism is its own part, so a door that does not click is a 40-minute
   reprint, not a new tag.

2. **The door is a print-in-place bistable slider.** Four pre-curved arches
   tie the door's stem to the frame. As printed the door is closed and the
   arches are stress-free; pushed up, they snap through and park the door
   open. The arches are 0.45 mm thick (two perimeters of a 0.2 mm nozzle),
   1.8 mm deep, 46 mm long. That thickness is the reason for the nozzle: a
   snap arch's strain goes with thickness × rise / span², the span is fixed by
   the tag's width and the rise by how far the door must travel, so 0.45 mm
   is the thickest arch that stays under the strain limit (decision 4).
   `arch_t = 0.5` is refused at this tag size.

3. **The arch is generated inline, on the library's shape function.**
   `lib/compliant.scad` supplies the cosine shape (`bistable_arch_y`) and the
   root fillet (`root_fillet_2d`), but its arch module refuses anything
   thinner than 0.8 mm (a 0.4 mm-nozzle floor), so the 0.45 mm band is drawn
   here with the same guards restated for this nozzle: span / rise ≥ 10,
   root fillet ≥ 0.5 t, an even sample count. In place of the library's
   rise / t ≥ 2.3 it asks for 3.5 to 7.3, the range the door's spring model
   was fitted over ("The snap door in numbers").

4. **Strain is capped at 2.6 % mid-snap and 2.0 % parked, at the tight end
   of the fit, and closed is stress-free.** Printed PETG yields at 3.1 to
   5.9 % depending on the brand ("Strain limits" below), so 2.6 % is 84 % of
   the lowest figure for a moment, once per click, and 2.0 % is two thirds of
   it for as long as the door is left open. Both include the stem's tip
   mid-snap (decision 8). At the defaults the arch sees 2.3 % for a moment
   mid-snap and 1.3 % while parked open; at the tight end of the pad fit
   (decision 6) 2.6 % and 1.4 %. Closed is the state the tag spends its life
   in, and it is the as-printed shape (exactly so with the pads line to
   line; at the tight end of the fit the shut door sits on its down-stop
   at about 0.12 %, see "Use"). The door is not meant to be stored
   open: PETG creeps (see "Use"). The cap sets the width: with 2.9 mm digits the file
   takes down to 51.2 mm and refuses 51.1, and 52 mm is the round width above
   that.

5. **The door parks on the arches' own second rest, not on a stop.** The
   digits are clear from 4.3 mm of travel, the arches are sized to park at
   5.16 mm with the pads line to line, and the hard stop (the stem meeting
   the frame) is at 5.9 mm. An arch held against a stop short of its second
   rest stays double-bowed, at about 1.4 times the strain of a parked one, so
   nothing stops the door in between on purpose. The pad fit moves where it
   parks: the file asks that it park at least 0.2 mm past 4.3 and at least
   0.1 mm short of 5.9 anywhere in the window (it parks at 4.70 to 5.69).
   Past 5.9 the stem is on the frame, and the frame is backed by the shell
   there, so over-travel loads plastic in compression, not the arches.

6. **Anchor pads, and one tuning knob (`pad_squeeze`).** A snap arch pushes
   its abutments apart: about 2.1 N per arch at the moment it snaps, so
   roughly 8.5 N on each side wall for an instant and about half that while
   parked open. If the abutments give, the arch behaves as if it had less
   rise: it parks short, clicks weaker, and past about 0.11 mm per side it
   stops holding open at all (the model's push to close reaches zero there;
   the file's guards keep the fit inside −0.056). So the slider's frame carries a pad on each
   side, level with the arches, that bears on the shell wall, and the shell's
   skin ties the two walls together. The thrust acts 1.8 mm behind the middle
   of that 1 mm skin, so the walls lean out a little: by hand calculation
   about 0.02 mm per side at the snap and half that parked. That is inside
   the fit's tolerance, and it is counted in the forces to expect ("The snap
   door in numbers"). The pads are drawn line to line with the wall. Whether
   they print 0.05 mm proud or shy is the one thing only a printer can say,
   and it moves everything: from 0.056 mm shy to 0.077 mm proud per side the
   door opens at 1.7 to 2.3 N, holds open with 0.35 to 0.96 N and parks at
   4.7 to 5.7 mm. That band is the **pad-fit window**, and the file works it
   out from the model and refuses a design whose window is narrower than
   0.05 mm either way (`pad_tol`): at the loose end the door must still take
   `door_hold_min` (0.35 N, taking the walls as rigid; their give takes about
   0.1 N off) to push shut and park with the digits clear, at
   the tight end the arches must stay under both strain caps and the door
   short of its stop. That is why `pad_squeeze` exists and why the coupon
   gauges it. The file echoes what the door does at the `pad_squeeze` chosen
   and how far off the printer may then be; it refuses more than ± 0.15 mm.

7. **All four arches snap the same way, and it is the stem that makes
   them.** Mid-snap an arch is double-bowed, and a free arch can bow either
   way: shoulders ahead of its centre or behind it. Neighbours 2.6 mm apart
   that chose differently would touch. Here the middle 2.4 mm of every arch
   is part of the stem, and a finite-element run of the arch as drawn
   (`arch_fe.py`) shows that this alone settles it: the shoulders go first,
   and it takes a shape error of about 0.05 mm the other way to change that.
   The clearance above the top arch is sized for it.
   The first version of this file also built a deliberate lean into the
   printed shape (`arch_bias`, 0.08 mm, flattening the shoulders) "to make
   sure". The same run shows what that would cost on the arch as it is now:
   1.59 N to open and 0.22 N to hold the door open, against 2.01 N and
   0.63 N without it. It is now 0. A lean the other way raises both forces,
   but only up to the point where the arch no longer knows which way to go
   (0.05 mm: at 0.06 the centre goes first), so that is not used either.

8. **The door is guided by its arches, not by rails, and the stem tips a
   little mid-snap.** The stem ties the four arch centres together and the
   door bar's ends run in the frame with 0.35 mm a side. The first version
   said the stem could not rotate. It can: nothing holds it square but the
   arches, and mid-snap, when they are double-bowed and soft to a twist, it
   would tip about 1.4° if nothing stopped it (about 2° at the tight end of
   the fit). The door bar's ends stop it first: 0.35 mm over the 19 mm from
   the bar to the arches is about 1°. That costs strain, not function: with
   the stem free to tip the peak strain rises by a factor of 1.25 (a model of
   all four arches on one rigid stem, in `arch_fe.py`, which does not model
   the bar's ends, so the real factor, with the tip stopped near 1°, is
   lower). The file carries the 1.25 (`arch_twist`), which errs high. The forces and the parking position do
   not change, and a push off centre cannot wedge the bar. Nothing was added
   to stop the tip: a guide close enough to matter would need a print-in-
   place clearance under 0.1 mm.

9. **The mount is a printed clip, not the ratchet strap in the sketch.** The
   collar lies between two grooved rails on the back plate; a flat clip
   slides in from the side behind the collar, its V-nosed edges in the
   grooves, until two fingers latch. Pulling the tag off the collar loads
   those edges along about 24 mm each, not the latch; pinch both ears to release
   (one alone does nothing). Chosen because it is two rigid flat prints, has
   no free end to chew, does not jingle, and can be checked by the same
   boolean gates as the rest. What it costs: it fits one collar thickness, it
   adds 5.7 mm of depth, and it is a slide-and-latch, not a cinch.
   Alternatives not built: two zip ties through slots (ugly, but the
   strongest); a TPU ladder strap with a printed pawl (the closest thing to
   the sketch: adjustable, but TPU creeps under a set load and the strap
   needs its own material on the plate); a belt-style slide with two slots
   (the collar has to come off the dog to thread it).
   Strength, by hand and untested: under a straight pull the 45° flanks wedge
   the rails apart like two cantilevers, and the back plate's dovetail does
   the same to the shell walls. With 15 MPa across the layers that is of the
   order of 200 N before a rail root or a dovetail lip breaks and about
   100 N before anything yields; there is no notch factor in those numbers,
   so read them as ± 50 %. Sliding the clip out without pinching is the
   weaker direction: each hook bears 1.3 mm off its finger's axis, and a
   finger starts to yield at roughly 25 N, 50 N for the pair. In service only
   friction pushes that way. It is an ID tag mount, not a leash point, and it
   lets go before a collar does.

10. **The address card is captive and clicks at both ends.** Its head is
    wider than its body: two shoulders meet stop blocks on the number card
    after 14.1 mm (3 mm² of shear per side), and two fingers in the head
    carry bumps that drop into notches at "home" and at "out". Different
    flank angles make it easier to push home (40°) than to pull out (50°).

11. **The back plate slides up into a three-sided 45° dovetail and locks on
    two pawls.** The pawls are rooted above their teeth, so a load that tries
    to slide the plate back out puts them in compression and drives the teeth
    in. Press both teeth in to open the tag. The dovetail lips stop where the
    corner arcs would leave less than 0.8 mm of shell behind them.

12. **A TPU bumper with a lip prouder than the door.** The lip stands 1.0 mm
    off the face; the door's grip pad and its ridges stand 0.8 mm. Laid face
    down or dragged across a floor, the tag rides on TPU and the pad cannot
    be rubbed open. The bumper carries no load; the tag is complete and
    locked without it.

13. **Lettering is DejaVu Sans regular, thickened in the model.** The regular
    cut is the one face present everywhere this file is rendered (desktop,
    CI, and the product site's in-browser configurator, which ships no bold),
    and OpenSCAD 2021.01 substitutes a missing face without a warning. So the
    strokes are grown here with an offset instead. How far depends on the
    size: whatever is added to a stroke comes out of the gaps inside the
    letter, and at 3 mm a full bold closed the mouth of the 5 to 0.22 mm.
    Lettering of 5 mm and up gets the full bold; below that it is thickened
    only as far as leaves 0.4 mm gaps, and a label too small for 0.45 mm
    strokes and 0.4 mm gaps splits the shortfall. Letter spacing opens up to
    match. Nothing is auto-shrunk below a 1.8 mm cap height (`min_cap_h`):
    the model refuses and says which text. The two hints share one size, and
    so do the address lines.

14. **The digits stand 0.7 mm clear of the window's lower edge (`sill_m`).**
    They lie 3.2 mm down a well (1 mm of skin, 2.2 mm of slider). Seen from
    below, the window's edge hides their feet; with the first margin of
    0.4 mm that started 8° off square, which is how a tag lying on a palm is
    normally looked at. 0.7 mm makes it 14°. It was paid for in digit height
    (2.8 mm caps, was 3.1), not in travel: the door's travel sets the arch
    strain and has no slack. From above, the corner of the parked door's grip
    pad is what limits the view, at about 30°.

15. **First-layer relief is modelled (`foot`), except at the flexure roots.**
    The bed-face edges of every fitted part step in 0.2 mm over two layers,
    so elephant's foot cannot close a fit and the slicer's compensation can
    stay off (it would thin the arches). Where an arch roots in the frame,
    the frame keeps its full section down to the bed: the relief would
    otherwise leave the root fillet hanging clear of the wall for two layers,
    which is a notch at the root of a spring.

16. **Colour bodies tile each part exactly.** Every ink is a 2D drawing on
    one face, 0.4 mm deep. A part's base colour is the solid minus its inks,
    each ink is the solid intersected with its volume, so the bodies cannot
    overlap or leave a gap, and `fit-ink` checks it. The gated parts are the
    engraved (`deboss`) versions, because pockets are the harder geometry to
    print and a glyph-only body is all thin wall to printcheck by design.

17. **The default export is the print plate.** `part = "assembly"`
    previews the tag assembled, in colour, and exports `print_plate()`
    (also `part = "print-plate"`): the six rigid parts, engraved and one
    colour, flat on the bed and 10 mm apart in two columns of three, so one
    STL splits in a slicer into six objects. It used to export the posed
    tag, and the owner's import of that split into three bodies only: the
    address card, the clip, and one lump of shell, bumper, number card,
    slider and back plate, which touch in the assembled pose (owner,
    2026-12-13). Whatever exports the file with no settings now gets parts
    that print: OpenSCAD itself (F6 and export, or the command line), the
    Customizer, and the product site's configurator and 3D viewer, which
    render the default (so the viewer shows the plate). The assembled tag is `part = "posed"`, which the
    product shots name. 10 mm leaves room for a 6 mm ear on each of two
    facing corners, or a 5 mm brim and the 2 mm the README adds. The TPU
    bumper is its own print job and is not on the plate. The slider sits at
    the origin, where it is on the coupon, so `ci.fusecheck`'s flexure boxes
    split it on the plate too. `ci.parts` gates the plate as well as each
    part (printcheck, test slice, fuse check), and the 3MF built from
    `ci.plate` is the same six parts as six objects. Colour still means each
    part's colour bodies (decision 16).

18. **Built to survive two geometry kernels.** CI renders with Manifold, the
    release build with CGAL. Every part is a handful of convex bodies or
    prisms, unioned or cut so that no two pieces share a face: cutters run on
    past the surface they cut, added pieces are sunk into their neighbours,
    depths are snapped to 1/1024 mm, and cones that cross a wall of the same
    outline are built on a second tessellation of it. Every circle is divided
    into a multiple of four segments, so it has a vertex on each of its four
    extreme points: a rounded outline then measures exactly its nominal size
    and is the same on the left as on the right. (With OpenSCAD's own
    division a 2 mm corner came out 2.5 µm short on one side only, and left
    sliver faces wherever a square piece met it.)

19. **The promises are asserted or gated wherever a gate can hold them.** By
    its own force model the file refuses a door that needs more than 4 N to
    open at the tight end of the pad fit, or less than 1 N at the loose end;
    a door that holds open with less than 0.35 N (rigid walls), or parks
    short, anywhere in the window; a door that, shut, settles within 0.3 mm
    of baring the digits' feet at the loose end; and a card that needs more
    than 5 N to pull. Five fit checks
    hold the privacy itself, seen square-on from the front: with the door
    closed no part of a digit shows, nor where the door settles shut at the
    loose end of the fit (0.39 mm up); once it has opened 4.3 mm no part of
    one is still covered; with the card home no part of an address line is
    outside the tag; with the card out every line is clear of the bumper.
    Whether a stranger finds it obvious is not something a gate can say.

20. **The coupon's tray is built like the shell where it matters.** Its floor
    is as thick as the shell's skin and, like the skin, is all that ties its
    two walls together against the arches, so the door parks in the tray
    about where it will in the tag. The slider's frame has a gusset in each
    top corner, the one place nothing moves, and the tray has a hole under
   each: a pen through them pushes the frame out without touching the door
    or its arches. The tray is keyed: two 1 mm pins in its floor stand in the
    gap above the top arch, so the slider only drops in the right way round.
    No arch reaches them, even mid-snap at the tight end of the fit: the file
    takes the arch's swing as the finite elements give it at the pins (1.06
    times the two-mode estimate; measured to the round pin's surface, the
    finite elements leave 0.31 mm or more where 0.3 is designed), keeps the
    pins 0.3 mm clear of it, and refuses a tag with less than 1.05 mm there
    (five arches need a tag about 35 mm tall: 34.85 mm at the default digits,
    more with bigger ones). Turned
    end for end, its door bar lands on them (`fit-tray`, `fit-tray-ctrl`).
    The notches in its rims span where the door parks across the pad-fit
    window (4.70 to 5.69 mm), not the whole 4.3 to 5.9.

21. **Review round 1: the tag grew to 52 × 7.2 mm.** The first version was
    48 mm wide with a 2.0 mm slider. An independent finite-element check
    found two things the design file had wrong. Its pad-fit model measured
    the door's travel from where a squeezed or slack arch comes to rest, but
    the door's travel counts from where it was printed (the window and the
    digits do not move), and a slack arch comes to rest partway open. So at
    the loose end of the stated window (± 0.066 mm) the door held open with
    0.34 N instead of the 0.5 N claimed, and parked at 4.65 mm, not 4.3.
    And the stem tips mid-snap (decision 8), which put the peak strain at
    2.7 % with the pads line to line, over the cap before any print error.
    The model was refitted on the printed frame (275 finite-element runs) and
    the window is now derived, not assumed. The arches then needed more span
    for the strain and a little more depth for the hold-open force: 51 mm
    leaves only +0.045 mm on the tight side once the stem's tip is counted;
    52 mm with a 2.2 mm slider gives −0.056 to +0.077. The cost is 4 mm of
    width, 0.2 mm of thickness and 1.5 g. The same review moved the clip's
    latch slit (it bottomed before the hooks were free), made the clip's
    pinch ears its inward stop, gave the clip first-layer relief, keyed the
    coupon's tray, engraved every coupon piece with its fit values and a
    mark, fixed the card's shoulder fillets (they had been drawn into the
    card) and tightened five fit checks; there are 29 now.

22. **Review round 1, second pass: the door model audited.** An independent
    audit re-derived every coefficient (the file's own evaluation matches a
    hand port to 5e-6 over all 420 fit cases) and ran the finite elements on
    designs outside the fitted geometries; the model held within about 2 %
    on forces and 0.06 mm on park. It found the guards weaker than written:
    the window was compared with `eps` (0.01 mm, a geometry overlap), so
    0.04 mm passed for 0.05: 51 mm was accepted with its arches over the
    strain cap at 0.05 mm tight, and `plate_t = 2.0` and `digit_h = 2.5`
    with a door holding open with 0.34 and 0.29 N at 0.05 mm loose (finite
    elements, rigid walls); the coupon's key pins were sized from the
    two-mode swing, so two guard-passing designs left 0.03 mm between pin
    and arch; and the window was searched over ± 0.4 mm, far past the
    fitted range. All three
    are fixed (decision 20 for the pins), the file now refuses a shut door
    that settles near the digits' feet, flags a `pad_squeeze` outside the
    window, and says "rigid walls" wherever it quotes the 0.35 N. `arch_fe.py`
    was rewritten to match: it reads every input from the echo, rejects
    runs that did not converge, and checks the whole fitted range.

## The snap door in numbers

**The model.** Qiu, Lang and Slocum, "A curved-beam bistable mechanism"
(J. MEMS 2004), written in the frame the door is printed in. Per arch, with
rise h, thickness t, span l, Q = h/t and K = π⁴·E·I/l³, a pad error e per
side (+ = the frame squeezed, its chord shorter than drawn) acts like a rise
h′ with

- hp² = (h′/h)² = 1 + 8·l·e/(π²·h²), and ρ = √(hp² − κ/Q²), κ = 16/3
- push to open f = n·K·h·(6ρ + 2), push to close n·K·h·(6ρ − 2)
- parks at d = h·(1 + (hp + ρ)/2), takes over at h·(1 + hp/3)

all measured from where the door was printed. That is an arch pushed at a
point. Here the middle 2.75 mm of every arch (the 2.4 mm stem and what its
root fillets stiffen) cannot bend, which costs travel and almost half the
hold-open force. So the forms above are fitted to a finite-element model of
the arch as drawn: `arch_fe.py`, next to this file, half an arch in
co-rotational beam elements with the stem and the pad error, its centre
moved step by step and the rest left to find its own shape. The fit ran over
275 cases (Q 3.5 to 7.3, stem 3 to 8 % of the span, hp 0.61 to 1.28); its
worst errors are 1.9 % on the push to open, 0.11·n·K·h on the push to close,
0.05·h on where it parks and 5 % on strain. The coefficients are in the
`.scad`, above the model. The file refuses a design outside that range in Q
and stem width, and searches the pad fit only where hp stays inside it.
`arch_fe.py` re-derives the numbers and fails if the two disagree:
`python3 designs/privacy-dog-tag/arch_fe.py` (numpy and scipy, about two
minutes; `--echo <file.echo> --quick` checks another design's own echo in
about ten seconds; CI does not run it). It exits 1 on any disagreement or
any finite-element run that did not converge, and 2 if the echo cannot be
read.

At the defaults (E = 2000 MPa): span 46, rise 2.77, t 0.45, depth 1.8,
Q = 6.2, four arches, pads line to line.

| | Point-pushed arch | This file | Finite elements | Expect on a print |
|---|---|---|---|---|
| Push to open | 2.30 N | 2.01 N | 2.01 N | about 1.7 N (1.1 – 2.5) |
| It takes over at | 3.70 mm | 3.66 mm | 3.64 mm | |
| Parks at | 5.45 mm | 5.16 mm | 5.19 mm | about 5.1 mm (4.6 – 5.7) |
| Push to close (what holds it open) | 1.08 N | 0.63 N | 0.63 N | about 0.5 N (0.2 – 1.0) |
| Strain, mid-snap / parked | 1.79 % / 1.14 % | 1.85 % / 1.30 % | 1.86 % / 1.30 % | 2.3 % / 1.3 % with the stem's tip |

The last column folds in what neither model has:

- **The stem tips mid-snap** (decision 8): × 1.25 on the peak strain, nothing
  on the forces or the travel.
- **The shell walls lean** (decision 6). At about 0.02 mm per side (110 N/mm
  behind each arch root) that takes 4 % off the opening force, 13 % off the
  hold-open force and 0.08 mm off the parking travel (finite elements with
  sprung abutments, `arch_fe.py`).
- **Bead shape.** A wall of two round-sided beads is about 12 % less stiff in
  bending than the rectangle the model assumes. A first layer squashed wider
  on the bed gives some of that back, and strains more (below).
- **PETG's modulus** runs from about 1500 to 2400 MPa between brands and
  colours: every force × 0.75 to × 1.2. Strain and travel do not depend on it.
- **Shape error.** If the printed arch is 0.03 mm flatter or fuller at its
  shoulders than drawn, the opening force moves by a tenth and the hold-open
  force by a third (finite elements: 0.03 mm flatter, 1.83 N to open and
  0.45 N to hold open; 0.03 mm fuller, 2.25 N and 0.86 N; as drawn, 2.01 N
  and 0.63 N).

**The pad-fit window** (decision 6), with rigid walls:

| Pad error per side | Push to open | Push to close | Parks at | Shut, it settles | Strain mid-snap (with tip) / parked |
|---|---|---|---|---|---|
| −0.056 mm (loose end) | 1.73 N | 0.35 N | 4.70 mm | 0.39 mm open | 2.06 % / 1.21 % |
| 0 | 2.01 N | 0.63 N | 5.16 mm | 0 | 2.31 % / 1.30 % |
| +0.077 mm (tight end) | 2.33 N | 0.96 N | 5.69 mm | 0.45 mm down, on its stop | 2.60 % / 1.40 % |

The loose end is set by the hold-open force, the tight end by the mid-snap
strain. With the walls leaning, the loose end holds with 0.25 N and parks at
4.62 mm. A door that settles shut 0.39 mm up still hides every digit
(`fit-number-hidden-loose`).

The closing force is the soft spot: it is the hold-open force, it is the
number that falls first when the abutments give, and at the loose end the
click on the way down will be faint. Two parameters buy a firmer click
without more strain: a fifth arch (`arch_n`; needs a tag about 35 mm tall, 34.85 mm at the
default digits), or
deeper arches (`plate_t`: each 0.2 mm adds a ninth to both forces and 0.2 mm
to the tag's thickness).

**Strain limits.** Tensile yield strain of printed PETG, from the makers'
data sheets (printed specimens unless noted):

| Material | Yield strain | Source |
|---|---|---|
| Prusament PETG V0 | 3.5 – 3.7 % | [TDS](https://cdn.shopify.com/s/files/1/1745/6181/files/prusament-petg-v0-technical-data-sheet.pdf) |
| Prusament PETG Tungsten 75 % | 3.1 – 3.5 % | [TDS](https://cdn.blog.prusa3d.com/wp-content/uploads/2023/03/TDS_Prusament-PETG-Tungsten-75_EN.pdf) |
| Prusament PETG | 5.1 % | [TDS](https://cdn.shopify.com/s/files/1/1745/6181/files/PETG_TechSheet_ENG.pdf) |
| Push Plastic PETG | 3.25 % | [TDS](https://cdn.shopify.com/s/files/1/0260/7421/files/Push_Plastic_PETG_Technical_Data_sheet.pdf) |
| Ultimaker PETG | 5.9 % | [TDS](https://um-support-files.ultimaker.com/materials/2.85mm/tds/PETG/Ultimaker-PETG-TDS-v1.00.pdf) |
| Eastman Eastar 6763 (the base resin, moulded) | about 4 % | [TDS](https://irp.cdn-website.com/111de763/files/uploaded/Eastman+Eastar-6763-copolyester+TDS.pdf) |

So the caps are 2.6 % for the moment of the snap and 2.0 % for as long as the
door stays open, both with the stem's tip counted, and both at the tight end
of the fit. Where it peaks: at the arches' roots in the frame, where the two
bending modes add; where the arches meet the stem it is about 55 % of that.

**The first layer.** The arches' first layer lies on the bed and gets no
relief at the roots (decision 15). If the slicer lays it 10 % wider than the
rest, as a wider first-layer line does, its outer fibre sees 10 % more
strain: 2.5 % mid-snap at the defaults, 2.9 % at the tight end of the fit.
That is still under the lowest yield figure above, but with less to spare,
so the print settings ask for the slider's first layer at the normal line
width.

**A question for whoever owns `lib/compliant.scad`.** Its switch-force
constant, `f_s = 1486.57·E·I·h/l³`, is about twice the per-arch figure used
here (about 735 at this Q, with the arch centre held against rotation; an
arch whose centre is free to rotate switches at a little over half of that).
It equals twice the single-arch value at a rise / t of about 6.7, close to
this design's 6.2, so one reading is that it is the force of a pair. The library takes it from Srivastava et al.
(arXiv:2511.06039), who quote it from Palathingal and Ananthasuresh (2017),
which I have not read, so I cannot say where the factor comes from. What I
can say: on the arch that paper designs for 17 N (span 70, rise 8.08, t 1,
width 2.5, E 2400) the library formula gives 17.5 N, the Qiu model just
under 9 N and a finite-element run 8.0 N. If the constant is per pair,
`bistable_arch_span_for()` returns a span about 1.26 times too long for a
single arch. This design does not use the constant and I have not touched
the library, but the designs that size a switch force from it may be
clicking at half what they echo.

Other springs: the address card's detent fingers (1.0 × 1.0 × 6 mm) need
3.2 N to pull the card and 2.1 N to push it home at 1.25 % strain, and only
while a bump is climbing out of a notch. The clip's latch fingers are
cantilevers pinched at their ears, about 4 mm past the hooks: about 0.8 N on each
ear frees a hook, at 1.0 % strain, and meanwhile the finger's tip swings
1.5 mm, inside a 1.8 mm slit (the file checks both). Each hook locks against
two lips of 0.25 mm², 0.49 mm² in all, because the V groove runs through the
wall it locks against: at about 25 N per hook those lips reach PETG's yield,
which is about where the finger itself would. So read decision 9's 50 N for
sliding the clip out without pinching as the most it could be, not a margin.

## What is checked, and by what

- `ci.parts`: the seven printable parts, engraved style. printcheck 100/100
  on each, watertight, one body; test slice. Then the print plate, the
  default export (decision 17): the six rigid parts in one STL, 100/100,
  six bodies, test-sliced.
- `printcheck.args` is `--nozzle 0.2 --layer-height 0.1`, the first in the
  repo. printcheck's thin-wall floor is twice the nozzle it is told about, so
  on the default 0.4 mm the arches and every letter pocket read as thin
  walls. The flags apply to the whole design, bumper included. Note that
  `gate.sh`'s test slice is fixed at a 0.4 mm nozzle and 0.2 mm layers: it
  proves the meshes slice, not that a 0.4 mm nozzle can print them (it
  cannot).
- `ci.fitchecks`: 29 boolean checks. Thirteen must render nothing: the home
  stack, the door at its stop, the coupon's slider in its tray, the coupon's
  labels with 0.55 mm of solid behind each, the card
  reaching its stops, the clip pushed in by its free play, the back plate's
  slide-in path, the colour bodies, and what a reader sees (number and
  address, hidden and shown, and the number with the door where it settles
  at the loose end of the fit; decision 19). The rest must interfere: the
  controls for those, and the retention features (card, back plate, clip),
  where interference is the design working.
- `ci.kinematics`: three sweeps (door, address card, clip), eight steps each,
  each with a control that must jam.
- `ci.fusecheck`: with the middle of the arch fans dropped, the slider must
  fall into exactly two bodies (frame, door), the coupon into seven, the
  print plate into seven (the slider's two and five loose parts), and a
  deliberately welded slider must stay one. Its boxes are fixed numbers for
  the default geometry (they reach any height the slider can have, so a
  thicker `plate_t` stays covered); a tag of another size has to re-derive
  them.
- `ci.plate`: the six rigid parts as six objects in one 3MF.
- All of the above pass on OpenSCAD 2021.01 (CGAL) and on the Manifold
  kernel CI uses, the latter run locally through `openscad-wasm`.
- A parameter sweep of 88 variations, run on the Manifold kernel: size,
  collar, arch count and depth, walls, corner radius, material stiffness,
  digit height, every fit value, text, the coupon mark and the curve quality
  (`$fa` / `$fs`). 61 build all eight parts with no warning, at printcheck
  100/100 and watertight, and pass the 29 fit checks and the three motion
  sweeps with their controls. The test slice, the fuse check (its boxes fit
  only the default size) and the plate were not re-run for each variation.
  The other 27 are refused by an assert that says what to change: 25 when
  the first part is built (tag too narrow or too wide for its arches, five
  arches in a tag too short for them, other digit
  heights at 52 mm, a softer filament, a fit value past ± 0.15 mm, a detent
  with no room to flex, and so on), plus an address line that would print
  under 1.8 mm and a six-character coupon mark, each at its own part.
  None fails any other way.

What no check here can see: whether the door clicks, where it parks, how the
card and clip feel. That is what the coupon is for. Nor whether the lettering
is legible in your filaments and the inks swap cleanly, which the one-colour
coupon cannot show (Jane, review round 2): the README's colour section asks
for the first 0.6 mm of the shell and the number card in the real filaments
before the colour plates.

## Limits worth knowing

- **Size.** At the default digit height the tag cannot be much narrower
  than 52 mm (the arches would be overstrained at the tight end of the fit;
  the file takes 51.2 and refuses 51.1) or shorter than about 32.7 mm (the
  collar rails would not fit). The tag must be about 8 mm taller than the collar is wide. Smaller
  dogs need smaller digits (`digit_h`) first: 50 mm works with 2.6 mm
  digits, and 48 mm was refused even at 2.4 mm (the strain limit, which a
  thicker slider does not move). At 52 mm the file takes 2.8 to 3.1 mm digits
  as they are; 2.6 needs a 2.4 mm slider (2.7, 2.3), or a fifth arch on a tag about
  34.5 mm tall, to hold open,
  and 3.2 overstrains the arches. A wider tag has longer, softer
  arches, and the file asks for more of them to keep the door holding open
  at the loose end of the fit: 53 mm works as it is, 54 mm needs
  `plate_t = 2.3`, 56 mm 2.6 and 58 mm 2.9; with a fifth arch (which needs
  a tag about 35 mm tall: 34.85 mm at the default size, a little more with
  bigger digits or a wider tag; the file refuses one too short) 54 mm works at 2.0, 58 mm at 2.4
  and 62 mm at 3.0. Past that, keep thickening the slider (64 mm takes 3.4
  with five arches), add a sixth arch on a taller tag (64 mm at 3.0 with
  six arches and a 40 mm tag), or thicken the arches (`arch_t`: 64 mm at
  3.0 with five 0.5 mm arches).
- **A hard knock can open the door, and so can a snag.** The door weighs
  about 0.3 g and the barrier is a few millijoules: a tag dropped on concrete
  top edge first can do it. So can anything that catches the grip pad's
  lower edge and pulls up with about 1.7 N, 1.5 at the loose end of the fit
  (a twig, fence wire). Nothing
  is lost; the number just shows until someone closes it. Making the closed
  door harder to knock or snag open is backlog item B2 in `PM.md`.
- **Grit.** The door runs in 0.35 – 0.45 mm gaps and its bay has no drain.
  Dried mud can jam it open or shut until it is rinsed out, and water left
  in the gaps can ice the door shut in a frost: let it thaw, don't force it.
- **The open card is a lever.** About 14 N across the tab, with the card out,
  bends the 1 mm card at the mouth for good.
- **No push-out for the slider in the shell.** The coupon's tray has two
  holes under the frame's gussets to push the slider out; the shell has
  none. The README's monthly door check ends in a new slider if it fails,
  and the only way out it can offer is untested: press the grip pad
  through the window, which may break the arches and leave the frame in
  the shell, then a new shell (found by the review-round-10 verification).
- **One collar thickness.** The tunnel is `collar_t` + 0.4 mm. On a thinner
  collar the tag slides along it; reprint the back plate. The clip does not
  change with `collar_t` (its STL is byte-identical at 2, 3 and 5 mm), but
  it does with `clip_fit`, `collar_w`, `dt_fit` and the tag body's
  `tag_w`, `tag_h`, `wall` and `corner_r`, which set its width, its length
  and its ears.
- **One-colour prints.** Engraved white-on-white digits read by shadow only.
  Without colour inlays, rub paint or wax crayon into the lettering. A
  rinse can take some of it out again, and how long it lasts is unmeasured:
  the README asks for a look and a re-fill after a rinse (Drik, review
  round 11).
- **Angle.** Read the number roughly square-on. From more than about 14°
  below, the window's edge starts to hide the feet of the digits; from more
  than about 30° above, the open door's grip pad starts to hide their tops.

## Print this first

`privacy-dog-tag-coupon.scad` (about 107 × 89 mm, 12 g, one colour, PETG,
0.2 mm nozzle, 0.1 mm layers). It carries the real snap door, a tray that
stands in for the shell, the top of the address pocket with the head of the
address card, and the entry end of the collar rails with the whole clip.
Everything is cut from the production modules. Tune in this order, one change
at a time, 0.05 mm per step.

Before printing anything, measure the real collar's width and thickness and
set `collar_w` and `collar_t` (the defaults are 25 × 3 mm, assumed, not
given): the rails follow both and the clip the width, and a wider collar
needs a taller tag (`tag_h`; the file refuses one too short and says how
tall) (Drik, review round 2).

Watch the coupon's first layer go down: each snap arch is a 0.45 mm strip,
two lines wide, on the bed. If one skips, lifts or drags, stop, clean and re-level the bed
before going on; a lifted arch is a spring that clicks wrong or cracks.
Watch it with a light held low across the bed: a strip laid right looks
glossy and continuous, one squashed too flat goes matte with wavy edges,
and that shows by the second layer, hours before the values below come
out shallow (Jane, review round 15).
The labels below are engraved `inlay_t` (0.4 mm, four layers) into the bed
face, so they show the first layer too: shallow or fuzzy values mean it is
squashed too flat. Raise the first layer's Z offset a touch (Live Adjust Z
on a Prusa), or recalibrate the flow if every layer looks over-full, then
print the whole coupon again before trusting any fit (Jane, review round
7); never reach for elephant-foot compensation here, which would thin the
arches (decision 15). Gap fill is not a second cause (Jane, review round 9,
landed as measured): in a PrusaSlicer 2.7.2 slice (Arachne at 0.22 mm;
Classic at 0.22 mm walls over its 0.20 mm default first layer, and on the
two cards again at the page's 0.24 mm fallback), gap fill on and off, no
line's path of any type enters an engraved groove on layers 1 to 4 of the
coupon, the number card or the address card. The grooves stay 97 to 99.7 %
open in the line model, the deepest line edge reaching 0.012 mm in under
Classic and about 0.05 mm under Arachne. Arachne lays no gap fill at all;
Classic's goes into the plastic around and between the strokes (a quarter
to a third of it between them), never into a groove, so turning it off
leaves the grooves as they were and roughly doubles the unfilled area in
the walls between them. Bambu Studio and Orca are unmeasured.
Print the coupon and the six rigid parts on the same printer, nozzle and
flow calibration (flow ratio, or extrusion multiplier in PrusaSlicer), in
the same brand of PETG for every colour, dried before the coupon and kept
dry until the parts are done: if any of that changes in between, print the
whole coupon again, tray included, since the tray stands in for the shell
and has to be printed as the shell will be (Jane, review round 7). That
holds for the flow too: recalibrate it for every part, never trim it for
one plate. The smallest lettering is on the two cards, and they carry two
of the four tuned fits (`card_gap`, `det_e`); the parts print solid, so a
trim big enough to reopen a groove moves those fits, and one too small to
move them reopens nothing (Jane, review round 10, landed as measured: her
fix was the flow down a percent or two for the card plate alone, against
an `e` filling to a `c`. That is how raised or inlaid letters fail. In the
one-colour print a counter is a raised island and cannot fill; the letter
fails by its grooves narrowing or closing, the smallest first, I LIVE AT
at about 0.36 mm. A colour print's flush inks can bleed a counter shut:
the 0.6 mm colour test looks for that on SLIDE / UP, whose counters are
close to the address card's smallest, which it does not print). The TPU
bumper, on a nozzle larger than 0.2 mm, goes before the coupon or after the
six parts, so the 0.2 mm nozzle stays in from the coupon to the last part.
Every piece is engraved underneath with what it was printed with: the tray
with all four fit values (`PAD`, `CARD`, `DET`, `CLIP`), the slider with
`PAD` (on the back of its door bar, clear of the arches and of the fuse
check's flexure boxes; the production slider carries no label), the pocket
piece with `CARD` and `DET`, the rail piece and the clip with `CLIP`, and all
of them, the card head included, with `#` and `coupon_mark`. The card head
has room for the mark only; its two values are on the pocket it is printed
with. Set `coupon_mark` to 1, 2, 3 ... for each coupon you print, so the
pieces of two coupons still pair up once they are off the bed. Keep it to 3
letters or digits and the fit values to 0.05 mm steps; that always fits. A wider
label (`WWWW`, `ROUND2`) would shrink below `min_cap_h`, and the file
refuses it. (The fit check `fit-coupon-labels` proves
every label leaves at least 0.55 mm of its piece behind it.)

The first coupon is the long print, so budget the half-day: it carries all
four fits at once, which is why it takes longer than any one part of the tag.
It takes about 4 h 31 min in PrusaSlicer at the
settings below (0.2 mm nozzle, 0.1 mm layers; about 1 to 1½ h on a 0.4 mm
nozzle at 0.2 mm layers, depending on the first layer, which is too coarse
for the arches). After that, reprint only the
piece under test: set the new value at the top of `privacy-dog-tag.scad` (or
in the Customizer, or with `-D` on the coupon wrapper), change `coupon_mark`,
export `privacy-dog-tag-coupon.scad` again, split it to objects in the slicer
and delete all but the pieces the step names. At the same settings the
slider takes about 38 min, the pocket piece and card head 51 min together,
and the rail piece and clip 1 h 50 min together (the rail piece alone is
1 h 02 min). The tray is shaped by none of the four knobs: keep the first one.
Its label then shows the first round's values, so go by each new piece's own
label. Tune the three steps in one day, then leave the door open overnight
(step 1) before committing to the colour print.

1. **The door (`pad_squeeze`).** Take the slider off a cooled bed by flexing
   the sheet, never with a blade under an arch or at the sides (Print
   settings, Textured PEI): a blade snaps an arch at its root, and a broken
   arch looks like a fit to tune, so this step would tune the door to a
   coupon the blade broke (Jane, review round 17). Then, over the edge of a
   bin, flex the door up and down a few times: a stiff or gritty first flex
   is strings breaking. Then puff or soft-brush across the arches. Press the
   slider into the tray, grip pad up, until it sits flat. It only goes in
   one way: the two pins in the tray's floor sit above the top arch. Push
   the bar up: it must click and stay. Click it shut and open a few times,
   then puff or brush across the arches and the tray again before you judge
   where the bar parks: a hair left lying across a gap moves the park, the
   one reading this step is for (Jane, review round 15). Push it up once
   more, let go and look at the upper edge of the wide door bar (not of the
   raised grip pad on it): it must rest somewhere along the notches cut in
   the tray's two rims. The notches span where the door parks across the
   whole pad-fit window. Look down on it first, as
   `previews/coupon-gauge-sight.png` does: the bar's edge, carried across
   to each rim, should land inside both notches. Then look along the rim,
   as `previews/coupon-gauge.png` does: the bar's edge should run into the
   notch, not stop short of it or past it.
   - Springs back, or rests below the notches: +0.05, reprint the slider.
   - Hard to press in, stiff, or resting above the notches: −0.05, reprint
     the slider.

   To take the slider out again, close the door and push a pen through the
   two holes in the tray's floor. They sit under the gussets in the frame's
   top corners; never push on the door, its stem or the arches.
   If the notches' shadow is hard to judge, colour them with the slider
   out (README, under the gauge pictures). Each notch is about 1 mm long,
   the whole park range, so colour past its ends misreads. Wet colour can
   wick into the 0.2 mm gap beside the frame and glue it, so let it dry
   first. Leave it on: polish remover is acetone, which can haze PETG
   (Jane, review round 10, landed as a conditional paragraph rather than
   the one removable drop ruled).
   Then cycle it 200 times, leave it open overnight, and check it still parks
   in the notches and still clicks shut.
2. **The address card (`card_gap`, then `det_e`).** Lay the card head between
   the rails of the pocket piece and slide it up until it clicks. It must
   slide freely (tight: `card_gap` +0.05). Then hold the card flat with a
   finger (on the coupon nothing holds it down but you) and tap the piece
   end-on: it must not slide (no click: `det_e` +0.05; a fight to move:
   −0.05; on these steps the file takes 0.1 to 0.45, refusing a `det_e`
   whose modelled pull-out is under 1 N or over 5 N). Either change:
   reprint the pocket piece and the card head together. `card_gap`
   reshapes only the card head and `det_e` both, but the pocket piece
   carries the `CARD` and `DET` label the head pairs with.
3. **The clip (`clip_fit`).** Slide the clip into the rail piece until both
   fingers click. It must go in without force (tight: +0.05) and not rattle
   (loose: −0.05). Pull without pinching: it must not come out. Pinch both
   ears: it must. Either change: reprint the rail piece and the clip
   together.

The clip on the coupon is the production part; keep it if it fits. Not on the
coupon: the back plate's dovetail (`dt_fit`) and the drop-in fit of the two
plates (`fit_xy`). If the back plate will not slide home on the real parts,
reprint it with `dt_fit` +0.05. The clip follows `dt_fit` and comes out
0.1 mm shorter at the new value (44.9 mm, not 45), which takes 0.10 of
its 0.15 mm `clip_play`: check the old clip still latches and releases in
the new plate, or reprint it too (review-round-11 verification).

## Print settings

- 0.2 mm nozzle, 0.1 mm layers, PETG, 3 perimeters, 100 % infill, no supports.
- Orientation as exported: shell, number card and address card face down;
  slider, back plate and clip the other way up; bumper lip down.
- Elephant-foot compensation off (decision 15).
- **Outer-wall speed on the slider, 30 mm/s at most** (Jane, review round
  12). Measured, not assumed: in a PrusaSlicer 2.7.2 slice (Arachne at
  0.22 mm and Classic at 0.24 mm) every line on all four arches, on all 18
  arch layers, is an External perimeter, since each is the outermost line
  of the slot on its side, so capping the outer wall alone slows both
  lines; the only inner perimeters near an arch are a few tenths of a mm
  inside the root fillets. No slicer already slows them: the slots'
  outlines are 48 to 227 mm long, past every small-perimeter threshold
  (PrusaSlicer's is a 40.8 mm loop; Bambu Studio and Orca ship theirs off),
  and an arch layer takes about a minute, far past any minimum layer time.
  Bambu's stock 0.2 mm process (0.10 mm Standard, X1C 0.2 nozzle, the same
  in Orca's copy) runs the outer wall at 120 mm/s, and
  its 1 mm³/s PETG cap allows about 47 mm/s on a 0.22 × 0.1 mm line
  (30 mm/s would need about 0.6). Layer 1 runs at the first-layer speed
  instead (40 in that process, 30 in
  PrusaSlicer), so the README caps that too. Field names and per-object
  menus are read from the three slicers' source at release tags (Bambu
  Studio 02.09.02, Orca 2.5.3, PrusaSlicer 2.9.8), not clicked through.
- **No brim** on the slider (Jane, review round 1), though not for the
  reason first recorded here, that a brim "runs into the 0.45 mm gaps
  round the arches". Measured in review round 12's ear check (an OpenSCAD
  section and a PrusaSlicer 2.7.2 slice with an outer-only brim at
  separation 0 and 0.1): the slider's first layer is one closed frame ring,
  0.6 mm wide at the bed beside the door bar (1.0 nominal less the 0.2 mm
  foot on each edge), and every arch, door and stem gap is a hole inside
  it, so an outer-only brim puts nothing in them. A brim type that also
  rings holes (inner, outer and inner, the automatic ears) does. The rule
  stays because an outer brim bonds along the whole 0.6 mm ring, whose
  outer edge is the slider's pad and crush-rib fit in the shell, and
  peeling it loads that thin ring. Nor would Auto have reached the gaps.
  Read from the slicers' source at release tags (Bambu Studio 02.09.02.65,
  Orca 2.5.3, PrusaSlicer 2.9.8), not slice-tested: Bambu Studio's and
  Orca's default Auto brim is outer-only, keeps out of holes, and takes a
  width worked out per part from its height and first-layer stiffness,
  zero when that comes out under 5 mm; Painted with no ear clicked prints
  no brim at all, which is why the README sets it; and PrusaSlicer's stock
  profiles set a brim width of 0.
  If the first layer will not hold, add mouse ears on the frame's outer
  corners, none reaching a gap inside it. Measured on the slider's first
  layer (review round 11): the two gusset corners are 2.03 mm from the bay
  above the top arch at the middle of their rounding (about 1.3 mm at 2 mm
  along the outline either side) and take a 3 mm ear; the two beside the
  door bar are
  0.59 mm from the door's gap at the bed, so they take an ear only from
  OrcaSlicer 2.5's outer-only mode or a cylinder part overlapping 0.4 mm at
  most (a 4 mm disc stays clear at 0.5 mm overlap and reaches the gap at
  0.6 mm).
- **Brim only on the shell, the number card and the bumper** (review round
  12's ear check, landed as measured; it corrects a line on the page since
  review rounds 1 and 2, that the other parts "can take a brim ... because
  the cards, back plate and clip all slide in a fit"). An outer brim follows
  the outline into a slit open to the edge. In PrusaSlicer each loop is an
  offset of the part's outline; in Bambu Studio and Orca the loop nearest
  the part runs in once the slit is wider than about 0.66 and 0.43 mm on a
  0.2 mm nozzle profile (from their source, as below). Bambu Studio's may
  close the back plate's 0.6 mm gap, but the 1.1 mm slot behind it stays
  open to its brim band, so it fills that slot all the same. Three parts
  have such a slit at the bed, wider there than nominal wherever the 0.2 mm
  foot relieves its walls: the address card's detent-finger slits (1.3 ×
  7.65 mm, 0.9 nominal, open at the head end), the back plate's 1.1 mm slot
  behind each latch pawl (12.15 mm long, reached through the 0.6 mm gap
  under the pawl tip; both are cut after the foot, so nominal), and the
  clip's latch-finger slits (2.2 × 20.6 mm, 1.8 nominal, open at the
  trailing end). In the PrusaSlicer slice the brim filled about 93 % of each
  address slit and reached its root at separation 0 (64 % at 0.1, under 0.1
  mm from each wall), about 75 % of the pawl slot and gap, and about 91 % of
  each clip slit at either separation: each welds a spring that must flex,
  and none can be trimmed from inside. A geometric offset model of the same
  outlines agrees. The shell, the number card and the bumper have no opening
  at the bed narrower than 3 mm, and their windows and lettering are closed
  holes. On the coupon the card head, the clip and the rail piece carry the
  same slits, and a brim also joins the pieces: each has a neighbour 4.2 to
  5.9 mm away at the bed (the gaps run 4.2 to 9.3 mm), and a 3 mm brim joins
  all six at a 0.1 mm brim gap and leaves two webs at none; the stock 5 mm
  width reaches further. So the coupon takes ears only. A brim set on one
  part alone does not keep off the unbrimmed part beside it (review round
  12's verification, a PrusaSlicer 2.7.2 slice: a box with a 5 mm outer brim
  3 mm past the clip's open slit ends, the clip at brim width 0). The brim
  filled the gap, stopped about 0.1 mm short of the clip's outline and ran
  2.1 mm into its latch-finger slit, because PrusaSlicer keeps a brim off a
  neighbour only by that neighbour's contour plus the brim gap, and an open
  slit lies outside the contour. Bambu Studio and Orca were not slice-tested
  for this, so the page has a brimmed part moved its brim's width plus 2 mm
  clear of the others, or onto a plate of its own, in every slicer. A part
  also has one brim type in Bambu Studio and Orca, so the number card takes
  a brim or ears, not both.
- **Mouse ears on the cards from the start** (Jane, review round 4): a thin,
  wide PETG card can curl at its corners a few layers up even after a good
  first layer, lifting the lettering in its bed face. Snapped off and
  trimmed flush (both cards slide in a fit). Sizes per corner, landed as
  measured in review round 12's ear check (each ear centred where a
  click-on-corner tool puts it, at the middle of the corner's rounding, and
  allowed D/2 + 0.3 mm to the nearest slit, hole or lettering at the bed):
  the earlier "6 mm on all four corners of both cards" fails on the address
  card. Its head's two top corners are the detent fingers' slits (a 6 mm ear
  reaches 1.75 mm into a slit and covers the finger tip, so none); its
  shoulders allow 4.2 mm (the slit's root 2.41 mm away), but an ear there
  fills the step under the shoulder, bonding to the card's pull-out stop
  face and about 1 mm of the body's edge, which passes the stop block 0.3 mm
  clear, so it is trimmed flush with care; the tab's rounded corners 5.4
  (the pull arrows 2.99 mm away, which a 6 mm ear touches) and the body's
  bottom corners 10.1. The number card allows 16 mm or more at every corner.
  The back plate's top corners take none: they are the rounding of its
  dovetail, 0.35 mm off the shell's pocket at the first layer. At the middle
  of its bottom corners' rounding it allows only 1.6 mm, against its stop
  step 1.1 mm away, a face with the same fit, but 7.9 mm where the rounding
  meets the bottom edge, so its ears are clicked there; its sides carry the
  latch pawls. The shell allows 7.5 mm or more at every corner (its window
  4.08 mm away), though a brim does it. On the coupon the card head's
  finger-end corners take none, its shoulders 4.2 mm and its handle end
  12.1; the pocket piece's cut-end corners 5.6 (its label 3.1 mm away); the
  tray's corners by the push-out holes 3.6 (2.1 mm away on the arc); the
  slider's gussets 3.4. The coupon's two card pieces get 4 mm, within the 4
  to 5 mm the first of review round 12's two triages ruled for the coupon's
  ears (the tray and the slider take 3, as their corners allow), and at
  these sizes no ear reaches the next piece. Measured with each ear centred
  where the table puts it (review round 12's verification), every ear's edge
  is 5.3 mm or more from another piece at the bed, and the nearest two
  across a gap, the slider's gusset ear and the tray's, are centred about
  8.5 mm apart, where two 3 mm ears touch at 3; as PrusaSlicer cylinders
  overlapping 1 mm both figures are about 4.9. On the coupon the tray, the
  pocket piece (48.5 × 17 mm) and the card head (46.2 × 15.5 mm) get them
  too, from the start (Jane, review round 9): the tray carries all four
  values in its bed face and the pocket piece `CARD` and `DET`, and the
  pocket piece and card head are cut from the two cards, 1.0 mm thick at the
  bed over almost all their plan, so a curled corner there also spoils the
  card's fit. The tray is less prone to curl, a 1.0 mm floor boxed by a 3.2
  mm rim, but its label is a reading. The clip is a flat 1.8 mm plate, about
  six times as stiff as a 1.0 mm card, like the production clip; the rail
  piece is a 1.6 mm plate stiffened by its rails; the slider keeps its
  no-brim rule. The clip's and rail piece's `CLIP` labels are readings too,
  but they sit on the centre lines, about 10.5 mm and 13.4 mm from the
  nearest corner, where the tray's runs 2.7 mm from its bottom edge to
  within 3.6 mm of a corner's rounding and the pocket piece's 1.4 mm from
  its cut edge to within 3.1 mm of its square corner (measured on the
  rendered pieces' outlines, review round 11 and its verification). Two of
  the clip's corners are the ends of its V-nosed edges, whose lower flank
  rises from the bed (the first layer stops 0.75 mm short of the tip), so an
  ear there fuses onto the face that rides in the groove at `clip_fit` per
  flank, and a stub left by trimming could drag. Its other two are the pinch
  ears, which run clear of the rails.
- **Making the ears** (Jane, review round 11, landed as measured: her line
  said no slicer has an ear feature). Read from the slicers' source at their
  release tags, not slice-tested: Bambu Studio has painted Brim Ears from
  1.10 and OrcaSlicer from 2.3, both with Brim type set to Painted; Orca has
  also had a Mouse ear brim type since 1.6.4, and an outer-only option since
  2.5. PrusaSlicer has no ears, so a cylinder the ear's width across and 0.2
  mm tall, added as a part of the object, does the job (a separate object
  would not hold the corner down, and a support enforcer adds nothing under
  a flat part). The automatic modes, the tool's Auto-generate and Orca's
  Mouse ear type, also lay brim inside holes, so they would fill the
  slider's gaps and the lettering: ears go on by hand. From the same source
  (Bambu Studio 02.09.02.65, Orca 2.5.3): the ear tool works on one whole
  object selected and centres each ear on the clicked point. Bambu Studio's
  size is a Head diameter, its slider 5 to 20 mm (the box beside it takes
  any value), and the ear it prints is smaller, a radius of half that less
  the brim gap and a line, about 2.7 mm for 6 on a 0.2 mm nozzle profile;
  Orca 2.5.3 asks for the radius and prints it as given. Bambu Studio's ears
  also lay brim in any hole they overlap, with no outer-only option; Orca's
  do too, inside the hole's outline, unless Brim ears outer only is ticked.
  Orca 2.3 and 2.4 ask for a Head diameter on the same 5 to 20 mm slider as
  Bambu Studio; Orca 2.5 asks for the radius. PrusaSlicer's bundled Prusa
  profiles set a brim width of 0, but some vendor bundles set one (4 to 20
  mm), so the README has its user check it. Sizes per corner are the
  README's table, from the measurements above, each at or under the most its
  corner takes. In PrusaSlicer, Add part is in Advanced and Expert mode
  only, the Size fields scale together until their padlock is opened, and a
  new part appears beside the object, so it is slid in onto the corner
  (review-round-11 verification, from PrusaSlicer 2.9.8's source). Clicked
  on the corner point of an address card shoulder, a 4 mm ear clears the
  detent finger's slit root by 0.40 mm, and 0.5 mm up the side it overlaps
  it (review round 12's verification), so the page has the point itself
  clicked. Orca 2.5's Brim ears outer only is under Process, Others, shown
  in Advanced mode once Brim type is Painted or Mouse ear.
- **Textured PEI** for the slider and the coupon, or glue stick on a smooth
  plate (Jane, review round 2): PETG bonds hard to smooth PEI, and prying
  the slider off pre-loads or tears the arches it just printed unloaded.
  To take it off: cool the plate to room temperature and flex the sheet;
  if a blade is needed, go in flat from the grip-pad end (Jane, review
  round 9, landed as measured). The whole slider is on the bed: its first
  layer is about 441 mm², one piece with eight openings, of which the door
  bar and stem hold about 257 mm² and the frame ring about 104 mm², joined
  only through the four arches (about 86 mm²). So a blade under the frame
  alone, as the review suggested for the side wall, pulls the door through
  the arches.
  At the grip-pad end the frame's end wall and the door bar lie side by
  side, 0.45 mm apart, and the nearest arch apex is about 13 mm in, so a
  flat blade there lifts both before it reaches a spring. The sides are
  where the arches root, and at the top end pushing the frame against a
  stuck door drives the door through its snap.
- **First layer of the slider at the same line width as its walls** (about
  0.22 mm; 0.24 mm on the Classic fallback below), not a wider first-layer
  default ("The snap door in numbers", first layer). That line width is its
  own field: the initial or first layer line width in Bambu Studio and
  Orca, where it often defaults wider (Jane, review round 8), and the first
  layer extrusion width in PrusaSlicer, whose default came out at 0.20 mm in
  the slice below. On the cards a wide first layer narrows the grooves of
  the lettering in the bed face, so lettering that prints shallow after a
  clean preview means the first layer went down too wide: check its line
  width first, then the Z offset or the flow (Jane, review round 8), and
  print the whole coupon again, tray included, after changing any of them,
  as for the engraved values and the flow above (Jane, review round 7).
- In the slicer preview each snap arch must be two unbroken perimeters end to
  end, with no gap fill. The wall generator decides it first, and under
  Classic the line widths (review round 6). Measured on a PrusaSlicer 2.7.2
  slice of the slider (its default settings, 0.2 mm nozzle, 0.1 mm layers,
  0.22 mm walls, 18 arch layers): Arachne lays two continuous outer
  perimeters along every arch on every layer, about 0.24 mm wide, with no
  gap fill. Classic lays the same two lines at 0.22 mm (0.20 mm on the
  first layer) plus a 0.05 to 0.11 mm gap-fill line down the middle of
  every arch on every layer: about 145 mm a layer in some 35 short paths,
  so roughly 1,300 starts and stops on the springs over the wall's 18
  layers. Classic comes out clean only with both wall widths (external
  perimeters and perimeters) and the first layer at 0.24 or 0.25 mm: at
  0.23 mm the gap fill stays on every layer, raising only one of the two
  wall widths leaves it on 17 of 18 layers, and 0.24 mm walls over a 0.20
  or 0.22 mm first layer leave it on the first layer. Thin-wall detection
  does not help: Classic gives the same gap fill along the arches with it
  on or off (on, it also adds about 16 short dabs a layer at the arch roots,
  just inside the frame and stem), and Arachne ignores it. Jane's round-6
  review suggested Classic first, with 0.22 mm walls, since Bambu Studio and
  Orca can merge two lines into one under Arachne, and the PM triage ruled
  it so; Classic at 0.22 mm is the gap-fill case measured above, and the
  merging is untested in either slicer here, so the page puts Arachne
  first, Classic at 0.24 or 0.25 mm as the fallback, and leaves the preview
  as the judge. The round-7 triage (on b692787) confirmed this and withdrew
  the Classic-first half of its round-6 ruling.
- PETG strings on a 0.2 mm nozzle, and the slider is a field of 0.45 mm
  gaps: dry the PETG first (4 to 6 h at 60 to 65 °C; a damp spool strings
  however retraction is tuned), then tune retraction and travel. A stiff or gritty first
  flex that frees up after a few is strings breaking, which is what step 1
  of the assembly is for.
- Seam: on the slider, painted onto the frame's straight inner walls (the
  1.35 mm of straight wall inside each arch bay, between two arch roots, and the
  side walls below the lowest arch, for the loop round the door bar), with
  the seam position Aligned or Nearest; never on an arch, whose root and
  peak are where it bends most, and a seam there is where it would crack.
  Check in the preview. Sliced in PrusaSlicer 2.7 (review round 2): Rear
  ("Back" in Bambu Studio and Orca) starts all 108 bay loops on the upper
  arch's root fillet; Aligned unpainted still puts 59 of 108 there; painted
  + Aligned puts 99 of 108 on the straight wall, at least 0.32 mm from
  either end; painted + Rear slides them to the painted strip's top end,
  where the fillet begins; and the loop round the door bar starts on the
  lowest arch's root under every setting unless the side walls below it
  are painted too. Rear is fine for the other parts, where it keeps the
  ridge off the face a reader touches.
- Bumper: TPU 95A, its own job, on a nozzle larger than 0.2 mm (TPU and a
  0.2 mm nozzle do not get on), printed before the coupon or after the six
  rigid parts (Print this first).
- Colour: one plate per base colour (teal: shell, back plate, clip; white:
  both cards; orange: slider), so each plate only changes filament during the
  four layers its lettering occupies. Check the prime tower in each colour
  plate's preview (how tall it runs, its first layers) and keep the purge in
  the tower, not the parts: the lettering layers are a show face (Jane,
  review round 5).
- Print time (Drik, review round 5), PrusaSlicer 2.7.2 estimates in one
  colour with the same config that gives the coupon's 4 h 31 min:
  PrusaSlicer's own default speeds and no printer or filament profile, at a
  0.2 mm nozzle, 0.1 mm layers, 3 perimeters and 100 % infill (solid infill
  runs at the default 20 mm/s, which a real printer's profile usually
  beats, though its other limits can put it either side of these; Prusa's
  stock MK3 0.25 mm-nozzle speeds come out about the same;
  doubling only the solid-infill speeds takes the number card from 50 to
  37 min): shell 1 h 16 min, slider 37 min, number card 50 min, address
  card 51 min, back plate 1 h 34 min, clip 46 min, about 5 h 53 min for the
  six. CI's sticky times come from its fixed 0.4 mm / 0.2 mm test slice and
  are not these: there the six sum to about 1 h 23 min and the coupon to
  1 h 04 min. A real 0.2 mm-nozzle profile can land on either side (Jane,
  review round 11): the same PrusaSlicer set to Bambu Studio's stock P2S
  0.2 mm nozzle, 0.10 mm process (its PETG flow cap of 1 mm³/s, against
  about 0.4 mm³/s for the solid infill above, its speeds and accelerations,
  3 walls) gives about 4 h 11 min for the six and 3 h 13 min for the
  coupon. Jane's experience of that profile in Bambu Studio is slower,
  toward 8 h for the six; Bambu Studio's own estimate is unmeasured here.
- Fits a 180 × 180 mm bed. The print plate, as exported, is about
  112 × 127 mm.

## Use

Leave the door closed. Parked open, the arches sit at 1.3 % strain (1.21
to 1.40 % across the pad-fit window) and PETG relaxes over weeks, faster
warm and fast near its glass transition, about 80 °C: the door would park
lower and click weaker each time. Closed, they carry nothing with the pads
line to line, and at most about 0.12 % at the tight end of the fit, where
the shut door rests on its down-stop (`arch_fe.py`'s HalfArch, driven by
a one-off script in review round 10 that is not committed). A set also
lifts the shut rest, because it moves the arches'
unloaded shape toward open and nothing above the shut door pushes it back
down. Indicative only (the half arch with its unloaded shape moved part of
the way to the parked shape; elastic, no recovery, pads line to line): at
5 % the shut door rests 0.26 mm up, opens at 1.75 N and holds open with
0.50 N; at 10 % it rests 0.52 mm up, where the window starts to show
(0.5); at 25 % it is no longer bistable and rests 1.3 mm up, where the
digits show (1.2). That is an N1 margin that erodes with time spent open,
and no gate sees it: the fit checks prove the as-printed shape. So the
owner's monthly check (README, Honest limits) looks at the shut door as
well as the click (Jane, review round 10, landed as measured: her line
said both rests carry stress, but the arches are printed stress-free with
the door closed, decision 4).

## Things that look odd and are meant (so a later round does not "fix" them)

- The door's hint says SLIDE UP and the tab says ADDRESS with its arrows
  pointing down: they point opposite ways because the door goes up and the
  card comes out of the bottom edge.
- MY NUMBER is written on the door, the part that covers the number: it
  labels what is behind it, which is the promise the stranger needs.
- After a reveal the door can stay open, the number showing, until the
  owner closes it. That is the success state, not a leak: a found dog wants
  to be readable, and the one person who needed the number has it (Drik,
  review round 3). The card left hanging out is a snag lever, which is B2's.
- The back plate and the clip carry no mark. On a flat collar the tag sits
  outside the strap and the clip inside it, so however the collar turns,
  the front faces out and the back faces the collar and the dog: a mark
  there would face the dog. The back faces out only off the dog, on a strap
  twisted at the tag, or on a rolled collar the mount is not for. The v1
  week's facing word is the evidence that would reopen a back cue (Drik,
  review round 9).
- The tag clips on upside down as readily as the right way up. Turned 180°
  on the strap, the mirrored rails still take the collar and the clip goes
  in from the other end, since a flat strap turned end for end is the same
  strap: no mount can key it out. The name is the key, wrong at a glance,
  and the right way up (name readable to someone facing the dog, tab at the
  bottom) is the intended way, what every picture shows and what the
  README's assembly step 7 says. Upside down, the name and SLIDE / UP read
  upside down and the door opens toward the ground, so the edge whose knock
  can open it (top edge first, under Limits worth knowing) is the lower
  one, nearer the ground. The ADDRESS tab sits at the top edge, where it
  snags most, and the address card's weight then holds it home instead of
  pulling it toward its stop. The snag half is B2's (Drik, review round 10).

## Field test log

No prints logged yet.
