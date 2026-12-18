// print3d-text.scad — guarded text() over the vendored Print3D fonts.
// All dimensions in millimeters. Use from a design with:
//   use <print3d-text.scad>
//
// WHAT IT IS
// lib/print3d-fonts/ vendors the Print3D Fonts suite (theosib/print3d-fonts,
// SIL OFL 1.1 — provenance and license boundary in its VENDORED.md): 16
// families x 9 styles of TrueType fonts whose strokes and counters were tuned
// to a 0.4 mm nozzle and slicer-tested upstream. This file is the ONE way a
// design should reach them. It does three things raw text() cannot:
//
//   1. It REGISTERS every vendored font. The `use <...ttf>` lines below make
//      the fonts visible to text() for any file that `use`s this library, on
//      every machine and in CI, with nothing installed system-wide — so the
//      face a design renders with is the committed file, not whatever the host
//      happens to have.
//   2. It REFUSES a family or style outside the closed vocabulary. OpenSCAD
//      resolves text(font = "...") through fontconfig, and a name that matches
//      nothing is NOT an error: fontconfig silently substitutes its best guess
//      (another face of the family for a typo'd style, the system default sans
//      for a typo'd family), OpenSCAD prints no warning, exits 0, and the STL
//      ships in the wrong font — watertight, sliceable, gate-clean. Measured on
//      2021.01: "Print3D Sans Rund" renders byte-identical to the default font.
//      p3d_font() builds the font string from a vetted table, so a typo aborts.
//   3. It REFUSES text too small to print. Upstream measured, in a slicer, the
//      smallest cap height each family/style prints cleanly at on a 0.4 mm
//      nozzle; p3d_text() refuses a size whose cap height falls below that
//      floor, scaled linearly with `nozzle` (upstream's own rule).
//
// It also refuses a character the fonts do not contain — every vendored face
// carries the same 355-codepoint cmap (printable ASCII, Latin-1, Latin
// Extended-A and a few symbols, transcribed in _p3d_charset() below), and a
// missing glyph renders as nothing or as a .notdef box, silently.
//
// API (2D, at text()'s usual origin: baseline, left edge unless aligned)
//   p3d_text(s, size, family = "sans-round", style = "Regular",
//            halign = "left", valign = "baseline", spacing = 1,
//            nozzle = 0.4, allow_below_floor = false)
//       text() in a Print3D face. `size` is OpenSCAD's text size; the cap
//       height it produces is p3d_cap_h(family, size, style). `nozzle` scales the
//       printability floor; `allow_below_floor = true` waives it, for a
//       calibration coupon that deliberately prints below the measured floor
//       (never for a production label).
//   p3d_font(family = "sans-round", style = "Regular")  -> font string
//       "Print3D <Name>:style=<Style>", for a caller that must hand text() the
//       font itself (e.g. to pass direction/language). The design must still
//       `use <print3d-text.scad>` so the fonts are registered.
//   p3d_families()                     -> the 16 family slugs
//   p3d_styles()                       -> the 9 style names
//   p3d_cap_ratio(family, style = "Regular")
//                                      -> measured cap height per unit size
//   p3d_cap_h(family, size, style = "Regular")
//                                      -> cap height (mm) text() renders at size
//   p3d_size_for_cap(family, cap_h, style = "Regular")
//                                      -> the size that renders cap height cap_h
//   p3d_min_cap_h(family, style = "Regular", nozzle = 0.4)
//                                      -> printability floor, cap height mm
//   p3d_min_size(family, style = "Regular", nozzle = 0.4)
//                                      -> the same floor as a text() size
//   p3d_text_ok(s)                     -> true iff every character is in the
//                                         fonts' cmap (a pure test, no assert)
//
// FAMILIES (slug -> font family "Print3D <Name>")
//   original parametric : sans-round, sans-square, mono-round, mono-square,
//                         stencil, techno, runic
//   OFL-derived         : serif (Source Serif 4), serif-mono (Courier Prime),
//                         slab (Bitter), humanist (Atkinson Hyperlegible Next),
//                         cartoon (Baloo 2), fancy (Fraunces), gothic (Grenze
//                         Gotisch), celtic (Uncial Antiqua), fantasy (Almendra)
// STYLES: ExtraLight, Light, Regular, Bold, Black, Slanted, Italic,
//   Outline (hollow-walled glyphs), Background (a thick closed-up plaque face
//   with Regular's exact advance widths and kerning: extrude Background as the
//   base and Regular on top, same string/size/origin, for a registered
//   two-layer or two-colour badge — the demo shows it).
// stencil is the face for text cut THROUGH a wall, in its seven filled styles
// (ExtraLight, Light, Regular, Bold, Black, Slanted, Italic): every closed
// counter (O, A, B, 8, ...) has a bridge, so no island falls out. NOT in
// Outline or Background: an Outline glyph is a hollow wall whose enclosed
// interior is itself an island (measured: "OBAD 08" cut through a plate in
// stencil Outline leaves 12 bodies), and the Background plaque face frees
// pieces too (3 bodies) — use those two for raised lettering and the
// two-layer badge only. The demo cuts a word through its plate and
// tools/printcheck/tests/test_print3d_text_demo.py asserts the plate stays
// one body, that every filled stencil style keeps a cut plate in one piece,
// and that Outline, Background and a non-stencil face do not.
// For a numeral that must be byte-identical across OpenSCAD/FreeType builds,
// stencil-glyphs.scad remains the primitives-only alternative.
//
// THE FLOOR, AND WHERE EACH NUMBER COMES FROM
// Upstream's README "Font Catalog" table (commit 258df7c, OrcaSlicer 2.5.2,
// 0.4 mm nozzle, 0.42 mm line, 0.20 mm layers) gives a minimum cap height per
// family for Regular (Arachne / Classic walls) and for ExtraLight / Light
// (Classic), and >= 10.0 mm for every Outline face. The floor here is the MAX
// of the walls columns, so it holds whichever wall generator the slicer uses:
//
//   family       Regular A/C   ExtraLight / Light   -> floors R / EL / L
//   sans-round   3.5 / 3.5     6.0 / 3.5               3.5 / 6.0 / 3.5
//   sans-square  3.5 / 3.5     6.0 / 3.5               3.5 / 6.0 / 3.5
//   mono-round   3.5 / 3.5     6.0 / 3.5               3.5 / 6.0 / 3.5
//   mono-square  3.5 / 3.5     6.0 / 3.5               3.5 / 6.0 / 3.5
//   stencil      5.0 / 3.5     8.0 / 5.0               5.0 / 8.0 / 5.0
//   techno       3.5 / 3.5     6.0 / 3.5               3.5 / 6.0 / 3.5
//   runic        3.5 (A only)  6.0 / 6.0 (A)           3.5 / 6.0 / 6.0
//   serif        3.5 / 3.5     10.0 / 5.0              3.5 / 10.0 / 5.0
//   serif-mono   3.5 / 3.5     5.0 / 4.0               3.5 / 5.0 / 4.0
//   slab         4.0 / 3.5     10.0 / 6.0              4.0 / 10.0 / 6.0
//   humanist     3.5 / 3.5     6.0 / 4.0               3.5 / 6.0 / 4.0
//   cartoon      3.5 / 3.5     6.0 / 5.0               3.5 / 6.0 / 5.0
//   fancy        3.5 / 4.0     8.0 / 6.0               4.0 / 8.0 / 6.0
//   gothic       3.5 / 3.5     8.0 / 5.0               3.5 / 8.0 / 5.0
//   celtic       3.5 / 5.0     10.0 / 10.0             5.0 / 10.0 / 10.0
//   fantasy      3.5 / 5.0     10.0 (A) / 10.0         5.0 / 10.0 / 10.0
//
// Bold, Black, Slanted, Italic and Background were NOT slicer-measured
// upstream; they get Regular's floor. That is a lower bound, not a promise —
// Black in particular narrows its counters (upstream's own theoretical
// estimate puts it up to ~1.8x Regular's floor), so print a coupon before
// shipping small Black text. 3.5 mm is also the bottom of upstream's sweep
// (3.5-10 mm), not a measured failure point: a 3.5 floor means "fine at the
// smallest size tested".
//
// Cap height is measured here, not assumed. OpenSCAD's `size` is close to but
// not equal to cap height for these faces, and the styles of one family
// differ: Serif ExtraLight's H is 7% shorter than Serif Regular's, Celtic
// Black's 9% taller, an Outline face's H (its outer wall) ~9% taller and a
// Background face's (its plaque) ~25%. _p3d_table() carries the H height per
// unit size of every one of the 144 faces (OpenSCAD 2021.01, the vendored
// files), and scripts/print3d-fonts-check.sh re-measures all 144 on every
// check.sh run and fails on a drift over 1%. p3d_cap_h() reports a face's own
// H. The floor guard judges a face on the smaller of its own ratio and its
// family's Regular one, so a short light face is held to its real cap height
// while an Outline wall or a Background plaque cannot pass a letter that is
// smaller than the floor it was measured at (_p3d_floor_ratio()).
//
// GUARDS (every one has a refusing case in print3d-text-guards.conf)
//   family in p3d_families(); style in p3d_styles(); s a non-empty string
//   whose every character is in the fonts' cmap; size > 0; nozzle > 0;
//   spacing > 0; halign in left/center/right and valign in
//   top/center/baseline/bottom (text() silently ignores anything else);
//   allow_below_floor a boolean; size x _p3d_floor_ratio(family, style) >=
//   p3d_min_cap_h(family, style, nozzle) unless allow_below_floor.
//
// $fn/$fa/$fs are the caller's: nothing here is a fit, so glyph curves follow
// the design's quality preset like any text() would.
//
// Fonts: SIL OFL 1.1 (see lib/print3d-fonts/VENDORED.md). Geometry rendered
// with them is a document created using the fonts, so it is not covered by
// the OFL and needs no notice or disclosure on a product page.

// ---------------------------------------------------------------------------
// Font registration: every vendored face, one line each. Keep this list and
// lib/print3d-fonts/dist/ in step — scripts/print3d-fonts-check.sh fails if a
// vendored .ttf is missing here, and check.sh's library-link pass fails if a
// line here names a file that is not vendored.
// ---------------------------------------------------------------------------
use <print3d-fonts/dist/Print3D_Sans_Round/Print3DSansRound-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Sans_Round/Print3DSansRound-Light.ttf>
use <print3d-fonts/dist/Print3D_Sans_Round/Print3DSansRound-Regular.ttf>
use <print3d-fonts/dist/Print3D_Sans_Round/Print3DSansRound-Bold.ttf>
use <print3d-fonts/dist/Print3D_Sans_Round/Print3DSansRound-Black.ttf>
use <print3d-fonts/dist/Print3D_Sans_Round/Print3DSansRound-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Sans_Round/Print3DSansRound-Italic.ttf>
use <print3d-fonts/dist/Print3D_Sans_Round/Print3DSansRound-Outline.ttf>
use <print3d-fonts/dist/Print3D_Sans_Round/Print3DSansRound-Background.ttf>
use <print3d-fonts/dist/Print3D_Sans_Square/Print3DSansSquare-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Sans_Square/Print3DSansSquare-Light.ttf>
use <print3d-fonts/dist/Print3D_Sans_Square/Print3DSansSquare-Regular.ttf>
use <print3d-fonts/dist/Print3D_Sans_Square/Print3DSansSquare-Bold.ttf>
use <print3d-fonts/dist/Print3D_Sans_Square/Print3DSansSquare-Black.ttf>
use <print3d-fonts/dist/Print3D_Sans_Square/Print3DSansSquare-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Sans_Square/Print3DSansSquare-Italic.ttf>
use <print3d-fonts/dist/Print3D_Sans_Square/Print3DSansSquare-Outline.ttf>
use <print3d-fonts/dist/Print3D_Sans_Square/Print3DSansSquare-Background.ttf>
use <print3d-fonts/dist/Print3D_Mono_Round/Print3DMonoRound-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Mono_Round/Print3DMonoRound-Light.ttf>
use <print3d-fonts/dist/Print3D_Mono_Round/Print3DMonoRound-Regular.ttf>
use <print3d-fonts/dist/Print3D_Mono_Round/Print3DMonoRound-Bold.ttf>
use <print3d-fonts/dist/Print3D_Mono_Round/Print3DMonoRound-Black.ttf>
use <print3d-fonts/dist/Print3D_Mono_Round/Print3DMonoRound-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Mono_Round/Print3DMonoRound-Italic.ttf>
use <print3d-fonts/dist/Print3D_Mono_Round/Print3DMonoRound-Outline.ttf>
use <print3d-fonts/dist/Print3D_Mono_Round/Print3DMonoRound-Background.ttf>
use <print3d-fonts/dist/Print3D_Mono_Square/Print3DMonoSquare-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Mono_Square/Print3DMonoSquare-Light.ttf>
use <print3d-fonts/dist/Print3D_Mono_Square/Print3DMonoSquare-Regular.ttf>
use <print3d-fonts/dist/Print3D_Mono_Square/Print3DMonoSquare-Bold.ttf>
use <print3d-fonts/dist/Print3D_Mono_Square/Print3DMonoSquare-Black.ttf>
use <print3d-fonts/dist/Print3D_Mono_Square/Print3DMonoSquare-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Mono_Square/Print3DMonoSquare-Italic.ttf>
use <print3d-fonts/dist/Print3D_Mono_Square/Print3DMonoSquare-Outline.ttf>
use <print3d-fonts/dist/Print3D_Mono_Square/Print3DMonoSquare-Background.ttf>
use <print3d-fonts/dist/Print3D_Stencil/Print3DStencil-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Stencil/Print3DStencil-Light.ttf>
use <print3d-fonts/dist/Print3D_Stencil/Print3DStencil-Regular.ttf>
use <print3d-fonts/dist/Print3D_Stencil/Print3DStencil-Bold.ttf>
use <print3d-fonts/dist/Print3D_Stencil/Print3DStencil-Black.ttf>
use <print3d-fonts/dist/Print3D_Stencil/Print3DStencil-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Stencil/Print3DStencil-Italic.ttf>
use <print3d-fonts/dist/Print3D_Stencil/Print3DStencil-Outline.ttf>
use <print3d-fonts/dist/Print3D_Stencil/Print3DStencil-Background.ttf>
use <print3d-fonts/dist/Print3D_Techno/Print3DTechno-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Techno/Print3DTechno-Light.ttf>
use <print3d-fonts/dist/Print3D_Techno/Print3DTechno-Regular.ttf>
use <print3d-fonts/dist/Print3D_Techno/Print3DTechno-Bold.ttf>
use <print3d-fonts/dist/Print3D_Techno/Print3DTechno-Black.ttf>
use <print3d-fonts/dist/Print3D_Techno/Print3DTechno-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Techno/Print3DTechno-Italic.ttf>
use <print3d-fonts/dist/Print3D_Techno/Print3DTechno-Outline.ttf>
use <print3d-fonts/dist/Print3D_Techno/Print3DTechno-Background.ttf>
use <print3d-fonts/dist/Print3D_Runic/Print3DRunic-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Runic/Print3DRunic-Light.ttf>
use <print3d-fonts/dist/Print3D_Runic/Print3DRunic-Regular.ttf>
use <print3d-fonts/dist/Print3D_Runic/Print3DRunic-Bold.ttf>
use <print3d-fonts/dist/Print3D_Runic/Print3DRunic-Black.ttf>
use <print3d-fonts/dist/Print3D_Runic/Print3DRunic-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Runic/Print3DRunic-Italic.ttf>
use <print3d-fonts/dist/Print3D_Runic/Print3DRunic-Outline.ttf>
use <print3d-fonts/dist/Print3D_Runic/Print3DRunic-Background.ttf>
use <print3d-fonts/dist/Print3D_Serif/Print3DSerif-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Serif/Print3DSerif-Light.ttf>
use <print3d-fonts/dist/Print3D_Serif/Print3DSerif-Regular.ttf>
use <print3d-fonts/dist/Print3D_Serif/Print3DSerif-Bold.ttf>
use <print3d-fonts/dist/Print3D_Serif/Print3DSerif-Black.ttf>
use <print3d-fonts/dist/Print3D_Serif/Print3DSerif-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Serif/Print3DSerif-Italic.ttf>
use <print3d-fonts/dist/Print3D_Serif/Print3DSerif-Outline.ttf>
use <print3d-fonts/dist/Print3D_Serif/Print3DSerif-Background.ttf>
use <print3d-fonts/dist/Print3D_Serif_Mono/Print3DSerifMono-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Serif_Mono/Print3DSerifMono-Light.ttf>
use <print3d-fonts/dist/Print3D_Serif_Mono/Print3DSerifMono-Regular.ttf>
use <print3d-fonts/dist/Print3D_Serif_Mono/Print3DSerifMono-Bold.ttf>
use <print3d-fonts/dist/Print3D_Serif_Mono/Print3DSerifMono-Black.ttf>
use <print3d-fonts/dist/Print3D_Serif_Mono/Print3DSerifMono-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Serif_Mono/Print3DSerifMono-Italic.ttf>
use <print3d-fonts/dist/Print3D_Serif_Mono/Print3DSerifMono-Outline.ttf>
use <print3d-fonts/dist/Print3D_Serif_Mono/Print3DSerifMono-Background.ttf>
use <print3d-fonts/dist/Print3D_Slab/Print3DSlab-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Slab/Print3DSlab-Light.ttf>
use <print3d-fonts/dist/Print3D_Slab/Print3DSlab-Regular.ttf>
use <print3d-fonts/dist/Print3D_Slab/Print3DSlab-Bold.ttf>
use <print3d-fonts/dist/Print3D_Slab/Print3DSlab-Black.ttf>
use <print3d-fonts/dist/Print3D_Slab/Print3DSlab-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Slab/Print3DSlab-Italic.ttf>
use <print3d-fonts/dist/Print3D_Slab/Print3DSlab-Outline.ttf>
use <print3d-fonts/dist/Print3D_Slab/Print3DSlab-Background.ttf>
use <print3d-fonts/dist/Print3D_Humanist/Print3DHumanist-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Humanist/Print3DHumanist-Light.ttf>
use <print3d-fonts/dist/Print3D_Humanist/Print3DHumanist-Regular.ttf>
use <print3d-fonts/dist/Print3D_Humanist/Print3DHumanist-Bold.ttf>
use <print3d-fonts/dist/Print3D_Humanist/Print3DHumanist-Black.ttf>
use <print3d-fonts/dist/Print3D_Humanist/Print3DHumanist-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Humanist/Print3DHumanist-Italic.ttf>
use <print3d-fonts/dist/Print3D_Humanist/Print3DHumanist-Outline.ttf>
use <print3d-fonts/dist/Print3D_Humanist/Print3DHumanist-Background.ttf>
use <print3d-fonts/dist/Print3D_Cartoon/Print3DCartoon-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Cartoon/Print3DCartoon-Light.ttf>
use <print3d-fonts/dist/Print3D_Cartoon/Print3DCartoon-Regular.ttf>
use <print3d-fonts/dist/Print3D_Cartoon/Print3DCartoon-Bold.ttf>
use <print3d-fonts/dist/Print3D_Cartoon/Print3DCartoon-Black.ttf>
use <print3d-fonts/dist/Print3D_Cartoon/Print3DCartoon-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Cartoon/Print3DCartoon-Italic.ttf>
use <print3d-fonts/dist/Print3D_Cartoon/Print3DCartoon-Outline.ttf>
use <print3d-fonts/dist/Print3D_Cartoon/Print3DCartoon-Background.ttf>
use <print3d-fonts/dist/Print3D_Fancy/Print3DFancy-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Fancy/Print3DFancy-Light.ttf>
use <print3d-fonts/dist/Print3D_Fancy/Print3DFancy-Regular.ttf>
use <print3d-fonts/dist/Print3D_Fancy/Print3DFancy-Bold.ttf>
use <print3d-fonts/dist/Print3D_Fancy/Print3DFancy-Black.ttf>
use <print3d-fonts/dist/Print3D_Fancy/Print3DFancy-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Fancy/Print3DFancy-Italic.ttf>
use <print3d-fonts/dist/Print3D_Fancy/Print3DFancy-Outline.ttf>
use <print3d-fonts/dist/Print3D_Fancy/Print3DFancy-Background.ttf>
use <print3d-fonts/dist/Print3D_Gothic/Print3DGothic-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Gothic/Print3DGothic-Light.ttf>
use <print3d-fonts/dist/Print3D_Gothic/Print3DGothic-Regular.ttf>
use <print3d-fonts/dist/Print3D_Gothic/Print3DGothic-Bold.ttf>
use <print3d-fonts/dist/Print3D_Gothic/Print3DGothic-Black.ttf>
use <print3d-fonts/dist/Print3D_Gothic/Print3DGothic-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Gothic/Print3DGothic-Italic.ttf>
use <print3d-fonts/dist/Print3D_Gothic/Print3DGothic-Outline.ttf>
use <print3d-fonts/dist/Print3D_Gothic/Print3DGothic-Background.ttf>
use <print3d-fonts/dist/Print3D_Celtic/Print3DCeltic-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Celtic/Print3DCeltic-Light.ttf>
use <print3d-fonts/dist/Print3D_Celtic/Print3DCeltic-Regular.ttf>
use <print3d-fonts/dist/Print3D_Celtic/Print3DCeltic-Bold.ttf>
use <print3d-fonts/dist/Print3D_Celtic/Print3DCeltic-Black.ttf>
use <print3d-fonts/dist/Print3D_Celtic/Print3DCeltic-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Celtic/Print3DCeltic-Italic.ttf>
use <print3d-fonts/dist/Print3D_Celtic/Print3DCeltic-Outline.ttf>
use <print3d-fonts/dist/Print3D_Celtic/Print3DCeltic-Background.ttf>
use <print3d-fonts/dist/Print3D_Fantasy/Print3DFantasy-ExtraLight.ttf>
use <print3d-fonts/dist/Print3D_Fantasy/Print3DFantasy-Light.ttf>
use <print3d-fonts/dist/Print3D_Fantasy/Print3DFantasy-Regular.ttf>
use <print3d-fonts/dist/Print3D_Fantasy/Print3DFantasy-Bold.ttf>
use <print3d-fonts/dist/Print3D_Fantasy/Print3DFantasy-Black.ttf>
use <print3d-fonts/dist/Print3D_Fantasy/Print3DFantasy-Slanted.ttf>
use <print3d-fonts/dist/Print3D_Fantasy/Print3DFantasy-Italic.ttf>
use <print3d-fonts/dist/Print3D_Fantasy/Print3DFantasy-Outline.ttf>
use <print3d-fonts/dist/Print3D_Fantasy/Print3DFantasy-Background.ttf>

// ---------------------------------------------------------------------------
// The family table. One row per family:
//   [slug, family name, cap ratios, Regular floor, ExtraLight floor, Light floor]
// Floors are cap heights in mm at a 0.4 mm nozzle (sources in the header).
// Cap ratios are the measured H height (mm) per unit text() size of each
// face, in p3d_styles() order: ExtraLight, Light, Regular, Bold, Black,
// Slanted, Italic, Outline, Background — all 144 re-measured by
// scripts/print3d-fonts-check.sh.
// ---------------------------------------------------------------------------
function _p3d_table() = [
    ["sans-round", "Sans Round",  [0.9724, 0.9718, 0.9721, 0.9726, 0.9725, 0.9720, 0.9730, 1.0602, 1.2182],
                                   3.5,  6.0,  3.5],
    ["sans-square", "Sans Square", [0.9725, 0.9728, 0.9722, 0.9722, 0.9728, 0.9725, 0.9722, 1.0611, 1.2214],
                                   3.5,  6.0,  3.5],
    ["mono-round", "Mono Round",  [0.9724, 0.9718, 0.9721, 0.9726, 0.9727, 0.9720, 0.9730, 1.0602, 1.2182],
                                   3.5,  6.0,  3.5],
    ["mono-square", "Mono Square", [0.9725, 0.9728, 0.9722, 0.9722, 0.9722, 0.9725, 0.9722, 1.0611, 1.2214],
                                   3.5,  6.0,  3.5],
    ["stencil",    "Stencil",     [0.9724, 0.9723, 0.9725, 0.9721, 0.9723, 0.9725, 0.9722, 1.0614, 1.2214],
                                   5.0,  8.0,  5.0],
    ["techno",     "Techno",      [0.9728, 0.9728, 0.9728, 0.9728, 0.9728, 0.9728, 0.9728, 1.0611, 1.2208],
                                   3.5,  6.0,  3.5],
    ["runic",      "Runic",       [0.9726, 0.9724, 0.9723, 0.9721, 0.9721, 0.9722, 0.9722, 1.0614, 1.2173],
                                   3.5,  6.0,  6.0],
    ["serif",      "Serif",       [0.9728, 0.9837, 1.0473, 0.9888, 0.9834, 1.0473, 1.0032, 1.1289, 1.2918],
                                   3.5, 10.0,  5.0],
    ["serif-mono", "Serif Mono",  [0.9446, 0.9613, 1.0106, 1.0003, 1.0554, 1.0106, 1.0112, 1.0950, 1.2663],
                                   3.5,  5.0,  4.0],
    ["slab",       "Slab",        [0.9723, 0.9835, 0.9949, 0.9865, 0.9833, 0.9949, 0.9942, 1.0780, 1.2447],
                                   4.0, 10.0,  6.0],
    ["humanist",   "Humanist",    [0.9722, 0.9834, 0.9862, 0.9837, 1.0003, 0.9862, 0.9856, 1.0691, 1.2307],
                                   3.5,  6.0,  4.0],
    ["cartoon",    "Cartoon",     [0.9400, 0.9590, 0.9840, 0.9853, 1.0000, 0.9841, 0.9841, 1.0682, 1.2282],
                                   3.5,  6.0,  5.0],
    ["fancy",      "Fancy",       [0.9728, 0.9834, 0.9984, 0.9875, 0.9830, 0.9984, 1.0000, 1.0842, 1.2614],
                                   4.0,  8.0,  6.0],
    ["gothic",     "Gothic",      [0.9725, 0.9853, 1.0019, 0.9896, 0.9846, 1.0024, 1.0019, 1.0838, 1.2463],
                                   3.5,  8.0,  5.0],
    ["celtic",     "Celtic",      [0.9339, 0.9616, 1.0130, 1.0666, 1.1021, 1.0130, 1.0130, 1.1024, 1.2557],
                                   5.0, 10.0, 10.0],
    ["fantasy",    "Fantasy",     [0.9417, 0.9597, 1.0074, 0.9980, 1.0511, 1.0074, 1.0058, 1.0910, 1.2519],
                                   5.0, 10.0, 10.0],
];

function _p3d_outline_floor() = 10.0;   // every Outline face, 0.4 mm nozzle
function _p3d_ref_nozzle()    = 0.4;    // the nozzle the floors were measured on

// The cmap every vendored face carries (identical across all 144 files;
// scripts/print3d-fonts-check.sh re-reads the fonts and fails if not), as
// inclusive codepoint ranges.
function _p3d_charset() = [  // decimal: OpenSCAD 2021.01 has no hex literals
    [   32,   126],  // U+0020-U+007E
    [  160,   172],  // U+00A0-U+00AC
    [  174,   383],  // U+00AE-U+017F
    [  402,   402],  // U+0192
    [  710,   710],  // U+02C6
    [  732,   732],  // U+02DC
    [  916,   916],  // U+0394
    [  937,   937],  // U+03A9
    [  956,   956],  // U+03BC
    [  960,   960],  // U+03C0
    [ 8211,  8212],  // U+2013-U+2014
    [ 8216,  8218],  // U+2018-U+201A
    [ 8220,  8222],  // U+201C-U+201E
    [ 8224,  8224],  // U+2020
    [ 8226,  8226],  // U+2022
    [ 8230,  8230],  // U+2026
    [ 8240,  8240],  // U+2030
    [ 8242,  8243],  // U+2032-U+2033
    [ 8249,  8250],  // U+2039-U+203A
    [ 8364,  8364],  // U+20AC
    [ 8482,  8482],  // U+2122
    [ 8592,  8595],  // U+2190-U+2193
    [ 8722,  8722],  // U+2212
    [ 8734,  8734],  // U+221E
    [ 8776,  8776],  // U+2248
    [ 8800,  8800],  // U+2260
    [ 8804,  8805],  // U+2264-U+2265
    [ 9733,  9733],  // U+2605
    [10003, 10003],  // U+2713
];

// ---------------------------------------------------------------------------
// Vocabulary
// ---------------------------------------------------------------------------
function p3d_families() = [for (r = _p3d_table()) r[0]];
function p3d_styles() = ["ExtraLight", "Light", "Regular", "Bold", "Black",
                         "Slanted", "Italic", "Outline", "Background"];

function _p3d_in(x, list) = len([for (y = list) if (y == x) 1]) > 0;
function _p3d_row(family) = [for (r = _p3d_table()) if (r[0] == family) r][0];

function _p3d_family_ok(who, family) =
    assert(is_string(family) && _p3d_in(family, p3d_families()),
           str(who, ": unknown family \"", family, "\" (one of ",
               p3d_families(), ") — fontconfig would silently substitute another font"))
    true;
function _p3d_style_ok(who, style) =
    assert(is_string(style) && _p3d_in(style, p3d_styles()),
           str(who, ": unknown style \"", style, "\" (one of ", p3d_styles(),
               ") — fontconfig would silently substitute another style"))
    true;
function _p3d_nozzle_ok(who, nozzle) =
    assert(is_num(nozzle) && nozzle > 0,
           str(who, ": nozzle must be a positive diameter (mm), got ", nozzle))
    true;

// ---------------------------------------------------------------------------
// Public functions
// ---------------------------------------------------------------------------
function p3d_font(family = "sans-round", style = "Regular") =
    assert(_p3d_family_ok("p3d_font", family))
    assert(_p3d_style_ok("p3d_font", style))
    str("Print3D ", _p3d_row(family)[1], ":style=", style);

function _p3d_style_index(style) =
    [for (i = [0 : len(p3d_styles()) - 1]) if (p3d_styles()[i] == style) i][0];

function p3d_cap_ratio(family, style = "Regular") =
    assert(_p3d_family_ok("p3d_cap_ratio", family))
    assert(_p3d_style_ok("p3d_cap_ratio", style))
    _p3d_row(family)[2][_p3d_style_index(style)];

function p3d_cap_h(family, size, style = "Regular") =
    assert(_p3d_family_ok("p3d_cap_h", family))
    assert(_p3d_style_ok("p3d_cap_h", style))
    assert(is_num(size) && size > 0,
           str("p3d_cap_h: size must be positive (mm), got ", size))
    size * p3d_cap_ratio(family, style);

function p3d_size_for_cap(family, cap_h, style = "Regular") =
    assert(_p3d_family_ok("p3d_size_for_cap", family))
    assert(_p3d_style_ok("p3d_size_for_cap", style))
    assert(is_num(cap_h) && cap_h > 0,
           str("p3d_size_for_cap: cap_h must be positive (mm), got ", cap_h))
    cap_h / p3d_cap_ratio(family, style);

// The ratio the printability floor is judged on: the face's own, but never
// more than Regular's. A lighter face's H is shorter than Regular's (Serif
// ExtraLight by 7%), so its own ratio is what keeps a too-small light word
// out. An Outline face's H is its outer wall and a Background face's is its
// plaque, both taller than the letter the floor was measured on, and a heavy
// face may be taller too — judging those on their own ratio would let a
// smaller letter through, so the smaller of the two decides.
function _p3d_floor_ratio(family, style) =
    min(p3d_cap_ratio(family, style), p3d_cap_ratio(family, "Regular"));

function p3d_min_cap_h(family, style = "Regular", nozzle = 0.4) =
    assert(_p3d_family_ok("p3d_min_cap_h", family))
    assert(_p3d_style_ok("p3d_min_cap_h", style))
    assert(_p3d_nozzle_ok("p3d_min_cap_h", nozzle))
    let (r = _p3d_row(family),
         base = style == "Outline"    ? _p3d_outline_floor()
              : style == "ExtraLight" ? r[4]
              : style == "Light"      ? r[5]
              :                         r[3])
    base * nozzle / _p3d_ref_nozzle();

function p3d_min_size(family, style = "Regular", nozzle = 0.4) =
    assert(_p3d_family_ok("p3d_min_size", family))
    assert(_p3d_style_ok("p3d_min_size", style))
    assert(_p3d_nozzle_ok("p3d_min_size", nozzle))
    p3d_min_cap_h(family, style, nozzle) / _p3d_floor_ratio(family, style);

function _p3d_cp_ok(cp) =
    len([for (r = _p3d_charset()) if (cp >= r[0] && cp <= r[1]) 1]) > 0;

function p3d_text_ok(s) =
    is_string(s) && len([for (i = [0 : 1 : len(s) - 1])
                             if (!_p3d_cp_ok(ord(s[i]))) 1]) == 0;

// The first character outside the cmap, for the guard's message.
function _p3d_bad_char(s) =
    [for (i = [0 : 1 : len(s) - 1]) if (!_p3d_cp_ok(ord(s[i]))) s[i]][0];

// ---------------------------------------------------------------------------
// The module
// ---------------------------------------------------------------------------
module p3d_text(s, size, family = "sans-round", style = "Regular",
                halign = "left", valign = "baseline", spacing = 1,
                nozzle = 0.4, allow_below_floor = false) {
    // One assert chain, not module-scope assignments: OpenSCAD evaluates a
    // module's assignments BEFORE its statements, so a `cap = p3d_cap_h(...)`
    // here would fire p3d_cap_h's guard (or compute on garbage) ahead of the
    // checks below. Each message is built only on failure — an assert message
    // is evaluated eagerly, and a message that inspects a bad character would
    // otherwise WARN on every valid string.
    assert(_p3d_family_ok("p3d_text", family))
    assert(_p3d_style_ok("p3d_text", style))
    assert(is_string(s), str("p3d_text: s must be a string, got ", s))
    assert(len(s) > 0, "p3d_text: text must not be empty")
    assert(p3d_text_ok(s), p3d_text_ok(s) ? "" :
           let (c = _p3d_bad_char(s))
           str("p3d_text: character '", c, "' (U+", _p3d_hex4(ord(c)),
               ") is not in the Print3D fonts — it would render as nothing"))
    assert(is_num(size) && size > 0,
           str("p3d_text: size must be positive (mm), got ", size))
    assert(_p3d_nozzle_ok("p3d_text", nozzle))
    assert(is_num(spacing) && spacing > 0,
           str("p3d_text: spacing must be positive (1 = the font's own), got ", spacing))
    assert(_p3d_in(halign, ["left", "center", "right"]),
           str("p3d_text: halign must be left, center or right, got ", halign,
               " — text() ignores anything else silently"))
    assert(_p3d_in(valign, ["top", "center", "baseline", "bottom"]),
           str("p3d_text: valign must be top, center, baseline or bottom, got ",
               valign, " — text() ignores anything else silently"))
    assert(is_bool(allow_below_floor),
           str("p3d_text: allow_below_floor must be true or false, got ",
               allow_below_floor))
    let (cap = size * _p3d_floor_ratio(family, style),
         floor_cap = p3d_min_cap_h(family, style, nozzle),
         // 1e-9: p3d_min_size() divides by the ratio this multiplies by,
         // so a size taken from it must not miss by a ulp.
         ok = allow_below_floor || cap >= floor_cap - 1e-9)
    assert(ok, ok ? "" :
           str("p3d_text: cap height ", cap, " mm (size ", size,
               ") is below the ", family, " ", style,
               " printability floor of ", floor_cap, " mm cap height on a ",
               nozzle, " mm nozzle — use size >= ",
               p3d_min_size(family, style, nozzle),
               " (allow_below_floor = true only for a calibration coupon)"))
    text(s, size = size, font = p3d_font(family, style),
         halign = halign, valign = valign, spacing = spacing);
}

// Uppercase hex, zero-padded to 4 digits (U+00E9), for the charset message.
function _p3d_hex(n) =
    let (d = "0123456789ABCDEF")
    n < 16 ? d[n] : str(_p3d_hex(floor(n / 16)), d[n % 16]);
function _p3d_hex4(n) =
    let (h = _p3d_hex(n))
    str(len(h) == 1 ? "000" : len(h) == 2 ? "00" : len(h) == 3 ? "0" : "", h);
