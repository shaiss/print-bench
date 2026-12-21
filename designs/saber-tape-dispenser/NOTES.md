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
- Fit proofs, never printed (`ci.fitchecks`): `fit-sleeves`, `fit-liner`, `fit-roll`, `fit-spool`, `fit-spool-drop`, `fit-blade`, `fit-blade-in`, `fit-base`, `fit-trims`, their `-ctrl` twins, `fit-liner-fwd-ctrl`, `fit-blade-back-ctrl`, `fit-blade-fwd-ctrl` and `fit-base-cover-ctrl`.
- `cutaway` and `kit` exist only for the preview cameras, and so do `show_roll` and `roll_od_shown`.

## Key decisions

**D1 — Silver core, sleeves slide on.** The silver of the original is one tube: the pommel, the ribbed neck, the exposed tube between the fins and the label section. It prints as one part, standing on the pommel's end face, so every step of it shrinks upward. The black pieces slide onto it from the front, in order: the grip (a collar ring and six fins), the clamp band, and the shroud. The fins are inverted-T rails. Their pommel ends slide into a comb cut in the neck, which keys the grip's rotation. The clamp's foot and the shroud's foot both stand in sockets in the base, which keys the hilt's rotation. Radial clearance on the tube is one parameter, `sleeve_clear`.

**D2 — Pins, not glue or screws.** Nothing in the assembly is bonded:
- The shroud is held on the tube by the stud. The stud's 6 mm shank passes through the lever plate, the shroud's back pad and its collar into a hole in the tube. Nothing covers its head, so it stays in by its own fit: a `side_fit` friction fit over the 6.6 mm it runs through the collar and pad. It is a slip fit in the lever (0.4 mm over) and the tube (0.6 mm over), which leaves room to line the holes up.
- The lever's front end is held down by the stud's head, which bears on its outer face, and by its front rivet, a friction fit in both the lever (`trim_fit`) and the pad (`side_fit`). That rivet only reaches 1.5 mm into the pad, so it is the second hold, not the first. The lever's rear end rests on the tube on a boss; the rivet there is trim.
- The bolt sits on a printed dowel in two blind holes, and the bubbles strip slides into a dovetail groove in the control box.
- The trim pins (rivets, button, dowel) go into holes `trim_fit` (0.1 mm) over them on diameter. Small printed holes usually come out a little under size, so that is a friction fit on most printers, and it is untested. The coupon carries one rivet and its hole to tune it. That hole stands vertical in a flat tab. One trim hole does not: the dowel's socket in the clamp's box top lies on its side as the clamp prints, and stays on `trim_fit`, so the tab only approximates it. The stud's and the front rivet's holes in the shroud are teardrops lying on their side, and a horizontal hole prints a little differently, so they have their own knob, `side_fit`, and the coupon a standing block with the stud's hole to tune it. The front rivet's 3 mm hole follows the same value; nothing on the coupon prints one like it. On the base, the feet hold the shroud anyway.
- The hilt is held on the base by two D-section pins, pushed in from the open underside through each socket box and the tenon inside it. Their round heads stop 0.1 mm under the base's top skin whichever way a pin turns.
- The cover snaps in last, on four flexure tabs.

**D3 — The roll well is a slot, the liner is a tub.** The well is a slot cut down through the top of the label section. It runs from its flat rear end, just inside the clamp, out through the tube's front end. The liner is an open tub that slides into the slot from the front before the shroud goes on. Its rear end tucks under the clamp ring and its front tongue under the shroud's collar, so it cannot lift out. Its two ears sit in the clamp's notch, so the clamp cannot slide forward off its station either. The liner gives the roll smooth walls and a floor, and it carries the spool seats.

**D4 — Hooked spool seats.** The spool's stubs drop down a channel in each liner wall, roll forward `hook` (7 mm at the defaults) along its floor, and wedge under a roof that rises toward the rear at 50°. The tape pulls the roll forward and up, into that corner. To come out, the spool has to go back `hook` and then up, which a pull on the tape never does. The roof's 50° slope also prints without support. The roof leans back over the channel, and further the lower the axle sits, so `hook` is derived: 7 mm, or more when a smaller roll, narrower tape or a fatter tube lowers the axle, enough that the channel is still a full stub wide at the rim. `fit-spool-drop` proves the way in.

Changing an empty roll (review round 6, from Drik's 16:21 review; calculated, not measured). Drik expected the bare core to sit down in the well, below anything a finger can pinch. The geometry says otherwise, if only just: the band you can grip is thin. The axle is at the same height seated and rolled back to the channel, so the bare core's top stands 5.8 mm plus the core's cardboard wall above the liner's rim (the design models the core's bore, not its wall). The tube is slotted away under the core, and the slot's edges sit level with the rim; the core's top is also 2.2 mm plus that wall above the top of the tube's full round, which the slot cuts away here. Seen from the side, what stands above the rim is a segment of disc: cardboard in a band one wall wide round its curve, and the hub's end inside it, 0.7 mm proud of the cardboard on a centred roll. Seated, no part of the hilt rises above the rim directly beside the core's flat sides, where fingers pinch. With the spool rolled back to the channel first, as the page says, the clamp's front bead comes level with the core's rear edge, 3 mm out from each side on a centred roll; beside the core it stands up to 2.2 mm above the rim with a 3 mm wall (0.4 mm with a 2 mm wall; the bead itself is 3.2 mm tall just behind the core), so pinch toward the front. A bare core has no tape pulling it up, so its stubs rest on the channel's floor and every height here is 0.2 mm lower. Whether that is enough to grip is field-test question 3.

**D5 — A spring hub.** The hub's six spiral arms reach 0.4 mm past the core's bore (`hub_grip`), so a roll is gripped, not loose. Both ends of the arms are chamfered: they start 0.2 mm under the bore and reach full grip 1.5 mm in, so a core pushed straight on rides up them. Lugs to stop the core with the roll centred were tried and dropped: the only room for them is a 0.7 mm flare at the top of the print, which printcheck reads as a thin wall (92/100). The cutter is made wide enough for the roll anywhere on the hub instead (D6). One stub is moulded on the hub. The other is a pin pressed into a socket at the other end, because a hub with a stub at each end has no flat face to stand on. `hub_pin_fit` tunes that press fit on the coupon.

**D6 — A printed blade.** The cutter is a 2 mm plate with eleven 60° teeth at a 1.8 mm pitch (19.8 mm across their bases), slid into a channel in the shroud's tower from behind. The tower's cheeks stand 1.5 mm above the blade's top face, 21.4 mm apart. A roll can sit up to 1.0 mm off centre (the hub floats 0.3 in the liner, the roll 0.7 along the hub), and 21.4 clears 19.05 mm tape at that offset with 0.18 mm to spare a side. The cheeks' inner top edges carry a 0.8 mm funnel, so a tape edge that lands on one slides into the channel. The tape runs from the top of the roll over the rear bar, along the land and down over the teeth. A printed PLA tooth has a tip radius of about 0.2 mm. Whether it tears your tape cleanly has not been tested. Swapping in a steel blade (a cut-down hacksaw blade or a commercial dispenser blade) is a backlog item: the channel would need a pocket for it.

The blade clicks in. A 1 mm slit from its tail frees a 1.2 mm arm along each ear, 14 mm long, and near the tail each arm carries a catch that stands `blade_snap` (0.35 mm) into the groove's wall. The catch leads in at 30° to the slide and holds on a 45° back face. It drops into a notch cut in the wall: the largest catch the guard allows (0.5 mm) swept over the blade's 0.46 mm of play to its front stop, grown by `blade_clear`. A smaller catch shares that notch's holding face and sits inside it, so a blade reprinted at any `blade_snap` fits the shroud already printed. From where it is drawn (0.46 mm behind its front stop) the blade meets the holding face after 0.21 mm back; from home, where the land's slope keeps it, after about 0.67 mm. The arm reaches about 9.6 mm from its root to the catch, so springing it 0.35 mm bends the root 0.7 % (1.0 % at `blade_snap` 0.5, still under PLA's yield) for about 1.2 N a side. With friction at 0.3 that is about 2.5 N to push the blade home and 4.5 N to pull it back out; gravity on the 1 g blade is 0.01 N. Its free tail swings 1.6 times as far as the catch, 0.56 mm (0.82 at 0.5), into the 1 mm slit, and a guard keeps 0.15 mm of slit open. As the shroud prints, the notch's holding face faces up and the lead-in face over it stands about 60° from the bed, so the shroud still needs no support. Each notch leaves 0.95 mm of tower wall behind it, which caps `blade_clear` at 0.3. The slits lie under the band a tape edge can run in, but the taut tape runs from the rear bar to the teeth clear of the land; only the slack end after a tear lies on it. (Added in review round 2, from the owner's review: nothing held the blade; see Bugs caught.)

A blade that drags going in needs the right knob (review round 4, from Jane's round-3 review, which proposed a light file pass on the bed face or `blade_clear` +0.05). `blade_clear` sets the channel only across the blade's thickness, and grows the notches; the ears' 0.15 mm in-plane gap to the grooves' walls is fixed in `blade_e`. A first-layer flare on the bed face is in that plane, so the page sends it to a file or the slicer's elephant-foot compensation first, and to `blade_clear` (a shroud reprint) only if the blade still drags. A blade that slides in but stops short of the click is the catches, and the page sends that to `blade_snap`.

**D7 — Every part prints without support.** That rule set most of the small shapes:
- Horizontal holes are teardrops with 50° roofs, pointed at whichever side is up in print.
- Grooves and dimples on faces that print on the bed are 50° V shapes, so there is nothing to bridge: the pommel end-face rings and the base's panel lines.
- Blind sockets end in cone roofs.
- The cheek grooves in the tower end in 52° slopes, and the blade's ear corners are chamfered to match.
- The liner's spool-seat roof slopes at 50°.

The 50° (not 45°) is deliberate: an exactly 45° face is a coin-flip for printcheck's overhang test, which trips at a normal within 45° of straight down.

**D8 — A heavy base, and it needs its ballast.** Printed, the dispenser is about 280 g. On a desk, at a friction coefficient of 0.4–0.8, that slides at roughly 1–2 N, about what it takes to unwind office tape, so empty it walks when you pull. One retail review of the original calls it "very light weight". The base prints top-face-down with three open ballast bays underneath, about 150 cm³ in all: steel shot fills them with roughly 0.7 kg, which raises the force to slide it several times over. The cover closes them on four snap tabs and has four 10.5 mm recesses for stick-on bumper feet.

**D9 — The roll sits higher than on the original.** At 44.4 mm, the tube's 39.6 mm bore cannot hide a standard roll. The spool axle sits 11.7 mm above the hilt's axis, so the largest roll (55 mm) clears the bore's floor by 0.8 mm. A full roll's top is then 39.2 mm above the axis. On the original it is about 26 mm above the axis, measured on the photos, with a roll of about 47 mm, probably a part-used 30-yard roll (a full one calculates to 51 to 56 mm; see the queued engineering notes). A 47 mm roll here stands about 35 mm above it. The roll shows more; it is the price of taking the rolls people actually buy. It also sits about 20 mm further forward than on the original, almost against the tower, where the original leaves a short empty channel in front of it. Moving it back would run the well further under the clamp than the clamp's ring can spare (the `z_well0` assert).

**D10 — Sizes held to a 250 × 210 × 220 printer.** The tube is 198 mm tall and the base 210 mm long. Both are asserted, and `printcheck.args` holds every part to a 250 × 210 × 220 build volume. A printer with a 180 mm bed is too small for the tube and the base.

**D11 — The cutter tower stands tall, past the published height.** The original's tower is its highest point, standing well over the emitter cup (photos 02 and 10, about 20 mm over it at this scale). The first build had it 8.6 mm over the cup, to stay near the published 3 in height. The rim moved it. The first build cut the rim the wrong way (see Bugs caught), and once the label side is cut back as on the original, the top of the rim comes forward toward the teeth. A tape torn down past the rim's edge lays its sticky side on it. The tower now stands 13.6 mm over the cup, so a tear can go 46° down before it meets the rim, anywhere across the tape, with the roll up to 1 mm off centre either way. That is asserted (`tear_min` ≥ 45°), sampled densely across that span: the lowest point falls inside the tape, not at an edge. Overall height is 84.6 mm. The published 3 in cannot hold with the photos' proportions in any case: a tower 20 mm over the cup, on a cup big enough for the tube, puts the axis about 29 mm above the desk, and the fins, which reach 28.5 mm below the axis, would sit inside a 14 mm base.

Whether that leaves room for a hand is not something a render or the gate can answer (review round 4, from Drik's [hunch] of a hard edge over the teeth). What the geometry says, with the blade as drawn (at home it sits 0.46 mm further forward along the land: the tips come about 0.45 mm nearer the rim and 0.1 mm lower, the tower's face ends up about 2.0 mm behind them, and the 45° clearance opens to about 0.5 mm): the rim is cut for the tape, not for a knuckle. Nothing stands forward of the teeth above the 45° line down from them: the assembly intersected with that wedge renders empty, and the same wedge 0.36 mm lower (0.25 mm square to the tape) catches the rim. The tower's front face is 1.6 mm behind the tips, and its highest edges, the first a knuckle reaching back over the teeth meets, are the cheeks' square front corners, 1.8 mm above the tips (1.5 mm above the blade's face under them), either side of the land. Below the tape, the cup's rim starts 2.6 mm forward of the teeth on the show side and 10.2 mm on the lever side, 8.5 mm below them at the tape's centre and 10.6 mm at its edges. At a 45° tear the tape passes about 0.25 mm over it, near the lever-side edge. So fingers above the tape and forward of the teeth meet nothing; reaching back over the teeth, the cheeks' corners are the first edge they find; and a thumb under the tape in a short pinch reaches the rim about 10 mm from the teeth. Whether any of that catches in a real tear is field-test question 4. If the cheeks' corners do, a small chamfer on their front top edges is the fix; the tape runs between the cheeks, below their tops.

**Queued engineering notes** (review rounds 4, 8 and 11; none is taken, each rides the next change to its part):
- *Wider tooth tips* (Jane, round 3; queued with B1). Each tooth ends in a 0.44 mm flat, one line of a 0.4 mm nozzle, so it prints as a single squeezed wall and rounds off, to the 0.2 mm tip radius D6 expects. Flats of about 0.6 mm, a line and a half, print a firmer point on a slightly blunter tooth. The change is the tooth polygon's ±0.22 tip, to ±0.3, and nothing else: only the blade reprints (6 minutes), and it fits any shroud. Not taken now: the profile is photo-measured, and neither blade has torn tape yet. If field-test question 4's tear is ragged, try it before a steel blade (B1). Jane's 20:12 bench reading agrees on the direction and goes further: a flat two line widths wide, about 0.85 mm (±0.43 in the polygon, a blunter tooth again), prints as a wear land rather than rounding off. The field test picks the width. Her advice to print a spare blade or three while the profile is tuned rides the same change; her other bench note, that the small sets can share one multi-colour plate, is recorded here with it.
- *The button's flange at 0.4 mm* (Jane, round 3). Its retaining ring is 0.3 mm thick, so at 0.2 mm layers it prints as one layer or two depending on where the layer grid falls, and its hold varies from printer to printer. At 0.4 it is two layers everywhere. Probed: with the ring at 0.4, `fit-trims` stays empty, its control still interferes, and the black-trim set scores 100/100. It is not a failure as it stands: the cone under the ring supports it, and printcheck passes it.
- *The lip over each cheek groove* (found while checking the knuckle numbers in round 4; no review raised it). The cheek above each groove holds a blade ear down. Between the funnel's 45° face and the groove's roof that lip is 0.55 mm thick at its inner edge, thickening to about 1.33 mm where the funnel ends, so its edge is under the 0.8 mm floor. It is a chamfer's feather edge, not a free wall, and printcheck passes the shroud. Field-test question 8 watches whether it chips. The edge is `cheek_h` − `funnel` − `blade_clear`, so raising `blade_clear` for a tight blade (Assembly step 6) thins it too, to 0.5 mm at 0.2. If it chips, set `funnel` (0.8, in the Hidden constants) to 0.7 − `blade_clear` (0.55 at the default) to bring the edge to 0.8 mm, at the cost of a smaller lead-in for a tape edge. Jane (20:12) expects it to print as a soft step rather than a crisp lip on a 0.4 mm nozzle, and the page promises no crisp lip.
- *The roll comment in the `.scad`* (found while checking the tape sizes in review round 8, no review raised it; the 19:04 triage queued it for the next commit that changes the geometry). The comment on `roll_od_max` puts the 30 yd roll that a commercial dispenser ships with at "about 47" mm. That is the photo measurement (D9), but a full 30 yd roll of office tape calculates to about 51 to 56 mm, so the photographed roll was probably part used, or shorter than 30 yd. Editing the `.scad` on its own moves the regen stamp and re-renders every preview, so the fix waits for a geometry change.
- *The bumper recesses' depth* (Jane, 17:33; queued with B3). The cover's four recesses for the stick-on feet are 0.5 mm deep in a 2.0 mm cover. With 0.2 mm layers and a 0.2 mm first layer, their floor falls exactly at a layer's mid-height, where the slicer cuts it, so they print two layers deep or three. Made 0.4 or 0.6 mm deep, they print exactly two or three. It changes only how far the feet sit in; printcheck passes the cover as it is.
- *The liner and the well's edges* (Jane, 20:12; each fix rides the next change to its own part, with field-test question 3 as the gate, since a roll change is when fingers are in the well). Jane read three things in `well`: a thin rail over the well opening where fingers pry, square inside corners where the tub's floor meets its walls, and a thin free vane on the tub's side wall. Checked against the `.scad`: no part of the tube or the liner spans the opening (only the spool does, between its seats). The strip along the top of the well is the edge of the tube's own wall where the roll's slot cuts it, 2.4 mm thick (six lines) and part of the 198 mm tube; the liner's side walls, front wall, floor and ears are 1.6 mm (four lines), its rear wall 3.6. The vane is one of the hub's six spiral arms, 1.2 mm thick by design, the spring that grips the core: it is gone from `well` when the spool is left out of the render. The inside corners are square, as she says. The liner stays in the well through a roll change (only the spool and the roll come out), so those corners do not flex with every change. If question 3's pinch finds the well hard on fingers, a rounded edge on the tube's slot (the next change to `core`) and a chamfer where the liner's walls meet its floor (the next change to `liner`) are the first things to try.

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
- A brim on the small sets (spool, trims, base pins) and the coupon: PrusaSlicer flags low bed adhesion on their small footprints (the hub pin on its end, mostly). Also on the grip (review round 8, from Jane's 17:33 review), which PrusaSlicer doesn't flag: it stands 88.6 mm tall on a collar ring 3 mm wide, and its fins don't reach the bed. The tube needs none and isn't flagged either: its first layer is 1952 mm², 80 % of it an unbroken outer ring. The page still offers one as optional insurance, since the tube stands 198 mm tall for almost six hours (review round 10, from Jane's 19:32 review). PrusaSlicer's default brim type (outer only) stays outside a part's edge, about 12 mm from the tube's end-face rings and dimples; outer and inner lays brim in them and inside the grip's bore. Measured on the mesh and in the G-code, at CI's slicer settings.
- About 279 g and 26 h 41 m on PrusaSlicer's defaults (3 perimeters, 20 % infill):
  - silver 80 g;
  - black 97 g;
  - grey 102 g.

## Print this first

`saber-tape-dispenser-coupon.scad` prints the four fits a printer decides (68 minutes, 11 g):

- a 12 mm ring of the tube, relieved on its outside at the bed (the real tube never meets the bed there, so a first-layer lip on the ring would test a fit production does not have);
- a sleeve ring at `sleeve_clear`, with the sleeves' bore relief. It stands in for the grip's collar and the clamp; the shroud has the same clearance on a 1 mm smaller radius;
- the hub-pin socket (the hub's own `hub_socket()` module) and a hub pin;
- a lever-thick tab with a rivet hole (the lever's own `trim_hole()`), and a rivet;
- a 13 mm block standing as the shroud prints, with the stud's side hole (the shroud's own `td_hole()` at `side_fit`) through the 6.6 mm the stud grips in the shroud, and a stud-size gauge pin.

`gate.sh` renders and gates it automatically.

Pop the pieces off over a tray: the hub pin, the rivet and the gauge pin are small enough to roll away (review round 10, from Jane's 19:32 review). A tether sprue, a docking pocket or a tear-off keeper tab (review round 11, from Jane's 20:12 review) would keep them on the coupon, but each is geometry, and this version's geometry is closed.

1. Stand both rings on their bed faces and drop the sleeve ring over the top of the tube ring. It should slide on by hand, with no rattle.
   - Will not go on, or binds → raise `sleeve_clear` by 0.05 (0.15 → 0.20).
   - Rattles → lower it by 0.05.
2. Press the hub pin into its socket with a thumb, or in a vise. It should go in hard and stay.
   - Will not go in → raise `hub_pin_fit` by 0.05.
   - Falls out → lower it by 0.05; it may go negative.
3. Push the rivet into the tab's hole from the tab's bed face, as it goes into the lever. It should go in with a thumb and hold.
   - Will not go in → raise `trim_fit` by 0.05.
   - Falls out → lower it by 0.05; at 0 and below it is a press fit (and `fit-trims` then reports interference, by design).
4. Push the gauge pin through the standing block's side hole. It is the stud's hole in the shroud, printed lying on its side as there. It should go in with a firm push and hold.
   - Will not go in → raise `side_fit` by 0.05.
   - Falls out → lower it by 0.05. (Added in review round 1, from the diff review: the stud's friction fit holds the shroud on, and the rivet tab's vertical hole cannot predict it.)
5. Print the `spool` set as well (40 min, 6 g) and push the hub into the roll the owner will actually load. The hub's pin is not in yet, so lead with the end that has its socket and push on the stub moulded on the other end, not on the arms, which are the spring that grips (review round 12). The coupon tunes the printer; nothing tunes the cardboard, and core bores vary more from brand to brand than printers do. Spins loose → raise `hub_grip` by 0.1 (it is in Hidden); will not go in → lower it by 0.1. (Added in review round 1, from Jane's review.)
6. Print the `blade` alone (about 6 minutes, 1 g) and tear your own tape over its teeth by hand before the long parts. The cut is the product's one job and the action repeated most, thousands of times a year, and nothing else in this list tests it. If it will not tear cleanly, stop: that is field-test question 4 answered early, and a steel blade is B1. (Added in review round 2, from Drik's review.)

`./scripts/render.sh saber-tape-dispenser --sweep sleeve_clear=0.10:0.30:0.05` prints a ladder of the sleeve fit in one go.

The coupon cannot show the long sleeves' straightness. The grip is 88 mm long over the tube, and a tube that leans or bows a little will be tighter than a short ring says. If the grip binds partway on, go up one more step.

## Preview history

- **Round 1 (PR #1155): the `coupon` camera was reframed in place**, from `26,9,6,50,0,25,200` to `21,12,3,22,0,0,225`. At the old 50° tilt the small pieces overlapped the tube ring and the socket block, so the sleeve ring's wall, the one thing the shot exists to show, was hard to read. Jane raised it while the freeze window was still open and the PM ruled it act-now for that round only. From here the camera is frozen: a new view of the coupon needs a new line.
- **Engineering note, not taken: deeper knurl flutes.** Jane expects the 80 ribs to print as soft reeding on a 0.4 mm nozzle. Opening the flutes to about 0.45 of the pitch (a 0.9 mm gap at the root) would print crisper, but the 80-rib count is photo-measured, and wider flutes at that count mean narrower ribs. Considered and not taken in round 1; the page sets the expectation instead. Jane raised the knurl again in review round 13 with two other options: 48 to 56 ribs, which gives up the photo-measured count, or the 80 ribs with their crests widened from 0.3 to 0.4 of the pitch (about 0.83 mm), which makes the ribs wider rather than narrower, so the reason above does not cover it. The PM declined both until the first print, because a `.scad` edit re-renders every preview for a detail that print is about to judge. They reopen with it if the ribs give the fingers no purchase at all.

## Assembly guide (`assembly.conf`)

The owner asked for an animated assembly guide on the page, LEGO style rather than IKEA: full colour, numbered, wordless, each step's new pieces in a parts box with their counts, then flown into the build. The bench had a parts-and-steps generator (`scripts/assembly.sh`) but nothing that drew a guide like that, so this round built its guide mode and the `/assembly-guide` skill, and this design is the first to use them. The manifest's `guide-*` lines draw `previews/assembly-guide.gif` and the step sheet `previews/assembly-steps.png`; its `part:` and `step:` lines write `ASSEMBLY.md`.

- **`part="none"` draws nothing.** The guide includes the entry `.scad` for its variables and places each piece itself, so the dispatcher gained a geometry-free branch. Every other part value was exported before and after: the 40 that draw anything are byte-identical, and the 9 fit proofs are empty in both, as they are meant to be.
- **Numbering.** Guide steps 1 to 10 are the page's numbered hilt steps. 11 stands the hilt in the base, 12 pins the feet, 13 lays in the ballast, 14 snaps on the cover, 15 sticks on the bumper feet, 16 puts a roll on the spool (a sub-build, in a tinted frame), 17 drops the spool into its seats and 18 leads the tape over the cutter. The ballast and the cover were one step at first, but seen from below the hovering cover hid the bags going in, so they were split. The `step:` lines say the same in words, for `ASSEMBLY.md`.
- **Stand-ins.** Three things in the guide are not printed geometry. The bumper feet are 10 × 2.7 mm discs in the cover's recesses. The ballast is one stand-in piece, like its one line in the parts list: five rounded bag shapes, one in the first bay and two beside each socket box, whose intersection with the base and with the cover is empty. The roll is the design's own `roll()` at `roll_od_shown`, as in the previews.
- **Cameras.** Nine named views in `assembly.conf`, zooming in for the small pieces and turning the build round only for the back trim, the emitter end and the underside. Once a reviewer has seen the guide they freeze like `previews/cameras.conf`: a new view gets a new line.
- **Who renders it.** On a pull request CI's regen job does not push: it re-draws the guide and fails if the committed GIF, step sheet, `ASSEMBLY.md` or `previews/.regen-stamp` differ (#869, the note in `ci.yml`). So whoever changes `assembly.conf`, the `.scad` or `scripts/assembly.sh` draws the guide and refreshes the stamp in the same commit. The stamp hashes `assembly.sh` for every design with an `assembly.conf`, so a change to the tool re-stamps all of them. The committed guide was drawn with the nightly build and the Manifold backend, as CI draws it.

## Fit proofs (what CI renders, never prints)

Each pair is intersected on its own, so a seam between two other parts can never count. Every `empty` has a `-ctrl` that must interfere.

- `fit-sleeves` — grip, clamp and shroud on the tube, the shroud 0.05 mm off the shoulder it seats on: empty. `-ctrl`: the tube grown by `sleeve_clear` + 0.1 mm at its spigot, the smallest radius a sleeve rides on, so it stands 0.1 mm into every sleeve's bore: interferes at any `sleeve_clear`.
- `fit-liner` — the liner in the well, against the tube, the clamp and the shroud: empty. `-ctrl`: pushed 0.8 mm aft: interferes. `fit-liner-fwd-ctrl`: pushed 0.8 mm forward, plus any `liner_clear` over 0.15, into the shroud's collar: interferes. The aft control never reaches the shroud, so without it the shroud term could break unnoticed.
- `fit-roll` — a 55 mm roll seated and at its drop-in position, against the tube, clamp, shroud and liner: empty. `-ctrl`: a 61 mm roll: interferes.
- `fit-spool` — the spool's stubs in the liner's seats: empty. `-ctrl`: lifted 0.6 mm into the roof, more as `stub_clear` grows: interferes.
- `fit-spool-drop` — the way in: each stub swept down its channel from above the rim, then forward along the floor onto the seat: empty. `-ctrl`: dropped straight onto the seat, into the roof that holds it: interferes.
- `fit-blade` — the blade in its channel, its two catches clear in their notches, where it is drawn and slid forward to 0.01 mm short of its front stop: empty. `-ctrl`: lifted 0.5 mm, more as `blade_clear` grows: interferes. `fit-blade-back-ctrl`: slid back along the channel by 2 × `blade_clear` + 0.3 mm, so a catch stands in its way: interferes. `fit-blade-fwd-ctrl`: slid 0.05 mm past its front stop, the ears into the grooves' sloped ends: interferes, so the 0.46 mm the notches are swept over is the real stop. Before the catches, the blade swept back 40 mm met nothing.
- `fit-blade-in` — the blade going in from behind, at 12 points 0.5 to 6 mm behind where it is drawn (about 1 to 6.5 mm short of home), each arm swung in about its root until its catch stands 0.05 mm inside the groove's wall: empty, so nothing but the catches stands in its way. `-ctrl`: the arms not swung: interferes.
- `fit-base` — the feet's tenons in the base sockets and clear of the cover, with the base pins through them, the hilt 0.05 mm above its shoulders, and the pins' heads under the base's top skin: empty. `-ctrl`: slid 1.2 mm along the axis, and the pins lifted 0.5 mm: interferes. `fit-base-cover-ctrl`: the cover lifted until it stands 0.5 mm into the tenons' ends (3.55 mm at the defaults), because the first control never reaches the cover term: interferes.
- `fit-trims` — every trim against what it sits on or passes through (lever, stud, rivets, button, bolt, dowel, bubbles, emitter disc), each 0.05 mm off its seat (the dowel 0.1 off the bolt): empty. `-ctrl`: each pushed 0.5 mm onto its seat, the dowel 1 mm into the bolt, past its blind hole's 0.3 mm of end play: interferes. It needs `trim_fit` and `side_fit` above 0: at 0 the pins are line-on-line in their holes, a press fit, and the proof itself fails.

## Gate evidence

`OPENSCAD_BIN=openscad-nightly OPENSCAD_ARGS=--backend=manifold ./scripts/gate.sh --slice saber-tape-dispenser` exits 0 in about 37 s, the same backend as CI's render gate. Thirteen parts score 100/100, and each slices:

| Part | Size (mm) | Test-slice, PrusaSlicer defaults |
|---|---|---|
| `core` | 54 × 54 × 198 | 5 h 46 m, 76.9 g |
| `grip` | 53 × 57 × 88.6 | 6 h 00 m, 32.5 g |
| `clamp` | 60 × 63 × 35.5 | 1 h 21 m, 18.0 g |
| `shroud` | 55.5 × 80 × 37 | 1 h 23 m, 18.2 g |
| `liner` | 78 × 24 × 35 | 1 h 19 m, 15.3 g |
| `blade` | 24.5 × 20.4 × 2 | 6 m, 1.0 g |
| `base` | 210 × 88.9 × 14 | 5 h 40 m, 66.8 g |
| `cover` | 206 × 86.5 × 2 | 3 h 16 m, 34.5 g |
| `spool` | 36 × 26 × 22 | 40 m, 5.7 g |
| `silver-trim` | 51 × 32 × 17 | 22 m, 2.2 g |
| `black-trim` | 115 × 54 × 8 | 45 m, 7.0 g |
| `base-pins` | 24 × 15 × 4 | 4 m, 0.8 g |
| `saber-tape-dispenser-coupon` | 107 × 81 × 13 | 1 h 08 m, 11.3 g |

The nine fit proofs are empty, and their thirteen controls interfere (fit-sleeves 2632, fit-liner 96 aft and 48 forward, fit-roll 298, fit-spool 118, fit-spool-drop 16, fit-blade 124 and its back and forward controls 24 each, fit-blade-in 418, fit-base 1960 and its cover control 24, fit-trims 8668 facets). The plate holds 12 separate objects, as declared.

**Support-free, checked, not assumed.** printcheck reads face angles. A feature that starts in mid-air can still score 100/100. So every part was also sliced a second time with PrusaSlicer's automatic supports switched on. The pass mark is zero support material in the G-code. Every part passes. Five did not on the first try; see Bugs caught.

**Off-default parameters, tried.** A parameter that only works at its default is not a parameter. The knobs on the page were rendered off-default, and each part was printchecked, with every fit proof and control of the time run. After the blade's catches, thirteen of these configurations, every blade knob among them, were run again with all twenty-two:

| Override | Result |
|---|---|
| `label_d` 41, 42, 43, 45, 45.4 | 100/100 on every part; the fits empty, the controls interfere |
| `label_d` 46, 47, 47.8 (the photo measurement) with `axis_h` 29.8, 30.3, 30.7 | the same |
| `label_d` 45.5 at the default `axis_h` | the render stops and names the `axis_h` it needs (the fins would reach the base) |
| `label_d` 40 | the render stops: the spool would ride 0.3 mm under the liner's rim |
| `tape_w` 12.7, 19.1 | clean |
| `tape_w` 19.2 | the render stops: a roll 1 mm off centre could rub the cheeks |
| `roll_od_max` 45, 50, 58 | clean |
| `roll_od_max` 59 | the render stops: the well would reach too far into the clamp |
| `rim_cut` 18.9 / 20.6 | the render stops: a 44.9° tear lays on the rim / the front lip reaches the flare, and each names a value that passes (18.99 / 20.52; 19 and 20.5 pass) |
| `label_d` 47.8, `axis_h` 30.7, `tape_w` 12.7 and `roll_od_max` 45 together; `tape_w` 12.7 with `roll_od_max` 40 | clean (the first was a 75/100 liner before `hook` was derived) |
| `sleeve_clear` 0.10, 0.30; `liner_clear` 0.3; `stub_clear` 0.6; `blade_clear` 0.3; `trim_fit` 0.05, 0.2 | clean, every control still interferes |
| `blade_snap` 0.1, 0.5; `blade_clear` 0.05, and 0.3 with `blade_snap` 0.5 | clean, every control still interferes. The shroud is byte-identical at every `blade_snap`, so the 0.5 run is also a 0.5 blade in a 0.35 shroud. `blade_clear` 0.3 is the guard's boundary: it leaves 0.8 mm of wall behind the notches; at 0.31 the render stops and names 0.3 |
| `blade_snap` 0.05 or 0.55 | the render stops: under 0.1 the catches barely hold, over 0.5 their arms bend past what PLA takes again and again |
| `shroud_l` 20, 22, 25, 27, 30, 33, each with `rim_cut` inside its window; `neck_l` 36 | clean (at `neck_l` 37 the core warns of thin comb edges, 92/100) |
| `base_w` 80, 100, 115, 130, 160, 200; `grip_l` 87.5 | clean |
| `base_w` 74.4; `base_h` 11.5; `clamp_l` 33.5; `neck_l` 13.4; `wall` 2.0; `core_id` 20.4; `pin_clear` 0.8; `tape_w` 7.6; `grip_l` 88; `label_l` 35 with `roll_od_max` 34; `shroud_l` 37.7 with `rim_cut` 21.2; `shroud_l` 16.49 with `rim_cut` 0 | clean: each is a guard's boundary. One step past it the render stops, and the message names this value (for `wall` and `pin_clear`, the limit crossed; for `grip_l`, how much to shorten it) |
| `grip_l` 87.9, or any lengths that put the clamp's or the shroud's station off the 0.5 mm grid | the render stops and states the rule (lengths whose sum lands on the grid pass, and export clean) |
| `core_id` 38.1 (a 1.5 in core), 47, and 50.35 with `roll_od_max` 58.35 | the spool set stays two bodies (before the fix it fused from 37.2) |
| `core_id` 47.01 | the render stops and names both ways out: `roll_od_max` 55.01, or `core_id` 47 |
| `label_d` 54.4 and 70, each with the `axis_h`, `label_l` and `grip_l` its guards name | the black-trim set stays three bodies (before the fix the disc fused into the lever from 54.4) |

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

It reads as a hilt first and a tape dispenser second, on purpose (review round 7, from Drik's 16:21 review and the PM's triage of it). That double take is the look being copied, and N1 rules out the label text or marks that would announce the dispenser sooner. The working end is not hidden: the blade prints silver against the black shroud, so in the three-colour build the teeth stand out from the tower. Only the one-colour studio hero shows them dark on dark (`PM.md`, open decisions), and the page's cutter close-up sits beside the heroes. A later round should not add contrast geometry or markings to the cutter to make it read sooner.

The joint lines the back view shows are left showing on purpose: where the shroud, the clamp and the liner meet the tube under the roll, and where the lever plate lies on the shroud's pad (review round 9, from Drik's 17:55 review and his review of `a4bd17d`). The hilt is a support-free kit held together without glue or screws (N2, N3), so it shows joints a moulded original hides. The page already says to set it down with the lever plate to the wall, so the side with the most joints faces away from you. A later round should not merge parts or add geometry to hide them.

Seen from behind, the emitter end is busy where the roll, the tape running up to the cutter, and the cutter tower overlap (review round 12, from Drik's 21:05 review). That is the roll on display, the point of the product (PM.md), sitting forward, almost against the tower, as D9 explains, and a later round should not hide it.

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
- **Seventeen more from a parameter sweep,** run on the reasoning behind Copilot's four: a guard that holds at the default can still miss off it. Eight agents each took a class of parameter, tried to break the design, and a second pass re-measured every finding before it counted. Fixed:
  - *The spool's drop channel closed on a low axle.* The seat's roof leans back over the channel, further the lower the axle sits, and `hook` was a fixed 7 mm. With a 45 mm roll the channel's mouth was 4.4 mm wide for a 6 mm stub; with `label_d` 47.8, `axis_h` 30.7, `tape_w` 12.7 and that roll, the liner itself came out open (75/100). Nothing proved the way in. `hook` is now derived (D4), and `fit-spool-drop` sweeps the stubs down the channel and onto the seat.
  - *Off-grid section lengths.* `grip_l` 87.9 put the clamp's and shroud's bed planes a rounding error off zero, and both exported open (67/100): the shroud bug of the first build, reachable again from the page. An assert now holds the stations to 0.5 mm.
  - *Any `base_w` but 88.9 or 76.2 exported the base open (67/100).* The cover's snap groove had a vertex on the wall's inner face. It sits 0.05 mm into the wall now; 74.4 to 200 are clean.
  - *Nothing held the stud.* It is the pin that holds the shroud on the tube, and its head holds the lever's front end down, but it was a slip fit in every hole and nothing covers its head. Its hole through the shroud's collar and pad is now a friction fit, 6.6 mm long. The pad's front-rivet hole, a fixed 0.2 mm over, is one too, as a second hold on the lever. Both holes print lying on their side, so they take a knob of their own, `side_fit`, and the coupon carries the stud's hole to tune it (D2). A first pass got this backwards, reading the stud's head as under the lever; the diff review caught it by sweeping the stud out along its axis against everything near it and finding nothing in the way.
  - *Guards that were missing:* `clamp_l` under 33.5 ran the control box into the tube; `neck_l` under 12.8 overlapped the neck's grooves (75/100), and the guard stops at 13.4 to keep a 0.1 mm land between them; `wall` under 2.0 thinned the vent recesses (92/100); `tape_w` under 7.6 made the hub shorter than its pin's socket; `core_id` under 20.4 left the hub's arms too short to grip; `pin_clear` over 0.8 left the pins' 5 mm heads under 0.1 mm a side on their holes' rim (from 1.0 they pass through); a short `label_l` walked the button into the stud's head; under 74.4 mm, `base_w` brought the panel lines within the 0.8 mm feature floor of the feet's socket mouths, and from 72.7 merged them, which no gate saw (printcheck still scored 100); and a `shroud_l` under 16.48 left the emitter rim no room for its cut. Each now stops the render and names the value it needs. The button's assert replaces the lever-length assert, which no exposed parameter could make fail.
  - *Guards that misled:* the `axis_h` assert refused the value its own message named (a float compare); the well's message named a number that was not the one it tested, and told you to lengthen `label_l` without saying the hilt grows; and on a long `shroud_l` no `rim_cut` at all gives a 45° tear, while the message said to raise it. Each now names a value that passes, rounded the safe way and onto the 0.5 mm grid where the grid applies: a shallow rim cut names the shallowest one that works, a long shroud the longest `shroud_l` that works. The grid and well messages, where no single number fits, say what to change. The rim's window is checked first.
  - *Controls that went blind off the default:* `fit-spool-ctrl`, `fit-blade-ctrl` and `fit-liner-fwd-ctrl` moved a fixed distance, which a looser `stub_clear`, `blade_clear` or `liner_clear` swallows; each now moves past its clearance. `fit-base-ctrl` never reached the cover term, so `fit-base-cover-ctrl` does, and the dowel's term in `fit-trims-ctrl` now pushes past the blind hole's end play.
  - Documented: `fit-trims` fails at `trim_fit` or `side_fit` 0 (the pins line-on-line, a press fit, by design), and the page now says `trim_fit` is on diameter for the pins and on each side for the bubbles' groove.
  - Refuted on re-measurement and not changed: a coarse-`$fn` grip, the shroud's shoulder, and the tooth-count assert (sound, just never the binding one).
- **Print sets that fused off the default** (the PR's second automated review, CodeRabbit). The spool's pin was laid out a fixed 20 mm from the hub, whose arms reach out with the core: from `core_id` 37.2 an arm ran into the pin and the set exported as one body, a pin welded to its hub, and from about 35 the gap was already under the 0.8 mm floor. A 1.5 in core is 38.1. The pin now sits 3 mm clear of the arms' reach, still 20 mm off up to a 27.2 mm core. Sweeping the same class found one more: the black-trim set put the emitter disc a fixed distance past the lever, and the disc grows with the tube, so from `label_d` 54.4 the two fused; the disc now sits 4.95 mm clear at any size. Both defaults export byte-identical. Nothing gated this: printcheck scores a fused set 100/100, and the plate counts a set as one object whether or not its pieces touch. Caught by counting bodies instead, over 1,400 renders of every plate part and the coupon at both ends of every parameter's range, with each finding re-measured by a second agent. The kit preview already merged at the default: a base pin sat inside the spool's hub in `kit.png`. The pins moved clear; the kit stays a default-only preview, and still overlaps far off the default (`base_l` over 213.5, for one). The same review found step 5 of Assembly sending a loose stud to `trim_fit` and the lever, while its only grip is the shroud's `side_fit` hole; the page now says which pin grips where, and the docs which part each fit reprints.
- **"Long bridging extrusions" on the base.** The panel lines were square 1 × 0.6 mm channels on a face that prints on the bed. The layer over each channel bridged it along its whole length. PrusaSlicer's stability alert caught it; it neither failed the gate nor asked for support. The lines are now 50° V grooves, the same as the pommel's end face.
- **Nothing held the blade** (review round 2). It slides into the tower from behind and stops against the front, but nothing stopped it going back: slid back along its channel up to 40 mm, against the shroud and every other part, it met nothing. On the desk the land's 10° slope keeps it home. Tipped emitter-up past about 27° (that slope plus PLA's friction angle), as when someone picks it up by the hilt, it slides back and drops into the well. Raised by the owner's review, confirmed by that sweep, with a control that showed the sweep could fail (slid 1 mm forward, the blade meets its stop). It now clicks in on two catches (D6), and `fit-blade-back-ctrl` shows a catch stands in its way: the same sweep meets one from 0.21 mm back. Whether they hold is field-test question 8. Verifying them found two more gaps: each notch was cut from its own catch, so a blade reprinted at `blade_snap` 0.5 pressed into a 0.35 shroud at its front stop (the notches are now cut for the largest catch), and no check pinned that front stop or the blade's way in (now `fit-blade-fwd-ctrl` and `fit-blade-in`). A first pass put the catches on 12 mm arms; working the strain through put the root at 1.1 % for the default and 1.6 %, PLA's yield, at the guard's top, so the arms became 14 mm.

## Session-resume context

- Entry: `saber-tape-dispenser.scad`. Coupon: `saber-tape-dispenser-coupon.scad`. Style: none.
- Branch `claude/stoic-ride-xq1vnt`. No design-brief issue was filed: the brief is the owner's photos, summarised in Goal.
- Nothing has been printed. The first field test should answer, in this order:
  1. does the coupon's sleeve ring slide on at 0.15 without rattle, and does the hub pin press in at 0;
  2. does the grip slide the full length of the tube, and does the clamp's foot line up with the shroud's when both stand in the base;
  3. does a roll of your tape go onto the hub by hand and stay gripped, and does the spool drop in, roll forward and stay put under a hard pull; and does a bare core come back out. Try it at a roll's emptiest, not its fullest: put a bare core from a used-up roll on the hub rather than wait for this one to run out. With the spool rolled back to its channel, can you pinch the core by its sides and lift it, or does it take a fingernail, tweezers or tipping the dispenser, and is that acceptable as the one awkward step a customer meets (D4). Check the hub again at month three, on a roll that has sat on it since: is the roll still tight on the hub, or has it turned loose? The hub's arms hold the core by staying bent, PLA creeps under that, and no day-one check can see it. Write down where the dispenser sat those three months, which way the nearest window faced, and whether sun fell on it: heat speeds that creep, and the page's sunny-windowsill line rests on it. If the roll has turned loose, reprint the spool set (6 g), raising `hub_grip` by 0.1 only if the hub's grip was marginal from the start, as the page's creep line under What it will not do says (from the default, to 0.5);
  4. does the printed blade tear the tape cleanly, and does the tape catch on the cheeks or lay on the cup's rim when torn. Note where the tape's end rests after a tear: free past the teeth, or tucked where it needs fishing out (B6 is the lever if it fishes). If the blade fails, that is the steel-blade backlog item. And note whether a knuckle catches on the cheeks' front corners over the teeth, or a thumb on the cup's rim, during the tear (D11). Note too whether a thumb, or the flat finger the page now asks for, pressing the tape onto the land drags past the teeth during the tear, the classic dispenser nick (B8). After a fortnight of use, look at the land and the teeth for a film of tape glue, and if the tear has gone ragged, note whether a wipe with isopropyl alcohol brings a clean one back. On the same print, try the Care heading's other lines (PM, field-print item): wax the land after the wipe and note whether the film comes back slower, and if the roll's dusty outer wrap tears ragged, note whether trimming it off brings a clean tear back. After a month, look in the pocket at the front of the well, under the cutter tower, and in the pommel's end-face rings and knurl for dust and glue, and note what cleans them: try isopropyl alcohol and a soft toothbrush on the rings and knurl first, the Care heading's line for them;
  5. with ballast in the base, does the dispenser stay put when you pull tape one-handed? Write down what it stood on (wood, laminate, glass, a desk mat): the page's glossy-desk line rests on it, and if it skates on a glossy desk, note whether a sheet of drawer liner under the base stops it. Does the clamp shift or creak on the tube when you pull (B2's ~1 mm of float, under load on every pull)? Then, with no tape pulling, try the sleeves by hand the way a visitor will: hold the grip and twist the pommel, and push the clamp and the grip along the tube. Note any play, click or rattle;
  6. does the cover stay snapped in with the ballast's weight on it, both standing on the desk and when you lift the dispenser by the grip, as a visitor will. Lift it only a few centimetres, over something soft: held that way, the ballast hangs on the cover's four tabs (B3). And when you carry it with a hand under the base, as the page says, does the bagged ballast shift audibly? B3's insert would end the bagging, and any rattle with it. Whatever you ballast with in the end, fill the bays with loose coins once and weigh them: do they reach the roughly 0.7 kg that steel shot gives? B3's insert is meant to be sized for coins, and this is the number it needs;
  7. do the trim pins hold at `trim_fit` 0.1, as the coupon's rivet says, and does the stud hold in the shroud at the `side_fit` the coupon's block says; and does the front rivet go into the pad's 3 mm side hole and grip there at that same `side_fit` (the coupon has no hole like it);
  8. does the blade click in at `blade_snap` 0.35, stay in with the hilt tipped emitter-up, and push back out with a card across its teeth; does a tape edge catch in the slits beside the catches; and does the thin lip over each ear chip (queued engineering notes, under D11);
  9. does anything catch a finger or a sleeve when you run a hand along the whole hilt, show face and back? Start with the long edges of the grip's six fins, then check the bolt and the bubbles strip on the control box, the lever plate's edges, the stud's head standing proud of the lever, the rivets' heads, and the cheeks' corners at the cutter.
- Review-driven page passes stop until the first print (review round 13, PM.md decision log): the next input that changes the page is the print, with the nine questions above, and the owner's publish call below. The assembly guide came after that ruling, at the owner's request, not a review's. Jane and Drik still review each new head, and the head that merges still needs both their current sign-offs.
- Open, for the owner: whether this look-alike of a licensed commercial product belongs in the public catalog and on the site (`PM.md`, Open decisions).

## Field test log

_Real prints of this design, newest at the bottom. See templates/FIELD-TEST.md
and docs/print-feedback.md for the convention._

(none yet)
