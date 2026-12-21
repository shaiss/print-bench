#!/usr/bin/env bash
# Behavioral check for kit() layout clearance (preview only).
# Proves two things the analytical kit_clearance() asserts already state, and
# one the asserts cannot: real mesh AABBs of cover and core, placed with the
# same kit_dx/kit_dw the module uses, stay at least 0.8 mm apart at every
# legal (base_l, base_w) corner — including the CodeRabbit cases
# (205×208 and 210×208).
#
# Matching is on OpenSCAD's assertion text, never its exit code: under CSG
# export 2021.01 prints ERROR: Assertion ... failed and exits 0 (same as
# scripts/guard-check.sh).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
export OPENSCADPATH="$ROOT/lib:$ROOT"

OPENSCAD_BIN="${OPENSCAD_BIN:-openscad}"
read -ra OSC_ARGS <<<"${OPENSCAD_ARGS:-}"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

echo "== kit_clearance() asserts (legal corners) =="
log="$work/kit-clearance.log"
# CSG instantiates module bodies (so asserts fire) without a CGAL render.
if ! xvfb-run -a "$OPENSCAD_BIN" "${OSC_ARGS[@]}" \
    -o "$work/kit-clearance.csg" --export-format=csg \
    -D 'part="kit-clearance"' \
    designs/saber-tape-dispenser/saber-tape-dispenser.scad \
    >"$log" 2>&1; then
  # A hard crash (missing binary, syntax) is a fail; assertion text is below.
  :
fi
if grep -q 'ERROR: Assertion' "$log"; then
  echo "FAIL  kit_clearance() assertion fired:"
  grep 'ERROR: Assertion' "$log"
  exit 1
fi
if [[ ! -f "$work/kit-clearance.csg" ]]; then
  echo "FAIL  kit_clearance() produced no CSG (did not run)"
  cat "$log"
  exit 1
fi
echo "ok    kit_clearance() — no assertion at legal corners; dx=0 at defaults"

echo "== mesh AABB cover↔core at legal corners =="
# Corners of the legal base_l × base_w rectangle (foot/panel asserts).
corners=(
  "210:88.9"
  "200:88.9"
  "200:208"
  "205:208"
  "210:208"
  "248:88.9"
  "248:208"
  "210:74.4"
)

# Export core once (independent of base_*).
xvfb-run -a "$OPENSCAD_BIN" "${OSC_ARGS[@]}" \
  -o "$work/core.stl" -D 'part="core"' \
  designs/saber-tape-dispenser/saber-tape-dispenser.scad >/dev/null 2>&1

python3 - "$work" "${corners[@]}" <<'PY'
import sys, subprocess, os, re

work = sys.argv[1]
corners = sys.argv[2:]
openscad = os.environ.get("OPENSCAD_BIN", "openscad")
osc_args = os.environ.get("OPENSCAD_ARGS", "").split()
root = os.getcwd()

def aabb(path):
    mn = [1e9] * 3
    mx = [-1e9] * 3
    with open(path) as f:
        for line in f:
            if line.strip().startswith("vertex"):
                x, y, z = map(float, line.split()[1:])
                for k, v in enumerate((x, y, z)):
                    mn[k] = min(mn[k], v)
                    mx[k] = max(mx[k], v)
    return mn, mx

def shift(box, t):
    mn, mx = box
    return ([mn[i] + t[i] for i in range(3)],
            [mx[i] + t[i] for i in range(3)])

def sep(a, b):
    """Positive = clearance; negative = AABB penetration depth."""
    amn, amx = a
    bmn, bmx = b
    dx = min(amx[0], bmx[0]) - max(amn[0], bmn[0])
    dy = min(amx[1], bmx[1]) - max(amn[1], bmn[1])
    dz = min(amx[2], bmx[2]) - max(amn[2], bmn[2])
    if dx > 0 and dy > 0 and dz > 0:
        return -min(dx, dy, dz)
    gaps = []
    if dx <= 0: gaps.append(-dx)
    if dy <= 0: gaps.append(-dy)
    if dz <= 0: gaps.append(-dz)
    return min(gaps) if gaps else 0.0

# Mirror kit_dx / kit_dw from the .scad (skin=1.6, cover_gap=0.2, r_knurl=27).
def kit_dw(bw):
    return (bw - 88.9) / 2

def kit_dx(bl, bw, r_knurl=27.0):
    gap = 0.8
    cover_right = bl - 1.6 - 0.2
    cover_cy = 50 + kit_dw(bw)
    cover_half = bw / 2 - 1.6 - 0.2 + 0.6
    cover_top = cover_cy + cover_half
    cover_bot = cover_cy - cover_half
    core_x, core_y = 268.0, 140.0
    y_star = min(max(core_y, cover_bot), cover_top)
    dy = abs(core_y - y_star)
    half = 0.0 if dy >= r_knurl else (r_knurl * r_knurl - dy * dy) ** 0.5
    dx_clear = cover_right + gap + half - core_x
    dx_len = bl - 210
    return max(0.0, dx_len, dx_clear)

core = aabb(os.path.join(work, "core.stl"))
# Core XY half-extent must be the knurl radius the formula uses.
cmn, cmx = core
r_xy = max(-cmn[0], cmx[0], -cmn[1], cmx[1])
assert abs(r_xy - 27.0) < 0.05, f"core XY radius {r_xy}, expected ~27 (not CodeRabbit's 64.1)"

fail = 0
for pair in corners:
    bl_s, bw_s = pair.split(":")
    bl, bw = float(bl_s), float(bw_s)
    cover_stl = os.path.join(work, f"cover_{bl_s}_{bw_s}.stl")
    cmd = ["xvfb-run", "-a", openscad, *osc_args,
           "-o", cover_stl, "-D", 'part="cover"',
           "-D", f"base_l={bl}", "-D", f"base_w={bw}",
           "designs/saber-tape-dispenser/saber-tape-dispenser.scad"]
    subprocess.run(cmd, check=True, capture_output=True)
    dx, dw = kit_dx(bl, bw), kit_dw(bw)
    cover = shift(aabb(cover_stl), (0.0, 50.0 + dw, 0.0))
    core_p = shift(core, (268.0 + dx, 140.0, 0.0))
    g = sep(cover, core_p)
    status = "ok" if g >= 0.8 - 1e-6 else "FAIL"
    print(f"  {status}  {bl}×{bw}  dx={dx:.3f}  AABB gap={g:+.3f} mm")
    if g < 0.8 - 1e-6:
        fail = 1

# Defaults must keep dx=0 (kit.png bit-stable).
assert abs(kit_dx(210, 88.9)) < 1e-9, "kit_dx(210, 88.9) must be 0"
sys.exit(fail)
PY

echo "ok    kit mesh AABB clearance across legal corners"
