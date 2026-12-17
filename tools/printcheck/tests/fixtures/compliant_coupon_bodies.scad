// Fixture for test_compliant_stiffness_coupon.py body-count cases (#1049).
// demo_mode selects one production twin; each must be exactly one body.
// "xafp_nolabel" is the unlabeled twin for the label volume-delta proof.
// "arch_frame" / "arch_clamps" prove the rigid base ties both clamps
// (fixed–fixed BCs) without relying on the compliant band.
//
// include (not use): arch_frame/arch_clamps need arch_span_prod / arch_post
// from the coupon library, and -D demo_mode must reach this file's if-ladder.
demo_mode = "arch";

include <compliant-coupon.scad>
coupon_emit = false;

if (demo_mode == "arch")
    coupon_arch_specimen(0.82, "PETG", [0, 0, 0], production = true);
else if (demo_mode == "slfp")
    coupon_slfp_specimen(1.0, "PETG", [0, 0, 0], production = true);
else if (demo_mode == "xafp")
    coupon_xafp_specimen(0.8, "PETG", [0, 0, 0], production = true);
else if (demo_mode == "xafp_nolabel")
    coupon_xafp_specimen(0.8, "", [0, 0, 0], production = true);
else if (demo_mode == "let")
    coupon_let_specimen(1.2, "PETG", [0, 0, 0], production = true);
else if (demo_mode == "arch_frame")
    // Clamps + rigid base at production span — no arch band. Must be 1 body.
    coupon_arch_frame(arch_span_prod, arch_w_prod);
else if (demo_mode == "arch_clamps") {
    // Negative control: two clamps, no base, no band → 2 bodies. Without
    // this the frame check is unfalsifiable (issue #37).
    span = arch_span_prod;
    ww = arch_w_prod;
    for (x0 = [-arch_post, span])
        translate([x0, -4, 0]) cube([arch_post, 8, ww]);
}
