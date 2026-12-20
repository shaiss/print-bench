# saber-tape-dispenser — engineering notes

## Goal

A desk tape dispenser shaped like a sci-fi sword hilt lying on a panelled slab. The roll drops into a well in the hilt's silver label section, the tape runs forward over a toothed blade on the emitter shroud, and the hilt pins to a base with ballast bays you fill so it stays put when you pull. Every part prints without supports, in three colours, and it all goes together with printed pins: no glue, no screws.

Brief: ten photos the owner supplied of a commercial dispenser, with the instruction "Clone this". There was no interview round, so every number below is a stated default or a measurement taken from the photos. The photographed product was identified from its retail listings as a licensed movie-franchise item, sold with a light-and-sound module. This design reproduces the shape of a sword hilt on a base in general terms. It carries no logo, no franchise name and no sticker text: the original's sticker is a blank recessed panel here. Publishing it in the public catalog is an open decision for the owner (`PM.md`).

## Given / assumed measurements

| Measurement | Value | Status | Where it lives |
|---|---|---|---|
| Overall size | 9 × 3 × 3.5 in (228.6 × 76.2 × 88.9 mm), W × H × D | **given**: published on the retail listings; the height does not hold against the photos (D11) | — |
| Base depth, front to back | 88.9 mm | **given** (3.5 in) | `base_w` |
| Label-section (tube) diameter | 44.4 mm | assumed: sets the scale, chosen so the hilt is about 9 in long (photos alone gave 47.8 mm ± 5 %) | `label_d` |
| Hilt length | 223 mm | derived from `label_d` and the photo proportions | the `[Hilt]` lengths |
| Overall height | 84.6 mm, the cutter tower's top | derived: the tower stands over the cup as in the photos (D11) | `teeth_y` |
| Section lengths along the hilt | 9 / 88 / 3 / 35.5 / 50.5 / 37 mm (pommel ring, grip, collar, clamp, label, shroud) | measured from the photos as ratios to the tube diameter, rounded | `pommel_l` … `shroud_l` |
| Tape | 19.05 mm wide on a 25.4 mm core | assumed: the common 3/4 in tape on a 1 in core | `tape_w`, `core_id` |
| Largest roll | 55 mm | assumed: a 3/4 in × 1000 in roll is about 53 mm | `roll_od_max` |
| Hilt axis above the desk | 43.5 mm | measured from the photos (base 14 + 29.5) | `base_h`, `axis_h` |
| Tallest printed part | 198 mm (the tube, standing) | derived; kept under PrusaSlicer's 200 mm default | assert |
| Longest printed part | 210 mm (the base) | derived; fits a 250 × 210 bed | assert |

The photos were measured by fitting a camera pose to traced edges, with the scale taken from the tape's own width. That method put the tube diameter at 47.8 mm, give or take 5 %. At that diameter the hilt would be about 240 mm long, against the published 9 in (228.6 mm), and the tube would print 214 mm tall. 44.4 mm sits inside the photo estimate's lower bound once its error is counted. It makes the hilt 223 mm long and the tube 198 mm, so it was taken. The whole design scales from `label_d`; nothing was measured with calipers.

## Multi-part layout

One entry file, `saber-tape-dispenser.scad`, with a `part` selector. The default, `assembly`, is the preview and is never a deliverable.

- Printable (`ci.parts`), each in its print orientation:
  - silver: `core` (the tube with its pommel), `blade`, `silver-trim`;
  - black: `grip`, `clamp`, `shroud`, `liner`, `spool`, `black-trim`;
  - grey: `base`, `cover`, `base-pins`.
- The three print sets:
  - `spool` is the hub and its pin;
  - `silver-trim` is the bolt, its dowel, the bubbles strip, the stud and two rivets;
  - `black-trim` is the lever plate, the button and the emitter disc.
- Single parts are also selectable on their own (`hub`, `bolt`, `rivet`, …).
- Deliverable: the twelve as one multi-object plate, `build/saber-tape-dispenser-plate.3mf` (`ci.plate`). The parts print separately and in three colours, so the plate is a parts list to arrange per colour, not one print.
- Coupon: `saber-tape-dispenser-coupon.scad` sets `part = "coupon"`.
- Fit proofs, never printed (`ci.fitchecks`): `fit-sleeves`, `fit-liner`, `fit-roll`, `fit-spool`, `fit-blade`, `fit-base`, `fit-trims`, their `-ctrl` twins, and `fit-liner-fwd-ctrl`.
- `cutaway` and `kit` exist only for the preview cameras, and so do `show_roll` and `roll_od_shown`.

## Key decisions

**D1 — Silver core, sleeves slide on.** The silver of the original is one tube: the pommel, the ribbed neck, the exposed tube between the fins and the label section. It prints as one part, standing on the pommel's end face, so every step of it shrinks upward. The black pieces slide onto it from the front, in order: the grip (a collar ring and six fins), the clamp band, and the shroud. The fins are inverted-T rails. Their pommel ends slide into a comb cut in the neck, which keys the grip's rotation. The clamp's foot and the shroud's foot both stand in sockets in the base, which keys the hilt's rotation. Radial clearance on the tube is one parameter, `sleeve_clear`.

**D2 — Pins, not glue or screws.** Nothing in the assembly is bonded:
- The shroud is held on the tube by the stud. The stud's 6 mm shank passes through the lever plate, the shroud's back pad and its collar into a hole in the tube.
- The lever is held by the stud and by a rivet into the back pad, both at its front end. Its rear end rests on the tube on a boss; the rivet there is trim.
- The bolt sits on a printed dowel in two blind holes, and the bubbles strip slides into a dovetail groove in the control box.
- The trim pins (rivets, button, dowel) go into holes `trim_fit` (0.1 mm) over them on diameter. Small printed holes usually come out a little under size, so that is a friction fit on most printers, and it is untested. The coupon carries one rivet and its hole to tune it. The stud is a slip fit (0.4–0.6 mm over); on the base, the feet hold the shroud anyway.
- The hilt is held on the base by two D-section pins, pushed in from the open underside through each socket box and the tenon inside it. Their round heads stop 0.1 mm under the base's top skin whichever way a pin turns.
- The cover snaps in last, on four flexure tabs.

**D3 — The roll well is a slot, the liner is a tub.** The well is a slot cut down through the top of the label section. It runs from its flat rear end, just inside the clamp, out through the tube's front end. The liner is an open tub that slides into the slot from the front before the shroud goes on. Its rear end tucks under the clamp ring and its front tongue under the shroud's collar, so it cannot lift out. Its two ears sit in the clamp's notch, so the clamp cannot slide forward off its station either. The liner gives the roll smooth walls and a floor, and it carries the spool seats.

**D4 — Hooked spool seats.** The spool's stubs drop down a channel in each liner wall, roll forward `hook` (7 mm) along its floor, and wedge under a roof that rises toward the rear at 50°. The tape pulls the roll forward and up, into that corner. To come out, the spool has to go back 7 mm and then up, which a pull on the tape never does. The roof's 50° slope also prints without support.

**D5 — A spring hub.** The hub's six spiral arms reach 0.4 mm past the core's bore (`hub_grip`), so a roll is gripped, not loose. Both ends of the arms are chamfered: they start 0.2 mm under the bore and reach full grip 1.5 mm in, so a core pushed straight on rides up them. Lugs to stop the core with the roll centred were tried and dropped: the only room for them is a 0.7 mm flare at the top of the print, which printcheck reads as a thin wall (92/100). The cutter is made wide enough for the roll anywhere on the hub instead (D6). One stub is moulded on the hub. The other is a pin pressed into a socket at the other end, because a hub with a stub at each end has no flat face to stand on. `hub_pin_fit` tunes that press fit on the coupon.

**D6 — A printed blade.** The cutter is a 2 mm plate with eleven 60° teeth at a 1.8 mm pitch (19.8 mm across their bases), slid into a channel in the shroud's tower from behind. The tower's cheeks stand 1.5 mm above the blade's top face, 21.4 mm apart. A roll can sit up to 1.0 mm off centre (the hub floats 0.3 in the liner, the roll 0.7 along the hub), and 21.4 clears 19.05 mm tape at that offset with 0.18 mm to spare a side. The cheeks' inner top edges carry a 0.8 mm funnel, so a tape edge that lands on one slides into the channel. The tape runs from the top of the roll over the rear bar, along the land and down over the teeth. A printed PLA tooth has a tip radius of about 0.2 mm. Whether it tears your tape cleanly has not been tested. Swapping in a steel blade (a cut-down hacksaw blade or a commercial dispenser blade) is a backlog item: the channel would need a pocket for it.

**D7 — Every part prints without support.** That rule set most of the small shapes:
- Horizontal holes are teardrops with 50° roofs, pointed at whichever side is up in print.
- Grooves and dimples on faces that print on the bed are 50° V shapes, so there is nothing to bridge: the pommel end-face rings and the base's panel lines.
- Blind sockets end in cone roofs.
- The cheek grooves in the tower end in 52° slopes, and the blade's ear corners are chamfered to match.
- The liner's spool-seat roof slopes at 50°.

The 50° (not 45°) is deliberate: an exactly 45° face is a coin-flip for printcheck's overhang test, which trips at a normal within 45° of straight down.

**D8 — A heavy base, and it needs its ballast.** Printed, the dispenser is about 280 g. On a desk, at a friction coefficient of 0.4–0.8, that slides at roughly 1–2 N, about what it takes to unwind office tape, so empty it walks when you pull. One retail review of the original calls it "very light weight". The base prints top-face-down with three open ballast bays underneath, about 150 cm³ in all: steel shot fills them with roughly 0.7 kg, which raises the force to slide it several times over. The cover closes them on four snap tabs and has four 10.5 mm recesses for stick-on bumper feet.

**D9 — The roll sits higher than on the original.** At 44.4 mm, the tube's 39.6 mm bore cannot hide a standard roll. The spool axle sits 11.7 mm above the hilt's axis, so the largest roll (55 mm) clears the bore's floor by 0.8 mm. A full roll's top is then 39.2 mm above the axis. On the original it is about 26 mm above the axis, measured on the photos, with a 30-yard roll of about 47 mm. A 47 mm roll here stands about 35 mm above it. The roll shows more; it is the price of taking the rolls people actually buy. It also sits about 20 mm further forward than on the original, almost against the tower, where the original leaves a short empty channel in front of it. Moving it back would run the well further under the clamp than the clamp's ring can spare (the `z_well0` assert).

**D10 — Sizes held to a 250 × 210 × 220 printer.** The tube is 198 mm tall and the base 210 mm long. Both are asserted, and `printcheck.args` holds every part to a 250 × 210 × 220 build volume. A printer with a 180 mm bed is too small for the tube and the base.

**D11 — The cutter tower stands tall, past the published height.** The original's tower is its highest point, standing well over the emitter cup (photos 02 and 10, about 20 mm over it at this scale). The first build had it 8.6 mm over the cup, to stay near the published 3 in height. The rim moved it. The first build cut the rim the wrong way (see Bugs caught), and once the label side is cut back as on the original, the top of the rim comes forward toward the teeth. A tape torn down past the rim's edge lays its sticky side on it. The tower now stands 13.6 mm over the cup, so a tear can go 46° down before it meets the rim, anywhere across the tape, with the roll up to 1 mm off centre either way. That is asserted (`tear_min` ≥ 45°), sampled densely across that span: the lowest point falls inside the tape, not at an edge. Overall height is 84.6 mm. The published 3 in cannot hold with the photos' proportions in any case: a tower 20 mm over the cup, on a cup big enough for the tube, puts the axis about 29 mm above the desk, and the fins, which reach 28.5 mm below the axis, would sit inside a 14 mm base.

## Print orientations

| Part | Prints | Notes |
|---|---|---|
| `core` | standing on the pommel's end face | 198 mm tall; the end face carries the V rings and dimples |
| `grip` | standing on the collar's front face | the fins rise 88 mm as six rails |
| `clamp` | standing on its rear face | foot and tenon down the side |
| `shroud` | standing on its rear face | the cup opens upward; the disc ridge has 45° flanks |
| `liner` | as it stands, floor down | the window under the roll is open to the bed |
| `blade` | flat | teeth in plane |
| `base` | top face down | panel lines and socket mouths on the bed; bays open upward |
| `cover` | inner face down | bumper recesses up |
| `spool` | hub on end, pin on end | |
| `silver-trim`, `black-trim` | flanges, heads and plate faces down | |
| `base-pins` | on the flat of the D | |

## Print settings

- PLA in three colours: silver, black and grey. Prints in any one colour too.
- 0.2 mm layers, 0.4 mm nozzle, 3 perimeters, 15–20 % infill. The tube's wall is 2.4 mm, so it is all perimeter.
- No supports anywhere (D7).
- A brim on the small sets (spool, trims, base pins) and the coupon: PrusaSlicer flags low bed adhesion on their small footprints (the hub pin on its end, mostly).
- About 279 g and 26 h 41 m on PrusaSlicer's defaults (3 perimeters, 20 % infill):
  - silver 80 g;
  - black 97 g;
  - grey 102 g.

## Print this first

`saber-tape-dispenser-coupon.scad` prints the three fits a printer decides (53 minutes, 10 g):

- a 12 mm ring of the tube, relieved on its outside at the bed (the real tube never meets the bed there, so a first-layer lip on the ring would test a fit production does not have);
- a sleeve ring at `sleeve_clear`, with the sleeves' bore relief. It stands in for the grip's collar and the clamp; the shroud has the same clearance on a 1 mm smaller radius;
- the hub-pin socket (the hub's own `hub_socket()` module) and a hub pin;
- a lever-thick tab with a rivet hole (the lever's own `trim_hole()`), and a rivet.

`gate.sh` renders and gates it automatically.

1. Stand both rings on their bed faces and drop the sleeve ring over the top of the tube ring. It should slide on by hand, with no rattle.
   - Will not go on, or binds → raise `sleeve_clear` by 0.05 (0.15 → 0.20).
   - Rattles → lower it by 0.05.
2. Press the hub pin into its socket with a thumb, or in a vise. It should go in hard and stay.
   - Will not go in → raise `hub_pin_fit` by 0.05.
   - Falls out → lower it by 0.05; it may go negative.
3. Push the rivet into the tab's hole from the tab's bed face, as it goes into the lever. It should go in with a thumb and hold.
   - Will not go in → raise `trim_fit` by 0.05.
   - Falls out → lower it by 0.05.

`./scripts/render.sh saber-tape-dispenser --sweep sleeve_clear=0.10:0.30:0.05` prints a ladder of the sleeve fit in one go.

The coupon cannot show the long sleeves' straightness. The grip is 88 mm long over the tube, and a tube that leans or bows a little will be tighter than a short ring says. If the grip binds partway on, go up one more step.

## Fit proofs (what CI renders, never prints)

Each pair is intersected on its own, so a seam between two other parts can never count. Every `empty` has a `-ctrl` that must interfere.

- `fit-sleeves` — grip, clamp and shroud on the tube, the shroud 0.05 mm off the shoulder it seats on: empty. `-ctrl`: the tube grown until its spigot, the smallest radius a sleeve rides on, stands `sleeve_clear` + 0.1 mm proud of its bore: interferes at any `sleeve_clear`.
- `fit-liner` — the liner in the well, against the tube, the clamp and the shroud: empty. `-ctrl`: pushed 0.8 mm aft: interferes. `fit-liner-fwd-ctrl`: pushed 0.8 mm forward, into the shroud's collar: interferes. The aft control never reaches the shroud, so without it the shroud term could break unnoticed.
- `fit-roll` — a 55 mm roll seated and at its drop-in position, against the tube, clamp, shroud and liner: empty. `-ctrl`: a 61 mm roll: interferes.
- `fit-spool` — the spool's stubs in the liner's seats: empty. `-ctrl`: lifted 0.6 mm into the roof: interferes.
- `fit-blade` — the blade in its channel: empty. `-ctrl`: lifted 0.5 mm: interferes.
- `fit-base` — the feet's tenons in the base sockets and clear of the cover, with the base pins through them, the hilt 0.05 mm above its shoulders, and the pins' heads under the base's top skin: empty. `-ctrl`: slid 1.2 mm along the axis, and the pins lifted 0.5 mm: interferes.
- `fit-trims` — every trim against what it sits on or passes through (lever, stud, rivets, button, bolt, dowel, bubbles, emitter disc), each 0.05 mm off its seat: empty. `-ctrl`: each pushed 0.5 mm onto its seat: interferes.

## Gate evidence

`OPENSCAD_BIN=openscad-nightly OPENSCAD_ARGS=--backend=manifold ./scripts/gate.sh --slice saber-tape-dispenser` exits 0 in about 35 s, the same backend as CI's render gate. Thirteen parts score 100/100, and each slices:

| Part | Size (mm) | Test-slice, PrusaSlicer defaults |
|---|---|---|
| `core` | 54 × 54 × 198 | 5 h 46 m, 76.9 g |
| `grip` | 53 × 57 × 88.6 | 6 h 00 m, 32.5 g |
| `clamp` | 60 × 63 × 35.5 | 1 h 21 m, 18.0 g |
| `shroud` | 55.5 × 80 × 37 | 1 h 23 m, 18.2 g |
| `liner` | 78 × 24 × 35 | 1 h 19 m, 15.3 g |
| `blade` | 23.5 × 20.4 × 2 | 5 m, 1.0 g |
| `base` | 210 × 88.9 × 14 | 5 h 40 m, 66.8 g |
| `cover` | 206 × 86.5 × 2 | 3 h 16 m, 34.5 g |
| `spool` | 36 × 26 × 22 | 40 m, 5.7 g |
| `silver-trim` | 51 × 32 × 17 | 22 m, 2.2 g |
| `black-trim` | 115 × 54 × 8 | 45 m, 7.0 g |
| `base-pins` | 24 × 15 × 4 | 4 m, 0.8 g |
| `saber-tape-dispenser-coupon` | 107 × 81 × 12 | 53 m, 9.9 g |

The seven fit proofs are empty, and their eight controls interfere (fit-sleeves 2632, fit-liner 96 aft and 48 forward, fit-roll 298, fit-spool 118, fit-blade 44, fit-base 1960, fit-trims 7692 facets). The plate holds 12 separate objects, as declared.

**Support-free, checked, not assumed.** printcheck reads face angles. A feature that starts in mid-air can still score 100/100. So every part was also sliced a second time with PrusaSlicer's automatic supports switched on. The pass mark is zero support material in the G-code. Every part passes. Five did not on the first try; see Bugs caught.

**Off-default parameters, tried.** A parameter that only works at its default is not a parameter. The knobs on the page were rendered off-default, and each part was printchecked, with all fifteen fit proofs and controls run:

| Override | Result |
|---|---|
| `label_d` 41, 42, 43, 45, 45.4 | 100/100 on every hilt part and the base; the seven fits empty, the eight controls interfere |
| `label_d` 46, 47, 47.8 (the photo measurement) with `axis_h` 29.8, 30.3, 30.7 | the same |
| `label_d` 45.5 at the default `axis_h` | the render stops and names the `axis_h` it needs (the fins would reach the base) |
| `label_d` 40 | the render stops: the spool would ride 0.3 mm under the liner's rim |
| `tape_w` 12.7, 19.1 | clean |
| `tape_w` 19.2 | the render stops: a roll 1 mm off centre could rub the cheeks |
| `roll_od_max` 45, 50, 58 | clean |
| `roll_od_max` 59 | the render stops: the well would reach too far into the clamp |
| `rim_cut` 18.9 / 20.6 | the render stops: a 44.9° tear lays on the rim / the front lip reaches the flare (19 and 20.5 pass) |

## Fidelity to the photos

Reproduced:
- the knurled pommel ring (80 ribs), and on its end face two rings with eight holes on each and one in the centre (17, as in photo 09), and the ribbed neck;
- six inverted-T grip fins, the collar ring, and the clamp band with its beads;
- the two-tier control box with its bolt and the strip of five bubbles;
- the label section with a blank recessed panel where the sticker was, and two vent slots in the positions the pose fit gave;
- the emitter shroud: collar, 40° flare, cup with its rim cut back 20 mm on the label side (the back lip the long one), and the cutter tower standing tall over the cup;
- the black lever plate on the back with the stud, two rivets and the button;
- the grey slab with its panel lines: two rows of seven panels along the front and one along the back, with a jog at every joint and the second row's joints half a panel along, the hilt overhanging both ends.

Not reproduced:
- the light and sound. There are no electronics, and the emitter disc is a plain cap;
- the sticker text and any logo or franchise name;
- the silver oval ring on the shroud's back (backlog);
- the vent slots' round ends: here they are square-ended blind recesses, 1.2 mm deep, with a 45° top edge for the standing print. The original's read as round-ended through-holes;
- exact scale and height (D9, D11 and the measurement table), and the roll's position along the well (D9).

## Bugs caught (and what caught them)

- **Parts placed in the wrong frame.** The first assembly put the liner and the cutter tower on the wrong axes, a misreading of what `rotate([90, 0, 90])` maps where. Caught on the first preview. The liner, blade and trims are now placed with explicit matrices whose columns say which axis goes where.
- **A grip that was not watertight.** `mirror([0, 0, 0])` was used to mean "no mirror" in the bore relief, which is a degenerate transform. Caught by printcheck. The relief now uses `scale([1, 1, dir])`, and starts inside the bore so it never shares a surface with it.
- **The clamp could slide forward along the tube.** Nothing stopped it once the shroud was the only thing in front of it, 50 mm away. Caught by a mechanics review of the assembly order. The liner grew two ears that sit in the clamp's notch, and the liner now goes in after the clamp, from the front.
- **The shroud scored 59/100: non-manifold edges on its bed face.** The shoulder station was 185.9 mm. In the print pose that number is shifted to 0, and the faces that meet there came out of the export a rounding error apart. Caught by printcheck. `label_l` became 50.5, so the station is 186, a value every grid holds exactly. Rule kept since: stations that become bed planes are multiples of 0.5.
- **Thin-wall and overhang warnings on the shroud.** The floor of the stud hole was 0.4 mm thick and the cup wall thinned to 0.62 mm in the flare. Teardrop roofs at exactly 45° were counted as overhang, and the tenon's pin-hole roof was thin. A rivet's blind-hole floor was thin too. Caught by printcheck. Fixed in turn:
  - the stud moved to `z_s + 4.2`;
  - `col_l` went from 12 to 10.5;
  - the teardrops became the repo-local `td_hole` with 50° roofs;
  - the tenons grew to 11 and 9 mm;
  - `rivet_l` became 4 mm and the blind hole's start is computed from it.
- **Thin walls on the black trim.** The emitter disc's V ring was cut on the wrong face. Caught by printcheck; mirrored.
- **`fit-base` interfered by 244 facets.** The base-pin placement added `base_x0` twice. Caught by the fit proof; removed.
- **`fit-spool-ctrl` came out empty.** The seat's roof did not reach over the stub (the hook was 3 mm on a 6.4 mm stub), so lifting the spool hit nothing. Caught by the control. That was a real defect, not only a test gap: the spool could lift straight out. `hook` became 7 mm and the roof a 50° wedge.
- **Five parts asked the slicer for support,** all at 100/100 in printcheck. Caught by the auto-support slice (Gate evidence), not by printcheck:
  - the liner's flat 7 mm seat roof → the 50° wedge;
  - the clamp's bolt peg tip → the dowel and two blind holes;
  - the shroud's cheek-groove ends → 52° slopes, with the blade's ears chamfered to match;
  - the silver-trim set's bolt socket ceiling and stud groove → a cone roof and 50° flanks;
  - the core's end-face engravings → `v_ring` and `v_dot` redrawn with 50° walls.
- **`label_d` was a parameter that did not work.** It was labelled as setting the hilt's scale, but every radius round the tube (pommel ring, neck, fins, collar, clamp, box, shroud, cup, cutter height) was a fixed number. At 47.8 mm the clamp wall would have been 0.35 mm, and no assert fired. Caught by trying the page's parameters off-default. The radii are now offsets from the tube's radius, with the same wall thicknesses at every diameter; the default geometry came out identical, volume for volume.
- **A vertex on a plane at `label_d = 42`.** The clamp's band is a 96-facet revolve. At a 42 mm tube its bed chamfer has radius 22.6, exactly twice the control box's top plane at 11.3, so a vertex at 30° sat on that plane. The export had two non-manifold edges and scored 67/100. Caught by the same sweep. The band is now turned half a facet (1.875°), so no vertex sits at a round angle.
- **Spool seats too shallow on a thin tube.** At `label_d = 40` the spool rides so high that the seat's roof is 0.3 mm under the liner's rim. That leaves a sliver wall and a roof that barely covers the stub. Caught by the sweep (printcheck thin wall). An assert now needs 1.5 mm.
- **A tape wider than the cutter.** `tape_w` was free while the cutter's land is a fixed 19.6 mm, so wider tape would run off the teeth. An assert now stops it.
- **The roll in the default export.** `show_roll` defaulted to true, so a full render of the default would carry the roll and its tape as printed plastic. That is the file the site's workbench offers to download; another design in this repo shipped the same bug. It now defaults to false, and the shots that show the roll ask for it.
- **Fourteen findings from an independent review.** Four reviewers each took one lens: printability, use, fidelity to the photos, and the code's mechanics. Then a second agent per lens tried to refute each finding by re-measuring it. Fourteen survived, in whole or in part. One was refuted: the control box sits where the pose fit puts it. Fixed:
  - *The bolt's flange sat 10 mm³ into the clamp band* where the band rises out of the box top, so the bolt could not seat. `x_bolt` is now derived from where the band crosses `box_top`, with 0.15 mm to spare, and the flange went from 9.9 to 9.0 mm so it stays on the box's upper tier. `fit-trims` now intersects every trim with its host; nothing did before.
  - *The base pins' heads stood 0.4 mm into the base's top skin* when the D's flat faced down. The head is now 5 mm round, 0.1 mm under the skin whichever way the pin turns, and `fit-base` checks the pins against the base.
  - *The tape had 0.275 mm a side between the cutter's cheeks,* but the roll can sit 1.0 mm off centre. The land is 21.4 mm wide now (D6), with a funnel on the cheeks.
  - *The rim was cut the wrong way.* It pivoted on its bottom lip, so the top was cut back. The multi-view pose fit puts the long lip at the back and the label side cut back about 23 mm at the photos' scale. This design cuts it back 20 mm (`rim_cut`), as far as the 37 mm shroud allows before the front lip reaches the flare. That needed the taller tower (D11).
  - *The lever's front rivet hole was positioned from the shroud and the lever's length was fixed,* so a longer `label_l` walked the rivet off the lever's end. The lever's front end is now tied to the shroud too, and asserted.
  - *The rear rivet's blind hole was 0.6 mm shorter than its shank,* so its head stood proud. Now 0.3 mm deeper than the shank, as the pad's hole is.
  - *The coupon's tube ring had a sharp bed edge* while its bore, which mates nothing, carried the relief. A first-layer lip there would have read as a tight sleeve fit, and the fix would have loosened ten hours of sleeves. The relief moved to the ring's outside, and the coupon's hub socket is now the hub's own module, not a copy.
  - *Fits that start on the bed had no first-layer relief:* the blade's way into the tower, and the trim holes in the lever and the bolt. Each now opens through a relief, the emitter disc's leading edge is chamfered, and the bubbles strip's base corners are cut back 0.5 mm, because its first layer, laid as a prism of its mid-height width, was 0.05 mm a side wider than the groove at that depth.
  - *`fit-liner-ctrl` never reached the shroud,* so the shroud term of `fit-liner` was untested. `fit-liner-fwd-ctrl` pushes the liner forward into it.
  - Smaller: the arms of the hub got lead-ins, the base's panels a regular rhythm, the pommel's end face the photo's 17 holes, the docs the real `label_d` threshold (45.4 at the default `axis_h`), the true tooth span, and the coupon on the brim list. A dead variable went.
- **Four findings from the PR's automated code review,** each reproduced before it was fixed:
  - *The tear guard sampled three points on a centred tape.* The roll can sit 1 mm off centre, and the lowest tear angle falls inside the tape. At `label_d` 41, `tape_w` 12.7 and `rim_cut` 19 it passed at 45.2° while the true minimum was 44.9°. It is now sampled densely over the whole span the tape can reach. The default stays at 45.97°, and `rim_cut` 19 drops from 45.03° to 45.02°, so the documented ranges hold.
  - *`base_h` had no guard against the cover.* At 10 mm the feet's 9 mm tenons reached 1 mm into the cover and stopped it closing, and `fit-base` never looked at the cover. It does now, and an assert names the height it needs (11.5 mm with the default cover).
  - *The clamp's dowel socket was a fixed 0.1 mm over the dowel,* while the bolt's followed `trim_fit`. Loosening `trim_fit` after the coupon would only have loosened one end. Both follow it now.
  - *`fit-sleeves-ctrl` grew the tube a fixed 1.2 %,* about 0.25 mm at the spigot. At `sleeve_clear` 0.30, the top of the documented sweep, it went blind and CI would have failed a valid fit. Its growth now follows `sleeve_clear`.
- **"Long bridging extrusions" on the base.** The panel lines were square 1 × 0.6 mm channels on a face that prints on the bed. The layer over each channel bridged it along its whole length. PrusaSlicer's stability alert caught it; it neither failed the gate nor asked for support. The lines are now 50° V grooves, the same as the pommel's end face.

## Session-resume context

- Entry: `saber-tape-dispenser.scad`. Coupon: `saber-tape-dispenser-coupon.scad`. Style: none.
- Branch `claude/stoic-ride-xq1vnt`. No design-brief issue was filed: the brief is the owner's photos, summarised in Goal.
- Nothing has been printed. The first field test should answer, in this order:
  1. does the coupon's sleeve ring slide on at 0.15 without rattle, and does the hub pin press in at 0;
  2. does the grip slide the full length of the tube, and does the clamp's foot line up with the shroud's when both stand in the base;
  3. does a roll of your tape go onto the hub by hand and stay gripped, and does the spool drop in, roll forward and stay put under a hard pull;
  4. does the printed blade tear the tape cleanly, and does the tape catch on the cheeks or lay on the cup's rim when torn. If the blade fails, that is the steel-blade backlog item;
  5. with ballast in the base, does the dispenser stay put when you pull tape one-handed;
  6. does the cover stay snapped in with the ballast's weight on it;
  7. do the trim pins hold at `trim_fit` 0.1, as the coupon's rivet says.
- Open, for the owner: whether this look-alike of a licensed commercial product belongs in the public catalog and on the site (`PM.md`, Open decisions).

## Field test log

_Real prints of this design, newest at the bottom. See templates/FIELD-TEST.md
and docs/print-feedback.md for the convention._

(none yet)
