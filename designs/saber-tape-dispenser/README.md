# saber-tape-dispenser — a sword-hilt tape dispenser for your desk

A desk tape dispenser shaped like a sci-fi sword hilt lying on a panelled slab. A roll of 3/4 in tape drops into a well in the hilt's silver label section, and the tape runs forward over a toothed blade on the emitter shroud. The hilt pins to a base with ballast bays. Filled, it should stay put when you pull; empty, it is too light and slides. That is calculated, not measured: nothing here has been printed yet. It prints in three colours with no supports on any part, and it goes together with printed pins and snaps, no glue and no screws. Besides the tape, all you add is the ballast and four stick-on feet.

![Studio render of the assembled dispenser, path-traced from the printable parts in one colour (gunmetal) with no roll](previews/product-hero.png)

![The assembled dispenser with a roll loaded: pommel, grip fins, clamp, label section with the roll, and the emitter shroud with the cutter](previews/hero.png)

![The cutter: the blade in the tower, its eleven teeth just past the land](previews/cutter.png)

![From behind: the lever plate with its stud, two rivets and button](previews/back.png)

## What you get

Twelve printed parts and print sets, in three colours.

Silver:
- `core` — the tube: knurled pommel ring, ribbed neck, label section with the roll well (Ø 54 × 198 mm, prints standing)
- `blade` — the toothed cutter plate, with two catches that click it in (24.5 × 20.4 × 2 mm)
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

Plus `saber-tape-dispenser-coupon`, the print-this-first fit coupon (68 minutes, 11 g).

**You will also need:**
- a roll of 3/4 in tape on a 1 in core, up to 55 mm across: clear or invisible office tape, which is about 2 to 2.4 mil (0.05 to 0.06 mm) thick. Labels give the length, not the size across, so measure across the roll if you can. By calculation, a 1000 in desk roll is 50 to 55 mm and fits. A 36 yd (1296 in) roll is 54 to 60 mm, depending on how thick the tape and its core are: over 55, print with `roll_od_max` 58. A 36 yd roll of the thickest office tape can still come out over 58 and may not fit even at `roll_od_max` 58. Masking tape won't fit: at about 5 to 7 mil (0.13 to 0.17 mm) thick, even 1000 in of it is 70 mm or more across. It and the long 72 yd (2592 in) rolls also usually come on a 3 in core, which the hub can't grip;
- ballast for the base: about 0.7 kg of steel shot, or coins or washers (not yet weighed in the bays, and possibly lighter), in small bags so it rattles less. Without it the dispenser slides when you pull;
- four stick-on rubber bumper feet, 10 mm (3/8 in) across. The cover's recesses are 10.5 mm, so 1/2 in feet won't sit in them.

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
- **Brim:** on the small sets (`spool`, `silver-trim`, `black-trim`, `base-pins`) and on the coupon: their parts have small footprints, and PrusaSlicer warns about bed adhesion without one. Also on the grip, though PrusaSlicer doesn't ask for one: it stands 88.6 mm tall on a collar ring 3 mm wide. The tube doesn't need one, and PrusaSlicer doesn't ask, but it prints for almost six hours standing 198 mm tall on its pommel's end face, 52 mm across, so a brim there is optional insurance. Either way, start it on a clean bed with a good first layer, stay nearby while it prints, and don't knock the printer. Whichever parts you brim, keep PrusaSlicer's default brim type, Outer brim only, which stays outside the part's edge: on the tube it lands about 12 mm clear of the rings and dimples on the pommel's end face. Outer and inner brim also lays brim in those rings and dimples and inside the grip's bore
- **Drafts:** print the long flat parts (the base, 210 mm long, and the cover) out of drafts, with the enclosure closed if your printer has one. A long flat part that cools unevenly lifts at its corners
- **Orientation:** as exported:
  - the tube stands on its pommel, 198 mm tall;
  - the grip, clamp and shroud stand on end;
  - the base prints top face down;
  - the cover prints inner face down
- **Seam:** keep it off the show faces. An aligned seam stacks into one ridge the height of the part, 198 mm on the tube. As exported, the tube, clamp and shroud stand with their tops toward the back of the bed and the grip with its top toward the front. Turn the tube, clamp and shroud 180° on the bed and set the seam to Rear (Back in Bambu Studio): on all four it then runs down the underside, toward the base. A scarf seam, or painting the seam onto that side, works too. The seam also leaves a ridge inside the grip, the clamp and the shroud, where they slide on the tube. A scarf seam keeps it lowest. With the seam at Rear, turn the part a little back and forth about the tube as you slide it on (turn, don't tilt), and stop turning once the fins' ends are in the neck's slots (Assembly, step 1)
- **Outer walls:** the grip's six fins stand about 86 mm tall as free rails above its collar, and the shroud's cutter tower has 1.6 mm walls beside the blade's grooves. On a fast profile those are the likeliest places to ripple or band. If they do, slow the outer perimeters for that part and reprint it. The tube is the tallest print and the dearest to lose (77 g, 5 h 46 m): on a fast profile, slow its outer walls to about half speed for the top third of its height (a height range modifier in the slicer). Before you slide any sleeve on, check it for a bow: hold a straightedge along the plain tube between the ribbed neck and the shoulder, in two places a quarter-turn apart, one each side of the seam and clear of its ridge. One line alone shows only a bow toward or away from its own side, and the pommel ring and the neck stand proud of the tube, so a straightedge laid along the whole part rides on them and can't show a bow. A tube that bows can bind the grip partway along its slide of about 175 mm, and the cure is under Print this first (one step looser on `sleeve_clear`, reprint the grip). The times below are on PrusaSlicer's defaults, which are already slow
- **Knurling and neck rings:** the pommel ring's 80 ribs are about 0.6 mm across at the crest, with 0.6 mm between them at the root, close to a 0.4 mm nozzle's line width. Expect soft reeding, rounder and shallower than the renders show. The neck's five rings soften the same way: each is a 45° V groove 0.9 mm deep, with 0.7 mm of flat between them, so at 0.2 mm layers each side of a groove prints as four or five steps, and the band reads as soft ridges rather than crisp rings. Neither is under-extrusion
- **Printer:** a 250 × 210 × 220 mm build volume or larger. The tube needs 198 mm of height and the base 210 mm of bed. A 180 mm printer is too small
- **Filament and time:** about 279 g and 26 h 41 m on PrusaSlicer's own slow defaults (3 perimeters, 20 % infill):
  - silver: 80 g, of which the tube is 77 g and 5 h 46 m;
  - black: 97 g, of which the grip is 6 h;
  - grey: 102 g
- **Small parts:** the `silver-trim` and `black-trim` sets include the rivets, stud, button, dowel and bubbles strip, the parts that go missing between the printer and the desk. Print them last and keep them in a tray until you assemble
- **Print the coupon first** (below)

Nothing here has been printed yet. Every part passes the repo's printability gate and a test-slice. Nine fit proofs show the parts clear each other as assembled and the spool's and the blade's ways in are open, and each proof has a control that fails, so the proof can fail. Two more controls pin the blade: its catches stand in its way if it slides back, and it stops forward where its notches expect. The fits are calculated, not field-tested.

## Print this first: the coupon

![The coupon: a ring of the tube, a sleeve ring, the hub-pin socket and a pin, a rivet tab and a rivet, and a standing block with a hole through its side and the pin for it](previews/coupon.png)

Four fits depend on your printer, and the coupon tests all four. The rings carry the tube's radius and the sleeves' bore; the socket, the rivet hole and the block's side hole are the production parts' own.

1. Print `saber-tape-dispenser-coupon.scad`. You get a 12 mm ring of the tube, a sleeve ring, a hub-pin socket and a hub pin, a tab with a rivet hole and a rivet, and a standing block with a hole through its side and a pin for it. Pop the pieces off over a tray: the hub pin, the rivet and the block's pin are small, and one will try to roll away.
2. Stand both rings on their bed faces and drop the sleeve ring over the top of the tube ring. It should go on by hand and not rattle.
   - Won't go on, or binds: raise `sleeve_clear` by 0.05 and reprint.
   - Rattles: lower it by 0.05.
3. Press the hub pin into its socket, with a thumb or in a vise. It should go in hard and stay.
   - Won't go in: raise `hub_pin_fit` by 0.05.
   - Falls out: lower it by 0.05. It can go below zero.
4. Push the rivet into the tab from the tab's bed face. It should go in with a thumb and hold.
   - Won't go in: raise `trim_fit` by 0.05.
   - Falls out: lower it by 0.05. At 0 and below it is a press fit.
5. Push the pin through the standing block's side hole. That is the stud's hole in the shroud, the pin that holds the shroud on, printed lying on its side as the shroud prints it. It should go in with a firm push and hold.
   - Won't go in: raise `side_fit` by 0.05.
   - Falls out: lower it by 0.05.
6. Print the `spool` set too (40 min, 6 g) and push the hub into the roll you will actually load: cardboard cores vary more than printers do. The hub's pin is not in yet, so lead with the end that has its socket, and push on the stub moulded on the other end, not on the arms: they are the spring that holds the core. The hub should go in with a firm push and turn the roll with it.
   - Spins loose in the core: raise `hub_grip` by 0.1 (0.4 → 0.5; it is in the file's Hidden section) and reprint the spool set.
   - Won't go in: lower it by 0.1.
7. Print the `blade` alone (about 6 minutes, 1 g) and tear your own tape over its teeth by hand. Tearing is the dispenser's one job, you will do it every day, and nothing above tests it. If it won't tear your tape cleanly, stop here: the rest of the build can't fix that.
8. Print the rest at the values that worked.

The grip is 88 mm long and slides about 175 mm along the tube to its seat, and a short ring can't show whether a long sleeve binds partway. If the grip sticks on the real tube, go one step looser on `sleeve_clear` and reprint the grip.

Measure the core of your tape roll as well: `core_id` assumes 25.4 mm (1 in).

## Parameters

| Parameter | Default | What it does |
|---|---|---|
| `roll_od_max` | 55 mm | largest roll the well takes. 40 to 58 are gated clean; 59 and up the render stops (the well would reach too far into the clamp). A 3/4 in × 1000 in roll of office tape is 50 to 55 mm. A smaller roll sits lower, and the spool's drop channel moves back to stay open |
| `tape_w` | 19.05 mm | tape width. 12.7 (1/2 in) to 19.1. A roll can sit up to 1 mm off centre, and wider tape could then rub the cutter's cheeks, so the render stops |
| `core_id` | 25.4 mm | bore of the roll's cardboard core. The hub's arms grip 0.4 mm past it. 20.4 up to `roll_od_max` − 8 (47 with the default 55 mm roll). Smaller, and the arms are too short to grip; past either end the render stops and names the value it needs |
| `label_d` | 44.4 mm | tube diameter. Every radius round it follows with the same walls; the lengths don't. 41 to 45.4 are gated clean at the default `axis_h`. Above that, raise `axis_h` to the value the render names (46 → 29.8, 47 → 30.3, 47.8 → 30.7); those are gated clean too. 47.8 is what the photos measured. Under 41 the render stops |
| `sleeve_clear` | 0.15 mm | radial clearance of the grip, clamp and shroud on the tube. The coupon tunes it |
| `hub_pin_fit` | 0 mm | oversize of the hub-pin socket. The coupon tunes it |
| `liner_clear` | 0.15 mm | clearance of the liner in the well, each side |
| `stub_clear` | 0.4 mm | spool stub in its seat, on diameter |
| `blade_clear` | 0.15 mm | blade in its channel, each face. At most 0.3: the catches' notches need the tower's wall behind them |
| `blade_snap` | 0.35 mm | how far the blade's two catches stand into the walls of its grooves. They click into notches when the blade is home, so it can't slide back out. Blade slides back: raise it by 0.1. Won't click in: lower it by 0.1. 0.1 to 0.5; past either end the render stops. Only the blade changes: the notches are cut for the largest catch, so reprint the blade (6 minutes) and keep your shroud |
| `foot_clear` | 0.3 mm | the feet's tenons in their base sockets, each side |
| `pin_clear` | 0.4 mm | the base pins in the base's holes, on diameter. The tenons hold them snug. Up to 0.8, which leaves the pins' heads 0.1 mm a side on the hole's rim |
| `trim_fit` | 0.1 mm | the trim pins in their holes, on diameter (the rivets and the button in the lever, the dowel in the bolt and the clamp), and the bubbles strip in its groove, on each side. A change reprints the black-trim set, the silver-trim set and the clamp. A friction fit on most printers; the coupon's rivet tunes it, though the dowel's hole in the clamp prints lying on its side |
| `side_fit` | 0.1 mm | the stud's hole through the shroud's pad and collar, and the front rivet's blind hole in the pad, on diameter. Both print lying on their side. The coupon's standing block carries the stud's hole and tunes it; the rivet's smaller hole follows the same value. A change reprints only the shroud |
| `rim_cut` | 20 mm | how far the emitter rim's label-side lip is cut back from its back lip. 19 to 20.5; below that a torn tape lays on the rim, above it the cut reaches the shroud's flare, and either way the render stops and names a value that works |
| `axis_h` | 29.5 mm | hilt axis above the base's top face |
| `base_h` | 14 mm | the base's height. Down to 11.5; lower and the feet's tenons reach the cover, so the render stops |
| `base_w` | 88.9 mm | the base's depth, front to back. 74.4 to 200 are gated clean. Narrower, and the panel lines come within 0.8 mm of the feet's sockets, so the render stops and names the width it needs |
| `pommel_l` … `shroud_l` | 9 / 88 / 3 / 35.5 / 50.5 / 37 mm | the section lengths along the hilt (pommel ring, grip, collar, clamp, label, shroud), measured from the photos. Keep the first five to multiples of 0.5 mm. The clamp and the shroud print standing on the stations those lengths add up to, and the render stops if either station falls off the 0.5 mm grid. It also names the minimum for `clamp_l` (33.5) and what the well needs from `label_l` |
| `neck_l` | 17 mm | the ribbed neck the fins key into, from the pommel ring. 13.4 to 36 are gated clean; at 37 and over, the comb's slot edges thin and printcheck warns |
| `wall` | 2.4 mm | the tube's wall. Down to 2.0 |
| `show_roll` | false | draws a 50 mm roll and its tape on the assembled preview. Leave it off for any file you export: they are not parts |

All parameters are at the top of `saber-tape-dispenser.scad`, grouped in Customizer sections. You can also override them on the command line, for example `-D roll_od_max=50`. Single parts, the print sets, the fit proofs and the cutaway are chosen with `part`.

## Assembly & use

![Assembly guide: each numbered step shows its new pieces in a box, then fits them to the build](previews/assembly-guide.gif)

The guide builds it in 18 steps. Steps 1 to 10 are the numbered hilt steps below. Steps 11 to 15 fit it to the base, fill the ballast and stick on the feet, and 16 to 18 load the roll. Every step is also on one sheet:

![Every step of the assembly guide on one sheet, numbered 1 to 18](previews/assembly-steps.png)

![Section down the hilt: tube, sleeves, liner, spool and roll, the shroud over the tube's end, the blade in the tower, and both feet pinned in the base](previews/section.png)

**Assemble the hilt.** Everything slides onto the tube from its front end, the end with the slot.

1. **Grip:** fins first, toward the pommel. Turn it until the fins' ends slide into the slots of the ribbed neck, then push it home. Start it square and push it straight: all six fins enter the neck's slots at once, and rocking it jams them. The fit is snug by design. If it does jam, pull it straight back off the way it went on, keeping it square; don't rock it free.
2. **Clamp:** control box on the same side as the label panel, foot down. Slide it up against the grip's collar.
3. **Liner:** slide it into the slot from the front end, floor down. Its back end tucks under the clamp, and its two ears drop into the clamp's notch. The ears are what stop the clamp sliding forward.
4. **Shroud:** slide it on, cutter tower up, until it seats on the tube's shoulder. Its collar holds the liner's front tongue down.
5. **Back trim:** lay the lever plate on the shroud's back pad, its boss against the tube. Push the stud through the lever, the pad and the shroud's collar into the tube: this pin holds the shroud on, and its head holds the lever's front end down. It is a friction fit in the shroud, the one the coupon's block tunes with `side_fit`; if it won't go in, open that hole with a 6 mm drill. Push one rivet through the lever's front hole into the pad, a second hold on the lever. Push the other into the rear hole, in the lever's boss. Then push the button in. The pins are a friction fit, but not all in the same part. The stud grips only in the shroud: if it is loose, lower `side_fit` (the coupon's block says by how much) and reprint the shroud. The rear rivet and the button grip only in the lever: if one is loose, lower `trim_fit` (the coupon's rivet says by how much) and reprint the lever. The front rivet grips in both, 1.9 mm in the lever and its last 1.5 mm in the pad. If it is loose in the lever, reprint the lever as for the rear rivet. If it is loose in the pad, lower `side_fit` and reprint the shroud; that tightens the stud's hole too, and since the stud's head holds the lever down meanwhile, it can wait. If it won't go into the pad, open the pad's hole with a 3 mm drill.
6. **Blade:** slide it into the cutter tower from behind, teeth first, until it clicks: two catches on its edges drop into notches in the tower and hold it there. If it drags all along the slide, the first layer has probably flared the edges of its bed face: draw a file lightly along them, or reprint the blade (6 minutes) with your slicer's elephant-foot compensation raised. If it still drags, raise `blade_clear` by 0.05 and reprint the shroud: that opens the channel across the blade's thickness, and the notches the catches drop into. If it slides most of the way and then stops short of the click, that is the catches: lower `blade_snap` by 0.1 and reprint the blade. To take it out, lift the roll out (the blade backs out into the well), then push the teeth back with the straight edge of a plastic card held across all of them. A coin's rim bears on one or two teeth and can burr them.
7. **Bolt:** press the dowel into the hole on top of the control box, then the bolt onto it.
8. **Bubbles:** slide the strip into the box face's groove from the label end.
9. **Emitter disc:** snap it into the cup.
10. **Spool:** press the pin into the hub's socket. It stays there for good.

**Fit it to the base.** Stand the hilt in the base, the two feet in the two sockets. The feet differ in both directions, so they go in only one way round. Turn the whole thing over. From the open underside, push each base pin across its socket box: through the box's wall, the foot's tenon and the far wall, until its head stops on the box. The head is round, so the pin can sit any way round.

**Ballast.** Fill it: it is not optional. Empty, the dispenser weighs about 280 g and slides at 1–2 N on a desk, about what it takes to pull tape off a roll. The three bays under the base hold about 150 cm³. Steel shot fills them with roughly 0.7 kg, which makes it several times harder to slide. Coins or washers can fill the same bays instead, but nothing has weighed them there yet: they may come out lighter than steel shot, and lighter ballast holds it less firmly. Bag the ballast so it rattles less, and lay all the bags in before the cover goes on, with the base held steady; don't half-seat the cover and fill under it. Then snap the cover in: it clips on four tabs, and the slot at the emitter end is for prying it out again. Stick the four 10 mm bumper feet into the recesses on the cover. Carry it with a hand under the base: the ballast rests on the cover, and its snap tabs have not been tested under that weight.

![Inside the base, as it prints: the three ballast bays, the ribs and the two socket boxes](previews/base-inside.png)

**Set it down** with the lever plate to the wall, so the label panel and the control box (the show face) face you. There is no mirrored build. With the show face toward you the cutter is at the right-hand end, which suits a right-handed pull; left-handed, you pull across the show face, or turn the lever side toward you, though the show face then turns away from you. On a glossy or glass desk the bumper feet can skate: make your first pull there the honest test, and if it slides, a sheet of non-slip drawer liner under the base should stop it. Keep it off a sunny windowsill: PLA softens at around 60 °C, and a dark part in sun behind glass can get close to that. Heat also speeds up the creep that can loosen the hub's hold on the roll (What it will not do), and it weakens the bumper feet's adhesive.

**Load a roll.** Push the spool into the roll's core, either end first: the arms are chamfered at both ends, and the hub's spiral arms grip the core. Push on the spool's end, on the stub in its middle, not on the arms: they are the spring that holds the core. Centre the roll on the hub. Hold the roll so the tape comes off the **top**, heading toward the cutter, sticky side down. Lower the spool's stubs into the two channels at the back of the liner's seats, then roll it forward until it stops. Lead the tape forward over the cutter's land and down over the teeth.

![The well from above with no roll: the liner, the spool in its seats, and the cutter tower](previews/well.png)

**Use.** Pull the tape forward and up, then tear it down across the teeth, at up to about 45° below level: steeper, and the tape lays on the cup's rim. If you hold the tape down on the land while you tear, press with the pad of a flat finger, and mind the teeth. The pull drives the spool forward into its seats. It can only come out by going back and up, which is how you change a roll: roll the spool back to its channel (7 mm). Then pinch the roll by its sides where it stands above the tube, and lift it out. Lower down, the well's walls are about 1 mm from the roll and the hub fills the core, so there is nothing else to hold. The emptier the roll, the less of it stands above the tube to pinch.

![The pommel end: the knurled ring and the end-face rings](previews/pommel.png)

**What it will not do.**
- No light or sound: the original's electronics are not reproduced, and the emitter disc is a plain cap.
- The cutter is printed plastic. Whether its teeth tear your tape as cleanly as a steel blade has not been tested. It has eleven teeth across 19.8 mm, so a roll pushed to one end of the hub runs up to 0.6 mm of tape past the last tooth. Step 7 of Print this first has you tear your own tape over it before you print the long parts. Printed teeth also dull long before anything else wears, and a ragged tear can mean dull teeth or tape glue built up on the land and the teeth over weeks. When tearing gets ragged, wipe the land and the teeth with isopropyl alcohol first; if it still tears ragged, reprint the blade alone (1 g, 6 minutes).
- The hub grips the roll's core by keeping its arms bent, and PLA creeps under a constant load. After months with a roll on it the grip may relax and the roll turn loose. The spool set is a 6 g reprint; raise `hub_grip` to 0.5 for it if the grip was marginal from the start.
- It takes tape up to 19 mm wide, on a 1 in core, on rolls up to 55 mm across (58 mm if you print with `roll_od_max` 58).
- A full roll stands higher out of the hilt than on the original, because the tube is narrower than the roll, and it sits further forward, almost against the cutter tower.
- It stands 84.6 mm tall, against the 3 in (76 mm) published for the original. Its cutter tower stands over the cup as the photos show, which the published height cannot fit.
- The silver oval ring on the back of the original's emitter shroud is not modelled.

This design copies the general shape of a licensed commercial dispenser. It carries no logo, no franchise name and no label text: the label panel is left blank.
