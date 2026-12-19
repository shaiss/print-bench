# nuggs-port-gauge — engineering log

## Goal

A calibration gauge for the NUGGS genderless quarter-turn port: one
**reference head** at nominal geometry and two **ladder plates** carrying
five `port_tol` steps (0.20 / 0.25 / 0.30 / 0.35 / 0.40). The owner mates
the head against each step, scores won't seat or won't turn / seats and
clicks home / seats but wobbles, and the winner becomes the `port_tol`
every NUGGS coupon on that printer is cut at. Issue #514.

Who shouldn't buy it: if you will only ever build one NUGGS module, that
module's own coupon is the cheaper instrument. This gauge earns its keep
from module two onward (N ≥ 2).

## Given / assumed measurements

| Measurement | Value | Source |
|---|---|---|
| Bore / port standard | 80 mm bore, full `nuggs_cfg()` defaults | given — `lib/nuggs-coupling.scad` |
| `port_tol` steps | 0.20, 0.25, 0.30, 0.35, 0.40 | given — brief, bracketing the inherited 0.30 |
| Port projection | 10 mm | given — `nuggs_cfg()` default |
| Lugs per port | 3 | given |
| Mating envelope | Ø96.8 mm (`2 · r_out`) | measured from defaults (`r_out` = 48.4) |
| Step centre pitch | ≥ 96.8 mm (shipped 97) | HITL decision `ladder-plate-layout`; `step_pitch` in `.scad` |
| Value emboss | 0.60 mm | assumed — brief; above the ~0.5 mm close that blurred `perspective-coin` |
| Plate footprint | ladder-3 ≤200×200 plan (assert + printcheck) | HITL yes — brief ≤200×120 / sketch ≤200×135 used the bore, not the Ø96.8 ring; geometric floor ≈200×187 |
| Style | none | given — calibration artifact |

## Key decisions

### HITL `ladder-plate-layout` = YES (2026-10-12)

Five steps cannot share one ≤200×120 plate once the mating envelope is the
ring OD (Ø96.8), not the 80 mm bore. Owner chose **two plates, all five
values**: `ladder-3` (0.20 / 0.25 / 0.30) in a 2+1 triangle + `ladder-2`
(0.35 / 0.40) side by side + one `reference-head`. Deliverable is the
3-object 3MF (`ci.plate`), never a merged STL.

### Everything prints standing on sector tips

A laid-down `nuggs_neck` (port axis horizontal) scores CRITICAL in
printcheck — ~26 % unbridgeable overhang on the bayonet ring — so both the
reference head and the ladder plates print in the family coupon pose: port
axis vertical, standing on sector tips. The reference head adds a bed-level
grip tab for handling; use pose is still "hold the tab and mate by hand."
Plate footprints at `step_pitch = 97` measure ~200×197 (3-step) and
~200×114 (2-step). The brief's ≤200×120 and the HITL sketch's ≤200×135 both
assumed the 80 mm bore; three Ø96.8 envelopes at pitch 97 need ≈200×187
before labels — those tighter ceilings are impossible. Post-HITL plan limit
is **≤200×200**, asserted in `.scad` (`plate3_max`) and enforced by
`printcheck.args` (`--build-volume 200x200x256`).

### Raised tip feet so a seated head clears the backplate

A mirrored seated head's coaxial neck is `neck_len` (21 mm) long and extends
below the joint toward the plate. With tips buried directly in a 3.2 mm
backplate the joint sat at only 12.4 mm, so the neck entered the plate.
Each station now sits on **sector-shaped tip feet** (outer-tip azimuths only —
a full annulus blocked the seated head's complementary sectors and collar)
with joint at `neck_len + plate_t + mate_clear` (25.2 mm): the seated neck
bottom clears the backplate top by `mate_clear`, and a `ro + 0.5` hole through
the plate keeps that corridor open. `seat-*` fitchecks intersect the complete
printed head (grip included) with this backplated station.

### Grip stays outside the mating envelope

The grip body starts at `r_out + grip_clear` (48.7 mm), fully outside the
receiving outer ring. A 6 mm-wide web bites `grip_web` into the head's own
outer tip crest so the tab is one body. An earlier root at `r_out - 8`
(40.4 mm) overlapped the receiving tube at `ro = 42.4`, and a wider web
kissed the station outer sector at lock-m. Guards refuse a root inside
`r_out`; `seat-lock-m` / `seat-lock-p` prove clearance at both locked
clockings.

### Tip bed chamfer on head and coupon (not plates)

The reference head (and coupon stubs) stand on sector tips at z = 0, so
first-layer squish lives on the datum that touches every rung. A 0.4 mm 45°
chamfer on each outer tip OD is applied as a `difference` on the assembled
head/coupon; `port_stub` stays a one-line `nuggs_neck()` wrapper (N3 — no
coupling-profile change). Ladder-plate tips bury 0.8 mm into the pedestal
and do not take the cut. Debur the head's port face before first use.

### Labels stay off the interior pocket

`ladder_station` takes a per-station `label_dir`. On the 2+1 triangle the
two base stations label −y (open front) and the apex labels +y (free outer
edge). Station order puts **0.30** (decision-rule anchor) on a bottom centre
so it is readable without crouching into the pocket; apex carries 0.20.
Centres stay on the 97 mm pitch (N2); all five values remain (N1).

**Label-clearance wall:** label centreline at `r_out + plate_margin/2 + 1`
(= 50.9 mm with defaults); 7 mm cap height → inner glyph edge ≈ `r_out − 1`.
All five labels share the same glyph count today, so nothing clips — check
this wall before a wider value or font change.

### One knob, five `nuggs_cfg(port_tol=…)` calls

No bespoke coupling geometry. Every step is `nuggs_neck(nuggs_cfg(port_tol=t),
…)`. Raw-neck fitchecks prove each step accepts the nominal neck at the
insertion clocking (`mate-0xx empty`) and that a mis-clocked pair still
interferes (`mate-ctrl`). Complete-part fitchecks (`seat-0xx`, `seat-lock-*`,
`seat-ctrl`) repeat that proof with the printed reference head — grip
included — against a backplated station.

### No physical negative-control step

The brief's open question (a printed `port_tol = 0.10` "must not seat"
step) stays out of scope — the digital `mate-ctrl` covers falsifiability.
Mirror-readable embossing on the mating face is also out.

## Print this first

`nuggs-port-gauge-coupon.scad` — a reference stub and a receiving stub at
0.30, the same mate as the middle rung on `ladder-3`, small enough to catch
a bad first layer before the big plates. Print, pick up, mate and twist.
**Binds** (won't seat or won't turn): fix elephant foot / first-layer
squish before committing either ladder plate. **Flops** (seats but
wobbles): the printer probably wants a tighter `port_tol` — print
`ladder-3` first; `ladder-2` may be skippable. The coupon is the
catastrophe check; the tightest rung the head actually seats on the ladder
is the number. Then print `reference-head` + both plates from the
multi-object 3MF (`./scripts/plate.sh nuggs-port-gauge`).

CI print-time / filament estimates (gate --slice on this candidate; PLA
est.): coupon ~4 h 36 m / ~60 g; reference-head ~2 h 28 m / ~32 g;
`ladder-3` ~12 h 23 m / ~151 g; `ladder-2` ~7 h 36 m / ~92 g; **all four
~27 h / ~336 g**.

Tuning steps after a real ladder print:

1. Start at **0.40** (widest seats easiest first). Flip the reference head
   port-face down onto each ring, line the lugs up with the gaps, twist
   about **14°** (`twist_deg`) either way to lock — not a quarter-turn —
   and hold the plate flat with the other hand. Run 0.40 → 0.20 then back
   (or have someone call rungs out of order) so the known 0.30 default does
   not bias the call.
2. Score each rung: won't seat or won't turn / seats and clicks home /
   seats but wobbles.
3. **Decision rule:** choose the tightest rung that seats and clicks home
   without binding. Keep **0.30 only if the 0.30 rung itself passes**; if
   0.30 binds and 0.35 is the tightest passing rung, preserve **0.35** as
   the measured winner for the next coupon. Consider a `printer.conf` note
   only when the winner is more than one step away from 0.30 — that
   threshold stays separate from which value the next coupon uses.
   Confirm in a FIELD-TEST entry.
4. **Session-level outs:** if all five rungs bind, fix the first layer
   before blaming `port_tol`. If even 0.40 wobbles, the printer needs
   attention before the port does.
5. **Wear:** rings are PLA mating surfaces; heavy use drifts readings
   looser. Re-run the ladder against a fresh coupon if the gauge is a year
   old or heavily used.

## Print settings

- **Orientation:** as modeled — standing on sector tips (plates on their
  backplate with raised pedestals; reference head on tips + grip tab).
- **Supports:** none.
- **Material:** PLA fine for a gauge; PETG if it will live in a toolbox.
  Print all four pieces — head, coupon, and both plates — in the same
  filament.
- **Layer height:** 0.2 mm, 0.4 mm nozzle.
- **Infill:** 15–20 %.
- **Seam:** scarf on both ladder plates and the reference head — a stacked
  Back ridge is 0.1–0.2 mm and biases every reading the same way; adjacent
  rings kiss at ~0.2 mm (`step_pitch` 97), so scarf is required.
- **Brim:** 5 mm recommended on both ladder plates, the coupon, and the
  head; check the plate doesn't rock on a flat table before gauging.
- **First use:** debur the head's port face (blade or fingernail) before
  the first session.

## Field test log

(none yet)
