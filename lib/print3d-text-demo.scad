// print3d-text-demo.scad — exercises every module and function of
// print3d-text.scad, and is its regression test: check.sh CGAL-renders it
// (a guard firing, or a font that no longer resolves cleanly, fails there),
// scripts/print3d-fonts-check.sh proves every family/style resolves to its own
// vendored face, and tools/printcheck/tests/test_print3d_text_demo.py renders
// this file and asserts the plate is ONE body.
//
// Everything sits on one plate, so the whole demo is a single body exactly
// when nothing comes loose:
//   * a 4 x 4 specimen grid — every family's Regular face, raised;
//   * the nine styles of sans-round, raised (at a size that clears Outline's
//     10 mm cap-height floor, the strictest of the nine);
//   * a two-layer badge — the Background face as a raised plaque and the
//     Regular face on top, same string, size and origin, which is what
//     Background exists for (it shares Regular's advance widths and kerning);
//   * a word cut THROUGH the plate in `demo_cut_family`. In "stencil" every
//     counter of O, B, A, D, 0, 8 keeps a bridge, so the plate stays one body.
//     The printcheck test re-renders with -D 'demo_cut_family="sans-round"' —
//     an unbridged face, whose counters fall out as islands — and asserts MORE
//     than one body: the negative control proving the count measures bridges.

use <print3d-text.scad>

$fn = 8;                        // coarse: a regression test, not a print
                                // (glyph curves follow $fn; 24 doubles CGAL time)

demo_cut_family = "stencil";    // the through-cut face (see header)
plate_t = 2.0;                  // plate thickness, mm
relief  = 0.6;                  // raised lettering height, mm
eps     = 0.01;                 // overlap so raised parts fuse to the plate

cell_w = 36;                    // specimen grid cell, mm
cell_h = 11;
grid_size = 6;                  // >= every family's Regular floor (max 5.14)

style_size = p3d_size_for_cap("sans-round", 10.5);   // clears Outline (10 mm)
style_w = 24;

// Layout, bottom to top (y): cut word, badge, style rows, family grid.
cut_y    = 10;
badge_y  = 32;
styles_y = 52;
grid_y   = 96;
plate_w  = 4 * cell_w + 8;
plate_h  = grid_y + 4 * cell_h + 4;

// --- functions: echoed so the demo exercises every one ----------------------
echo(families = p3d_families(), styles = p3d_styles());
echo(font = p3d_font("gothic", "Bold"),
     cap_ratio = p3d_cap_ratio("serif"),
     cap_ratio_extralight = p3d_cap_ratio("serif", "ExtraLight"),
     cap_h = p3d_cap_h("humanist", 6),
     cap_h_black = p3d_cap_h("celtic", 6, "Black"),
     size_for_5mm_caps = p3d_size_for_cap("slab", 5),
     size_for_12mm_outline = p3d_size_for_cap("sans-round", 12, "Outline"),
     floor_regular = p3d_min_cap_h("celtic"),
     floor_outline_06 = p3d_min_cap_h("techno", "Outline", 0.6),
     min_size = p3d_min_size("stencil"),
     min_size_extralight = p3d_min_size("serif", "ExtraLight"),
     ok_latin = p3d_text_ok("Grüße ±0.2 °C ✓"),
     ok_cjk = p3d_text_ok("日本"));

// --- geometry ---------------------------------------------------------------
module plate_2d() square([plate_w, plate_h]);

module family_grid_2d()
    for (i = [0 : len(p3d_families()) - 1])
        let (f = p3d_families()[i], col = i % 4, row = floor(i / 4))
            translate([4 + col * cell_w + 2, grid_y + (3 - row) * cell_h + 2.5])
                p3d_text("Ag08", grid_size, f);

module style_rows_2d()
    for (i = [0 : len(p3d_styles()) - 1])
        let (s = p3d_styles()[i], col = i % 5, row = floor(i / 5))
            translate([6 + col * style_w + (row == 1 ? style_w / 2 : 0),
                       styles_y + (1 - row) * (style_size + 6)])
                p3d_text("Ag", style_size, "sans-round", s);

// The boundary: text at exactly p3d_min_size() must pass p3d_text's own floor
// — for a Regular face, and for a light face judged on its own, shorter H.
module floor_probe_2d() {
    translate([plate_w - 6, badge_y])
        p3d_text("min", p3d_min_size("humanist"), "humanist", halign = "right");
    translate([6, badge_y])
        p3d_text("l", p3d_min_size("serif", "ExtraLight"), "serif", "ExtraLight");
}

module badge_2d(style)
    translate([plate_w / 2, badge_y])
        p3d_text("PRINT3D", 9, "cartoon", style, halign = "center");

module cut_word_2d()
    translate([plate_w / 2, cut_y])
        p3d_text("OBAD 08", 12, demo_cut_family, halign = "center");

difference() {
    linear_extrude(plate_t) plate_2d();
    translate([0, 0, -1]) linear_extrude(plate_t + 2) cut_word_2d();
}
translate([0, 0, plate_t - eps]) linear_extrude(relief + eps) {
    family_grid_2d();
    style_rows_2d();
    floor_probe_2d();
}
// Badge: plaque (Background) then face (Regular), registered on one origin.
translate([0, 0, plate_t - eps]) linear_extrude(0.8 + eps) badge_2d("Background");
translate([0, 0, plate_t + 0.8 - eps]) linear_extrude(relief + eps) badge_2d("Regular");
