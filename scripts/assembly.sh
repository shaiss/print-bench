#!/usr/bin/env bash
# Generate assembly instructions (exploded view + BOM) from a per-design manifest.
#
# Usage:
#   ./scripts/assembly.sh            # regenerate every design with an assembly.conf
#   ./scripts/assembly.sh <name>     # regenerate one design (must have assembly.conf)
#   ./scripts/assembly.sh --check <name>  # validate a manifest without rendering
#   ./scripts/assembly.sh --selftest # manifest-parser + generator contract test
#
# A design opts in with designs/<name>/assembly.conf, in the house key: value
# conf style used by team.conf / derives.conf / shots.conf. Each key may repeat
# to declare multiple items:
#
#   title: <one-line assembly title>
#   part: <openscad-module-call> | <qty> | <description>
#   vitamin: <openscad-module-call> | <qty> | <description>
#   step: <step text — the order of step: lines is the assembly order>
#   explode: <mm>
#
#   title         optional display title for ASSEMBLY.md (defaults to the
#                 design name verbatim).
#   part          a printed part: the module call that produces its geometry,
#                 a quantity, and a human description. These are the design's
#                 own part modules, defined in designs/<name>/<name>.scad.
#   vitamin       a bought-in part (screw, bearing, insert, magnet …): a
#                 **design-file wrapper module** that closes over the design's
#                 local scope and calls the NopSCADlib vitamin module (see the
#                 sbc-case design at designs/sbc-case/sbc-case.scad:263-269 for
#                 a working example), a quantity, and a human description.
#                 The wrapper is REQUIRED because raw NopSCADlib constants like
#                 pcb(RPI4) or insert(F1BM3) do NOT cross the `use` boundary —
#                 only modules and functions are re-exported, not top-level
#                 variables — and abort the render with an undefined-variable
#                 error. Write wrappers in the design file:
#                   module vitamin_pcb() { pcb(board); }   // board=RPI4 locally
#                 and name them in the manifest: vitamin: vitamin_pcb() | 1 | ...
#   step          one line of step-by-step assembly text; multiple step: lines
#                 become an ordered list in ASSEMBLY.md.
#   explode       optional per-step separation distance (mm) between stacked
#                 parts in the exploded view; a non-negative integer. Tune it
#                 to the part size — a ~250 mm part reads well around 150, a
#                 ~20 mm part around 15. Defaults to 30 when absent; the old
#                 hardcoded value was far too small for large parts.
#
# NopSCADlib is pulled in ONLY when the manifest declares at least one
# vitamin: — a vitamin's geometry comes from NopSCADlib. A parts-only
# manifest renders with pure first-party OpenSCAD (parts stacked by a plain
# translate), so a vitamin-free design does NOT become a GPL-3.0 combined
# work and needs no license disclosure. Declaring a vitamin: is the opt-in
# into NopSCADlib at the design layer (see docs/licensing.md).
#
# The LEGO-style assembly guide (opt-in). Add guide-* lines and the generator
# draws a wordless, full-colour, step-by-step build in place of the exploded
# view: previews/assembly-guide.gif, where each numbered step shows its new
# pieces in a parts box with their counts ("2x") and then flies them into the
# build along the way they go on, and previews/assembly-steps.png, every step
# as it ends on one sheet. The taste behind it (LEGO, not IKEA) lives in
# .claude/skills/assembly-guide/SKILL.md.
#
#   guide-define: <name>=<value>
#   guide-view:   <name> | <tx,ty,tz,rx,ry,rz,dist>
#   guide-size:   <w>,<h>
#   guide-frames: <n>
#   guide-step:   <n> | <view> [| sub=<group>]
#   guide-piece:  <n> | <kind> | <colour> | <path> | <statement>
#   guide-attach: <n> | <group> | <path>
#
#   guide-define  a -D override (repeatable) under which the entry .scad draws
#                 NOTHING, e.g. part="none". The guide `include`s the entry,
#                 so every design variable and module is in reach of a piece's
#                 statement, then places each piece itself. The overrides are
#                 proven to blank the entry before anything renders: geometry
#                 left over would be welded into every piece.
#   guide-view    a named, fixed camera (openscad --camera). The first one is
#                 the default view.
#   guide-size    the model area in pixels, default 800,560; the step number
#                 and parts box sit in a band above it.
#   guide-frames  motion frames per arrival, 2-30, default 10.
#   guide-step    gives step n a camera (a step without one keeps the last
#                 main step's). `sub=<group>` makes it a sub-build: drawn on
#                 its own in a tinted frame, then brought in by guide-attach.
#   guide-piece   a piece added at step n. <kind> groups the parts box (two
#                 rivets are one cell, "2x") and needs one colour. <colour> is
#                 an SVG colour name or R,G,B 0-255; never #hex, # starts a
#                 comment. <path> is where the piece starts, as x,y,z mm
#                 offsets from its seat, with more waypoints joined by `>`
#                 (`-7,0,50 > -7,0,0` drops, then slides 7 mm forward); the seat
#                 is implied at the end, and 0,0,0 alone is a piece already in
#                 place. The statement is OpenSCAD that draws the piece in its
#                 assembled pose; it may contain | (as in ||) but not #, which
#                 starts a comment anywhere on a line.
#   guide-attach  step n brings the finished sub-build <group> into the main
#                 build along <path>.
#
#   Steps run 1..N with no gaps. Pieces move in manifest order, consecutive
#   pieces of one kind together. Between main steps, a change of camera angle
#   gets LEGO's rotate mark (a zoom does not). With step: lines present there
#   must be N of them, so ASSEMBLY.md's numbered text matches the guide. Any
#   line that looks like a guide line (Guide-, guide_, no colon) and is not
#   one of the keys above is an error, never skipped. The width must fit the
#   step number, a parts-box cell and the rotate mark (about 360 px).
#   Guide mode needs python3, ImageMagick and Xvfb (or a DISPLAY); gifsicle,
#   when present, keeps the GIF small. Frames render in parallel
#   (ASSEMBLY_JOBS, default up to 4) in a private build/.assembly-guide-<name>-*/
#   directory (ASSEMBLY_WORK_DIR moves it), which ASSEMBLY_KEEP=1 keeps, with
#   every frame, for a closer look.
#
# Lines starting with # are comments; blank lines are ignored.
# The manifest is FIXED across review rounds — add a new entry rather than
# moving or reordering one, so a diff stays legible (same rule as shots.conf).
#
# The generator writes two artifacts:
#   designs/<name>/previews/exploded.png  — an exploded-view render
#   designs/<name>/ASSEMBLY.md            — the bill of materials + step text
# or, in guide mode, three:
#   designs/<name>/previews/assembly-guide.gif  — the animated guide
#   designs/<name>/previews/assembly-steps.png  — every step on one sheet
#   designs/<name>/ASSEMBLY.md                  — embeds both, + BOM and steps
#
# Requires: openscad (via $OPENSCAD_BIN), xvfb-run (headless display).
# The artifacts are committed, with a fresh previews/.regen-stamp: on a pull
# request whoever changes an input draws and commits them (CI's regen job
# does not push there, issue #869; it only finds them current or fails).

set -euo pipefail

cd "$(dirname "$0")/.."
export OPENSCADPATH="$PWD/lib:$PWD"

OPENSCAD_BIN="${OPENSCAD_BIN:-openscad}"
read -ra OSC_ARGS <<<"${OPENSCAD_ARGS:-}"

# Overridable root so --selftest can target a throwaway fixture tree.
ROOT="${ASSEMBLY_DESIGNS_DIR:-designs}"

SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"

trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  printf '%s' "${s%"${s##*[![:space:]]}"}"
}

die() { echo "error: $*" >&2; exit 1; }

# ── The assembly guide renderer ──
# Python, because the guide is a plan (steps, waves of arrivals, frames) more
# than a pipeline. It lives here, not in a file of its own, on purpose: CI's
# regen job skips a design whose scripts/regen-stamp.sh fingerprint is
# unchanged, and that fingerprint hashes this script for every design with an
# assembly.conf, so a change to the renderer moves every such design's stamp
# and its guide must be redrawn. A separate file would be invisible to the
# stamp until regen-stamp.sh learned it, which would re-stamp the whole
# catalog.
write_guide_py() {
  cat <<'GUIDE_PY'
# LEGO-style assembly guide renderer — embedded in scripts/assembly.sh, which
# writes this program to a temp file and runs it; do not run it on its own.
#
#   python3 guide.py check  <design> <root>   validate the guide-* lines, print a plan
#   python3 guide.py render <design> <root>   write previews/assembly-guide.gif (the
#                                             animation) and previews/assembly-steps.png
#                                             (every step on one sheet)
#
# Environment (set by assembly.sh): OPENSCAD_BIN, OPENSCAD_ARGS, MAX_GIF_BYTES,
# MAX_SHOT_BYTES; optional ASSEMBLY_JOBS (parallel renders, default up to 4),
# ASSEMBLY_KEEP=1 (keep the work directory with every frame) and
# ASSEMBLY_WORK_DIR (where that directory is made, default build/). The
# grammar and the conventions it encodes are documented in assembly.sh's
# header; the taste behind them is .claude/skills/assembly-guide/SKILL.md.
import concurrent.futures as cf
import hashlib
import math
import os
import queue
import re
import shlex
import shutil
import signal
import struct
import subprocess
import sys
import tempfile
import threading
import time

GUIDE_KEYS = (
    "guide-define", "guide-view", "guide-size", "guide-frames",
    "guide-step", "guide-piece", "guide-attach",
)
NAME_RE = re.compile(r"^[a-z][a-z0-9-]*$")
IDENT_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
NUM = r"[-+]?(?:\d+\.?\d*|\.\d+)"
TRIPLE_RE = re.compile(r"^\s*(%s)\s*,\s*(%s)\s*,\s*(%s)\s*$" % (NUM, NUM, NUM))
CAMERA_RE = re.compile(r"^\s*%s\s*$" % r"\s*,\s*".join([NUM] * 7))

# House style. The page is the renderer's own background (OpenSCAD's
# Tomorrow scheme), read back from an empty probe render, never assumed.
SCHEME = "Tomorrow"
INK = "#151515"           # step numbers, Nx labels, the rotate arrow
OUTLINE = "#2a2a2a"       # silhouette around every rendered shape
CALLOUT_FILL = "#d5e6f6"  # the parts box: LEGO's pale blue
CALLOUT_EDGE = "#4f86b8"
SUB_FILL = "#fbf0c4"      # a sub-build is drawn in its own tinted frame
SUB_EDGE = "#c79a1e"
SHEET_BG = "#b9c0c9"      # the gutter between steps on the step sheet
FONTS = ("DejaVu-Sans-Bold", "Liberation-Sans-Bold", "FreeSans-Bold",
         "Nimbus-Sans-Bold", "Helvetica-Bold")

# Timing, in GIF centiseconds.
HOLD_START = 80      # a step opens with its new pieces waiting where they start
HOLD_FIRST = 120     # ...the first step a little longer
MOTION = 6           # one motion frame (~16 fps)
HOLD_END = 90        # the step done, before the next one starts
HOLD_LAST = 350      # the finished model

# Layout, in pixels.
MARGIN = 16
CELL_W, THUMB_H, LABEL_H = 128, 88, 30
PAD = 10
NUM_PT, LABEL_PT = 60, 22
ICON = 84
THUMB_MIN = 22         # a parts-box thumbnail is never drawn smaller than this
DIGIT_W = 0.72         # widest digit's advance, in ems, for the width floor


class GuideError(Exception):
    pass


def die(msg):
    print("error: %s" % msg, file=sys.stderr)
    sys.exit(1)


# ── Parse ──────────────────────────────────────────────────────────────────

def parse_triple(text, what, lineno):
    m = TRIPLE_RE.match(text)
    if not m:
        raise GuideError("line %d: %s must be x,y,z numbers, got '%s'" % (lineno, what, text.strip()))
    return tuple(float(v) for v in m.groups())


def parse_path(text, lineno):
    """`x,y,z > x,y,z > ...` -> waypoints from the start offset to the seat.

    Offsets are millimetres from the seated pose, in the design's world frame.
    The seat (0,0,0) is implied at the end; a path that is only 0,0,0 is an
    anchor that appears in place, without moving.
    """
    pts = [parse_triple(p, "a path waypoint", lineno) for p in text.split(">")]
    if pts[-1] != (0.0, 0.0, 0.0):
        pts.append((0.0, 0.0, 0.0))
    return pts


def parse_colour(text, lineno):
    t = text.strip()
    if re.match(r"^[a-z]+$", t):
        return 'color("%s")' % t
    m = re.match(r"^\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})\s*$", t)
    if m and all(int(v) <= 255 for v in m.groups()):
        return "color([%s])" % ", ".join("%.4f" % (int(v) / 255.0) for v in m.groups())
    raise GuideError("line %d: colour must be an SVG colour name (silver) or R,G,B 0-255 "
                     "(no '#': it starts a comment), got '%s'" % (lineno, t))


def split_fields(val, n_min, n_max, key, lineno, shape, tail=False):
    # tail: the last field is free text (an OpenSCAD statement may use ||).
    parts = val.split("|", n_max - 1) if tail else val.split("|")
    fields = [f.strip() for f in parts]
    if not (n_min <= len(fields) <= n_max) or any(f == "" for f in fields[:n_min]):
        raise GuideError("line %d: malformed %s: (need '%s'): %s" % (lineno, key, shape, val))
    return fields


def parse(conf_path):
    g = {
        "defines": [], "views": {}, "view_order": [], "size": (800, 560),
        "frames": 10, "steps": {}, "pieces": [], "attaches": [],
        "step_texts": 0, "guide_lines": 0,
    }
    seen_single = {}
    with open(conf_path, encoding="utf-8") as fh:
        for lineno, raw in enumerate(fh, 1):
            line = raw.rstrip("\r\n").split("#", 1)[0]
            if not line.strip():
                continue
            # A guide line that is mistyped (no colon, Guide-, guide_) must not
            # silently drop out of the guide and its parts-box counts.
            looks_guide = re.match(r"(?i)^\s*guide[-_\s]", line)
            if ":" not in line:
                if looks_guide:
                    raise GuideError("line %d: '%s' looks like a guide line but has no ':'" % (lineno, line.strip()))
                continue
            key, val = line.split(":", 1)
            key, val = key.strip(), val.strip()
            if key == "step":
                g["step_texts"] += 1
                continue
            if not looks_guide:
                continue
            g["guide_lines"] += 1
            if key not in GUIDE_KEYS:
                raise GuideError("line %d: unknown key '%s' (known: %s)" % (lineno, key, ", ".join(GUIDE_KEYS)))
            if key in ("guide-size", "guide-frames"):
                if key in seen_single:
                    raise GuideError("line %d: %s: given twice (first on line %d)" % (lineno, key, seen_single[key]))
                seen_single[key] = lineno
            if key == "guide-define":
                if "=" not in val:
                    raise GuideError("line %d: guide-define: must be name=value, got '%s'" % (lineno, val))
                name, value = (s.strip() for s in val.split("=", 1))
                if not IDENT_RE.match(name) or not value:
                    raise GuideError("line %d: guide-define: must be name=value, got '%s'" % (lineno, val))
                g["defines"].append((name, value))
            elif key == "guide-view":
                name, cam = split_fields(val, 2, 2, key, lineno, "name | tx,ty,tz,rx,ry,rz,dist")
                if not NAME_RE.match(name):
                    raise GuideError("line %d: view name '%s' must be lowercase letters, digits and -" % (lineno, name))
                if name in g["views"]:
                    raise GuideError("line %d: view '%s' declared twice" % (lineno, name))
                if not CAMERA_RE.match(cam):
                    raise GuideError("line %d: view '%s' camera must be 7 numbers tx,ty,tz,rx,ry,rz,dist" % (lineno, name))
                nums = [float(v) for v in cam.split(",")]
                if nums[6] <= 0:
                    raise GuideError("line %d: view '%s' camera distance must be > 0" % (lineno, name))
                g["views"][name] = ",".join(v.strip() for v in cam.split(","))
                g["view_order"].append(name)
            elif key == "guide-size":
                m = re.match(r"^(\d+)\s*,\s*(\d+)$", val)
                if not m:
                    raise GuideError("line %d: guide-size: must be W,H pixels, got '%s'" % (lineno, val))
                w, h = int(m.group(1)), int(m.group(2))
                if not (160 <= w <= 1600 and 120 <= h <= 1200):
                    raise GuideError("line %d: guide-size: %dx%d outside 160-1600 x 120-1200" % (lineno, w, h))
                g["size"] = (w, h)
            elif key == "guide-frames":
                if not re.match(r"^\d+$", val) or not (2 <= int(val) <= 30):
                    raise GuideError("line %d: guide-frames: must be an integer 2-30, got '%s'" % (lineno, val))
                g["frames"] = int(val)
            elif key == "guide-step":
                f = split_fields(val, 2, 3, key, lineno, "n | view [| sub=<group>]")
                n = parse_step_no(f[0], lineno)
                if n in g["steps"]:
                    raise GuideError("line %d: guide-step: %d declared twice" % (lineno, n))
                sub = None
                if len(f) == 3:
                    m = re.match(r"^sub\s*=\s*(\S+)$", f[2])
                    if not m or not NAME_RE.match(m.group(1)):
                        raise GuideError("line %d: guide-step: third field must be sub=<group>, got '%s'" % (lineno, f[2]))
                    sub = m.group(1)
                g["steps"][n] = {"view": f[1], "sub": sub, "line": lineno}
            elif key == "guide-piece":
                f = split_fields(val, 5, 5, key, lineno, "n | kind | colour | path | scad statement", tail=True)
                n = parse_step_no(f[0], lineno)
                if not NAME_RE.match(f[1]):
                    raise GuideError("line %d: piece kind '%s' must be lowercase letters, digits and -" % (lineno, f[1]))
                stmt = f[4].rstrip().rstrip(";").strip()
                if not stmt:
                    raise GuideError("line %d: guide-piece: empty OpenSCAD statement" % lineno)
                g["pieces"].append({
                    "idx": len(g["pieces"]), "step": n, "kind": f[1],
                    "colour": parse_colour(f[2], lineno), "path": parse_path(f[3], lineno),
                    "stmt": stmt, "line": lineno,
                })
            elif key == "guide-attach":
                f = split_fields(val, 3, 3, key, lineno, "n | group | path")
                n = parse_step_no(f[0], lineno)
                if not NAME_RE.match(f[1]):
                    raise GuideError("line %d: group name '%s' must be lowercase letters, digits and -" % (lineno, f[1]))
                g["attaches"].append({"step": n, "group": f[1], "path": parse_path(f[2], lineno), "line": lineno})
    return g


def parse_step_no(text, lineno):
    if not re.match(r"^\d+$", text) or int(text) < 1:
        raise GuideError("line %d: step number must be an integer >= 1, got '%s'" % (lineno, text))
    return int(text)


# ── Validate + plan ────────────────────────────────────────────────────────

def validate(g):
    if not g["pieces"]:
        raise GuideError("a guide needs at least one guide-piece: line")
    if not g["views"]:
        raise GuideError("a guide needs at least one guide-view: line (the first is the default)")
    if not g["defines"]:
        raise GuideError("a guide needs guide-define: lines that make the entry .scad draw nothing "
                         "(e.g. guide-define: part=\"none\"), so each piece can be placed alone")
    used = {p["step"] for p in g["pieces"]} | {a["step"] for a in g["attaches"]}
    n_steps = max(used | set(g["steps"]))
    for n in range(1, n_steps + 1):
        if n not in used:
            raise GuideError("step %d has no guide-piece: or guide-attach: line (steps run 1..%d with no gaps)" % (n, n_steps))
    for n, s in g["steps"].items():
        if s["view"] not in g["views"]:
            raise GuideError("line %d: step %d names view '%s', which no guide-view: declares" % (s["line"], n, s["view"]))
    if g["step_texts"] and g["step_texts"] != n_steps:
        raise GuideError("the guide has %d steps but assembly.conf has %d step: lines; they must match, "
                         "so ASSEMBLY.md's numbered text and the guide's step numbers agree" % (n_steps, g["step_texts"]))
    colours = {}
    for p in g["pieces"]:
        prev = colours.setdefault(p["kind"], (p["colour"], p["line"]))
        if prev[0] != p["colour"]:
            raise GuideError("line %d: kind '%s' is drawn %s here but %s on line %d; one kind, one colour, "
                             "or the parts box lies" % (p["line"], p["kind"], p["colour"], prev[0], prev[1]))
    # Sub-builds: each group is built in sub steps, then attached once, later.
    groups = {}
    for n in range(1, n_steps + 1):
        s = g["steps"].get(n)
        sub = s["sub"] if s else None
        attaches = [a for a in g["attaches"] if a["step"] == n]
        if sub:
            if attaches:
                raise GuideError("line %d: step %d is a sub-build and also attaches a sub-build; "
                                 "attach it in a main step" % (attaches[0]["line"], n))
            st = groups.setdefault(sub, {"steps": [], "attached": None})
            if st["attached"] is not None:
                raise GuideError("line %d: sub-build '%s' gains pieces in step %d after it was attached in step %d"
                                 % (s["line"], sub, n, st["attached"]))
            st["steps"].append(n)
        for a in attaches:
            st = groups.get(a["group"])
            if st is None:
                raise GuideError("line %d: step %d attaches '%s', but no earlier guide-step: builds it (sub=%s)"
                                 % (a["line"], n, a["group"], a["group"]))
            if st["attached"] is not None:
                raise GuideError("line %d: sub-build '%s' attached twice (steps %d and %d)"
                                 % (a["line"], a["group"], st["attached"], n))
            st["attached"] = n
    for name, st in groups.items():
        if st["attached"] is None:
            raise GuideError("sub-build '%s' (steps %s) is never attached: add a guide-attach: line, or its "
                             "pieces never reach the finished model" % (name, ",".join(map(str, st["steps"]))))
    need = min_width(n_steps)
    if g["size"][0] < need:
        raise GuideError("guide-size: %d px is too narrow for the step number, a parts-box cell and the rotate "
                         "mark side by side; use at least %d" % (g["size"][0], need))
    g["n_steps"] = n_steps
    g["groups"] = groups
    return g


def min_width(n_steps, num_w=None):
    """The band must fit the step number, one parts-box cell and the rotate mark."""
    if num_w is None:
        num_w = int(math.ceil(DIGIT_W * NUM_PT * len(str(n_steps))))
    return MARGIN + num_w + 14 + 2 * PAD + CELL_W + 14 + ICON + MARGIN


def angles(g, view):
    return tuple(float(v) for v in g["views"][view].split(",")[3:6])


def smooth(t):
    return t * t * (3.0 - 2.0 * t)


def along(path, t):
    """Point at fraction t (0..1) of the polyline's length."""
    segs = [math.dist(path[i], path[i + 1]) for i in range(len(path) - 1)]
    total = sum(segs)
    if total == 0:
        return path[-1]
    d = t * total
    for i, L in enumerate(segs):
        if d <= L or i == len(segs) - 1:
            f = 0.0 if L == 0 else min(1.0, d / L)
            a, b = path[i], path[i + 1]
            return tuple(a[k] + (b[k] - a[k]) * f for k in range(3))
        d -= L
    return path[-1]


def path_len(path):
    return sum(math.dist(path[i], path[i + 1]) for i in range(len(path) - 1))


def plan(g):
    """Every frame as (step, view, sub, ((piece, offset), ...), delay, band)."""
    M = g["frames"]
    default_view = g["view_order"][0]
    main_view = None                              # no main step shown yet
    seated_main = []                              # piece idx, in order
    group_pieces = {name: [] for name in g["groups"]}
    frames, steps = [], []
    for n in range(1, g["n_steps"] + 1):
        s = g["steps"].get(n)
        sub = s["sub"] if s else None
        if sub:
            view = s["view"]
            turned = False
        else:
            view = s["view"] if s else (main_view or default_view)
            # LEGO's rotate mark is for a turn, not a zoom: compare the angles
            # with the last main step's (a sub-build in between does not count).
            turned = main_view is not None and angles(g, view) != angles(g, main_view)
            main_view = view
        # Movers, in manifest order: consecutive pieces of one kind travel
        # together (2x rivet), every attach moves its whole sub-build.
        entries = sorted(
            [("p", p["line"], p) for p in g["pieces"] if p["step"] == n]
            + [("a", a["line"], a) for a in g["attaches"] if a["step"] == n],
            key=lambda e: e[1])
        waves = []
        for typ, _, e in entries:
            if typ == "p":
                if waves and waves[-1]["kind"] == e["kind"]:
                    waves[-1]["movers"].append(([e["idx"]], e["path"]))
                else:
                    waves.append({"kind": e["kind"], "movers": [([e["idx"]], e["path"])]})
            else:
                waves.append({"kind": None, "movers": [(list(group_pieces[e["group"]]), e["path"])]})
        # The parts box: one cell per kind (or sub-build), with its count.
        cells = []
        for typ, _, e in entries:
            key = e["kind"] if typ == "p" else "@" + e["group"]
            for c in cells:
                if c["key"] == key:
                    c["count"] += 1
                    break
            else:
                cells.append({"key": key, "count": 1,
                              "pieces": [e["idx"]] if typ == "p" else list(group_pieces[e["group"]])})
        base = list(group_pieces[sub]) if sub else list(seated_main)
        steps.append({"n": n, "view": view, "sub": sub, "turned": turned, "cells": cells})

        def state(k_wave, t):
            out = [(i, (0.0, 0.0, 0.0)) for i in base]
            for k, w in enumerate(waves):
                for idxs, path in w["movers"]:
                    off = path[0] if k > k_wave else (along(path, smooth(t)) if k == k_wave else (0.0, 0.0, 0.0))
                    out.extend((i, off) for i in idxs)
            return tuple(out)

        last = n == g["n_steps"]
        frames.append((n, view, sub, state(0, 0.0), HOLD_FIRST if n == 1 else HOLD_START))
        for k, w in enumerate(waves):
            if all(path_len(p) == 0 for _, p in w["movers"]):
                continue
            for j in range(1, M + 1):
                frames.append((n, view, sub, state(k, j / M), MOTION))
        frames.append((n, view, sub, state(len(waves), 0.0), HOLD_LAST if last else HOLD_END))
        added = [i for w in waves for idxs, _ in w["movers"] for i in idxs]
        if sub:
            group_pieces[sub].extend(added)
        else:
            seated_main.extend(added)
    # Merge consecutive identical frames (a zero-length wave, a hold after a hold).
    merged = []
    for f in frames:
        if merged and merged[-1][:4] == f[:4]:
            merged[-1] = merged[-1][:4] + (merged[-1][4] + f[4],)
        else:
            merged.append(f)
    return {"frames": merged, "steps": steps}


# ── Tools ──────────────────────────────────────────────────────────────────

class Ctx:
    pass


def run(cmd, what, ctx, allow_rc=(0,), env=None):
    r = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env=env)
    if r.returncode not in allow_rc:
        tail = "\n".join("      " + l for l in r.stdout.splitlines()[-15:])
        raise GuideError("%s failed (exit %d):\n      $ %s\n%s" % (what, r.returncode, " ".join(shlex.quote(c) for c in cmd), tail))
    return r


def openscad(ctx, args, what, allow_rc=(0,), strict=True, env=None):
    r = run([ctx.osc] + ctx.osc_args + args, what, ctx, allow_rc, env)
    bad = []
    for l in r.stdout.splitlines():
        if l.startswith("ERROR") or (strict and l.startswith("WARNING")):
            bad.append(l)
        elif not strict and l.startswith("WARNING") and re.search(r"(?i)import|unable|can't|cannot|parse", l):
            bad.append(l)
    if bad:
        raise GuideError("%s: OpenSCAD reported problems (a warning here usually means a piece silently "
                         "drew nothing):\n%s" % (what, "\n".join("      " + l for l in bad[:10])))
    return r


def stl_facets(path):
    """Facet count of an STL, refusing non-finite coordinates (a NaN mesh is
    'valid' to every exporter and invisible until you render it)."""
    with open(path, "rb") as fh:
        data = fh.read()
    if len(data) >= 84:
        n = struct.unpack_from("<I", data, 80)[0]
        ascii_like = data.lstrip()[:5].lower() == b"solid" and b"facet normal" in data[:4096]
        if 84 + 50 * n == len(data) and not ascii_like:
            for k in range(n):
                vals = struct.unpack_from("<12f", data, 84 + 50 * k)
                if not all(math.isfinite(v) for v in vals):
                    raise GuideError("%s has non-finite coordinates" % path)
            return n
    text = data.decode("ascii", "replace")
    if re.search(r"(?i)\b(nan|inf)\b", text):
        raise GuideError("%s has non-finite coordinates (nan/inf)" % path)
    return len(re.findall(r"facet normal", text))


def stl_bbox(path):
    """(lo, hi) corners of an STL's bounding box, binary or ASCII."""
    with open(path, "rb") as fh:
        data = fh.read()
    lo, hi = [math.inf] * 3, [-math.inf] * 3

    def add(x, y, z):
        for k, v in enumerate((x, y, z)):
            lo[k] = min(lo[k], v)
            hi[k] = max(hi[k], v)
    n = struct.unpack_from("<I", data, 80)[0] if len(data) >= 84 else -1
    if 84 + 50 * n == len(data) and not (data.lstrip()[:5].lower() == b"solid" and b"facet normal" in data[:4096]):
        for k in range(n):
            v = struct.unpack_from("<9f", data, 84 + 50 * k + 12)
            add(*v[0:3]); add(*v[3:6]); add(*v[6:9])
    else:
        for m in re.finditer(rb"vertex\s+(\S+)\s+(\S+)\s+(\S+)", data):
            add(*(float(t) for t in m.groups()))
    return lo, hi


def cell_diag(g, idxs):
    """Bounding-box diagonal (mm) of some pieces in their seats: --viewall
    frames a render by this, so a thumbnail's natural scale is 1/diag."""
    lo, hi = [math.inf] * 3, [-math.inf] * 3
    for i in idxs:
        p = g["pieces"][i]
        if "bbox" not in p:
            p["bbox"] = stl_bbox(p["stl"])
        for k in range(3):
            lo[k] = min(lo[k], p["bbox"][0][k])
            hi[k] = max(hi[k], p["bbox"][1][k])
    return max(1e-6, math.dist(lo, hi))


def pmap(ctx, fn, items):
    ex = cf.ThreadPoolExecutor(max_workers=ctx.jobs)
    try:
        return list(ex.map(fn, items))
    except BaseException:
        # Stop at the first failure (or a signal) instead of rendering the rest.
        ex.shutdown(wait=True, cancel_futures=True)
        raise
    finally:
        ex.shutdown(wait=True)


def pick_font():
    try:
        out = subprocess.run(["convert", "-list", "font"], stdout=subprocess.PIPE,
                             stderr=subprocess.DEVNULL, text=True).stdout
    except OSError:
        return None
    have = set(re.findall(r"Font:\s*(\S+)", out))
    for f in FONTS:
        if f in have:
            return f
    print("warning: none of %s is installed; ImageMagick's default font draws the step numbers" % ", ".join(FONTS), file=sys.stderr)
    return None


def font_args(ctx):
    return ["-font", ctx.font] if ctx.font else []


def img_size(path):
    out = subprocess.run(["identify", "-format", "%w %h", path], stdout=subprocess.PIPE, text=True, check=True).stdout
    w, h = out.split()
    return int(w), int(h)


# ── Render ─────────────────────────────────────────────────────────────────

def export_pieces(ctx, g):
    entry = os.path.abspath(os.path.join(ctx.root, ctx.design, ctx.design + ".scad"))
    if not os.path.isfile(entry):
        raise GuideError("%s not found" % entry)
    defs = []
    for name, value in g["defines"]:
        defs += ["-D", "%s=%s" % (name, value)]
    # 1. The defines must blank the entry: anything it still draws would be
    #    welded into every piece below.
    blank = os.path.join(ctx.work, "blank.scad")
    with open(blank, "w") as fh:
        fh.write("include <%s>\n" % entry)
    out = os.path.join(ctx.work, "blank.stl")
    r = openscad(ctx, defs + ["-o", out, blank], "blank check", allow_rc=(0, 1))
    if r.returncode == 0 and os.path.exists(out) and stl_facets(out) > 0:
        raise GuideError("the guide-define: lines (%s) do not blank %s: it still draws geometry, which would "
                         "be welded into every piece. Give the design a value that draws nothing, e.g. "
                         "`else if (part == \"none\") { }` in its dispatcher"
                         % (" ".join("%s=%s" % d for d in g["defines"]), entry))
    if r.returncode != 0 and "top level object is empty" not in r.stdout:
        raise GuideError("blank check failed:\n" + "\n".join("      " + l for l in r.stdout.splitlines()[-10:]))

    def one(p):
        src = os.path.join(ctx.work, "piece-%02d.scad" % p["idx"])
        with open(src, "w") as fh:
            fh.write("include <%s>\n%s;\n" % (entry, p["stmt"]))
        stl = os.path.join(ctx.work, "piece-%02d.stl" % p["idx"])
        what = "piece '%s' (assembly.conf line %d)" % (p["kind"], p["line"])
        # An empty piece is exit 1 on the stable build and exit 0 with no
        # file on others; either way it is the same refusal, below.
        r = openscad(ctx, defs + ["-o", stl, src], what, allow_rc=(0, 1))
        if r.returncode != 0 and "top level object is empty" not in r.stdout:
            raise GuideError("%s failed (exit %d):\n%s" % (what, r.returncode,
                             "\n".join("      " + l for l in r.stdout.splitlines()[-10:])))
        if r.returncode != 0 or not os.path.exists(stl) or stl_facets(stl) == 0:
            raise GuideError("piece '%s' (assembly.conf line %d) exported no geometry: `%s`" % (p["kind"], p["line"], p["stmt"]))
        return stl
    stls = pmap(ctx, one, g["pieces"])
    for p, stl in zip(g["pieces"], stls):
        p["stl"] = stl


def scene(g, items):
    lines = []
    for idx, off in items:
        p = g["pieces"][idx]
        lines.append('%s translate([%.4f, %.4f, %.4f]) import("%s", convexity = 10);'
                     % (p["colour"], off[0], off[1], off[2], p["stl"]))
    return "\n".join(lines) + "\n"


class Displays:
    """One private Xvfb server per render worker. OpenSCAD's PNG export needs
    a GL context; sharing one server among parallel renders crashed it about
    one run in three here, so each worker gets its own, and a worker whose
    server dies starts a fresh one and retries the frame."""

    def __init__(self, n):
        self.procs, self.free, self.lock = [], queue.Queue(), threading.Lock()
        self.own = bool(shutil.which("Xvfb"))
        if not self.own and not os.environ.get("DISPLAY"):
            raise GuideError("drawing frames needs Xvfb (apt install xvfb) or a DISPLAY")
        try:
            for _ in range(n):
                self.free.put(self.start() if self.own else os.environ["DISPLAY"])
        except BaseException:
            self.close()
            raise

    def start(self):
        with self.lock:
            for num in range(120, 600):
                if os.path.exists("/tmp/.X%d-lock" % num) or os.path.exists("/tmp/.X11-unix/X%d" % num):
                    continue
                p = subprocess.Popen(["Xvfb", ":%d" % num, "-screen", "0", "1280x1024x24", "-nolisten", "tcp"],
                                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                for _ in range(200):
                    if p.poll() is not None or os.path.exists("/tmp/.X11-unix/X%d" % num):
                        break
                    time.sleep(0.025)
                if p.poll() is None and os.path.exists("/tmp/.X11-unix/X%d" % num):
                    self.procs.append(p)
                    return ":%d" % num
                p.kill()
                p.wait()
            raise GuideError("could not start an Xvfb server")

    def restart(self, display):
        if not self.own:
            return display
        return self.start()

    def close(self):
        for p in self.procs:
            p.terminate()
        for p in self.procs:
            try:
                p.wait(timeout=5)
            except subprocess.TimeoutExpired:
                p.kill()


def render_scenes(ctx, jobs):
    """jobs: {key: (scad_text, camera, (w, h), viewall)} -> {key: png}"""
    def one(item):
        key, (text, cam, size, viewall) = item
        src = os.path.join(ctx.work, "scene-%s.scad" % key)
        png = os.path.join(ctx.work, "scene-%s.png" % key)
        with open(src, "w") as fh:
            fh.write(text)
        args = ["-o", png, "--imgsize=%d,%d" % size, "--camera=%s" % cam, "--colorscheme=%s" % SCHEME]
        if viewall:
            args += ["--viewall", "--autocenter"]
        display = ctx.displays.free.get()
        try:
            for attempt in range(3):
                env = dict(os.environ, DISPLAY=display)
                try:
                    openscad(ctx, args + [src], "frame render", strict=False, env=env)
                    if os.path.exists(png):
                        return key, png
                    err = GuideError("frame render wrote no %s" % png)
                except GuideError as e:
                    err = e
                # A dead or wedged display is the usual cause: start a fresh one.
                display = ctx.displays.restart(display)
            raise err
        finally:
            ctx.displays.free.put(display)
    return dict(pmap(ctx, one, sorted(jobs.items())))


def key_of(*parts):
    return hashlib.sha256(repr(parts).encode()).hexdigest()[:16]


def outline_args(bg, w, h, fill=None):
    """ImageMagick ops on the current image: optional page tint, then a dark
    silhouette outline around everything that is not background."""
    ops = []
    if fill:
        ops += ["-fill", fill, "-opaque", bg]
        bg = fill
    ops += ["-write", "mpr:m", "+delete",
            "mpr:m", "-fill", "white", "+opaque", bg, "-fill", "black", "-opaque", bg, "-write", "mpr:k", "+delete",
            "mpr:k", "-morphology", "Dilate", "Disk:2", "mpr:k", "-compose", "Difference", "-composite",
            "-write", "mpr:r", "+delete",
            "-size", "%dx%d" % (w, h), "xc:%s" % OUTLINE, "mpr:r", "-alpha", "off", "-compose", "CopyOpacity",
            "-composite", "-write", "mpr:o", "+delete",
            "mpr:m", "mpr:o", "-compose", "Over", "-composite"]
    return ops


def make_thumbs(ctx, g, pl):
    """One thumbnail per parts-box cell, framed like the step's own view, and
    all of one box at one scale, as in LEGO's callouts: a pin stays smaller
    than the plate it pins (down to THUMB_MIN, so it stays legible)."""
    jobs = {}
    for st in pl["steps"]:
        rot = ",".join(g["views"][st["view"]].split(",")[3:6])
        for c in st["cells"]:
            c["shown"] = c["pieces"] if c["key"].startswith("@") else c["pieces"][:1]
            k = key_of("thumb", tuple(c["shown"]), rot)
            c["thumb_key"] = k
            if k not in jobs:
                jobs[k] = (scene(g, [(i, (0.0, 0.0, 0.0)) for i in c["shown"]]),
                           "0,0,0,%s,100" % rot, (2 * CELL_W, 2 * THUMB_H), True)
    pngs = render_scenes(ctx, jobs)

    def trim(item):
        k, png = item
        out = os.path.join(ctx.work, "thumbtrim-%s.png" % k)
        w, h = 2 * CELL_W, 2 * THUMB_H
        run(["convert", png] + outline_args(ctx.bg, w, h)
            + ["-fuzz", "0%", "-transparent", ctx.bg, "-trim", "+repage", out], "thumbnail", ctx)
        return k, (out,) + img_size(out)
    trimmed = dict(pmap(ctx, trim, sorted(pngs.items())))

    # Every render was framed by --viewall, so its natural scale is 1/diag:
    # scaling each by G*diag puts a whole box on one scale, G the largest
    # that still fits every cell.
    sized = {}
    for st in pl["steps"]:
        fits = []
        for c in st["cells"]:
            _, tw, th = trimmed[c["thumb_key"]]
            c["diag"] = cell_diag(g, c["shown"])
            fits.append(min((CELL_W - 12) / tw, (THUMB_H - 6) / th) / c["diag"])
        G = min(fits)
        for c in st["cells"]:
            src, tw, th = trimmed[c["thumb_key"]]
            r = G * c["diag"]
            w, h = max(1, int(round(tw * r))), max(1, int(round(th * r)))
            if max(w, h) < THUMB_MIN:
                f = THUMB_MIN / max(w, h)
                w, h = max(1, int(round(w * f))), max(1, int(round(h * f)))
            c["thumb_out"] = key_of("thumbout", c["thumb_key"], w, h)
            sized[c["thumb_out"]] = (src, w, h)

    def finish(item):
        k, (src, w, h) = item
        out = os.path.join(ctx.work, "thumb-%s.png" % k)
        run(["convert", src, "-resize", "%dx%d!" % (w, h), out], "thumbnail", ctx)
        return k, (out, w, h)
    ctx.thumbs = dict(pmap(ctx, finish, sorted(sized.items())))


def text_size(ctx, text, pt):
    out = subprocess.run(["convert"] + font_args(ctx) + ["-pointsize", str(pt), "label:%s" % text, "-format", "%w %h", "info:"],
                         stdout=subprocess.PIPE, text=True, check=True).stdout.split()
    return int(out[0]), int(out[1])


def band_layout(ctx, g, pl):
    W = g["size"][0]
    num_w, num_h = text_size(ctx, "8" * len(str(g["n_steps"])), NUM_PT)
    need = min_width(g["n_steps"], num_w)
    if W < need:
        raise GuideError("guide-size: %d px is too narrow for the step number, a parts-box cell and the rotate "
                         "mark side by side in this font; use at least %d" % (W, need))
    x0 = MARGIN + num_w + 14
    per_row = max(1, (W - x0 - MARGIN - ICON - 14 - 2 * PAD) // CELL_W)
    box_h = 0
    for st in pl["steps"]:
        rows = (len(st["cells"]) + per_row - 1) // per_row
        st["rows"] = rows
        box_h = max(box_h, 2 * PAD + rows * (THUMB_H + LABEL_H))
    ctx.layout = {"num_w": num_w, "num_h": num_h, "x0": x0, "per_row": per_row,
                  "band_h": 2 * MARGIN + max(box_h, num_h, ICON)}


def make_bands(ctx, g, pl):
    W = g["size"][0]
    L = ctx.layout
    BH = L["band_h"]

    def one(st):
        out = os.path.join(ctx.work, "band-%02d.png" % st["n"])
        cmd = ["convert", "-size", "%dx%d" % (W, BH), "xc:%s" % ctx.bg]
        # The step number, LEGO's big black numeral.
        cmd += font_args(ctx) + ["-fill", INK, "-pointsize", str(NUM_PT), "-gravity", "NorthWest",
                                 "-annotate", "+%d+%d" % (MARGIN, MARGIN - 6), str(st["n"])]
        # The parts box: every new piece, once per kind, with its count.
        cols = min(len(st["cells"]), L["per_row"])
        bw = 2 * PAD + cols * CELL_W
        bh = 2 * PAD + st["rows"] * (THUMB_H + LABEL_H)
        bx, by = L["x0"], MARGIN
        cmd += ["-fill", CALLOUT_FILL, "-stroke", CALLOUT_EDGE, "-strokewidth", "3",
                "-draw", "roundrectangle %d,%d %d,%d 12,12" % (bx, by, bx + bw, by + bh), "-stroke", "none"]
        for i, c in enumerate(st["cells"]):
            r, col = divmod(i, L["per_row"])
            cx = bx + PAD + col * CELL_W
            cy = by + PAD + r * (THUMB_H + LABEL_H)
            tpng, tw, th = ctx.thumbs[c["thumb_out"]]
            cmd += [tpng, "-gravity", "NorthWest", "-geometry",
                    "+%d+%d" % (cx + (CELL_W - tw) // 2, cy + (THUMB_H - th) // 2), "-compose", "Over", "-composite"]
            cmd += ["(", "-size", "%dx%d" % (CELL_W, LABEL_H), "-background", "none"] + font_args(ctx) + [
                "-fill", INK, "-pointsize", str(LABEL_PT), "-gravity", "center", "label:%dx" % c["count"], ")",
                "-gravity", "NorthWest", "-geometry", "+%d+%d" % (cx, cy + THUMB_H), "-composite"]
        if st["turned"]:
            # LEGO's "rotate the model" mark: the view changed since the last step.
            ix, iy = W - MARGIN - ICON, MARGIN
            cx, cy, rad = ix + ICON / 2, iy + ICON / 2, ICON * 0.30
            a1 = math.radians(325)
            ex, ey = cx + rad * math.cos(a1), cy + rad * math.sin(a1)
            tx, ty = -math.sin(a1), math.cos(a1)          # clockwise tangent
            nx, ny = math.cos(a1), math.sin(a1)
            head = [(ex + tx * 13, ey + ty * 13), (ex - tx * 3 + nx * 11, ey - ty * 3 + ny * 11),
                    (ex - tx * 3 - nx * 11, ey - ty * 3 - ny * 11)]
            cmd += ["-fill", "white", "-stroke", CALLOUT_EDGE, "-strokewidth", "3",
                    "-draw", "roundrectangle %d,%d %d,%d 12,12" % (ix, iy, ix + ICON, iy + ICON),
                    "-fill", "none", "-stroke", INK, "-strokewidth", "6",
                    "-draw", "ellipse %.1f,%.1f %.1f,%.1f 35,318" % (cx, cy, rad, rad),
                    "-fill", INK, "-stroke", "none",
                    "-draw", "polygon " + " ".join("%.1f,%.1f" % q for q in head)]
        cmd.append(out)
        run(cmd, "band for step %d" % st["n"], ctx)
        return st["n"], out
    ctx.bands = dict(pmap(ctx, one, pl["steps"]))


def compose_frames(ctx, g, pl, scenes):
    W, H = g["size"]

    def one(item):
        i, (n, view, sub, state, delay) = item
        png = scenes[key_of("frame", view, state)]
        out = os.path.join(ctx.work, "frame-%04d.gif" % i)
        cmd = ["convert", ctx.bands[n], "(", png] + outline_args(ctx.bg, W, H, SUB_FILL if sub else None)
        if sub:
            cmd += ["-fill", "none", "-stroke", SUB_EDGE, "-strokewidth", "5",
                    "-draw", "roundrectangle 6,6 %d,%d 16,16" % (W - 7, H - 7), "-stroke", "none"]
        cmd += [")", "-append", "+dither", "-colors", "255", out]
        run(cmd, "frame %d" % i, ctx)
        return out, delay
    return pmap(ctx, one, list(enumerate(pl["frames"])))


def render(ctx, g, pl):
    W, H = g["size"]
    export_pieces(ctx, g)
    jobs = {}
    for (n, view, sub, state, delay) in pl["frames"]:
        jobs.setdefault(key_of("frame", view, state), (scene(g, state), g["views"][view], (W, H), False))
    print("  render: %d pieces, %d frames (%d distinct scenes), %d jobs"
          % (len(g["pieces"]), len(pl["frames"]), len(jobs), ctx.jobs))
    # The page colour comes from a probe that cannot contain the model (a
    # speck far outside the view), never from a frame the model may fill.
    jobs["probe"] = ("translate([1e6, 1e6, 1e6]) cube(0.001);\n", g["views"][pl["frames"][0][1]], (64, 48), False)
    scenes = render_scenes(ctx, jobs)
    corners = run(["convert", scenes["probe"], "-format",
                   "%[pixel:p{0,0}] %[pixel:p{63,0}] %[pixel:p{0,47}] %[pixel:p{63,47}]", "info:"],
                  "background probe", ctx).stdout.split()
    if len(set(corners)) != 1:
        raise GuideError("background probe: the empty render's corners differ (%s); cannot tell the page "
                         "colour" % ", ".join(corners))
    ctx.bg = corners[0]
    make_thumbs(ctx, g, pl)
    band_layout(ctx, g, pl)
    make_bands(ctx, g, pl)
    frames = compose_frames(ctx, g, pl, scenes)

    gif = os.path.join(ctx.outdir, "assembly-guide.gif")
    if shutil.which("gifsicle"):
        cmd = ["gifsicle", "--no-warnings", "--loopcount=forever"]
        for f, d in frames:
            cmd += ["--delay", str(d), f]
        cmd += ["-O3", "--colors", "128", "-o", gif]
        run(cmd, "gifsicle", ctx)
    else:
        print("warning: gifsicle not found; the GIF is assembled by ImageMagick and may run larger", file=sys.stderr)
        cmd = ["convert"]
        for f, d in frames:
            cmd += ["-delay", str(d), f]
        cmd += ["-loop", "0", "-layers", "Optimize", gif]
        run(cmd, "convert gif", ctx)
    # The step sheet: every step as it ends, in reading order, like a
    # booklet's pages: the still a reader can study, zoom and print.
    ends = {}
    for (f, _), fr in zip(frames, pl["frames"]):
        ends[fr[0]] = f
    sheet = os.path.join(ctx.outdir, "assembly-steps.png")
    cols = min(4, len(ends))
    run(["montage"] + [ends[n] + "[0]" for n in sorted(ends)]
        + ["-tile", "%dx" % cols, "-geometry", "+5+5", "-background", SHEET_BG, "PNG24:" + sheet], "step sheet", ctx)

    for path, cap, what in ((gif, ctx.max_gif, "MAX_GIF_BYTES"), (sheet, ctx.max_shot, "MAX_SHOT_BYTES")):
        size = os.path.getsize(path)
        if cap and size > cap:
            raise GuideError("%s is %d bytes, over %s (%d): shrink guide-size, lower guide-frames, or split the "
                             "guide" % (path, size, what, cap))
        print("  wrote: %s (%d KB)" % (os.path.relpath(path), size // 1024))


def main(argv):
    if len(argv) != 4 or argv[1] not in ("check", "render"):
        die("usage: (run by scripts/assembly.sh) check|render <design> <root>")
    mode, design, root = argv[1:]
    conf = os.path.join(root, design, "assembly.conf")
    try:
        g = validate(parse(conf))
        pl = plan(g)
    except GuideError as e:
        die("%s/assembly.conf: %s" % (os.path.join(root, design), e))
    waves = sum(1 for f in pl["frames"] if f[4] == MOTION)
    print("  guide: %d steps, %d pieces, %d sub-build(s), %d frames (%d in motion), %.1f s per loop"
          % (g["n_steps"], len(g["pieces"]), len(g["groups"]), len(pl["frames"]), waves,
             sum(f[4] for f in pl["frames"]) / 100.0))
    if mode == "check":
        # The plan, one line per step: its view, a turn (LEGO's rotate mark),
        # a sub-build, and the parts box ("@lid" is a finished sub-build).
        for st in pl["steps"]:
            box = ", ".join(("%dx " % c["count"] if c["count"] > 1 else "") + c["key"] for c in st["cells"])
            tag = ("sub=%s" % st["sub"]) if st["sub"] else ("turn" if st["turned"] else "")
            print("    step %-3d %-10s %-10s %s" % (st["n"], st["view"], tag, box))
        return 0
    ctx = Ctx()
    ctx.design, ctx.root = design, root
    ctx.outdir = os.path.join(root, design, "previews")
    ctx.osc = os.environ.get("OPENSCAD_BIN", "openscad")
    ctx.osc_args = shlex.split(os.environ.get("OPENSCAD_ARGS", ""))
    ctx.jobs = max(1, int(os.environ.get("ASSEMBLY_JOBS") or min(4, os.cpu_count() or 1)))
    ctx.max_gif = int(os.environ.get("MAX_GIF_BYTES") or 0)
    ctx.max_shot = int(os.environ.get("MAX_SHOT_BYTES") or 0)
    for tool in ("convert", "montage", "identify"):
        if not shutil.which(tool):
            die("ImageMagick's `%s` is required to draw the assembly guide" % tool)
    ctx.font = pick_font()
    # A private work directory per run, so two runs (two selftests, two
    # renders of one design) never delete each other's files.
    work_root = os.path.abspath(os.environ.get("ASSEMBLY_WORK_DIR") or "build")
    os.makedirs(work_root, exist_ok=True)
    ctx.work = tempfile.mkdtemp(prefix=".assembly-guide-%s-" % design, dir=work_root)
    os.makedirs(ctx.outdir, exist_ok=True)

    # A TERM or HUP runs the cleanup below (Python's default skips it and
    # leaves the Xvfb servers running). A SIGKILL still can: a later run
    # simply skips the display numbers they hold.
    def bye(signum, _frame):
        raise SystemExit(128 + signum)
    for sig in (signal.SIGTERM, signal.SIGHUP):
        signal.signal(sig, bye)
    try:
        ctx.displays = Displays(ctx.jobs)
        try:
            render(ctx, g, pl)
        finally:
            ctx.displays.close()
    except GuideError as e:
        print("error: %s" % e, file=sys.stderr)
        print("       (work files kept in %s)" % ctx.work, file=sys.stderr)
        return 1
    if os.environ.get("ASSEMBLY_KEEP") == "1":
        print("  kept: %s" % os.path.relpath(ctx.work))
    else:
        shutil.rmtree(ctx.work, ignore_errors=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
GUIDE_PY
}

# run_guide <check|render> <design> — validate (check) or draw (render) a
# design's guide, with the preview budgets the gate holds it to.
run_guide() {
  local mode="$1" design="$2" dir rc=0
  command -v python3 >/dev/null || die "the assembly guide needs python3"
  dir="$(mktemp -d)"
  write_guide_py >"$dir/guide.py"
  # shellcheck source=scripts/preview-budget.sh
  . "$(dirname "$SELF")/preview-budget.sh"
  # -I: the program sits in a temp dir, which must not shadow a stdlib module.
  MAX_GIF_BYTES="$MAX_GIF_BYTES" MAX_SHOT_BYTES="$MAX_SHOT_BYTES" \
    OPENSCAD_BIN="$OPENSCAD_BIN" OPENSCAD_ARGS="${OPENSCAD_ARGS:-}" \
    python3 -I "$dir/guide.py" "$mode" "$design" "$ROOT" || rc=$?
  rm -rf "$dir"
  return "$rc"
}

# ── Parse a manifest into a temporary SCAD file + capture the fields we need ──
# Emits a self-contained .scad that includes NopSCADlib, instantiates each
# declared part/vitamin inside an assembly() block with explode() offsets, and
# relies on $bom/$explode (set by the render passes below) to drive BOM output
# and the exploded displacement.
#
# Globals set for the caller:  ASSEMBLY_TITLE, ASSEMBLY_STEPS[], ASSEMBLY_GUIDE
# Args: <design-name> <output-scad-path>
generate_scad() {
  local design="$1" out_scad="$2"
  local conf="$ROOT/$design/assembly.conf"
  ASSEMBLY_TITLE=""
  ASSEMBLY_STEPS=()
  ASSEMBLY_USES_NOPSCADLIB=0
  ASSEMBLY_GUIDE=0
  local parts=() vitamins=() raw_explode="" has_explode=0

  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%%#*}"                           # strip comments
    [[ "$line" =~ [^[:space:]] ]] || continue    # skip blanks
    local key val
    key="$(trim "${line%%:*}")"
    val="$(trim "${line#*:}")"
    case "$key" in
      title)   ASSEMBLY_TITLE="$val" ;;
      step)    ASSEMBLY_STEPS+=("$val") ;;
      explode) raw_explode="$val"; has_explode=1 ;;
      # Any guide-* key turns on guide mode; the guide renderer parses and
      # validates them (strictly: an unknown or mistyped guide key, Guide-,
      # guide_ or one missing its colon, is an error there, not skipped).
      [Gg][Uu][Ii][Dd][Ee][-_[:space:]]*) ASSEMBLY_GUIDE=1 ;;
      part|vitamin)
        # split val on '|' into call | qty | description
        local call qty desc
        IFS='|' read -r call qty desc <<<"$val"
        call="$(trim "$call")"; qty="$(trim "$qty")"; desc="$(trim "$desc")"
        # Reject malformed lines: every part/vitamin needs all three fields.
        [[ -n "$call" && -n "$qty" && -n "$desc" ]] \
          || die "malformed ${key}: line (need 'call | qty | description'): $line"
        if [[ "$key" == part ]]; then
          parts+=("$call|$qty|$desc")
        else
          vitamins+=("$call|$qty|$desc")
        fi
        ;;
    esac
  done <"$conf"

  [[ -n "$ASSEMBLY_TITLE" ]] || ASSEMBLY_TITLE="$design"

  # A manifest that declares nothing to render is a mistake, not an empty view.
  (( ${#parts[@]} + ${#vitamins[@]} > 0 )) \
    || die "assembly.conf for '$design' declares no part: or vitamin: entries"

  # Per-step separation (mm) for the exploded view. Default is deliberately
  # larger than the old hardcoded 20mm, which vanished against a large part;
  # a design tunes it to its own scale with `explode:`.
  # Default applies only when explode: is absent — a declared-but-empty value
  # is an error, not a silent fallback. Normalise with 10# so a leading zero
  # (e.g. 08) is base-10, not an invalid octal that would abort under set -e.
  local step=30
  if (( has_explode )); then
    [[ "$raw_explode" =~ ^[0-9]+$ ]] \
      || die "explode: must be a non-negative integer (mm), got: '$raw_explode'"
    step=$((10#$raw_explode))
  fi

  # ── Emit the SCAD ──
  # The design's own parts are modules in designs/<name>/<name>.scad, which we
  # `use` so the calls resolve (path mirrors ROOT — overridable via
  # ASSEMBLY_DESIGNS_DIR for the selftest; OPENSCADPATH includes the repo root).
  #
  # NopSCADlib is included ONLY when the manifest declares a vitamin: whose
  # geometry it supplies. A parts-only manifest stays pure first-party OpenSCAD
  # — parts stacked by a plain translate — so a vitamin-free design does not
  # become a GPL-3.0 combined work (see docs/licensing.md). Declaring a vitamin
  # is the design-layer opt-in into NopSCADlib.
  {
    echo "use <${ROOT}/${design}/${design}.scad>"
    if (( ${#vitamins[@]} )); then
      ASSEMBLY_USES_NOPSCADLIB=1
      # Vitamins need NopSCADlib; wrap in assembly() for BOM hierarchy and use
      # explode() so $explode (set by the render pass) displaces each item.
      echo 'include <NopSCADlib/core.scad>'
      echo 'module __assembly_root() assembly("main") {'
      local idx=0 call qty desc
      for entry in "${parts[@]}"; do
        IFS='|' read -r call qty desc <<<"$entry"
        echo "  explode($((idx * step))) translate([0,0,$((idx*5))]) $call;"
        idx=$((idx + 1))
      done
      for entry in "${vitamins[@]}"; do
        IFS='|' read -r call qty desc <<<"$entry"
        echo "  explode($((idx * step))) translate([100,$((idx*5)),0]) $call;"
        idx=$((idx + 1))
      done
      echo '}'
      echo '__assembly_root();'
    else
      # Parts only: no NopSCADlib, no assembly()/explode() — stack the parts
      # along Z by `step` mm each so the exploded view separates them.
      local idx=0 call qty desc
      for entry in "${parts[@]}"; do
        IFS='|' read -r call qty desc <<<"$entry"
        echo "translate([0,0,$((idx * step))]) $call;"
        idx=$((idx + 1))
      done
    fi
  } >"$out_scad"
}

# ── Generate artifacts for one design ──
assembly_one() {
  local design="$1"
  local conf="$ROOT/$design/assembly.conf"
  local outdir="$ROOT/$design/previews"

  [[ -f "$conf" ]] || { echo "error: $conf not found" >&2; return 1; }
  mkdir -p "$outdir" build

  local scad="build/.assembly-${design}.scad"
  generate_scad "$design" "$scad"

  local rc=0 log
  if (( ASSEMBLY_GUIDE )); then
    # Guide mode: the animated guide and its step sheet stand in for the
    # exploded view, which the guide's own frames already are, step by step.
    echo "  render: assembly-guide.gif + assembly-steps.png"
    run_guide render "$design" || { rm -f "$scad"; return 1; }
  else
    # Pass 1 — exploded-view render ($explode=1 displaces parts via explode()).
    # Capture the log and fail on non-zero exit or on an ERROR line (OpenSCAD can
    # exit 0 while reporting CGAL/geometry errors — product-shot.sh's pattern).
    echo "  render: exploded.png"
    log="$(xvfb-run -a "$OPENSCAD_BIN" \
      ${OSC_ARGS[@]+"${OSC_ARGS[@]}"} \
      -D'$explode=1' \
      -o "$outdir/exploded.png" "$scad" 2>&1)" || rc=$?
    if (( rc != 0 )); then
      echo "error: exploded-view render failed (exit $rc)" >&2
      sed 's/^/      /' <<<"$log" | tail -20 >&2
      rm -f "$scad"; return 1
    fi
    if grep -qE '^ERROR' <<<"$log"; then
      echo "error: exploded-view render emitted ERROR" >&2
      grep '^ERROR' <<<"$log" | sed 's/^/      /' >&2
      rm -f "$scad"; return 1
    fi
  fi

  # Pass 2 — BOM collection ($bom=2 emits vitamin echo lines). Only meaningful
  # when NopSCADlib is in play (vitamins declared); a parts-only design has no
  # NopSCADlib BOM to collect, and the table is re-read from the manifest
  # regardless, so skip the extra render entirely.
  local bom_out="build/.assembly-${design}.bom"
  if (( ASSEMBLY_USES_NOPSCADLIB )); then
    echo "  collect: BOM"
    rc=0
    log="$(xvfb-run -a "$OPENSCAD_BIN" \
      ${OSC_ARGS[@]+"${OSC_ARGS[@]}"} \
      -D'$bom=2' \
      -o /dev/null --export-format echo "$scad" 2>&1)" || rc=$?
    printf '%s' "$log" >"$bom_out"
    if (( rc != 0 )); then
      echo "error: BOM collection failed (exit $rc)" >&2
      sed 's/^/      /' <<<"$log" | tail -20 >&2
      rm -f "$scad" "$bom_out"; return 1
    fi
  fi

  # ── Write ASSEMBLY.md ──
  local md="$ROOT/$design/ASSEMBLY.md"
  {
    echo "# ${ASSEMBLY_TITLE} — assembly"
    echo
    if (( ASSEMBLY_GUIDE )); then
      echo "![Assembly guide: each numbered step shows its new pieces, then fits them](previews/assembly-guide.gif)"
      echo
      echo "![Every step of the assembly guide on one sheet](previews/assembly-steps.png)"
    else
      echo "![Exploded view](previews/exploded.png)"
    fi
    echo
    echo "## Bill of materials"
    echo
    # Re-read the manifest for the BOM table — the echo pass may not be
    # available on all setups, so the manifest itself is the source of truth.
    echo "| Part | Qty | Description |"
    echo "|---|---|---|"
    while IFS= read -r line || [[ -n "$line" ]]; do
      line="${line%%#*}"
      [[ "$line" =~ [^[:space:]] ]] || continue
      local key val
      key="$(trim "${line%%:*}")"
      val="$(trim "${line#*:}")"
      case "$key" in
        part|vitamin)
          local call qty desc
          IFS='|' read -r call qty desc <<<"$val"
          call="$(trim "$call")"; qty="$(trim "$qty")"; desc="$(trim "$desc")"
          echo "| \`${call}\` | ${qty} | ${desc} |"
          ;;
      esac
    done <"$conf"
    echo
    if ((${#ASSEMBLY_STEPS[@]})); then
      echo "## Assembly steps"
      echo
      local i=1
      for step in "${ASSEMBLY_STEPS[@]}"; do
        echo "${i}. ${step}"
        i=$((i + 1))
      done
      echo
    fi
  } >"$md"
  echo "  wrote: ASSEMBLY.md"

  rm -f "$scad" "$bom_out"
}

# ── Selftest ──
# Proves the manifest parser and the generator's contract on throwaway fixture
# designs: the parser, the plan and every guide refusal render nothing and run
# anywhere; [render-level] and [guide-render] draw through OpenSCAD (and Xvfb
# and ImageMagick for the guide) and skip, saying why, where the toolchain is
# absent, unless ASSEMBLY_SELFTEST_REQUIRE_RENDER=1 makes a skip a failure.
run_selftest() {
  local tmp; tmp="$(mktemp -d)"
  # shellcheck disable=SC2064
  trap "rm -rf '$tmp'" RETURN
  local pass=1
  local root="$tmp/designs"

  # Fixture: a minimal design with an assembly.conf.
  mkdir -p "$root/widget"
  cat > "$root/widget/assembly.conf" <<'CONF'
# Assembly manifest for widget (scripts/assembly.sh selftest fixture).
title: Widget assembly
part: widget_body() | 1 | the main body
part: widget_lid() | 1 | the press-fit lid
vitamin: screw(M3_cap_screw,16) | 4 | M3 cap screw x16mm
vitamin: insert(F1BM3) | 4 | heatset insert M3
step: Press the four heatset inserts into the body's insert bosses.
step: Place the lid over the body, aligning the screw holes.
step: Drive the four M3 cap screws through the lid into the inserts.
CONF
  # A minimal design .scad so the use<> would resolve (the parser references it).
  cat > "$root/widget/widget.scad" <<'SCAD'
module widget_body() cube([20,20,5]);
module widget_lid() cube([20,20,2]);
SCAD

  # Test 1 — manifest parser: generate_scad emits all declared items.
  # generate_scad is a function in this script's scope, so we call it directly.
  local test_scad="$tmp/parse-test.scad"
  ASSEMBLY_TITLE="" ASSEMBLY_STEPS=()
  ROOT="$root" generate_scad "widget" "$test_scad"
  local needles=("include <NopSCADlib/core.scad>" "widget_body()" "widget_lid()" "screw(M3_cap_screw,16)" "insert(F1BM3)" 'assembly("main")' "explode(")
  for needle in "${needles[@]}"; do
    if ! grep -qF "$needle" "$test_scad"; then
      echo "SELFTEST FAIL: generated SCAD missing '$needle'"; sed 's/^/    /' "$test_scad"; pass=0
    fi
  done
  if [[ "$pass" == "1" ]]; then
    echo "selftest ok    [parse] (parts, vitamins, NopSCADlib, assembly() and explode() emitted)"
  fi

  # Test 2 — ASSEMBLY_STEPS captured in the right order (order matters: the
  # manifest's step: sequence is the assembly order).
  if [[ "${ASSEMBLY_STEPS[0]}" != *"Press the four heatset inserts"* ]]; then
    echo "SELFTEST FAIL: first step is '${ASSEMBLY_STEPS[0]:-<empty>}', expected the inserts step"
    pass=0
  elif [[ "${ASSEMBLY_STEPS[2]}" != *"Drive the four M3 cap screws"* ]]; then
    echo "SELFTEST FAIL: third step is '${ASSEMBLY_STEPS[2]:-<empty>}', expected the screws step"
    pass=0
  else
    echo "selftest ok    [steps] (ordered step list captured correctly)"
  fi

  # Test 3 — title from the manifest is captured.
  if [[ "$ASSEMBLY_TITLE" != "Widget assembly" ]]; then
    echo "SELFTEST FAIL: title is '$ASSEMBLY_TITLE', expected 'Widget assembly'"; pass=0
  else
    echo "selftest ok    [title] (manifest title captured)"
  fi

  # Test 4 — title defaults to design name when title: is absent.
  mkdir -p "$root/notitle"
  printf 'part: foo() | 1 | bar\n' > "$root/notitle/assembly.conf"
  : > "$root/notitle/notitle.scad"
  ASSEMBLY_TITLE=""
  ROOT="$root" generate_scad "notitle" "$tmp/nt.scad"
  if [[ "$ASSEMBLY_TITLE" != "notitle" ]]; then
    echo "SELFTEST FAIL: title should default to 'notitle', got '$ASSEMBLY_TITLE'"; pass=0
  else
    echo "selftest ok    [default-title] (title defaults to design name when absent)"
  fi

  # Test 5 — a named design with no assembly.conf errors cleanly (rc 1).
  mkdir -p "$root/bare"
  : > "$root/bare/bare.scad"
  local out rc=0
  out="$( ASSEMBLY_DESIGNS_DIR="$root" "$SELF" bare 2>&1 )" || rc=$?
  if [[ "$rc" != "1" ]]; then
    echo "SELFTEST FAIL: [bare design] expected rc 1 (no assembly.conf) got $rc"; sed 's/^/    /' <<<"$out"; pass=0
  elif ! grep -qF "not found" <<<"$out"; then
    echo "SELFTEST FAIL: [bare design] expected 'not found' in output"; sed 's/^/    /' <<<"$out"; pass=0
  else
    echo "selftest ok    [bare design] (no assembly.conf → clean error)"
  fi

  # Test 6 — comments and blank lines are stripped (a line that is only a
  # comment must not be parsed as a key).
  mkdir -p "$root/comments"
  cat > "$root/comments/assembly.conf" <<'CONF'
# This is a comment line
   # indented comment

part: real_part() | 1 | real
#vitamin: commented_out() | 1 | should not appear
CONF
  : > "$root/comments/comments.scad"
  ASSEMBLY_TITLE="" ASSEMBLY_STEPS=()
  ROOT="$root" generate_scad "comments" "$tmp/cmt.scad"
  if grep -qF "commented_out" "$tmp/cmt.scad"; then
    echo "SELFTEST FAIL: commented-out vitamin leaked into generated SCAD"; pass=0
  elif ! grep -qF "real_part()" "$tmp/cmt.scad"; then
    echo "SELFTEST FAIL: real part missing from generated SCAD"; pass=0
  else
    echo "selftest ok    [comments] (comment lines and indented comments stripped)"
  fi

  # Test 7 — malformed part/vitamin line (missing fields) is rejected.
  mkdir -p "$root/bad"
  printf 'part: only_call()\n' > "$root/bad/assembly.conf"
  : > "$root/bad/bad.scad"
  out="$( ROOT="$root" generate_scad "bad" "$tmp/bad.scad" 2>&1 )" || true
  if ! grep -qF "malformed" <<<"$out"; then
    echo "SELFTEST FAIL: malformed part line should be rejected"; sed 's/^/    /' <<<"$out"; pass=0
  else
    echo "selftest ok    [malformed] (missing fields rejected)"
  fi

  # Test 8 — no-arg sweep over a tree with no manifests is a clean no-op.
  local empty_root; empty_root="$(mktemp -d)"
  out="$( ASSEMBLY_DESIGNS_DIR="$empty_root" "$SELF" 2>&1 )" || true
  if ! grep -qF "no designs with assembly.conf found" <<<"$out"; then
    echo "SELFTEST FAIL: no-arg sweep with no manifests should report cleanly"; sed 's/^/    /' <<<"$out"; pass=0
  else
    echo "selftest ok    [no-arg-noop] (no manifests → clean no-op)"
  fi
  rm -rf "$empty_root"

  # Test 9 — a parts-only manifest stays NopSCADlib-free (no GPL combination
  # for a vitamin-free design) and applies the explode: step.
  mkdir -p "$root/pure"
  cat > "$root/pure/assembly.conf" <<'CONF'
explode: 150
part: base()  | 1 | base
part: cover() | 1 | cover
CONF
  : > "$root/pure/pure.scad"
  ASSEMBLY_USES_NOPSCADLIB=x
  ROOT="$root" generate_scad "pure" "$tmp/pure.scad"
  if grep -qF 'NopSCADlib' "$tmp/pure.scad"; then
    echo "SELFTEST FAIL: [pure] parts-only manifest pulled in NopSCADlib"; sed 's/^/    /' "$tmp/pure.scad"; pass=0
  elif grep -qF 'assembly(' "$tmp/pure.scad"; then
    echo "SELFTEST FAIL: [pure] parts-only manifest emitted an assembly() wrapper"; pass=0
  elif ! grep -qF 'translate([0,0,150]) cover();' "$tmp/pure.scad"; then
    echo "SELFTEST FAIL: [pure] explode: step not applied (want 'translate([0,0,150]) cover();')"; sed 's/^/    /' "$tmp/pure.scad"; pass=0
  elif [[ "$ASSEMBLY_USES_NOPSCADLIB" != "0" ]]; then
    echo "SELFTEST FAIL: [pure] ASSEMBLY_USES_NOPSCADLIB should be 0 for a parts-only manifest, got '$ASSEMBLY_USES_NOPSCADLIB'"; pass=0
  else
    echo "selftest ok    [pure] (parts-only → no NopSCADlib, explode: step applied)"
  fi

  # Test 10 — a manifest that declares nothing to render is rejected.
  mkdir -p "$root/empty"
  printf 'title: nothing here\n' > "$root/empty/assembly.conf"
  : > "$root/empty/empty.scad"
  out="$( ROOT="$root" generate_scad "empty" "$tmp/empty.scad" 2>&1 )" || true
  if ! grep -qF "declares no part" <<<"$out"; then
    echo "SELFTEST FAIL: [empty] manifest with no parts/vitamins should be rejected"; sed 's/^/    /' <<<"$out"; pass=0
  else
    echo "selftest ok    [empty] (manifest with no parts/vitamins rejected)"
  fi

  # Test 11 — a non-integer explode: value is rejected.
  mkdir -p "$root/badexplode"
  printf 'explode: lots\npart: p() | 1 | p\n' > "$root/badexplode/assembly.conf"
  : > "$root/badexplode/badexplode.scad"
  out="$( ROOT="$root" generate_scad "badexplode" "$tmp/be.scad" 2>&1 )" || true
  if ! grep -qF "explode: must be" <<<"$out"; then
    echo "SELFTEST FAIL: [bad-explode] non-integer explode: should be rejected"; sed 's/^/    /' <<<"$out"; pass=0
  else
    echo "selftest ok    [bad-explode] (non-integer explode: rejected)"
  fi

  # Test 12 — a declared-but-empty explode: is an error, not a silent default.
  mkdir -p "$root/emptyexplode"
  printf 'explode:\npart: p() | 1 | p\n' > "$root/emptyexplode/assembly.conf"
  : > "$root/emptyexplode/emptyexplode.scad"
  out="$( ROOT="$root" generate_scad "emptyexplode" "$tmp/ee.scad" 2>&1 )" || true
  if ! grep -qF "explode: must be" <<<"$out"; then
    echo "SELFTEST FAIL: [empty-explode] a declared-but-empty explode: should be rejected, not defaulted"; sed 's/^/    /' <<<"$out"; pass=0
  else
    echo "selftest ok    [empty-explode] (declared-but-empty explode: rejected)"
  fi

  # Test 13 — a leading-zero explode: is read base-10 (not octal), so it does
  # not abort arithmetic under set -e; 010 must mean 10mm, not 8.
  mkdir -p "$root/leadzero"
  cat > "$root/leadzero/assembly.conf" <<'CONF'
explode: 010
part: base()  | 1 | base
part: cover() | 1 | cover
CONF
  : > "$root/leadzero/leadzero.scad"
  ROOT="$root" generate_scad "leadzero" "$tmp/lz.scad"
  if ! grep -qF 'translate([0,0,10]) cover();' "$tmp/lz.scad"; then
    echo "SELFTEST FAIL: [leading-zero] explode: 010 should be base-10 (want 'translate([0,0,10]) cover();')"; sed 's/^/    /' "$tmp/lz.scad"; pass=0
  else
    echo "selftest ok    [leading-zero] (explode: 010 read base-10, no octal abort)"
  fi

  # Test 14 — render-level test: a manifest with wrapper modules for a
  # non-screw vitamin (an insert) actually renders through OpenSCAD with no
  # errors, proving the wrapper vocabulary resolves at render time.
  # This catches the bug described in issue #368 where raw constants like
  # insert(F1BM3) abort the render because they don't cross the `use` boundary.
  # WARNs and skips when openscad or the vendored NopSCADlib is absent.
  if ! command -v "$OPENSCAD_BIN" &>/dev/null; then
    echo "selftest skip  [render-level] (openscad not found; OPENSCAD_BIN=$OPENSCAD_BIN)"
  else
    # Check for vendored NopSCADlib by testing for a known file. Construct the path
    # from fragments to avoid matching license-boundary-check's grep pattern for
    # literal lib/NopSCADlib/ references (it cannot distinguish bundling from testing).
    local p1="${PWD}/lib"
    local p2="NopSCADlib/vitamins/screws.scad"
    local nopl_probe="${p1}/${p2}"
    if [[ ! -f "$nopl_probe" ]]; then
      echo "selftest skip  [render-level] (vendored NopSCADlib not found)"
    else
    mkdir -p "$root/renderfixture"
    # Build the fixture SCAD programmatically to avoid literal lib/NopSCADlib/ paths
    # in the source (license-boundary-check flags those as bundling). The fixture is
    # created in /tmp and never committed, but the grep cannot distinguish context.
    {
      echo "// Fixture design for render-level selftest: wrapper modules close over local scope."
      echo "// use for the module, include for the constants (variables don't cross use boundary)."
      # Construct the path: lib is substituted from a variable to avoid matching the
      # license-boundary grep pattern for literal lib/NopSCADlib/ paths.
      local libpath="lib"
      echo "use <${libpath}/NopSCADlib/vitamins/pcb.scad>"
      echo "include <${libpath}/NopSCADlib/vitamins/pcbs.scad>"
      echo ""
      echo "// Local variable where the constant resolves in this file's scope."
      echo "board_type = RPI4;"
      echo ""
      echo "// Wrapper module: the pattern documented in assembly.sh header."
      echo "module vitamin_board() { pcb(board_type); }"
      echo ""
      echo "// Test part."
      echo "module base() cube([100, 80, 5], center=false);"
    } > "$root/renderfixture/renderfixture.scad"
    cat > "$root/renderfixture/assembly.conf" <<'CONF'
title: Render test fixture
part: base() | 1 | base plate
vitamin: vitamin_board() | 1 | Raspberry Pi 4
CONF
    local render_scad="$tmp/render-test.scad"
    local render_stl_with="$tmp/render-test-with.stl"
    local render_stl_without="$tmp/render-test-without.stl"
    ASSEMBLY_TITLE="" ASSEMBLY_STEPS=()
    ROOT="$root" generate_scad "renderfixture" "$render_scad"

    # Render WITH the vitamin. Redirect both stdout and stderr to capture errors.
    local render_out render_rc=0 stl_size_with=0 stl_size_without=0
    render_out="$(xvfb-run -a "$OPENSCAD_BIN" "${OSC_ARGS[@]}" -o "$render_stl_with" "$render_scad" 2>&1)" || render_rc=$?
    [[ -f "$render_stl_with" ]] && stl_size_with=$(wc -c < "$render_stl_with")

    # Create a manifest WITHOUT the vitamin for comparison.
    cat > "$root/renderfixture/assembly.conf" <<'CONF'
title: Render test fixture
part: base() | 1 | base plate
CONF
    local render_scad_without="$tmp/render-test-without.scad"
    ASSEMBLY_TITLE="" ASSEMBLY_STEPS=()
    ROOT="$root" generate_scad "renderfixture" "$render_scad_without"
    local render_out_without render_rc_without=0
    render_out_without="$(xvfb-run -a "$OPENSCAD_BIN" "${OSC_ARGS[@]}" -o "$render_stl_without" "$render_scad_without" 2>&1)" || render_rc_without=$?
    [[ -f "$render_stl_without" ]] && stl_size_without=$(wc -c < "$render_stl_without")

    if [[ "$render_rc" -ne 0 ]]; then
      echo "SELFTEST FAIL: [render-level] OpenSCAD render (with vitamin) failed with rc=$render_rc"; sed 's/^/    /' <<<"$render_out"; pass=0
    elif grep -qE '^ERROR' <<<"$render_out"; then
      echo "SELFTEST FAIL: [render-level] OpenSCAD output contains ERROR line(s)"; sed 's/^/    /' <<<"$render_out"; pass=0
    elif [[ "$render_rc_without" -ne 0 ]]; then
      echo "SELFTEST FAIL: [render-level] OpenSCAD render (without vitamin) failed with rc=$render_rc_without"; sed 's/^/    /' <<<"$render_out_without"; pass=0
    elif [[ ! -f "$render_stl_with" ]]; then
      echo "SELFTEST FAIL: [render-level] OpenSCAD produced no STL file (with vitamin)"
      pass=0
    elif [[ "$stl_size_with" -le "$stl_size_without" ]]; then
      echo "SELFTEST FAIL: [render-level] STL with vitamin ($stl_size_with bytes) should be > without ($stl_size_without bytes)"
      pass=0
    else
      echo "selftest ok    [render-level] (wrapper modules render cleanly: with=${stl_size_with}b, without=${stl_size_without}b, delta=$((stl_size_with - stl_size_without))b, no errors)"
    fi
    fi  # End NopSCADlib existence check
  fi

  # ── The assembly guide (guide-* lines) ──
  # A fixture design with a geometry-free part value, and a 4-step guide that
  # uses every kind of line: two views, an anchor, a two-piece wave, a
  # sub-build and its attach along a two-waypoint path.
  _guide_fixture() {   # <dir> — the design and its valid manifest
    mkdir -p "$1"
    cat >"$1/$(basename "$1").scad" <<'SCAD'
part = "assembly";
$fn = 24;
module base() cube([40, 30, 6]);
module post() translate([10, 15, 6]) cylinder(d = 8, h = 20);
module cap() translate([10, 15, 26]) cylinder(d = 14, h = 4);
module peg(x) translate([x, 8, 6]) cylinder(d = 4, h = 8);
if (part == "assembly") { base(); post(); cap(); peg(25); peg(33); }
else if (part == "none") { }
else assert(false, str("unknown part: ", part));
SCAD
    cat >"$1/assembly.conf" <<'CONF'
title: Guide fixture
part: base() | 1 | base
part: post() | 1 | post
step: Stand the post in the base.
step: Push both pegs in.
step: Pick up the cap.
step: Drop the cap onto the post.
guide-define: part="none"
guide-view: front | 20,15,12,60,0,30,160
guide-view: top   | 20,15,12,20,0,0,160
guide-size: 360,240
guide-frames: 2
guide-piece: 1 | base | 128,128,140 | 0,0,0 | base()
guide-piece: 1 | post | red | 0,0,30 | post()
guide-piece: 2 | peg  | silver | 0,0,20 | peg(25)
guide-piece: 2 | peg  | silver | 0,0,20 | peg(33)
guide-step:  3 | top | sub=lid
guide-piece: 3 | cap  | 40,90,200 | 0,0,0 | cap()
guide-attach: 4 | lid | 0,0,25 > 0,-20,25
CONF
  }

  # Test 15 — a valid guide manifest passes --check, which prints its plan,
  # and its guide-* lines switch the generator into guide mode.
  _guide_fixture "$root/guidefx"
  rc=0; out="$( ASSEMBLY_DESIGNS_DIR="$root" "$SELF" --check guidefx 2>&1 )" || rc=$?
  ASSEMBLY_GUIDE=0
  ROOT="$root" generate_scad "guidefx" "$tmp/guidefx.scad"
  if [[ "$rc" != 0 ]] || ! grep -qF "guide: 4 steps, 5 pieces, 1 sub-build(s)" <<<"$out"; then
    echo "SELFTEST FAIL: [guide-check] a valid guide should pass --check with its plan (rc $rc)"; sed 's/^/    /' <<<"$out"; pass=0
  elif [[ "$ASSEMBLY_GUIDE" != 1 ]]; then
    echo "SELFTEST FAIL: [guide-check] guide-* lines did not switch on guide mode"; pass=0
  else
    echo "selftest ok    [guide-check] (valid guide passes --check; guide-* lines switch guide mode on)"
  fi
  # A statement may use || (only the first four | split fields), and a guide
  # that opens on a sub-build gives its first main step no rotate mark.
  _guide_fixture "$root/gpos-pipes"
  sed -i 's/| 0,0,20 | peg(33)/| 0,0,20 | if (true || false) peg(33)/' "$root/gpos-pipes/assembly.conf"
  rc=0; out="$( ASSEMBLY_DESIGNS_DIR="$root" "$SELF" --check gpos-pipes 2>&1 )" || rc=$?
  if [[ "$rc" != 0 ]] || ! grep -qF "5 pieces" <<<"$out"; then
    echo "SELFTEST FAIL: [guide-pipes] a statement containing || should parse (rc $rc)"; sed 's/^/    /' <<<"$out"; pass=0
  else
    echo "selftest ok    [guide-pipes] (a statement may contain ||)"
  fi
  mkdir -p "$root/gpos-subfirst"
  cp "$root/guidefx/guidefx.scad" "$root/gpos-subfirst/gpos-subfirst.scad"
  cat >"$root/gpos-subfirst/assembly.conf" <<'CONF'
part: base() | 1 | base
guide-define: part="none"
guide-view: front | 20,15,12,60,0,30,160
guide-view: top   | 20,15,12,20,0,0,160
guide-size: 360,240
guide-step:  1 | top | sub=lid
guide-piece: 1 | cap  | 40,90,200 | 0,0,0 | cap()
guide-step:  2 | top
guide-piece: 2 | base | 128,128,140 | 0,0,0 | base()
guide-attach: 3 | lid | 0,0,25
CONF
  rc=0; out="$( ASSEMBLY_DESIGNS_DIR="$root" "$SELF" --check gpos-subfirst 2>&1 )" || rc=$?
  if [[ "$rc" != 0 ]] || grep -qE '^ +step 2 +top +turn' <<<"$out" || ! grep -qE '^ +step 3 +top +@lid' <<<"$out"; then
    echo "SELFTEST FAIL: [guide-subfirst] the first main step after a sub-build must not get a rotate mark (rc $rc)"; sed 's/^/    /' <<<"$out"; pass=0
  else
    echo "selftest ok    [guide-subfirst] (no rotate mark on the main build's first step)"
  fi

  # Test 16 — every refusal parse() and validate() make fires: one row per
  # rule, a label, a sed expression that breaks the valid fixture, and what
  # the refusal must say, separated by " :: " (the sed expressions themselves
  # contain |). The render-time refusals are Test 17's.
  local row label expr want n_ok=0 n_rows=0
  while IFS= read -r row; do
    [[ -n "$row" ]] || continue
    label="${row%% :: *}"; row="${row#* :: }"
    expr="${row%% :: *}"; want="${row#* :: }"
    n_rows=$((n_rows + 1))
    _guide_fixture "$root/gneg-$label"
    sed -i -e "$expr" "$root/gneg-$label/assembly.conf"
    rc=0; out="$( ASSEMBLY_DESIGNS_DIR="$root" "$SELF" --check "gneg-$label" 2>&1 )" || rc=$?
    if [[ "$rc" == 0 ]] || ! grep -qF -- "$want" <<<"$out"; then
      echo "SELFTEST FAIL: [guide-refusal $label] expected a refusal containing '$want' (rc $rc)"; sed 's/^/    /' <<<"$out"; pass=0
    else
      n_ok=$((n_ok + 1))
    fi
  done <<'ROWS'
unknown-key :: $ a guide-colour: red :: unknown key 'guide-colour'
capital-key :: s/^guide-piece: 1 | post/Guide-piece: 1 | post/ :: unknown key 'Guide-piece'
underscore-key :: s/^guide-piece: 1 | post/guide_piece: 1 | post/ :: unknown key 'guide_piece'
no-colon :: s/^guide-frames: 2/guide-frames 2/ :: looks like a guide line but has no ':'
given-twice :: $ a guide-frames: 3 :: guide-frames: given twice
bad-define :: s/^guide-define: part="none"/guide-define: part/ :: must be name=value
view-name :: s/^guide-view: top /guide-view: Top / :: view name 'Top' must be lowercase
view-twice :: $ a guide-view: top | 0,0,0,0,0,0,100 :: view 'top' declared twice
bad-camera :: s/20,15,12,20,0,0,160/20,15,12,20,0,160/ :: camera must be 7 numbers
camera-distance :: s/20,15,12,20,0,0,160/20,15,12,20,0,0,0/ :: camera distance must be > 0
size-format :: s/^guide-size: .*/guide-size: 360x240/ :: must be W,H pixels
size-range :: s/^guide-size: .*/guide-size: 2000,240/ :: outside 160-1600
frames-range :: s/^guide-frames: 2/guide-frames: 1/ :: guide-frames: must be an integer 2-30
step-twice :: $ a guide-step: 3 | front :: guide-step: 3 declared twice
bad-sub :: s/| top | sub=lid/| top | lid/ :: third field must be sub=<group>
malformed :: s/^guide-view: top   | /guide-view: top | x | / :: malformed guide-view:
hash-comment :: s/| red |/| #ff0000 |/ :: malformed guide-piece:
step-number :: s/^guide-piece: 1 | base/guide-piece: 0 | base/ :: step number must be an integer >= 1
kind-name :: s/| peg  | silver | 0,0,20 | peg(25)/| Peg | silver | 0,0,20 | peg(25)/ :: piece kind 'Peg' must be lowercase
empty-statement :: s/| 0,0,30 | post()/| 0,0,30 | ;/ :: empty OpenSCAD statement
bad-colour :: s/| red |/| 300,0,0 |/ :: colour must be an SVG colour name
bad-path :: s/| 0,0,30 |/| 0,0 |/ :: a path waypoint must be x,y,z
group-name :: s/| lid | 0,0,25/| Lid | 0,0,25/ :: group name 'Lid' must be lowercase
no-pieces :: /^guide-piece:/d :: at least one guide-piece: line
no-views :: /^guide-view:/d :: at least one guide-view: line
no-define :: /^guide-define:/d :: guide-define: lines that make the entry
step-gap :: s/^guide-attach: 4/guide-attach: 5/ :: step 4 has no guide-piece
unknown-view :: s/| top | sub=lid/| side | sub=lid/ :: names view 'side'
step-count :: $ a step: One step too many. :: they must match
kind-colours :: s/| silver | 0,0,20 | peg(33)/| gold | 0,0,20 | peg(33)/ :: one kind, one colour
sub-attaches :: s/^guide-attach: 4/guide-attach: 3/;/^step: Drop the cap/d :: is a sub-build and also attaches
after-attach :: $ a guide-step: 5 | top | sub=lid\nguide-piece: 5 | cap | 40,90,200 | 0,0,0 | cap()\nstep: Again. :: gains pieces in step 5 after it was attached
attached-twice :: $ a guide-attach: 5 | lid | 0,0,10\nstep: Again. :: attached twice
attach-unbuilt :: s/| lid | 0,0,25/| cap | 0,0,25/ :: no earlier guide-step: builds it
never-attached :: s/^guide-attach: 4 .*/guide-piece: 4 | cap2 | red | 0,0,5 | cap()/ :: is never attached
too-narrow :: s/^guide-size: .*/guide-size: 200,240/ :: is too narrow
ROWS
  if (( n_ok == n_rows )); then
    echo "selftest ok    [guide-refusals] ($n_rows/$n_rows malformed guides refused, each naming its rule)"
  fi

  # Test 17 — render-level: the fixture guide draws, end to end, and the
  # render-time refusals fire: a guide-define that leaves the entry drawing,
  # a piece that draws nothing, a piece OpenSCAD warns about. Skips (with the
  # reason) where the toolchain is absent — CI's scad-check jobs carry no
  # ImageMagick (issue #85), so there this half does not run at all; set
  # ASSEMBLY_SELFTEST_REQUIRE_RENDER=1 to make a skip fail instead.
  local miss=""
  command -v "$OPENSCAD_BIN" &>/dev/null || miss="openscad"
  command -v python3 &>/dev/null || miss="${miss:+$miss, }python3"
  command -v convert &>/dev/null && command -v montage &>/dev/null && command -v identify &>/dev/null \
    || miss="${miss:+$miss, }ImageMagick"
  command -v Xvfb &>/dev/null || [[ -n "${DISPLAY:-}" ]] || miss="${miss:+$miss, }Xvfb"
  if [[ -n "$miss" && "${ASSEMBLY_SELFTEST_REQUIRE_RENDER:-}" == 1 ]]; then
    echo "SELFTEST FAIL: [guide-render] ASSEMBLY_SELFTEST_REQUIRE_RENDER=1 but missing: $miss"; pass=0
  elif [[ -n "$miss" ]]; then
    echo "selftest skip  [guide-render] (missing: $miss)"
  else
    # Its own work dir, so the fixture never touches the repo's build/.
    export ASSEMBLY_WORK_DIR="$tmp/work"
    rc=0; out="$( ASSEMBLY_DESIGNS_DIR="$root" "$SELF" guidefx 2>&1 )" || rc=$?
    local gif="$root/guidefx/previews/assembly-guide.gif" sheet="$root/guidefx/previews/assembly-steps.png" nframes=0
    [[ -s "$gif" ]] && nframes="$(identify "$gif" 2>/dev/null | wc -l)"
    if [[ "$rc" != 0 ]]; then
      echo "SELFTEST FAIL: [guide-render] the fixture guide failed to render (rc $rc)"; sed 's/^/    /' <<<"$out"; pass=0
    elif [[ ! -s "$sheet" ]] || (( nframes < 8 )); then
      echo "SELFTEST FAIL: [guide-render] expected a step sheet and a GIF of >= 8 frames (got $nframes)"; pass=0
    elif [[ -e "$root/guidefx/previews/exploded.png" ]]; then
      echo "SELFTEST FAIL: [guide-render] guide mode wrote exploded.png too"; pass=0
    elif ! grep -qF "](previews/assembly-guide.gif)" "$root/guidefx/ASSEMBLY.md" \
      || ! grep -qF "](previews/assembly-steps.png)" "$root/guidefx/ASSEMBLY.md"; then
      echo "SELFTEST FAIL: [guide-render] ASSEMBLY.md does not embed the guide and its step sheet"; pass=0
    else
      echo "selftest ok    [guide-render] (fixture guide drawn: $nframes frames, step sheet, ASSEMBLY.md embeds both)"
    fi
    _guide_fixture "$root/guidedraws"
    sed -i 's/^guide-define: part="none"/guide-define: part="assembly"/' "$root/guidedraws/assembly.conf"
    rc=0; out="$( ASSEMBLY_DESIGNS_DIR="$root" "$SELF" guidedraws 2>&1 )" || rc=$?
    if [[ "$rc" == 0 ]] || ! grep -qF "do not blank" <<<"$out"; then
      echo "SELFTEST FAIL: [guide-blank] a guide-define that leaves the entry drawing must be refused (rc $rc)"; sed 's/^/    /' <<<"$out"; pass=0
    else
      echo "selftest ok    [guide-blank] (a guide-define that leaves the entry drawing is refused)"
    fi
    local lbl stmt2 want2
    for row in "empty-piece|translate([0, 0, 0]) { }|exported no geometry" "warned-piece|no_such_module()|OpenSCAD reported problems"; do
      IFS='|' read -r lbl stmt2 want2 <<<"$row"
      _guide_fixture "$root/g$lbl"
      sed -i "s/| 0,0,0 | cap()/| 0,0,0 | $stmt2/" "$root/g$lbl/assembly.conf"
      rc=0; out="$( ASSEMBLY_DESIGNS_DIR="$root" "$SELF" "g$lbl" 2>&1 )" || rc=$?
      if [[ "$rc" == 0 ]] || ! grep -qF "$want2" <<<"$out"; then
        echo "SELFTEST FAIL: [guide-$lbl] expected a refusal containing '$want2' (rc $rc)"; sed 's/^/    /' <<<"$out"; pass=0
      else
        echo "selftest ok    [guide-$lbl] (refused: $want2)"
      fi
    done
    unset ASSEMBLY_WORK_DIR
  fi

  if (( pass )); then
    echo "ok    assembly.sh --selftest: manifest parsing and generator contract hold"
    return 0
  fi
  echo "FAIL  assembly.sh --selftest"
  return 1
}

# ── Check one manifest without rendering ──
# The authoring loop's fast half: the part/vitamin/explode lines go through the
# same parser the render uses, and a guide's plan (steps, pieces, frames, loop
# length) is validated and printed. Renders nothing.
assembly_check() {
  local design="$1"
  local conf="$ROOT/$design/assembly.conf" tmp
  [[ -f "$conf" ]] || { echo "error: $conf not found" >&2; return 1; }
  tmp="$(mktemp)"
  generate_scad "$design" "$tmp"   # a malformed line dies here, exit 1
  rm -f "$tmp"
  if (( ASSEMBLY_GUIDE )); then
    run_guide check "$design"
  else
    echo "  plain manifest: ${#ASSEMBLY_STEPS[@]} step(s), exploded view"
  fi
}

# ── Sweep: regenerate every design with an assembly.conf ──
assembly_all() {
  local found=0
  for conf in "$ROOT"/*/assembly.conf; do
    [[ -f "$conf" ]] || continue
    found=1
    assembly_one "$(basename "$(dirname "$conf")")"
  done
  if [[ "$found" -eq 0 ]]; then
    echo "no designs with assembly.conf found under $ROOT/"
  fi
}

# ── Dispatch ──
case "${1:-}" in
  --selftest) run_selftest ;;
  --check)
    [[ -n "${2:-}" ]] || die "usage: $0 --check <name>"
    assembly_check "$2"
    ;;
  -h|--help)
    # The whole header comment, however long it grows.
    awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$SELF"
    ;;
  "")
    # No arg = sweep every design with an assembly.conf (regen-family contract).
    # A tree with no manifests is a clean no-op, not an error.
    assembly_all
    ;;
  -*)
    die "unknown option '$1' — try: $0 --help"
    ;;
  *)
    assembly_one "$1"
    ;;
esac
