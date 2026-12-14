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
import shutil
import subprocess
from pathlib import Path

import pytest

from printcheck.fusecheck import count_stl

REPO = Path(__file__).resolve().parents[3]
DEMO = REPO / "lib" / "print3d-text-demo.scad"
OPENSCAD = os.environ.get("OPENSCAD_BIN", "openscad")

needs_openscad = pytest.mark.skipif(
    shutil.which(OPENSCAD) is None or shutil.which("xvfb-run") is None,
    reason=f"needs {OPENSCAD} and xvfb-run on PATH (headless CGAL render); "
           "the printcheck-tests CI job installs both",
)


def _render_demo(out: Path, *defines: str) -> Path:
    """Full CGAL render of the demo to a binary STL, exactly as check.sh does."""
    env = dict(os.environ, OPENSCADPATH=f"{REPO / 'lib'}:{REPO}")
    cmd = ["xvfb-run", "-a", OPENSCAD,
           *os.environ.get("OPENSCAD_ARGS", "").split(),
           "--export-format", "binstl", "-o", str(out)]
    for d in defines:
        cmd += ["-D", d]
    cmd.append(str(DEMO))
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
