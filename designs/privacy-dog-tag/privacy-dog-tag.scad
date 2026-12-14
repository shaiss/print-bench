// privacy-dog-tag — a collar tag that keeps its contact details covered until
// somebody needs them.
//
// Front: the pet's name, the words SLIDE UP and one orange bar. Push the bar
// up and it CLICKS open on a stack of bistable snap arches, uncovering the
// phone number. Pull the orange tab at the bottom and a captive card slides
// out with the address. Both moves are labelled, both take one finger, and
// both click.
//
// Seven printed parts, all flat, no supports:
//   shell    teal   front skin + walls, printed face down (name in the bed face)
//   slider   orange print-in-place snap door: frame + arches + door, one piece
//   number   white  the phone number card; rails/stops/detents on its back
//   address  white  the captive pull-out card with its orange tab
//   back     teal   slide-on back plate: dovetail + two self-locking pawls,
//                   and the two grooved rails the collar lies between
//   clip     teal   slides into the rails BEHIND the collar and latches: the
//                   collar mount. No ring, no ties, nothing to thread
//   bumper   TPU    comfort band round the rim (optional; carries no load)
//
// Assembled frame used by every module below: the view from the FRONT. x is
// centred, y runs from the bottom edge (0) to the top edge (tag_h), z = 0 is
// the front face and the tag's depth runs to -z. Depths are written as
// positive numbers d (z = -d) through slab(d0, d1).
//
// Designed for a 0.2 mm nozzle at 0.1 mm layers (see NOTES.md): every depth
// below is a whole number of 0.1 mm layers.

use <compliant.scad>      // bistable_arch_y, root_fillet_2d

/* [What it says] */
// Pet's name on the front (auto-fitted to the space)
pet_name = "MAX";
// Phone number behind the sliding door (auto-fitted)
phone = "555-123-4567";
// Address line 1 on the pull-out card
address_1 = "42 MAPLE STREET";
// Address line 2 (leave empty to drop the line)
address_2 = "SPRINGFIELD";
// Address line 3 (leave empty to drop the line)
address_3 = "";
// Words on the sliding door
door_label = "MY NUMBER";
// Hint above the closed door, left of the door's stem
hint_left = "SLIDE";
// Hint above the closed door, right of the door's stem
hint_right = "UP";
// Words on the pull tab
tab_label = "ADDRESS";
// Small heading above the address (leave empty to drop it)
card_heading = "I LIVE AT";

/* [What to render] */
// assembly: previews the tag assembled, and EXPORTS the print plate (the six rigid parts, flat and apart: split it to objects in the slicer; print-plate is the same). Or one printable part, or one colour body of a part (import a part's colour bodies together as ONE object). plate is a picture of all seven parts, bumper included, not the print plate
part = "assembly"; // [assembly, print-plate, exploded, cutaway, plate, posed, shell, slider, number, address, back, clip, bumper, coupon, shell-teal, shell-white, slider-orange, slider-white, number-white, number-black, number-orange, address-white, address-black, address-orange]
// Assembly pose: the door, 0 = closed ... 1 = clicked open
door_open = 0; // [0:0.05:1]
// Assembly pose: the address card, 0 = in ... 1 = pulled out
card_out = 0;  // [0:0.05:1]
// Assembly pose: the collar clip, 0 = latched ... 1 = slid out
clip_out = 0;  // [0:0.05:1]
// Show a length of collar in the assembly (preview only)
show_collar = false;
// deboss = lettering cut 0.4 mm deep, for a one-colour print; inlay = flush faces, for printing with the colour bodies
text_style = "deboss"; // [deboss, inlay]

/* [Tag body] */
// mm - width of the rigid body (the TPU bumper adds 2 x band_t)
tag_w = 52.0;
// mm - height of the rigid body
tag_h = 33.0;
// mm - outer corner radius
corner_r = 5.0;
// mm - shell side wall
wall = 1.8;
// mm - front skin of the shell (the face the name is set into)
face_t = 1.0;

/* [Collar] */
// mm - width of the collar strap; the two rails on the back sit this far apart
collar_w = 25.0;
// mm - thickness of the collar strap; the clip rides this far behind the tag (plus 0.4)
collar_t = 3.0;

/* [Text] */
// mm - height of the phone digits; also sets how far the door has to travel
digit_h = 2.9;
// mm - no lettering may be auto-shrunk below this cap height (its strokes are then about 0.3 mm and the gaps inside the letters 0.25: one pass of a 0.2 mm nozzle each)
min_cap_h = 1.8;
// mm - depth of every colour inlay / engraving (4 layers at 0.1 mm)
inlay_t = 0.4;

/* [Snap door] */
// mm - arch thickness in the bending direction (two 0.225 mm perimeters on a 0.2 mm nozzle)
arch_t = 0.45;
// number of snap arches (more arches = firmer click, same strain)
arch_n = 4; // [2:1:5]
// mm - spacing of the arches along the travel
arch_pitch = 2.6;
// mm - slider plate thickness (the frame; the moving parts are mover_gap thinner)
plate_t = 2.2;
// mm - clearance between the moving parts and the back of the front skin
mover_gap = 0.4;
// mm - how far the door's grip pad stands proud of the front face
boss_proud = 0.4;

/* [Fit & tolerances] */
// mm - drop-in clearance per side between the shell and the two plates it holds
fit_xy = 0.2;
// mm - extra squeeze per side where the slider frame bears on the shell beside the arches, -0.15 to +0.15; 0 = line to line (TUNE on the coupon: +0.05 if the door parks below the gauge notches, -0.05 if it parks above them)
pad_squeeze = 0.0;
// mm - print-in-place gap along the travel between parts that must come off the bed separate
pip_gap = 0.45;
// mm - sliding clearance per side of the door in its frame
slide_gap = 0.35;
// mm - sliding clearance per side of the address card between its rails (TUNE on the coupon)
card_gap = 0.25;
// mm - how far each detent bump of the address card drops into its notch (TUNE on the coupon)
det_e = 0.3;
// mm - clearance per flank of the back plate in its dovetail
dt_fit = 0.15;
// mm - clearance per flank of the collar clip in the rail grooves (TUNE on the coupon)
clip_fit = 0.2;
// mm - spare depth in the stack so the back plate always slides home
z_fit = 0.2;
// mm - first-layer relief: bed-face edges of every fitted part step in by this (0 = off)
foot = 0.2;
// text - a short mark engraved on every piece of the coupon beside the fit values it was printed with: change it for each coupon you print (1, 2, 3 ...) so two printed with the same values can still be told apart. Up to 3 letters or digits always fits with the fit values in 0.05 mm steps; a label too wide to engrave at min_cap_h is refused
coupon_mark = "1";

/* [Stack] */
// mm - number card thickness
card_t = 1.0;
// mm - depth of the address pocket (rails on the back of the number card)
rail_h = 1.2;
// mm - address card thickness
drawer_t = 1.0;
// mm - back plate thickness
back_t = 1.6;

/* [Bumper] */
// mm - TPU band thickness around the body
band_t = 1.6;
// mm - how much of the body's depth the band covers, from the front
band_d = 3.8;
// mm - width of the band's lip over the front face
lip_w = 1.0;
// mm - thickness of that lip (stands prouder than the door pad, so the pad cannot be rubbed open)
lip_t = 1.0;
// band inner size as a fraction of the body, so it goes on stretched
band_stretch = 0.98;

/* [Quality] */
// Iterating: $fa 8 / $fs 0.4. Production: $fa 4 / $fs 0.2.
$fa = 4;
$fs = 0.2;

/* [Hidden] */
anim = "none";             // assembly animation driven by $t: none | door | card | tour | clip
c_body = "#18A5A5";        // preview colours: shell and back plate
c_ink = "#F5F4EF";         //   cards and light lettering
c_act = "#FF7A1A";         //   the two things that move
c_dark = "#16171A";        //   digits and address
c_tpu = "#3B3F45";         //   TPU bumper
petg_E = 2000;             // MPa - PETG modulus, used for the force predictions only
arch_twist = 1.25;         // free, the stem would tip about 1.4 deg mid-snap, raising the arches' peak strain this much (finite elements, NOTES.md); the door bar's ends stop it near 1 deg, so this errs high
door_hold_min = 0.35;      // N - at the loose end of the pad fit the open door must still take this much push to close
door_strain_max = 0.026;   // peak bending strain of the arches mid-snap (twist included) at the tight end of the pad fit ...
door_rest_max = 0.020;     // ... and parked open: printed PETG yields at 3.1 to 5.9 % (NOTES.md)
pad_tol = 0.05;            // mm - the pad fit must work with the pads printed this far off, each way, per side
glyph_fn = 10;             // curve subdivisions per glyph segment
ink_close = 0.1;           // lettering: slivers between strokes narrower than 2 x this are filled in
eps = 0.01;
layer_h = 0.1;             // layer height the depths are quantised to
zone_m = 0.4;              // margin above the digits in the band the open door uncovers ...
sill_m = 0.7;              // ... and below them. The digits lie 3.2 mm down a well, so from below the window's edge hides their feet: each 0.1 mm here buys about 2 degrees of viewing angle
see_m = 0.2;               // the door counts as open once its edge is this far past the digits
open_band = 1.6;           // the door may park anywhere from "digits clear" to this much further (pad-fit tolerance)
door_lap = 0.5;            // the door bar overlaps what it covers by this
win_lap = 1.6;             // ... and the window's sides by this
hide_m = 0.4;              // the lowest arch stays this far above the window
stem_w = 2.4;              // stem carrying the push straight into the arches
frame_w = 1.0;             // slider frame wall
root_r = 0.4;              // arch root fillet (>= 0.5 * arch_t)
arch_ov = 0.3;             // arch ends buried in the frame
arch_ns = 72;              // arch samples (even)
arch_bias = 0;             // third-mode term in the printed arch shape; + pulls the quarter points toward the chord. Leave it at 0: the stem already makes every arch snap the same way (NOTES.md, decision 7)
boss_gap = 0.5;            // grip pad to window edge, along the travel (0.2 more at the sides)
ridge_h = 0.4;             // grip ridges on the pad
win_r = 1.0;               // window corner radius
rail_w = 1.2;              // address rails
rail_top = 1.0;            // top rail
stop_h = 2.2;              // stop blocks at the rail feet
stop_ov = 1.7;             // how much narrower the card body is than its head, per side
shoulder_h = 3.0;          // solid shoulder under each detent finger (it is the pull-out stop: 3 mm2 in shear per side)
finger_t = 1.0;            // detent finger thickness
finger_l = 6.0;            // detent finger length, root to bump
slit_w = 0.9;              // slit behind the finger
det_out = 50;              // deg - bump flank that resists pulling the card out
det_in = 40;               // deg - bump flank ridden when pushing the card home
tab_w = 26;                // pull tab width
tab_len = 8.2;             // pull tab length below the body
dt_ov = 0.6;               // dovetail undercut of the back plate (45 deg)
dt_land = 0.3;             // the dovetail lip ends in a flat this tall instead of a knife edge
pawl_t = 1.2;              // latch pawl beam thickness
pawl_l = 11;               // latch pawl beam length
pawl_e = 0.8;              // latch tooth engagement
pawl_slot = 1.1;           // slot behind the pawl (>= pawl_e + 0.3)
pawl_gap = 0.6;            // gap under the pawl tip
pawl_y = 9.0;              // latch face height
latch_play = 0.15;         // free play of the latch along the slide
ear_wall = 0.8;            // least shell wall left behind the dovetail lip where it ends, at the bottom corners
clip_t = 1.8;              // collar clip thickness
lip_e = 0.8;               // depth of the V groove in each rail (45-degree flanks, so it prints unsupported)
lip_land = 0.5;            // rail left above the groove
tun_fit = 0.4;             // the collar tunnel is this much deeper than collar_t
rail_edge = 0.3;           // the rails stand this far in from the back plate's edge
stop_w = 2.5;              // the grooves end this far short of the rails' far end
abut_w = 2.4;              // rail left between a latch pocket and the rail's entry end
clip_play = 0.15;          // free play of the latched clip along the slide, each way: out to its hooks, in to its pinch ears
cfin_l = 13;               // clip latch finger: length, root to hook
cfin_w = 1.6;              //   width
cfin_slit = 1.8;           //   slit behind it: room for the finger's tip, which swings further than its hook
cfin_clear = 0.4;          //   the finger's edge runs this far inside the rail's face
hook_e = 0.7;              // latch hook engagement in its pocket
hook_l = 2.0;              // latch hook length
ear_l = 3.0;               // pinch ear length, past the rail ends
ear_h = 1.9;               // pinch ear height, out from the finger's edge
c_collar = "#2B2E33";      // preview colour of the collar
rib_h = 0.5;               // bumper retention rib / groove
rib_d = 2.3;               // depth of the rib centre from the front
zx = 0.005;                // nominal fit checks pull touching faces this far apart, part by part

// fit-check switches (dynamic): $nom 0 = as printed, 1 = nominal (no crush
// ribs, anchor pads 0.02 short of line to line, parts zx apart in depth),
// 2 = anchor pads 0.03 past line to line
$nom = 0;
$kjam = 0;                 // door stem lengthened by this (jam control)
$noteeth = false;          // back plate without latch teeth (slide check)
$nohook = false;           // collar clip without latch hooks = fingers pinched (slide check)

// ---------------------------------------------------------------------------
// Derived dimensions
// ---------------------------------------------------------------------------
// shell cavity
cav_hw = tag_w / 2 - wall;
cav_y0 = wall;
cav_y1 = tag_h - wall;
cav_r = max(corner_r - wall, 0.6);
// outline of the two drop-in plates (slider, number card)
ins_hw = cav_hw - fit_xy;
ins_y0 = cav_y0 + fit_xy;
ins_y1 = cav_y1 - fit_xy;
ins_r = max(cav_r - fit_xy, 0.5);
// depths
d_plate0 = face_t;
d_mover0 = face_t + mover_gap;
d_card0 = face_t + plate_t;
d_rail0 = d_card0 + card_t;
d_rail1 = d_rail0 + rail_h;
d_back0 = d_rail1 + z_fit;
d_back1 = d_back0 + back_t;
d_dt1 = d_back1 - dt_land;                   // the dovetail lip ends here (narrow), short of the rim
d_dt0 = d_dt1 - dt_ov;                       // ... and starts here (wide)
d_draw0 = d_rail0 + (rail_h - drawer_t) / 2;
// slider mechanism. s is the door's opening: 0 as printed (closed, arches
// stress-free); the digits are clear from s_see; the arches park the door at
// rest_open; the stem meets the frame at s_max. Nothing stops the door between
// s_see and s_max on purpose: an arch held against a stop short of its own
// second rest stays in its double-bowed shape, at about 1.4x the strain.
in_hw = ins_hw - frame_w;
in_y0 = ins_y0 + frame_w;
in_y1 = ins_y1 - frame_w;
in_r = max(ins_r - frame_w, 0.4);
yd0 = in_y0 + pip_gap;                       // door bar bottom, closed (its down-stop is pip_gap lower)
yw0 = yd0 + door_lap;                        // window bottom
zone_h = sill_m + digit_h + zone_m;          // band the open door uncovers
door_h = zone_h + 2 * door_lap + 0.3;        // door bar
yb0 = yw0 + boss_gap;                        // grip pad, closed
yb1 = yd0 + door_h - door_lap;
s_see = door_lap + sill_m + digit_h + see_m; // opening that fully uncovers the digits
s_max = s_see + open_band;                   // hard stop
rest_open = sqrt((s_see * s_see + s_max * s_max) / 2);   // where the arches are designed to park the door
yw1 = yb1 + s_max + 0.3;                     // window top
yh0 = yd0 + s_max;                           // hint band: below it the door bar never reaches ...
yh1 = yd0 + door_h + s_see;                  // ... and from s_see up the door bar covers it
arch_span = 2 * in_hw;
stem_c = stem_w + 0.35;                      // rigid width at the middle of each arch: the stem plus what its root fillets stiffen
arch_rise = arch_rise_for(rest_open);        // drawn so that, line to line, the arches park the door at rest_open
yc1 = max(yw1 + hide_m + arch_rise + arch_t / 2,
          yd0 + door_h + s_max + pip_gap + arch_t / 2);   // lowest arch clamp line
yc_top = yc1 + (arch_n - 1) * arch_pitch;    // highest arch clamp line
y_stub = in_y1 - s_max;                      // top of the stem, closed
yk_hw = in_hw - slide_gap;                   // door bar half width
win_hw = yk_hw - win_lap;                    // window half width
boss_hw = win_hw - boss_gap - 0.2;
pad_h = fit_xy + pad_squeeze;
// number card rails and the address card
rail_x = ins_hw - rail_w;                    // rail inner face
pocket_r = max(ins_r - rail_w, 0.4);
head_hw = rail_x - card_gap;
body_hw = head_hw - stop_ov;
stop_x = body_hw + 0.3;                      // stop block inner face
stop_y = ins_y0 + stop_h;                    // stop block top
mouth_hw = stop_x;
card_top = ins_y1 - rail_top - card_gap;     // address card top edge, closed
bump_y = ins_y1 - rail_top - pocket_r - 0.9; // detent bump centre, closed (on the straight rail)
finger_y0 = bump_y - finger_l;               // finger root
head_y0 = finger_y0 - shoulder_h;            // shoulder line, closed
pull = head_y0 - stop_y;                     // address card travel
det_d = det_e + 0.05;                        // notch depth
// back plate
bp_w = cav_hw + dt_ov - dt_fit;              // half width at the inner (wide) face
bp_topw = cav_y1 + dt_ov - dt_fit;           // top edge at the inner face
bp_rw = cav_r + dt_ov - dt_fit;
bp_topn = bp_topw - dt_ov;                   // top edge at the outer face
// below ear_y the plate spans the whole outline. The dovetail lips run down the side walls as far
// as the corner arcs leave ear_wall of shell behind them, so the plate is held close to its bottom rail.
ear_dx = cav_hw + dt_ov + ear_wall - (tag_w / 2 - corner_r);
ear_y = ear_dx < corner_r - 0.2 ? ceil((corner_r - sqrt(corner_r * corner_r - ear_dx * ear_dx)) * 20) / 20 : corner_r + 0.4;
pawl_root = pawl_y + pawl_l;
tooth_len = 0.9 + pawl_e / tan(30);
// collar mount: two rails on the back plate, the collar between them, the clip behind it
rail_gap = collar_w + 0.6;                   // tunnel width
rail_y0 = 0.4;                               // bottom rail starts here
rail_y1 = bp_topn - rail_edge;               // top rail ends here
rail_wy = min(3.0, (rail_y1 - rail_y0 - rail_gap) / 2);
collar_yc = (rail_y0 + rail_y1) / 2;         // the mount is mirrored about this line
y_rb = collar_yc - rail_gap / 2;             // bottom rail's inner face
tun_h = collar_t + tun_fit;                  // tunnel depth: back plate to clip
rail_p = tun_h + clip_t + lip_land;          // rail height behind the back plate
base_h = tun_h - 0.5;                        // past the entry end the rails carry on at this height, under the pinch ears
d_tun = d_back1 + tun_h;                     // the clip's collar-side face
d_clip1 = d_tun + clip_t;                    // ... and its neck-side face (the bed face)
rail_far = bp_w - dt_ov - rail_edge - 0.25;   // rails: half length, 0.25 mm inside the land they stand on
rail_near = rail_far - 2.5;                  // ... and where their grooved part ends, at the entry (+x) end
groove_x0 = -(rail_far - stop_w);            // closed end of the grooves
clip_x0 = groove_x0 + clip_play;             // clip leading end, latched (its lead-in keeps it off the groove's end: the ears are the stop)
pocket_x1 = rail_near - abut_w;              // latch pocket: the wall the hook locks against
hook_x1 = pocket_x1 - clip_play;             // hook lock face, latched
hook_x0 = hook_x1 - hook_l;
hook_ramp = 35;                              // deg - the hook's lead-in ramp, from the slide direction
pocket_x0 = hook_x0 - hook_e / tan(hook_ramp) - clip_play - 0.3;
fing_x0 = (hook_x0 + hook_x1) / 2 - cfin_l;  // finger root (closed end of the slit)
nose_x1 = fing_x0 - 1.5;                     // the V-nosed edges end here, short of the finger roots
ear_x0 = rail_near + clip_play;              // pinch ears: pushed in, they stop the clip against the rail ends
clip_x1 = ear_x0 + ear_l;                    // clip trailing end
clip_travel = rail_near - clip_x0 + 3;       // slide that takes the clip right out
y_nose = y_rb - (lip_e - clip_fit);          // bottom edge of the clip (nose tip)
y_fin = y_rb + cfin_clear;                   // bottom finger's outer edge
// the clip's latch finger is a cantilever from the closed end of its slit, pressed in at its ear. The hook's
// lock face has to move hook_e + 0.2 to come clear; the finger's tip is further out and swings further.
cfin_I = clip_t * pow(cfin_w, 3) / 12;
cfin_a = ear_x0 + ear_l / 2 - fing_x0;       // root to the middle of the ear, where it is pinched
cfin_b = hook_x1 - fing_x0;                  // root to the hook's lock face
cfin_L = clip_x1 - fing_x0;                  // root to the tip
cfin_go = hook_e + 0.2;                      // travel of the lock face that frees the hook
cfin_F = 6 * petg_E * cfin_I * cfin_go / (cfin_b * cfin_b * (3 * cfin_a - cfin_b));                        // N on each ear to release
cfin_tip = cfin_go * cfin_a * cfin_a * (3 * cfin_L - cfin_a) / (cfin_b * cfin_b * (3 * cfin_a - cfin_b));  // mm the tip swings meanwhile
cfin_strain = cfin_F * cfin_a * cfin_w / (2 * petg_E * cfin_I);

// ---------------------------------------------------------------------------
// Snap-arch model. Each arch is a cosine curve, printed stress-free with the
// door closed, clamped in the frame at both ends and tied to the stem along its
// middle c = stem_c. Point-pushed, such an arch follows Qiu, Lang & Slocum
// (2004, "A curved-beam bistable mechanism"): rise h, thickness t, span l,
// Q = h/t, K = pi^4*E*I/l^3, and a pad error e per side (+ = the frame is
// squeezed: its chord is shorter than drawn) acts like a rise h' with
//   hp^2 = (h'/h)^2 = 1 + 8*l*e/(pi^2*h^2),   rho = sqrt(hp^2 - kappa/Q^2)
// and the door then opens against  f = n*K*h*(6*rho + 2),  closes against
// n*K*h*(6*rho - 2) and parks at d = h*(1 + (hp + rho)/2), kappa = 16/3.
//
// The stem changes all of that by a few per cent, so the numbers here are
// those forms fitted to a finite-element model of the arch as drawn (arch_fe.py:
// a co-rotational beam model of half an arch, stem and fillets included; 275
// runs over Q 3.5 to 7.3, c/l 0.03 to 0.08 and hp 0.61 to 1.28, worst errors
// 1.9 % on the push to open, 0.11 n*K*h on the push to close, 0.05 h on where
// it parks and 5 % on strain). The guards keep the design inside that range.
//
// The pad fit is what the printer decides. It sets how firmly the door snaps
// and holds, where it parks, and the strain, so the arches are drawn for the
// line-to-line fit and the model then finds the band of pad errors pad_lo ..
// pad_hi over which the door still holds open firmly (door_hold_min), parks
// with the digits clear and short of its stop, and keeps its strain down
// (door_strain_max, door_rest_max). The guards ask for pad_tol each way, compared
// to 1e-6, not to eps: eps is a geometric overlap (0.01 mm), a fifth of pad_tol.
//
// The stem ties the arch centres together, but it is not held square: mid-
// snap it would tip about 1.4 degrees (2 at the tight end), and the door bar's
// corners stop it near 1; the free tip raises the peak strain by arch_twist. The strain peaks at the
// arches' roots in the frame; where they meet the stem it is about 55 % of that.
// ---------------------------------------------------------------------------
function arch_x() = stem_c / arch_span;
function arch_hp(e, h) = sqrt(max(1 + 8 * arch_span * e / (PI * PI * h * h), 1e-12));
function arch_rho(e, h) = sqrt(max(pow(arch_hp(e, h), 2) - 4.42829 * pow(arch_t / h, 2), 0));
function arch_park(e, h) = let (r = arch_rho(e, h)) h * (1 + (arch_hp(e, h) + r) / 2 + arch_x() * (-3.03671 + 1.31256 * r) - 0.0015);
// the rise that parks a line-to-line door at d (a fixed point of arch_park; converges in under 20 steps)
function arch_rise_for(d, h = 0, i = 0) = i >= 40 ? h : let (g = i == 0 ? d / 1.86 : h) arch_rise_for(d, g * d / arch_park(0, g), i + 1);
function arch_K() = pow(PI, 4) * petg_E * (plate_t - mover_gap) * pow(arch_t, 3) / 12 / pow(arch_span, 3);
function arch_A() = 0.90837 + 1.24349 * arch_x();
// the door's behaviour against a pad error e (mm per side)
function door_f_open(e) = arch_n * arch_K() * arch_rise * (arch_A() * 6 * arch_rho(e, arch_rise) + 2 * (0.80118 - 4.39197 * arch_x()));    // N, peak push to open
function door_f_close(e) = arch_n * arch_K() * arch_rise * (arch_A() * 6 * arch_rho(e, arch_rise) - 2 * (1.10994 + 10.33796 * arch_x())); // N, peak push to close = how firmly it holds open
function door_park(e) = arch_park(e, arch_rise);                                                     // mm, where it parks
function door_flip(e) = let (hp = arch_hp(e, arch_rise)) arch_rise * (1 + hp / 3 + arch_x() * (7.45932 - 7.69408 * hp));   // mm, where it takes over
function door_rest(e) = let (u = 1 - arch_hp(e, arch_rise))                                          // mm, where it sits closed (- = on its down-stop)
    arch_rise * (-0.00903 * arch_x() + 0.96833 * u - 0.26938 * arch_x() * u);
function arch_s0() = pow(2 * PI / arch_span, 2) * arch_rise * arch_t / 2;
function door_strain(e) = let (hp = arch_hp(e, arch_rise), C = hp * hp / 4 - 4 / 3 * pow(arch_t / arch_rise, 2))    // peak mid-snap, twist included
    arch_twist * arch_s0() * (1.03464 * (hp / 2 + sqrt(5 * max(C, 0))) + 0.61167 * (1 - hp));
function door_rest_strain(e) = let (hp = arch_hp(e, arch_rise), pk = door_park(e) / arch_rise)       // parked open
    arch_s0() * (0.97695 * pk / 2 + 1.83416 * arch_x() * pk + 0.13871 * (1 - hp));
function arch_C(h) = h * h / 4 - 4 / 3 * arch_t * arch_t;
// the pad error that makes the arches act as if their rise were hp times what was drawn (arch_hp inverted)
function arch_e(hp) = PI * PI * arch_rise * arch_rise * (hp * hp - 1) / (8 * arch_span);
pad_e_lo = arch_e(0.61);   // the model was fitted for hp 0.61 to 1.28: pad errors outside that
pad_e_hi = arch_e(1.28);   // are not searched, and a limit not reached inside it is that end
// the pad error at which f (rising with e) reaches v, searched over pad_e_lo .. pad_e_hi: an end of that range if it never does
function pad_solve(f, v, lo = pad_e_lo, hi = pad_e_hi, i = 0) =
    f(lo) >= v ? lo : f(hi) <= v ? hi : i >= 40 ? (lo + hi) / 2 :
    let (m = (lo + hi) / 2) f(m) >= v ? pad_solve(f, v, lo, m, i + 1) : pad_solve(f, v, m, hi, i + 1);
arch_Q = arch_rise / arch_t;
pad_lo_hold = pad_solve(function (e) door_f_close(e), door_hold_min);
pad_lo_see = pad_solve(function (e) door_park(e), s_see + 0.2);   // (0.2 mm to spare: the shell's walls give a little)
pad_hi_strain = pad_solve(function (e) door_strain(e), door_strain_max);
pad_hi_rest = pad_solve(function (e) door_rest_strain(e), door_rest_max);
pad_hi_stop = pad_solve(function (e) door_park(e), s_max - 0.1);
pad_lo = max(pad_lo_hold, pad_lo_see);       // mm per side: the loosest pad fit the door works with ...
pad_hi = min(pad_hi_strain, pad_hi_rest, pad_hi_stop);   // ... and the tightest
rise_hi = arch_rise * arch_hp(pad_hi, arch_rise);        // the rise the arches act as if they had at the tight end
// how far an arch swings past its line mid-snap at the tight end of the fit: sqrt(2C) is the
// two-mode estimate, which the finite elements exceed by up to 5 % at the coupon's key pins
// (0.45 in_hw from the centre), so 1.06 times it. The arch's highest point near a pin is a
// little higher (6.5 to 6.8 %, 0.3 mm inboard), but the pin is round and rises away from it:
// measured to the pin's surface, a pin at the key_r = 0.3 limit clears the arch by 0.31 mm or
// more in five geometries, against the 0.3 designed
arch_swing = 1.06 * sqrt(2 * max(arch_C(rise_hi), 0));
f_open = door_f_open(0);
f_close = door_f_close(0);
d_flip = door_flip(0);
// detent finger of the address card (cantilever, end load)
fing_I = drawer_t * pow(finger_t, 3) / 12;
fing_F = 3 * petg_E * fing_I * det_e / pow(finger_l, 3);           // N normal force per finger
function det_gain(a, mu = 0.3) = (tan(a) + mu) / (1 - mu * tan(a));
f_card_out = 2 * fing_F * det_gain(det_out);
f_card_in = 2 * fing_F * det_gain(det_in);

// ---------------------------------------------------------------------------
// Guards. The first string of each message is what the product site lists
// under "this design enforces its own limits", so each one stands on its own.
// ---------------------------------------------------------------------------
assert(arch_t > 0.4, "arch_t must be over 0.4 mm: two perimeters of a 0.2 mm nozzle");
assert(arch_Q >= 3.5 && arch_Q <= 7.3,
       str("The snap arches' rise must be 3.5 to 7.3 times arch_t, where the door's spring model was fitted: if it is under, lower arch_t or raise digit_h; if it is over, raise arch_t or lower digit_h", "; got ", arch_Q));
assert(arch_x() >= 0.03 && arch_x() <= 0.08,
       str("The door's stem must be 3 to 8 % of the arch span, where the door's spring model was fitted: change tag_w", "; got ", 100 * arch_x(), " %"));
assert(arch_span / arch_rise >= 10,
       str("The snap arches must stay shallow (span / rise of 10 or more): widen the tag or lower digit_h", "; got ", arch_span / arch_rise));
assert(root_r >= 0.5 * arch_t, "The arch root fillet must be at least half of arch_t");
assert(arch_ns >= 16 && arch_ns % 2 == 0, "arch_ns must be even and 16 or more");
assert(arch_n >= 2 && arch_n == floor(arch_n), "arch_n must be a whole number of 2 or more (a single arch lets the door twist)");
assert(arch_pitch >= arch_t + 2 * pip_gap, "arch_pitch must leave a print-in-place gap between the arches");
assert(yc_top - arch_rise + arch_t / 2 <= y_stub + eps,
       str("The snap door does not fit the tag height: raise tag_h, or lower digit_h, arch_n or arch_pitch", "; short by ",
           yc_top - arch_rise + arch_t / 2 - y_stub, " mm"));
assert(yc_top + arch_swing + arch_t / 2 + pip_gap <= in_y1 + eps,
       "The top snap arch would touch the frame mid-snap: raise tag_h, or lower arch_n or arch_pitch");
assert(yc_top + 1.0 <= ins_y1 - ins_r + eps && yc_top + arch_t / 2 + root_r <= in_y1 - in_r + eps,
       "The top snap arch must root below the frame's corner radius: raise tag_h, or lower arch_n, arch_pitch or corner_r");
assert(win_hw >= 10, "tag_w is too narrow for the door window");
assert(mover_gap >= 2 * layer_h && plate_t - mover_gap >= 1.2, "plate_t must leave 1.2 mm of slider behind a mover_gap of at least two layers");
assert(pad_lo <= -pad_tol + 1e-6,
       str("The snap door must still hold open firmly (door_hold_min, by the rigid-wall model) with its pads printed 0.05 mm loose (and park with the digits clear): raise plate_t or arch_n", "; it works down to ",
           pad_lo, " mm per side"));
assert(pad_hi >= pad_tol - 1e-6,
       str("The snap door's arches must stay under their strain limits with the pads printed 0.05 mm tight (and park short of the stop): widen the tag (tag_w) or lower arch_t", "; it works up to ",
           pad_hi, " mm per side"));
// (after the window's guards: when the window has collapsed, rise_hi is not a tight end, and those name the cause)
assert(arch_C(rise_hi) >= 0, "The snap arches are too thick for their rise to snap through at the tight end of the pad fit: lower arch_t or raise digit_h");
// (pad_solve searches only pad_e_lo .. pad_e_hi, so the window can never reach past the fitted hp range)
assert(door_rest(pad_lo) <= door_lap + sill_m - 0.3,
       str("Shut, the snap door would settle open far enough at the loose end of the pad fit to come within 0.3 mm of baring the digits' feet: raise sill_m or door_lap", "; it settles ",
           door_rest(pad_lo), " mm, the digits show from ", door_lap + sill_m));
assert(abs(pad_squeeze) <= 0.15 + 1e-6 && pad_h > 0, "pad_squeeze must be between -0.15 and +0.15 mm and leave the anchor pads standing (fit_xy + pad_squeeze over 0)");
assert(pull >= 10, str("The address card needs 10 mm of travel: raise tag_h", "; got ", pull, " mm"));
assert(inlay_t <= min(face_t, card_t, drawer_t) - 0.6 + eps, "inlay_t must leave 0.6 mm of material behind the lettering");
assert(lip_t >= boss_proud + ridge_h + 0.2 - eps, "The bumper lip (lip_t) must stand 0.2 mm prouder than the door pad and its ridges");
assert(band_d <= d_rail0 - 0.15, "The bumper band (band_d) must stop short of the address slot");
assert(rail_wy >= 2.2,
       str("tag_h is too short for this collar_w: the tag must be about 8 mm taller than the collar is wide", "; needs tag_h >= ",
           collar_w + 0.6 + 4.4 + rail_y0 + rail_edge + (tag_h - bp_topn), " mm"));
assert(collar_t >= 1 && collar_t <= 6, "collar_t must be between 1 and 6 mm");
assert(clip_fit >= 0.05 && clip_fit <= lip_e - 0.4, "clip_fit must leave at least 0.4 mm of the clip's edges inside the rail grooves");
assert(nose_x1 - clip_x0 >= 12, "tag_w is too narrow for the collar clip: its grooved edges would be under 12 mm long");
assert(cfin_slit >= cfin_tip + 0.1,
       str("The collar clip's latch fingers would meet the clip before their hooks let go: widen cfin_slit", "; it needs ", cfin_tip + 0.1, " mm"));
assert(100 * cfin_strain <= 2.0, "The collar clip's latch fingers would be overstrained: lengthen cfin_l or lower hook_e");
assert(clip_x1 <= tag_w / 2 - 1, "The collar clip's pinch ears must stay inside the tag's outline");
assert(pawl_slot >= pawl_e + 0.3, "pawl_slot must be wide enough for the latch tooth to retract");
assert(d_dt0 - d_back0 >= 0.6 - eps, "The back plate is too thin for its dovetail: raise back_t");
assert(wall - dt_ov >= 1.0 - eps, "The side walls are too thin behind the back plate's dovetail: raise wall");
assert(pawl_y - latch_play - ear_y >= 2.5 && pawl_root + pawl_slot <= cav_y1 - cav_r, "The latch pawls must fit the side walls: raise tag_h or lower corner_r");
assert(slit_w >= card_gap + det_e + 0.2, "slit_w must leave the detent fingers room to flex (card_gap + det_e + 0.2)");
assert(rail_w - det_d >= 0.6 - eps, "det_e must leave 0.6 mm of rail behind the detent notch");
assert(foot >= 0 && foot <= 0.3, "foot (first-layer relief) must be between 0 and 0.3 mm");
assert(door_f_open(pad_hi) <= 4,
       str("The snap door must open under one finger (4 N or less by the model, at the tight end of the pad fit): lower arch_n, arch_t or plate_t", "; got ", door_f_open(pad_hi), " N"));
assert(door_f_open(pad_lo) >= 1,
       str("The snap door would be too soft to click shut (under 1 N to open by the model, at the loose end of the pad fit): raise arch_n or arch_t", "; got ", door_f_open(pad_lo), " N"));
assert(f_card_out <= 5,
       str("The address card must pull out between two fingers (5 N or less by the model): lower det_e", "; got ", f_card_out, " N"));
assert(f_card_out >= 1,
       str("The address card must click into its notches (1 N or more to pull out by the model, the door's own floor): raise det_e", "; got ", f_card_out, " N"));
assert(100 * 1.5 * finger_t * det_e / pow(finger_l, 2) <= 2.0,
       "The address card's detent fingers would be overstrained: lengthen finger_l or lower det_e");

echo(str("[privacy-dog-tag] door: ", arch_n, " arches, span ", arch_span, ", rise ", arch_rise, ", t ", arch_t, ", depth ", plate_t - mover_gap,
         ", stem ", stem_c, ", pitch ", arch_pitch, ", E ", petg_E, " (rise/t ", arch_Q, "). Push to open ", f_open, " N; takes over at ", d_flip, " mm; parks at ",
         door_park(0), " mm (digits clear from ", s_see, ", hard stop at ", s_max, "); push to close ", f_close, " N"));
echo(str("[privacy-dog-tag] pad fit: works from ", pad_lo, " to ", pad_hi, " mm per side (limits: hold-open ", door_hold_min,
         " N, strain ", 100 * door_strain_max, " % mid-snap / ", 100 * door_rest_max, " % parked; loose end set by ",
         pad_lo <= pad_e_lo ? "the end of the model's fitted range" : pad_lo_hold >= pad_lo_see ? "the hold-open force" : "where it parks", ", tight end by ",
         pad_hi >= pad_e_hi ? "the end of the model's fitted range" : pad_hi == pad_hi_strain ? "the mid-snap strain" : pad_hi == pad_hi_rest ? "the parked strain" : "the stop",
         "). Loose end: open ", door_f_open(pad_lo), " N, close ", door_f_close(pad_lo), " N, parks at ", door_park(pad_lo),
         "; shut, it settles ", door_rest(pad_lo), " mm from where it was printed. Tight end: open ", door_f_open(pad_hi), " N, close ", door_f_close(pad_hi),
         " N, parks at ", door_park(pad_hi), "; shut, it settles ", door_rest(pad_hi), " mm (its down-stop is at ", -pip_gap, "). Shut, the window shows from ",
         door_lap, " open and the digits from ", door_lap + sill_m, ". Forces are for rigid walls: the shell's walls give a little, which takes about 0.1 N off the hold-open force"));
echo(str("[privacy-dog-tag] pad_squeeze ", pad_squeeze, ": printed exactly, the door opens at ", door_f_open(pad_squeeze), " N, closes at ",
         door_f_close(pad_squeeze), " N, parks at ", door_park(pad_squeeze), " mm, strain ", 100 * door_strain(pad_squeeze),
         " %; it tolerates the printer making the pads ", pad_lo - pad_squeeze, " to ", pad_hi - pad_squeeze, " mm per side off",
         pad_squeeze < pad_e_lo || pad_squeeze > pad_e_hi
             ? str(". That is past the range the door's model was fitted to (", pad_e_lo, " to ", pad_e_hi,
                   "), so the numbers above are extrapolated, and printed exactly the door would not work (its pad fit is ", pad_lo, " to ", pad_hi,
                   "): use it only for a printer the coupon shows makes the pads that far off the other way")
             : pad_squeeze < pad_lo || pad_squeeze > pad_hi
             ? str(". Printed exactly, a door with that squeeze would not work (its pad fit is ", pad_lo, " to ", pad_hi,
                   "): it is right only for a printer that makes the pads that far off the other way, as the coupon shows")
             : ""));
echo(str("[privacy-dog-tag] arch bending strain: ", 100 * door_strain(0), " % peak mid-snap, ", 100 * door_rest_strain(0),
         " % parked open, 0 closed; at the tight end of the pad fit ", 100 * door_strain(pad_hi), " % / ", 100 * door_rest_strain(pad_hi),
         " % (twist factor ", arch_twist, ")"));
echo(str("[privacy-dog-tag] address card: travel ", pull, " mm; pull out ", f_card_out, " N, push home ", f_card_in,
         " N; finger strain ", 100 * 1.5 * finger_t * det_e / pow(finger_l, 2), " %"));
echo(str("[privacy-dog-tag] body ", tag_w, " x ", tag_h, " x ", d_back1, " mm (", d_back1 + rail_p, " at the rails); ",
         tag_w + 2 * band_t, " x ", tag_h + 2 * band_t, " mm with bumper"));
echo(str("[privacy-dog-tag] collar mount: tunnel ", rail_gap, " x ", tun_h, " mm; rails ", rail_wy, " mm wide (", rail_wy - lip_e,
         " behind the grooves); clip ", clip_x1 - clip_x0, " x ", 2 * (collar_yc - y_nose), " x ", clip_t, " mm, ", nose_x1 - clip_x0,
         " mm of each edge in a groove; latch fingers ", cfin_F, " N on each ear to release, ", 100 * cfin_strain,
         " % strain while pinched, 0 latched; the finger tips swing ", cfin_tip, " mm in a ", cfin_slit, " mm slit"));

// ---------------------------------------------------------------------------
// Text fitting. Lettering is DejaVu Sans (regular) with every stroke edge
// moved out by a fraction of the text size: the regular cut is the one font
// present everywhere this file is rendered (desktop, CI, and the product
// site's in-browser configurator, which ships no bold), so the thickening is
// done here instead of by asking for a bold face that may silently be
// substituted.
//
// How far it is thickened depends on the size. Bold reads best, but whatever
// is added to a stroke comes out of the gaps inside the letter (the mouth of
// a 5, the counter of a 4), and a gap that closes is a letter that cannot be
// read. Lettering of 5 mm and up gets the full bold. Smaller lettering is
// thickened only as far as leaves those gaps gap_min wide, and a label too
// small for stroke_min strokes AND gap_min gaps splits the shortfall between
// the two. The letter spacing opens up to match.
//
// OpenSCAD 2021.01 has no textmetrics(), so widths come from a measured
// advance table. The sum of advances is an upper bound on the ink width, and
// every label is also clipped to its box, so a substituted font can change
// how the lettering looks but never where it is allowed to cut.
// ---------------------------------------------------------------------------
FONT = "DejaVu Sans:style=Book";
embolden_max = 0.06;   // x size, per stroke edge - the full bold: 0.137 stems become 0.257 (the bold cut's are 0.261)
stroke_min = 0.45;     // mm - strokes are thickened to two passes of a 0.2 mm nozzle ...
gap_min = 0.4;         // mm - ... where that leaves the gaps inside the letters this wide
STEM0 = 0.137;         // x size - stem of the regular cut
GAP0 = 0.2;            // x size - narrowest gap inside its digits and capitals (measured)
PAIR0 = 0.09;          // x size - ink-to-ink distance of a close pair of neighbours at normal spacing (measured: a quarter of all capital and digit pairs sit closer)
ADV0 = 0.85;           // x size - a typical advance
_ADV_CH = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -.,/#&'()+:abcdefghijklmnopqrstuvwxyz";
_ADV_W = [0.9278, 0.9305, 0.947, 1.0444, 0.857, 0.7802, 1.051, 1.0199, 0.4, 0.4, 0.8894, 0.7557, 1.1702,
          1.0146, 1.0676, 0.8179, 1.0676, 0.9424, 0.861, 0.8285, 0.9928, 0.9278, 1.3411, 0.9292, 0.8285, 0.9292,
          0.8629, 0.8629, 0.8629, 0.8629, 0.8629, 0.8629, 0.8629, 0.8629, 0.8629, 0.8629,
          0.4311, 0.4894, 0.4073, 0.4311, 0.457, 1.1365, 1.0577, 0.3729, 0.5292, 0.5292, 1.1365, 0.457,
          0.8312, 0.861, 0.7457, 0.861, 0.8345, 0.4775, 0.861, 0.8596, 0.3768, 0.3768, 0.7855, 0.3768, 1.3212,
          0.8596, 0.8298, 0.861, 0.861, 0.5576, 0.7067, 0.5318, 0.8596, 0.8027, 1.1093, 0.8027, 0.8027, 0.7119];
_TALL_CH = "bdfhijklt()";
_DESC_CH = "gjpqyJQ,;()/";
function _adv(c) = let (i = search(c, _ADV_CH)[0]) is_num(i) ? _ADV_W[i] : 1.5;
function _sum(v, i = 0) = i >= len(v) ? 0 : v[i] + _sum(v, i + 1);
function _has(s, set) = len(s) > 0 && len([for (i = [0 : len(s) - 1]) if (is_num(search(s[i], set)[0])) 1]) > 0;
// fraction of the size that each stroke edge of lettering this size moves out by
function embolden_for(size) =
    let (e_gap = (GAP0 * size - gap_min) / 2,          // mm - the most that leaves gap_min inside the letters
         e_str = (stroke_min - STEM0 * size) / 2)      // mm - the least that makes the strokes stroke_min wide
    max(0, min(e_str > e_gap ? (e_str + e_gap) / 2 : e_gap, embolden_max * size)) / size;
// letter spacing that keeps close neighbours gap_min apart once thickened by f
// (never tighter than the bold cut's own spacing, never looser than 1.25)
function tracking_for(size, f) = min(1.25, max(1 + 0.13 * f / embolden_max, 1 + (gap_min / size + 2 * f - PAIR0) / ADV0));
// metrics per unit size of lettering thickened by f
function cap_h(f) = 1.0125 + 2 * f;                                   // cap height
function ink_top(s, f) = (_has(s, _TALL_CH) ? 1.056 : 1.031) + f;     // digits and round capitals overshoot the cap line; ascenders and brackets more
function ink_bot(s, f) = (_has(s, _DESC_CH) ? 0.29 : 0.02) + f;       // round glyphs dip under the baseline; descenders far
function text_w1(s, f, tr) = len(s) == 0 ? 0 : tr * _sum([for (i = [0 : len(s) - 1]) _adv(s[i])]) + 2 * f;   // ink width (upper bound)
// text() size that fits s into w x h with caps at most cap_max tall, given its weight and spacing
function fit_size(s, w, h, cap_max, f, tr) =
    min(cap_max / cap_h(f), h / (ink_top(s, f) + ink_bot(s, f)), w / max(text_w1(s, f, tr), 0.01));
// [size, f, spacing] of s fitted into w x h. The weight and spacing depend on the size and the size on
// them, so it is iterated (it settles within three or four rounds); the size returned is the exact fit
// for the weight and spacing returned with it.
function fit(s, w, h, cap_max, size = undef, i = 0) =
    let (sz = is_undef(size) ? fit_size(s, w, h, cap_max, embolden_max, 1.13) : size,
         f = embolden_for(sz), tr = tracking_for(sz, f), nsz = fit_size(s, w, h, cap_max, f, tr))
    i >= 8 ? [nsz, f, tr] : fit(s, w, h, cap_max, nsz, i + 1);

// [size, f, spacing] a label gets in its box; an empty one is sized as if a word were there (for the arrows beside it)
function fit_or_x(s, w, h, cap_max) = len(s) > 0 ? fit(s, w, h, cap_max) : fit("X", 100, h, cap_max);
// ... and the cap height that comes to
function fit_cap(s, w, h, cap_max) = let (fz = fit_or_x(s, w, h, cap_max)) fz[0] * cap_h(fz[1]);
// the one place a label is refused for coming out too small to print
module cap_check(cap, what, s)
    assert(cap >= min_cap_h - eps,
           str(what == "coupon label"
                   ? "A coupon label would be auto-shrunk below min_cap_h: keep coupon_mark to 3 letters or digits and the fit values to two decimals (0.05 mm steps)"
                   : "Lettering may not be auto-shrunk below min_cap_h: shorten the text or make the tag bigger",
               " (", what, " \"", s, "\" would be ", cap, " mm tall)"));

// s centred on x = cx inside [y0, y1], at most w wide. check = false where the caller has
// already checked the label in its real box (labels that are set as a group, at one size).
module fit_text(s, cx, w, y0, y1, cap_max, what = "text", check = true) {
    if (len(s) > 0) {
        fz = fit(s, w, y1 - y0, cap_max);
        size = fz[0]; f = fz[1]; tr = fz[2];
        if (check) cap_check(size * cap_h(f), what, s);
        yb = (y0 + y1) / 2 - (ink_top(s, f) - ink_bot(s, f)) * size / 2;
        // text() centres on the advances, and the opened-up spacing leaves a little extra after the last glyph
        xs = (tr - 1) * _adv(s[len(s) - 1]) * size / 2;
        intersection() {
            // thickened, then closed by ink_close: a sliver of body between two strokes that
            // tapers to nothing cannot be printed, so it is not drawn
            translate([cx + xs, yb]) offset(r = -ink_close, $fn = 8) offset(r = f * size + ink_close, $fn = 8)
                text(s, size = size, font = FONT, halign = "center", valign = "baseline", spacing = tr, $fn = glyph_fn);
            translate([cx - w / 2, y0]) square([w, y1 - y0]);
        }
    }
}

// ---------------------------------------------------------------------------
// Small helpers
// ---------------------------------------------------------------------------
// HOW THE SOLIDS ARE BUILT. Every part is a few convex bodies and prisms,
// unioned or cut so that no two pieces ever share a face: a chamfer or a
// dovetail is one hull() with the wall it belongs to, a cutter always runs on
// past the surface it cuts, and an added piece is sunk into its neighbour.
// Shared faces are where the two geometry kernels this file has to render
// under (CGAL, and Manifold on CI and the product site) disagree: the same
// source exported clean from one and with zero-area faces from the other.
//
// Depths are snapped to 1/1024 mm, which makes every slab face an exact binary
// fraction: two features meant to lie in one plane then do, exactly.
function qd(d) = round(d * 1024) / 1024;
// children() extruded to occupy depths d0..d1 behind the front face
module slab(d0, d1) translate([0, 0, -qd(d1)]) linear_extrude(qd(d1) - qd(d0)) children();
// slab() whose first two layers at the bed end step in by foot and foot/2, so
// first-layer squish cannot close a fit. bed = +1: the bed face is d1 (printed
// back down); bed = -1: the bed face is d0 (printed face down).
module slab_foot(d0, d1, bed) {
    if (foot <= 0) slab(d0, d1) children();
    else if (bed > 0) {
        slab(d0, d1 - 2 * layer_h + eps) children();
        slab(d1 - 2 * layer_h, d1 - layer_h + eps) offset(delta = -foot / 2) children();
        slab(d1 - layer_h, d1) offset(delta = -foot) children();
    } else {
        slab(d0, d0 + layer_h) offset(delta = -foot) children();
        slab(d0 + layer_h - eps, d0 + 2 * layer_h) offset(delta = -foot / 2) children();
        slab(d0 + 2 * layer_h - eps, d1) children();
    }
}
// A circle divided into a multiple of four segments: it then has a vertex on each
// of its four extreme points, so a rounded rectangle measures exactly what it
// says, the same on the left as on the right, and a slot's round end meets the
// slot's straight sides exactly.
function arc_fn(r) = 4 * ceil(($fn > 0 ? max($fn, 3) : max(min(360 / $fa, r * 2 * PI / $fs), 5)) / 4);
module disc(r) circle(r, $fn = arc_fn(r));
// rounded rectangle, centred in x. alt = true divides the corner arcs
// differently: a cone or cutter built on it then CROSSES the facets of a wall
// built on the plain one, instead of running exactly along their edges.
module rrect(hw, y0, y1, r, alt = false) {
    rr = min(r, hw - eps, (y1 - y0) / 2 - eps);
    hull() for (sx = [-1, 1], yy = [y0 + rr, y1 - rr]) translate([sx * (hw - rr), yy])
        if (alt) rotate(1.3) circle(rr, $fn = 76); else disc(rr);
}
// rounded on top only (square bottom corners)
module rrect_top(hw, y0, y1, r) {
    rr = min(r, hw - eps, (y1 - y0) - eps);
    hull() {
        for (sx = [-1, 1]) translate([sx * (hw - rr), y1 - rr]) disc(rr);
        translate([-hw, y0]) square([2 * hw, eps]);
    }
}
module outline_2d() rrect(tag_w / 2, 0, tag_h, corner_r);
module outline_alt_2d() rrect(tag_w / 2, 0, tag_h, corner_r, alt = true);
module cavity_2d() rrect(cav_hw, cav_y0, cav_y1, cav_r);
module insert_2d() rrect(ins_hw, ins_y0, ins_y1, ins_r);
module window_2d() rrect(win_hw, yw0, yw1, win_r);
module mirror_x() { children(); mirror([1, 0, 0]) children(); }
module with_nom(v) { $nom = v; children(); }
module pair() intersection() { children(0); children(1); }

// ---------------------------------------------------------------------------
// SHELL — front skin + four walls, printed face down. Everything else loads
// into it from the back; the back plate slides up into a three-sided dovetail
// and two pawls drop into the notches in the side walls.
// ---------------------------------------------------------------------------
module name_2d()
    fit_text(pet_name, 0, tag_w - 2 * (lip_w + 2.6), yw1 + 1.6, tag_h - lip_w - 1.9, 9.5, "pet_name");

module pocket_w_2d() rrect(cav_hw + dt_ov, -5, cav_y1 + dt_ov, cav_r + dt_ov, alt = true);

module shell_solid() {
    difference() {
        // skin and walls: one convex body, with a 0.3 mm edge break on the bed face
        hull() { slab(0, eps) offset(delta = -0.3) outline_2d(); slab(0.3, d_back1) outline_2d(); }
        // the cavity, as far back as the back plate's pocket (which is wider all round)
        slab(face_t, d_back0 + 0.1) cavity_2d();
        // door window, flared 0.4 mm toward the front. The flare is a cone on the window's alt
        // division that runs on 0.1 mm past the window's edge, so it crosses the straight cut cleanly.
        slab(-1, face_t + 1) window_2d();
        hull() {
            slab(-1, 0) offset(delta = 0.4) rrect(win_hw, yw0, yw1, win_r, alt = true);
            slab(0.5, 0.5 + eps) offset(delta = -0.1) rrect(win_hw, yw0, yw1, win_r, alt = true);
        }
        // address mouth through the bottom wall
        slab(d_rail0 - 0.15, d_back1 + 1) translate([-mouth_hw, -1]) square([2 * mouth_hw, cav_y0 + 3]);
        // back plate pocket with a 45-degree dovetail lip on both sides and the top: one convex
        // cutter. The lip stops dt_land short of the rim ...
        hull() {
            slab(d_back0, d_dt0) pocket_w_2d();
            slab(d_dt1 + 0.1, d_dt1 + 0.1 + eps) rrect(cav_hw - 0.1, -5, cav_y1 - 0.1, cav_r - 0.1, alt = true);
        }
        // ... and from there the opening runs on through the rim at the cavity's width, with
        // straight sides right down to the bottom edge, so the plate can slide in
        slab(d_dt1 - 0.05, d_back1 + 1) rrect(cav_hw, -5, cav_y1, cav_r);
        // below ear_y the back plate spans the whole outline
        slab(d_back0, d_back1 + 1) translate([-tag_w, -1]) square([2 * tag_w, ear_y + 1]);
        // latch notches through both side walls, open to the back rim
        mirror_x() slab(d_back0 - layer_h, d_back1 + 1)
            translate([cav_hw - 0.2, pawl_y - latch_play]) square([wall + 1, tooth_len + latch_play + 0.4]);
        // groove for the bumper's rib
        rib_ring(rib_h + 0.1, 2);
    }
}

// The bumper's retention rib and the shell's groove for it are one V profile,
// h deep at depth rib_d. v_keep(h) is everything OUTSIDE the V near it: two
// cones that meet face to face on the V's root line (the same polygon in the
// same plane, so they join exactly) and run on m past the wall on both sides.
// They are built on the outline's alt division, so they cross the wall's facets.
module v_keep(h) {
    m = 1;
    hull() { slab(rib_d - h - m, rib_d - h - m + eps) offset(delta = m) outline_alt_2d(); slab(rib_d - eps, rib_d) offset(delta = -h) outline_alt_2d(); }
    hull() { slab(rib_d + h + m - eps, rib_d + h + m) offset(delta = m) outline_alt_2d(); slab(rib_d, rib_d + eps) offset(delta = -h) outline_alt_2d(); }
}
// the V as a ring reaching `out` outside the outline: the groove cutter (out
// beyond the wall) and the rib itself (out inside the band)
module rib_ring(h, out) difference() {
    slab(rib_d - h - 0.5, rib_d + h + 0.5) offset(delta = out) outline_2d();
    v_keep(h);
}

// ---------------------------------------------------------------------------
// SLIDER — the print-in-place snap door: a fixed frame, arch_n pre-curved
// arches, and the door they carry (door bar + grip pad + stem). Printed back
// down, grip pad up. As printed the door is CLOSED and the arches are
// stress-free. The arches are the door's only guide along its stem; the door
// bar's ends just run in the frame, so a push off centre cannot jam it.
// ---------------------------------------------------------------------------
function arch_c(x) = bistable_arch_y(x, arch_span, arch_rise);   // 0 at the clamps, arch_rise at mid span
function arch_yc(i) = yc1 + i * arch_pitch;
// One arch in its local frame (clamp faces at x = 0 and x = span, apex toward
// +y), bent toward k * rise: k = 1 as printed. Inline rather than the lib's
// bistable_arch_2d(), which refuses anything thinner than 0.8 mm. arch_bias
// would add a third-mode term to the printed shape; it is 0, because clamped
// to the stem every arch already double-bows the same way mid-snap (shoulders
// first), and a bias toward the chord costs most of the hold-open force.
module arch_local_2d(k = 1) {
    n = arch_ns;
    function cy(x) = k * arch_c(x) - arch_bias * (1 - cos(720 * x / arch_span));
    function p(i) = let (x = arch_span * i / n) [x, cy(x)];
    function nrm(i) = let (x = arch_span * i / n,
                           m = k * arch_rise * PI / arch_span * sin(360 * x / arch_span)
                               - arch_bias * 4 * PI / arch_span * sin(720 * x / arch_span),
                           l = sqrt(1 + m * m)) [-m / l, 1 / l];
    top = [for (i = [0 : n]) p(i) + arch_t / 2 * nrm(i)];
    bot = [for (i = [n : -1 : 0]) p(i) - arch_t / 2 * nrm(i)];
    polygon(concat(top, bot));
    // buried ends
    for (x0 = [-arch_ov, arch_span]) translate([x0, -arch_t / 2]) square([arch_ov, arch_t]);
    // root fillets, both faces of both clamps (the concave side flips on the snap)
    yr = cy(root_r);
    for (m = [0, 1]) translate([m * arch_span, 0]) mirror([m, 0]) {
        translate([0, arch_t / 2 + max(yr, 0)]) root_fillet_2d(root_r, arch_t, 0.06);
        translate([0, -arch_t / 2 + min(yr, 0)]) mirror([0, 1]) root_fillet_2d(root_r, arch_t, 0.06);
    }
}
// all arches; s = door opening. Printed with the apex pointing DOWN, toward
// the door; for a pose the first-mode shape is simply blended.
module arches_2d(s = 0) {
    k = 1 - s / arch_rise;
    for (i = [0 : arch_n - 1]) translate([-arch_span / 2, arch_yc(i)]) mirror([0, 1]) arch_local_2d(k);
}
// door bar (its bottom corners follow the frame's inner corners)
module door_bar_2d() {
    rb = max(in_r - slide_gap, 0.5);
    hull() {
        for (sx = [-1, 1]) translate([sx * (yk_hw - rb), yd0 + rb]) disc(rb);
        translate([-yk_hw, yd0 + door_h - eps]) square([2 * yk_hw, eps]);
    }
}
// stem: takes the push from the grip pad straight into every arch apex, keeps
// the arches in step, and its top is the over-travel stop. It starts 0.5 mm
// inside the bar, whose top edge steps in on the first two layers.
module stem_2d() {
    ytop = y_stub + $kjam;
    translate([-stem_w / 2, yd0 + door_h - 0.5]) square([stem_w, ytop - yd0 - door_h + 0.5]);
    // fillets where the arches leave the stem
    for (i = [0 : arch_n - 1]) translate([0, arch_yc(i) - arch_rise]) mirror_x() for (sy = [-1, 1])
        if (sy < 0 || arch_yc(i) - arch_rise + arch_t / 2 + root_r <= ytop + eps)
            translate([stem_w / 2, sy * arch_t / 2]) mirror([0, sy < 0 ? 1 : 0]) root_fillet_2d(root_r, arch_t, 0.06);
}
// Where an arch roots in the frame, the frame's inner face keeps its full size
// right down to the bed. The first-layer relief would otherwise leave the root
// fillets hanging clear of the wall for two layers: a notch at the root of a
// flexure, which is where it would crack.
module root_keep_2d() mirror_x() for (i = [0 : arch_n - 1])
    translate([in_hw, arch_yc(i) - arch_t / 2 - root_r - 0.3]) square([0.5, arch_t + 2 * root_r + 0.6]);
module frame_2d() {
    difference() {
        insert_2d();
        rrect(in_hw, in_y0, in_y1, in_r);
    }
    // anchor pads: the frame bears on the shell here, so the arch thrust goes
    // straight into the shell walls and the chord of the arches cannot grow
    // (the nominal fit checks test the line-to-line design, whatever pad_squeeze is tuned to)
    pad = $nom == 1 ? fit_xy - 0.02 : $nom == 2 ? fit_xy + 0.03 : pad_h;
    if (pad > 0) mirror_x() translate([ins_hw - eps, yc1 - 1.0]) square([pad + eps, yc_top - yc1 + 2.0]);
    // crush ribs top and bottom take up the drop-in clearance along the travel
    if ($nom == 0) for (sx = [-1, 1], yy = [[ins_y0, -1], [ins_y1, 1]])
        translate([sx * ins_hw * 0.55, yy[0]]) polygon([[-0.5, -eps * yy[1]], [0.5, -eps * yy[1]], [0, yy[1] * (fit_xy + 0.08)]]);
    // the shell backs the frame up behind the over-travel stop
    translate([-2, ins_y1 - eps]) square([4, fit_xy - 0.05 + eps]);
    // a gusset in each top corner, above the top arch's root and clear of everything that
    // moves: it stiffens the ring where it is handled, and it is what the coupon's
    // push-out holes bear on. It is buried 0.3 mm in the ring and clipped to the ring's
    // own outline, whose corner is rounded.
    g = min(3.2, in_y1 - 0.3 - (yc_top + arch_t / 2 + root_r));
    mirror_x() intersection() {
        insert_2d();
        polygon([[in_hw + 0.3, in_y1 + 0.3], [in_hw - g, in_y1 + 0.3], [in_hw - g, in_y1],
                 [in_hw, in_y1 - g], [in_hw + 0.3, in_y1 - g]]);
    }
}
module boss_2d() rrect(boss_hw, yb0, yb1, 0.7);
module ridges_2d()
    mirror_x() for (i = [1, 2]) translate([boss_hw - 5.0, yb0 + (yb1 - yb0) * i / 3 - 0.35]) square([4.2, 0.7]);
module door_label_2d()
    fit_text(door_label, 0, 2 * (boss_hw - 5.8), yb0 + 0.6, yb1 - 0.6, 2.4, "door_label");
module frame_solid() {
    slab_foot(d_plate0, d_card0, 1) frame_2d();
    if (foot > 0) slab(d_card0 - 2 * layer_h - eps, d_card0) root_keep_2d();
}
// the door with its grip pad, in the closed position
module door_solid() {
    // the bar prints 0.35 to 0.45 mm from the frame all round, so it gets the first-layer
    // relief; the stem does not (nothing is near it, and the arches root in it)
    slab_foot(d_mover0, d_card0, 1) door_bar_2d();
    slab(d_mover0, d_card0) stem_2d();
    // grip pad up through the window with a 0.25 mm edge break (one convex body, sunk into the door) ...
    hull() { slab(-boss_proud, -boss_proud + eps) offset(delta = -0.25) boss_2d(); slab(-boss_proud + 0.25, d_mover0 + eps) boss_2d(); }
    // ... and two ridges per side
    slab(-boss_proud - ridge_h, -boss_proud + eps) ridges_2d();
}
// s = door opening for assembly poses; the printable part is s = 0
module slider_solid(s = 0) {
    frame_solid();
    slab(d_mover0, d_card0) arches_2d(s);
    translate([0, s, 0]) door_solid();
}
// negative control for the fuse check: the door welded to the frame under its bottom edge
module fused_slider() {
    slider_solid();
    slab(d_mover0, d_card0) translate([-3, in_y0 - 0.3]) square([6, pip_gap + 0.8]);
}

// ---------------------------------------------------------------------------
// NUMBER CARD — flat card with the digits and the hint; the rails, stop blocks
// and detent notches of the address pocket are on its back. Printed face down.
// ---------------------------------------------------------------------------
// the digits sit in the band the open door uncovers
module phone_2d()
    assert(_has(phone, "0123456789"), "phone must have at least one digit: the door would open on a blank card")
    fit_text(phone, 0, 2 * win_hw - 2.4, yw0 + sill_m, yw0 + sill_m + digit_h, 2 * digit_h, "phone");
module chevron_2d(w, h, t) polygon([[-w / 2, 0], [0, h], [w / 2, 0], [w / 2 - t * 1.2, 0], [0, h - t * 1.45], [-w / 2 + t * 1.2, 0]]);
// one half of the hint: a word beside the door's stem and a chevron outside it
module hint_half_2d(s, side) {
    y0 = yh0 + 0.5; y1 = yh1 - 0.5;
    x_in = stem_w / 2 + 0.8; x_out = win_hw - 0.7;
    wbox = x_out - x_in;
    chev_w = 3.0; gap = 1.2;
    wt = wbox - chev_w - gap; h = y1 - y0;
    if (len(s) > 0) cap_check(fit_cap(s, wt, h, 2.4), "hint", s);
    // both halves are set at the size of the smaller one
    cap = min(fit_cap(hint_left, wt, h, 2.4), fit_cap(hint_right, wt, h, 2.4));
    fz = fit_or_x(s, wt, h, cap);
    tw = text_w1(s, fz[1], fz[2]) * fz[0];
    grp = tw + (len(s) > 0 ? gap : 0) + chev_w;
    xc = side * (x_in + wbox / 2);
    fit_text(s, xc - side * (grp / 2 - tw / 2), tw + 0.02, y0, y1, cap, "hint", check = false);
    ch = cap_h(fz[1]) * fz[0];
    translate([xc + side * (grp / 2 - chev_w / 2), (y0 + y1) / 2 - ch / 2]) chevron_2d(chev_w, ch, 0.62);
}
module hint_2d() { hint_half_2d(hint_left, -1); hint_half_2d(hint_right, 1); }
module pocket_2d() rrect(rail_x, ins_y0 - 5, ins_y1 - rail_top, pocket_r);
// trapezoid bump / notch profile pointing +x from the origin; the lower flank
// (det_out) is the one ridden when the card is pulled out
module detent_2d(h, grow = 0) {
    f = 0.25 + grow;      // half flat
    polygon([[-eps, -f - h / tan(det_out)], [h, -f], [h, f], [-eps, f + h / tan(det_in)]]);
}
// everything cut out of the back of the number card: the address pocket (open
// at the bottom between the two stop blocks) and the detent notches in its rails
module pocket_cut_2d() {
    difference() {
        union() {
            pocket_2d();
            // detent notches: closed and open
            mirror_x() for (yy = [bump_y, bump_y - pull]) translate([rail_x - eps, yy]) detent_2d(det_d + eps, 0.12);
        }
        // stop blocks at the rail feet
        mirror_x() translate([stop_x, ins_y0 - 1]) square([rail_x - stop_x + 1, stop_h + 1]);
    }
}
module number_card_2d() {
    insert_2d();
    // crush ribs locate the card in the shell
    if ($nom == 0) {
        for (sx = [-1, 1], yy = [[ins_y0, -1], [ins_y1, 1]])
            translate([sx * ins_hw * 0.55, yy[0]]) polygon([[-0.5, -eps * yy[1]], [0.5, -eps * yy[1]], [0, yy[1] * (fit_xy + 0.08)]]);
        for (sx = [-1, 1], yy = [tag_h * 0.3, tag_h * 0.7])
            translate([sx * ins_hw, yy]) polygon([[-eps * sx, -0.5], [-eps * sx, 0.5], [sx * (fit_xy + 0.05), 0]]);
    }
}
// one prism the full height of card + rails, with the pocket cut out of its back
module number_solid() {
    difference() {
        slab_foot(d_card0, d_rail1, -1) number_card_2d();
        slab(d_rail0, d_rail1 + 1) pocket_cut_2d();
    }
}

// ---------------------------------------------------------------------------
// ADDRESS CARD — the captive pull-out. The wide head (stops + detent fingers)
// stays inside; the body carries the address; the orange tab is the handle.
// ---------------------------------------------------------------------------
module tab_2d() hull() {
    translate([-tab_w / 2, 0]) square([tab_w, 0.5]);
    for (sx = [-1, 1]) translate([sx * (tab_w / 2 - 2), -tab_len + 2]) disc(2);
}
module address_card_2d(bumps = true) {
    difference() {
        union() {
            // head: the rail pocket inset by card_gap, above the shoulder line
            intersection() {
                offset(delta = -card_gap) pocket_2d();
                translate([-tag_w, head_y0]) square([2 * tag_w, tag_h]);
            }
            // body
            translate([-body_hw, 0]) square([2 * body_hw, head_y0 + eps]);
        }
        mirror_x() {
            // slit that frees the detent finger, round at its root
            translate([head_hw - finger_t - slit_w, finger_y0]) {
                square([slit_w, tag_h]);
                translate([slit_w / 2, 0]) disc(slit_w / 2);
            }
            // blunt finger tip (no sliver where the head's corner rounds off)
            translate([head_hw - finger_t - slit_w, bump_y + 1.2]) square([tag_w, tag_h]);
        }
    }
    // detent bumps near the finger tips
    if (bumps) mirror_x() translate([head_hw - eps, bump_y]) detent_2d(card_gap + det_e + eps);
    // fillets under the shoulders
    // (0.25 mm: the stop block's inner face is 0.3 mm out; the second argument only sizes the library's crack-starter guard)
    mirror_x() translate([body_hw, head_y0]) mirror([0, 1]) root_fillet_2d(0.25, 0.5, 0.05);
}
module address_lines_2d() {
    lines = [for (l = [address_1, address_2, address_3]) if (len(l) > 0) l];
    n = len(lines);
    y_lo = 1.0;
    y_hi = pull - band_t - 0.8;                 // what shows below the bumper when the card is out
    w = 2 * body_hw - 2.4;
    hb = len(card_heading) > 0 ? 2.4 : 0;       // heading box
    fit_text(card_heading, 0, w, y_hi - hb, y_hi, 2.1, "card_heading");
    if (n > 0) {
        top = y_hi - (hb > 0 ? hb + 0.9 : 0);
        pitch = (top - y_lo) / n;
        // every line is set at the size of the one that has to shrink the most
        caps = [for (l = lines) fit_cap(l, w, pitch - 0.4, 3.0)];
        for (i = [0 : n - 1]) cap_check(caps[i], str("address line ", i + 1), lines[i]);
        for (i = [0 : n - 1])
            fit_text(lines[i], 0, w, top - (i + 1) * pitch + 0.2, top - i * pitch - 0.2, min(caps), "address", check = false);
    }
}
module tab_label_2d() {
    y1 = -band_t - 0.9; y0 = -tab_len + 1.3;
    wl = tab_w - 9.0;
    fz = fit_or_x(tab_label, wl, y1 - y0, 2.2);
    tw = text_w1(tab_label, fz[1], fz[2]) * fz[0];
    fit_text(tab_label, 0, wl, y0, y1, 2.2, "tab_label");
    ch = cap_h(fz[1]) * fz[0];
    // two small arrows pointing the way it pulls
    mirror_x() translate([tw / 2 + 2.2, (y0 + y1) / 2 + ch / 2]) rotate(180) polygon([[-1.2, 0], [1.2, 0], [0, ch * 0.9]]);
}
// the orange face of the tab, minus its label (the white card shows through).
// Drawn as "everything below a line just under the tag's edge", so the colour
// ends on the tab's own outline rather than on a copy of it.
module tab_face_2d() difference() { translate([-tag_w, -tab_len - 5]) square([2 * tag_w, tab_len + 5 - 0.5]); tab_label_2d(); }
// the tab hangs outside the tag and fits nothing, so only the card itself gets the first-layer relief
module address_solid(bumps = true) {
    slab_foot(d_draw0, d_draw0 + drawer_t, -1) address_card_2d(bumps);
    slab(d_draw0, d_draw0 + drawer_t) tab_2d();
}

// ---------------------------------------------------------------------------
// BACK PLATE — slides up into the shell's dovetail from the bottom edge until
// its top edge stops against the shell; two pawls then drop into the notches
// in the side walls. The pawls are rooted ABOVE their teeth, so a load that
// tries to slide the plate back out pushes them into compression and their
// teeth further into the notches. To release: press both teeth in, slide.
// The two rails on the outside are the collar mount: the collar lies between
// them and the clip slides into their grooves behind it. Printed inner face
// down, rails up.
// ---------------------------------------------------------------------------
// (both run on below the tag's bottom edge; the outline trims them)
module plate_w_2d() rrect_top(bp_w, -4, bp_topw, bp_rw);
module plate_n_2d() rrect_top(bp_w - dt_ov, -4, bp_topn, bp_rw - dt_ov);
// below ear_y the plate spans the whole outline
module ear_rect_2d() translate([-tag_w, -3]) square([2 * tag_w, ear_y - dt_fit + 3]);
module pawl_slot_2d() {
    xs0 = bp_w - pawl_t - pawl_slot;       // inboard edge of the slot
    translate([xs0, pawl_y - pawl_gap]) square([pawl_slot, pawl_root - pawl_y + pawl_gap]);
    translate([xs0 + pawl_slot / 2, pawl_root]) disc(pawl_slot / 2);
    // gap under the pawl tip, open to the plate's edge
    translate([xs0, pawl_y - pawl_gap]) square([tag_w, pawl_gap]);
}
// The ears' outer top corners are sharper than a right angle, because the outline's corner arc is
// still turning where they end. A 0.6 mm chamfer blunts each into two obtuse corners: one prism
// along the chamfer line, run on past both of its ends and 1 mm out of the plate.
module ear_chamfer_2d() {
    ye = ear_y - dt_fit;
    if (ye < corner_r - eps) {
        c = 0.6;
        xc = tag_w / 2 - corner_r;
        a0 = asin((ye - corner_r) / corner_r);           // where the ear's top edge leaves the corner arc
        a1 = a0 - 2 * asin(c / (2 * corner_r));          // ... and c further down the arc
        A = [xc + corner_r * cos(a0) - c, ye];
        B = [xc + corner_r * cos(a1), corner_r + corner_r * sin(a1)];
        u = (B - A) / norm(B - A);
        n = [-u[1], u[0]];                               // out of the plate
        polygon([A - 0.3 * u, B + 0.5 * u, B + 0.5 * u + n, A - 0.3 * u + n]);
    }
}
// latch tooth at the pawl tip; xf = flank x at this level. Square face below
// (the latch), 30-degree ramp above (rides the wall on the way in). The ramp
// runs on 0.3 mm INTO the pawl and the tooth 0.3 mm below its latch face, which
// the pawl slot then cuts square: no corner of the tooth lies on the pawl.
module pawl_tooth_2d(xf) {
    yt = pawl_y + tooth_len + 0.3 * (tooth_len - 0.9) / pawl_e;
    y0 = pawl_y - min(0.3, pawl_gap / 2);
    polygon([[xf - 0.5, y0], [xf + pawl_e, y0], [xf + pawl_e, pawl_y + 0.9], [xf - 0.3, yt], [xf - 0.5, yt]]);
}
// The collar mount is mirrored about the collar's centre line: everything is
// drawn for the BOTTOM rail and flipped for the top one.
module flip_y() translate([0, 2 * collar_yc, 0]) mirror([0, 1, 0]) children();
module both_edges() { children(); flip_y() children(); }
// where a rail may stand: the plate's outer face, in by rail_edge
module rail_land_2d() offset(delta = -rail_edge) intersection() { union() { plate_n_2d(); ear_rect_2d(); } outline_2d(); }
module rail_2d(top) intersection() {
    if (top) translate([-rail_far, 2 * collar_yc - y_rb]) square([2 * rail_far, rail_wy]);
    else translate([-rail_far, y_rb - rail_wy]) square([2 * rail_far, rail_wy]);
    rail_land_2d();
}
// 45-degree V groove along a rail's inner face, lip_e deep: the clip's edge rides in it. One
// trapezoid prism whose flanks run on 0.5 mm past the face it cuts; deeper = cut further in.
module groove_cut(x0, x1, deeper = 0) {
    y = y_rb - deeper;
    translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0)
        polygon([[y + 0.5, -(d_tun - 0.5)], [y - lip_e, -(d_tun + lip_e)], [y - lip_e, -(d_tun + clip_t - lip_e)], [y + 0.5, -(d_tun + clip_t + 0.5)]]);
}
// everything cut out of the bottom rail
module rail_cuts() {
    // the groove: open at the entry (+x) end, closed stop_w short of the far end
    groove_cut(groove_x0, rail_far + 1);
    // past the entry end the rail drops to base_h, so the clip's pinch ears pass over it
    slab(d_back1 + base_h, d_back1 + rail_p + 1) translate([rail_near, y_rb - rail_wy - 1]) square([rail_far - rail_near + 2, rail_wy + 2]);
    // latch pocket, open to the rail's top: the hook (ramp included) drops in behind its +x wall
    slab(d_tun - clip_fit - 0.15, d_back1 + rail_p + 1)
        translate([pocket_x0, y_rb - hook_e - 0.2]) square([pocket_x1 - pocket_x0, hook_e + 1.2]);
}
// each rail is one convex body (straight, then a 0.25 mm edge break) sunk into the plate, minus its cuts
module rail_body(top) hull() {
    slab(d_back1 - eps, d_back1 + rail_p - 0.25) rail_2d(top);
    slab(d_back1 + rail_p - eps, d_back1 + rail_p) offset(delta = -0.25) rail_2d(top);
}
module rails() {
    difference() { rail_body(false); rail_cuts(); }
    difference() { rail_body(true); flip_y() rail_cuts(); }
}
// everything of the plate that touches the bed
module back_foot_2d() {
    difference() {
        intersection() { union() { plate_w_2d(); ear_rect_2d(); } outline_2d(); }
        mirror_x() ear_chamfer_2d();
    }
    if (!$noteeth) mirror_x() pawl_tooth_2d(bp_w);
}
module back_solid() {
    d1 = foot > 0 ? d_back0 + 2 * layer_h : d_back0;       // top of the stepped-in first layers
    ov = foot > 0 ? eps : 0;
    difference() {
        union() {
            intersection() {
                union() {
                    // wide flange and 45-degree dovetail as one convex body; the narrow land that sits
                    // inside the shell's rim stands on its end face (same polygon, same plane)
                    hull() { slab(d1 - ov, d_dt0) plate_w_2d(); slab(d_dt1 - eps, d_dt1) plate_n_2d(); }
                    slab(d_dt1, d_back1) plate_n_2d();
                    slab(d1 - ov, d_back1) ear_rect_2d();
                }
                slab(d_back0 - 1, d_back1 + 1) outline_2d();
            }
            if (!$noteeth) mirror_x() {
                hull() { slab(d1 - ov, d_dt0) pawl_tooth_2d(bp_w); slab(d_dt1 - eps, d_dt1) pawl_tooth_2d(bp_w - dt_ov); }
                slab(d_dt1, d_back1) pawl_tooth_2d(bp_w - dt_ov);
            }
            // the first two layers step in, so first-layer squish cannot close the fit
            if (foot > 0) {
                slab(d_back0, d_back0 + layer_h) offset(delta = -foot) back_foot_2d();
                slab(d_back0 + layer_h - eps, d1) offset(delta = -foot / 2) back_foot_2d();
            }
        }
        // pawl slots (they also cut the teeth's latch faces square)
        slab(d_back0 - 1, d_back1 + 1) mirror_x() pawl_slot_2d();
        // the ears' sharp outer corners
        slab(d_back0 - 1, d_back1 + 1) mirror_x() ear_chamfer_2d();
    }
    rails();
}

// ---------------------------------------------------------------------------
// COLLAR CLIP — a flat plate that slides in from the side, BEHIND the collar,
// with its two V-nosed edges in the rail grooves: pulling the tag off the
// collar loads those edges, not a latch. Two fingers along its trailing edges
// carry hooks that drop into pockets in the rails; a pull on the clip pushes
// the fingers into compression and the hooks deeper. To release: pinch the two
// ears together and slide the clip out. One ear alone does nothing.
// The clip is symmetric, so it goes in either way up. Printed flat.
// ---------------------------------------------------------------------------
// the half below the collar's centre line, latched position
module clip_half_2d() {
    difference() {
        union() {
            // leading part: its edge is the V nose that rides in the groove
            translate([clip_x0, y_nose]) square([nose_x1 - clip_x0, collar_yc - y_nose + eps]);
            // trailing part: its edge runs clear of the rail
            translate([nose_x1 - eps, y_fin]) square([clip_x1 - nose_x1 + eps, collar_yc - y_fin + eps]);
            // pinch ear, past the rail's end (trimmed to stay inside the tag's outline)
            intersection() {
                translate([ear_x0, y_fin - ear_h]) square([ear_l, ear_h + 0.5]);
                offset(delta = -0.5) outline_2d();
            }
            // latch hook: ramp on the way in, square face on the way out
            if (!$nohook) {
                hk = cfin_clear + hook_e;
                polygon([[hook_x0 - hk / tan(hook_ramp), y_fin + 0.3], [hook_x0 - hk / tan(hook_ramp), y_fin], [hook_x0, y_fin - hk],
                         [hook_x1, y_fin - hk], [hook_x1, y_fin + 0.3]]);
            }
        }
        // lead-in on the leading corner
        polygon([[clip_x0 - 0.1, y_nose - 0.1], [clip_x0 + 1.2, y_nose - 0.1], [clip_x0 - 0.1, y_nose + 1.2]]);
        // slit that frees the latch finger, round at its root
        translate([fing_x0, y_fin + cfin_w]) {
            square([clip_x1 - fing_x0 + 1, cfin_slit]);
            translate([0, cfin_slit / 2]) disc(cfin_slit / 2);
        }
    }
}
module clip_2d() { clip_half_2d(); translate([0, 2 * collar_yc]) mirror([0, 1]) clip_half_2d(); }
// 45-degree chamfer that makes one flank of the bottom edge's V nose (face 0 = collar side,
// 1 = neck side): a wedge whose sloping face runs on 0.5 mm past both ends of the flank. It
// stops between the nosed part and the hook, where the clip's edge is already clear of it.
module nose_cut(face) {
    d = face == 0 ? d_tun : d_clip1;
    sg = face == 0 ? 1 : -1;
    translate([clip_x0 - 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(nose_x1 + 0.6 - clip_x0 + 1)
        polygon([[y_rb + clip_fit + 0.5, -(d - sg * 0.5)], [y_nose - 0.5, -(d + sg * (lip_e + 0.5))], [y_nose - 0.5, -(d - sg * 0.5)]]);
}
// 0.6 mm ramp across the leading end, so the clip rides up over the collar
module lead_cut(face) {
    d = face == 0 ? d_tun : d_clip1;
    sg = face == 0 ? 1 : -1;
    translate([0, tag_h + 5, 0]) rotate([90, 0, 0]) linear_extrude(tag_h + 10)
        polygon([[clip_x0 - 0.5, -(d - sg * 0.5)], [clip_x0 + 1.1, -(d - sg * 0.5)], [clip_x0 - 0.5, -(d + sg * 1.1)]]);
}
module clip_solid() {
    difference() {
        slab_foot(d_tun, d_clip1, 1) clip_2d();
        both_edges() for (f = [0, 1]) nose_cut(f);
        for (f = [0, 1]) lead_cut(f);
    }
}
// a straight length of collar in the tunnel (preview only)
module collar_solid() slab(d_back1 + 0.05, d_back1 + collar_t) translate([-tag_w * 1.15, y_rb + 0.3]) square([tag_w * 2.3, collar_w]);

// ---------------------------------------------------------------------------
// BUMPER — a plain TPU band with a front lip and one inner rib. Printed lip
// down. Comfort and quiet only: the tag is complete and locked without it.
// ---------------------------------------------------------------------------
// (on = true: as it sits on the tag, stretched back to the body's size)
module bumper_solid(on = false) {
    sx = on ? 1 : band_stretch;
    translate([0, tag_h / 2, 0]) scale([sx, sx, 1]) translate([0, -tag_h / 2, 0]) {
        difference() {
            slab(-lip_t, band_d) offset(r = band_t) outline_2d();
            slab(-eps, band_d + 1) outline_2d();
            slab(-lip_t - 1, eps) offset(r = -lip_w) outline_2d();
        }
        // retention rib: buried 0.3 mm in the band, V pointing in
        rib_ring(rib_h, 0.3);
    }
}

// ---------------------------------------------------------------------------
// Lettering. Every ink is a 2D drawing on one front-facing surface of its
// part, inlay_t deep. A part's colour bodies tile its flush solid exactly:
// the base colour is the solid minus every ink, each ink is the solid
// intersected with its volume. text_style = "deboss" cuts the lettering into
// the single-colour part instead.
// ---------------------------------------------------------------------------
module ink_2d(name, c) {
    if (name == "shell" && c == "white") name_2d();
    if (name == "slider" && c == "white") door_label_2d();
    if (name == "number" && c == "black") phone_2d();
    if (name == "number" && c == "orange") hint_2d();
    if (name == "address" && c == "black") address_lines_2d();
    if (name == "address" && c == "orange") tab_face_2d();
}
// depth of the surface each part's inks sit in
function ink_d(name) = name == "shell" ? 0 : name == "slider" ? -boss_proud : name == "number" ? d_card0 : d_draw0;
INK_COLOURS = ["white", "black", "orange"];
module ink(name, c, lead = eps) slab(ink_d(name) - lead, ink_d(name) + inlay_t) ink_2d(name, c);
module inks(name) for (c = INK_COLOURS) ink(name, c);
// what a single-colour print engraves: every ink, except that the tab only gets its label
module deboss_cut(name) {
    for (c = INK_COLOURS) if (!(name == "address" && c == "orange")) ink(name, c);
    if (name == "address") slab(ink_d(name) - eps, ink_d(name) + inlay_t) tab_label_2d();
}
module solid(name, s = 0) {
    if (name == "shell") shell_solid();
    if (name == "slider") slider_solid(s);
    if (name == "number") number_solid();
    if (name == "address") address_solid();
    if (name == "back") back_solid();
    if (name == "clip") clip_solid();
    if (name == "bumper") bumper_solid();
}
// the printable solid: lettering cut in for deboss, flush for inlay
module printable(name) {
    if (text_style == "deboss") difference() { solid(name); deboss_cut(name); }
    else solid(name);
}
module body_base(name) difference() { solid(name); inks(name); }
module body_ink(name, c) intersection() { solid(name); ink(name, c); }

// ---------------------------------------------------------------------------
// Print orientation: every part comes out lying on z = 0 the way it prints.
// ---------------------------------------------------------------------------
module to_bed(name) {
    if (name == "shell") translate([0, -tag_h / 2, 0]) rotate([0, 180, 0]) children();
    else if (name == "slider") translate([0, -tag_h / 2, d_card0]) children();
    else if (name == "number") translate([0, -tag_h / 2, -d_card0]) rotate([0, 180, 0]) children();
    else if (name == "address") translate([0, -tag_h / 2, -d_draw0]) rotate([0, 180, 0]) children();
    else if (name == "back") translate([0, -tag_h / 2, -d_back0]) rotate([0, 180, 0]) children();
    else if (name == "clip") translate([0, -collar_yc, d_clip1]) children();
    else if (name == "bumper") translate([0, -tag_h / 2, lip_t]) rotate([0, 180, 0]) children();
}

// ---------------------------------------------------------------------------
// "Print this first" coupon: the real snap door, a tray that stands in for the
// shell walls it needs to push against (the notches in its rims gauge where the
// door parks), a slice of the address pocket with the head of the address
// card, and the collar mount: the entry end of both rails on their piece of
// back plate, and the whole clip that latches into them.
// All cut from the production modules. (The colours only show in a preview.)
// ---------------------------------------------------------------------------
// The tray's floor is as thick as the shell's skin, and like the skin it is all
// that ties the two walls together against the arches' thrust: the door then
// parks in the tray about where it will in the tag.
// `ink` is for a picture only: left undefined (always, for a part) the tray takes its
// colour from the caller; set, the tray colours itself and draws the park-gauge
// notches' cut faces in `ink`, so they read in a flat-shaded preview from above.
module coupon_tray(label = true, ink = undef) {
    top = face_t + plate_t;
    m0 = yd0 + door_h + door_park(pad_lo);   // the door bar's top edge, parked, at the loose end of the pad fit ...
    m1 = yd0 + door_h + door_park(pad_hi);   // ... and at the tight end
    difference() {
        tint(ink, c_body) linear_extrude(top) outline_2d();
        tint(ink, c_body) translate([0, 0, face_t]) linear_extrude(plate_t + 1) cavity_2d();
        // push-out holes under the gussets in the frame's two top corners: a pen through
        // them lifts the frame itself, never the door or its arches
        tint(ink, c_body) translate([0, 0, -1]) linear_extrude(top + 2) tray_pushout_2d();
        // park gauge: a notch in both rims. Clicked open and let go, the door bar's
        // top edge must come to rest somewhere along the notches
        tint(ink, ink) mirror_x() translate([cav_hw - 0.5, m0, top - 0.5]) cube([wall + 1.5, m1 - m0, 1]);
        // the four fit values it was printed with and coupon_mark, engraved in the underside
        // (read from below), so coupons printed a tuning step apart can be told apart
        if (label) tint(ink, c_body) translate([0, 0, -1]) linear_extrude(1 + inlay_t) coupon_tray_label_2d();
    }
    // key: two pins in the gap the top arch never reaches, between it and the frame's top bar.
    // Turned end for end, the slider would sit on them with its door bar, so it only drops in one way
    tint(ink, c_body) mirror_x() translate([key_x, key_y, face_t - eps]) cylinder(r = key_r, h = 1 + eps);
}
// colour only for the inked picture (`ink` set); otherwise the caller's colour stands
module tint(ink, c) if (is_undef(ink)) children(); else color(c) children();
module coupon_tray_label_2d() mirror([1, 0]) {
    fit_text(str("PAD ", pad_squeeze, "  CARD ", card_gap), 0, 2 * in_hw - 2, 6.2, 9.2, 2.4, "coupon label");
    fit_text(str("DET ", det_e, "  CLIP ", clip_fit, "  #", coupon_mark), 0, 2 * in_hw - 2, 2.4, 5.4, 2.4, "coupon label");
}
key_x = in_hw * 0.45;
key_top = yc_top + arch_swing + arch_t / 2 + 0.15;   // highest the top arch gets, mid-snap, and 0.15 mm to spare
key_y = (key_top + in_y1) / 2;
key_r = min(0.5, (in_y1 - key_top) / 2 - 0.15);
assert(key_r >= 0.3, "The coupon tray's key pins need 1.05 mm between the top snap arch at its highest and the frame: raise tag_h, or lower arch_n or arch_pitch");
// (kept 0.3 mm inside the cavity, so they cut the floor and never the walls,
// and above the top arch's root)
module tray_pushout_2d() mirror_x() intersection() {
    translate([in_hw - 0.9, in_y1 - 0.9]) disc(1.7);
    offset(delta = -0.3) cavity_2d();
    translate([0, yc_top + arch_t / 2 + root_r + 0.3]) square([tag_w, tag_h]);
}
coupon_cut_y = bump_y - finger_l - shoulder_h - 4;   // the address pieces: head + 4 mm of body as a handle
coupon_cut_x = nose_x1 - 10;                         // the back plate piece: from 10 mm before the latch fingers
// the loose pieces of the coupon, as they sit in the tag (not yet laid on the bed)
module coupon_piece(name) {
    if (name == "number") intersection() { number_solid(); translate([-tag_w, coupon_cut_y, -50]) cube([2 * tag_w, tag_h, 100]); }
    else if (name == "address") intersection() { address_solid(); translate([-tag_w, coupon_cut_y, -50]) cube([2 * tag_w, tag_h, 100]); }
    else if (name == "back") intersection() { back_solid(); translate([coupon_cut_x, -tag_h, -50]) cube([2 * tag_w, 3 * tag_h, 100]); }
    else if (name == "clip") clip_solid();
    else if (name == "slider") printable("slider");
}
// Each loose piece carries the fit values that shape it and coupon_mark, engraved in its
// bed face like the tray's, so the pieces of one coupon still pair up once they are off the
// bed. In the tag the bed faces are the front faces of the number card, the address card and
// the back plate (they print face down, turned over, so the text reads the right way in the
// tag), and the neck-side face of the clip and the back of the slider's door bar (they print
// as they sit, so their text is mirrored). The slider's label is the coupon's alone: on the
// door bar, below every arch and clear of ci.fusecheck's flexure boxes, and the production
// slider has none.
module coupon_label_2d(name) {
    yl = coupon_cut_y + 1;
    if (name == "number")
        fit_text(str("CARD ", card_gap, "  DET ", det_e, "  #", coupon_mark), 0, 2 * in_hw - 2, yl, yl + 3.2, 2.4, "coupon label");
    else if (name == "address")
        fit_text(str("#", coupon_mark), 0, 2 * in_hw - 16, yl, yl + 3.2, 2.4, "coupon label");
    else if (name == "slider") mirror([1, 0])
        fit_text(str("PAD ", pad_squeeze, "  #", coupon_mark), 0, 2 * yk_hw - 8, yd0 + 0.9, yd0 + door_h - 0.9, 2.4, "coupon label");
    else if (name == "back")
        fit_text(str("CLIP ", clip_fit, "  #", coupon_mark), coupon_cut_x + 14, 26, collar_yc - 1.6, collar_yc + 1.6, 2.4, "coupon label");
    else if (name == "clip") translate([(clip_x0 + nose_x1) / 2, 0]) mirror([1, 0]) {
        fit_text(str("CLIP ", clip_fit), 0, nose_x1 - clip_x0 - 4, collar_yc + 0.2, collar_yc + 3.4, 2.4, "coupon label");
        fit_text(str("#", coupon_mark), 0, nose_x1 - clip_x0 - 4, collar_yc - 3.4, collar_yc - 0.2, 2.4, "coupon label");
    }
}
// the label cut, inlay_t deep from the bed face (from = -1: starting 1 mm out in the air). The
// fit check fit-coupon-labels runs it from 0.05 mm in to extra = 0.55 mm past the engraving and
// asks for nothing outside the piece: every label then has 0.55 mm or more of solid behind it.
module coupon_label(name, extra = 0, from = -1) {
    d = name == "number" ? d_card0 : name == "address" ? d_draw0 : d_back0;
    if (name == "clip") slab(d_clip1 - inlay_t - extra, d_clip1 - from) coupon_label_2d(name);
    else if (name == "slider") slab(d_card0 - inlay_t - extra, d_card0 - from) coupon_label_2d(name);
    else slab(d + from, d + inlay_t + extra) coupon_label_2d(name);
}
module coupon() {
    // the snap door, exactly where part = "slider" puts it, with its label under the door bar
    color(c_act) to_bed("slider") difference() { coupon_piece("slider"); coupon_label("slider"); }
    // the tray it drops into (grip pad up)
    color(c_body) translate([tag_w + 4, -tag_h / 2, 0]) coupon_tray();
    // the top of the address pocket ...
    color(c_ink) translate([0, -(ins_y1 - tag_h / 2) - tag_h / 2 - 4, 0]) to_bed("number")
        difference() { coupon_piece("number"); coupon_label("number"); }
    // ... and the head of the address card that clicks into it
    color(c_ink) translate([tag_w + 4, -(card_top - tag_h / 2) - tag_h / 2 - 4, 0]) to_bed("address")
        difference() { coupon_piece("address"); coupon_label("address"); }
    // the entry end of the collar rails on their piece of back plate: the latch pockets
    // and 10 mm of the grooves the clip's edges ride in ...
    color(c_body) translate([0, tag_h + 4, 0]) to_bed("back")
        difference() { coupon_piece("back"); coupon_label("back"); }
    // ... and the clip itself, whole (it is the production part, with its label on the neck
    // side: keep it if it fits)
    color(c_body) translate([4 - coupon_cut_x - clip_x0, tag_h + 4 + collar_yc - tag_h / 2, 0]) to_bed("clip")
        difference() { coupon_piece("clip"); coupon_label("clip"); }
}

// ---------------------------------------------------------------------------
// Assembly (preview only — never the sliceable deliverable)
// ---------------------------------------------------------------------------
function tri(t) = t < 0.5 ? 2 * t : 2 - 2 * t;
function ease(u) = u * u * (3 - 2 * u);
function clamp01(u) = min(1, max(0, u));
module assembly(explode = 0, cut_x = undef) {
    // the tour: door open, card out, hold for a quarter of the loop, then back the same way
    w = (tri($t) - 0.08) / 0.84 * 2.5;
    s = rest_open * (anim == "door" ? ease(clamp01(tri($t) * 1.4))
                     : anim == "tour" ? ease(clamp01(w))
                     : door_open);
    p = pull * (anim == "card" ? ease(clamp01(tri($t) * 1.4))
                : anim == "tour" ? ease(clamp01(w - 1))
                : card_out);
    c = clip_travel * (anim == "clip" ? 1 - ease(clamp01(tri($t) * 1.5)) : clip_out);
    e = explode;
    // a cutaway keeps what lies on the +x side of cut_x (the slides are all in y and z, so the cut stays
    // put). The cut is always render()ed: previewed as a CSG intersection, the cut faces flicker.
    module keep() if (is_undef(cut_x)) children();
        else render(convexity = 8) intersection() { children(); translate([cut_x, -2 * tag_h, -50]) cube([2 * tag_w, 5 * tag_h, 100]); }
    // solids are render()ed so the preview shows the exact printed geometry;
    // lettering is laid on as thin decals in the colours the ink bodies print in
    module decal(name, c, col) color(col) keep() slab(ink_d(name) - 0.03, ink_d(name) + 0.01)
        if (name == "address" && c == "orange") intersection() { ink_2d(name, c); tab_2d(); } else ink_2d(name, c);
    color(c_body) render(convexity = 8) keep() solid("shell");
    decal("shell", "white", c_ink);
    translate([0, 0, -1 * e]) {
        color(c_act) render(convexity = 8) keep() solid("slider", s);
        translate([0, s, 0]) decal("slider", "white", c_ink);
    }
    translate([0, 0, -2 * e]) {
        color(c_ink) render(convexity = 8) keep() solid("number");
        decal("number", "black", c_dark);
        decal("number", "orange", c_act);
    }
    translate([0, -p, -3 * e]) {
        color(c_ink) render(convexity = 8) keep() solid("address");
        decal("address", "black", c_dark);
        decal("address", "orange", c_act);
    }
    translate([0, 0, -4 * e]) color(c_body) render(convexity = 8) keep() solid("back");
    if (show_collar) translate([0, 0, -5 * e]) color(c_collar) keep() collar_solid();
    color(c_body) render(convexity = 8) keep() translate([c, 0, -6 * e]) solid("clip");
    translate([0, 0, 1 * e]) color(c_tpu) render(convexity = 8) keep() bumper_solid(on = true);
}
// the assembled tag as one-colour geometry with engraved lettering, part = "posed": a
// picture the product shots name, never a print (its parts touch, so most of it exports
// as one welded body; the default export is print_plate())
module posed() {
    s = rest_open * door_open;
    p = pull * card_out;
    difference() { solid("shell"); deboss_cut("shell"); }
    difference() { solid("slider", s); translate([0, s, 0]) deboss_cut("slider"); }
    difference() { solid("number"); deboss_cut("number"); }
    translate([0, -p, 0]) difference() { solid("address"); deboss_cut("address"); }
    solid("back");
    if (show_collar) collar_solid();
    translate([clip_travel * clip_out, 0, 0]) solid("clip");
    bumper_solid(on = true);
}

// every printed part lying on the bed the way it prints, side by side, bumper included.
// A picture only: the sliceable plate is print_plate() below (the default export), or the
// 3MF that gate.sh builds from the separate parts (ci.plate)
module plate_view() {
    names = ["shell", "slider", "number", "address", "back", "clip", "bumper"];
    cols = [c_body, c_act, c_ink, c_ink, c_body, c_body, c_tpu];
    dx = tag_w + 2 * band_t + 6;
    dy = tag_h + tab_len + 2 * band_t + 6;
    // four in the back row, three centred in front of them
    for (i = [0 : len(names) - 1]) translate([i < 4 ? i * dx : (i - 3.5) * dx, i < 4 ? 0 : -dy, 0])
        color(cols[i]) render(convexity = 8) to_bed(names[i]) printable(names[i]);
}

// The print plate, and what the file exports by default: the six rigid parts flat on the
// bed, exactly the gated parts (engraved, one colour), 10 mm apart in two columns of three,
// so one STL splits in the slicer into six objects (the owner's import of the old default,
// the posed tag, split into only three, its touching parts welded into one). 10 mm clears
// a 6 mm mouse ear on each of two facing corners, or a 5 mm brim plus the README's 2 mm.
// The TPU bumper is its own print job and is not on it. The slider sits at the origin, in
// the same place as on the coupon, so ci.fusecheck's flexure zones split it here too.
pp_gap = 10;
module print_plate() {
    dx = tag_w + pp_gap;
    dy = tag_h + pp_gap;
    cells = [["number", 0, dy], ["slider", 0, 0], ["address", 0, -dy],
             ["shell", dx, dy], ["back", dx, 0], ["clip", dx, -dy]];
    // previewed in the body colour, rendered so the engraving reads (the print-plate camera);
    // exported, the parts exactly as gated
    for (c = cells) translate([c[1], c[2], 0])
        if ($preview) color(c_body) render(convexity = 8) to_bed(c[0]) printable(c[0]);
        else to_bed(c[0]) printable(c[0]);
}

// ---------------------------------------------------------------------------
// Fit and motion checks (ci.fitchecks / ci.kinematics). Each renders the
// INTERSECTION of parts that must not collide (or, for a control, must). In
// nominal mode the parts sit zx apart in depth, in stack order, so faces that
// merely touch (the stack is clamped front to back) never count.
// ---------------------------------------------------------------------------
function stack_i(name) = name == "shell" ? 0 : name == "slider" ? 1 : name == "number" ? 2 : name == "address" ? 3 : name == "back" ? 4 : 5;
module at(name) translate([0, 0, -stack_i(name) * zx]) children();
module nsolid(name) at(name) solid(name);
module with_kjam(v) { $kjam = v; children(); }
module no_teeth() { $noteeth = true; children(); }
module no_hooks() { $nohook = true; children(); }
module fit_stack(dx_number = 0) {
    pair() { nsolid("shell"); nsolid("slider"); }
    pair() { nsolid("shell"); translate([dx_number, 0, 0]) nsolid("number"); }
    pair() { nsolid("shell"); nsolid("address"); }
    pair() { nsolid("shell"); nsolid("back"); }
    pair() { nsolid("slider"); nsolid("number"); }
    pair() { nsolid("number"); nsolid("address"); }
    pair() { nsolid("number"); nsolid("back"); }
    pair() { nsolid("address"); nsolid("back"); }
    pair() { nsolid("back"); nsolid("clip"); }
}
module fit_ink(dx = 0) {
    for (name = ["shell", "slider", "number", "address"]) {
        // no ink hangs outside the part it colours
        // (the tab's colour is a region, not a drawing: it is clipped by the tab itself)
        difference() {
            for (c = INK_COLOURS) if (!(name == "address" && c == "orange")) translate([dx, 0, 0]) ink(name, c, 0);
            solid(name);
        }
        // no two colours claim the same volume
        for (a = [0 : len(INK_COLOURS) - 2], b = [a + 1 : len(INK_COLOURS) - 1])
            pair() { ink(name, INK_COLOURS[a], 0); ink(name, INK_COLOURS[b], 0); }
    }
}
// the door (rigid part only: bar, pad, stem) at opening s against everything fixed around it
module kin_door(s) {
    pair() {
        at("slider") translate([0, s, 0]) door_solid();
        union() { at("slider") frame_solid(); nsolid("shell"); nsolid("number"); }
    }
}
module kin_card(bumps) {
    p = pull * card_out;
    pair() {
        at("address") translate([0, -p, 0]) address_solid(bumps);
        union() { nsolid("number"); nsolid("shell"); nsolid("back"); }
    }
}

// What a reader sees, looking square-on at the front (2D, extruded 1 mm so the
// fit gate has facets to count). digits_seen(s) is the part of the phone
// number that shows through the window with the door slid up by s, and
// digits_hidden(s) the part of it that does not. address_out(p) is the part of
// the address lines that is clear of the tag's outline with the card pulled
// out by p, and address_in(p) the part still behind the tag and its bumper.
module digits_seen(s) linear_extrude(1) difference() {
    intersection() { phone_2d(); window_2d(); }
    translate([0, s]) door_bar_2d();
}
module digits_hidden(s) linear_extrude(1) difference() {
    phone_2d();
    difference() { window_2d(); translate([0, s]) door_bar_2d(); }
}
module address_out(p) linear_extrude(1) difference() { translate([0, -p]) address_lines_2d(); outline_2d(); }
module address_in(p) linear_extrude(1) intersection() { translate([0, -p]) address_lines_2d(); offset(r = band_t) outline_2d(); }

// ---------------------------------------------------------------------------
// Dispatcher
// ---------------------------------------------------------------------------
module main() {
    // the assembly previews in colour; exported, it is the print plate (the engraved,
    // one-colour posed tag, a picture, is part = "posed")
    if (part == "assembly") { if ($preview) assembly(); else print_plate(); }
    else if (part == "print-plate") print_plate();
    else if (part == "exploded") assembly(9);
    else if (part == "cutaway") assembly(0, cut_x = -4);
    else if (part == "plate") plate_view();
    else if (part == "posed") posed();
    // printable parts (ci.parts); the colour only shows in a preview
    else if (part == "shell") color(c_body) to_bed("shell") printable("shell");
    else if (part == "slider") color(c_act) to_bed("slider") printable("slider");
    else if (part == "number") color(c_ink) to_bed("number") printable("number");
    else if (part == "address") color(c_ink) to_bed("address") printable("address");
    else if (part == "back") color(c_body) to_bed("back") printable("back");
    else if (part == "clip") color(c_body) to_bed("clip") printable("clip");
    else if (part == "bumper") color(c_tpu) to_bed("bumper") printable("bumper");
    else if (part == "coupon") coupon();
    // a picture only: the coupon's slider in its tray with the door parked where this file
    // says it parks, printed exactly (door_park at pad_squeeze), for the park-gauge camera
    else if (part == "coupon-gauge") {
        color(c_body) coupon_tray();
        color(c_act) translate([0, 0, face_t + d_card0 + zx]) slider_solid(door_park(pad_squeeze));
    }
    // a picture only: the same, seen from above with the notches' cut faces drawn white,
    // for the camera that sights the door bar's edge into both notches at once
    else if (part == "coupon-gauge-sight") {
        coupon_tray(ink = "white");
        color(c_act) translate([0, 0, face_t + d_card0 + zx]) slider_solid(door_park(pad_squeeze));
    }
    // colour bodies: import a part's bodies together as ONE multi-part object
    else if (part == "shell-teal") to_bed("shell") body_base("shell");
    else if (part == "shell-white") to_bed("shell") body_ink("shell", "white");
    else if (part == "slider-orange") to_bed("slider") body_base("slider");
    else if (part == "slider-white") to_bed("slider") body_ink("slider", "white");
    else if (part == "number-white") to_bed("number") body_base("number");
    else if (part == "number-black") to_bed("number") body_ink("number", "black");
    else if (part == "number-orange") to_bed("number") body_ink("number", "orange");
    else if (part == "address-white") to_bed("address") body_base("address");
    else if (part == "address-black") to_bed("address") body_ink("address", "black");
    else if (part == "address-orange") to_bed("address") body_ink("address", "orange");
    // fuse-check control
    else if (part == "fused") to_bed("slider") fused_slider();
    // fit checks
    else if (part == "fit-stack") with_nom(1) fit_stack();
    else if (part == "fit-stack-ctrl") with_nom(1) fit_stack(dx_number = 0.4);
    else if (part == "fit-pads") with_nom(2) pair() { solid("shell"); translate([0, 0, -zx]) frame_solid(); }
    else if (part == "fit-door-max") with_nom(1) kin_door(s_max - 0.05);
    // the coupon's slider in its tray (the tray's key pins included), the right way round and turned end for end
    else if (part == "fit-tray") with_nom(1) pair() { coupon_tray(); translate([0, 0, face_t + d_card0 + zx]) slider_solid(); }
    else if (part == "fit-tray-ctrl") with_nom(1) pair() { coupon_tray(); translate([0, tag_h, face_t + d_card0 + zx]) rotate(180) slider_solid(); }
    // every coupon label leaves 0.55 mm or more of its piece behind it (the label run on that far, minus the piece) ...
    else if (part == "fit-coupon-labels") {
        for (n = ["number", "address", "back", "clip", "slider"]) difference() { coupon_label(n, 0.55, 0.05); coupon_piece(n); }
        difference() { translate([0, 0, 0.05]) linear_extrude(inlay_t + 0.5) coupon_tray_label_2d(); coupon_tray(label = false); }
    }
    // ... and run on right through, it comes out the other side
    else if (part == "fit-coupon-labels-ctrl")
        for (n = ["number", "address", "back", "clip", "slider"]) difference() { coupon_label(n, 30, 0.05); coupon_piece(n); }
    else if (part == "fit-door-over") with_nom(1) kin_door(s_max + 0.2);
    else if (part == "fit-captive") with_nom(1) pair() { nsolid("number"); at("address") translate([0, -pull - 1, 0]) address_solid(false); }
    else if (part == "fit-card-out") with_nom(1) pair() { union() { nsolid("number"); nsolid("shell"); nsolid("back"); } at("address") translate([0, -(pull - 0.02), 0]) address_solid(); }
    else if (part == "fit-latch") with_nom(1) pair() { nsolid("shell"); at("back") translate([0, -1, 0]) solid("back"); }
    else if (part == "fit-dovetail") with_nom(1) pair() { nsolid("shell"); translate([0, 0, -0.5]) solid("back"); }
    else if (part == "fit-back-slide") with_nom(1) for (k = [1 : 4]) pair() {
        union() { nsolid("shell"); nsolid("number"); nsolid("address"); }
        at("back") translate([0, -k * 4, 0]) no_teeth() solid("back");
    }
    else if (part == "fit-clip-lift") with_nom(1) pair() { nsolid("back"); at("clip") translate([0, 0, -0.5]) solid("clip"); }
    else if (part == "fit-clip-latch") with_nom(1) pair() { nsolid("back"); at("clip") translate([0.6, 0, 0]) solid("clip"); }
    else if (part == "fit-clip-in") with_nom(1) no_hooks() pair() { nsolid("back"); at("clip") translate([-(clip_play - 0.02), 0, 0]) solid("clip"); }
    else if (part == "fit-clip-in-ctrl") with_nom(1) no_hooks() pair() { nsolid("back"); at("clip") translate([-(clip_play + 0.05), 0, 0]) solid("clip"); }
    else if (part == "fit-ink") fit_ink();
    else if (part == "fit-ink-ctrl") fit_ink(dx = 30);
    // the privacy itself: closed, no part of a digit shows; from s_see up, no part of one is covered;
    // home, no address line is outside the tag; pulled to its stop, every line is clear of the bumper
    else if (part == "fit-number-hidden") digits_seen(0);
    else if (part == "fit-number-hidden-ctrl") digits_seen(s_see);
    else if (part == "fit-number-hidden-loose") digits_seen(door_rest(pad_lo));
    else if (part == "fit-number-shown") digits_hidden(s_see);
    else if (part == "fit-number-shown-ctrl") digits_hidden(0);
    else if (part == "fit-address-hidden") address_out(0);
    else if (part == "fit-address-hidden-ctrl") address_out(pull);
    else if (part == "fit-address-shown") address_in(pull);
    else if (part == "fit-address-shown-ctrl") address_in(0);
    // motion checks, swept by door_open / card_out
    else if (part == "kin-door") with_nom(1) kin_door(s_max * door_open);
    else if (part == "kin-door-jam") with_nom(1) with_kjam(1.3) kin_door(s_max * door_open);
    else if (part == "kin-card") with_nom(1) kin_card(false);
    else if (part == "kin-card-detent") with_nom(1) kin_card(true);
    // the clip slides right out once its hooks are pressed clear (kin-clip); with them it stops within 4 mm (kin-clip-latch)
    else if (part == "kin-clip") with_nom(1) no_hooks() pair() { nsolid("back"); at("clip") translate([clip_travel * clip_out, 0, 0]) solid("clip"); }
    else if (part == "kin-clip-latch") with_nom(1) pair() { nsolid("back"); at("clip") translate([4 * clip_out, 0, 0]) solid("clip"); }
    else assert(false, str("Unknown part name: pick one from the list at the top of the file", " (got \"", part, "\")"));
}
main();
