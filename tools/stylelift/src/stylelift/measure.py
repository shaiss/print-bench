"""Geometric measurement of a mesh's *style*: how the form is shaped.

The whole tool rests on one identity. Tessellate a cylinder of radius r as an
inscribed prism and every fold between neighbouring strips turns by the same
angle theta, while each strip is a chord of width w = 2 r sin(theta/2). Read
backwards, a fold with turn theta between two strips of width w sits on a
surface of local radius

    r = w / (2 sin(theta / 2))

That estimate is *exact* for an inscribed tessellation, and — the useful part —
independent of how finely the curve was tessellated: a cylinder exported at
$fn=24 and the same cylinder at $fn=64 both measure r to the last decimal. It
is also invariant under rotation and covariant under scale, so a downloaded STL
in an arbitrary pose measures the same as one resting on the bed.

Everything here is deterministic: no sampling without a fixed seed, no AI, no
network.
"""

from __future__ import annotations

from dataclasses import dataclass, asdict
from pathlib import Path

import numpy as np
import trimesh
from shapely.ops import unary_union


@dataclass
class Config:
    """Thresholds separating tessellation noise from deliberate shaping."""

    # A fold below this is the mesher's rounding error, not a design edge.
    flat_deg: float = 0.5
    # A single fold turning more than this reads as a hard edge, not a curve.
    soft_max_deg: float = 40.0
    # Beyond this no band interpretation is attempted at all.
    band_max_deg: float = 75.0
    # A chamfer's bounding folds turn at least this much.
    chamfer_min_deg: float = 15.0
    # ...and cuts back at least this far. Shallower than an extrusion width
    # nobody designed it and nobody could print it: on an organic mesh those
    # slivers are where the tessellation crosses a curvature change.
    min_chamfer_mm: float = 0.3
    # A curve wider than the part is not an edge treatment (it gets filed as
    # form); wider than this multiple of the part it is not a curve at all,
    # just a nominally flat surface tessellated with sub-degree folds.
    noise_radius_multiple: float = 5.0
    # Two strips of a common curved band have comparable width; a curve meeting
    # a large flat face does not. Guards the radius estimate at tangent joins.
    width_ratio: float = 3.0
    # How much narrower than its neighbours a band must be to read as a chamfer
    # rather than one facet of a coarsely drawn curve. Deliberately separate
    # from width_ratio above: that one guards an arithmetic estimate, this one
    # answers a question about design intent.
    chamfer_width_ratio: float = 1.6
    # A band whose two ends differ in width by more than this is tapered: a
    # cone's strip, not a cylinder's, and the radius identity does not apply.
    taper_tol: float = 1.15
    # A fold turning less than this fraction of what the folds around it turn
    # is where an arc runs tangent into a flat face, not part of the arc.
    turn_consistency: float = 0.7
    # Radius modes: half-width of the refinement window, and the share of
    # folded length below which a mode is noise rather than vocabulary.
    mode_tol: float = 0.12
    mode_min_share: float = 0.05
    # A curved band whose folds sum to this much has closed on itself.
    closed_turn_deg: float = 350.0
    thickness_samples: int = 2000
    symmetry_samples: int = 1500
    # Faces within this of the build direction count as vertical walls.
    vertical_tol_deg: float = 5.0
    # A downward surface shallower than this (measured from horizontal) will
    # not print without support. 45 deg is the FDM convention.
    overhang_limit_deg: float = 45.0
    # A face this close to the lowest point counts as sitting on the bed.
    bed_tol_mm: float = 0.01
    # --- the faceted, cut-through look -------------------------------------
    # What separates a design facet from the mesh's own tessellation is the
    # curve resolution the mesh itself declares: a fold turning no more than
    # one segment of the finest curve the part draws is that curve's
    # tessellation, whatever its absolute angle. When a part draws no curve at
    # all there is nothing to normalise against, so the smooth-curve
    # convention stands in (a curve a design means to be smooth is drawn at
    # $fn >= 48, i.e. folds of 7.5 degrees or less).
    fn_curve_fallback: int = 48
    # Absorbs the spread in a measured segment count (the mode's median turn
    # wobbles by about a segment) without letting a genuinely steeper fold
    # through.
    tessellation_slack: float = 1.1
    # Edges of the sharpness histogram, in degrees of fold turn. A readable
    # ladder rather than even bins: the interesting action is between "finest
    # drawn curve" (~5 deg at $fn=64) and "corner" (90).
    histogram_bins_deg: tuple = (0.5, 2, 5, 10, 20, 35, 55, 90, 180)
    # --- openness (projected void fraction) ---------------------------------
    # Directions sampled on the sphere, and parallel lines sampled per
    # direction, for the pose-stable void integral. Deterministic: a Fibonacci
    # lattice for the directions, a golden-spiral disc for the offsets, no
    # randomness anywhere.
    void_dirs: int = 48
    void_rays_per_dir: int = 32
    # The glyph aperture gets a second, finer fan seeded by the coarse one:
    # target fine spacing as a share of the circumradius, capped per view so
    # an airy part — open from every direction — cannot make the pass explode.
    glyph_spacing_frac: float = 0.02
    glyph_rays_max: int = 1024


def load_mesh(path: str | Path) -> trimesh.Trimesh:
    """Load a mesh and merge duplicate vertices so folds are measurable.

    STL stores every triangle with its own copy of each vertex; without the
    merge there is no face adjacency at all and every edge looks like a
    boundary.
    """
    loaded = trimesh.load(str(path), force="mesh", process=False)
    if not isinstance(loaded, trimesh.Trimesh):
        raise ValueError(f"{path}: no triangle mesh found in file")
    loaded.merge_vertices()
    return loaded


def _facet_groups(mesh: trimesh.Trimesh):
    """Coplanar face groups, plus the group index of every face (-1 = alone)."""
    groups = [np.asarray(g) for g in mesh.facets]
    index = -np.ones(len(mesh.faces), dtype=np.int64)
    for i, g in enumerate(groups):
        index[g] = i
    return groups, index


def _strip_widths(mesh: trimesh.Trimesh, groups, index):
    """Per adjacency, how wide each side's facet is *across* the shared fold.

    Measured perpendicular to the fold and inside the facet's own plane, which
    is what the radius identity wants: for a tapering band (a cone, a sphere's
    polar cap) the across-fold extent is still the chord that turned, where a
    bounding-box or minor-extent measure would pick up the band's length
    instead. Returns (widths[n, 2], facet_key[n, 2]) — the key identifies the
    facet on each side so callers can group folds by the facet they bound.
    """
    pairs = mesh.face_adjacency
    edges = mesh.face_adjacency_edges
    verts = mesh.vertices
    widths = np.zeros((len(pairs), 2))
    taper = np.ones((len(pairs), 2))
    keys = np.zeros((len(pairs), 2), dtype=np.int64)
    cache: dict[int, np.ndarray] = {}

    def facet_vertices(face: int) -> tuple[np.ndarray, int]:
        g = int(index[face])
        # faces in no coplanar group get a private key that cannot collide
        # with a group index
        key = g if g >= 0 else -1 - int(face)
        if key not in cache:
            faces = groups[g] if g >= 0 else np.array([face])
            cache[key] = verts[np.unique(mesh.faces[faces].ravel())]
        return cache[key], key

    for k in range(len(pairs)):
        edge = verts[edges[k, 1]] - verts[edges[k, 0]]
        length = np.linalg.norm(edge)
        if length == 0:
            continue
        edge = edge / length
        for side in (0, 1):
            face = int(pairs[k, side])
            v, key = facet_vertices(face)
            keys[k, side] = key
            across = np.cross(mesh.face_normals[face], edge)
            n = np.linalg.norm(across)
            if n == 0:
                continue
            span = v @ (across / n)
            widths[k, side] = float(np.ptp(span))
            # Is the band parallel-sided, or does it converge? A cylinder's
            # strip is a rectangle; a cone's is a trapezoid. The radius
            # identity assumes the first, so measure the across-fold width at
            # both ends of the shared edge and let the caller drop the folds
            # where the two disagree — otherwise a plain tapered boss reports
            # a "corner radius" nothing in the model has.
            along = v @ edge
            # Is the band parallel-sided, or does it converge? A cylinder's
            # strip is a rectangle, a cone's a trapezoid, and the identity
            # above assumes the first. Which way the trapezoid narrows depends
            # on how the cone was tessellated: with the folds running up the
            # generators the chords shrink along the band, with the folds
            # running around the rim the band's length shrinks across it.
            # Measure both and keep the stronger — checking only one axis finds
            # cones in one tessellation and misses them in the other.
            if len(v) >= 4:
                for axis, other in ((along, span), (span, along)):
                    if float(np.ptp(axis)) <= 0:
                        continue
                    middle = float(np.median(axis))
                    near, far = axis <= middle, axis > middle
                    if near.sum() < 2 or far.sum() < 2:
                        continue
                    a, b = float(np.ptp(other[near])), float(np.ptp(other[far]))
                    if min(a, b) > 1e-9:
                        taper[k, side] = max(taper[k, side],
                                             max(a, b) / min(a, b))
    return widths, taper, keys


def radius_modes(radii: np.ndarray, weights: np.ndarray, cfg: Config) -> list[dict]:
    """The radii a shape actually reuses, as length-weighted modes.

    A design language is a *small* set of reused radii, so the useful statistic
    is the mode, not the mean or median: on a part whose edges are all r=3 but
    whose corners are spherical, the sphere's polar tessellation smears the
    median while the r=3 mode still carries the overwhelming majority of folded
    length. Peaks are found in a log-spaced histogram (radii span decades) and
    then refined off the histogram grid by the weighted median of the folds
    inside the peak, so the reported value does not inherit the bin width.
    """
    ok = np.isfinite(radii) & (radii > 0)
    radii, weights = radii[ok], weights[ok]
    if not len(radii) or weights.sum() <= 0:
        return []
    total = float(weights.sum())
    lo, hi = float(radii.min()) * 0.98, float(radii.max()) * 1.02
    if not np.isfinite(lo) or lo <= 0 or hi <= lo:
        return [{"r_mm": round(float(np.median(radii)), 4), "share": 1.0,
                 "length_mm": round(total, 3)}]
    counts, edges = np.histogram(radii, bins=np.geomspace(lo, hi, 64),
                                 weights=weights)
    modes: list[dict] = []
    claimed = np.zeros(len(radii), dtype=bool)
    for i in np.argsort(counts)[::-1]:
        if counts[i] <= 0:
            break
        centre = float(np.sqrt(edges[i] * edges[i + 1]))
        window = ((~claimed) & (radii > centre * (1 - cfg.mode_tol))
                  & (radii < centre * (1 + cfg.mode_tol)))
        if not window.any():
            continue
        claimed |= window
        w, r = weights[window], radii[window]
        order = np.argsort(r)
        cumulative = np.cumsum(w[order])
        value = float(r[order][np.searchsorted(cumulative, cumulative[-1] / 2)])
        share = float(w.sum() / total)
        if share >= cfg.mode_min_share:
            modes.append({"r_mm": round(value, 4), "share": round(share, 4),
                          "length_mm": round(float(w.sum()), 3)})
    return sorted(modes, key=lambda m: -m["share"])


def _edge_treatment(mesh: trimesh.Trimesh, cfg: Config) -> dict:
    """Fold-by-fold analysis: what the shape does at every change of direction."""
    angles = np.asarray(mesh.face_adjacency_angles, dtype=float)
    pairs = mesh.face_adjacency
    edges = mesh.face_adjacency_edges
    convex = np.asarray(mesh.face_adjacency_convex, dtype=bool)
    verts = mesh.vertices
    if not len(angles):
        return {"folds": 0}
    lengths = np.linalg.norm(verts[edges[:, 0]] - verts[edges[:, 1]], axis=1)

    groups, index = _facet_groups(mesh)
    widths, taper, keys = _strip_widths(mesh, groups, index)

    flat = angles < np.radians(cfg.flat_deg)
    soft = (~flat) & (angles <= np.radians(cfg.soft_max_deg))
    hard = (~flat) & (angles > np.radians(cfg.soft_max_deg))
    soft_len, hard_len = float(lengths[soft].sum()), float(lengths[hard].sum())
    shaped = soft_len + hard_len

    # --- pass 1: chamfer bands -------------------------------------------
    # A chamfer is a single flat band that bridges two faces across a decisive
    # fold. What separates it from one strip of a coarsely tessellated curve is
    # *topology, not size*: a chamfer stands alone between two ordinary faces,
    # while a curve's strip continues into another strip just like it.
    #
    # Deciding this by comparing the band's width against its neighbour's is
    # what an earlier version did, and it broke on exactly the parts this tool
    # exists to measure: put the same 0.6 mm chamfer on a 3 mm plate instead of
    # an 8 mm one and the neighbouring wall becomes short enough to look
    # "comparable", after which the chamfer is read as a curve and the part
    # reports a corner radius it does not have.
    band = (~flat) & (angles <= np.radians(cfg.band_max_deg))
    candidate = band & (angles > np.radians(cfg.chamfer_min_deg))

    # Both sides of every decisive fold, so each facet's own width and its
    # neighbours' are known together.
    by_facet: dict[int, dict[int, list]] = {}
    for k in np.where(candidate)[0]:
        for side in (0, 1):
            facet, other = int(keys[k, side]), int(keys[k, 1 - side])
            by_facet.setdefault(facet, {}).setdefault(other, []).append(
                (float(angles[k]), float(widths[k, side]),
                 float(widths[k, 1 - side]), float(lengths[k]), bool(convex[k])))

    chamfer_facets: set[int] = set()
    bands: list[dict] = []
    for facet, sides in by_facet.items():
        if len(sides) < 2:
            continue
        # The band's two long sides are the folds carrying the most edge
        # length. A chamfer running along a box edge also meets the little
        # mitre pieces at each end, so demanding exactly two neighbours would
        # miss every chamfer on a part with square corners.
        principal = sorted(sides.values(),
                           key=lambda entries: -sum(e[3] for e in entries))[:2]
        turn = 0.0
        length_total = 0.0
        widths_seen = []
        neighbour_widths = []
        convexity = []
        for entries in principal:
            w = np.array([e[3] for e in entries])
            a = np.degrees([e[0] for e in entries])
            turn += float(np.average(a, weights=w) if w.sum() else a.mean())
            length_total += float(w.sum())
            widths_seen += [e[1] for e in entries]
            neighbour_widths.append(float(np.median([e[2] for e in entries])))
            convexity += [e[4] for e in entries]
        width = float(np.median(widths_seen))
        # A chamfer is *narrow between wide*. An octagonal prism and a cylinder
        # drawn at $fn=8 have identical topology — both are eight faces meeting
        # at eight 45-degree folds — and the only thing that says "these four
        # are chamfers on a box" rather than "this is a coarse circle" is that
        # they are much narrower than what they sit between. Compared against
        # the *narrower* neighbour, so a chamfer next to a short wall still
        # reads as a chamfer.
        if width <= 0 or min(neighbour_widths) < cfg.chamfer_width_ratio * width:
            continue
        # A symmetric chamfer cutting a corner of total turn T with equal legs
        # c presents a face of width w = 2 c cos(T/2).
        half = np.radians(min(turn, 179.0)) / 2
        leg = width / (2 * np.cos(half)) if np.cos(half) > 1e-6 else width
        if leg < cfg.min_chamfer_mm:
            continue
        chamfer_facets.add(facet)
        bands.append({"leg_mm": round(leg, 4), "width_mm": round(width, 4),
                      "turn_deg": round(turn, 2),
                      "length_mm": round(length_total, 3),
                      "convex": bool(np.mean(convexity) >= 0.5)})

    # --- pass 2: rounding vocabulary --------------------------------------
    # Any fold touching a chamfer band is chamfer geometry and has already been
    # accounted as such: its own bounding folds, and — where a chamfer is swept
    # around a corner or a bore, making it a cone or a torus slice — the folds
    # within it. Letting either kind through would invent a radius the designer
    # never chose.
    on_chamfer = np.array([
        (int(keys[k, 0]) in chamfer_facets) or (int(keys[k, 1]) in chamfer_facets)
        for k in range(len(angles))]) if chamfer_facets else np.zeros(len(angles), bool)

    # `comparable` still guards the radius estimate itself: where a curve meets
    # a large flat face the fold is half-sized, which would report twice the
    # true radius. That is a different job from telling a chamfer from a curve,
    # which pass 1 now decides on topology.
    wmin = np.minimum(widths[:, 0], widths[:, 1])
    wmax = np.maximum(widths[:, 0], widths[:, 1])
    comparable = (wmin > 0) & (wmax <= cfg.width_ratio * wmin)

    # Both sides converging means the surface is a cone, not a cylinder, and it
    # has no single radius to report. Without this a plain tapered boss claims
    # a corner radius — and one measured off the taper angle, so it belongs to
    # no feature of the part at all.
    # Both guards below read the shape of a *strip*, so they only apply where
    # the mesh actually has strips: a facet key of -1 is a lone triangle, whose
    # width necessarily narrows to a point and whose fold angles carry no strip
    # ordering. On triangle soup they would filter folds arbitrarily and shift
    # the very radii the tessellation note already warns are approximate.
    strip_fold = (keys[:, 0] >= 0) & (keys[:, 1] >= 0)
    # Either side converging is enough: a fold between a flat plate and the
    # side of a tapered boss is not a cylinder fold on anybody's reading, and
    # letting it through is what made a bar with one plain draft-angled boss
    # report a corner radius.
    conical = strip_fold & (np.maximum(taper[:, 0], taper[:, 1]) > cfg.taper_tol)

    # A tessellated arc turns by the same angle at every interior fold, and by
    # half that where it runs tangent into the flat face it joins. On a coarse
    # curve those tangent folds pass the width test — the strips are wide
    # enough to look comparable — and each one contributes a radius twice the
    # true one. Compare every fold against the folds around it: a fold turning
    # much less than its own neighbours is a joint, not part of the arc.
    turn_ref = np.zeros(len(angles))
    facet_turn: dict[int, list] = {}
    for k in np.where(band)[0]:
        for side in (0, 1):
            facet_turn.setdefault(int(keys[k, side]), []).append(float(angles[k]))
    medians = {f: float(np.median(v)) for f, v in facet_turn.items()}
    for k in np.where(band)[0]:
        turn_ref[k] = max(medians.get(int(keys[k, 0]), 0.0),
                          medians.get(int(keys[k, 1]), 0.0))
    consistent = (~strip_fold) | (angles >= cfg.turn_consistency * turn_ref)

    usable = band & comparable & consistent & (~conical) & (~on_chamfer)
    radii = np.full(len(angles), np.nan)
    with np.errstate(divide="ignore", invalid="ignore"):
        radii[usable] = ((widths[usable, 0] + widths[usable, 1]) / 2
                         / (2 * np.sin(angles[usable] / 2)))

    def modes_for(selection: np.ndarray, sweeps=None) -> list[dict]:
        out = radius_modes(radii[selection], lengths[selection], cfg)
        for mode in out:
            window = (selection & np.isfinite(radii)
                      & (radii > mode["r_mm"] * (1 - cfg.mode_tol))
                      & (radii < mode["r_mm"] * (1 + cfg.mode_tol)))
            if not window.any():
                continue
            turn = float(np.median(np.degrees(angles[window])))
            mode["implied_fn"] = round(360.0 / turn, 1) if turn > 0 else None
            if sweeps is not None:
                # How far the band this mode lives on actually goes around:
                # ~90 degrees is an edge being broken, 180+ is the body of the
                # part curving. The number a reader needs to tell a 15 mm
                # fillet from a 15 mm barrel.
                arcs = sweeps[window]
                arcs = arcs[arcs > 0]
                if len(arcs):
                    mode["sweep_deg"] = round(float(np.median(arcs)), 1)
        return out

    def rounding_modes(selection: np.ndarray) -> list[dict]:
        # A 1° "sweep" is a tessellated cone/dome fragment, not a corner.
        # Left in the rounding vocabulary it becomes a fake 8–13 mm fillet
        # (implied $fn hundreds) and drowns the family's real 4 mm edges.
        kept = []
        for mode in modes_for(selection, sweeps):
            sw = mode.get("sweep_deg")
            if sw is not None and sw < 20.0:
                continue
            kept.append(mode)
        return kept

    # --- pass 3: edge rounding vs form curvature --------------------------
    # A 15 mm radius can be a generous fillet or it can be the barrel of a
    # capsule, and a style spec that confuses the two hands the next design a
    # 15 mm "corner radius". Curvature counts as FORM when the surface closes
    # on itself (a full barrel or bore) or when its radius is a sizeable
    # fraction of the part — at which point the curve is the shape, not a
    # treatment applied to its edges.
    regions, closed = _regions(mesh, usable, angles, lengths, radii, convex, cfg)
    # Measured against the part's LONGEST dimension, so that rounding the
    # corners of a thin plate stays edge treatment: against the shortest
    # dimension a 3 mm radius on a 4 mm plate would score 0.75 and be
    # misfiled as form, taking the plate's real corner radius with it.
    longest = float(np.max(mesh.extents)) if len(mesh.vertices) else 0.0
    form = np.zeros(len(angles), dtype=bool)
    if longest > 0:
        with np.errstate(invalid="ignore"):
            scale = np.nan_to_num(radii) / longest
            # Bigger than the whole part: cannot be an edge treatment. Far
            # bigger: not a curve at all, just a flat face whose triangles
            # disagree by a fraction of a degree — drop it before it becomes
            # 80% of a "rounding vocabulary".
            form = usable & (scale >= 0.35)
            usable &= scale <= cfg.noise_radius_multiple
            form &= usable
    sweeps = np.zeros(len(angles))
    pairs = mesh.face_adjacency
    for root, folds in regions.items():
        idx = np.array(folds)
        # Only a band that stops somewhere has an arc worth quoting. A region
        # that keeps turning is a continuous surface network (every edge of a
        # fully-rounded box joins its neighbours), and reporting "sweeps 51953
        # degrees" would be noise dressed as a measurement.
        turn = float(np.degrees(angles[idx]).sum())
        sweeps[idx] = turn if turn <= 400.0 else 0.0
        if closed.get(root):
            form[idx] = True
            continue
        # A finite arc (a 90° fillet, a 180° slot end) is edge treatment —
        # its own AABB is ~2r, so the 0.35 bar would call every fillet form.
        # Apply the local bar only to a same-radius surface that *keeps
        # turning* (turn > 400): a sphere, or a 12-edge rounded box. The
        # box's region spans the part and still scores small; the sphere's
        # region is the ball and scores ~0.5 even when welded to a stem.
        if turn <= 400.0:
            continue
        # A sphere (or other same-radius body) fused onto a larger assembly
        # fails the whole-mesh 0.35 bar: r=10 on a 46 mm head is 0.22, so the
        # ball — pure form curvature — lands in the corner-radius token. Judge
        # that bar against the REGION's own extent, which is the ball, not the
        # wings. A 4 mm family fillet whose region spans the part still scores
        # small and stays edge treatment (the thin-plate longest-not-shortest
        # reason above is unchanged).
        faces = np.unique(pairs[idx].ravel())
        verts = mesh.vertices[mesh.faces[faces].ravel()]
        if len(verts) < 2:
            continue
        local = float(np.ptp(verts, axis=0).max())
        if local <= 0:
            continue
        r_med = _weighted_median(radii[idx], lengths[idx])
        if r_med / local >= 0.35:
            form[idx] = True

    outer = rounding_modes(usable & convex & ~form)
    inner = rounding_modes(usable & ~convex & ~form)
    form_outer = modes_for(usable & convex & form, sweeps)
    form_inner = modes_for(usable & ~convex & form, sweeps)

    # The three grammar buckets must PARTITION the shaped folds, not overlap.
    # Summing "hard length" and "chamfer length" double-counted every chamfer's
    # own bounding folds — they turn 45 degrees, so they are hard edges *and*
    # chamfer edges — inflating the denominator and quietly shrinking every
    # share below what it should be.
    chamfer_mask = (~flat) & on_chamfer
    round_mask = usable & (~chamfer_mask)
    sharp_mask = (~flat) & (~chamfer_mask) & (~round_mask)
    chamfer_len = float(lengths[chamfer_mask].sum())
    round_len = float(lengths[round_mask].sum())
    sharp_len = float(lengths[sharp_mask].sum())
    grammar_total = chamfer_len + round_len + sharp_len

    # How the curved surfaces are tessellated, because it bounds how far the
    # radii can be trusted. CAD and OpenSCAD emit quad strips (two coplanar
    # triangles per strip) and the radius identity is then exact — measured
    # error under half a percent. A mesh of free-standing triangles (sculpted,
    # or remeshed in Blender) has no strips: consecutive folds turn about
    # non-parallel axes, and the same estimator reads high by a factor of
    # about 1.38 on an equilateral triangulation. That is reported, not
    # silently corrected: the factor is only stable at the isotropic extreme,
    # and a confident wrong number is worse than a flagged approximate one.
    stripped = 0.0
    if band.any():
        # Judged over the *curved* folds and requiring strips on both sides:
        # this is a statement about how the curved surfaces are tessellated,
        # and a part whose flat faces are quads but whose cone is triangle soup
        # should not be able to claim otherwise.
        paired = np.array([(keys[k, 0] >= 0) and (keys[k, 1] >= 0)
                           for k in np.where(band)[0]])
        stripped = float(lengths[band][paired].sum() / lengths[band].sum())
    tessellation = ("strip" if stripped > 0.6
                    else "triangulated" if stripped < 0.15 else "mixed")
    return {
        "folds": int(len(angles)),
        "soft_length_mm": round(soft_len, 3),
        "hard_length_mm": round(hard_len, 3),
        "softness": round(soft_len / shaped, 4) if shaped > 0 else 0.0,
        "tessellation": tessellation,
        "strip_share": round(stripped, 4),
        "rounding": {
            "convex": outer,
            "concave": inner,
            "dominant_r_mm": outer[0]["r_mm"] if outer else None,
            "dominant_share": outer[0]["share"] if outer else 0.0,
            "implied_fn": outer[0].get("implied_fn") if outer else None,
        },
        # Curvature that *is* the shape rather than a treatment of its edges:
        # barrels, domes, bores. Reported so a style can say "bodies are
        # cylindrical", but deliberately kept out of the corner-radius token.
        "form": {
            "convex": form_outer,
            "concave": form_inner,
            "dominant_r_mm": form_outer[0]["r_mm"] if form_outer else None,
        },
        "chamfers": {
            "bands": sorted(bands, key=lambda b: -b["length_mm"])[:8],
            "count": len(bands),
            "length_mm": round(chamfer_len, 3),
            "dominant_leg_mm": (
                round(float(np.median([b["leg_mm"] for b in bands])), 4)
                if bands else None),
        },
        "grammar": {
            "rounded_share": round(round_len / grammar_total, 4) if grammar_total else 0.0,
            "chamfered_share": round(chamfer_len / grammar_total, 4) if grammar_total else 0.0,
            "sharp_share": round(sharp_len / grammar_total, 4) if grammar_total else 0.0,
        },
        # handed to the feature pass so the regions are grown only once
        "_internal": {"radii": radii, "usable": usable, "lengths": lengths,
                      "angles": angles, "convex": convex,
                      "regions": regions, "closed": closed},
    }


def _regions(mesh: trimesh.Trimesh, usable: np.ndarray, angles: np.ndarray,
             lengths: np.ndarray, radii: np.ndarray, convex: np.ndarray,
             cfg: Config) -> tuple[dict, dict]:
    """Group folds into continuous curved surfaces, and say which ones close.

    Union-find over the folds that carry a usable radius. Two folds join only
    when they share a face *and* their radii agree: a Ø20 sphere meeting a
    threaded boss is two surfaces, not one region whose turn blows past a
    full circle and dumps the ball into the corner-radius token. A region is
    *closed* when its folds sum to one full turn and its radius holds steady
    across them: that is a barrel or a bore. Summing past a full turn means
    several features grew together — the unbroken shell of a box rounded on
    all twelve edges, say — which is not one cylinder and must not be
    reported as one.
    """
    pairs = mesh.face_adjacency
    n = len(angles)
    parent = np.arange(n)

    def find(a: int) -> int:
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return int(a)

    def union(a: int, b: int) -> None:
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[rb] = ra

    # Coplanar faces first: a tessellated strip is two triangles sharing a
    # diagonal. Adjacent longitude folds of a cylinder sit on those two
    # triangles, so without collapsing the strip they never share a face and
    # the barrel fragments into ~5° pieces (and a 6 mm plate fillet, judged
    # against each fragment's tiny AABB, looks like form).
    facet_of = np.arange(len(mesh.faces))
    for group in mesh.facets:
        group = np.asarray(group)
        root_f = int(group[0])
        for face in group[1:]:
            facet_of[int(face)] = root_f

    # Folds that share a facet and a radius are one surface. Connecting any
    # two usable folds that merely touch (the old face-union) glued a sphere
    # to its boss/thread and the combined turn exceeded the closed-form cap.
    face_folds: dict[int, list[int]] = {}
    for k in np.where(usable)[0]:
        k = int(k)
        face_folds.setdefault(int(facet_of[pairs[k, 0]]), []).append(k)
        face_folds.setdefault(int(facet_of[pairs[k, 1]]), []).append(k)
    rel_tol = 0.15          # same wander bound the closed-cylinder test uses
    for folds_on_face in face_folds.values():
        for i, a in enumerate(folds_on_face):
            ra = float(radii[a])
            if ra <= 0:
                continue
            for b in folds_on_face[i + 1:]:
                rb = float(radii[b])
                if rb <= 0:
                    continue
                if abs(ra - rb) / max(ra, rb) <= rel_tol:
                    union(a, b)
    members: dict[int, list[int]] = {}
    for k in np.where(usable)[0]:
        k = int(k)
        members.setdefault(find(k), []).append(k)

    closed: dict[int, bool] = {}
    for root, folds in members.items():
        idx = np.array(folds)
        turn = float(np.degrees(angles[idx]).sum())
        if not cfg.closed_turn_deg <= turn <= 400.0:
            continue
        sign = float(convex[idx].mean())
        if 0.15 < sign < 0.85:          # mixed curvature: not one clean barrel
            continue
        r = _weighted_median(radii[idx], lengths[idx])
        if r <= 0 or float(np.std(radii[idx]) / r) > 0.15:
            continue                    # radius wanders: not a cylinder
        closed[root] = True
    return members, closed


def _weighted_median(values: np.ndarray, weights: np.ndarray) -> float:
    """Median of `values` weighted by `weights` (edge length, everywhere here)."""
    order = np.argsort(values)
    cumulative = np.cumsum(weights[order])
    if not len(cumulative) or cumulative[-1] <= 0:
        return 0.0
    return float(values[order][np.searchsorted(cumulative, cumulative[-1] / 2)])


def _cylindrical_features(mesh: trimesh.Trimesh, internal: dict, cfg: Config) -> dict:
    """The holes, bosses and barrels: curved bands that close on themselves.

    Concave means a bore, convex a round pillar. Instances of the same size and
    axis are reported once with a count, because "four M3 clearance holes" is
    the fact worth carrying into a style, not four near-identical entries.
    """
    radii, angles = internal["radii"], internal["angles"]
    lengths, convex = internal["lengths"], internal["convex"]
    regions, closed = internal["regions"], internal["closed"]
    pairs = mesh.face_adjacency

    features = []
    for root in closed:
        idx = np.array(regions[root])
        r = _weighted_median(radii[idx], lengths[idx])
        normals = mesh.face_normals[np.unique(pairs[idx].ravel())]
        axis = np.abs(np.linalg.svd(normals, full_matrices=False)[2][-1])
        features.append({
            "d_mm": round(2 * r, 3),
            "kind": "boss" if float(convex[idx].mean()) >= 0.85 else "hole",
            "along": ("z" if axis[2] > 0.95
                      else ("xy" if axis[2] < 0.05 else "oblique")),
            "implied_fn": round(
                360.0 / float(np.median(np.degrees(angles[idx]))), 1),
        })

    grouped: dict[tuple, dict] = {}
    for f in features:
        key = (round(f["d_mm"], 2), f["kind"], f["along"])
        entry = grouped.setdefault(key, {"d_mm": key[0], "kind": key[1],
                                         "axis": key[2], "count": 0,
                                         "implied_fn": f["implied_fn"]})
        entry["count"] += 1
    cylinders = sorted(grouped.values(),
                       key=lambda c: (-c["count"], c["d_mm"]))[:12]
    # The fastener vocabulary as a plain number a rule can compare against:
    # "this family drills M3 clearance" is one of the most portable things a
    # style carries, and it survives into parts of any size.
    holes = [c for c in cylinders if c["kind"] == "hole"]
    return {"cylinders": cylinders,
            "count": len(features),
            "hole_count": sum(h["count"] for h in holes),
            "dominant_hole_d_mm": holes[0]["d_mm"] if holes else None}


def _massing(mesh: trimesh.Trimesh) -> dict:
    """Overall proportion and how much of the bounding box the form fills."""
    extents = np.asarray(mesh.extents, dtype=float)
    ordered = np.sort(extents)[::-1]
    bbox_volume = float(np.prod(extents)) if np.all(extents > 0) else 0.0
    volume = float(mesh.volume) if mesh.is_watertight else float("nan")
    try:
        hull_volume = float(mesh.convex_hull.volume)
    except Exception:                                  # degenerate hull
        hull_volume = float("nan")
    return {
        "extents_mm": [round(float(e), 3) for e in extents],
        "aspect": [round(float(o / ordered[0]), 4) for o in ordered]
        if ordered[0] > 0 else [0, 0, 0],
        "volume_mm3": round(volume, 3) if np.isfinite(volume) else None,
        "bbox_fill": round(volume / bbox_volume, 4)
        if bbox_volume > 0 and np.isfinite(volume) else None,
        "convexity": round(volume / hull_volume, 4)
        if np.isfinite(hull_volume) and hull_volume > 0 and np.isfinite(volume) else None,
        "surface_area_mm2": round(float(mesh.area), 3),
    }


def _orientation(mesh: trimesh.Trimesh, cfg: Config) -> dict:
    """Area shares by face direction, in the mesh's own frame (+Z assumed up).

    Style-bearing because design families differ in how they meet the build
    plate: a family of flat-topped boxes with vertical walls reads differently
    from one whose surfaces all slope. Meaningless if the file was exported in
    an arbitrary pose, hence `assumes_z_up` in the output.
    """
    areas = np.asarray(mesh.area_faces, dtype=float)
    total = float(areas.sum())
    if total <= 0:
        return {"assumes_z_up": True}
    nz = np.clip(np.asarray(mesh.face_normals)[:, 2], -1.0, 1.0)
    tilt = np.degrees(np.arccos(nz))                    # 0 = up, 180 = down
    vertical = np.abs(tilt - 90.0) <= cfg.vertical_tol_deg
    up = tilt <= cfg.vertical_tol_deg
    down = tilt >= 180.0 - cfg.vertical_tol_deg
    sloped = ~(vertical | up | down)
    slopes = []
    if sloped.any():
        # dominant slope angles, area-weighted. NOTE: measured from the build
        # direction (vertical), not from the bed — a 45 deg chamfer and a 45
        # deg roof both read 45, but a shallow 20 deg roof reads 70. Kept as-is
        # because the field is published; unsupported_share below is the one
        # that speaks in printing terms.
        angle = np.abs(90.0 - tilt[sloped])
        counts, edges = np.histogram(angle, bins=np.arange(0, 91, 2.5),
                                     weights=areas[sloped])
        for i in np.argsort(counts)[::-1][:3]:
            if counts[i] <= 0.02 * total:
                continue
            sel = sloped.copy()
            sel[sloped] = (angle >= edges[i]) & (angle < edges[i + 1])
            slopes.append({
                "angle_deg": round(float(np.average(np.abs(90.0 - tilt[sel]),
                                                    weights=areas[sel])), 2),
                "share": round(float(areas[sel].sum() / total), 4)})
    # Share of surface that would need support: facing downward and shallower
    # than the support-free limit. A scalar, unlike dominant_slopes, so a style
    # can hold a new part to it — "this family never places a face below 45
    # degrees" is a design rule, and dominant_slopes is a list a rule cannot
    # address. Pose-dependent like everything else here (see assumes_z_up):
    # it describes the part as exported, which for a printable part is the
    # orientation it prints in.
    # tilt is measured from +Z, so abs(90 - tilt) is the angle from VERTICAL;
    # the angle a printer cares about is from the bed, which is its complement.
    from_horizontal = 90.0 - np.abs(90.0 - tilt)
    unsupported = (tilt > 90.0) & (from_horizontal < cfg.overhang_limit_deg)
    # ...except the footprint. A face lying in the bed plane is carried by the
    # build plate, not by support material, and every part has one; counting it
    # would make this metric mostly "how wide is your base" and would punish a
    # flat part for being flat.
    if unsupported.any():
        z_min = float(mesh.bounds[0][2])
        face_z = np.asarray(mesh.triangles)[:, :, 2]
        on_bed = np.all(np.abs(face_z - z_min) <= cfg.bed_tol_mm, axis=1)
        unsupported &= ~on_bed
    return {
        "assumes_z_up": True,
        "up_share": round(float(areas[up].sum() / total), 4),
        "down_share": round(float(areas[down].sum() / total), 4),
        "vertical_share": round(float(areas[vertical].sum() / total), 4),
        "sloped_share": round(float(areas[sloped].sum() / total), 4),
        "unsupported_share": round(float(areas[unsupported].sum() / total), 4),
        "overhang_limit_deg": cfg.overhang_limit_deg,
        "dominant_slopes": slopes,
    }


def _walls_ordered(mesh: trimesh.Trimesh) -> trimesh.Trimesh:
    """Copy of `mesh` with faces in a geometric order.

    Centroid first (x, then y, then z), then each face's three vertices
    sorted lexicographically. Faces that share that key keep whichever
    order the sort produces; the key itself does not look at file order.
    """
    tri = np.asarray(mesh.triangles, dtype=np.float64)
    centroids = tri.mean(axis=1)
    # Sort the three vertices within each face so winding does not change
    # the key. A structured row sorts (x, y, z) lexicographically.
    packed = np.empty(tri.shape[:2], dtype=[("x", "f8"), ("y", "f8"), ("z", "f8")])
    packed["x"] = tri[:, :, 0]
    packed["y"] = tri[:, :, 1]
    packed["z"] = tri[:, :, 2]
    packed.sort(axis=1)
    verts = np.ascontiguousarray(packed).view(np.float64).reshape(len(tri), 9)
    # np.lexsort: the last key is the primary one.
    order = np.lexsort((
        verts[:, 8], verts[:, 7], verts[:, 6], verts[:, 5],
        verts[:, 4], verts[:, 3], verts[:, 2], verts[:, 1], verts[:, 0],
        centroids[:, 2], centroids[:, 1], centroids[:, 0],
    ))
    ordered = mesh.copy()
    ordered.faces = np.ascontiguousarray(ordered.faces[order])
    return ordered


def _walls(mesh: trimesh.Trimesh, cfg: Config) -> dict:
    """Material thickness by inward ray casting from area-weighted samples.

    printcheck asks whether a wall is too thin to print; this asks what
    thickness the family *chose*, which is a style token — a design language
    that always builds 2.4 mm walls looks different from one at 1.2 mm.
    """
    if not mesh.is_watertight or len(mesh.faces) == 0:
        return {"measured": False, "reason": "mesh is not watertight"}
    # STL write order is not geometry. Nightly 2026.12.x writes the same
    # triangles in a different order, and this sample walks face indices,
    # so the draw has to be order-invariant. Sort a copy by centroid, then
    # by sorted vertex coordinates, before the seeded choice.
    mesh = _walls_ordered(mesh)
    areas = np.asarray(mesh.area_faces, dtype=float)
    total = float(areas.sum())
    if total <= 0:
        return {"measured": False, "reason": "degenerate faces"}
    n = min(cfg.thickness_samples, int((areas > 0).sum()))
    rng = np.random.default_rng(0)                      # fixed: results repeat
    idx = rng.choice(len(mesh.faces), size=n, replace=False, p=areas / total)
    directions = -np.asarray(mesh.face_normals)[idx]
    origins = np.asarray(mesh.triangles_center)[idx] + directions * 1e-4
    hits, ray_idx, _ = mesh.ray.intersects_location(origins, directions,
                                                    multiple_hits=False)
    if not len(hits):
        return {"measured": False, "reason": "no interior ray hits"}
    thickness = np.linalg.norm(hits - origins[ray_idx], axis=1)
    counts, edges = np.histogram(thickness, bins=64)
    peak = int(np.argmax(counts))
    centre = float((edges[peak] + edges[peak + 1]) / 2)
    # Refine off the histogram grid, as radius_modes does: the bin only has to
    # find the peak, and a bin wide enough to span a whole part is far too
    # coarse to report as "this family builds at 2.5 mm".
    window = thickness[(thickness >= centre * 0.88) & (thickness <= centre * 1.12)]
    mode = float(np.median(window)) if len(window) else centre
    # On a solid part these rays measure the part, not a wall, and the answer
    # must not become a "wall thickness" token in somebody's style.
    #
    # Two things have to hold. Most of the surface must sit at the same
    # thickness, because a shell is *mostly* wall — that alone rules out a
    # solid block with a boss, whose rays cross the boss and return its width.
    # And that thickness must agree with the part's own volume-to-area ratio:
    # material of thickness t bounded on both sides gives 2V/A ≈ t, while a
    # solid block's commonest chord is far larger than its 2V/A.
    #
    # Neither term looks at the bounding box, deliberately. A box-based test
    # made the answer depend on how the file happened to be rotated, which
    # would have been the one place this tool contradicted itself: everything
    # else it measures is invariant under pose.
    area = float(mesh.area)
    volume = float(mesh.volume) if mesh.is_watertight else 0.0
    implied = 2.0 * volume / area if area > 0 else 0.0
    at_mode = float(((thickness >= mode * 0.88) & (thickness <= mode * 1.12)
                     ).mean())
    shelled = bool(at_mode >= 0.5 and 0 < implied and mode <= 1.5 * implied)
    return {
        "measured": True,
        "shelled": shelled,
        "samples": int(len(thickness)),
        "p05_mm": round(float(np.percentile(thickness, 5)), 3),
        "median_mm": round(float(np.median(thickness)), 3),
        "mode_mm": round(mode, 3),
        "min_mm": round(float(thickness.min()), 3),
    }


def _symmetry(mesh: trimesh.Trimesh, cfg: Config) -> dict:
    """Mirror symmetry about each bounding-box mid-plane, as a 0..1 score.

    Points are sampled on the surface, mirrored, and measured against the real
    surface — not against the sample set, so the score does not degrade with
    sampling density.
    """
    if len(mesh.faces) == 0:
        return {}
    diagonal = float(np.linalg.norm(mesh.extents))
    if diagonal <= 0:
        return {}
    points, _ = trimesh.sample.sample_surface(mesh, cfg.symmetry_samples, seed=0)
    centre = mesh.bounds.mean(axis=0)
    tolerance = 0.005 * diagonal
    out = {}
    for i, name in enumerate("xyz"):
        mirrored = np.array(points)
        mirrored[:, i] = 2 * centre[i] - mirrored[:, i]
        distance = trimesh.proximity.closest_point(mesh, mirrored)[1]
        out[name] = round(float((np.abs(distance) <= tolerance).mean()), 4)
    return out


def _curve_resolution(edges: dict, features: dict) -> float | None:
    """The finest curve resolution the mesh itself draws, in segments/turn.

    The honest evidence is the *edge* rounding vocabulary and the cylindrical
    features: a rounding mode is one edge band drawn at one resolution (every
    fold in it turns the same amount), and a cylindrical feature is a uniform
    circle — both carry an `implied_fn` a design actually chose. Form
    curvature is deliberately excluded: a barrel or a sphere is a
    parameterized surface whose fold angle varies across it, so a mode's
    median turn there describes where the surface's own parameterization
    happens to sample, not a resolution the author wrote. A uv sphere of
    $fn=64 compresses to 0.7-degree folds at its poles, which drags the
    median to ~2.9 degrees and would report $fn=126 — a threshold finer than
    the author's own sampling, calling their equator folds design facets. The
    latitude rings of that same sphere are detected as cylinders at $fn=64,
    which is the truth the surface mode buried.

    The finest reported resolution is what the sharpness metric normalises
    against: a part that draws its curves at $fn=64 has declared 5.6 degrees
    to be tessellation, so its 45-degree folds must be design; a part whose
    finest curve is an 8-sided barrel has declared 45 degrees to be a curve's
    segment, so the same fold there is tessellation.
    """
    reported = []
    for side in ("convex", "concave"):
        for mode in (edges.get("rounding") or {}).get(side, []):
            if mode.get("implied_fn"):
                reported.append(float(mode["implied_fn"]))
    for cyl in features.get("cylinders", []):
        if cyl.get("implied_fn"):
            reported.append(float(cyl["implied_fn"]))
    return max(reported) if reported else None


def _facetedness(mesh: trimesh.Trimesh, edges: dict, features: dict,
                 cfg: Config) -> dict:
    """Dihedral-sharpness histogram: how much of the shaped edge length is
    *design facet* rather than tessellation.

    A style built from flat facets meeting at decided angles — a low-poly
    solid, stencil-cut glyphs, a truss — is the opposite of the smoothed
    vocabulary above, and `softness` cannot see it: a fully faceted part and
    a coarsely drawn smooth one both turn steep folds everywhere. What tells
    them apart is not the angle but the resolution the mesh claims for its
    own curves. A fold turning one segment of the finest curve the part
    actually draws is that curve's tessellation; a fold turning decisively
    more than that is a corner somebody drew. The threshold is therefore
    derived per mesh (`tessellation_turn_deg` = 360/$fn, with a little slack)
    rather than fixed, which is why a coarse export of a smooth part earns no
    facetedness credit for its tessellation edges: its own curves are its
    coarsest evidence, and they explain every fold it has.

    Shares are of *shaped* edge length — folds turning at least `flat_deg`,
    the same denominator `softness` uses — so the coplanar diagonals every
    quad strip is made of never dilute the count.
    """
    angles = np.asarray(mesh.face_adjacency_angles, dtype=float)
    edges_arr = mesh.face_adjacency_edges
    verts = mesh.vertices
    if not len(angles):
        return {"fn_curve": None, "tessellation_turn_deg": None,
                "sharpness": 0.0, "shaped_length_mm": 0.0,
                "facet_length_mm": 0.0, "histogram": []}
    lengths = np.linalg.norm(verts[edges_arr[:, 0]] - verts[edges_arr[:, 1]],
                             axis=1)
    shaped = angles >= np.radians(cfg.flat_deg)

    fn_curve = _curve_resolution(edges, features)
    floor = cfg.fn_curve_fallback if fn_curve is None else fn_curve
    tess_turn = cfg.tessellation_slack * 360.0 / floor
    facet = shaped & (np.degrees(angles) > tess_turn)

    shaped_len = float(lengths[shaped].sum())
    facet_len = float(lengths[facet].sum())
    bins = []
    bounds = cfg.histogram_bins_deg
    for lo, hi in zip(bounds[:-1], bounds[1:]):
        inside = shaped & (angles > np.radians(lo)) & (angles <= np.radians(hi))
        length = float(lengths[inside].sum())
        bins.append({
            "lo_deg": lo, "hi_deg": hi,
            "length_mm": round(length, 3),
            "share": round(length / shaped_len, 4) if shaped_len > 0 else 0.0,
            # A bin straddling the tessellation threshold carries both kinds;
            # flag it by whichever kind owns more of its length.
            "facet": bool(lengths[inside & facet].sum() > length / 2),
        })
    return {
        "fn_curve": round(fn_curve, 1) if fn_curve else None,
        "tessellation_turn_deg": round(tess_turn, 2),
        "sharpness": round(facet_len / shaped_len, 4) if shaped_len > 0 else 0.0,
        "shaped_length_mm": round(shaped_len, 3),
        "facet_length_mm": round(facet_len, 3),
        "histogram": bins,
    }


def _fibonacci_sphere(n: int) -> np.ndarray:
    """N near-uniform directions: a Fibonacci lattice, deterministic."""
    i = np.arange(n) + 0.5
    phi = np.arccos(1.0 - 2.0 * i / n)          # uniform in cos: uniform on sphere
    golden = np.pi * (1 + 5 ** 0.5)
    theta = golden * i
    return np.stack([np.sin(phi) * np.cos(theta),
                     np.sin(phi) * np.sin(theta),
                     np.cos(phi)], axis=1)


def _t_junction_count(mesh: trimesh.Trimesh, tol: float) -> int:
    """Vertices lying strictly inside another edge — T-junctions.

    A triangulation with T-junctions is not a simplicial complex, so its
    V - E + F is not the surface's Euler characteristic and any handle count
    derived from it would be a confident wrong number (mapbox-earcut's
    multi-ring path emits exactly this for axis-aligned holes: long cap edges
    passing straight through hole-rim vertices). Counting the incidences is
    the guard — OpenSCAD/CGAL exports share every vertex and never have them.
    """
    from scipy.spatial import cKDTree           # scipy is a declared dep

    m = mesh.copy()
    m.merge_vertices()
    verts = np.asarray(m.vertices, dtype=float)
    tree = cKDTree(verts)
    count = 0
    for a, b in m.edges_unique:
        p, q = verts[a], verts[b]
        d = q - p
        length2 = float(d @ d)
        if length2 <= 0.0:
            continue
        # Candidates near the edge first, then the exact point-segment test:
        # a vertex counts only strictly between the endpoints, on the segment.
        mid = (p + q) / 2.0
        for idx in tree.query_ball_point(mid, np.sqrt(length2) / 2 + tol):
            if idx == a or idx == b:
                continue
            w = verts[idx] - p
            t = float(w @ d) / length2
            if 1e-9 < t < 1.0 - 1e-9 and float(np.linalg.norm(w - t * d)) <= tol:
                count += 1
    return count


def _through_cut_topology(mesh: trimesh.Trimesh, tol: float) -> dict:
    """How many cuts pass through the part, as mesh topology.

    A through-cut is a handle of the surface: a hole that connects one side
    of the part to the other, which a blind pocket or an enclosed cavity
    never is. Handles come from the Euler characteristic (H = (2*C - chi)/2
    for C connected components), which is exact and pose-invariant — no ray
    sampling decides it. Refuses rather than guesses on a triangulation the
    count cannot trust (#702).
    """
    junctions = _t_junction_count(mesh, tol)
    if junctions:
        return {"count": None,
                "reason": f"{junctions} T-junction edge(s): triangulation "
                          "is not a simplicial complex, so handle counts "
                          "from it would not be trustworthy"}
    m = mesh.copy()
    m.merge_vertices()
    chi = len(m.vertices) - len(m.edges_unique) + len(m.faces)
    bodies = int(m.body_count)
    slack = 2 * bodies - chi
    if slack < 0 or slack % 2:
        return {"count": None,
                "reason": f"Euler characteristic {chi} on {bodies} body(ies) "
                          "is not a closed surface's; handle count refused"}
    return {"count": slack // 2}


def _openness(mesh: trimesh.Trimesh, cfg: Config) -> dict:
    """Projected-void-fraction: how much of the form is open, pose-stably.

    A single projection cannot answer "how open is this part" — face-on, a
    stencil plate is mostly void; edge-on it is almost all material — and any
    *chosen* projection smuggles the answer in with the choice. So integrate
    over the sphere instead: for each of `void_dirs` near-uniform directions,
    cast a fan of parallel lines through the part and measure the open share
    of that view's silhouette — lines that cross the convex hull but never
    meet material. The mean of the per-view open fractions is a solid-angle
    integral, so rotating the part permutes the directions and changes
    nothing: the pose stability is in the construction, not the sampling
    luck.

    The convex hull is the reference silhouette, so deep concavities count as
    openness alongside true cut-throughs — the honest reading of this number
    is "how airy is the form", and a lattice or a stencil scores high for the
    same reason a solid block scores zero.

    Two questions are kept apart: does a cut pass *through* the part at all,
    and how big is its visible mark. Hull-referenced airiness is not
    through-cutting, so existence is topological, not a chord threshold
    (#702): `through_cut_count` is the mesh's handle count (a hole that
    connects one side to the other; a blind pocket, an open channel or an
    enclosed cavity is never one). The largest gap a line threads
    (`max_void_span_mm`) is kept as the hull-referenced chord it is — it also
    hulls in leading pocket gaps and silhouette slack — and
    `max_through_span_mm` reports only chords bounded by material on both
    sides (a ray that enters material, crosses the cut, and re-enters
    material), never one that ends on an enclosed cavity's wall.

    Neither chord is the glyph's size (#701): a chord measures depth along
    the ray, so a hole as narrow as a nozzle tip but drilled deep reads
    "legible" to a rule keyed on it. The glyph's size is its aperture — the
    extent of the connected opening in its own plane — measured here
    (`max_glyph_aperture_mm`, as `max_glyph_aperture_fraction` of the part)
    from planar sections just inside each hull plane
    (`_sectioned_aperture`): exact and pose-invariant, with a projected
    fallback (`_projected_aperture`) for a mouth small enough to hide
    between hull planes. A narrow-deep hole slices to the same small
    mouth however deep its bore runs; a wide opening measures its own
    width. The denominator is the hull circumdiameter (pose-invariant); an
    AABB side length would grow toward the space diagonal under rotation and
    shrink the fraction from export pose alone. The narrowest material span
    (`min_bridge_mm`) is measured by inward normal rays the way `walls`
    measures thickness, with plate-thickness faces filtered out so a thin
    plate with a wide web reports the web — a bridge under two extrusion
    widths will not print clean.
    """
    if not mesh.is_watertight or len(mesh.faces) == 0:
        return {"measured": False, "reason": "mesh is not watertight"}
    hull = mesh.convex_hull
    centre = hull.bounds.mean(axis=0)
    radius = float(np.linalg.norm(hull.vertices - centre, axis=1).max())
    if radius <= 0:
        return {"measured": False, "reason": "degenerate part"}

    directions = _fibonacci_sphere(cfg.void_dirs)
    # Golden-spiral disc offsets: even coverage of each view, no randomness.
    j = np.arange(cfg.void_rays_per_dir)
    discs = radius * np.sqrt((j + 0.5) / len(j))
    angles = j * np.pi * (3 - 5 ** 0.5)
    offsets = np.stack([discs * np.cos(angles), discs * np.sin(angles)], axis=1)

    span = 4.0 * radius          # far enough that every line crosses everything
    eps = 1e-6 * radius          # merge numerical double-hits, ignore dust
    topology = _through_cut_topology(mesh, eps)
    cavity = _cavity_faces(mesh)
    # Air in front must reach this depth before a ray is said to look *into*
    # the part (1% of the diameter, floored at half a tenth of a millimetre):
    # without it, the wedge of draft or export tolerance where a surface
    # recedes from the hull at a silhouette edge would pose as an opening.
    gap_floor = max(0.05, 0.02 * radius)
    coarse_spacing = radius * np.sqrt(np.pi / cfg.void_rays_per_dir)
    per_view = []
    void_spans: list[float] = []
    through_spans: list[float] = []
    seeded: list[tuple] = []
    for w in directions:
        helper = np.array([0.0, 0.0, 1.0]) if abs(w[2]) < 0.9 \
            else np.array([1.0, 0.0, 0.0])
        u = np.cross(w, helper)
        u /= np.linalg.norm(u)
        v = np.cross(w, u)
        origins = (centre + offsets[:, 0, None] * u + offsets[:, 1, None] * v
                   - w * span / 2)
        ray_dirs = np.tile(w, (len(origins), 1))
        solid, solid_ray, solid_tri = mesh.ray.intersects_location(
            origins, ray_dirs, multiple_hits=True)
        outline, outline_ray, _ = hull.ray.intersects_location(
            origins, ray_dirs, multiple_hits=True)
        solid_d = _distances_by_ray(solid, solid_ray, origins)
        hull_d = _distances_by_ray(outline, outline_ray, origins)
        on_cavity = cavity[solid_tri] if len(solid_tri) else solid_tri
        cavity_d = _distances_by_ray(solid[on_cavity], solid_ray[on_cavity],
                                     origins)
        votes = solid_votes = 0
        open_front: list[int] = []
        for ray, chord in hull_d.items():
            # A convex body gives exactly an entry and an exit; a ray with
            # less is a numerical grazing and costs only itself.
            if len(chord) < 2:
                continue
            h0, h1 = chord[0], chord[-1]
            votes += 1
            merged: list[float] = []
            for d in solid_d.get(ray, []):
                if h0 - eps <= d <= h1 + eps:
                    if not merged or d - merged[-1] > eps:
                        merged.append(d)
            # Front air: how far the ray travels inside the hull before it
            # first meets material. Past the floor the ray looks into an
            # opening (a mouth, a groove, a slot), and its offset becomes a
            # seed for the aperture measurement below.
            front = (h1 - h0) if not merged else (merged[0] - h0)
            if front >= gap_floor:
                open_front.append(ray)
            if not merged:
                gap = h1 - h0            # threads the form without meeting it
                if gap > eps:
                    void_spans.append(gap)
                continue
            solid_votes += 1
            if len(merged) % 2:
                continue        # unfinished entry/exit pair: no span stats
            bounds = [h0] + merged + [h1]
            for k in range(0, len(bounds) - 1, 2):
                gap = bounds[k + 1] - bounds[k]
                if gap > eps:
                    void_spans.append(gap)
                    # Material-bounded on both sides (both endpoints from
                    # `merged`, not the hull chord): a chord across a cut that
                    # passes *through* the part — unlike the leading and
                    # trailing hull gaps a blind pocket or silhouette slack
                    # produces. Existence is settled by topology above; these
                    # chords size the cut. A chord that ends on an enclosed
                    # cavity's wall crosses sealed air, not a cut, even when
                    # the part has a handle elsewhere.
                    if (2 <= k and k + 1 <= len(merged)
                            and not _ends_on(cavity_d.get(ray, []),
                                             bounds[k], bounds[k + 1], eps)):
                        through_spans.append(gap)
        if open_front:
            seeded.append((w, u, v, offsets[open_front]))
        if votes:
            per_view.append(1.0 - solid_votes / votes)

    # Pose-invariant part size: hull circumdiameter, not an AABB side.
    diameter = 2.0 * radius
    thinnest = _thinnest_span(mesh, cfg)
    cut_count = topology["count"]
    # No handles, or a count that cannot be trusted: no through-cut chords to
    # report. Interior material-bounded chords on a genus-0 solid belong to
    # pockets and channels, not to cuts that pass through.
    max_through = (max(through_spans)
                   if cut_count and through_spans else 0.0)
    aperture = _sectioned_aperture(mesh, hull, radius)
    if aperture <= 0 and seeded:
        # Soft mouths only: no fold rings the opening, so project it.
        aperture = max(_projected_aperture(
            mesh, hull, centre, w, u, v, seeds, radius, cfg,
            gap_floor, coarse_spacing, eps, span)
            for w, u, v, seeds in seeded)
    result = {
        "measured": True,
        "void_fraction": round(float(np.mean(per_view)), 4) if per_view else 0.0,
        "directions": int(cfg.void_dirs),
        "rays_per_direction": int(cfg.void_rays_per_dir),
        "views_with_void": int(sum(1 for v in per_view if v > 0)),
        "max_void_span_mm": round(max(void_spans), 3) if void_spans else 0.0,
        "max_void_span_fraction": (round(max(void_spans) / diameter, 4)
                                   if void_spans and diameter > 0 else 0.0),
        "through_cut_count": cut_count,
        "max_through_span_mm": round(max_through, 3) if max_through else 0.0,
        "max_through_span_fraction": (round(max_through / diameter, 4)
                                      if max_through and diameter > 0 else 0.0),
        "max_glyph_aperture_mm": round(aperture, 3),
        "max_glyph_aperture_fraction": (round(aperture / diameter, 4)
                                        if diameter > 0 else 0.0),
        "min_bridge_mm": round(thinnest, 3) if thinnest is not None else None,
    }
    if cut_count is None:
        result["through_cut_reason"] = topology["reason"]
    return result


def _groups(n: int, pairs: np.ndarray) -> list[list[int]]:
    """Connected components of `n` items joined by the (k, 2) pair list."""
    parent = list(range(n))

    def find(a: int) -> int:
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for a, b in pairs:
        ra, rb = find(int(a)), find(int(b))
        if ra != rb:
            parent[rb] = ra
    out: dict[int, list[int]] = {}
    for a in range(n):
        out.setdefault(find(a), []).append(a)
    return list(out.values())


def _sectioned_aperture(mesh: trimesh.Trimesh, hull: trimesh.Trimesh,
                        radius: float) -> float:
    """The widest opening mouth, read off planar sections of the part — exactly.

    A mouth is where void meets the outer envelope, and the envelope's
    faces are the hull's. So: slice the mesh a hair inside each hull
    plane, take the slice's own convex hull, and read the difference —
    every connected piece of it is an opening at that plane, a hole or a
    bay, and the widest pair of points on one piece is its aperture: the
    extent of the connected opening in its own plane, which is what a
    legibility rule has to compare against the part. A narrow-deep hole
    slices to the same small mouth at both ends however deep its bore
    runs between them; a drafted flank's top edge, which folds like a
    mouth over air *outside* the silhouette, slices to solid disk and
    reads nothing. Because each slice's hull is the slice's own, the
    reading self-normalizes: a chamfered slab's shrunken bottom section
    is its own hull, not a giant false opening. No rays and no chosen
    view — the number is exact and rotation-proof.

    What this cannot see: a mouth small enough to hide between hull
    planes — facing a hull edge rather than a face, so no inward slice
    crosses it. Those fall back to projection in `_openness`.

    The difference carries two kinds of degenerate piece that are not
    openings at all: zero-area slivers where the slice boundary runs
    along its own hull (a flat side plane), and tessellation-thin
    crescents between a curved slice and its hull (a smooth ball). A
    piece counts only if it survives eroding the same visibility floor
    the projection fallback uses — an opening thinner than that is
    below the floor everywhere, and reporting it would give a closed
    part a phantom aperture.
    """
    normals = hull.face_normals
    planes = np.einsum("ij,ij->i", normals, hull.triangles_center)
    # One slice per distinct hull plane; a quad's two triangles agree.
    _, first = np.unique(np.round(np.column_stack((normals, planes)), 6),
                         axis=0, return_index=True)
    inset = 1e-3 * radius
    floor = max(0.05, 0.02 * radius)
    widest = 0.0
    for i in first:
        origin = hull.triangles_center[i] - normals[i] * inset
        section = mesh.section(plane_origin=origin, plane_normal=normals[i])
        if section is None:
            continue
        planar, _ = section.to_2D()
        polys = planar.polygons_full
        if not polys:
            continue
        region = unary_union(polys)
        if region.is_empty:
            continue
        for void in _polygons(region.convex_hull.difference(region)):
            core = void.buffer(-floor)
            if core.is_empty or core.area <= 0:
                continue
            pts = np.asarray(void.exterior.coords)
            widest = max(widest, float(np.linalg.norm(
                pts[:, None, :] - pts[None, :, :], axis=-1).max()))
    return widest


def _polygons(geom) -> list:
    """The Polygon pieces of a shapely geometry (itself if it is one)."""
    if geom.is_empty:
        return []
    return ([geom] if geom.geom_type == "Polygon"
            else [g for g in geom.geoms if g.geom_type == "Polygon"])


def _projected_aperture(mesh: trimesh.Trimesh, hull: trimesh.Trimesh,
                        centre: np.ndarray, w: np.ndarray, u: np.ndarray,
                        v: np.ndarray, seeds: np.ndarray, radius: float,
                        cfg: Config, gap_floor: float, coarse_spacing: float,
                        eps: float, span: float) -> float:
    """The widest connected visible opening in this one view, in mm.

    The fallback path for openings whose mouths carry no measurable fold
    (a filleted rim, a smoothly curving window): the section reading cannot
    see them, so they are measured in projection instead. Seeded by the coarse
    fan's front-open rays, a fine golden-spiral fan is cast over the seeds'
    bounding box, padded by one coarse spacing so the true boundary of a
    region whose edge fell between coarse samples cannot sit outside the
    window. Each fine ray is classified by the same front-air rule as the
    coarse pass — a real hull ray cast for entry and exit, because the fan
    is a disc and overshoots the window — and the open points are grouped into
    connected openings by union-find, and the widest group's extent is the
    aperture. One realized spacing is added back at the end: point samples
    land half a spacing short of the region's edge on each side.

    The linkage distance is what keeps neighbouring *distinct* openings
    apart: it must bridge the fan's own gaps (1.5 spacings) while staying
    below the webs that separate glyphs — which is also this path's known
    limit, since a view foreshortens a web exactly as it shrinks the mouths,
    and at a steep enough angle the projected web drops under the linkage
    and merges its neighbours. That is why this is the fallback and the
    fold-ringed rim is the primary: the rim reads the opening in its own
    plane, where nothing is foreshortened.
    """
    lo = seeds.min(axis=0) - coarse_spacing
    hi = seeds.max(axis=0) + coarse_spacing
    mid = (lo + hi) / 2.0
    win_r = float(np.linalg.norm(hi - lo) / 2.0)
    if win_r <= 0:
        return 0.0
    spacing = cfg.glyph_spacing_frac * radius
    n = int(min(cfg.glyph_rays_max,
                max(64.0, np.pi * win_r ** 2 / spacing ** 2)))
    j = np.arange(n) + 0.5
    discs = win_r * np.sqrt(j / n)
    angles = j * np.pi * (3 - 5 ** 0.5)
    fine = np.stack([discs * np.cos(angles), discs * np.sin(angles)], axis=1)
    origins = (centre
               + (mid[0] + fine[:, 0])[:, None] * u
               + (mid[1] + fine[:, 1])[:, None] * v
               - w * span / 2)
    ray_dirs = np.tile(w, (n, 1))

    # Hull entry and exit from a real ray cast, not from the hull's face
    # planes: the fan is a disc around the seeds and overshoots their padded
    # bounding box, and a ray outside the silhouette has no plane pair to
    # stop it — the infinite planes would hand it a full-height "chord" and
    # a ring of phantom openings around the part.
    outline, outline_ray, _ = hull.ray.intersects_location(
        origins, ray_dirs, multiple_hits=True)
    hull_d = _distances_by_ray(outline, outline_ray, origins)
    solid, solid_ray, _ = mesh.ray.intersects_location(
        origins, ray_dirs, multiple_hits=True)
    solid_d = _distances_by_ray(solid, solid_ray, origins)
    pts = []
    for ray in range(n):
        chord = hull_d.get(ray, [])
        if len(chord) < 2:
            continue        # misses the hull: outside the silhouette
        h0, h1 = chord[0], chord[-1]
        # A chord shorter than the floor is a miss or a grazing sliver; no
        # visible opening can live on it.
        if h1 - h0 <= gap_floor:
            continue
        merged: list[float] = []
        for d in solid_d.get(ray, []):
            if h0 - eps <= d <= h1 + eps:
                if not merged or d - merged[-1] > eps:
                    merged.append(d)
        gap = (h1 - h0) if not merged else (merged[0] - h0)
        if gap >= gap_floor:
            pts.append(fine[ray])
    if len(pts) < 2:
        return 0.0

    pts = np.asarray(pts)
    dist2 = ((pts[:, None, :] - pts[None, :, :]) ** 2).sum(-1)
    realized = win_r * np.sqrt(np.pi / n)
    link = 1.5 * realized
    joined = np.argwhere(np.triu(dist2 <= link * link, 1))
    widest = 0.0
    for members in _groups(len(pts), joined):
        if len(members) > 1:
            widest = max(widest,
                         float(np.sqrt(dist2[np.ix_(members, members)].max())))
    return widest + realized


def _cavity_faces(mesh: trimesh.Trimesh) -> np.ndarray:
    """Boolean mask of the faces bounding an enclosed cavity.

    A watertight, consistently wound mesh bounds each sealed cavity with its
    own inward-facing shell: a connected face component whose signed volume
    is negative. Chords that end on one cross sealed air, not a cut.
    """
    mask = np.zeros(len(mesh.faces), dtype=bool)
    labels = trimesh.graph.connected_component_labels(
        mesh.face_adjacency, node_count=len(mesh.faces))
    tri = mesh.triangles
    signed = np.einsum("ij,ij->i", tri[:, 0],
                       np.cross(tri[:, 1], tri[:, 2])) / 6.0
    for label in np.unique(labels):
        faces = labels == label
        if signed[faces].sum() < 0:
            mask[faces] = True
    return mask


def _ends_on(hits: list[float], a: float, b: float, eps: float) -> bool:
    """Whether either chord endpoint `a`, `b` is one of the given hits."""
    return any(abs(h - a) <= eps or abs(h - b) <= eps for h in hits)


def _distances_by_ray(locations: np.ndarray, index_ray: np.ndarray,
                      origins: np.ndarray) -> dict[int, list[float]]:
    """Hit distances along each ray of a batched intersect_location call."""
    out: dict[int, list[float]] = {}
    if len(locations):
        dist = np.linalg.norm(locations - origins[index_ray], axis=1)
        for ray, d in zip(index_ray, dist):
            out.setdefault(int(ray), []).append(float(d))
    for ray in out:
        out[ray].sort()
    return out


def _thinnest_span(mesh: trimesh.Trimesh, cfg: Config) -> float | None:
    """The narrowest material span, measured the way `walls` measures.

    Inward normal rays from area-weighted surface samples: a web between two
    cut-outs is bounded by exactly such walls, and the ray from one crosses
    the web to the next, so the minimum over samples is the bridge a rule
    about printing clean needs. Faces carry area, so — unlike chord sampling
    — no grazing near a cut-out's corner can mint a sliver-thickness that
    exists nowhere on the part.

    Plate-thickness faces (the large top/bottom of a stencil plate) are
    filtered out when one normal axis dominates the surface area: sampling
    them would report stock thickness instead of the web, false-failing a
    thin plate with a wide valid bridge. DESIGN_SA: this is a cheap normal-
    axis filter, not a full "opposing cut-out wall" topology walk.
    """
    areas = np.asarray(mesh.area_faces, dtype=float)
    total = float(areas.sum())
    if total <= 0:
        return None
    weights = areas.copy()
    normals = np.asarray(mesh.face_normals, dtype=float)
    # Second-moment of face normals: the axis most surface area faces along
    # (and against) is the plate normal on a flat stencil. When it clearly
    # dominates, drop those faces so rays measure webs, not stock thickness.
    moment = (normals * areas[:, None]).T @ normals
    evals, evecs = np.linalg.eigh(moment)
    if evals[-1] > 2.0 * max(evals[-2], 1e-18):
        plate_axis = evecs[:, -1]
        plate_faces = np.abs(normals @ plate_axis) >= 0.85
        weights[plate_faces] = 0.0
    wsum = float(weights.sum())
    if wsum <= 0:
        weights = areas
        wsum = total
    n = min(cfg.thickness_samples, int((weights > 0).sum()))
    if n <= 0:
        return None
    rng = np.random.default_rng(0)                      # fixed: results repeat
    idx = rng.choice(len(mesh.faces), size=n, replace=False, p=weights / wsum)
    directions = -normals[idx]
    origins = np.asarray(mesh.triangles_center)[idx] + directions * 1e-4
    hits, ray_idx, _ = mesh.ray.intersects_location(origins, directions,
                                                    multiple_hits=False)
    if not len(hits):
        return None
    return float(np.linalg.norm(hits - origins[ray_idx], axis=1).min())


def measure(path: str | Path, cfg: Config | None = None) -> dict:
    """Measure every style-bearing property of a mesh file."""
    cfg = cfg or Config()
    mesh = load_mesh(path)
    edges = _edge_treatment(mesh, cfg)
    internal = edges.pop("_internal", None)
    features = (_cylindrical_features(mesh, internal, cfg) if internal
                else {"cylinders": [], "count": 0})
    # Reads the curve resolutions the passes above measured, so it must run
    # after them — but it only adds a key, it changes nothing they reported.
    edges["facetedness"] = _facetedness(mesh, edges, features, cfg)
    walls = _walls(mesh, cfg)
    massing = _massing(mesh)

    ratios = {}
    r = edges.get("rounding", {}).get("dominant_r_mm")
    chamfer = edges.get("chamfers", {}).get("dominant_leg_mm")
    # Only a shelled part has a wall to be in proportion with.
    wall = walls.get("mode_mm") if walls.get("shelled") else None
    if r and wall:
        ratios["radius_to_wall"] = round(r / wall, 3)
    if chamfer and wall:
        ratios["chamfer_to_wall"] = round(chamfer / wall, 3)
    longest = max(massing["extents_mm"]) if massing["extents_mm"] else 0
    if r and longest:
        ratios["radius_to_size"] = round(r / longest, 4)

    return {
        "source": str(path),
        "mesh": {
            "faces": int(len(mesh.faces)),
            "vertices": int(len(mesh.vertices)),
            "watertight": bool(mesh.is_watertight),
            "bodies": int(mesh.body_count) if len(mesh.faces) else 0,
        },
        "massing": massing,
        "edges": edges,
        "features": features,
        "orientation": _orientation(mesh, cfg),
        "walls": walls,
        "openness": _openness(mesh, cfg),
        "symmetry": _symmetry(mesh, cfg),
        "ratios": ratios,
        "config": asdict(cfg),
    }
