# VESA shelf

A behind-monitor tray that bolts onto your display's VESA holes and puts a
Raspberry Pi, mini-PC, slim video bar, USB hub, or cable loop in the dead
space behind an arm-mounted screen — no straps, no adhesives.

![Product shot](previews/product-hero.png)

![4-view contact sheet](previews/contact-sheet.png)

## What you get

- `shelf` — one printable part: VESA plate (4× M4 clearance + optional centre
  cable pass), cantilever tray with front lip, one closed side, open cable
  edge, and a cable-loop ear. About 120 × 86 × 147 mm at the 100 × 100
  default (plate width × overall depth × height).

## Print settings

- **Material:** PETG preferred (loaded cantilever); PLA fine at the 400 g
  rated payload
- **Layer height:** 0.2 mm
- **Infill:** 25 % gyroid
- **Supports:** none — tray on the bed, plate standing, 45° gussets,
  teardrop M4 bores
- **Orientation:** as rendered — tray floor flat on the bed
- **Perimeters:** ≥ 3 (the 6 mm plate is the load path)

## Parameters

| Parameter | Default | What it does |
|---|---|---|
| `vesa_pitch` | 100 mm | Square VESA MIS-D pitch (75 or 100) |
| `plate_t` | 6 mm | Shelf plate thickness; part of the screw-engagement budget |
| `arm_plate_t` | 0 mm | Arm VESA plate thickness on the same screws (measure; 0 = none) |
| `spacer_t` | 0 mm | Optional spacer stack between shelf and display |
| `tray_w` / `tray_d` | 110 / 80 mm | Tray floor size (Pi 4 case fit with margin) |
| `tray_drop` | 25 mm | How far below the lower VESA holes the tray hangs |
| `payload_g` | 400 g | Rated payload — drives the root-stress assert |
| `screw_len` | 16 mm | Purchased screw length under the head |
| `cable_pass_d` | 20 mm | Centre cable pass (0 disables) |

All parameters are at the top of `vesa-shelf.scad`, grouped in Customizer
sections; override on the command line with `-D 'vesa_pitch=75'`.

## Bill of hardware

Purchased — nothing threads into the print:

| Qty | Item | Notes |
|---|---|---|
| 4 | M4×0.7 machine screw | Length from the engagement formula below |
| 4 | M4 flat washer (DIN 125 A, ~Ø9 × 1 mm) | Under the screw head |

**How the screws are shared.** On a direct-to-display mount the stack from
the screw head is: **washer → shelf plate → display insert**. On the
advertised arm-mounted install the same four screws also retain the arm's
VESA plate, so the stack is: **washer → arm VESA plate → shelf plate →
optional spacers → display insert**. Measure `arm_plate_t` and any
`spacer_t`, then choose `screw_len` so

`display_engage = screw_len − washer_t − arm_plate_t − plate_t − spacer_t`

stays in **[4, 10] mm** (10 mm is the VESA MIS-D typical max). Defaults
(`arm_plate_t=0`, `spacer_t=0`, `screw_len=16`) give 9 mm for a direct
mount. A 6 mm arm plate with a 16 mm screw leaves only 3 mm and the model
`assert`s — use e.g. `screw_len=18` (`-D 'arm_plate_t=6' -D 'screw_len=18'`)
for 5 mm engage, or lengthen further / add spacers so you never exceed 10 mm.

## Assembly & use

1. Confirm your monitor (or arm) exposes a 100 × 100 or 75 × 75 VESA pattern
   and that the **arm head does not fully cover** those four holes. Some
   arm heads do — this design cannot reach through a covered pattern.
2. Measure the arm VESA plate (and any spacers you will use); set
   `arm_plate_t` / `spacer_t` and pick `screw_len` from the engagement
   formula above before you buy screws.
3. Confirm behind-monitor clearance ≥ `tray_d` (80 mm default) for the tray
   depth you chose.
4. Print `shelf` tray-down, no supports.
5. Bolt through washer → (arm plate) → shelf → (spacers) into the display
   inserts — tray hanging **below** the hole pattern, open cable edge to
   the side you want cable access. The gussets clear Ø9 M4 washers at both
   75 and 100 mm pitches so the washers seat flat.
6. Set the device on the tray; loop spare cable through the ear if useful.

To switch to 75 × 75, render with `-D 'vesa_pitch=75'` (Customizer also
offers it). Do not invent other pitches — only published MIS-D square
patterns are supported.
