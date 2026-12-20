# Camera descriptions — saber-tape-dispenser

Rendered by `./scripts/render.sh saber-tape-dispenser --previews`. Cameras
are frozen once reviewed: a new region to show gets a NEW line in
`cameras.conf`, never a moved camera (before/after comparisons across
review rounds must align).

- **contact-sheet** — the 2×2 iso / top / front / bottom-iso of the default
  render: the assembled dispenser, printed parts only (no roll). The bottom-iso
  shows the cover closing the base's underside and its four bumper
  recesses.
- **hero** — the whole dispenser in 3/4 view from the front, pommel end
  nearest: the knurled ring, the six grip fins, the clamp with its control
  box (bolt and the strip of five bubbles), the blank label section with
  the roll standing in its well, and the emitter shroud with the cutter on
  top. The tape is drawn from the top of the roll over the cutter's land
  and down over the teeth.
- **back** — the same from behind, emitter end nearest: the black lever
  plate on the shroud's back with the silver stud, the two rivets and the
  button, and the open end of the emitter cup.
- **section** — orthographic cut down the middle of the hilt
  (`part="cutaway"`, cut faces drawn in the scheme's cut colour): the tube
  and its bore, the grip and clamp sleeves, the liner in the well with the
  spool seated, the roll on the spool, the shroud collar over the tube's
  front end, the blade in the cutter tower, and both feet in their sockets
  in the base, with the pins through them and the ballast bays between the
  ribs.
- **cutter** — close on the cutter from the emitter end, roll off
  (`show_roll=false`): the silver blade in the tower's channel with its
  teeth just past the land, the tower's cheeks either side, and the black
  emitter cup below.
- **pommel** — close on the pommel end face from low at the front: the
  80-rib knurled ring, the V-groove rings and the ring of dimples on the end
  face, and the ribbed neck with the fins' ends seated in its comb.
- **well** — the roll well from above, roll off (`show_roll=false`): the
  liner in the slot, the spool in its two seats, the clamp's notch the well
  runs into, and the cutter tower at the front.
- **base-inside** — the base alone in its print pose, open underside up
  (`part="base"`): the three ballast bays, the two ribs, and the two socket
  boxes with the pin holes across them.
- **kit** — every printed part in its print orientation, grouped by colour
  (`part="kit"`): grey base, cover and base pins on the left; the silver
  tube standing on its pommel; the black grip, clamp and shroud standing on
  end; the liner, spool and black trim set; and the silver blade and trim
  set.
- **coupon** — the print-this-first coupon from nearly overhead, every
  piece clear of the others: the 12 mm ring of the tube (front left) and the
  sleeve ring at `sleeve_clear` (front right), so the sleeve ring's wall reads
  on its own; behind them the rivet tab and rivet, the hub-pin socket block,
  the hub pin, and the standing block with the stud's side hole facing the
  camera, with its gauge pin. Size cue: the tube ring is 44.4 mm across at the default
  `label_d`, and the whole coupon spans about 107 × 81 mm. Reframed in place
  in review round 1 (NOTES.md, Preview history); frozen from there.
