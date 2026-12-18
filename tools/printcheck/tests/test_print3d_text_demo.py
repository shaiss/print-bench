"""The Print3D Stencil no-islands proof, run as a test.

lib/print3d-text-demo.scad puts every specimen on one plate and cuts a word
("OBAD 08" — six closed counters) THROUGH that plate in ``demo_cut_family``,
"stencil" by default. Upstream's claim for Print3D Stencil is that every closed
counter carries a bridge, so a through-cut leaves no island; the plate is then
ONE body exactly when that claim holds for the vendored font files. check.sh
CGAL-renders the demo but fails it only on ERROR/WARNING, never on the body
count, so a re-vendor that broke the bridges (or a wrapper change that quietly
mapped "stencil" to another face) would pass check.sh. This test closes that:

- render the demo as committed and assert fusecheck counts exactly 1 body;
- render it with ``-D demo_cut_family="sans-round"`` — an unbridged face whose
  counters fall out — and assert MORE than 1: the negative control proving
  the count is measuring the bridges, not just the plate.

The demo cuts in Regular, so the same word is also cut through a bare plate
in every other stencil style. The bridges are only a property of the seven
filled styles: an Outline glyph is a hollow wall whose enclosed interior is
itself an island, and the Background plaque face frees pieces too. So the
filled styles must keep the plate in one piece, Outline and Background must
NOT (they are documented as raised-lettering / badge-base faces, never a
through-cut), and the two lists together must be exactly the wrapper's
``p3d_styles()`` — a style added upstream cannot slip in unclassified.

It runs in the ``printcheck unit tests`` CI job (``printcheck-tests``), which
the classifier forces on any ``lib/`` change (geo-infra) — so a PR that could
move a bridge re-proves it. Where ``openscad`` or ``xvfb-run`` is absent both
tests SKIP (never error), which is why the CI job matters.

Honours OPENSCAD_BIN / OPENSCAD_ARGS like the repo scripts do, and sets
OPENSCADPATH itself: without it ``use <print3d-text.scad>`` resolves to
nothing, OpenSCAD only WARNs, and the plate renders uncut — one body, a false
pass — so a WARNING in the render log fails the test outright.
"""

import os
import re
import shutil
import subprocess
from pathlib import Path

import pytest

from printcheck.fusecheck import count_stl

REPO = Path(__file__).resolve().parents[3]
DEMO = REPO / "lib" / "print3d-text-demo.scad"
WRAPPER = REPO / "lib" / "print3d-text.scad"

# Stencil styles whose through-cut keeps every counter tethered, and the two
# whose cut frees islands (lib/print3d-text.scad header; CLAUDE.md).
STENCIL_THROUGH_CUT = ["ExtraLight", "Light", "Regular", "Bold", "Black",
                       "Slanted", "Italic"]
STENCIL_NOT_THROUGH_CUT = ["Outline", "Background"]

# "OBAD 08": six closed counters. 14 mm clears every stencil floor, Outline's
# 10 mm cap height included; the plate is wide and tall enough that no glyph
# or plaque reaches its edge, so a split can only come from a freed island.
CUT_SCAD = """use <print3d-text.scad>
$fn = 8;
difference() {{
  translate([-70, -20, 0]) cube([140, 40, 2.2]);
  translate([0, 0, -1]) linear_extrude(4.2)
    p3d_text("OBAD 08", 14, "stencil", "{style}",
             halign = "center", valign = "center");
}}
"""
OPENSCAD = os.environ.get("OPENSCAD_BIN", "openscad")

needs_openscad = pytest.mark.skipif(
    shutil.which(OPENSCAD) is None or shutil.which("xvfb-run") is None,
    reason=f"needs {OPENSCAD} and xvfb-run on PATH (headless CGAL render); "
           "the printcheck-tests CI job installs both",
)


def _render_demo(out: Path, *defines: str, scad: Path = DEMO) -> Path:
    """Full CGAL render of the demo (or another file) to a binary STL,
    exactly as check.sh renders the demo."""
    env = dict(os.environ, OPENSCADPATH=f"{REPO / 'lib'}:{REPO}")
    cmd = ["xvfb-run", "-a", OPENSCAD,
           *os.environ.get("OPENSCAD_ARGS", "").split(),
           "--export-format", "binstl", "-o", str(out)]
    for d in defines:
        cmd += ["-D", d]
    cmd.append(str(scad))
    run = subprocess.run(cmd, capture_output=True, text=True, timeout=900,
                         env=env, cwd=str(REPO))
    log = run.stdout + run.stderr
    assert run.returncode == 0, f"openscad failed ({run.returncode}):\n{log[-3000:]}"
    # check.sh's own bar for a demo: a WARNING is a regression, and here the
    # specific one to fear is an unresolved use rendering the plate uncut.
    assert "ERROR" not in log and "WARNING" not in log, log[-3000:]
    assert out.is_file() and out.stat().st_size > 84, "no mesh exported"
    return out


@needs_openscad
def test_stencil_cut_leaves_one_body(tmp_path):
    """Every counter of "OBAD 08" bridged: the whole demo (cut plate plus the
    raised specimens fused onto it) is exactly one separable body."""
    stl = _render_demo(tmp_path / "demo-stencil.stl")
    bodies, dropped = count_stl(str(stl), [])
    assert dropped == 0
    assert bodies == 1, (
        f"the demo plate split into {bodies} bodies — a Print3D Stencil "
        "counter came loose, so a bridge is missing from the vendored face "
        "or 'stencil' no longer maps to it")


@needs_openscad
def test_unbridged_face_frees_the_counters(tmp_path):
    """The negative control: cut the same word in an unbridged face and the
    counters (O, B, A, D, 0, 8 — at least six islands) must come loose. If
    this ever reads 1 the test above is not measuring the bridges."""
    stl = _render_demo(tmp_path / "demo-unbridged.stl",
                       'demo_cut_family="sans-round"')
    bodies, _ = count_stl(str(stl), [])
    assert bodies > 1, "cutting in an unbridged face freed no counter"


def _stencil_cut_bodies(tmp_path: Path, style: str) -> int:
    scad = tmp_path / f"cut-{style}.scad"
    scad.write_text(CUT_SCAD.format(style=style))
    stl = _render_demo(tmp_path / f"cut-{style}.stl", scad=scad)
    bodies, _ = count_stl(str(stl), [])
    return bodies


def test_stencil_style_lists_cover_every_style():
    """The two lists below the docstring are exactly p3d_styles(), so a style
    the wrapper accepts is always classified for through-cuts."""
    m = re.search(r"function p3d_styles\(\)\s*=\s*\[([^\]]*)\]",
                  WRAPPER.read_text())
    assert m, "p3d_styles() not found in lib/print3d-text.scad"
    styles = re.findall(r'"([^"]+)"', m.group(1))
    assert sorted(STENCIL_THROUGH_CUT + STENCIL_NOT_THROUGH_CUT) == sorted(styles)


@needs_openscad
@pytest.mark.parametrize("style", STENCIL_THROUGH_CUT)
def test_filled_stencil_style_cut_stays_one_body(tmp_path, style):
    bodies = _stencil_cut_bodies(tmp_path, style)
    assert bodies == 1, (
        f'"OBAD 08" cut through a plate in stencil {style} split it into '
        f"{bodies} bodies — a counter in that style is not bridged")


@needs_openscad
@pytest.mark.parametrize("style", STENCIL_NOT_THROUGH_CUT)
def test_outline_and_background_are_not_through_cut_faces(tmp_path, style):
    """The documented exceptions, measured: if one of these ever reads 1 the
    vendored face changed, and the wrapper header and CLAUDE.md should say
    it is now through-cut safe."""
    bodies = _stencil_cut_bodies(tmp_path, style)
    assert bodies > 1, (
        f"stencil {style} no longer frees an island when cut through — "
        "update the through-cut docs before relying on it")
