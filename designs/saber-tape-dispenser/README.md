# saber-tape-dispenser — a sword-hilt tape dispenser for your desk

A desk tape dispenser shaped like a sci-fi sword hilt lying on a panelled slab. A roll of 3/4 in tape drops into a well in the hilt's silver label section, and the tape runs forward over a toothed blade on the emitter shroud. The hilt pins to a base with ballast bays: filled, it stays put when you pull; empty, it is too light and slides. It prints in three colours with no supports on any part, and it goes together with printed pins: no glue, no screws.

![Studio render of the assembled dispenser, path-traced from the printable parts in one colour (gunmetal) with no roll](previews/product-hero.png)

![The assembled dispenser with a roll loaded: pommel, grip fins, clamp, label section with the roll, and the emitter shroud with the cutter](previews/hero.png)

![From behind: the lever plate with its stud, two rivets and button](previews/back.png)

## What you get

Twelve printed parts and print sets, in three colours.

Silver:
- `core` — the tube: knurled pommel ring, ribbed neck, label section with the roll well (Ø 54 × 198 mm, prints standing)
- `blade` — the toothed cutter plate (23.5 × 20.4 × 2 mm)
- `silver-trim` — the bolt and its dowel, the strip of five bubbles, the stud and two rivets

Black:
- `grip` — the collar ring with six fins (88.6 mm long)
- `clamp` — the band with the control box and the rear foot
- `shroud` — the emitter cup with the cutter tower and the front foot
- `liner` — the tub the roll sits in, with the spool seats
- `spool` — the hub that grips the roll's core, and its pin
- `black-trim` — the lever plate, the button and the emitter disc

Grey:
- `base` — the slab, 210 × 88.9 × 14 mm, with ballast bays underneath
- `cover` — closes the bays, snaps in
- `base-pins` — the two pins that lock the hilt to the base

Plus `saber-tape-dispenser-coupon`, the print-this-first fit coupon (53 minutes, 10 g).

The parts print separately. The file to slice is the multi-object plate, `build/saber-tape-dispenser-plate.3mf`: twelve separate objects, each in its print orientation. Split it by colour in your slicer (silver: core, blade, silver-trim; black: grip, clamp, shroud, liner, spool, black-trim; grey: base, cover, base-pins). Press **Arrange** on each plate.

Assembled it is 223 × 88.9 × 84.6 mm: the hilt overhangs the base at both ends, and the cutter tower is the highest point. A full 55 mm roll's top is at 82.7 mm.

![The assembled four-view, printed parts only](previews/contact-sheet.png)

![Every part in its print orientation, grouped by colour](previews/kit.png)

## Print settings

- **Material:** PLA, in silver, black and grey for the look; one colour works as well
- **Layer height:** 0.2 mm, 0.4 mm nozzle
- **Perimeters:** 3. The tube's wall is 2.4 mm, so it prints as all perimeter
- **Infill:** 15–20 %
- **Supports:** none, on every part. Every part was sliced with automatic supports switched on as a check, and none asked for any
- **Brim:** on the small sets (`spool`, `silver-trim`, `black-trim`, `base-pins`) and on the coupon. Their parts have small footprints, and PrusaSlicer warns about bed adhesion without one
- **Orientation:** as exported:
  - the tube stands on its pommel, 198 mm tall;
  - the grip, clamp and shroud stand on end;
  - the base prints top face down;
  - the cover prints inner face down
- **Printer:** a 250 × 210 × 220 mm build volume or larger. The tube needs 198 mm of height and the base 210 mm of bed. A 180 mm printer is too small
- **Filament and time:** about 279 g and 26 h 41 m on PrusaSlicer's own slow defaults (3 perimeters, 20 % infill):
  - silver: 80 g, of which the tube is 77 g and 5 h 46 m;
  - black: 97 g, of which the grip is 6 h;
  - grey: 102 g
- **Print the coupon first** (below)

Nothing here has been printed yet. Every part passes the repo's printability gate and a test-slice. Seven fit proofs show the parts clear each other as assembled, and each proof has a control that fails, so the proof can fail. The fits are calculated, not field-tested.

## Print this first: the coupon

![The coupon: a ring of the tube, a sleeve ring, the hub-pin socket and a pin, a rivet tab and a rivet](previews/coupon.png)

Three fits depend on your printer, and the coupon tests all three. The rings carry the tube's radius and the sleeves' bore; the socket and the rivet hole are the production parts' own.

1. Print `saber-tape-dispenser-coupon.scad`. You get a 12 mm ring of the tube, a sleeve ring, a hub-pin socket and a hub pin, and a tab with a rivet hole and a rivet.
2. Stand both rings on their bed faces and drop the sleeve ring over the top of the tube ring. It should go on by hand and not rattle.
   - Won't go on, or binds: raise `sleeve_clear` by 0.05 and reprint.
   - Rattles: lower it by 0.05.
3. Press the hub pin into its socket, with a thumb or in a vise. It should go in hard and stay.
   - Won't go in: raise `hub_pin_fit` by 0.05.
   - Falls out: lower it by 0.05. It can go below zero.
4. Push the rivet into the tab from the tab's bed face. It should go in with a thumb and hold.
   - Won't go in: raise `trim_fit` by 0.05.
   - Falls out: lower it by 0.05.
5. Print the rest at the values that worked.

The grip slides 88 mm along the tube, and a short ring can't show whether a long sleeve binds partway. If the grip sticks on the real tube, go one step looser on `sleeve_clear`.

Measure the core of your tape roll as well: `core_id` assumes 25.4 mm (1 in).

## Parameters

| Parameter | Default | What it does |
|---|---|---|
| `roll_od_max` | 55 mm | largest roll the well takes. 45 to 58 are gated clean; 59 and up the render stops (the well would reach too far into the clamp). A 3/4 in × 1000 in roll is about 53 mm |
| `tape_w` | 19.05 mm | tape width. 12.7 (1/2 in) to 19.1. A roll can sit up to 1 mm off centre, and wider tape could then rub the cutter's cheeks, so the render stops |
| `core_id` | 25.4 mm | bore of the roll's cardboard core. The hub's arms grip 0.4 mm past it |
| `label_d` | 44.4 mm | tube diameter. Every radius round it follows with the same walls; the lengths don't. 41 to 45.4 are gated clean at the default `axis_h`. Above that, raise `axis_h` to the value the render names (46 → 29.8, 47 → 30.3, 47.8 → 30.7); those are gated clean too. 47.8 is what the photos measured. Under 41 the render stops |
| `sleeve_clear` | 0.15 mm | radial clearance of the grip, clamp and shroud on the tube. The coupon tunes it |
| `hub_pin_fit` | 0 mm | oversize of the hub-pin socket. The coupon tunes it |
| `liner_clear` | 0.15 mm | clearance of the liner in the well, each side |
| `stub_clear` | 0.4 mm | spool stub in its seat, on diameter |
| `blade_clear` | 0.15 mm | blade in its channel, each face |
| `foot_clear` | 0.3 mm | the feet's tenons in their base sockets, each side |
| `pin_clear` | 0.4 mm | the base pins in the base's holes, on diameter. The tenons hold them snug |
| `trim_fit` | 0.1 mm | the trim pins in their holes and the bubbles in its groove, on diameter. A friction fit on most printers; the coupon's rivet tunes it |
| `rim_cut` | 20 mm | how far the emitter rim's label-side lip is cut back from its back lip. 19 to 20.5; below that a torn tape lays on the rim, above it the cut reaches the shroud's flare, and either way the render stops |
| `axis_h` | 29.5 mm | hilt axis above the base's top face |
| `base_h` | 14 mm | the base's height. Down to 11.5; lower and the feet's tenons reach the cover, so the render stops |
| `show_roll` | false | draws a 50 mm roll and its tape on the assembled preview. Leave it off for any file you export: they are not parts |

All parameters are at the top of `saber-tape-dispenser.scad`, grouped in Customizer sections. You can also override them on the command line, for example `-D roll_od_max=50`. Single parts, the print sets, the fit proofs and the cutaway are chosen with `part`.

## Assembly & use

![Section down the hilt: tube, sleeves, liner, spool and roll, the shroud over the tube's end, the blade in the tower, and both feet pinned in the base](previews/section.png)

**Assemble the hilt.** Everything slides onto the tube from its front end, the end with the slot.

1. **Grip:** fins first, toward the pommel. Turn it until the fins' ends slide into the slots of the ribbed neck, then push it home.
2. **Clamp:** control box on the same side as the label panel, foot down. Slide it up against the grip's collar.
3. **Liner:** slide it into the slot from the front end, floor down. Its back end tucks under the clamp, and its two ears drop into the clamp's notch. The ears are what stop the clamp sliding forward.
4. **Shroud:** slide it on, cutter tower up, until it seats on the tube's shoulder. Its collar holds the liner's front tongue down.
5. **Back trim:** lay the lever plate on the shroud's back pad, its boss against the tube. Push the stud through the lever, the pad and the shroud's collar into the tube: this pin holds the shroud on. Push one rivet through the lever's front hole into the pad, and the other into the rear hole, in the lever's boss. Then push the button in. The pins are a friction fit; if one is loose, lower `trim_fit` (the coupon says by how much) and reprint that set.
6. **Blade:** slide it into the cutter tower from behind, teeth first, until it stops against the front.
7. **Bolt:** press the dowel into the hole on top of the control box, then the bolt onto it.
8. **Bubbles:** slide the strip into the box face's groove from the label end.
9. **Emitter disc:** snap it into the cup.
10. **Spool:** press the pin into the hub's socket. It stays there for good.

**Fit it to the base.** Stand the hilt in the base, the two feet in the two sockets. The feet differ in both directions, so they go in only one way round. Turn the whole thing over. From the open underside, push each base pin across its socket box: through the box's wall, the foot's tenon and the far wall, until its head stops on the box. The head is round, so the pin can sit any way round.

**Ballast.** Fill it: it is not optional. Empty, the dispenser weighs about 280 g and slides at 1–2 N on a desk, about what it takes to pull tape off a roll. The three bays under the base hold about 150 cm³. Steel shot fills them with roughly 0.7 kg, which makes it several times harder to slide; coins or washers in small bags work too. Bag the ballast so it can't rattle. Then snap the cover in: it clips on four tabs, and the slot at the emitter end is for prying it out again. Stick four rubber bumper feet into the recesses on the cover.

![Inside the base, as it prints: the three ballast bays, the ribs and the two socket boxes](previews/base-inside.png)

**Load a roll.** Push the spool into the roll's core, either end first: the arms are chamfered at both ends, and the hub's spiral arms grip the core. Centre the roll on the hub. Hold the roll so the tape comes off the **top**, heading toward the cutter, sticky side down. Lower the spool's stubs into the two channels at the back of the liner's seats, then roll it forward until it stops. Lead the tape forward over the cutter's land and down over the teeth.

![The well from above with no roll: the liner, the spool in its seats, and the cutter tower](previews/well.png)

**Use.** Pull the tape forward and up, then tear it down across the teeth, at up to about 45° below level: steeper, and the tape lays on the cup's rim. The pull drives the spool forward into its seats. It can only come out by going back and up, which is how you change a roll: roll the spool back 7 mm and lift it out.

![The cutter: the blade in the tower, its eleven teeth just past the land](previews/cutter.png)

![The pommel end: the knurled ring and the end-face rings](previews/pommel.png)

**What it will not do.**
- No light or sound: the original's electronics are not reproduced, and the emitter disc is a plain cap.
- The cutter is printed plastic. Whether its teeth tear your tape as cleanly as a steel blade has not been tested. It has eleven teeth across 19.8 mm, so a roll pushed to one end of the hub runs up to 0.6 mm of tape past the last tooth.
- It takes tape up to 19 mm wide, on a 1 in core, on rolls up to 55 mm across.
- A full roll stands higher out of the hilt than on the original, because the tube is narrower than the roll, and it sits further forward, almost against the cutter tower.
- It stands 84.6 mm tall, against the 3 in (76 mm) published for the original. Its cutter tower stands over the cup as the photos show, which the published height cannot fit.
- The silver oval ring on the back of the original's emitter shroud is not modelled.

This design copies the general shape of a licensed commercial dispenser. It carries no logo, no franchise name and no label text: the label panel is left blank.
