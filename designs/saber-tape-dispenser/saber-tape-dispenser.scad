// saber-tape-dispenser — a desk tape dispenser shaped like a sci-fi sword
// hilt lying on a panelled slab. The roll drops into a well in the hilt's
// silver label section, the tape runs forward over a toothed blade on the
// emitter shroud, and the hilt pins to a ballasted base. Every part prints
// without supports and the whole thing goes together with printed pins:
// no glue, no screws.
// Requirements and decisions: see NOTES.md next to this file.
// All dimensions in millimeters.
//
// Frames. Assembly: X along the hilt from the pommel end face (X = 0) toward
// the emitter, Y from the front (the label side, -Y) to the back, Z up from
// the desk. Hilt frame, used by every part threaded on the tube: z along the
// axis from the pommel end face, y up, x toward the back. alpha is the angle
// round the axis: 0 front, 90 top, 180 back, 270 underside.

/* [Part] */
// What to render: the assembled preview, a printable part or print set, the
// print-this-first coupon, or a boolean fit proof (ci.fitchecks, never
// printed). Sets: spool = hub + hub pin, silver-trim = bolt + its dowel +
// bubbles + stud + 2 rivets, black-trim = lever + button + emitter disc, base-pins = 2 pins.
part = "assembly"; // [assembly, cutaway, kit, kit-clearance, core, grip, clamp, shroud, liner, blade, base, cover, spool, silver-trim, black-trim, base-pins, hub, hub-pin, bolt, dowel, bubbles, stud, rivet, lever, button, emitter, base-pin, coupon, fit-sleeves, fit-sleeves-ctrl, fit-liner, fit-liner-ctrl, fit-liner-fwd-ctrl, fit-roll, fit-roll-ctrl, fit-spool, fit-spool-ctrl, fit-spool-drop, fit-spool-drop-ctrl, fit-blade, fit-blade-ctrl, fit-blade-back-ctrl, fit-blade-fwd-ctrl, fit-blade-in, fit-blade-in-ctrl, fit-base, fit-base-ctrl, fit-base-cover-ctrl, fit-trims, fit-trims-ctrl]

/* [Tape roll] */
// Tape width (mm). 19.05 = 3/4 in.
tape_w = 19.05;
// Bore of the roll's cardboard core (mm). 25.4 = the common 1 in core.
core_id = 25.4;
// Largest roll the well takes (mm). A 3/4 in x 1000 in roll is about 53;
// the 30 yd roll a commercial dispenser ships with is about 47.
roll_od_max = 55;

/* [Hilt] */
// Tube diameter: the silver label section and the tube under the grip (mm).
// Every radius round it (sleeves, pommel ring, shroud, cutter) follows with
// the same wall thicknesses; the lengths below do not. The photos put it at
// 47.8 +/- 5 %; 44.4 keeps the hilt near the published 9 in. Above 45.4,
// raise axis_h too (the render names the value: 46 -> 29.8, 47.8 -> 30.7).
label_d = 44.4;
// Tube wall (mm).
wall = 2.4;
// Knurled end ring, from the pommel end face (mm).
pommel_l = 9;
// Ribbed neck in front of the ring (mm).
neck_l = 17;
// Grip: knurled ring to the collar ring (mm).
grip_l = 88;
// Collar ring between the fins and the clamp (mm).
collar_l = 3;
// Black clamp band (mm).
clamp_l = 35.5;
// Exposed silver label section (mm). The roll well lives here.
label_l = 50.5;
// Emitter shroud, rear face to the tip of its rim (mm).
shroud_l = 37;
// Emitter rim: how far its front (label-side) lip is cut back from the back
// lip (mm). The back lip is the long one, as on the original. 19 to 20.5:
// less, and a torn tape lays on the rim; more, and the cut reaches the flare.
rim_cut = 20;

/* [Base] */
// Length along the hilt (mm). Fits a 250 x 210 bed lengthwise.
base_l = 210;
// Depth, front to back (mm). 88.9 = 3.5 in.
base_w = 88.9;
// Height of the slab (mm). 11.5 or more: the feet's tenons must clear the cover.
base_h = 14;
// Hilt axis above the top of the base (mm).
axis_h = 29.5;
// Hilt axis behind the base's centre line (mm).
hilt_y = 4;
// Pommel end face to the base's end (mm): the hilt overhangs both ends.
base_x0 = 6;

/* [Fits] */
// Radial clearance of the sleeves (grip, clamp, shroud) on the tube (mm).
// Tune on the coupon: the ring should slide on without rattling.
sleeve_clear = 0.15;
// Clearance of the liner in the well slot, each side (mm).
liner_clear = 0.15;
// Spool stub in its seat, on diameter (mm).
stub_clear = 0.4;
// Hub-pin socket oversize on diameter (mm). 0 prints a press fit on most
// printers; tune on the coupon.
hub_pin_fit = 0;
// The trim pins in their holes in the lever, the bolt and the clamp (the
// rivets, the button, the dowel), on diameter, and the bubbles strip in its
// groove, on each side (mm). Tune on the coupon's rivet tab.
trim_fit = 0.1;
// The stud's hole through the shroud's pad and collar, and the front rivet's
// blind hole in the pad, on diameter (mm). Those holes print lying on their
// side, which prints a little differently from a hole standing up: tune on
// the coupon's block, which carries the stud's hole.
side_fit = 0.1;
// Foot tenons in their base sockets, each side (mm).
foot_clear = 0.3;
// Base pins in the base's holes, on diameter (mm). The tenon holes take
// them snug (0.1).
pin_clear = 0.4;
// Blade in its channel, each face (mm).
blade_clear = 0.15;
// How far each of the blade's two catches stands into the wall of its
// groove (mm). The catches ride on sprung arms and click into notches when
// the blade is home, so it can't slide back out. Raise it if the blade
// slides back; lower it if it won't click in. 0.1 to 0.5; the blade is a
// 6-minute reprint, and any blade fits any shroud.
blade_snap = 0.35;

/* [Preview] */
// Draw a tape roll and its tape on the assembled preview, to see how the
// tape runs. Leave it off for any file you export: they are not parts.
show_roll = false;
// Outer diameter of the roll shown (mm).
roll_od_shown = 50;

/* [Quality] */
// Curve resolution. Production 96; drop to 48 while iterating.
$fn = 96;

/* [Hidden] */
r_t = label_d / 2;     // tube radius: the radii below are offsets from it
eps = 0.01;
ov = 0.4;              // overlap of unioned solids
ef = 0.6;              // 45 degree relief on bed-face edges that lead a fit
bed_ch = 0.6;          // 45 degree chamfer on outside bed edges

// tube and shoulders
sp_step = 1.0;         // shoulder the shroud seats on
spigot_l = 12;         // tube inside the shroud collar
bore_z0 = 3;           // solid end plate under the bore
fin_gap = 2;           // fins stop this far short of the knurled ring

// pommel, neck, fins
r_knurl = r_t + 4.8; knurl_h = 0.7; knurl_n = 80;
r_neck = r_t + 2.4; neck_groove = 0.9; neck_grooves = 5;
fin_n = 6; fin_w = 12; flange_t = 2.2; web_w = 4.5; r_fin = r_t + 6.3;
r_collar = r_t + 4.3;

// clamp and control box
r_clamp = r_t + 2.2; r_bead = r_t + 3.0; bead_l = 2.7;
box_front = r_t + 12.25; box_top = 11.3; box_bot = -11.0; box_riser = 0.7; box_ledge = 3.7; box_l = 33.3;

// shroud, cup and cutter tower
r_col = r_t + 2.8; col_l = 10.5; r_cup = r_t + 5.3; cup_wall = 2.2; flare_deg = 40;
tower_w = 27; tower_l = 19; teeth_y = r_t + 13.8; land_deg = 10; cheek_h = 1.5; bar_l = 3;
land_w = 21.4; groove_d = 1.2; blade_t = 2.0; teeth_out = 1.6; funnel = 0.8;
tooth_pitch = 1.8; tooth_deg = 60;
// blade catches: an arm along each ear, freed by a slit from the tail, with
// a bump that clicks into a notch in the groove's wall
snap_w = 1.2; snap_slit = 1.0; snap_l = 14; snap_from_tail = 3;
// the largest catch blade_snap allows: every notch is cut for it, so a blade
// reprinted at any blade_snap still fits the shroud you have
snap_max = 0.5;
// the blade slides this far forward from where it is drawn to its stop:
// the ears' chamfers sit 0.2 + 0.2 * 1.3 behind the grooves' sloped ends
blade_play = 0.46;
disc_t = 2.0;

// roll station
roll_side = 1.0;       // roll to liner wall, each side
roll_end_gap = 1.5;    // full roll to liner end wall
roll_floor_gap = 0.8;  // full roll's lower corners to the bore
liner_wall = 1.6; liner_tuck = 2; hook_min = 7; tongue_l = 8; ear_l = 3; ear_rise = 1.3;
stub_d = 6;
hub_grip = 0.4; hub_arms = 6; hub_arm_t = 1.2; hub_sweep = 75; hub_lead = 1.2;
hub_barrel_r = 7.2; hub_socket_l = 8;

// feet, base, cover, pins
tenon_d = 9;           // tenon depth into the base
pin_depth = 5;         // base pin below the base's top face
base_pin_d = 4; base_pin_l = 22;
top_t = 2.4; base_wall = 3.6; skin = 1.6; cover_t = 2.0; cover_gap = 0.2; rib_t = 1.6;
groove_w = 1.0;         // panel-line groove width (V, 0.6 deep)
// per foot: [front of the tenon (hilt z), tenon along z, tenon across, foot along z, foot across, radius it hangs from]
// clamp and shroud tenons differ in both directions so they only go in one way round
function feet() = [[z_clamp0, 11, 12, 15, 18, r_clamp], [z_s, 9, 14, 13, 20, r_col]];

// trims
bolt_flange_d = 9.0; bolt_flange_t = 1.2; bolt_head_d = 5.8; bolt_head_h = 4.5; dowel_d = 2.5; dowel_l = 3.6;
bub_n = 5; bub_d = 6.2; bub_top = 6.3; bub_bot = 8.3; bub_t = 1.2;
stud_d = 6; stud_head_d = 10.7; stud_head_h = 6;
rivet_d = 3; rivet_head_d = 7.8; rivet_head_h = 1.6; rivet_l = 4.0;
lever_w0 = 14.9; lever_w1 = 17.7; lever_t = 2.5;
btn_d = 7; btn_ring_d = 10.4;

// Derived -------------------------------------------------------------------
r_b = r_t - wall;                        // bore radius
r_sp = r_t - sp_step;                    // spigot radius
r_in = r_t + sleeve_clear;               // sleeve bore radius
z_fin0 = pommel_l + fin_gap;
z_neck1 = pommel_l + neck_l;
z_collar0 = pommel_l + grip_l;
z_clamp0 = z_collar0 + collar_l;
z_label0 = z_clamp0 + clamp_l;
z_s = z_label0 + label_l;                // shroud rear face = tube shoulder
z_core1 = z_s + spigot_l;                // front end of the tube
z_tip = z_s + shroud_l;                  // overall length of the hilt
z_led = z_core1 + 0.6;                   // ledge the emitter disc sits on
fin_angles = [for (i = [0 : fin_n - 1]) 30 + i * 360 / fin_n];
axis_z = base_h + axis_h;

liner_in_w = tape_w + 2 * roll_side;
liner_w = liner_in_w + 2 * liner_wall;
well_w = liner_w + 2 * liner_clear;
y_rim = sqrt(pow(r_t, 2) - pow(liner_w / 2, 2));               // liner rim: corners flush with the tube
y_lbot = -sqrt(pow(r_b - 0.3, 2) - pow(liner_w / 2, 2));       // liner underside: corners 0.3 off the bore
tongue_top = sqrt(pow(r_sp + sleeve_clear - 0.3, 2) - pow(liner_w / 2, 2));
ear_top = sqrt(pow(r_t + ear_rise, 2) - pow(liner_w / 2, 2));
axle_y = roll_od_max / 2 - sqrt(pow(r_b - roll_floor_gap, 2) - pow(liner_in_w / 2, 2));
z_lin1 = z_s - liner_clear;                                    // liner front wall, outer face
z_seat = z_lin1 - liner_wall - roll_end_gap - roll_od_max / 2; // spool axle, seated
liner_h = y_rim - y_lbot;                                      // liner rim above its underside
seat_sw = stub_d + stub_clear;                                 // seat channel width
seat_roof = axle_y - y_lbot - (seat_sw / 2) * tan(50) + (seat_sw / 2) / cos(50); // roof meets the seat's front wall
// How far the stubs roll forward from the drop channel to the seat. The seat's
// 50 degree roof leans back over the channel, further the lower the axle sits
// (a smaller roll, narrower tape or a fatter tube), so the channel is moved
// back far enough that it is still a full seat_sw wide at the rim, plus 0.3.
hook = max(hook_min, (liner_h - seat_roof) / tan(50) + 0.3);
z_lin_in0 = z_seat - hook - roll_od_max / 2 - roll_end_gap;    // liner rear wall, inner face
z_lin0 = z_lin_in0 - liner_wall - liner_tuck;                  // liner rear face, under the clamp ring
z_notch0 = z_lin_in0 - 0.3;                                    // rear end of the clamp's notch
z_well0 = z_lin0 - 0.3;                                        // rear end of the slot in the tube
hub_l = liner_in_w - 0.6;
stub_l = liner_wall + (liner_in_w - hub_l) / 2;
tape_float = (liner_in_w - tape_w) / 2;                        // how far off centre the roll can sit
n_teeth = floor((land_w - 0.4) / tooth_pitch);

// tower land: y of the blade's top face at hilt z
function land_y(z) = teeth_y + (z_s + tower_l + teeth_out - z) * tan(land_deg);

// back trim stations
x_lev = r_cup + 0.5;                    // lever inner face
x_lev_out = x_lev + lever_t;
z_lev0 = z_label0 + 9.3;
lever_l = z_s + 18.8 - z_lev0;          // front end tied to the shroud, like the front rivet
z_pin = z_s + 4.2;                      // stud: the shroud's retention pin
z_r1 = z_lev0 + 4.5;
z_r2 = z_s + 14.5;
z_btn = z_label0 + 27.9;
z_bolt = z_label0 - 18;
// the bolt's flange sits on the box top, just clear of where the clamp band
// rises out of it
x_bolt = -(sqrt(pow(r_clamp, 2) - pow(box_top, 2)) + 0.15 + bolt_flange_d / 2);

rim_slant = atan(rim_cut / (2 * r_cup));   // the rim plane's tilt, pivoting on the back lip

// Tear stroke: the steepest a torn tape can be pulled down off the teeth
// before it lays on the cup's rim, at hilt x across the tape (degrees). The
// minimum can fall inside the tape, not at an edge, and the roll can sit
// tape_float off centre either way, so it is sampled across that whole span.
z_teeth = z_s + tower_l + teeth_out;
function tear_at(x, rc) = atan2(teeth_y - sqrt(pow(r_cup, 2) - pow(x, 2)),
                               z_tip - (r_cup - x) * rc / (2 * r_cup) - z_teeth);
function tear_deg(x) = tear_at(x, rim_cut);
tear_span = tape_w / 2 + tape_float;
tear_min = min([for (i = [0 : 400]) tear_deg(-tear_span + i * tear_span / 200)]);
// the deepest rim_cut that still clears the shroud's flare, and its tear
// stroke, for a hilt whose tip is at zt; a shorter shroud always tears steeper
shroud_min = col_l + (r_cup - r_col) / tan(flare_deg) + 3;   // shortest shroud with room for a rim cut
function rc_max_at(zt) = zt - z_s - shroud_min;
function best_at(zt) = min([for (i = [0 : 400]) let (x = -tear_span + i * tear_span / 200)
    atan2(teeth_y - sqrt(pow(r_cup, 2) - pow(x, 2)), zt - (r_cup - x) * rc_max_at(zt) / (2 * r_cup) - z_teeth)]);
rim_cut_max = rc_max_at(z_tip);
tear_best = best_at(z_tip);
// only searched when the shroud is too long: the longest shroud_l that works
shroud_fits = tear_best >= 45 || shroud_l <= shroud_min ? [shroud_l]
    : [for (k = [1 : ceil((shroud_l - shroud_min) * 10)]) let (sl = floor(shroud_l * 10) / 10 - 0.1 * k)
          if (sl >= shroud_min && best_at(z_s + sl) >= 45) sl];
// and when the rim is cut too shallow, the shallowest cut that works
function tear_min_at(rc) = min([for (i = [0 : 400]) tear_at(-tear_span + i * tear_span / 200, rc)]);
function first_rc(rc) = rc > rim_cut_max + 1e-6 ? undef : tear_min_at(rc) >= 45 ? rc : first_rc(rc + 0.01);

echo(str("hilt ", z_tip, " long, tube ", z_core1, " tall in print; axle ", axle_y,
         " above the axis; full roll top ", axle_y + roll_od_max / 2, "; overall height ",
         axis_z + land_y(z_s) + cheek_h, "; tear stroke ", tear_min, " deg"));

// remedies the messages name, rounded the safe way to 0.01 mm
function r_up(x) = ceil(x * 100 - 1e-6) / 100;
function r_dn(x) = floor(x * 100 + 1e-6) / 100;
function r_grid(x) = ceil(x * 2 - 1e-6) / 2;          // up, onto the 0.5 mm station grid
// B. the clamp and the shroud print translated down by these stations; off a
// 0.5 mm grid the bed plane lands a hair off z = 0 and the part exports open
function on_grid(z) = abs(z * 2 - round(z * 2)) < 1e-6;
assert(on_grid(z_clamp0) && on_grid(z_s), str("keep pommel_l, grip_l, collar_l, clamp_l and label_l to ",
       "multiples of 0.5 mm: the clamp and the shroud print from those stations"));
assert(wall >= 2.0, "wall under 2.0 mm thins the vent recesses' floors and the spigot under 0.8 mm");
assert((neck_l - fin_gap) / (neck_grooves + 1) >= 2 * neck_groove + 0.1,
       str("the neck's grooves overlap: neck_l at least ", fin_gap + (neck_grooves + 1) * (2 * neck_groove + 0.1)));
assert(clamp_l >= box_l + 0.2, str("the control box (", box_l, " mm) runs past the clamp band into the tube: clamp_l at least ",
       r_grid(box_l + 0.2)));
assert(z_core1 <= 198, str("the tube prints ", z_core1, " mm tall; keep it under 198 (the slicer's 200 mm limit): shorten grip_l, ",
       "or the other sections, by ", r_grid(z_core1 - 198)));
assert(z_well0 >= z_clamp0 + 12, str("the roll well leaves only ", z_well0 - z_clamp0,
       " mm of clamp ring behind it (12 needed): lower roll_od_max, or lengthen label_l and shorten grip_l as much"));
// compared with a hair of slack: the value the message names must pass
assert(r_fin <= axis_h - 0.5 + 1e-6 && r_knurl <= axis_h - 1 + 1e-6 && r_cup <= axis_h - 1 + 1e-6,
       str("a fin, the knurled ring or the emitter cup reaches the base: raise axis_h to ",
           r_up(max(r_fin + 0.5, r_knurl + 1, r_cup + 1))));
assert(teeth_y >= r_cup + 2, "the blade sits too low over the emitter cup");
assert(blade_snap >= 0.1 - 1e-6 && blade_snap <= snap_max + 1e-6, "blade_snap from 0.1 to 0.5: under it the catches barely hold, over it their arms bend past what PLA takes again and again");
assert(tower_w / 2 - (land_w / 2 + groove_d + snap_max + blade_clear) >= 0.8 - 1e-6,
    str("the catches' notches leave under 0.8 mm of tower wall: blade_clear at most ", r_dn(tower_w / 2 - land_w / 2 - groove_d - snap_max - 0.8)));
assert(base_l <= 248 && base_w <= 208, "the base no longer fits a 250 x 210 bed");
// the long panel lines either side of the sockets leave a 0.8 mm land, the
// feature floor, between their grooves and the sockets' chamfered mouths, on
// the top face (the face on the bed in print): there the groove is groove_w
// wide and the mouth chamfer 0.6 mm
let (sy = max([for (f = feet()) f[2]]) / 2 + foot_clear + 0.6, land = groove_w / 2 + 0.8,
     w_min = max(2 * (32 + land - (hilt_y - sy)), 2 * (18 + land + hilt_y + sy)))
    assert(base_w >= w_min - 1e-6, str("the base's panel lines come within 0.8 mm of the feet's sockets: base_w at least ", r_up(w_min)));
assert(base_h - tenon_d >= cover_t + 0.5, str("the feet's tenons reach the cover: raise base_h to ",
       tenon_d + cover_t + 0.5));
assert(pin_clear <= 0.8, "pin_clear over 0.8 mm: the base pins' heads would sit on under 0.1 mm a side of their holes' rim");
assert(base_x0 + 5 < z_clamp0 && z_s + 14 < base_x0 + base_l - 5, "a foot falls off the end of the base");
assert(axle_y - roll_od_max / 2 > -r_b, "the roll does not fit the bore");
assert(roll_od_max >= core_id + 8, str("roll_od_max is smaller than the core: raise roll_od_max to ", core_id + 8,
       ", or lower core_id to ", roll_od_max - 8));
assert(core_id / 2 - hub_barrel_r >= 3 - 1e-6, str("a core under ", 2 * (hub_barrel_r + 3),
       " mm leaves the hub's spring arms too short to grip"));
assert(hub_l >= hub_socket_l + 1, str("tape narrower than ", tape_w + hub_socket_l + 1 - hub_l,
       " mm makes the hub shorter than its pin's socket"));
assert(tape_w + 2 * tape_float + 0.25 <= land_w, str("tape wider than ", land_w - 0.25 - 2 * tape_float,
       " mm can rub the cutter's cheeks"));
assert(tape_w <= n_teeth * tooth_pitch, str("tape wider than ", n_teeth * tooth_pitch,
       " mm runs past the blade's teeth"));
assert(rim_cut_max >= 0, str("shroud_l under ", r_up(shroud_min), " leaves the emitter rim no room for its cut"));
assert(tear_best >= 45, str("no rim_cut gives a 45 degree tear and still clears the shroud's flare (the best is ",
       tear_best, " at ", r_dn(rim_cut_max), "): the rim sits too far forward of the teeth, so shorten shroud_l",
       len(shroud_fits) > 0 ? str(" to ", max(shroud_fits)) : ""));
assert(tear_min >= 45, str("the tape can only be torn ", tear_min,
       " degrees down before it lays on the emitter rim: raise rim_cut to ",
       tear_min >= 45 ? rim_cut : r_up(first_rc(ceil(rim_cut * 100) / 100)), " (up to ", r_dn(rim_cut_max), ")"));
assert(rim_cut <= rim_cut_max + 1e-6, str("the rim's front lip cuts into the shroud's flare: lower rim_cut to ",
       r_dn(rim_cut_max)));
// the button hangs off the label section and the stud off the shroud, so a
// short label section walks one into the other
assert(z_pin - stud_head_d / 2 - (z_btn + btn_ring_d / 2) >= 0.5, str("the lever's button reaches the stud's head: label_l at least ",
       r_grid(label_l - (z_pin - stud_head_d / 2 - (z_btn + btn_ring_d / 2)) + 0.5)));
assert(liner_h - seat_roof >= 1.5, str("the spool rides ", liner_h - seat_roof,
       " mm under the liner's rim, too high for its seats to hold it: raise label_d or lower roll_od_max"));

// ---- helpers ---------------------------------------------------------------
// Place a part modelled in the hilt frame into the assembly.
module hilt() translate([0, hilt_y, axis_z]) rotate([90, 0, 90]) children();

// Turn a feature modelled along +x to the hilt angle alpha.
module round_to(a) rotate([0, 0, 180 - a]) children();

// Sweep an (r, z) profile between two hilt angles.
module sector(pts, a0, a1) rotate([0, 0, 180 - a1]) rotate_extrude(angle = a1 - a0) polygon(pts);

// Prism from a profile drawn in (hilt z, hilt y), extruded across x, centred.
module zy_prism(pts, w) multmatrix([[0, 0, 1, 0], [0, 1, 0, 0], [1, 0, 0, 0], [0, 0, 0, 1]])
    linear_extrude(w, center = true) polygon(pts);

// 45 degree relief round a bore mouth of radius r in the plane z, opening
// toward dir (+1 or -1). It starts inside the bore so it never shares a
// surface with it.
module bore_relief(r, z, dir = 1)
    translate([0, 0, z]) scale([1, 1, dir])
        translate([0, 0, -ef - 0.3]) cylinder(r1 = r - 0.3, r2 = r + ef + 0.25, h = ef + 0.55);

// Teardrop hole for a horizontal axis: axis along local y, roof toward +z.
// The roof flanks are 50 degrees from horizontal, not 45: an exact 45 is a
// coin-flip for the overhang check.
module td_hole(d, l) rotate([90, 0, 0]) linear_extrude(l, center = true) {
    r = d / 2; a = 40;
    circle(r = r);
    polygon([[r * cos(a) * 0.99, r * sin(a) * 0.99], [0, r / cos(50)], [-r * cos(a) * 0.99, r * sin(a) * 0.99]]);
}
// Axis along hilt x (front to back), roof toward +z: a horizontal hole in a
// part that prints with the hilt axis vertical.
module x_hole(d, x0, x1, z) translate([(x0 + x1) / 2, 0, z]) rotate([0, 0, 90]) td_hole(d, x1 - x0);
// Hole for a trim pin of diameter d, depth deep from a face on the bed, with
// the bed relief: trim_fit over the pin.
module trim_hole(d, deep) {
    translate([0, 0, -1]) cylinder(d = d + trim_fit, h = deep + 1);
    bore_relief((d + trim_fit) / 2, 0, -1);
}

// V groove and cone dimple of width w for a face that prints on the bed:
// 50 degree walls, so nothing to bridge and nothing a slicer will support.
module v_ring(r, w = 1.2) {
    hw = w / 2 + 0.2 / tan(50);
    rotate_extrude() polygon([[r - hw, -0.2], [r + hw, -0.2], [r, hw * tan(50) - 0.2]]);
}
module v_dot(w = 2.0) let (r1 = w / 2 + 0.2 / tan(50))
    translate([0, 0, -0.2]) cylinder(r1 = r1, r2 = 0, h = r1 * tan(50), $fn = 24);


// ---- core: the silver tube with the pommel at its end ------------------------
// Prints standing on the pommel end face; every step shrinks upward.
module knurl() {
    r0 = r_knurl - knurl_h;
    pitch = 2 * PI * r0 / knurl_n;
    for (i = [0 : knurl_n - 1]) rotate([0, 0, i * 360 / knurl_n]) hull() {
        translate([r0 - ov, -0.36 * pitch, 1.0]) cube([ov, 0.72 * pitch, pommel_l - 2.0]);
        translate([r_knurl - 0.01, -0.15 * pitch, 1.0 + knurl_h]) cube([0.01, 0.3 * pitch, pommel_l - 2.0 - 2 * knurl_h]);
    }
}
module neck() {
    step = (z_neck1 - z_fin0) / (neck_grooves + 1);
    g = neck_groove;
    difference() {
        rotate_extrude() polygon(concat(
            [[r_t - ov, pommel_l - ov], [r_neck, pommel_l - ov]],
            [for (i = [1 : neck_grooves]) each [[r_neck, z_fin0 + i * step - g], [r_neck - g, z_fin0 + i * step], [r_neck, z_fin0 + i * step + g]]],
            [[r_neck, z_neck1 - 0.8], [r_neck - 0.8, z_neck1], [r_t - ov, z_neck1]]));
        // comb: one slot per fin, floored by the tube itself
        for (a = fin_angles) round_to(a)
            translate([r_t - 2, -(fin_w + 0.4) / 2, z_fin0]) cube([r_neck, fin_w + 0.4, neck_l]);
    }
}
module core() {
    r_pl = r_knurl - knurl_h;
    difference() {
        union() {
            cylinder(r = r_t, h = z_s);
            rotate_extrude() polygon([[r_t - ov, 0], [r_pl - bed_ch, 0], [r_pl, bed_ch],
                [r_pl, pommel_l - 0.6], [r_pl - 0.6, pommel_l], [r_t - ov, pommel_l]]);
            knurl();
            neck();
            translate([0, 0, z_s - ov]) hull() {
                cylinder(r = r_sp, h = spigot_l + ov - 0.8);
                cylinder(r = r_sp - 0.8, h = spigot_l + ov);
            }
        }
        translate([0, 0, bore_z0]) cylinder(r = r_b, h = z_core1);
        // roll well: a slot from its flat rear end out through the front end
        translate([-well_w / 2, 0, z_well0]) cube([well_w, r_t + 10, z_core1]);
        // blank label panel (the original's sticker), top edge 45 degrees
        sector([[r_t - 0.4, z_label0 + 2.9], [r_t + 1, z_label0 + 2.9], [r_t + 1, z_s - 1.9 + 1.4], [r_t - 0.4, z_s - 1.9]], 20.9, 54.8);
        // two vent slots, blind
        for (dz = [7.2, 17.7])
            sector([[r_t - 1.2, z_s - dz - 2.15], [r_t + 1, z_s - dz - 2.15], [r_t + 1, z_s - dz + 2.15 + 2.2], [r_t - 1.2, z_s - dz + 2.15]], -17.6, 13.6);
        // stud hole: pins the shroud
        x_hole(stud_d + 0.6, r_b - 2, r_sp + 1, z_pin);
        // end-face art, on the bed: two rings, eight holes on each, one centre
        v_ring(12.4); v_ring(6.6);
        for (i = [0 : 7]) {
            rotate([0, 0, i * 45]) translate([12.4, 0, 0]) v_dot();
            rotate([0, 0, i * 45 + 22.5]) translate([6.6, 0, 0]) v_dot(1.8);
        }
        v_dot(2.4);
    }
}

// ---- grip: collar ring and six fins, black ------------------------------------
// The fins are inverted-T rails; their pommel ends slide into the neck's comb.
// Prints standing on the collar's front face.
module fin() {
    x_ft = r_in + flange_t;
    wr = r_fin - (r_collar - 0.3);
    z0 = z_fin0 + 0.4;
    translate([r_in - 3, -fin_w / 2, z0]) cube([3 + flange_t, fin_w, z_collar0 - z0 + ov]);
    rotate([90, 0, 0]) linear_extrude(web_w, center = true) polygon([
        [x_ft - ov, z0 + 0.2], [r_fin - 0.8, z0 + 0.2], [r_fin, z0 + 1.0], [r_fin, z_collar0 - wr],
        [r_collar - 0.3, z_collar0], [r_collar - 0.3, z_collar0 + ov], [x_ft - ov, z_collar0 + ov]]);
}
module grip() {
    difference() {
        union() {
            rotate_extrude() polygon([[r_in - 1, z_collar0], [r_collar - 0.7, z_collar0], [r_collar, z_collar0 + 0.7],
                [r_collar, z_clamp0 - 0.7], [r_collar - 0.7, z_clamp0], [r_in - 1, z_clamp0]]);
            for (a = fin_angles) round_to(a) fin();
        }
        translate([0, 0, z_fin0 - 1]) cylinder(r = r_in, h = z_clamp0 - z_fin0 + 2);
        bore_relief(r_in, z_clamp0, 1);
    }
}
module grip_print() translate([0, 0, z_clamp0]) rotate([180, 0, 0]) grip();

// ---- feet: hang a sleeve on the base -------------------------------------------
// Block from the sleeve down to the base's top face, tenon into a socket, a
// snug cross hole for the base pin. Prints with its sleeve (axis vertical).
module foot(f) {
    z0 = f[0]; tz = f[1]; tx = f[2]; fl = f[3]; fw = f[4]; rr = f[5];
    translate([-fw / 2, -axis_h, z0]) cube([fw, axis_h - rr + 3, fl]);
    translate([-tx / 2, -axis_h - tenon_d, z0]) cube([tx, tenon_d + ov, tz]);
}
// The pin hole sits at pin_depth under the shoulder; x_hole works in the
// x-z plane, so lift it to its height first.
module foot_hole(f) translate([0, -axis_h - pin_depth, 0]) x_hole(base_pin_d + 0.1, -f[2] / 2 - 1, f[2] / 2 + 1, f[0] + f[1] / 2);

// ---- clamp: band with the control box, black ------------------------------------
module box_2d() {
    hull() {
        translate([-box_front + 2, box_bot + 2]) circle(r = 2, $fn = 24);
        translate([-(r_t - 1.7), box_bot]) square([1, 1]);
        translate([-box_front, box_top - box_riser - 1]) square([1, 1]);
        translate([-(r_t - 1.7), box_top - box_riser - 1]) square([1, 1]);
    }
    translate([-(box_front - box_ledge), box_top - box_riser - 1]) square([box_front - box_ledge - (r_t - 2.7), box_riser + 1]);
}
// Dovetail groove for the bubbles strip in the box face, in the hilt's x-y
// plane: narrow at the face, wide at the bottom, trim_fit all round.
module bub_groove_2d() {
    s = (bub_bot - bub_top) / 2 / bub_t;
    m = bub_top / 2 + trim_fit;              // half-width at the face
    d = bub_t + trim_fit;                    // depth
    polygon([[-box_front - 0.5, -(m - 0.5 * s)], [-box_front + d, -(m + d * s)],
             [-box_front + d, m + d * s], [-box_front - 0.5, m - 0.5 * s]]);
}
module clamp() {
    zb0 = z_label0 - bead_l;
    difference() {
        union() {
            // half a facet round, so no vertex of the band lands on a box plane
            // at a round diameter (label_d = 42 put one exactly on box_top)
            rotate([0, 0, 180 / $fn]) rotate_extrude() polygon([[r_in - 1, z_clamp0], [r_clamp - bed_ch, z_clamp0], [r_clamp, z_clamp0 + bed_ch],
                [r_clamp, zb0 - (r_bead - r_clamp)], [r_bead, zb0], [r_bead, z_label0 - 0.6],
                [r_bead - 0.6, z_label0], [r_in - 1, z_label0]]);
            translate([0, 0, z_clamp0]) linear_extrude(box_l) box_2d();
            foot(feet()[0]);
        }
        translate([0, 0, z_clamp0 - 1]) cylinder(r = r_in, h = clamp_l + 2);
        bore_relief(r_in, z_clamp0, -1);
        // the roll well continues into the clamp, open on top
        translate([-(well_w + 0.6) / 2, 0, z_notch0]) cube([well_w + 0.6, r_bead + 5, clamp_l]);
        // dovetail groove for the bubbles strip, open at the box's fore end
        translate([0, 0, z_clamp0 + 1.5]) linear_extrude(box_l) bub_groove_2d();
        foot_hole(feet()[0]);
        // blind hole for the bolt's dowel, in the box's top face
        translate([x_bolt, box_top, z_bolt]) td_hole(dowel_d + trim_fit, 2 * (dowel_l / 2 + 0.3));
    }
}
module clamp_print() translate([0, 0, -z_clamp0]) clamp();

// ---- shroud: emitter cup and cutter tower, black -----------------------------------
module land_frame() translate([0, land_y(z_s + tower_l), z_s + tower_l]) rotate([land_deg, 0, 0]) children();
// The blade's channel through the tower and the cheek grooves its ears ride
// in, in the land frame. Both open through the shroud's rear (bed) face.
module blade_slot() {
    translate([-land_w / 2, -blade_t - blade_clear, -tower_l - 5])
        cube([land_w, blade_t + 2 * blade_clear, tower_l + 5 - 1.5]);
    // cheek grooves: their front ends slope back at 52 degrees so the
    // cheek above them prints without support
    for (m = [0, 1]) mirror([m, 0, 0]) translate([0, -blade_t - blade_clear, 0]) rotate([-90, 0, 0])
        linear_extrude(blade_t + 2 * blade_clear) polygon([
            [land_w / 2 - 0.1, tower_l + 5], [land_w / 2 + groove_d, tower_l + 5],
            [land_w / 2 + groove_d, 1.5 + groove_d * 1.3], [land_w / 2 - 0.1, 1.5 - 0.13]]);
}
// The slot's outline in the plane hilt z, and a relief round its mouth that
// opens toward the bed, so a squashed first layer cannot close the blade's
// way in. It rises 1 mm: the slot leans with the land, and 1 mm keeps both
// flanks steeper than 50 degrees.
module blade_mouth_2d(z) projection(cut = true) translate([0, 0, -z]) land_frame() blade_slot();
module blade_mouth_relief() hull() {
    translate([0, 0, z_s + 1]) linear_extrude(eps) blade_mouth_2d(z_s + 1);
    translate([0, 0, z_s - 1]) linear_extrude(1 + eps) offset(delta = ef) blade_mouth_2d(z_s);
}
module shroud() {
    flare_l = (r_cup - r_col) / tan(flare_deg);
    difference() {
        union() {
            // collar, flare and cup
            rotate_extrude() polygon([[r_sp - 1, z_s], [r_col - bed_ch, z_s], [r_col, z_s + bed_ch], [r_col, z_s + col_l],
                [r_cup, z_s + col_l + flare_l], [r_cup, z_tip + 1], [r_sp - 1, z_tip + 1]]);
            // cutter tower
            zy_prism([[z_s, 8], [z_s, land_y(z_s) + cheek_h], [z_s + tower_l, land_y(z_s + tower_l) + cheek_h], [z_s + tower_l, 8]], tower_w);
            // back pad for the lever, the stud and a rivet
            translate([r_col - 2, -7.5, z_s]) cube([x_lev - r_col + 2, 15, 17]);
            foot(feet()[1]);
        }
        // collar bore, ledge and cup
        translate([0, 0, z_s - 1]) cylinder(r = r_sp + sleeve_clear, h = z_led - z_s + 1);
        bore_relief(r_sp + sleeve_clear, z_s, -1);
        translate([0, 0, z_led]) cylinder(r = r_cup - cup_wall, h = shroud_l);
        // slanted rim, pivoting on the back lip: the label side is cut back
        translate([r_cup, 0, z_tip]) rotate([0, -rim_slant, 0]) translate([-100, -50, 0]) cube([150, 100, 60]);
        // blade channel, open land and cheek grooves, all on the land plane
        land_frame() {
            l0 = -(tower_l / cos(land_deg) - bar_l);
            translate([-land_w / 2, 0, l0]) cube([land_w, 10, tower_l + 5]);
            blade_slot();
            translate([-land_w / 2, -blade_t - blade_clear, -3]) cube([land_w, blade_t + 2 * blade_clear, 8]);
            // funnel on the cheeks' inner top edges: a tape edge that lands
            // on a cheek slides off it into the channel
            for (m = [0, 1]) mirror([m, 0, 0]) translate([0, 0, l0]) linear_extrude(tower_l + 5)
                polygon([[land_w / 2 - 1, cheek_h - funnel - 1], [land_w / 2 + funnel + 1, cheek_h + 1], [land_w / 2 - 1, cheek_h + 1]]);
        }
        blade_mouth_relief();
        snap_notches();
        // stud through pad and collar; blind rivet hole in the pad
        x_hole(stud_d + side_fit, r_sp - 1, x_lev + 1, z_pin);
        x_hole(rivet_d + side_fit, x_lev_out - rivet_l - 0.3, x_lev + 1, z_r2);
        foot_hole(feet()[1]);
    }
    // disc snap ridge inside the cup, 45 degree flanks
    translate([0, 0, z_led + disc_t + 0.25]) rotate_extrude()
        polygon([[r_cup - cup_wall + ov, -0.8], [r_cup - cup_wall - 0.4, 0], [r_cup - cup_wall + ov, 0.8]]);
}
module shroud_print() translate([0, 0, -z_s]) shroud();

// ---- roll station -------------------------------------------------------------
// Liner: an open tub that slides into the well from the tube's front end. It
// is caught under the clamp ring at the back and under the shroud collar at
// the front, and its two ears stop the clamp sliding forward.
// Local frame: X along the hilt from its rear face, Y across, Z up from its
// underside. Prints as it stands.
module liner() {
    l = z_lin1 - z_lin0;
    lt = z_s + tongue_l - z_lin0;
    h = y_rim - y_lbot;
    ht = tongue_top - y_lbot;
    he = ear_top - y_lbot;
    za = axle_y - y_lbot;
    xs = z_seat - z_lin0;
    xi0 = z_lin_in0 - z_lin0;
    xi1 = l - liner_wall;
    sw = stub_d + stub_clear;
    difference() {
        union() {
            translate([0, -liner_w / 2, 0]) cube([l, liner_w, h]);
            translate([l - ov, -liner_w / 2, 0]) cube([lt - l + ov, liner_w, ht]);
            for (s = [-1, 1]) translate([xi0, s > 0 ? liner_in_w / 2 : -liner_w / 2, h - ov])
                cube([ear_l, liner_wall, he - h + ov]);
        }
        translate([xi0, -liner_in_w / 2, liner_wall]) cube([xi1 - xi0, liner_in_w, h]);
        translate([l, -liner_in_w / 2, liner_wall]) cube([lt, liner_in_w, h]);
        // window under the roll
        translate([xi0 + 5, -liner_in_w / 2, -1]) cube([xi1 - xi0 - 10, liner_in_w, liner_wall + 2]);
        // hooked spool seats: the stub drops down a channel, rolls forward
        // `hook` along the floor and wedges under a roof that rises toward
        // the rear at 50 degrees (prints without support). The tape pulls
        // it forward, into the corner; it leaves only back and up.
        for (s = [-1, 1]) translate([0, s * (liner_w / 2 - liner_wall / 2), 0]) rotate([90, 0, 0])
            linear_extrude(liner_wall + 2, center = true) let (
                zr = za - (sw / 2) * tan(50) + (sw / 2) / cos(50))    // roof meets the front wall
            polygon([
                [xs - hook - sw / 2, h + 1], [xs - hook - sw / 2, za - sw / 2], [xs + sw / 2, za - sw / 2],
                [xs + sw / 2, zr], [xs + sw / 2 - (h + 1 - zr) / tan(50), h + 1]]);
    }
}
module liner_use() multmatrix([[0, 1, 0, 0], [0, 0, 1, y_lbot], [1, 0, 0, z_lin0], [0, 0, 0, 1]]) liner();

// Spool: a hub whose spiral arms grip the roll's core, an integral stub on
// one end and a pressed-in pin for the other. Prints standing on the socket
// end. The arms are chamfered at both ends to lead the core on.
function arm_pt(k, n) = let (a = hub_sweep * k / n,
    r = hub_barrel_r - ov + (core_id / 2 + hub_grip - hub_arm_t / 2 - hub_barrel_r + ov) * k / n) [r * cos(a), r * sin(a)];
module arm_post(p, z0, z1) translate([p[0], p[1], z0]) cylinder(d = hub_arm_t, h = z1 - z0, $fn = 16);
// Socket for the hub pin, with a cone roof and a lead-in on the bed face.
module hub_socket() let (sd = stub_d + hub_pin_fit) {
    translate([0, 0, -1]) cylinder(d = sd, h = hub_socket_l + 1);
    translate([0, 0, hub_socket_l - eps]) cylinder(d1 = sd, d2 = 0, h = sd / 2);
    translate([0, 0, -0.3]) cylinder(d1 = sd + 1.6, d2 = sd - 0.1, h = 0.9);
}
module hub() {
    n = 10;
    tip = let (a = hub_sweep + 4, r = core_id / 2 + hub_grip - hub_arm_t / 2) [r * cos(a), r * sin(a)];
    r_arm = core_id / 2 + hub_grip;                  // the arms' outer face, free
    difference() {
        union() {
            cylinder(r = hub_barrel_r, h = hub_l);
            for (i = [0 : hub_arms - 1]) rotate([0, 0, i * 360 / hub_arms]) {
                for (k = [0 : n - 1]) hull() { arm_post(arm_pt(k, n), 0, hub_l); arm_post(arm_pt(k + 1, n), 0, hub_l); }
                hull() { arm_post(arm_pt(n, n), 0, hub_l); arm_post(tip, hub_lead, hub_l - hub_lead); }
            }
            translate([0, 0, hub_l - ov]) cylinder(d = stub_d, h = stub_l + ov);
        }
        hub_socket();
        // lead-ins: at each end the arms start 0.2 under the core's bore and
        // reach full grip 1.5 in
        let (r0 = core_id / 2 - 0.2, k = (r_arm + 0.1 - r0) / 1.5, R = r_arm + 2)
            for (e = [0, 1]) translate([0, 0, e * hub_l]) mirror([0, 0, e])
                rotate_extrude() polygon([[r0 - k, -1], [R, -1], [R, (R - r0) / k]]);
    }
}
hub_pin_l = hub_socket_l - 0.5 + stub_l;
module hub_pin() hull() {
    cylinder(d = stub_d - 0.8, h = hub_pin_l);
    translate([0, 0, 0.4]) cylinder(d = stub_d, h = hub_pin_l - 0.8);
}
// The pin prints beside the hub, 3 mm clear of the arms' reach at any core
// (20 mm off up to a 27.2 mm core).
module spool() { hub(); translate([max(20, core_id / 2 + hub_grip + stub_d / 2 + 3), 0, 0]) hub_pin(); }
module spool_use(z = z_seat, dy = 0) translate([0, axle_y + dy, z]) rotate([0, 90, 0]) translate([0, 0, -hub_l / 2]) {
    hub();
    translate([0, 0, -stub_l]) hub_pin();
}

// ---- blade: silver plate with teeth, slides into the tower from behind ---------
// Local frame: X across, -Y toward the teeth, Z thickness. Prints flat.
blade_l = tower_l / cos(land_deg) - 0.5;
blade_e = land_w / 2 + groove_d - 0.15;   // ears' outer edge, 0.15 off the grooves' walls
snap_h = 0.15 + blade_snap;               // a catch's height off its ear
// One catch, on the +x ear, in the blade's frame. It leads in at 30 degrees
// as the blade goes in, teeth first, and holds on a 45 degree back face.
// h is its height off the ear.
module snap_bump_2d(h = snap_h) let (y4 = blade_l - snap_from_tail, y3 = y4 - h, y2 = y3 - 0.8, y1 = y2 - h / tan(30))
    polygon([[blade_e - 0.2, y1], [blade_e, y1], [blade_e + h, y2], [blade_e + h, y3], [blade_e, y4], [blade_e - 0.2, y4]]);
// The slit that frees the +x arm, open at the tail, round at its root.
snap_x0 = blade_e - snap_w - snap_slit;           // the slit's inner edge
snap_y0 = blade_l - snap_l + snap_slit / 2;       // the slit's root
module snap_slit_2d() hull() {
    translate([snap_x0 + snap_slit / 2, snap_y0]) circle(d = snap_slit, $fn = 24);
    translate([snap_x0, snap_y0]) square([snap_slit, snap_l]);
}
// Springing the catch in by blade_snap swings the arm's free tail further,
// by the cantilever's ratio for a load short of its end. The slit must
// still stand open then, and the catch never gets a slit too narrow to pass.
snap_yc = blade_l - snap_from_tail - snap_h - 0.4;   // the catch's top, its middle
snap_tail = blade_snap * (1 + 1.5 * (blade_l - snap_yc) / (snap_yc - snap_y0));
assert(snap_slit >= 0.8 - 1e-6, "the blade's catch slits under 0.8 mm (two extrusion widths) close as they print");
assert(snap_slit - snap_tail >= 0.15 - 1e-6,
    str("the blade's catch slits close as the arms spring: the tail swings ", r_dn(snap_tail), " mm into a ", snap_slit, " mm slit; keep 0.15 mm open"));
module blade() linear_extrude(blade_t) blade_2d();
module blade_2d() {
    l = blade_l;
    n = floor((land_w - 1) / tooth_pitch);
    th = (tooth_pitch / 2) / tan(tooth_deg / 2);
    difference() {
        union() {
            let (e = blade_e, i = land_w / 2 - 0.2)
                polygon([[-e, l], [e, l], [e, 1.7 + 1.3 * (e - i)], [i, 1.7], [-i, 1.7], [-e, 1.7 + 1.3 * (e - i)]]);
            translate([-(land_w - 0.4) / 2, -teeth_out + th - eps]) square([land_w - 0.4, 2 + teeth_out - th]);
            for (i = [0 : n - 1]) translate([(i - (n - 1) / 2) * tooth_pitch, -teeth_out])
                polygon([[-tooth_pitch / 2, th], [-0.22, 0], [0.22, 0], [tooth_pitch / 2, th]]);
            for (m = [0, 1]) mirror([m, 0, 0]) snap_bump_2d();
        }
        for (m = [0, 1]) mirror([m, 0, 0]) snap_slit_2d();
    }
}
// The blade as it goes in: each arm swung in about the root of its slit,
// its catch's top moving d inward (d = blade_snap + c leaves it c inside
// the groove's wall).
module blade_sprung_2d(d) let (y2 = blade_l - snap_from_tail - snap_h - 0.8,
        box = [blade_e + snap_h + 1 - snap_x0 - snap_slit / 2, snap_l + 1]) {
    difference() {
        blade_2d();
        for (m = [0, 1]) mirror([m, 0, 0]) translate([snap_x0 + snap_slit / 2, snap_y0]) square(box);
    }
    for (m = [0, 1]) mirror([m, 0, 0])
        translate([snap_x0 + snap_slit, snap_y0]) rotate(atan(d / (y2 - snap_y0))) translate([-snap_x0 - snap_slit, -snap_y0])
            intersection() { blade_2d(); translate([snap_x0 + snap_slit / 2, snap_y0]) square(box); }
}
// The blade's frame in place; `back` slides it back along its channel.
module blade_frame(back = 0) land_frame() translate([0, 0, -back])
    multmatrix([[1, 0, 0, 0], [0, 0, 1, -blade_t], [0, -1, 0, 0], [0, 0, 0, 1]]) children();
module blade_use(back = 0) blade_frame(back) blade();
// The notches the catches click into, cut in the grooves' walls: the largest
// catch blade_snap allows, swept over the blade's play to its front stop and
// grown by blade_clear, the grooves' own height. A smaller catch shares its
// holding face and sits inside it. The holding face faces up as the shroud
// prints, and the lead-in face over it stands at 60 degrees.
module snap_notches() blade_frame() for (m = [0, 1]) mirror([m, 0, 0])
    translate([0, 0, -blade_clear]) linear_extrude(blade_t + 2 * blade_clear)
        offset(delta = blade_clear) hull() { snap_bump_2d(0.15 + snap_max); translate([0, -blade_play]) snap_bump_2d(0.15 + snap_max); }

// ---- small parts ------------------------------------------------------------------
// Emitter disc: closes the cup over the tube's open end, clicks past a ridge.
emitter_r = r_cup - cup_wall - 0.25;
module emitter() let (r = emitter_r) difference() {
    cylinder(r = r, h = disc_t);
    translate([0, 0, -1]) cylinder(d = 6, h = disc_t + 2);
    translate([0, 0, disc_t]) mirror([0, 0, 1]) v_ring(14, 1.0);
    // its leading (bed) edge, chamfered so a first-layer lip can't snag the cup
    rotate_extrude() polygon([[r - 0.4 - 1, -1], [r + 1, -1], [r + 1, 0.4 + 1]]);
}
module emitter_use() translate([0, 0, z_led]) emitter();

// Bolt: round flange and tapered head on the control box. Prints flange-down;
// a dowel joins it to the box (a blind hole in each, the bolt's with a cone
// roof so nothing bridges).
module bolt() difference() {
    union() {
        cylinder(d = bolt_flange_d, h = bolt_flange_t);
        translate([0, 0, bolt_flange_t - ov]) cylinder(d1 = bolt_head_d, d2 = bolt_head_d - 1.2, h = bolt_head_h + ov);
    }
    let (d = dowel_d + trim_fit, dp = dowel_l / 2 + 0.3) {
        translate([0, 0, -1]) cylinder(d = d, h = dp + 1);
        translate([0, 0, dp - eps]) cylinder(d1 = d, d2 = 0, h = (d / 2) * tan(55));
        bore_relief(d / 2, 0, -1);
    }
    translate([0, 0, bolt_flange_t + bolt_head_h - 1]) cylinder(d = 2.6, h = 2, $fn = 6);
}
module bolt_use() translate([x_bolt, box_top, z_bolt]) rotate([-90, 0, 0]) bolt();
module dowel() hull() {
    cylinder(d = dowel_d - 0.6, h = dowel_l);
    translate([0, 0, 0.3]) cylinder(d = dowel_d, h = dowel_l - 0.6);
}
module dowel_use() translate([x_bolt, box_top - dowel_l / 2, z_bolt]) rotate([-90, 0, 0]) dowel();

// Bubbles: a strip of five domes that slides into the box face's dovetail.
// Local frame: X along the strip, Y across, Z out of the box face. Prints flat.
bub_len = bub_n * bub_d + 0.6;
module bubbles() {
    // the base corners lose 0.5 at 45 degrees, so the first layer (laid as
    // a prism of its mid-height width) stays inside the dovetail
    c = 0.5; zc = c / (1 + (bub_bot - bub_top) / 2 / bub_t); xc = bub_bot / 2 - c + zc;
    rotate([90, 0, 90]) linear_extrude(bub_len) polygon([[-bub_bot / 2 + c, 0], [bub_bot / 2 - c, 0], [xc, zc],
        [bub_top / 2, bub_t], [-bub_top / 2, bub_t], [-xc, zc]]);
    for (i = [0 : bub_n - 1]) translate([0.3 + bub_d / 2 + i * bub_d, 0, bub_t - eps])
        intersection() { sphere(d = bub_d - 0.2, $fn = 48); translate([-5, -5, 0]) cube(10); }
}
z_bub0 = z_clamp0 + 1.5 + 0.2;
module bubbles_use() multmatrix([[0, 0, -1, -box_front + bub_t], [0, 1, 0, 0], [1, 0, 0, z_bub0], [0, 0, 0, 1]]) bubbles();

// Stud: the silver post on the shroud's back. Its shank is the pin that
// holds the shroud on the tube, its head bears on the lever and holds the
// lever's front end down, and nothing covers the head: it stays in by its
// side_fit friction fit through the shroud's collar and pad. Prints head-down.
stud_shank = x_lev_out - (r_b + 0.1);
module stud() difference() {
    union() {
        cylinder(d1 = stud_head_d - 2 * bed_ch, d2 = stud_head_d, h = bed_ch + eps);
        translate([0, 0, bed_ch]) cylinder(d = stud_head_d, h = stud_head_h - bed_ch - 1.6);
        translate([0, 0, stud_head_h - 1.6 - eps]) cylinder(d1 = stud_head_d, d2 = stud_head_d - 2.4, h = 1.2);
        translate([0, 0, stud_head_h - ov - 0.4]) cylinder(d = stud_head_d - 2.4, h = 0.4 + ov);
        translate([0, 0, stud_head_h - ov]) cylinder(d = stud_d, h = stud_shank + ov - 0.5);
        translate([0, 0, stud_head_h + stud_shank - 0.5 - eps]) cylinder(d1 = stud_d, d2 = stud_d - 1, h = 0.5);
    }
    v_ring(3.2, 1.0);
    translate([0, 0, 2.4]) rotate_extrude() polygon([[stud_head_d / 2 + 0.5, -1.35], [stud_head_d / 2 - 0.6, 0], [stud_head_d / 2 + 0.5, 1.35]]);
}
module stud_use() translate([x_lev_out + stud_head_h, 0, z_pin]) rotate([0, -90, 0]) stud();

// Rivet: pressed through the lever. The front one goes on into the shroud's
// pad, a second hold on the lever beside the stud's head. Prints head-down.
module rivet() difference() {
    union() {
        cylinder(d1 = rivet_head_d - 0.8, d2 = rivet_head_d, h = 0.4 + eps);
        translate([0, 0, 0.4]) cylinder(d = rivet_head_d, h = rivet_head_h - 0.4);
        translate([0, 0, rivet_head_h - ov]) cylinder(d = rivet_d, h = rivet_l + ov - 0.4);
        translate([0, 0, rivet_head_h + rivet_l - 0.4 - eps]) cylinder(d1 = rivet_d, d2 = rivet_d - 0.8, h = 0.4);
    }
    v_ring(2.4, 0.9);
    v_dot(1.4);
}
module rivet_use(z) translate([x_lev_out + rivet_head_h, 0, z]) rotate([0, -90, 0]) rivet();

// Lever: black plate on the back, from the label section to over the cup,
// standing off the tube on a boss at its rear end.
// Local frame: X along the hilt from its rear end, Y across, Z inward from
// its outer face. Prints outer face down.
module lever() {
    difference() {
        union() {
            linear_extrude(lever_t) hull() {
                translate([lever_w0 / 2, 0]) circle(d = lever_w0);
                translate([lever_l - lever_w1 / 2, 0]) circle(d = lever_w1);
            }
            // stand-off boss, saddled to the tube
            difference() {
                translate([z_r1 - z_lev0, 0, lever_t - ov]) cylinder(d = 9, h = x_lev - r_t + ov);
                translate([-1, 0, x_lev_out]) rotate([0, 90, 0]) cylinder(r = r_t + 0.25, h = 20, $fn = 192);
            }
        }
        for (z = [z_r1, z_r2]) translate([z - z_lev0, 0, 0]) trim_hole(rivet_d, rivet_l + 0.3);
        translate([z_pin - z_lev0, 0, 0]) {
            translate([0, 0, -1]) cylinder(d = stud_d + 0.4, h = lever_t + 2);
            bore_relief((stud_d + 0.4) / 2, 0, -1);
        }
        translate([z_btn - z_lev0, 0, 0]) trim_hole(3, lever_t + 1);
        // two V grooves across the outer face, on the bed
        for (z = [z_btn - 9, z_btn + 9]) translate([z - z_lev0, 0, 0]) rotate([90, 0, 0])
            linear_extrude(lever_w1 + 2, center = true) polygon([[-0.75, -0.2], [0.75, -0.2], [0, 0.75 * tan(50) - 0.2]]);
    }
}
module lever_use() multmatrix([[0, 0, -1, x_lev_out], [0, 1, 0, 0], [1, 0, 0, z_lev0], [0, 0, 0, 1]]) lever();

// Button: flat cap on a coned ring, pin through the lever. Prints cap-down.
btn_h = 2.5;
module button() {
    cylinder(d1 = btn_d - 1.0, d2 = btn_d, h = 0.5 + eps);
    translate([0, 0, 0.5]) cylinder(d = btn_d, h = btn_h - 0.5 + eps);
    translate([0, 0, btn_h]) cylinder(d1 = btn_d, d2 = btn_ring_d, h = (btn_ring_d - btn_d) / 2);
    translate([0, 0, btn_h + (btn_ring_d - btn_d) / 2 - eps]) cylinder(d = btn_ring_d, h = 0.3);
    translate([0, 0, btn_h + (btn_ring_d - btn_d) / 2 + 0.3 - ov]) cylinder(d = 3, h = lever_t + ov - 0.2);
}
btn_total = btn_h + (btn_ring_d - btn_d) / 2 + 0.3;
module button_use() translate([x_lev_out + btn_total, 0, z_btn]) rotate([0, -90, 0]) button();

// ---- base: ballasted slab with sockets for the feet -------------------------------
// Local frame: X from the base's pommel end, Y across, Z up from its
// underside. Prints top face down. The cover snaps into the open underside.
module base_outline(d = 0) offset(r = 6 + d) offset(delta = -6) translate([0, -base_w / 2]) square([base_l, base_w]);
function sock(f) = [f[0] - base_x0 - foot_clear, hilt_y - f[2] / 2 - foot_clear, f[1] + 2 * foot_clear, f[2] + 2 * foot_clear];
// Panel-line paths on the base's top face: the inset border, two rows of
// panels along the front edge and one along the back, seven to a row, each
// joint a short Z with a jog at both ends (the second row's joints fall
// half a panel along), and a cross line near each end of the middle field.
// Everything stays clear of the socket mouths.
function zjog(x, ya, yb, j) = [[x - j, ya], [x - j, ya + j], [x, ya + j], [x, yb - j], [x + j, yb - j], [x + j, yb]];
function panel_paths() = let (L = base_l, W = base_w, p = (L - 10) / 7, j = 2.5,
        y0 = -W / 2 + 5, yA = -W / 2 + 20, yB = -W / 2 + 32, yC = W / 2 - 18, y1 = W / 2 - 5) concat(
    [[[5, y0], [L - 5, y0], [L - 5, y1], [5, y1], [5, y0]],
     [[5, yA], [L - 5, yA]], [[5, yB], [L - 5, yB]], [[5, yC], [L - 5, yC]]],
    [for (k = [1 : 6]) zjog(5 + k * p, y0, yA, j)],
    [for (k = [1 : 7]) zjog(5 + (k - 0.5) * p, yA, yB, j)],
    [for (k = [1 : 6]) zjog(5 + k * p, yC, y1, j)],
    [for (x = [12, L - 12]) [[x, yB], [x, yC]]]);
// V groove of width w along a path, cut down from the plane z = z0: 50
// degree walls, so on a face that prints on the bed nothing bridges.
module v_path(pts, w, z0) let (hw = w / 2 + 0.2 / tan(50), d = hw * tan(50))
    for (i = [0 : len(pts) - 2]) hull() for (p = [pts[i], pts[i + 1]])
        translate([p[0], p[1], z0 - d + 0.2]) cylinder(r1 = 0, r2 = hw, h = d, $fn = 16);
module base() {
    zr = cover_t + 0.1;                    // ribs and walls stop here: the cover rests on them
    difference() {
        union() {
            difference() {
                hull() {
                    translate([0, 0, 0.6]) linear_extrude(base_h - 0.6 - 1.0) base_outline();
                    linear_extrude(base_h - 1.0) base_outline(-0.6);
                    linear_extrude(base_h) base_outline(-1.0);
                }
                translate([0, 0, -1]) linear_extrude(base_h - top_t + 1) base_outline(-base_wall);
                translate([0, 0, -1]) linear_extrude(zr + 1) base_outline(-skin);
            }
            // ribs and socket boxes
            intersection() {
                translate([0, 0, zr]) linear_extrude(base_h - top_t - zr + ov) base_outline(-base_wall + ov);
                union() {
                    for (x = [45, 148]) translate([x - rib_t / 2, -base_w / 2, zr]) cube([rib_t, base_w, base_h]);
                    for (f = feet()) let (s = sock(f)) translate([s[0] - 2, s[1] - 2, zr]) cube([s[2] + 4, s[3] + 4, base_h]);
                }
            }
        }
        for (f = feet()) let (s = sock(f)) {
            translate([s[0], s[1], -1]) cube([s[2], s[3], base_h + 2]);
            // mouth chamfer, on the bed in print
            hull() {
                translate([s[0], s[1], base_h - 0.6]) cube([s[2], s[3], eps]);
                translate([s[0] - 0.8, s[1] - 0.8, base_h + 0.2]) cube([s[2] + 1.6, s[3] + 1.6, eps]);
            }
            // pin hole across the socket box, roof toward the underside (up in print)
            translate([f[0] + f[1] / 2 - base_x0, hilt_y, base_h - pin_depth]) rotate([0, 180, 0])
                td_hole(base_pin_d + pin_clear, s[3] + 8);
        }
        // panel lines, V grooves on the bed in print
        for (pp = panel_paths()) v_path(pp, groove_w, base_h);
        // cover snap groove along both long walls
        // (0.05 into the wall, so no vertex of it lands on the wall's inner face)
        for (s = [-1, 1]) translate([base_l / 2, s * (base_w / 2 - skin + 0.05), cover_t / 2]) rotate([0, 90, 0])
            linear_extrude(base_l - 24, center = true) polygon([[-0.5, 0], [0, -s * 0.5], [0.5, 0], [0, s * 0.5]]);
        // pry slot for the cover at the emitter end
        translate([base_l - skin - 1, -7, -1]) cube([skin + 2, 14, cover_t + 1]);
    }
}
module base_use() translate([base_x0, 0, 0]) base();
module base_print() translate([0, 0, base_h]) rotate([180, 0, 0]) base();

// Cover: closes the ballast bays, snaps in on four flexure tabs.
// Local frame as the base's. Prints inner face down.
module cover() {
    tabs = [base_l * 0.27, base_l * 0.73];
    difference() {
        linear_extrude(cover_t) difference() {
            base_outline(-skin - cover_gap);
            for (x = tabs, s = [-1, 1])
                translate([x - 10, s * (base_w / 2 - skin - cover_gap - 1.5) - (s > 0 ? 1.0 : 0)]) square([20, 1.0]);
        }
        // stick-on bumper recesses
        for (x = [14, base_l - 14], y = [-base_w / 2 + 14, base_w / 2 - 14]) translate([x, y, -1]) cylinder(d = 10.5, h = 1.5);
    }
    for (x = tabs, s = [-1, 1]) translate([x, s * (base_w / 2 - skin - cover_gap), 0]) rotate([0, 90, 0])
        linear_extrude(5, center = true)
            polygon([[-0.4, -s * ov], [-0.4, 0], [-cover_t / 2, s * 0.6], [-(cover_t - 0.4), 0], [-(cover_t - 0.4), -s * ov]]);
}
module cover_print() translate([0, 0, cover_t]) rotate([180, 0, 0]) cover();

// Base pin: D section so it prints lying on its flat. Pushed in from the
// open underside, through the socket box and the tenon.
module base_pin() {
    f = 0.4;
    intersection() {
        translate([0, 0, base_pin_d / 2 - f]) rotate([0, 90, 0]) union() {
            cylinder(d = base_pin_d, h = base_pin_l);
            // head: 0.1 under the base's top skin, whichever way the pin turns
            translate([0, 0, -1.5]) cylinder(d = base_pin_d + 1, h = 1.5 + eps);
        }
        translate([-5, -10, 0]) cube([base_pin_l + 10, 20, 10]);
    }
}
module base_pin_use(f) let (s = sock(f))
    translate([f[0] + f[1] / 2, hilt_y - s[3] / 2 - 2, base_h - pin_depth])
        rotate([0, 0, 90]) translate([0, 0, -base_pin_d / 2 + 0.4]) base_pin();

// ---- print sets -------------------------------------------------------------------
module silver_trim() {
    bolt();
    translate([0, -9, 0]) dowel();
    translate([14, -6, 0]) bubbles();
    translate([0, 16, 0]) stud();
    translate([16, 18, 0]) rivet();
    translate([27, 18, 0]) rivet();
}
module black_trim() {
    lever();
    translate([10, 24, 0]) button();
    translate([lever_l + 4.95 + emitter_r, 0, 0]) emitter();   // 4.95 clear of the lever at any label_d
}
module base_pins() { base_pin(); translate([0, 10, 0]) base_pin(); }

// ---- assembly -------------------------------------------------------------------
c_silver = "#c3c7cc"; c_black = "#222326"; c_grey = "#8e9296"; c_tape = "#ddd6c1";
module roll(od) difference() {
    cylinder(d = od, h = tape_w, center = true);
    cylinder(d = core_id, h = tape_w + 1, center = true);
}
module roll_use(od, z = z_seat) translate([0, axle_y, z]) rotate([0, 90, 0]) roll(od);
// Tape tail: roll top, over the rear bar and the land, over the teeth.
module tape_tail(od) {
    t = 0.15;
    y0 = axle_y + od / 2;
    p = [[z_seat, y0], [z_s, land_y(z_s) + cheek_h], [z_s + tower_l + teeth_out, teeth_y], [z_s + tower_l + teeth_out + 1.5, teeth_y - 5]];
    for (i = [0 : len(p) - 2]) hull() for (q = [p[i], p[i + 1]])
        translate([-tape_w / 2, q[1], q[0]]) cube([tape_w, t, t]);
}
module cutter(on) if (on) intersection() { children(); translate([0, -250, -50]) cube([250, 500, 500]); } else children();
module hilt_parts(cut = false) {
    cutter(cut) color(c_silver) core();
    cutter(cut) color(c_black) { grip(); clamp(); shroud(); liner_use(); emitter_use(); lever_use(); button_use(); }
    cutter(cut) color(c_silver) { blade_use(); bolt_use(); dowel_use(); bubbles_use(); stud_use(); rivet_use(z_r1); rivet_use(z_r2); }
    cutter(cut) color("#3a3b3e") spool_use();
    if (show_roll) cutter(cut) color(c_tape) { roll_use(roll_od_shown); tape_tail(roll_od_shown); }
}
module assembly(cut = false) {
    hilt() hilt_parts(cut);
    module bc() if (cut) intersection() { children(); translate([-10, hilt_y, -10]) cube([400, 200, 100]); } else children();
    bc() color(c_grey) { base_use(); translate([base_x0, 0, 0]) cover(); }
    bc() color(c_grey) for (f = feet()) base_pin_use(f);
}

// Every printable part in its print orientation, grouped by filament colour
// (preview only: the plate is the file to slice). The layout follows the
// base's size so every piece keeps its gap at any legal base_l and base_w,
// and both offsets are 0 at the defaults, which leaves the default kit
// (kit.png) as it was.
//
// dw spreads the base and cover as the base widens. dx parks the right-hand
// group: it grows with base_l so the pins stay past the base's end, never
// goes negative (a shorter base must not pull the column left into the
// cover), and is at least large enough that the core's knurl disk clears the
// cover's right edge wherever their Y ranges meet. Cover outline is
// base_outline(-(skin+cover_gap)); its snap tabs add 0.6 mm on Y.
function kit_dw(bw = base_w) = (bw - 88.9) / 2;
function kit_dx(bl = base_l, bw = base_w) = let (
    gap = 0.8,
    cover_right = bl - skin - cover_gap,
    cover_cy = 50 + kit_dw(bw),
    cover_half = bw / 2 - skin - cover_gap + 0.6,
    cover_top = cover_cy + cover_half,
    cover_bot = cover_cy - cover_half,
    core_x = 268, core_y = 140,
    y_star = min(max(core_y, cover_bot), cover_top),
    dy = abs(core_y - y_star),
    half = dy >= r_knurl ? 0 : sqrt(r_knurl * r_knurl - dy * dy),
    dx_clear = cover_right + gap + half - core_x,
    dx_len = bl - 210
) max(0, dx_len, dx_clear);
// Analytical cover↔core gap under kit_dx (used by part="kit-clearance").
function kit_cover_core_gap(bl = base_l, bw = base_w) = let (
    dx = kit_dx(bl, bw),
    cover_right = bl - skin - cover_gap,
    cover_cy = 50 + kit_dw(bw),
    cover_half = bw / 2 - skin - cover_gap + 0.6,
    cover_top = cover_cy + cover_half,
    cover_bot = cover_cy - cover_half,
    core_x = 268, core_y = 140,
    y_star = min(max(core_y, cover_bot), cover_top),
    dy = abs(core_y - y_star),
    half = dy >= r_knurl ? 0 : sqrt(r_knurl * r_knurl - dy * dy)
) (core_x + dx - half) - cover_right;
module kit() {
    dx = kit_dx();
    dw = kit_dw();
    color(c_grey) {
        translate([0, -55 - dw, 0]) base_print();
        translate([0, 50 + dw, 0]) cover_print();
        translate([215 + dx, -140, 0]) base_pins();
    }
    color(c_silver) {
        translate([268 + dx, 140, 0]) core();
        translate([345 + dx, -75, 0]) blade();
        translate([375 + dx, -100, 0]) silver_trim();
    }
    color(c_black) {
        translate([345 + dx, 140, 0]) grip_print();
        translate([432 + dx, 140, 0]) clamp_print();
        translate([505 + dx, 140, 0]) shroud_print();
        translate([245 + dx, -30, 0]) liner();
        translate([248 + dx, -95, 0]) spool();
        translate([345 + dx, 15, 0]) black_trim();
    }
}
// Behavioral clearance proof for kit(): at every legal (base_l, base_w)
// corner the cover↔core gap under kit_dx is at least the 0.8 mm feature
// floor, and the defaults keep dx = 0 (kit.png bit-stable). Draws nothing.
module kit_clearance() {
    corners = [[210, 88.9], [200, 88.9], [200, 208], [205, 208],
               [210, 208], [248, 88.9], [248, 208], [210, 74.4]];
    assert(abs(kit_dx(210, 88.9)) < 1e-9, "kit_dx must be 0 at the defaults");
    assert(abs(kit_dw(88.9)) < 1e-9, "kit_dw must be 0 at the defaults");
    for (pair = corners) let (bl = pair[0], bw = pair[1], g = kit_cover_core_gap(bl, bw))
        assert(g >= 0.8 - 1e-6,
               str("kit cover/core gap ", g, " mm at base_l=", bl, " base_w=", bw,
                   " (need >= 0.8); dx=", kit_dx(bl, bw)));
}

// ---- print this first ------------------------------------------------------------
// The four fits a printer decides: a sleeve on the tube, the hub pin in its
// socket, a trim pin in its hole, and the stud in the shroud's side hole,
// which prints lying on its side. The tube ring has the tube's radius,
// relieved on its outside at the bed (the production tube never meets the
// bed there), and the sleeve ring the sleeves' bore with their relief: it
// stands in for the grip's collar and the clamp. The socket, the trim hole
// and the side hole are the production modules' own.
module coupon() {
    difference() {
        cylinder(r = r_t, h = 12);
        translate([0, 0, -1]) cylinder(r = r_b, h = 14);
        rotate_extrude() polygon([[r_t - ef - 1, -1], [r_t + 1, -1], [r_t + 1, ef + 1]]);
    }
    translate([2 * r_t + 6, 0, 0]) difference() {
        cylinder(r = r_in + 2.4, h = 6);
        translate([0, 0, -1]) cylinder(r = r_in, h = 8);
        bore_relief(r_in, 0, -1);
    }
    translate([0, r_t + 14, 0]) difference() {
        cylinder(r = hub_barrel_r, h = hub_socket_l + 3);
        hub_socket();
    }
    translate([20, r_t + 14, 0]) hub_pin();
    // a lever-thick tab with the rivet's hole, and a rivet
    translate([-26, r_t + 14, 0]) difference() {
        translate([-6, -6, 0]) cube([12, 12, lever_t]);
        trim_hole(rivet_d, lever_t + 1);
    }
    translate([-26, r_t + 30, 0]) rivet();
    // a block standing as the shroud prints, with the stud's side hole
    // through the 6.6 mm the stud grips in the shroud, and a stud-size gauge pin
    translate([40, r_t + 14, 0]) difference() {
        translate([-6, -3.3, 0]) cube([12, 6.6, 13]);
        translate([0, 0, 6.5]) td_hole(stud_d + side_fit, 6.6 + 2);
    }
    translate([56, r_t + 14, 0]) hull() {
        cylinder(d = stud_d - 1, h = 10);
        translate([0, 0, 0.5]) cylinder(d = stud_d, h = 9);
    }
}

// ---- fit proofs (ci.fitchecks): each pair intersected on its own -----------------
module fit_sleeves(grow = 1) for (s = [0 : 2]) intersection() {
    scale([grow, grow, 1]) core();
    if (s == 0) grip(); else if (s == 1) clamp(); else translate([0, 0, 0.05]) shroud();
}
module fit_liner(dz = 0) for (s = [0 : 2]) intersection() {
    translate([0, 0, dz]) liner_use();
    if (s == 0) core(); else if (s == 1) clamp(); else shroud();
}
module fit_roll(od = roll_od_max) for (s = [0 : 3], z = [z_seat, z_seat - hook]) intersection() {
    roll_use(od, z);
    if (s == 0) core(); else if (s == 1) clamp(); else if (s == 2) shroud(); else liner_use();
}
module fit_spool(dy = 0) intersection() { liner_use(); spool_use(dy = dy); }
// The spool's way in: each stub lowered down its channel from above the rim,
// then rolled forward onto the seat. Only the stubs ride in the liner's walls
// (the roll clears the tub at both stations: fit-roll). back = 0 drops it
// straight onto the seat, into the roof: the control.
module stub_use(e, z, dy) translate([0, axle_y + dy, z]) rotate([0, 90, 0])
    translate([0, 0, e * (hub_l + stub_l) / 2]) cylinder(d = stub_d, h = stub_l, center = true);
module fit_spool_drop(back = hook) let (lift = y_rim - axle_y + stub_d / 2 + 1)
    for (e = [-1, 1]) intersection() {
        liner_use();
        union() {
            hull() { stub_use(e, z_seat - back, 0); stub_use(e, z_seat - back, lift); }
            hull() { stub_use(e, z_seat - back, 0); stub_use(e, z_seat, 0); }
        }
    }
module fit_blade(dy = 0, back = 0) intersection() { shroud(); translate([0, dy, 0]) blade_use(back); }
// The blade going in, at 12 points 0.5 to 6 mm behind where it is drawn,
// its arms sprung so each catch stands 0.05 inside its groove's wall, or not.
module fit_blade_in(sprung = true) intersection() {
    shroud();
    for (b = [0.5 : 0.5 : 6]) blade_frame(b) linear_extrude(blade_t)
        if (sprung) blade_sprung_2d(blade_snap + 0.05); else blade_2d();
}
// The pins' heads against the base too (each pin 0.05 off the socket box it
// stops on); pz lifts the pins, into the base's top skin, and cz the cover,
// 0.5 into the feet's tenons.
module fit_base(dx = 0, pz = 0, cz = 0) for (f = feet()) {
    intersection() { base_use(); translate([dx, 0, 0.05]) hilt() { clamp(); shroud(); } }
    intersection() { translate([base_x0, 0, cz]) cover(); translate([dx, 0, 0.05]) hilt() { clamp(); shroud(); } }
    intersection() { base_pin_use(f); translate([dx, 0, 0.05]) hilt() { clamp(); shroud(); } }
    intersection() { base_use(); translate([0, -0.05, pz]) base_pin_use(f); }
}
// Every trim against the parts it sits on or passes through, each moved o
// away from the face it seats on (o < 0 pushes it in: the control). The
// dowel moves 2o against the bolt: its blind hole leaves it 0.3 of end play,
// which a 0.5 push alone would not take up.
module fit_trims(o = 0.05) {
    for (h = [0 : 1]) intersection() {
        translate([o, 0, 0]) lever_use();
        if (h == 0) core(); else shroud();
    }
    for (g = [0 : 3], h = [0 : 2]) intersection() {
        translate([o, 0, 0]) if (g == 0) stud_use(); else if (g == 1) rivet_use(z_r1);
            else if (g == 2) rivet_use(z_r2); else button_use();
        if (h == 0) lever_use(); else if (h == 1) core(); else shroud();
    }
    intersection() { clamp(); translate([0, o, 0]) bolt_use(); }
    intersection() { clamp(); translate([0, o, 0]) dowel_use(); }
    intersection() { bolt_use(); translate([0, -2 * o, 0]) dowel_use(); }
    intersection() { clamp(); translate([0, 0, o]) bubbles_use(); }
    for (h = [0 : 1]) intersection() {
        translate([0, 0, o]) emitter_use();
        if (h == 0) core(); else shroud();
    }
}

// ---- dispatcher ----------------------------------------------------------------
if (part == "core") color(c_silver) core();
else if (part == "grip") color(c_black) grip_print();
else if (part == "clamp") color(c_black) clamp_print();
else if (part == "shroud") color(c_black) shroud_print();
else if (part == "liner") color(c_black) liner();
else if (part == "blade") color(c_silver) blade();
else if (part == "base") color(c_grey) base_print();
else if (part == "cover") color(c_grey) cover_print();
else if (part == "spool") color(c_black) spool();
else if (part == "silver-trim") color(c_silver) silver_trim();
else if (part == "black-trim") color(c_black) black_trim();
else if (part == "base-pins") color(c_grey) base_pins();
else if (part == "hub") color(c_black) hub();
else if (part == "hub-pin") color(c_black) hub_pin();
else if (part == "bolt") color(c_silver) bolt();
else if (part == "dowel") color(c_silver) dowel();
else if (part == "bubbles") color(c_silver) bubbles();
else if (part == "stud") color(c_silver) stud();
else if (part == "rivet") color(c_silver) rivet();
else if (part == "lever") color(c_black) lever();
else if (part == "button") color(c_black) button();
else if (part == "emitter") color(c_black) emitter();
else if (part == "base-pin") color(c_grey) base_pin();
else if (part == "coupon") coupon();
else if (part == "fit-sleeves") fit_sleeves();
else if (part == "fit-sleeves-ctrl") fit_sleeves(1 + (sleeve_clear + 0.1) / r_sp);
else if (part == "fit-liner") fit_liner();
else if (part == "fit-liner-ctrl") fit_liner(-0.8);
else if (part == "fit-liner-fwd-ctrl") fit_liner(0.8 + liner_clear - 0.15);
else if (part == "fit-roll") fit_roll();
else if (part == "fit-roll-ctrl") fit_roll(roll_od_max + 6);
else if (part == "fit-spool") fit_spool();
else if (part == "fit-spool-ctrl") fit_spool(0.6 + (stub_clear - 0.4) / (2 * cos(50)));
else if (part == "fit-spool-drop") fit_spool_drop();
else if (part == "fit-spool-drop-ctrl") fit_spool_drop(0);
else if (part == "fit-blade") { fit_blade(); fit_blade(0, -(blade_play - 0.01)); }
else if (part == "fit-blade-ctrl") fit_blade(0.5 + (blade_clear - 0.15) / cos(land_deg));
else if (part == "fit-blade-back-ctrl") fit_blade(0, 2 * blade_clear + 0.3);
else if (part == "fit-blade-fwd-ctrl") fit_blade(0, -(blade_play + 0.05));
else if (part == "fit-blade-in") fit_blade_in();
else if (part == "fit-blade-in-ctrl") fit_blade_in(false);
else if (part == "fit-base") fit_base();
else if (part == "fit-base-ctrl") fit_base(1.2, 0.5);
else if (part == "fit-base-cover-ctrl") fit_base(0, 0, base_h - tenon_d - cover_t + 0.55);
else if (part == "fit-trims") fit_trims();
else if (part == "fit-trims-ctrl") fit_trims(-0.5);
else if (part == "cutaway") assembly(cut = true);
else if (part == "kit") kit();
else if (part == "kit-clearance") kit_clearance();
else if (part == "assembly") assembly();
// Draws nothing: assembly.conf's guide-define sets it, so the assembly guide can
// include this file for its variables and place each piece itself.
else if (part == "none") { }
else assert(false, str("unknown part: ", part));
