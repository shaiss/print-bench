# Preview shot descriptions

What each `cameras.conf` shot exists to show. A camera is frozen once a
reviewer has seen its shot: add a line, never reframe one. Review round 1
saw every shot above `coupon-underside`, review round 2 saw
`coupon-underside`, review round 3 saw `coupon-gauge`, review round 4 saw
`coupon-gauge-sight` and review round 5 saw `arch-root`, so every shot here
is frozen.

The assembled views are colour previews: every part in the colour it is meant
to print in, with the lettering laid on in its ink colour. They are drawn
from the same solids that are exported, but the colours are a preview, not a
render of a multi-material print.

- **contact-sheet** — the toolchain's fixed 2×2 (iso / top / front /
  bottom-iso) of the default preview: the assembled tag, door closed, card
  home. The top view is the tag as a stranger reads it. The bottom-iso
  quadrant shows the back plate, the two collar rails and the latched clip.
  The parts print separately, so this is not the bed-contact check; `plate`,
  `slider` and `coupon` are.
- **hero** — the front, door closed, from slightly below and to the right:
  the name, SLIDE / UP above the orange door, MY NUMBER on it, and the
  ADDRESS tab hanging out of the bottom edge. Everything a passer-by sees.
  The camera's tilt makes SLIDE and UP look offset, and makes the bar's
  left end look as if it rides over the frame. Square-on, the two words
  share one baseline. The bar runs 1.6 mm past each side of the window
  (`win_lap`) on purpose, so no gap at the ends can show a digit. The page's
  caption says both (Jane, review round 17).
- **on-collar** — the same tag on a 25 mm collar, from the other side: where
  the strap runs behind the tag and how much of the tag hangs below it. The
  door is shut, as on a dog: the orange bar is its grip pad, which at this
  tilt can read as open (Drik, review round 13), so the caption says so.
- **revealed** — door parked open (the digits where SLIDE / UP was covered)
  and the address card pulled to its stop. The camera is close to square-on
  on purpose: the digits lie 3.2 mm down a well. The bottom rim reads
  continuous at this angle, so the card can look as if it floats past it;
  the captive card actually runs through a bottom-edge exit slot, and the
  caption names that (Drik, review round 18). The orange step above the
  bar, over the U of NUMBER (the tag's centre line, not the gap between MY
  and NUMBER, as this note said before round 17), is the foot of the stem
  that carries the push into the arches, not a flaw in the bar; the caption
  says so too (Jane, review round 17).
- **collar-mount** — the back, on the collar: the two rails, the clip
  latched behind the strap, its two pinch ears at the right-hand end.
  The white piece below the bottom edge is the back of the address card's
  pull tab, which a cold read takes for a loose sticker (Jane, review
  round 17), so the caption says so.
- **clip-out** — the same view with the clip 60 % of the way out: the
  V-nosed edges that ride in the rail grooves and the two latch fingers.
- **stack-exploded** — the seven parts pulled apart front to back: bumper,
  shell, slider, number card, address card, back plate, clip. The order they
  go together in, read bottom to top.
- **cutaway** — everything left of x = −4 mm removed, on the collar: the
  skin, the slider layer with three arches in section, the two cards, the
  back plate, the collar in its tunnel and the clip behind it.
- **plate** — all seven parts lying the way they print (the file's
  default export is the six rigid ones, 10 mm apart, without the bumper:
  `print-plate`). Shell, number card and address card are face down, so
  their lettering is underneath; the slider shows its four arches, the back
  plate its rails.
- **slider** — the print-in-place snap door as it comes off the bed: frame,
  four arches drawn in their as-printed (closed, stress-free) shape, the
  stem that ties them, the door bar and its grip pad. This is the part the
  fuse check splits.
- **coupon** — the "print this first" plate: the same slider, the tray that
  stands in for the shell (its rim notches gauge where the door parks), the
  top of the address pocket, the head of the address card, the entry end of
  the rails and the whole clip.
- **coupon-underside** — the coupon from below (added in round 1): the fit
  values and `coupon_mark` engraved in the bed face of every piece, read the
  right way round. The tray carries all four values, the slider `PAD` (on
  its door bar), the pocket piece `CARD` and `DET`, the rail piece and the
  clip `CLIP`, the card head the mark alone.
- **coupon-gauge** — the coupon's park gauge (added in round 2, Jane): the
  slider dropped into its tray, door parked where the file says it parks
  (printed exactly, at the default `pad_squeeze`), seen along the right-hand
  rim. The door bar's top edge (where the orange bar meets the teal gap)
  runs into the middle of the rim's notch; on a coupon, it must land
  somewhere along it. The far notch shows on the left rim. The orange band
  along the rim is the top of the slider frame's side wall: it sits just
  inside the rim, flush with the rim's top.
- **coupon-gauge-sight** — the same park gauge from straight above (added in
  round 3, Jane: seen along the rim, two orange edges compete and the bar
  runs out of frame). Both rims and the whole door bar, orthographic and
  untilted, so every edge sits in the picture where it sits in plan, whatever
  its height. The notches are the two pale marks on the left and right rims.
  The door bar's upper edge is the line where its orange meets the teal
  above it: it runs straight across between the notches, and carried across
  the frame's side rail to each rim it lands inside both, near their middle.
  The raised grip pad on the bar is not the edge to read: its bright upper
  edge sits at the notches' lower ends, a hair below them, as it does in the
  part. The notches' cut faces are inked white in this picture only (a flat
  preview shades a notch's floor the same teal as the rim's top), and the
  preview's shading turns that pale grey; on the print they are the tray's
  own colour and show by their shadow. The door is parked where the file says it parks (exactly, at the
  default `pad_squeeze`).
- **arch-root** — the slider's arch roots up close (added in round 4, Jane:
  in the other stills the 0.45 mm arches are easy to take for just another
  rib). The printable slider as exported, a model render rather than a
  slicer preview, seen straight down and orthographic at about 84 px per mm,
  framed on the right-hand ends of all four snap arches. The four thin
  curves dropping to the left, away from the wall, are the arches; the wide
  band on the right is the frame's 1.0 mm side wall, so each arch reads at
  under half its width. Level with the arches a 0.2 mm anchor pad stands
  out of the wall's outer (right-hand) face, the thin step on its right
  edge. Each arch meets the wall through two small root fillets, and the
  straight wall between two roots is where the seam goes. Plan view on
  purpose: the arch's 0.45 mm is its width in plan, the width the slicer
  lays two perimeters across. Top right is the lower tip of the gusset that
  fills the frame's top corner (the corner itself is just above the
  picture).
- **print-plate** — the print plate, what the file exports by default
  (added with the default-export change, after the owner's import split
  into three bodies only): the six rigid parts flat on the bed and 10 mm
  apart, in two columns of three. Left, top to bottom: number card, slider,
  address card; right: shell, back plate, clip. One colour, as the STL
  carries it. The shell and both cards lie face down, so their lettering is
  underneath; the engraving that shows is MY NUMBER on the slider's grip
  pad. The light rectangle in the shell is its number window, open through
  the part. Each part sits apart from the others; a slicer's Split, To
  objects gives these six. The TPU bumper is not on it.
