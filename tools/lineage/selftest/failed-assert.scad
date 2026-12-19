// Selftest fixture for scripts/lineage.sh: an empty top level that also
// fails an assert. Never printed, never gated as a design.
//
// OpenSCAD prints the assert's ERROR and then "Current top level object is
// empty" (nightly builds since 2026-12-02 prefix that second line with
// "ERROR: " — openscad/openscad f051005c92 / #7327) and exits 1. That must
// stay a failed render. base-safe.scad is the clean empty this is not: no
// assert, so the base-safety proof may count it as zero facets. A design
// that blew up mid-render must not look like one.
//
// The assertion message quotes the empty-object phrase on purpose. The
// guard may ignore only a line that is that diagnostic and nothing else.
// A filter that drops every line containing the phrase would also drop
// this assertion, and the selftest must then fail.

$fn = 8;

module lid() {
    cube([10, 10, 2], center = true);
}

assert(false, "selftest: a failing assert must not count as a clean empty (Current top level object is empty)");
