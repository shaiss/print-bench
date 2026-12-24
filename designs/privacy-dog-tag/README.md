# privacy-dog-tag — the collar tag that keeps its number covered

A dog tag that shows a passer-by only the dog's name. The phone number sits
behind a little orange door that **clicks open** on a stack of printed snap
arches, and the address is on a captive card that **pulls out of the bottom
edge**. Both moves are written on the tag, take one finger, and click. The
tag keeps the number from a glance, not from a hand: anyone holding the dog
is meant to open it. It clips onto the collar with a printed latch: no split
ring, nothing to thread, nothing meant to jingle. Made for a multi-colour
printer and a 0.2 mm nozzle.

Before you print anything, measure your collar (Honest limits) and read
Print settings. Then start with the coupon under What you get: a test
print that tunes the four fits to your printer. Once it is on the dog it
wants a rinse-and-a-look after wet walks and park days — the same cadence
Honest limits spells out — not only when something sticks.

![Product shot, front, door shut: the whole tag in one satin teal (PETG parts, TPU rim bumper), lettering engraved; the collar clip is on the back](previews/product-hero.png)

![Product shot, opened, from above: the same tag in the same satin teal (PETG parts, TPU rim bumper), the door clicked open on the phone number and the address card pulled out to its stop](previews/product-revealed.png)

The studio shots above are one colour because they are path-traced from the
one-colour mesh of the assembled tag (`part = "posed"`). They and the two
below show the front; the collar clip is on the back, shown on a collar
further down. This is the tag in the four colours it is designed to print
in, closed (all a stranger sees) and with both things opened:

![The tag closed, in colour](previews/hero.png)

The camera's tilt makes SLIDE look higher than UP (square-on they share one
baseline) and the door bar's left end look as if it rides over the frame:
the door bar runs 1.6 mm past each side of the window on purpose, so no gap
at either end can show a digit.

![Door open and address card out](previews/revealed.png)

The address card runs out through a bottom-edge exit slot that this angle
does not resolve. The orange step above the bar, over the U of NUMBER (the
tag's centre line), is the foot of the stem that carries the push into the
arches, not a flaw in the bar.

Push the bar up, it snaps open and stays; pull the tab, the card comes out to
a stop and cannot come off:

![The door snapping open (slowed down for the eye; the real door snaps between its two rests and will not stay half-open), then the address card pulled out](previews/reveal.gif)

It is a flat plate about 52 mm across and 13 mm deep at the back, which on
a 25 mm collar reads more like a small tracker than a hanging disc. At about
15.5 g (17 g with the bumper) it should go unnoticed on a medium or large
dog and is a lot of tag on a toy breed: check it suits the dog before you
print. On the back, the collar lies between two grooved rails and a flat
clip slides in behind it until two latch fingers click. Pinch the two ears
together to take it off — clip-out is a two-handed job with the dog on your
lap; one-handed on a squirming dog is not the goal:

![The tag on a 25 mm collar, door shut: the orange bar is the door's grip pad, where it sits until pushed up](previews/on-collar.png)

![The collar clip sliding in behind the collar and latching](previews/clip-on.gif)

![Back of the tag on a collar, the clip latched behind the strap](previews/collar-mount.png)

The white piece below the bottom edge is the back of the address card's
pull tab, which always hangs out there (its orange ADDRESS face is on the
front): it is part of the card, not a loose piece.

![Back of the tag with the clip slid out](previews/clip-out.png)

What is inside: flat parts, stacked into the shell from the back.

![Exploded view](previews/stack-exploded.png)

![Cutaway through the stack](previews/cutaway.png)

The default pose, four ways (the assembled tag, door closed, card home). This
is a picture of the assembly, not something to slice:

![4-view contact sheet](previews/contact-sheet.png)

What actually goes on the bed: seven flat parts, each lying the way it prints.
The shell and the two cards print face down, so their lettering is underneath.
The TPU bumper is its own print job.

![Every part as it prints](previews/plate.png)

What the file exports by default, the print plate: the six rigid parts flat
and 10 mm apart in one STL, for the slicer to split into six objects (how:
the last paragraph of What you get):

![The print plate the file exports: six parts in two columns of three](previews/print-plate.png)

The snap door as it comes off the bed (one piece, printed in place, arches
free), and the "print this first" coupon:

![The print-in-place snap door](previews/slider.png)

![Coupon](previews/coupon.png)

The coupon from underneath: every piece carries the coupon's mark, and every
piece but the card head carries its fit values too (the slider `PAD`, the
pocket `CARD` and `DET`, the rail piece and the clip `CLIP`, the tray all
four):

![The coupon's engraved fit values](previews/coupon-underside.png)

The read the coupon asks of you: click the door open in its tray, let go and
look down on it. The upper edge of the wide door bar (not of the raised grip
pad on it) must come to rest somewhere along the notch cut in each rim
(here, where this file predicts it parks). The picture is in preview
colours, with the notches drawn pale so they show in a flat render. Your
coupon prints in one colour, tray and door alike, so on the print you read
the bar's edge and the notches by their shadow:

![The coupon's park gauge from above: the door bar's upper edge runs between the two rim notches](previews/coupon-gauge-sight.png)

The same read, seen along one rim:

![The coupon's park gauge along the rim: the door bar's edge lines up with the rim notch](previews/coupon-gauge.png)

If the shadow is hard to judge in the light you tune in, colour the notches
in a colour that stands out from your filament, as the top picture draws
them pale. Take the slider out first: close the door and push a pen
through the two holes in the tray's floor. Then touch a little paint or
nail polish onto each notch's floor with a toothpick, not the bottle's
brush, or rub in a wax crayon and wipe the rim's top clean. Keep the
colour inside the notch: its two ends, about 1 mm apart, mark the whole
range the door may park in, so colour spread past them makes a door
parked outside that range look inside it. Let it dry before the slider
goes back in, or it can run into the gap beside the slider and glue it.
It can stay on: you keep the tray for every round.

## What you get

Seven printed parts. Six are rigid and print together; the bumper is optional.

| Part | Colour | What it is | Size as printed |
|---|---|---|---|
| `shell` | teal + white name | front face and walls; everything loads into it from the back | 52 × 33 × 7.2 mm |
| `slider` | orange + white label | the snap door: frame, four arches and the door in one print-in-place piece | 48.4 × 29.6 × 4.0 mm |
| `number` | white + black digits + orange hint | the phone number card; the address pocket is on its back | 48.5 × 29.6 × 2.2 mm |
| `address` | white + black text + orange tab | the captive pull-out card | 46.2 × 38.0 × 1.0 mm |
| `back` | teal | slide-on back plate with two self-locking pawls and the two collar rails | 50.9 × 31.6 × 7.3 mm |
| `clip` | teal | slides in behind the collar and latches. Worth a spare: it is the one small loose part, out of the tag whenever the collar is washed or swapped, and easy to drop in the grass. Add a second copy to the teal plate in the slicer (about 46 minutes and 2.5 g more, on the basis below), or keep the coupon's clip if it passed its check and the coupon was exported with the values you print the tag with: it is the same part, in the coupon's colour, with its fit value engraved underneath | 45.0 × 28.6 × 1.8 mm |
| `bumper` | TPU, any colour | soft band round the rim, for comfort and quiet; its lip also stands 1.0 mm off the face, above the door's 0.8 mm grip pad, so a tag laid or dragged face down on a floor rides on TPU, not on the pad. The tag works without it | 54.1 × 35.5 × 4.8 mm |

Assembled it is 52 × 33 mm and 7.2 mm thick (12.9 mm at the two rails, for a
3 mm collar), and weighs about 15.5 g, 17 g with the bumper. Printed in one
colour at the settings below, the six rigid parts take just under 6 hours.
That is PrusaSlicer's estimate with its own default speeds and no printer
profile, at a 0.2 mm nozzle and 0.1 mm layers, the same basis as the
coupon's 4½ hours below. On your printer's own 0.2 mm nozzle profile it
can come out quicker or slower. The colour plates add their filament
swaps, and the TPU bumper is its own job, on a nozzle larger than 0.2 mm
(see Honest limits). The first coupon and the six rigid parts together
come to about 10½ hours of printing in one colour, not counting the
swaps, any tuning reprints or the night the coupon's door is left open
before you print the tag.

A new phone number or a move is one card, not a new tag. Set `phone` (or
`address_1` … `address_3`) and the fit values you tuned on the coupon, and
export that card alone (`-D 'part="number"'` or `-D 'part="address"'`, or
its colour bodies, with `OPENSCADPATH` set as below). Take the tag off the
collar, open it as in step 5 of Assembly & use and lift the address card out
of its pocket. Crush ribs hold the number card snug: open the door and press
it out the back through the window with a toothpick or a pen tip. Swap the
card and refit in assembly order, steps 3 to 5. Either card takes about 50
minutes in one colour on the same basis.

`privacy-dog-tag-coupon.scad` is the **print-this-first coupon** (about
107 × 89 mm, 12 g): the real snap door with a tray that stands in for the
shell, the click of the address card, and the collar clip with the end of its
rails. Notches in the tray's rims show where the open door should come to
rest. Every piece is engraved underneath with a mark you set
(`coupon_mark`: 1, 2, 3 ...), and every piece but the card head with the fit
values it was printed with (the card head's are on the pocket it pairs with),
so the pieces of two coupons cannot be mixed up once they are off the bed.
Watch its first layer go down: each snap arch is a strip just two lines
wide, and if one skips, lifts or drags, stop and re-level before going on.
Hold a light low across the bed as you watch: a strip laid right looks
glossy and continuous, one squashed too flat goes matte with wavy edges,
and that shows by the second layer, long before the values come out
shallow.
The values are engraved 0.4 mm into the bed face, so if they come out
shallow or fuzzy, the first layer is squashed too flat: raise the nozzle a
touch for the first layer (its Z offset, or Live Adjust Z on a Prusa), or
recalibrate the flow if every layer looks over-full, then print the whole
coupon again before you trust any fit. In PrusaSlicer 2.7.2, filled-in
values are the same squash, not gap fill: in a slice no line's path, gap
fill included, runs into these grooves. Under Arachne it lays no gap fill
at all, and under Classic its gap fill goes into the plastic around and
between them, where turning it off only thins the walls between the
letters, so leave it on. In another slicer, zoom its preview on a value
first: if a line runs into a groove, that is the slicer, not your first
layer, so turn its gap fill off for the coupon and the cards and look
again. Do not reach for elephant-foot
compensation: set it to 0, as Print settings says (many profiles ship it
on), since it would shave the arches. Take the coupon's slider off a cooled
plate by flexing the sheet, never with a blade under an arch or at the
sides (Build plate, under Print settings, says where a blade may go): a
blade snaps an arch at its root, and a broken arch looks like a fit to
tune, so you would tune the door to a coupon the blade broke. The coupon
tells you whether your printer needs one of the four fit parameters
nudged before you commit to the colour print.

The whole coupon takes about 4½ hours on the 0.2 mm nozzle at 0.1 mm layers.
Budget the half-day: it takes longer than any one part of the tag because it
carries all four fits at once, and it is what keeps the colour print from
being the test. That is about 40 % of the first tag's print time (the ~10½ h
one-colour total above), and it is worth its minutes: it is the only
insurance against a ten-hour brick and a nozzle swap.
A second round is quicker, because you reprint only the piece you are tuning:
set the new value at the top of `privacy-dog-tag.scad` (or in the
Customizer), change `coupon_mark`, export the coupon again, and in the slicer
split it to objects and delete all but the piece or pair that step tests
(about 40 minutes for the slider, 50 for the pocket piece and card head, and
nearly 2 hours for the rail piece and clip). The tray is the same whatever the four tuned values, so keep
the one you have; its label then shows the first round's values, so read each new
piece's own label instead. Write the four values and the mark down each
time you export, too: the labels are the smallest lettering on the coupon,
in its bed face, so a faint one can still be read off the note. Tune
all three steps in a day, then leave the door
open overnight before you print the tag. Print the coupon and the six rigid
parts on the same printer, nozzle and flow calibration (the flow ratio, or
the extrusion multiplier in PrusaSlicer), in the same brand of PETG for
every colour, dried before the coupon and kept dry until the parts are
done: the tuned values hold for that machine as it was. If any of that
changes in between, print the whole coupon again, tray included: the tuned
values do not change the tray, but it stands in for the shell, so it has to
be printed as the shell will be. Print the TPU bumper, on its larger
nozzle, before the coupon or after the six parts, so the 0.2 mm nozzle stays
in from the coupon to the last part. `NOTES.md` has the procedure under
"Print this first".

The printable deliverable is the six rigid parts as six separate objects,
and the file exports them as one STL of six separate bodies. Set your
name, number, address and fit values in `privacy-dog-tag.scad` (or in the
Customizer). Without the repo's scripts, set `OPENSCADPATH` to the repo's
`lib` folder first (the slider's arches and the address card's shoulder
fillets come from `lib/compliant.scad`, and without it OpenSCAD only warns
and leaves them out). Then export it as it is: the default export is the
print plate, the six parts flat on the bed and 10 mm apart in one STL,
about 112 × 127 mm (pictured near the top of this page). In the slicer,
split it to objects (right-click it, Split, To objects, in Bambu Studio,
Orca and PrusaSlicer) and you have the six parts to place and give their
ears.
The TPU bumper is not on it: export it on its own with
`-D 'part="bumper"'` (Customizer: part `bumper`). With the repo's
scripts, `./scripts/plate.sh privacy-dog-tag` builds the same six
as a 3MF of six objects, `build/privacy-dog-tag-plate.3mf` (run it from
the repo's root, and delete any old `build/privacy-dog-tag-*.stl` first:
the plate reuses STLs it finds there, and an old one could carry an old
phone number). For colour, export each part's colour bodies instead
(Printing it in colour). Never slice `part = "posed"`, the assembled tag:
its parts touch, so five of them load as one welded lump (only the
address card and the clip split off).

## Print settings

> [!IMPORTANT]
> **Before you slice.** Stock profiles get several of these wrong for this
> tag. Each line names the bullet below that says why and where the setting
> is:
>
> - 0.2 mm nozzle, 0.1 mm layers, PETG dried first (**Nozzle**,
>   **Layer height**, **Stringing and seam**).
> - Elephant-foot compensation 0 (**Elephant-foot compensation**).
> - Supports off (**Supports**).
> - Brim type Painted, then mouse ears from the table; no outer brim on the
>   address card, back plate, clip, slider or coupon (**Brim**,
>   **Mouse ears**).
> - On the slider: Arachne walls at about 0.22 mm and the first layer at the
>   same width, outer wall and first layer at 30 mm/s at most, the seam
>   painted onto the frame's straight inner walls (**Check in the slicer
>   preview**, **First layer of the slider**, **Outer-wall speed on the
>   slider**, **Stringing and seam**).
> - The same printer, nozzle, flow calibration and brand of PETG as the
>   coupon you tuned on (the coupon's section under What you get).
> - The TPU bumper as its own job, on a larger nozzle, from the external
>   spool (**Material**).

- **Nozzle:** 0.2 mm. The snap arches are 0.45 mm wide (two perimeters) and
  the smallest lettering has strokes of about 0.36 mm; a 0.4 mm nozzle
  cannot print either.
- **Layer height:** 0.1 mm. Every depth in the model is a whole number of
  0.1 mm layers.
- **Material:** PETG for the six rigid parts. The arches, the card's detent
  fingers and the latches are working springs: PLA creeps and cracks there.
  TPU 95A for the bumper, as its own print job, on a nozzle larger than 0.2 mm,
  fed from the printer's external spool holder, not through an AMS or
  other filament changer: a changer pushes the filament down a long path,
  and soft TPU buckles and jams there, where from the external spool the
  extruder pulls it (Bambu Studio flags TPU 95A as not supported by the
  AMS).
- **Infill / walls:** 3 perimeters, 100 % infill. The parts are thin enough
  that this is what a slicer does anyway.
- **Supports:** none. Every overhang is a 45° chamfer or a V groove.
- **Orientation:** as exported. Every part comes out lying the way it prints:
  shell and both cards face down (the lettering is in the bed face, where it
  prints crispest), slider, back plate and clip the other way up.
- **Elephant-foot compensation:** set it to 0. Many stock profiles ship it
  on (often 0.1 to 0.2 mm), and on the slider it would shave the 0.45 mm
  arches where they meet the bed. The fitted parts carry their own
  first-layer relief (`foot`) instead.
- **Brim:** none on most parts, and that takes a setting. Bambu Studio and
  Orca default to an Auto brim, an outer brim whose width they work out part
  by part, so first set Brim type to Painted (Process, Others): it prints no
  brim at all until you click an ear (below). In PrusaSlicer check that Brim
  width is 0 (Print Settings, Skirt and brim): Prusa's own profiles ship it
  at 0, but some bundled vendor profiles don't. An outer brim follows the
  outline into any slit open to the edge, and three parts have one at the
  bed: the address card beside each detent finger, the back plate behind
  each latch pawl (through the gap under the pawl's tip), and the clip
  beside each latch finger. A brim can fill those slits, welding springs,
  and a slit cannot be trimmed from inside. The slider's arch gaps are
  closed holes inside its frame ring, out of an outer brim's reach, but the
  ring is only 0.6 mm wide at the bed and its outer edge is the slider's fit
  in the shell, so it takes no brim either. Nor does the coupon: three of
  its pieces carry the same slits, and a brim also joins the pieces across
  the 4 to 6 mm between them. The shell, the number card and the bumper can
  take one if your first layer is marginal. Set it on that part alone: in
  Bambu Studio and Orca right-click it, Edit Process Settings, Others, Brim
  type Outer brim only; in PrusaSlicer (not in Simple mode) right-click it,
  Add settings, Skirt and brim. Make it 3 to 5 mm wide, and never an inner
  brim, which fills the shell's window and the lettering. Then move that
  part its brim's width plus 2 mm clear of the other parts on its plate, or
  give it a plate of its own: a brim stops just short of the next part but
  runs on into its slits (the shell shares the teal plate with the back
  plate and the clip, the number card the white one with the address card).
  Trim it flush.
- **Mouse ears:** the adhesion help for every part with no brim, and the
  number card's first choice: in Bambu Studio and Orca a part has one brim
  type, so a brim on it replaces its ears rather than adding to them. On
  both cards, the coupon's card pieces and the coupon's tray they go on from
  the start: a thin, wide PETG card can curl at its corners a few layers up
  even after a good first layer, and that lifts the lettering printed in its
  bed face (on the coupon, the values you tune by run along one edge of the
  tray and of the pocket piece). On the slider and the back plate they go on
  only if the first layer will not hold. Snap them off and trim flush. Each
  corner gets the size below, or none, because an ear too big for its corner
  fills the gap, slit or lettering beside it:

  | Part | Corner | Ear |
  |---|---|---|
  | Number card | all four | 6 mm |
  | Address card | the body's two bottom corners | 6 mm |
  | Address card | the tab's two rounded corners, and the two shoulders: the square steps where the wide head, the end with the detent fingers, narrows to the body | 4 mm; trim the step under each shoulder flush, it is the card's pull-out stop |
  | Address card | the head's two top corners | none: they are the detent fingers' slits |
  | Slider | the two corners at the end away from the door bar (the gusset corners) | 3 mm |
  | Slider | the two beside the door bar | none, unless OrcaSlicer 2.5 or later with Brim ears outer only ticked (3 mm; Process, Others, shown in Advanced mode once Brim type is Painted), or a 4 mm cylinder (below) overlapping the frame by 0.4 mm at most: the door's gap is 0.6 mm in from the edge at the bed |
  | Back plate | the two bottom corners (the bigger roundings, nearer the latch pawls), clicked on the straight bottom edge a millimetre or so in from where it starts to curve, not on the rounding | 6 mm |
  | Back plate | the two top corners, and the sides | none: the top corners are the rounding of the dovetail that slides into the shell, and the sides carry the latch pawls |
  | Clip | — | none |
  | Shell, bumper | — | none: they can take a brim instead |
  | Coupon tray | all four | 3 mm |
  | Coupon pocket piece | all four | 4 mm |
  | Coupon card head | the two at the handle end, away from the slits, and the two shoulders | 4 mm; trim the step under each shoulder flush, as on the address card |
  | Coupon card head | the two at the finger end, beside the slits | none |
  | Coupon slider | as the slider | |
  | Coupon clip, rail piece | — | none |

  On the coupon the ears tell you nothing about the fits, and at these
  sizes none can reach across to the next piece; if one ever does, or a
  finger comes off the bed joined to its card, cut it free before you
  judge any fit. The clip and the rail piece need none: the clip is a
  1.8 mm plate, about six times as stiff as a card, and the rail piece a
  1.6 mm plate carrying two rails 5.7 mm tall; their values sit on their
  centre lines, 10 mm or more from any corner.
- **Making the ears:** in Bambu Studio 1.10 or later and OrcaSlicer 2.3 or
  later, set Brim type to Painted (Process, Others), select the whole object
  (all its bodies, not one of its parts) in the object list, open Brim Ears
  on the top toolbar and click each corner on the outer edge, at the middle
  of its rounding or on the point of a square corner (the address card's
  shoulders and body corners and the coupon's cut ends are square), with the
  size from the table as the head diameter. At a shoulder click the point
  itself, never up the side toward the finger: 0.5 mm up, a 4 mm ear reaches
  its slit. In Bambu Studio and Orca before 2.5, type the size into the
  number box beside the Head diameter slider: the slider goes no lower than
  5 mm, but the box takes 3 or 4. Orca 2.5 and later asks for the radius,
  half that. Clicked off that middle, an ear creeps toward the gaps the
  table keeps it off (the back plate's are clicked where the table says).
  Don't use the tool's Auto-generate or Orca's Mouse ear brim type: they
  also put ears round holes, so they fill the slider's gaps and the
  lettering. PrusaSlicer has no ears: in its Advanced or Expert mode (Simple
  mode has no Add part), right-click the part, Add part, Cylinder, open the
  padlock beside the Size fields (locked, one size scales all three), size
  it to the ear's width by its width by 0.2 mm, Drop to bed, and slide it in
  until it overlaps the corner by about 1 mm (0.4 mm at the slider's
  door-bar corners; on the back plate, under the bottom edge where the table
  says).
- **Build plate:** textured PEI for the slider and the coupon (or a thin
  layer of glue stick on a smooth plate). PETG bonds hard to smooth PEI, and
  prying the slider off it can bend or tear the arches you just printed.
  Textured PEI is the safe plate for the other parts too; the lettering
  printed into the bed face takes its texture and still reads. Smooth PEI
  prints it crisper, but with PETG it needs the glue. To take a slider off
  (the coupon's too), let the plate cool to room temperature, then flex the
  sheet if it is a flexible one: the frame, the door and the arches all sit
  on the bed and should let go together. If it still needs a blade, slide a
  thin one in flat from the grip-pad end, under the frame's end wall and the
  door bar at once; the nearest arch is about 13 mm in. Never pry at the
  sides, where the arches root, or at the top end.
- **First layer of the slider:** at the same line width as its walls (about
  0.22 mm, or 0.24 mm on the Classic fallback below), not a wider
  first-layer default. That line width is a field of its own: the initial
  or first layer line width in Bambu Studio and Orca, where it often
  defaults wider, and the first layer extrusion width in PrusaSlicer. The
  arches' first layer is part of the spring, and a wider line strains more.
- **Outer-wall speed on the slider:** 30 mm/s at most. Both lines of every
  arch are outer walls, the edge of the slot on each side, and a fast,
  jerky outer wall can leave a blob that the arch's next layers fold
  round. A bent arch binds the door and dulls the click, which on the
  coupon feels like a tight fit: slow the wall before you loosen
  `pad_squeeze`. The field is "Outer wall" under Speed in Bambu Studio and
  Orca (Advanced mode; Bambu's stock 0.2 mm profiles run it at 120 mm/s,
  and a PETG flow cap of 1 mm³/s only brings that down to about 47) and
  "External perimeters" under Speed in PrusaSlicer, whose default is
  already 30. To set it for the slider alone, right-click it and choose
  Edit Process Settings in Bambu Studio and Orca, or Add settings, Speed in
  PrusaSlicer (not in Simple mode). The first layer runs at its own speed
  instead ("Initial layer" in Bambu Studio, "First layer" in Orca, 40 mm/s
  in Bambu's stock 0.2 mm profiles), so set that to 30 as well. If you still
  hear the nozzle tick as it crosses the arches, halve the outer-wall
  speed.
- **Check in the slicer preview:** each snap arch must be two continuous
  perimeters from end to end, with no gap fill and no missing segment. The
  setting that decides it first is the wall generator ("Wall generator"
  under Quality in Bambu Studio and Orca, "Perimeter generator" under
  Layers and perimeters in PrusaSlicer; if it is not listed, switch the
  slicer to its Advanced or Expert mode). Use Arachne, with the wall line
  widths at about 0.22 mm (two lines make the 0.45 mm arch), and leave
  thin-wall detection off. In PrusaSlicer 2.7 that lays every arch as two
  clean lines, where Classic at 0.22 mm runs a thin line of gap fill down
  the middle of every arch. If your slicer's Arachne still shows gap fill or
  a single line, switch to Classic and set the outer wall, inner wall and
  first-layer line widths all to 0.24 or 0.25 mm, not 0.23 (in PrusaSlicer:
  the external perimeters, perimeters and first layer extrusion widths),
  which in PrusaSlicer also gives two clean lines; raising only one of the
  two wall widths leaves the gap fill. Then look again. The arches are the
  thin curves in this close-up of their roots, a model render seen from
  straight above (not a slicer preview); the wide band on the right is the
  frame's 1.0 mm side wall (the thin step on its right edge is a 0.2 mm
  anchor pad), so each arch is under half the wall's width:
  ![Close-up from straight above of the slider's arch roots: four 0.45 mm arches meet the 1.0 mm frame wall through small root fillets](previews/arch-root.png)
- **Stringing and seam:** PETG strings on a 0.2 mm nozzle, and the slider is
  a field of narrow gaps, so dry the PETG first (4 to 6 hours at 60 to 65 °C: a damp spool
  strings across the arch gaps however retraction is tuned), tune
  retraction, and check in
  the preview that travel moves do not cross the gaps round the arches
  ("Avoid crossing perimeters" in PrusaSlicer, "Avoid crossing walls" in
  Bambu Studio and Orca). On the slider,
  paint the seam onto the frame's straight inner walls: the short straight
  run inside each arch bay, between two arch roots, and the side walls below
  the lowest arch (the loop round the door bar). Set the seam position to
  Aligned or Nearest, then check in the preview that no seam sits on an
  arch, least of all at its root or its peak: those are where it bends most,
  and a seam there is where it would crack. Don't use Rear ("Back" in Bambu
  Studio and Orca) on the slider: it puts every bay's seam on an arch root,
  and with painting it slides the seam to the painted strip's end, which is
  where the root begins. Rear is fine for the other parts.
- **Bed:** all six rigid parts fit a 180 × 180 mm bed with room to spare;
  the print plate, as exported, is about 112 × 127 mm.

## Parameters

The ones you are most likely to touch (all in `privacy-dog-tag.scad`,
grouped in Customizer sections):

| Parameter | Default | What it does |
|---|---|---|
| `pet_name` | `MAX` | The name on the front. Auto-fitted to the space |
| `phone` | `555-123-4567` | The number behind the door. Auto-fitted; it must hold at least one digit (the file refuses a blank one) |
| `address_1` … `address_3` | two lines | The address on the pull-out card; leave a line empty to drop it |
| `door_label`, `hint_left`, `hint_right`, `tab_label`, `card_heading` | `MY NUMBER`, `SLIDE`, `UP`, `ADDRESS`, `I LIVE AT` | The instructions on the tag, in case you want another language |
| `text_style` | `deboss` | `deboss` cuts the lettering 0.4 mm deep for one-colour parts; the colour bodies (below) are always flush |
| `tag_w`, `tag_h` | 52, 33 mm | Size of the rigid body. At the default digit size and collar the file takes down to about 51.2 × 32.7 mm: narrower overstrains the arches, shorter leaves no room for the collar rails. Up to 53 mm works as it is; wider needs a thicker slider (`plate_t`: 2.3 at 54 mm, 2.6 at 56, 2.9 at 58) or a fifth arch on a tag about 35 mm tall. The file refuses a width that will not hold open and names both remedies, not how much |
| `collar_w` | 25 mm | Collar width. The rails sit this far apart; the tag must be about 8 mm taller than the collar is wide |
| `collar_t` | 3.0 mm | Collar thickness. Sets how far the clip rides behind the tag |
| `digit_h` | 2.9 mm | Height of the phone digits, and with it how far the door travels. At 52 mm the file takes 2.8 to 3.1 as it is. Smaller digits shorten the travel and weaken the door's hold open, so they need a narrower tag (50 mm takes 2.6), a thicker slider or a fifth arch on a taller tag (about 34.5 mm); bigger digits need a bigger tag. The file refuses what will not work and names what to raise |
| `arch_n` | 4 | Number of snap arches: more arches, firmer click. Five need a tag about 35 mm tall (34.85 mm at the default digits, 35.1 at 3.0 mm, 35.3 at 3.1); the file refuses one too short |
| `plate_t` | 2.2 mm | Thickness of the slider. The other way to a firmer click: each 0.2 mm makes the arches deeper, adds a ninth to the click and 0.2 mm to the tag |
| `pad_squeeze` | 0 mm | **Tuning knob 1**: how hard the slider frame bears on the shell beside the arches. Decides how firmly the door clicks and where it parks; the model echoes what your value does and refuses more than ± 0.15 mm |
| `card_gap`, `det_e` | 0.25, 0.3 mm | **Tuning knobs 2 and 3**: how freely the address card slides, and how hard it clicks (the file refuses a `det_e` whose modelled pull-out is under 1 N or over 5 N: on the coupon's 0.05 mm steps, 0.1 to 0.45 mm) |
| `clip_fit` | 0.2 mm | **Tuning knob 4**: clearance of the collar clip in its rail grooves |
| `dt_fit` | 0.15 mm | Clearance per flank of the back plate in the shell's dovetail. Not on the coupon: if the back plate will not slide home on the real parts, reprint it with this 0.05 mm higher. That also makes the clip 0.1 mm shorter, so check the old clip still latches and releases in the new plate, or reprint it too |
| `coupon_mark` | "1" | A short mark engraved on every coupon piece beside its fit values. Change it for each coupon you print. 3 letters or digits with the fit values in 0.05 mm steps always fit; the limit is the label's printed width, and the file refuses one too wide |

The model refuses combinations that cannot work and says what to change: a
tag too short for the door or for the collar, lettering that would have to
shrink below a 1.8 mm cap height, arches bent past their strain limit or a
door that would not hold open firmly, anywhere within 0.05 mm of print error
either way, a door too stiff for one finger or too soft to click. Override
on the command line with `-D 'pet_name="REX"'`.

## Printing it in colour

Each lettered part exports as separate **colour bodies** that tile it exactly:

| Part | Bodies (`-D 'part="…"'`) |
|---|---|
| shell | `shell-teal`, `shell-white` |
| slider | `slider-orange`, `slider-white` |
| number | `number-white`, `number-black`, `number-orange` |
| address | `address-white`, `address-black`, `address-orange` |

Import one part's bodies together as **one object with several parts** (in
Bambu Studio / OrcaSlicer / PrusaSlicer: select them all in the import dialog
and answer "yes" to loading them as a single object), then give each body its
filament. `back` and `clip` are plain teal.

All the lettering is 0.4 mm deep (four layers) in the face that lies on the
bed, except the door label, which is in the top of the door's grip pad. So
print one plate per base colour (teal: shell, back plate, clip; white: both
cards; orange: slider) and each plate changes filament only during the four
layers its lettering occupies. One mixed plate would change on almost every
layer.

The coupon proves the fit, not your colours: it prints in one. Before you
commit to the colour plates, print the shell and the number card with
their colour bodies and stop each after about 0.6 mm (the four lettering
layers and two more), to see that your inks swap cleanly and read: the
white name on your teal, the black digits and the orange hint on your
white. (The door's white label is in the top of its grip pad, so only the
slider itself shows it.) On a multi-material unit, look at the flush volumes
during this test too: white straight after black is the change that smears.
Look at the prime tower in each colour plate's preview as well: how tall it
runs, and that its first layers are sound. On the teal and white plates every
change is in the first 0.4 mm, so a tower that runs much higher is only the
slicer's habit. Keep the purge in the tower, not in the parts: the four
lettering layers are the face a reader sees, or lie just behind it.

One-colour printer? Print each part in its own filament with the default
`text_style = "deboss"`. The name and the door label read well engraved.
The digits and the address are engraved into a white card and read by
shadow only: rub a dark wax crayon or a little paint into them. Do the same
to the small SLIDE / UP hint and to ADDRESS on the tab: they are the
instructions a stranger needs, and on a muddy tag at dusk the big engraved
name outlasts them. A rinse, mud or a thumb-wipe can take some of that
fill out again, and nothing has been printed to say how long it lasts: once
a rinsed tag is dry, look over the filled lettering, and where it has gone
pale, take that card out as for a new card (What you get) and fill it
again there, not through the window: wet colour by the door can run into
its gap and glue it. Let it dry before the card goes back in. The smallest
strokes are thinner than two lines of a 0.2 mm nozzle, so before you
print, zoom the slicer preview on I LIVE AT, ADDRESS, SLIDE / UP and the
digits at your line width and check that every groove is there, not
filled in or skipped. Then judge the print, not the preview:
the preview draws every line at the width the slicer asked for, so it shows
a groove open even where squashed or over-full plastic spreads into it.
Look at the first card off the bed with a phone's macro mode or a loupe.
An engraved letter fails by its grooves narrowing or closing, the smallest
words first: I LIVE AT and ADDRESS on the address card, whose strokes are
about 0.36 mm. If they print shallow or part-closed, the first layer went
down too wide. If its line width is wider than the walls', bring
it down to theirs (the first-layer field under Print settings, the same
field for every part). If that is not enough, raise the Z offset a touch or
recalibrate the flow, as for the coupon's engraved values, and print the
whole coupon again, tray included, after changing any of these, since its
fits were tuned at the old settings. Recalibrate the flow for every part
rather than trimming it for the card plate alone: the cards carry two of
the four tuned fits, and the coupon and the six rigid parts share one flow
calibration. Never reach for elephant-foot compensation.

## Assembly & use

1. **Free the door.** Flex the slider's door up and down a few times, to
   check the arches came off the bed free of it and of each other (and to
   break any strings). It feels springy and comes back on its own: it only
   clicks once the frame is pressed into the shell, which is what the arches
   push against.
2. Drop the **slider** into the shell, grip pad through the window. It needs
   firm thumb pressure at the sides: the frame is meant to bear on the shell
   walls there.
3. Drop the **number card** in on top, digits toward the door and the
   pocket's open end at the tag's bottom edge. It fits the shell any way
   round, but only that way puts the digits behind the window; if the
   address card will not lie flat in the next step, take the number card
   out (open the door and press it out through the window with a toothpick)
   and turn it.
4. Lay the **address card** into the pocket on the number card's back,
   lettering down (toward the number card, the way it came off the bed), tab
   pointing out of the bottom edge. Nothing stops it going in lettering up,
   so before you close the back, check that its blank face is the one
   looking at you.
5. Slide the **back plate** (the teal part with the two rails on it; the
   shell is the one with the name) up into the shell from the bottom edge
   until both pawls click. To open the tag again, press both latch teeth in
   from the sides with two fingernails or toothpicks, then slide the plate
   back down; do not push on the plate first.
6. Stretch the **bumper** over the front rim until its rib drops into the
   groove.
7. Hold the tag with the name the right way up for someone facing the dog:
   it clips on upside down just as easily. Lay the collar between the two
rails on the back and slide the **clip** in from the side until it
clicks. To take the tag off, pinch the two ears together and slide the
clip out — two hands, with the dog on your lap.

In use: push the orange bar up to read the number, push it back down to cover
it. Pull the orange tab to read the address, push it home until it clicks.
Leave the door closed when nobody is reading it: a spring parked in its
second position for weeks slowly relaxes. Showed it off to someone? Push it
back down before you walk away.

## Honest limits

- **Nothing here has been printed yet.** The geometry is checked digitally on
  two geometry kernels (every fit, every motion, printability, a test slice),
  and the forces below come from beam theory and a finite-element model of
  the snap arch. The coupon exists because the first print is the real test,
  and the field-test log in `NOTES.md` is empty.
- Predicted forces: about 1.7 N to open the door (1.1 to 2.5 across printers
  and PETG brands) and about 0.5 N to close it (0.2 to 1.0); about 3 N to
  pull the address card and 2 N to push it home; about 0.8 N on each ear to
  release the clip. That is a light switch, not a child lock, and the click
  on the way down is the faint one.
- Read the number roughly square-on. The digits lie 3.2 mm down a well: from
  more than about 14° below, the window's edge starts to hide their feet, and
  from more than about 30° above, the open door's grip pad hides their tops.
- It is an ID tag, **not a leash point**. The clip is sized to survive a
  snagged tag (roughly 100 N by hand calculation, untested) and to let go
  before a collar would.
- It is sized for a 25 × 3 mm collar. Measure your collar's width and
  thickness before you print anything, and set `collar_w` and `collar_t`
  (a wider collar needs a taller tag, `tag_h`; the file says how tall).
  The rails fit one thickness: on a thinner collar the tag works but slides
  along it, so reprint the back plate with your `collar_t` (the clip is the
  same at any thickness). Set the width too: left at 25 mm, a 19 mm collar
  has 6.6 mm of play between the rails, and a new width changes the clip
  as well as the back plate, so reprint both.
  The mount is for a flat strap. A rolled or rope collar has no flat face
  for it to hold, so the tag can tilt about it, and the file refuses a
  collar thicker than 6 mm.
- A hard knock, a scratching paw, a twig that catches the grip pad, or a
  child who finds the click fun can snap the door open. That loses neither
  the tag nor the number, but an open door shows the number until someone
  closes it, and a door left open for weeks slowly loses its snap. Check
  the tag after every park or hedge, not just now and then, and when a
  lost dog comes home: whoever found it read the tag, and may have left the
  door open and the card out.
- Shut, the snap arches sit in the shape they were printed in and carry next
  to no load. Parked open they are bent to about 1.3 % strain, and PETG
  slowly gives way under that, faster when warm and quickly near its
  softening point, about 80 °C, which a car in the sun can reach. A door
  that has sat open comes back weaker: it opens more easily, holds open less
  firmly, and shut it may stop short of coming all the way down. So close it
  before the tag goes anywhere hot, and keep the tag out of a hot car. Once
  a month, and whenever you find the door open (above all when a lost dog
  comes home: a door a finder left open for days is the likeliest to come
  back short of shut), push it shut, click it open and let go (it must stay
  open), then push it shut again (the orange bar must sit right down, with
  no dark sliver of the window below it). If either fails, the slider needs
  replacing: print a new one at the `pad_squeeze` you tuned, about 40
  minutes. Getting the old one out is untested, since the shell has no
  push-out holes like the coupon's tray: take the back plate and both cards
  off as for a new card, then press the grip pad through the window to push
  the slider out the back. That may break its arches and leave the frame in
  the shell; if it does, print a new shell too, about 1¼ hours.
- The ADDRESS tab is the one part that sticks out, so a blanket, a branch or
  a fence can catch it and pull the card out to its stop. The card cannot
  come off, but the address then shows until someone pushes it home, just
  as an open door shows the number.
- Dried mud can jam the door and the card. Rinse the tag under the tap and
  let it dry; don't pick at the slots with a fingernail, because a
  fingernail is exactly what opens the door. Water stays in the gaps, so
  after a swim or a wet walk in a frost the door can ice shut: let it thaw,
  don't force it. On a one-colour print, check the lettering's fill once
  the tag is dry (Printing it in colour). Take the tag off before the
  collar goes in a washing machine (pinch the clip's ears and slide it
  out, step 7), and keep the tag out of the machine and the dryer: their
  heat softens PETG as a hot car does, and the tumbling can knock the door
  open while it is warm.
- The six rigid parts need a 0.2 mm nozzle, and most printers ship with a
  0.4, so for most people this starts with a nozzle swap. PETG through a
  0.2 mm nozzle is also prone to clogging: dry the spool first and expect a
  slow print. TPU and a 0.2 mm nozzle do not get on; print the bumper with a
  bigger one, or leave it off. The tag works without it, but its lip is what
  keeps a tag lying face down off the grip pad (a paw or a twig still
  reaches it).
