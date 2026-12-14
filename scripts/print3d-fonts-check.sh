#!/usr/bin/env bash
# Proves the vendored Print3D fonts (lib/print3d-fonts/) are intact and that
# lib/print3d-text.scad reaches every one of them — run by scripts/check.sh.
#
# Why a dedicated check: the failure mode here makes no noise at all. OpenSCAD
# resolves text(font = "...") through fontconfig, and a name that matches no
# registered face is not an error — fontconfig substitutes its best guess,
# OpenSCAD prints nothing and exits 0. Measured on 2021.01: a typo'd STYLE
# ("Print3D Sans Round:style=Blak") renders byte-identical to that family's
# Regular, and a typo'd FAMILY renders in the system fallback face. Either way
# the label ships watertight, sliceable and gate-clean, in the wrong font. The
# library-link pass in check.sh proves each `use <...ttf>` names a file that
# exists; nothing else proves the family/style strings the wrapper builds
# actually SELECT that file. This does, and it checks the data the wrapper's
# guards rely on against the font files themselves:
#
#   1. vendored tree intact — the digest recorded in VENDORED.md still matches
#      the files (they are never edited; a re-vendor updates both together);
#   2. registration complete — every vendored .ttf has exactly one `use` line
#      in print3d-text.scad, and every such line names a vendored file;
#   3. charset honest — every face's cmap (read straight from the .ttf, stdlib
#      parser, no fontconfig tools needed) equals the library's _p3d_charset(),
#      so the "character not in the fonts" guard refuses exactly what is absent;
#   4. every family x style RESOLVES — rendered through p3d_text(): no face
#      matches either fallback render (no font / an unknown family), the nine
#      styles of each family are nine distinct meshes (a style that silently
#      collapsed onto a sibling would duplicate one), and the 16 Regular faces
#      are 16 distinct meshes;
#   5. cap ratios honest — every one of the 144 faces' measured H height per
#      unit size is within 1% of p3d_cap_ratio(family, style), the number the
#      printability-floor guard converts size to cap height with.
#
# Negative controls run every time, so the comparisons in (4) are proven able
# to fail: a raw text() with a typo'd style must collapse onto one of that
# family's real faces (exactly what the distinctness test catches), and a raw
# text() with a typo'd family must land on a fallback render (exactly what the
# fallback test catches). If either control stops holding, the check's own
# reasoning is broken and it fails rather than reporting ok.
#
# Comparisons are mesh-vs-mesh within ONE run of ONE OpenSCAD binary, so they
# hold under the stable release and the dev snapshot alike (check.sh runs
# under both in CI); only (5) compares against recorded numbers.
set -euo pipefail

cd "$(dirname "$0")/.."
export OPENSCADPATH="$PWD/lib:$PWD"
export OPENSCAD_BIN="${OPENSCAD_BIN:-openscad}"
export OPENSCAD_ARGS="${OPENSCAD_ARGS:-}"

mkdir -p build
export P3D_WORK="build/.print3d-fonts-check"
rm -rf "$P3D_WORK"
mkdir -p "$P3D_WORK"
trap 'rm -rf "$P3D_WORK"' EXIT

echo "-- print3d-fonts check: vendored tree, registration, charset, resolution, cap ratios"

# One xvfb session for the whole run (~170 small renders); the driver is
# stdlib Python, run isolated (-I) so nothing in the tree can shadow a module.
xvfb-run -a python3 -I - <<'PY'
import hashlib
import os
import re
import struct
import subprocess
import sys
from itertools import combinations

LIB = "lib"
VENDOR = os.path.join(LIB, "print3d-fonts")
WRAPPER = os.path.join(LIB, "print3d-text.scad")
WORK = os.environ["P3D_WORK"]
OSC = [os.environ["OPENSCAD_BIN"], *os.environ["OPENSCAD_ARGS"].split()]
RATIO_TOL = 0.01          # 1%: cap ratios are re-measured, not restated
PROBE = "Rag08&"          # a, g, & differ between Slanted and true Italic

failures = []


def fail(msg):
    print(f"FAIL  print3d-fonts: {msg}")
    failures.append(msg)


def ok(msg):
    print(f"ok    {msg}")


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


# --- 1. vendored tree intact -------------------------------------------------
# Same recipe VENDORED.md documents:
#   find . -type f ! -name VENDORED.md | LC_ALL=C sort | xargs sha256sum | sha256sum
rel = []
for dp, _, fns in os.walk(VENDOR):
    for fn in fns:
        if fn == "VENDORED.md":
            continue
        rel.append("./" + os.path.relpath(os.path.join(dp, fn), VENDOR))
rel.sort(key=lambda s: s.encode())            # LC_ALL=C order
listing = "".join(f"{sha256_file(os.path.join(VENDOR, r[2:]))}  {r}\n" for r in rel)
digest = hashlib.sha256(listing.encode()).hexdigest()
with open(os.path.join(VENDOR, "VENDORED.md"), encoding="utf-8") as f:
    m = re.search(r"\|\s*digest\s*\|\s*`([0-9a-f]{64})`", f.read())
if not m:
    fail("VENDORED.md has no `| digest | `<sha256>` |` row to check against")
elif m.group(1) != digest:
    fail(f"vendored tree changed: digest {digest} != VENDORED.md's {m.group(1)} "
         "(never edit vendored fonts; a re-vendor updates the recorded digest)")
else:
    ok(f"vendored tree matches VENDORED.md's digest ({len(rel)} files)")

# --- 2. registration complete ------------------------------------------------
ttfs = sorted(r[2:] for r in rel if r.endswith(".ttf"))
with open(WRAPPER, encoding="utf-8") as f:
    wrapper_src = f.read()
uses = re.findall(r"^use <(print3d-fonts/[^>]+\.ttf)>", wrapper_src, re.M)
vendored = {f"print3d-fonts/{t}" for t in ttfs}
dupes = sorted({u for u in uses if uses.count(u) > 1})
missing = sorted(vendored - set(uses))
extra = sorted(set(uses) - vendored)
for u in dupes:
    fail(f"{WRAPPER} registers {u} more than once")
for u in missing:
    fail(f"{WRAPPER} does not register vendored {u}")
for u in extra:
    fail(f"{WRAPPER} registers {u}, which is not vendored")
if not (dupes or missing or extra):
    ok(f"{WRAPPER} registers all {len(ttfs)} vendored faces, once each")


# --- helpers: OpenSCAD runs ----------------------------------------------------
def run_scad(src, out, defines=(), fmt="binstl"):
    path = os.path.join(WORK, "probe.scad")
    with open(path, "w", encoding="utf-8") as f:
        f.write(src)
    cmd = [*OSC, "-o", out, "--export-format", fmt]
    for d in defines:
        cmd += ["-D", d]
    cmd.append(path)
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=300)
    log = r.stdout + r.stderr
    if fmt == "echo" and os.path.exists(out):
        with open(out, encoding="utf-8", errors="replace") as f:
            log += f.read()
    return r.returncode, log


def scad_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


# The library's own view of its vocabulary and data, read by OpenSCAD itself
# (not regexed out of the source) so the check tests what designs actually get.
echo_src = """use <print3d-text.scad>
for (f = p3d_families()) echo(str("FAM|", f, "|", p3d_cap_ratio(f)));
for (s = p3d_styles()) echo(str("STY|", s));
for (f = p3d_families()) for (s = p3d_styles())
    echo(str("CR|", f, "|", s, "|", p3d_cap_ratio(f, s), "|", p3d_font(f, s)));
for (r = _p3d_charset()) echo(str("CS|", r[0], "|", r[1]));
"""
rc, log = run_scad(echo_src, os.path.join(WORK, "lib.echo"), fmt="echo")
if rc != 0 or "ERROR" in log or "WARNING" in log:
    fail("could not read the library's vocabulary:\n" + log[-2000:])
    sys.exit(1)
families = [(m.group(1), float(m.group(2)))
            for m in re.finditer(r'"FAM\|([^|]+)\|([0-9.eE+-]+)"', log)]
styles = re.findall(r'"STY\|([^"]+)"', log)
faces = [(m.group(1), m.group(2), float(m.group(3)), m.group(4))
         for m in re.finditer(r'"CR\|([^|]+)\|([^|]+)\|([0-9.eE+-]+)\|([^"]+)"', log)]
charset = set()
for m in re.finditer(r'"CS\|(\d+)\|(\d+)"', log):
    charset.update(range(int(m.group(1)), int(m.group(2)) + 1))
if len(families) != 16 or len(styles) != 9 or len(faces) != 144:
    fail(f"expected 16 families x 9 styles = 144 faces, the library reports "
         f"{len(families)} x {len(styles)} ({len(faces)} cap ratios)")
    sys.exit(1)


# --- 3. charset honest ---------------------------------------------------------
def cmap_codepoints(path):
    """Unicode codepoints with a real glyph, from the font's cmap table
    (formats 4 and 12, the Unicode subtables only — stdlib, no fontTools)."""
    with open(path, "rb") as f:
        data = f.read()
    (num_tables,) = struct.unpack(">H", data[4:6])
    cmap_off = None
    for i in range(num_tables):
        tag, _, off, _ = struct.unpack(">4sIII", data[12 + 16 * i:28 + 16 * i])
        if tag == b"cmap":
            cmap_off = off
    if cmap_off is None:
        raise ValueError("no cmap table")
    _, n = struct.unpack(">HH", data[cmap_off:cmap_off + 4])
    cps = set()
    for i in range(n):
        pid, eid, sub = struct.unpack(">HHI", data[cmap_off + 4 + 8 * i:cmap_off + 12 + 8 * i])
        if not (pid == 0 or (pid == 3 and eid in (1, 10))):
            continue                          # skip non-Unicode (e.g. Mac Roman)
        so = cmap_off + sub
        (fmt,) = struct.unpack(">H", data[so:so + 2])
        if fmt == 4:
            (seg2,) = struct.unpack(">H", data[so + 6:so + 8])
            seg = seg2 // 2
            ends = struct.unpack(f">{seg}H", data[so + 14:so + 14 + seg2])
            starts = struct.unpack(f">{seg}H", data[so + 16 + seg2:so + 16 + 2 * seg2])
            deltas = struct.unpack(f">{seg}h", data[so + 16 + 2 * seg2:so + 16 + 3 * seg2])
            ro_pos = so + 16 + 3 * seg2
            ros = struct.unpack(f">{seg}H", data[ro_pos:ro_pos + seg2])
            for k in range(seg):
                for c in range(starts[k], ends[k] + 1):
                    if c == 0xFFFF:
                        continue
                    if ros[k] == 0:
                        g = (c + deltas[k]) & 0xFFFF
                    else:
                        gp = ro_pos + 2 * k + ros[k] + 2 * (c - starts[k])
                        (g,) = struct.unpack(">H", data[gp:gp + 2])
                        if g:
                            g = (g + deltas[k]) & 0xFFFF
                    if g:
                        cps.add(c)
        elif fmt == 12:
            (ngroups,) = struct.unpack(">I", data[so + 12:so + 16])
            for k in range(ngroups):
                s, e, g = struct.unpack(">III", data[so + 16 + 12 * k:so + 28 + 12 * k])
                cps.update(c for c in range(s, e + 1) if g + (c - s))
    return cps


bad_cs = 0
for t in ttfs:
    cps = cmap_codepoints(os.path.join(VENDOR, t))
    if cps != charset:
        bad_cs += 1
        extra_cp = sorted(cps - charset)[:6]
        miss_cp = sorted(charset - cps)[:6]
        fail(f"{t}: cmap differs from _p3d_charset() — font has extra "
             f"{['U+%04X' % c for c in extra_cp]}, lacks {['U+%04X' % c for c in miss_cp]}")
if not bad_cs:
    ok(f"all {len(ttfs)} faces carry exactly _p3d_charset()'s {len(charset)} codepoints")


# --- 4. every family x style resolves -----------------------------------------
PROBE_SRC = """use <print3d-text.scad>
fam = "sans-round"; sty = "Regular"; mode = "wrapper"; raw = ""; s = "x"; size = 12;
linear_extrude(1)
    if (mode == "wrapper") p3d_text(s, size, fam, sty);
    else if (mode == "raw") text(s, size = size, font = raw);
    else text(s, size = size);
"""


def render(name, mode, fam="sans-round", sty="Regular", raw="", s=PROBE, size=12):
    out = os.path.join(WORK, f"{name}.stl")
    rc, log = run_scad(PROBE_SRC, out, [
        f"mode={scad_str(mode)}", f"fam={scad_str(fam)}", f"sty={scad_str(sty)}",
        f"raw={scad_str(raw)}", f"s={scad_str(s)}", f"size={size}"])
    if rc != 0 or "ERROR" in log or "WARNING" in log or not os.path.exists(out):
        fail(f"render {name} failed (exit {rc}):\n" + log[-1500:])
        return None, None
    with open(out, "rb") as f:
        data = f.read()
    tris = data[84:]                           # drop header + count
    return hashlib.sha256(tris).hexdigest(), tris


fallback = {}
for name, mode, raw in (("fallback-default", "default", ""),
                        ("fallback-unknown", "raw", "Print3D No Such Family")):
    h, _ = render(name, mode, raw=raw)
    if h:
        fallback[h] = name
if len(fallback) == 0:
    sys.exit(1)

by_family = {}
for fam, _ in families:
    hashes = {}
    for sty in styles:
        h, _ = render(f"{fam}-{sty}", "wrapper", fam, sty)
        if h is None:
            continue
        if h in fallback:
            fail(f"{fam} {sty} renders identical to the {fallback[h]} face — the "
                 f"font string p3d_font() builds selects no vendored face")
        hashes[sty] = h
    for a, b in combinations(hashes, 2):
        if hashes[a] == hashes[b]:
            fail(f"{fam}: {a} and {b} render identical meshes — one style string "
                 "silently resolves to a sibling face")
    by_family[fam] = hashes
    if len(set(hashes.values())) == len(styles) and not set(hashes.values()) & set(fallback):
        ok(f"{fam}: {len(styles)} styles resolve to {len(styles)} distinct vendored faces")

regs = {f: h.get("Regular") for f, h in by_family.items()}
for a, b in combinations(regs, 2):
    if regs[a] and regs[a] == regs[b]:
        fail(f"{a} and {b} Regular render identical meshes — two family slugs map "
             "to one face")

# Negative controls: the hazard is real, and the tests above would catch it.
h, _ = render("control-style-typo", "raw", raw="Print3D Sans Round:style=Blak")
if h is not None:
    if h in by_family.get("sans-round", {}).values():
        ok("control: a typo'd style collapses onto a real sibling face "
           "(the distinctness test is what catches it)")
    else:
        fail("control: a typo'd style no longer collapses onto a sibling face — "
             "the distinctness test's premise needs re-examining")
h, _ = render("control-family-typo", "raw", raw="Print3D Sans Rund:style=Regular")
if h is not None:
    if h in fallback:
        ok(f"control: a typo'd family lands on the {fallback[h]} face "
           "(the fallback test is what catches it)")
    else:
        fail("control: a typo'd family no longer matches a fallback render — "
             "the fallback test's premise needs re-examining")


# --- 5. cap ratios honest -------------------------------------------------------
def y_extent(tris):
    n = len(tris) // 50
    ys = []
    for i in range(n):
        rec = tris[50 * i:50 * i + 50]
        for v in range(3):
            ys.append(struct.unpack("<f", rec[12 + 12 * v + 4:12 + 12 * v + 8])[0])
    return max(ys) - min(ys)


# Every face, not just Regular: the styles of one family differ by up to 9%
# (Serif ExtraLight's H is 7% shorter than Regular's), and the floor guard
# judges a light face on its own ratio. Rendered raw (text() with the font
# string) so a face whose floor exceeds size 10 is still measured.
drift = 0
for fam, sty, ratio, font in faces:
    _, tris = render(f"cap-{fam}-{sty}", "raw", raw=font, s="H", size=10)
    if tris is None:
        continue
    measured = y_extent(tris) / 10
    if abs(measured - ratio) > RATIO_TOL * ratio:
        drift += 1
        fail(f"{fam} {sty}: measured cap ratio {measured:.4f} vs p3d_cap_ratio() "
             f"{ratio:.4f} (> {RATIO_TOL:.0%}) — the printability-floor guard "
             "would convert size to the wrong cap height")
if not drift:
    ok(f"all {len(faces)} face cap ratios within {RATIO_TOL:.0%} of the measured H height")

sys.exit(1 if failures else 0)
PY
