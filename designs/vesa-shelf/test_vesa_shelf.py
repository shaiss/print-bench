"""Behavioral tests for designs/vesa-shelf (Copilot PR #1005 review).

Proves:
  * washer/head keepout asserts pass at both supported VESA pitches
  * tray-edge gussets at pitch 100 still clash (the regression the fitcheck
    negative control encodes geometrically)
  * display_engage includes arm_plate_t / spacer_t — defaults pass, a 6 mm
    arm plate with a 16 mm screw fails the ≥4 mm guard, and over-engagement
    still fails ≤ max_display_engage

OpenSCAD CSG export exits 0 even when an assert fires (2021.01), so verdicts
are read from the ERROR log text — same discipline as scripts/guard-check.sh.
"""

from __future__ import annotations

import os
import shutil
import subprocess
import tempfile
from pathlib import Path

import pytest

REPO = Path(__file__).resolve().parents[2]
SCAD = REPO / "designs" / "vesa-shelf" / "vesa-shelf.scad"
OPENSCAD = os.environ.get("OPENSCAD_BIN", "openscad")


def _run_csg(*defines: str) -> subprocess.CompletedProcess[str]:
    """Instantiate the design under CSG export; return completed process."""
    env = os.environ.copy()
    env["OPENSCADPATH"] = f"{REPO / 'lib'}:{REPO}"
    tmp = Path(tempfile.mkdtemp(prefix="vesa-shelf-csg-"))
    out = tmp / "out.csg"
    cmd = [OPENSCAD, "-o", str(out), "--export-format", "csg"]
    for d in defines:
        cmd.extend(["-D", d])
    cmd.append(str(SCAD))
    # Diagnostics land on stderr; CSG body in out (unreadable on assert abort).
    return subprocess.run(
        cmd,
        capture_output=True,
        text=True,
        env=env,
        cwd=str(REPO),
    )


def _run_stl(*defines: str) -> tuple[int, str, Path]:
    """Full binary STL render via xvfb; return (facets, log, stl_path)."""
    env = os.environ.copy()
    env["OPENSCADPATH"] = f"{REPO / 'lib'}:{REPO}"
    xvfb = shutil.which("xvfb-run")
    tmp = Path(tempfile.mkdtemp(prefix="vesa-shelf-test-"))
    stl = tmp / "out.stl"
    logf = tmp / "out.log"
    cmd: list[str] = []
    if xvfb:
        cmd.extend([xvfb, "-a"])
    cmd.extend([OPENSCAD, "-o", str(stl), "--export-format", "binstl"])
    for d in defines:
        cmd.extend(["-D", d])
    cmd.append(str(SCAD))
    proc = subprocess.run(
        cmd, capture_output=True, text=True, env=env, cwd=str(REPO)
    )
    log = (proc.stdout or "") + (proc.stderr or "")
    logf.write_text(log)
    facets = 0
    # Mirror scripts/lineage.sh: missing/tiny STL after a clean empty
    # render counts as zero facets (intersection produced nothing).
    if stl.exists() and stl.stat().st_size >= 84:
        facets = int.from_bytes(stl.read_bytes()[80:84], "little")
    return facets, log, stl


def _assert_fired(log: str, needle: str) -> None:
    assert "ERROR: Assertion" in log or "ERROR: Assertion '" in log, log
    assert needle in log, f"expected assert mentioning {needle!r} in:\n{log}"


def test_defaults_pass_engagement_and_washer_guards():
    proc = _run_csg('part="shelf"')
    log = (proc.stdout or "") + (proc.stderr or "")
    assert "ERROR: Assertion" not in log, log
    assert "WARNING: Ignoring unknown" not in log or "teardrop" not in log


@pytest.mark.parametrize("pitch", [75, 100])
def test_washer_keepout_assert_passes_at_pitch(pitch: int):
    proc = _run_csg(f"vesa_pitch={pitch}", 'part="shelf"')
    log = (proc.stdout or "") + (proc.stderr or "")
    assert "ERROR: Assertion" not in log, log
    assert "washer/head keepout" not in log


def test_edge_gusset_fitcheck_interferes_at_pitch_100():
    facets, log, _ = _run_stl('part="washer-clear-ctrl"')
    assert "ERROR: Assertion" not in log, log
    assert facets > 0, "tray-edge gussets must clip the Ø9 washer envelope"


def test_production_gussets_clear_washers_both_pitches():
    facets, log, _ = _run_stl('part="washer-clear"')
    assert "ERROR: Assertion" not in log, log
    assert facets == 0, f"gusset∩washer must be empty at 75 and 100; got {facets}"


def test_arm_plate_6mm_with_16mm_screw_fails_min_engage():
    """Copilot RC 4503193304: 16 − 1 − 6 − 6 − 0 = 3 mm must fail ≥4."""
    proc = _run_csg("arm_plate_t=6", "screw_len=16", 'part="shelf"')
    log = (proc.stdout or "") + (proc.stderr or "")
    _assert_fired(log, "only 3")


def test_over_engagement_still_fails_max_guard():
    proc = _run_csg("screw_len=20", "arm_plate_t=0", "spacer_t=0", 'part="shelf"')
    log = (proc.stdout or "") + (proc.stderr or "")
    # 20 − 1 − 0 − 6 − 0 = 13 > max_display_engage (10)
    _assert_fired(log, "13")


def test_arm_stack_passes_with_longer_screw():
    """arm 6 + plate 6 + washer 1 + 4 mm engage → screw_len ≥ 17; use 18."""
    proc = _run_csg("arm_plate_t=6", "screw_len=18", 'part="shelf"')
    log = (proc.stdout or "") + (proc.stderr or "")
    assert "ERROR: Assertion" not in log, log
