# sbc-case — vented Raspberry Pi 4 case with fan mount

A two-piece FDM case for the Raspberry Pi 4 (and other NopSCADlib-catalogued
SBCs) with a 40 mm intake fan, heat-set inserts at every repeated-assembly
point, and cable access through open skirted edges — no connectors ever fight
a tight hole. The standoff pattern is generated from the board's own mounting
hole list at build time, so pointing `board` at another PCB re-places the
standoffs automatically.

![Product shot](previews/product-hero.png)

*The Raspberry Pi 4 and 40 mm fan are shown for fit — both are purchased
separately (see the bill of materials below).*

![Your Pi on the generated standoffs](previews/product-populated.png)

*Shown in the case's own charcoal, so the board reads dark; the color notch
view lower down shows the green board and gold header pins seated just below the notch lip.*

![Base — the bare tray](previews/product-base.png)

![Preview](previews/iso.png)

![Board view](previews/board.png)

## What you get

- `base` — the tray: floor, skirted cable edges, four board standoffs (generated
  from `pcb_screw_positions`), four through-bored lid-screw posts
  (~95 × 76 × 26 mm)
- `lid` — the flat top: register lip (notched around the lid-screw posts),
  co-planar intake grille over the Ø37 fan zone (not an open bore),
  four insert bosses on the inner face, lid-screw holes
  (~95 × 76 × 2.5 mm plate + 7 mm bosses)
- `sbc-case-coupon` — two crops of the same case corner that nest; print it
  first to tune the fits (~33 × 76 × 26 mm)
- `foot` — one slip-/glue-in tread + plug (print four); only mates a `base`
  sliced with `printed_feet = true` (the stock base has no bed-face sockets)
- `sbc-case-grille-coupon` — a lid-plate crop over the fan bore at the same
  outer-face-down pose as `lid`; **plate only** (`lid_t` thick): co-planar
  grille plus the four M3 fan screw holes on 32 mm pitch, **without** the inner
  heat-set insert bosses. You can hold a 40 mm fan on the outer face and nut the
  screws to check pattern and frame coverage; M3 × 20 screws meant for inserts
  have nothing to bite. Print it to compare `grille_hole_d` / `grille_web`
  without a full lid (~45 × 45 × 2.5 mm)

Plus the hardware on the bill of materials (see
[ASSEMBLY.md](ASSEMBLY.md)): 8 × M3 heat-set inserts, 4 × M2.5 screws, 4 × M3
cap screws, 4 × M3 × 20 dome screws + washers, one 40 mm 5 V fan, and either
four **adhesive rubber feet** (default) or **four printed foot parts** you
enable in the Customizer (`printed_feet = true` — slice `base` plus four copies
of `part="foot"`; no rubber-dot BOM line) — plus 4 × M3 nuts if you'll run the
grille-coupon fan check. The screws come out of one standard **M2.5 / M3
assortment**; add one bag of **M3 heat-set inserts**, that single fan, and a
strip of **adhesive feet** unless you print the feet — **four carts, not five**
separate hardware orders when you use adhesive dots.

## Print settings

- **Material:** PETG or ASA
- **Layer height:** 0.2 mm
- **Infill:** 15 %, gyroid
- **Supports:** none needed — both parts are support-free by design
- **Vents:** leave supports **off** — each of the four +Y-wall slots is a 12 mm
  tunnel whose ceiling bridges only the **2.0 mm wall thickness**, so it comes
  out clean even in PETG; a little ceiling droop *inside* the slots is normal
  and faces down into the tunnel — you only notice it from vent height, not from
  across the desk. ASA — the page's other supports-off material — bridges a touch
  fuzzier here than PETG; same call, leave supports off, the droop still faces
  down into the tunnel. Auto-supports here just weld into the tunnels.
- **Orientation:** `base` floor-down as modeled; `lid` outer-face-down (the
  rendered `part="lid"` orientation) — the register lip and fan bosses print
  as standing features. **Print the coupon first** (with a brim) — see below.
- **Seam:** set it to **Back** (or a scarf seam). The stock *Aligned* seam
  stacks a vertical ridge on the base's show walls, and one stack lands inside
  the cavity right where the lid lip registers.
- **Plate (PETG):** print PETG on a **textured** sheet — it welds to smooth PEI.
- **Enclosure (ASA):** ASA wants an **enclosure** — the flat 94.5 × 76.2 mm lid
  and the long open skirt edges lift on a cold chamber. No enclosure → use PETG.
  And **coupon in the material you'll ship**: ASA prints the register fit tighter
  than a PETG coupon suggests (its shrink eats the 0.25 mm `fit_clearance` budget),
  so bump `fit_clearance` a hair before reaching for sandpaper.
- **Lid first layer:** enable **elephant-foot compensation** for the `lid`. It
  prints outer-face-down, so its show face *is* the bed face (the `base` already
  carries a 0.6 mm bed chamfer; the lid plate does not). Printing the coupon, which
  nests the lid and base crops on one plate? A **global** elephant-foot setting is
  fine — the base crop's fit is a vertical cavity wall the compensation never
  touches, and its floor-and-skirt footprint hides the 0.1–0.2 mm shave.
- **Feet:** by default, stick four **adhesive rubber feet** on the floor — the
  case sits on a flat base, and feet are meant to keep it from walking when you
  plug a cable in one-handed (untested — no real print logged yet). Or set
  **`printed_feet = true`** before you slice: the `base` gains four shallow
  blind sockets on the exterior bed face (an 8 mm bore ~1 mm up into the 2 mm
  floor — a layer ~5–6 bridge; slight droop of the socket ceiling is normal;
  print one foot first to check fit), and you print **four** `foot` parts
  (tread on the bed, plug standing up) and install each into a socket so the
  tread stands **below** the flat bottom — real lift and corner contact without
  bridging the whole floor. The plug is a **slip fit in every material**
  (7.76 mm plug in an 8.00 mm socket, ~0.75 mm engagement after the plug is
  shortened so the tread shoulder seats on the bed face) — glue with CA if you
  want the feet to stay when you lift the case. Anti-walk grip rides on the
  **tread material**: PLA/PETG give risers, not grip; **TPU** is the grip bet.
  On a socketed base, don't oversell adhesive dots under the feet — use larger
  dots or CA. Tune `foot_fit_clearance` if your printer runs tight. Each socket
  mouth carries a small bed-face flare so first-layer elephant foot is less
  likely to pinch the 0.12 mm radial clearance. Default off leaves the stock
  `base`, renders, and coupon unchanged.

  ![Printed foot — tread / plug step](previews/foot.png)

  ![Base bed face with printed-foot sockets](previews/base-feet.png)
- **Grille holes (PETG):** a few wisps or strings across the ~30 small
  through-holes are normal — clear them with a needle or fingernail before
  assembly.
- **Grille tone:** a faint blade-pass hum at full fan speed is normal for a
  close co-planar grille on a 5 V + GND hookup (constant speed) — unplug the
  fan lead at the GPIO header when silence matters, or add a separate PWM or
  buck controller if you want variable speed.

The as-printed pose — iso, top, front and bottom-iso of the sliced parts:

![As-printed contact sheet](previews/contact-sheet.png)

## Parameters

| Parameter | Default | What it does |
|---|---|---|
| `board` | `RPI4` | NopSCADlib board type — standoffs follow its hole list |
| `fit_clearance` | 0.25 mm | lid register lip vs cavity wall; tune on the coupon |
| `standoff_h` | 5 mm | board standoff height (4–6 per the brief) |
| `interior_h` | 24 mm | interior height; sized over the tallest RPI4 connector |
| `fan_type` | `fan40x11` | fan vitamin; grille clip and boss pitch follow it |
| `fan_center` | (−10, 0) mm | fan position; biased toward the SoC |
| `grille_hole_d` / `grille_web` | 5.0 / 2.0 mm | co-planar intake holes and solid web (B11) |
| `board_clr` | 0.75 mm | board-to-wall clearance |
| `wall` / `floor_t` / `lid_t` | 2.0 / 2.0 / 2.5 mm | shell thicknesses |
| `printed_feet` | `false` | blind corner sockets in the `base` + separate `foot` parts |
| `foot_socket_d` / `foot_socket_depth` | 8 / 1.0 mm | socket bore and depth in the floor (depth ≤ `floor_t` − 0.6) |
| `foot_protrusion` / `foot_tread_d` | 2 / 10 mm | tread below the bed face when installed; tread diameter |
| `foot_fit_clearance` / `foot_corner_inset` | 0.12 / 12 mm | plug = socket_d − 2·clearance; corner inset ( −X feet shift +X to clear board bosses) |
| `foot_feature_margin` / `foot_socket_mouth_chamfer` | 0.5 / 0.2 mm | boss/post wall; bed-face socket flare when feet enabled |

All parameters are at the top of `sbc-case.scad` in Customizer sections;
override on the command line with `-D 'fit_clearance=0.3'`.

## Assembly & use

Full bill of materials and step-by-step instructions: [ASSEMBLY.md](ASSEMBLY.md)
and the exploded view below. The short version: melt the inserts in **flush with
the post top** (see the exploded view), drop the
board on (it self-locates on the standoffs), screw it down, seat the lid, bolt
the fan on blowing into the case.

![Exploded assembly](previews/exploded.png)

If a fit is off, tune it on the coupon (NOTES.md, "Print this first") and
reprint only the affected part — the coupon is cropped from the same geometry,
so what you feel there is what the full parts do.

## Living with it

- **Swap the micro-SD without opening the case.** The −X edge is open, so the
  card — and every cable — *should* come out with the lid on and every screw
  untouched — the first real print verifies the card clears the restored rim
  (the planned field test in NOTES). The 2 a.m. reflash needs no tools.
- **GPIO stays reachable.** A notch in the +Y wall clears the 2×20 header, so
  jumper wires reach the pins with the lid on. A full 2×20 IDC ribbon socket
  (~51 × 8 mm) does **not**: the lid-on window is 55 × 8.5 mm in the wall but
  only 6.0 mm high inside the lid lip, and the two fan leads that already
  exit here cannot share that opening with the housing. A seated full socket
  keeps the lid off until the queued wider notch; stay on jumpers for
  day-to-day work with the lid on. The two fan leads ride the +X end of the
  notch, low where they exit — keep jumpers toward the centre or above them.
- **Serviceable where it counts.** The heat-set inserts sit at the two joints
  you ever revisit — the lid and the fan — so opening the case or swapping the
  fan (a sleeve-bearing 40 mm fan is typically a 4–6 year part) never chews a plastic
  thread. The board screws are the ones you touch once. One catch the fan adds: it
  lives on the lid, but its lead plugs into the board — so unplug that lead at the
  header before you lift the lid, or a set-aside lid hangs by two wires.
- **Closed ceiling over the fan bore.** The fan bolts to the lid's **outer**
  face (above the plate); the grille is co-planar holes in the plate, not a
  blade guard from outside. It closes the case ceiling over the Ø37 zone so **fingers and larger dropped
  objects** (coins, washers) meet the 2 mm webs instead of falling through a bare
  bore — not protection against small hardware: **Ø5 mm** holes still pass M2.5/M3
  screws (~2.5–3 mm shank), paperclips, and stiff wire. With the lid **off the
  case**, a **pencil tip** fits a hole where a fingertip meets the web (assembled,
  the fan bolts to the outer face and covers the grille). Geometric open area
  inside the bore is ~38 % of an unobstructed Ø37 disc at the default 5.0 / 2.0 mm
  holes and webs — 21 full holes, no partials at the rim (~62 % less open area
  than a bare bore; not a measured airflow figure). Open **`sbc-case.scad`**, set **`part` to `grille-coupon`**, and
  tune **`grille_hole_d` / `grille_web`** in the Customizer (the wrapper
  `sbc-case-grille-coupon.scad` does not list those sliders — OpenSCAD only
  exposes variables assigned in the file you opened, not in an `include`), then
  **reprint the grille coupon** to compare presets on the bench (for
  example Ø6 holes on 7.6 mm pitch — 1.6 mm webs, ~49 % open — stays above the
  1.2 mm web floor) before committing to a full `lid` reprint. The grille coupon
  proves hole size, web width, and printability of the co-planar pattern only —
  it does **not** measure airflow, thermals, or noise, and the fit coupon still
  proves register lip, post, and board-pilot fit only (no grille).

![Lid at print pose (outer face down): co-planar Ø5 mm grille over the fan bore — full holes only, no rim crescents](previews/lid-grille.png)

*Lid `part` at print pose; the fan mounts on the opposite face in use.*

- **Keep it breathing.** The fan still blows *in* through the grille and the
  open-skirted case, so it is an intake for dust too — on an always-on build,
  blow through the grille and the vent row out every few months.

![GPIO access notch above the 2×20 header — jumpers exit here with the lid on](previews/notch.png)

## Licensing

This design incorporates parts of [NopSCADlib](../../lib/NopSCADlib/VENDORED.md), which is
licensed under **GPL-3.0**: the board, fan, insert and screw definitions it
reads at build time and renders in its assembly documentation. The exported
case geometry is therefore a GPL-3.0 combined work — you may print and share
it freely under those terms, keeping the license and attribution intact. This
isolation is deliberate (see [docs/licensing.md](../../docs/licensing.md)): designs
that do not use NopSCADlib in this repo are unaffected.
