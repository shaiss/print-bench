#!/usr/bin/env python3
"""arch_fe.py - finite-element evidence for the snap door's spring model (privacy-dog-tag).

What it models
    One snap arch of the door: a clamped-clamped cosine arch of span l, rise h,
    thickness t and depth b, printed stress-free with the door closed, whose
    middle c (stem_c in the design file) is part of the rigid stem. Half of the
    arch is meshed in geometrically exact beam elements (co-rotational
    Euler-Bernoulli), clamped at its root in the frame and clamped to the stem,
    and the stem is moved in prescribed steps of 0.02 mm. At each step the
    stable equilibrium is found by minimising the strain energy, so the path
    cannot follow an unstable branch by accident. Symmetry about the stem holds
    the stem square in these runs.

    The pad fit is modelled in the printed frame. A pad error e per side (+ =
    the pads print proud, so the frame squeezes the arch) moves the root along
    the chord by e while the printed shape stays the arch's bending reference;
    optionally the root sits on a linear spring k (N/mm per pad) that stands
    for the wall behind the pad. Stem travel d is measured from where the stem
    was printed, so a fit error shows up as a closed rest away from zero.

    A second, compact model (the ladder) puts all n arches, both halves of each,
    on one rigid stem that may shift sideways and tip, pushed 0.02 mm off its
    axis. The stem's tip is modelled only there: the ladder measures how much
    the tipping raises the peak strain, which the design file carries as
    arch_twist.

    Not modelled: the root and stem fillets (the stem is taken as stem_c wide
    instead), stress concentration at the roots, creep and relaxation,
    friction, contact with the frame (the down-stop, the door bar's corners),
    bead and layer shape, and any give of the walls other than the linear
    spring. It is elastic, quasi-static and plane. Units: mm, N, MPa.

How the design file uses it
    privacy-dog-tag.scad ("Snap-arch model") carries closed forms after Qiu,
    Lang and Slocum (2004, "A curved-beam bistable mechanism") whose
    coefficients were fitted to runs of this half-arch model in the printed
    frame (275 runs over Q = h/t 3.5 to 7.3, x = c/l 0.03 to 0.08 and
    hp = h'/h 0.61 to 1.28): the push to open and to close (the force that
    holds the door open), where the door takes over, where it parks, where it
    sits closed, and the bending strain mid-snap and parked. The mid-snap
    strain is multiplied by arch_twist, the ladder's ratio of peak strain with
    the stem free to tip to peak strain with the tip blocked. From those
    functions the file solves the pad-fit window pad_lo .. pad_hi: the loose end
    is where the hold-open force falls to door_hold_min or the door parks at
    s_see + 0.2, the tight end where the mid-snap strain reaches
    door_strain_max, the parked strain door_rest_max, or the park s_max - 0.1.

    This script mirrors those functions formula for formula and first checks
    that the mirror reproduces every number the design file echoes, so what is
    checked next is the design file's own model and not a copy that drifted.
    Then it runs the finite elements and checks the echo against them:
      - as drawn: push to open within 3 %, hold-open force within the larger of
        0.05 N and 8 %, parking position within 0.06 mm, mid-snap strain (FE
        times arch_twist) and parked strain within 5 %;
      - loose end (pad_lo, rigid walls): hold-open force at least 0.93 x
        door_hold_min and park at least s_see + 0.2 - 0.06; with 110 N/mm walls
        the door is still bistable there;
      - tight end (pad_hi, rigid walls): mid-snap strain times arch_twist at
        most 1.05 x door_strain_max, parked strain at most door_rest_max, park
        at most s_max - 0.1 + 0.06;
      - the ladder's free/blocked strain ratio at most arch_twist + 0.02, at the
        line-to-line fit and at the tight end (a stress-free arch of rise
        h * hp(pad_hi) stands for the squeezed one there);
      - every row of the range table within the fit's tolerances: open 3 %,
        close 0.12 n K h (K = pi^4 E b t^3 / 12 / l^3), park 0.06 h, strains 6 %;
      - the arches snap shoulders first as drawn, and a 0.03 mm shape error
        either way does not change that (decision 7 in NOTES.md);
      - every finite-element run converged. A run with any unconverged step is
        reported as a failure and no number is taken from it.
    The shape-bias table is the evidence for decision 7 (why the arches carry
    no deliberate bias) and for the shape-error line in "The snap door in
    numbers"; the 110 N/mm rows of the pad-fit window are the evidence for
    what the leaning walls take off the forces and the park there. Both are
    printed, not checked beyond the items above.

How to run
    python3 designs/privacy-dog-tag/arch_fe.py           # every table, about two minutes
    python3 designs/privacy-dog-tag/arch_fe.py --quick   # as drawn and the pad-fit window only, about ten seconds
    python3 designs/privacy-dog-tag/arch_fe.py --echo build/tag.echo
    Without --echo it checks the numbers in DESIGN below (the design's echo when
    this file was last updated). With --echo it reads every input (arch count,
    span, rise, thickness, depth, stem width, pitch, modulus, the limits) and every
    claimed number from the echo, which this writes in under a second without
    rendering geometry:
        OPENSCADPATH="$PWD/lib:$PWD" xvfb-run -a openscad -o build/tag.echo \\
            -D 'part="shell"' designs/privacy-dog-tag/privacy-dog-tag.scad
    The ladder stacks the arches at the echoed pitch (PITCH below without --echo).
    The solves are small, so the script asks for single-threaded BLAS unless
    OMP_NUM_THREADS / OPENBLAS_NUM_THREADS / MKL_NUM_THREADS are already set.

Exit codes
    0  every check passed: the design file's door numbers agree with the finite elements
    1  at least one check failed, an unconverged run included
    2  bad input: the echo is missing a door line, a line changed its wording,
       a value is not a number, the file cannot be read or decoded as UTF-8,
       or OpenSCAD reported an error

Needs Python 3 with numpy and scipy. Not run by CI.
"""
import os

for _var in ("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "MKL_NUM_THREADS"):
    os.environ.setdefault(_var, "1")

import argparse
import math
import re
import sys
import time

import numpy as np
from scipy.linalg import LinAlgError, cho_factor, cho_solve, eigh

PI = np.pi
N_EL = 60            # elements per half arch (the design file's coefficients were fitted at 60)
STEP = 0.02          # mm of stem travel per step
WALL_K = 110.0       # N/mm per pad: the shell wall behind each pad (NOTES.md, "The snap door in numbers": about
                     # 0.02 mm of lean per side at the snap)
PITCH = 2.6          # mm between arches (arch_pitch in the design file): the default for runs without --echo
LADDER_EL = 30       # elements per half arch in the ladder
LADDER_STEP = 0.03   # mm per ladder step
PUSH_OFF = 0.02      # mm the ladder's stem is pushed off its axis (picks the way it tips)

# The design's echo when this file was last updated (span 46, depth 1.8). --echo replaces all of it.
DESIGN = dict(
    n=4, l=46.0, h=2.77444, t=0.45, depth=1.8, c=2.75, pitch=PITCH, E=2000.0,
    f_open=2.00974, flip=3.66031, park=5.16236, s_see=4.3, s_max=5.9, f_close=0.633408,
    pad_lo=-0.0562661, pad_hi=0.0772128, hold_min=0.35, strain_max=2.6, rest_max=2.0,
    lo_by="the hold-open force", hi_by="the mid-snap strain",
    lo_open=1.72633, lo_close=0.35, lo_park=4.70423, lo_rest=0.387105,
    hi_open=2.33455, hi_close=0.958221, hi_park=5.69242, hi_rest=-0.456387, down_stop=-0.45,
    peak=2.31458, parked=1.29619, closed=0.0, peak_hi=2.6, parked_hi=1.40146, twist=1.25)


# ---------------------------------------------------------------------------
# Finite elements
# ---------------------------------------------------------------------------
class HalfArch:
    """Half an arch, root at x = 0, clamped to the stem at x = l/2 - c/2.

    shift: the root moved along the chord toward the stem (mm; + = pads proud).
    k:     None for a rigid wall, else the wall's stiffness behind the root (N/mm per pad).
    bias:  a printed shape error, - bias * (1 - cos(4 pi x / l)); + pulls the quarter points toward the chord.
    """

    def __init__(self, l, h, t, depth, E, c=0.0, bias=0.0, n_el=N_EL, shift=0.0, k=None):
        self.l, self.h, self.t = l, h, t
        self.EA = E * depth * t
        self.EI = E * depth * t**3 / 12.0
        self.x0 = np.linspace(0.0, l / 2.0 - c / 2.0, n_el + 1)
        self.y0 = h / 2.0 * (1 - np.cos(2 * PI * self.x0 / l)) - bias * (1 - np.cos(4 * PI * self.x0 / l))
        self.ea = np.arange(n_el)                                 # element ends: node ea[i] to node eb[i]
        self.eb = self.ea + 1
        self._mesh()
        last = 3 * (self.n - 1)
        fixed = [0, 1, 2, last, last + 1, last + 2]               # root clamped; stem end: no x, no rotation, y prescribed
        if k is not None:
            fixed.remove(0)                                       # the root slides along the chord against the wall spring
        self.free = np.setdiff1d(np.arange(self.ndof), fixed)
        self.vdof = last + 1
        self.iq = int(np.argmin(np.abs(self.x0 - l / 4.0)))      # node nearest the quarter point
        self.shift, self.k = shift, k

    def _mesh(self):
        self.n = len(self.x0)
        self.ndof = 3 * self.n
        dx0, dy0 = self.x0[self.eb] - self.x0[self.ea], self.y0[self.eb] - self.y0[self.ea]
        self.l0 = np.hypot(dx0, dy0)
        self.b0 = np.arctan2(dy0, dx0)
        a, b = self.ea, self.eb
        self.edof = np.stack([3 * a, 3 * a + 1, 3 * a + 2, 3 * b, 3 * b + 1, 3 * b + 2], axis=1)

    def _kin(self, q):
        qe = q[self.edof]
        dx = (self.x0[self.eb] + qe[:, 3]) - (self.x0[self.ea] + qe[:, 0])
        dy = (self.y0[self.eb] + qe[:, 4]) - (self.y0[self.ea] + qe[:, 1])
        ln = np.hypot(dx, dy)
        ul = (ln**2 - self.l0**2) / (ln + self.l0)
        rot = np.arctan2(dy, dx) - self.b0
        t1, t2 = qe[:, 2] - rot, qe[:, 5] - rot
        N = self.EA * ul / self.l0
        M1 = 2 * self.EI / self.l0 * (2 * t1 + t2)
        M2 = 2 * self.EI / self.l0 * (t1 + 2 * t2)
        return ln, dx / ln, dy / ln, ul, t1, t2, N, M1, M2

    def energy(self, q):
        ln, c, s, ul, t1, t2, N, M1, M2 = self._kin(q)
        u = float(np.sum(0.5 * self.EA * ul**2 / self.l0 + 2 * self.EI / self.l0 * (t1**2 + t1 * t2 + t2**2)))
        if self.k is not None:
            u += 0.5 * self.k * (q[0] - self.shift) ** 2
        return u

    def force_stiffness(self, q, need_k=True):
        ln, c, s, ul, t1, t2, N, M1, M2 = self._kin(q)
        z0, o1 = np.zeros(len(ln)), np.ones(len(ln))
        r = np.stack([-c, -s, z0, c, s, z0], axis=1)
        z = np.stack([s, -c, z0, -s, c, z0], axis=1)
        b2 = -z / ln[:, None] + np.stack([z0, z0, o1, z0, z0, z0], axis=1)
        b3 = -z / ln[:, None] + np.stack([z0, z0, z0, z0, z0, o1], axis=1)
        f = np.zeros(self.ndof)
        np.add.at(f, self.edof, r * N[:, None] + b2 * M1[:, None] + b3 * M2[:, None])
        if self.k is not None:
            f[0] += self.k * (q[0] - self.shift)
        if not need_k:
            return f, None
        ka, kb = self.EA / self.l0, self.EI / self.l0
        ke = (ka[:, None, None] * r[:, :, None] * r[:, None, :]
              + 4 * kb[:, None, None] * (b2[:, :, None] * b2[:, None, :] + b3[:, :, None] * b3[:, None, :])
              + 2 * kb[:, None, None] * (b2[:, :, None] * b3[:, None, :] + b3[:, :, None] * b2[:, None, :])
              + (N / ln)[:, None, None] * z[:, :, None] * z[:, None, :]
              + ((M1 + M2) / ln**2)[:, None, None] * (r[:, :, None] * z[:, None, :] + z[:, :, None] * r[:, None, :]))
        k = np.zeros((self.ndof, self.ndof))
        np.add.at(k, (np.repeat(self.edof[:, :, None], 6, axis=2), np.repeat(self.edof[:, None, :], 6, axis=1)), ke)
        if self.k is not None:
            k[0, 0] += self.k
        return f, k

    def solve(self, q, tol=1e-8, maxit=100):
        """Stable equilibrium at the prescribed stem position: Newton on the
        energy, with a slide down the negative-curvature direction whenever
        the stiffness is not positive definite (an unstable branch)."""
        fr = self.free
        for _ in range(maxit):
            f, k = self.force_stiffness(q)
            res = f[fr]
            rn = np.linalg.norm(res)
            kff = k[np.ix_(fr, fr)]
            try:
                cf = cho_factor(kff)
            except LinAlgError:
                _, v = eigh(kff, subset_by_index=[0, 0])
                d = v[:, 0] if res @ v[:, 0] <= 0 else -v[:, 0]
                u0, a, best, ub = self.energy(q), 1e-4 * self.h, 0.0, None
                ub = u0
                while a < 0.5 * self.h:
                    qn = q.copy()
                    qn[fr] += a * d
                    un = self.energy(qn)
                    if un < ub:
                        ub, best = un, a
                        a *= 2.0
                    else:
                        break
                q = q.copy()
                q[fr] += (best if best > 0 else 1e-4 * self.h) * d
                continue
            if rn < tol:
                return q, True
            dq = -cho_solve(cf, res)
            u0, g, a = self.energy(q), res @ dq, 1.0
            while True:
                qn = q.copy()
                qn[fr] += a * dq
                if self.energy(qn) <= u0 + 1e-4 * a * g + 1e-13 * abs(u0):
                    break
                if np.linalg.norm(self.force_stiffness(qn, False)[0][fr]) < rn:
                    break
                a *= 0.5
                if a < 1e-9:
                    break
            q = qn
        return q, False

    def sweep(self, d0, d1, step=STEP):
        """Move the stem from d0 to d1 (mm from where it was printed, + toward open).
        Rows: travel, force of the whole arch (both halves), largest curvature,
        quarter-point y (mm from the chord), converged."""
        ds = np.linspace(d0, d1, max(1, int(math.ceil((d1 - d0) / step))) + 1)
        q = np.zeros(self.ndof)
        q[0] = self.shift
        rows = []
        for d in ds:
            q[self.vdof] = -d
            q, ok = self.solve(q)
            f, _ = self.force_stiffness(q, False)
            M1, M2 = self._kin(q)[7:9]
            kap = max(np.max(np.abs(M1)), np.max(np.abs(M2))) / self.EI
            rows.append((d, -2.0 * f[self.vdof], kap, self.y0[self.iq] + q[3 * self.iq + 1], float(ok)))
        return np.array(rows)


def _cross(d, f, k):
    """Travel where f crosses zero between steps k-1 and k."""
    return d[k - 1] - f[k - 1] * (d[k] - d[k - 1]) / (f[k] - f[k - 1])


def digest(d, f, kap, ok, t, h, yq=None):
    """The door's numbers from one sweep, in the printed frame (f is the force of all n arches).
    A sweep with any unconverged step gives no numbers at all."""
    if not np.all(ok):
        bad = np.flatnonzero(~ok)
        return dict(conv=False, error="did not converge at %d of %d steps (first at d = %.2f mm)" % (len(bad), len(d), d[bad[0]]))
    out = dict(conv=True)
    up = [k for k in range(1, len(f)) if f[k - 1] < 0 <= f[k]]
    if not up:
        out['error'] = "no closed rest in the sweep (the force never rises through zero)"
        return out
    j = up[0]
    out['rest'] = _cross(d, f, j)
    kf = next((k for k in range(j + 1, len(f)) if f[k - 1] > 0 >= f[k]), None)
    it = j + int(np.argmax(f[j:kf]))
    out.update(open=f[it], open_at=d[it])
    if kf is None:                                            # it never takes over: not bistable
        ib = it + int(np.argmin(f[it:]))
        out.update(bistable=False, hold=-f[ib], hold_at=d[ib])
        return out
    out['flip'] = _cross(d, f, kf)
    kp = next((k for k in range(kf + 1, len(f)) if f[k - 1] < 0 <= f[k]), None)
    if kp is None:
        out['error'] = "the sweep ended before the door parked (stopped at d = %.2f mm)" % d[-1]
        return out
    ib = kf + int(np.argmin(f[kf:kp]))
    out.update(bistable=True, hold=-f[ib], hold_at=d[ib], park=_cross(d, f, kp))
    m = (np.arange(len(d)) >= j) & (d <= out['park'])
    out['peak'] = 100 * float(np.max(kap[m])) * t / 2
    out['parked'] = 100 * float(np.interp(out['park'], d, kap)) * t / 2
    if yq is not None:
        out['quarter_mid'] = float(np.interp(h, d, yq))       # quarter point when the stem crosses the chord
        out['quarter_min'] = float(np.min(yq[m]))
    return out


def sweep_range(h, hp):
    """Stem travel to sweep: from below any closed rest to past any park."""
    return -h * (0.43 + max(hp - 1.0, 0.0)), h * (1.25 + hp)


class Ladder(HalfArch):
    """All n arches, both halves of each, on one rigid stem that may shift sideways (U) and tip (TH).

    The stem is pushed at a point push_off off its axis; every arch end on the stem moves with it as a rigid
    body (small rotation): u = U - TH * ry, v = v_push + TH * (rx - push_off), rotation = TH, (rx, ry) from
    the stem's axis at the lowest arch's apex. tilt=False holds TH at 0 (the tip blocked)."""

    def __init__(self, l, h, t, depth, E, c, n_arch, pitch=PITCH, n_el=LADDER_EL, push_off=PUSH_OFF, tilt=True):
        self.l, self.h, self.t = l, h, t
        self.EA = E * depth * t
        self.EI = E * depth * t**3 / 12.0
        self.k, self.shift = None, 0.0
        xs, ys, ea, roots, stems = [], [], [], [], []
        nn = 0
        for i in range(n_arch):
            for x in (np.linspace(0.0, l / 2 - c / 2, n_el + 1), np.linspace(l / 2 + c / 2, l, n_el + 1)):
                idx = nn + np.arange(n_el + 1)
                xs.append(x)
                ys.append(h / 2 * (1 - np.cos(2 * PI * x / l)) + i * pitch)
                ea.append(idx[:-1])
                root, stem = (idx[0], idx[-1]) if x[0] == 0.0 else (idx[-1], idx[0])
                roots.append(root)
                stems.append(stem)
                nn += n_el + 1
        self.x0, self.y0 = np.concatenate(xs), np.concatenate(ys)
        self.ea = np.concatenate(ea)
        self.eb = self.ea + 1
        self._mesh()
        fixed = np.array([3 * r + j for r in roots for j in range(3)])
        self.sl = np.array([3 * s + j for s in stems for j in range(3)])
        self.ind = np.setdiff1d(np.arange(self.ndof), np.concatenate([fixed, self.sl]))
        A, self.pv = np.zeros((len(self.sl), 2)), np.zeros(len(self.sl))
        for m, s in enumerate(stems):
            rx, ry = self.x0[s] - l / 2, self.y0[s] - h
            A[3 * m] = (1.0, -ry)
            A[3 * m + 1] = (0.0, rx - push_off)
            A[3 * m + 2] = (0.0, 1.0)
            self.pv[3 * m + 1] = 1.0
        self.A = A[:, [0, 1] if tilt else [0]]
        self.ni = len(self.ind)
        self.nz = self.ni + self.A.shape[1]

    def full(self, z, v):
        q = np.zeros(self.ndof)
        q[self.ind] = z[:self.ni]
        q[self.sl] = self.A @ z[self.ni:] + self.pv * v
        return q

    def reduced(self, z, v, need_k=True):
        """Energy gradient and Hessian in the ladder's own coordinates z."""
        f, k = self.force_stiffness(self.full(z, v), need_k)
        g = np.concatenate([f[self.ind], self.A.T @ f[self.sl]])
        if not need_k:
            return g, None
        kis = k[np.ix_(self.ind, self.sl)] @ self.A
        kss = self.A.T @ k[np.ix_(self.sl, self.sl)] @ self.A
        return g, np.block([[k[np.ix_(self.ind, self.ind)], kis], [kis.T, kss]])

    def solve_z(self, z, v, tol=1e-8, maxit=200):
        """HalfArch.solve in the ladder's coordinates."""
        en = lambda zz: self.energy(self.full(zz, v))
        for _ in range(maxit):
            g, H = self.reduced(z, v)
            rn = np.linalg.norm(g)
            try:
                cf = cho_factor(H)
            except LinAlgError:
                _, w = eigh(H, subset_by_index=[0, 0])
                dv = w[:, 0] if g @ w[:, 0] <= 0 else -w[:, 0]
                ub, a, best = en(z), 1e-4 * self.h, 0.0
                while a < 0.5 * self.h:
                    un = en(z + a * dv)
                    if un < ub:
                        ub, best = un, a
                        a *= 2.0
                    else:
                        break
                z = z + (best if best > 0 else 1e-4 * self.h) * dv
                continue
            if rn < tol:
                return z, True
            dz = -cho_solve(cf, g)
            u0, gd, a = en(z), g @ dz, 1.0
            while True:
                zn = z + a * dz
                if en(zn) <= u0 + 1e-4 * a * gd + 1e-13 * abs(u0):
                    break
                if np.linalg.norm(self.reduced(zn, v, False)[0]) < rn:
                    break
                a *= 0.5
                if a < 1e-9:
                    break
            z = zn
        return z, False

    def sweep(self, d0, d1, step=LADDER_STEP):
        """Move the stem from d0 (a little below its printed position, so the closed rest is a crossing) to d1.
        Rows: travel, force of all arches, largest curvature, tilt (rad), converged."""
        z = np.zeros(self.nz)
        rows = []
        for d in np.linspace(d0, d1, int(math.ceil((d1 - d0) / step)) + 1):
            z, ok = self.solve_z(z, -d)
            q = self.full(z, -d)
            f, _ = self.force_stiffness(q, False)
            M1, M2 = self._kin(q)[7:9]
            kap = max(np.max(np.abs(M1)), np.max(np.abs(M2))) / self.EI
            rows.append((d, -(self.pv @ f[self.sl]), kap, z[-1] if self.A.shape[1] == 2 else 0.0, float(ok)))
        return np.array(rows)


# ---------------------------------------------------------------------------
# The design file's model, function for function ("Snap-arch model" in privacy-dog-tag.scad)
# ---------------------------------------------------------------------------
class DoorModel:
    """arch_* and door_* of privacy-dog-tag.scad. Strains are fractions, as there; e is the pad error per side."""

    def __init__(self, n, l, h, t, depth, E, c, twist=1.0):
        self.n, self.l, self.h, self.t, self.depth, self.E, self.c, self.twist = n, l, h, t, depth, E, c, twist

    def x(self):                                              # arch_x()
        return self.c / self.l

    def hp(self, e, h=None):                                  # arch_hp(e, h)
        h = self.h if h is None else h
        return math.sqrt(max(1 + 8 * self.l * e / (PI * PI * h * h), 1e-12))

    def e_of_hp(self, hp):                                    # arch_e(hp): the pad error that gives hp
        return PI * PI * self.h * self.h * (hp * hp - 1) / (8 * self.l)

    def rho(self, e, h=None):                                 # arch_rho(e, h)
        h = self.h if h is None else h
        return math.sqrt(max(self.hp(e, h) ** 2 - 4.42829 * (self.t / h) ** 2, 0))

    def park_at(self, e, h):                                  # arch_park(e, h)
        r = self.rho(e, h)
        return h * (1 + (self.hp(e, h) + r) / 2 + self.x() * (-3.03671 + 1.31256 * r) - 0.0015)

    def rise_for(self, d):                                    # arch_rise_for(d)
        h = 0.0
        for i in range(40):
            g = d / 1.86 if i == 0 else h
            h = g * d / self.park_at(0, g)
        return h

    def K(self):                                              # arch_K()
        return PI**4 * self.E * self.depth * self.t**3 / 12 / self.l**3

    def A(self):                                              # arch_A()
        return 0.90837 + 1.24349 * self.x()

    def f_open(self, e):                                      # door_f_open(e)
        return self.n * self.K() * self.h * (self.A() * 6 * self.rho(e) + 2 * (0.80118 - 4.39197 * self.x()))

    def f_close(self, e):                                     # door_f_close(e)
        return self.n * self.K() * self.h * (self.A() * 6 * self.rho(e) - 2 * (1.10994 + 10.33796 * self.x()))

    def park(self, e):                                        # door_park(e)
        return self.park_at(e, self.h)

    def flip(self, e):                                        # door_flip(e)
        hp = self.hp(e)
        return self.h * (1 + hp / 3 + self.x() * (7.45932 - 7.69408 * hp))

    def rest(self, e):                                        # door_rest(e)
        u = 1 - self.hp(e)
        return self.h * (-0.00903 * self.x() + 0.96833 * u - 0.26938 * self.x() * u)

    def s0(self):                                             # arch_s0()
        return (2 * PI / self.l) ** 2 * self.h * self.t / 2

    def strain(self, e):                                      # door_strain(e), twist included
        hp = self.hp(e)
        C = hp * hp / 4 - 4 / 3 * (self.t / self.h) ** 2
        return self.twist * self.s0() * (1.03464 * (hp / 2 + math.sqrt(5 * max(C, 0))) + 0.61167 * (1 - hp))

    def rest_strain(self, e):                                 # door_rest_strain(e)
        hp, pk = self.hp(e), self.park(e) / self.h
        return self.s0() * (0.97695 * pk / 2 + 1.83416 * self.x() * pk + 0.13871 * (1 - hp))

    def window(self, hold_min, strain_max, rest_max, s_see, s_max):
        """pad_lo, pad_hi and what sets each, as the design file solves them (limits as fractions for strain)."""
        lo, hi = self.e_of_hp(0.61), self.e_of_hp(1.28)      # the fitted hp range, as pad_e_lo / pad_e_hi
        w = dict(lo_hold=pad_solve(self.f_close, hold_min, lo, hi), lo_see=pad_solve(self.park, s_see + 0.2, lo, hi),
                 hi_strain=pad_solve(self.strain, strain_max, lo, hi), hi_rest=pad_solve(self.rest_strain, rest_max, lo, hi),
                 hi_stop=pad_solve(self.park, s_max - 0.1, lo, hi))
        w['lo'] = max(w['lo_hold'], w['lo_see'])
        w['hi'] = min(w['hi_strain'], w['hi_rest'], w['hi_stop'])
        ends = "the end of the model's fitted range"
        w['lo_by'] = ends if w['lo'] <= lo else "the hold-open force" if w['lo_hold'] >= w['lo_see'] else "where it parks"
        w['hi_by'] = (ends if w['hi'] >= hi else "the mid-snap strain" if w['hi'] == w['hi_strain'] else
                      "the parked strain" if w['hi'] == w['hi_rest'] else "the stop")
        return w


def pad_solve(f, v, lo, hi):
    """pad_solve of the design file: the pad error at which f (rising with e) reaches v, by 40 bisections
    of lo .. hi (the design file searches pad_e_lo .. pad_e_hi, the pad errors that make hp 0.61 and 1.28,
    where its model was fitted); an end of that range if it never does."""
    i = 0
    while True:
        if f(lo) >= v:
            return lo
        if f(hi) <= v:
            return hi
        if i >= 40:
            return (lo + hi) / 2
        m = (lo + hi) / 2
        if f(m) >= v:
            hi = m
        else:
            lo = m
        i += 1


def point_pushed(n, l, h, t, depth, E):
    """Qiu, Lang and Slocum's arch pushed at a point, no stem (strains in %)."""
    s = math.sqrt(1 - 16 / (3 * (h / t) ** 2))
    nkh = n * PI**4 * E * depth * t**3 / 12 / l**3 * h
    park = h * (1 + (1 + s) / 2)
    return dict(open=nkh * (6 * s + 2), close=nkh * (6 * s - 2), park=park, flip=4 * h / 3,
                peak=100 * (2 * PI / l) ** 2 * (h / 2 + math.sqrt(5 * (h * h / 4 - 4 / 3 * t * t))) * t / 2,
                parked=100 * (2 * PI / l) ** 2 * (park / 2) * t / 2)


# ---------------------------------------------------------------------------
# The design's echo
# ---------------------------------------------------------------------------
NUM = r"(-?(?:nan|inf|\d+(?:\.\d+)?(?:e[-+]?\d+)?))"
ECHO_LINES = (
    ("door", r"\[privacy-dog-tag\] door: ",
     r"\[privacy-dog-tag\] door: {N} arches, span {N}, rise {N}, t {N}, depth {N}, stem {N}, pitch {N}, E {N} \(rise/t {N}\)\. "
     r"Push to open {N} N; takes over at {N} mm; parks at {N} mm \(digits clear from {N}, hard stop at {N}\); push to close {N} N",
     ("n", "l", "h", "t", "depth", "c", "pitch", "E", "Q", "f_open", "flip", "park", "s_see", "s_max", "f_close")),
    ("pad fit", r"\[privacy-dog-tag\] pad fit: ",
     r"\[privacy-dog-tag\] pad fit: works from {N} to {N} mm per side \(limits: hold-open {N} N, strain {N} % mid-snap / {N} % parked; "
     r"loose end set by (the hold-open force|where it parks|the end of the model's fitted range), tight end by (the mid-snap strain|the parked strain|the stop|the end of the model's fitted range)\)\. "
     r"Loose end: open {N} N, close {N} N, parks at {N}; shut, it settles {N} mm from where it was printed\. "
     r"Tight end: open {N} N, close {N} N, parks at {N}; shut, it settles {N} mm \(its down-stop is at {N}\)",
     ("pad_lo", "pad_hi", "hold_min", "strain_max", "rest_max", "lo_by", "hi_by", "lo_open", "lo_close", "lo_park", "lo_rest",
      "hi_open", "hi_close", "hi_park", "hi_rest", "down_stop")),
    ("strain", r"\[privacy-dog-tag\] arch bending strain: ",
     r"\[privacy-dog-tag\] arch bending strain: {N} % peak mid-snap, {N} % parked open, {N} closed; "
     r"at the tight end of the pad fit {N} % / {N} % \(twist factor {N}\)",
     ("peak", "parked", "closed", "peak_hi", "parked_hi", "twist")),
)


def read_echo(path):
    """Every FE input and every claimed number from an OpenSCAD .echo file; exits 2 if any is missing."""
    try:
        text = open(path, encoding="utf-8").read()
    except (OSError, UnicodeDecodeError) as err:
        sys.stderr.write("arch_fe.py: cannot read %s: %s\n" % (path, err))
        sys.exit(2)
    if re.search(r"^ERROR", text, re.M):
        sys.stderr.write("arch_fe.py: the echo file holds an OpenSCAD error:\n%s\n" % text[:600])
        sys.exit(2)
    out = {}
    for name, prefix, pattern, keys in ECHO_LINES:
        line = next((ln for ln in text.splitlines() if re.search(prefix, ln)), None)
        if line is None:
            sys.stderr.write("arch_fe.py: no '%s' line in %s (expected a line containing \"%s\")\n"
                             % (name, path, prefix.replace("\\", "").strip()))
            sys.exit(2)
        m = re.search(pattern.replace("{N}", NUM), line)
        if not m:
            sys.stderr.write("arch_fe.py: the '%s' line in %s does not read as this script expects (did its wording change?):\n  %s\n"
                             % (name, path, line.strip()))
            sys.exit(2)
        for key, val in zip(keys, m.groups()):
            if key in ("lo_by", "hi_by"):
                out[key] = val
                continue
            out[key] = float(val)
            if not math.isfinite(out[key]):
                sys.stderr.write("arch_fe.py: the echo gives %s = %s (line '%s')\n" % (key, val, name))
                sys.exit(2)
    out['n'] = int(out['n'])
    return out


# ---------------------------------------------------------------------------
# Running and reporting
# ---------------------------------------------------------------------------
class Checks:
    def __init__(self):
        self.lines, self.failed = [], []

    def add(self, ok, msg):
        self.lines.append(("ok    " if ok else "FAIL  ") + msg)
        if not ok:
            self.failed.append(msg)
        return ok


RUNS = []          # every FE run: (tag, digest), for the convergence check


def fe_half(tag, l, h, t, depth, E, n, c, e=0.0, k=None, bias=0.0):
    t0 = time.time()
    a = HalfArch(l, h, t, depth, E, c=c, bias=bias, shift=e, k=k)
    hp = math.sqrt(max(1 + 8 * l * e / (PI * PI * h * h), 1e-12))
    rows = a.sweep(*sweep_range(h, hp))
    r = digest(rows[:, 0], n * rows[:, 1], rows[:, 2], rows[:, 4] > 0.5, t, h, yq=rows[:, 3])
    r['secs'] = time.time() - t0
    RUNS.append((tag, r))
    return r


def fe_ladder(tag, l, h, t, depth, E, n, c, tilt, pitch=PITCH):
    t0 = time.time()
    L = Ladder(l, h, t, depth, E, c, n, pitch=pitch, tilt=tilt)
    rows = L.sweep(-0.1 * h, h * 2.25)
    d, f, kap, th, ok = rows.T
    r = digest(d, f, kap, ok > 0.5, t, h)
    if r['conv'] and 'error' not in r and r.get('bistable'):
        r['tilt'] = float(np.max(np.abs(th[d <= r['park']])))
    r['secs'] = time.time() - t0
    RUNS.append((tag, r))
    return r


def usable(r):
    return r.get('conv') and 'error' not in r


def why_not(r):
    return r.get('error', "not bistable") if r.get('conv') else r['error']


def no_numbers(r):
    return "(no numbers: %s)" % why_not(r)


def fmt(v, f="%.3f"):
    return "-" if v is None else f % v


def window_row(tag, rest=None, op=None, op_at=None, flip=None, hold=None, hold_at=None, park=None, peak=None, parked=None):
    return ("| %-34s | %7s | %s | %s | %s | %s | %s | %s |"
            % (tag, fmt(rest, "%+.3f"), fmt(op) + ("" if op_at is None else " at %.2f" % op_at), fmt(flip),
               fmt(hold) + ("" if hold_at is None else " at %.2f" % hold_at), fmt(park), fmt(peak), fmt(parked)))


def fe_window_row(tag, r, twist):
    if not usable(r):
        return "| %-34s | %s |" % (tag, no_numbers(r))
    if not r['bistable']:
        return "| %-34s | %+.3f | %.3f at %.2f | not bistable (least push %+.3f N) |" % (tag, r['rest'], r['open'], r['open_at'], -r['hold'])
    return window_row(tag, r['rest'], r['open'], r['open_at'], r['flip'], r['hold'], r['hold_at'], r['park'],
                      twist * r['peak'], r['parked'])


SHAPE_HEAD = ("| case | push to open | takes over at | hold-open force | parks at | strain % mid-snap (stem square) / parked | "
              "mid-snap shape (quarter point, mm from the chord; + is the printed side) |\n|---|---|---|---|---|---|---|")


def shape_row(tag, r):
    if not usable(r):
        return "| %-22s | %s |" % (tag, no_numbers(r))
    if not r['bistable']:
        return "| %-22s | %.2f N at %.2f | not bistable | | | | |" % (tag, r['open'], r['open_at'])
    way = "shoulders first" if r['quarter_mid'] < 0 else "centre first"
    return ("| %-22s | %.2f N at %.2f | %.2f | %.2f N at %.2f | %.2f | %.2f / %.2f | %s (%+.2f, furthest %+.2f) |"
            % (tag, r['open'], r['open_at'], r['flip'], r['hold'], r['hold_at'], r['park'], r['peak'], r['parked'], way,
               r['quarter_mid'], r['quarter_min']))


# The range table: corners and edges of the fitted box (Q = h/t 3.5 .. 7.3, x = c/l 0.03 .. 0.08) at span 46,
# with hp from the lowest value at which the model still holds the door open with 0.5 n K h (the fit used rows
# over 0.15 n K h) up to 1.25 (the fit reached 1.28); then other spans and thicknesses. (span, t, rise, stem, hp)
RANGE = (
    (46.0, 0.80, 2.80, 1.38, (0.85, 1.0, 1.25)),     # Q 3.5, x 0.03
    (46.0, 0.80, 2.80, 3.68, (0.95, 1.1, 1.25)),     # Q 3.5, x 0.08
    (46.0, 0.38, 2.774, 1.38, (0.70, 1.0, 1.25)),    # Q 7.3, x 0.03
    (46.0, 0.38, 2.774, 3.68, (0.80, 1.0, 1.25)),    # Q 7.3, x 0.08
    (46.0, 0.80, 2.80, 2.53, (1.0,)),                # Q 3.5, x 0.055
    (46.0, 0.38, 2.774, 2.53, (1.0,)),               # Q 7.3, x 0.055
    (46.0, 0.52, 2.80, 1.38, (1.0,)),                # Q 5.4, x 0.03
    (46.0, 0.52, 2.80, 3.68, (1.0,)),                # Q 5.4, x 0.08
    (46.0, 0.52, 2.80, 2.53, (0.80, 1.0, 1.25)),     # Q 5.4, x 0.055
    (40.5, 0.45, 2.80, 2.75, (1.0,)),                # Q 6.2, x 0.068
    (54.0, 0.60, 2.80, 2.75, (0.90,)),               # Q 4.7, x 0.051
    (64.0, 0.70, 2.80, 2.75, (1.15,)),               # Q 4.0, x 0.043
    (64.0, 0.80, 2.80, 2.75, (0.90,)),               # Q 3.5, x 0.043
    (40.5, 0.42, 3.00, 2.75, (1.20,)),               # Q 7.1, x 0.068
)
RANGE_TOL = dict(open=0.03, close=0.12, park=0.06, strain=0.06)   # rel, n K h, h, rel


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0], formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--quick', action='store_true', help="as drawn and the pad-fit window only")
    ap.add_argument('--echo', metavar='FILE', help="read every input and claimed number from an OpenSCAD .echo file")
    a = ap.parse_args()
    T0 = time.time()
    D = read_echo(a.echo) if a.echo else dict(DESIGN)
    geo = dict(l=D['l'], t=D['t'], depth=D['depth'], E=D['E'], n=D['n'], c=D['c'])
    tw = D['twist']
    M = DoorModel(D['n'], D['l'], D['h'], D['t'], D['depth'], D['E'], D['c'], twist=tw)
    W = M.window(D['hold_min'], D['strain_max'] / 100, D['rest_max'] / 100, D['s_see'], D['s_max'])
    ck = Checks()
    print("arch: %d arches, span %g, rise %g, thickness %g, depth %g, stem %g wide, E %g MPa (rise/t %.3f, stem/span %.4f); "
          "arch_twist %g; source: %s\n" % (D['n'], D['l'], D['h'], D['t'], D['depth'], D['c'], D['E'], D['h'] / D['t'],
                                            D['c'] / D['l'], tw, a.echo or "DESIGN defaults"))

    # -- the mirror against the echo ----------------------------------------------------------------------
    rest_open = math.sqrt((D['s_see'] ** 2 + D['s_max'] ** 2) / 2)
    lo, hi = W['lo'], W['hi']
    mirror = (("rise drawn for rest_open %.4f" % rest_open, M.rise_for(rest_open), D['h']),
              ("push to open", M.f_open(0), D['f_open']), ("takes over at", M.flip(0), D['flip']),
              ("parks at", M.park(0), D['park']), ("push to close", M.f_close(0), D['f_close']),
              ("pad_lo", lo, D['pad_lo']), ("pad_hi", hi, D['pad_hi']),
              ("loose end: open", M.f_open(lo), D['lo_open']), ("loose end: close", M.f_close(lo), D['lo_close']),
              ("loose end: parks at", M.park(lo), D['lo_park']), ("loose end: settles", M.rest(lo), D['lo_rest']),
              ("tight end: open", M.f_open(hi), D['hi_open']), ("tight end: close", M.f_close(hi), D['hi_close']),
              ("tight end: parks at", M.park(hi), D['hi_park']), ("tight end: settles", M.rest(hi), D['hi_rest']),
              ("strain mid-snap, %", 100 * M.strain(0), D['peak']), ("strain parked, %", 100 * M.rest_strain(0), D['parked']),
              ("tight end: strain mid-snap, %", 100 * M.strain(hi), D['peak_hi']),
              ("tight end: strain parked, %", 100 * M.rest_strain(hi), D['parked_hi']))
    off = [(nm, mv, ev) for nm, mv, ev in mirror if abs(mv - ev) > max(2e-5 * abs(ev), 2e-6)]
    ck.add(not off, "this script's copy of the design file's model reproduces its echo (%d numbers to 6 digits)%s"
           % (len(mirror), "" if not off else ": " + "; ".join("%s %.6g, echo %.6g" % o for o in off)))
    ck.add(W['lo_by'] == D['lo_by'] and W['hi_by'] == D['hi_by'],
           "the copy finds the same limits at the ends of the pad fit (loose end: %s, tight end: %s; echo: %s, %s)"
           % (W['lo_by'], W['hi_by'], D['lo_by'], D['hi_by']))

    # -- (a) as drawn ---------------------------------------------------------------------------------------
    print("## As drawn (line-to-line pad fit, rigid walls)\n")
    pp = point_pushed(D['n'], D['l'], D['h'], D['t'], D['depth'], D['E'])
    nom = fe_half("as drawn", h=D['h'], **geo)
    fe_ok = usable(nom) and nom['bistable']
    print("| | point-pushed arch (closed form) | the design file's model (this script's copy) | design file echo | finite elements |")
    print("|---|---|---|---|---|")
    table = (("push to open, N", pp['open'], M.f_open(0), D['f_open'], 'open', 1.0),
             ("takes over at, mm", pp['flip'], M.flip(0), D['flip'], 'flip', 1.0),
             ("parks at, mm", pp['park'], M.park(0), D['park'], 'park', 1.0),
             ("hold-open force, N", pp['close'], M.f_close(0), D['f_close'], 'hold', 1.0),
             ("strain mid-snap, stem square, %", pp['peak'], 100 * M.strain(0) / tw, D['peak'] / tw, 'peak', 1.0),
             ("strain mid-snap x arch_twist, %", None, 100 * M.strain(0), D['peak'], 'peak', tw),
             ("strain parked, %", pp['parked'], 100 * M.rest_strain(0), D['parked'], 'parked', 1.0))
    for label, p, m, e, key, mul in table:
        print("| %-32s | %s | %.3f | %.3f | %s |" % (label, fmt(p), m, e, fmt(mul * nom[key]) if fe_ok else "-"))
    if not fe_ok:
        print("\nFinite elements: no numbers, the run %s." % why_not(nom))
    print("\n(%.1f s)\n" % nom['secs'])

    if not usable(nom) or not nom['bistable']:
        ck.add(False, "as drawn: cannot compare the echo with the finite elements: the run %s" % why_not(nom))
    else:
        err = abs(D['f_open'] - nom['open']) / nom['open']
        ck.add(err <= 0.03, "as drawn, push to open: echo %.3f N, FE %.3f N (%.1f %%, limit 3 %%)" % (D['f_open'], nom['open'], 100 * err))
        err, lim = abs(D['f_close'] - nom['hold']), max(0.05, 0.08 * nom['hold'])
        ck.add(err <= lim, "as drawn, hold-open force: echo %.3f N, FE %.3f N (off %.3f N, limit %.3f N)" % (D['f_close'], nom['hold'], err, lim))
        err = abs(D['park'] - nom['park'])
        ck.add(err <= 0.06, "as drawn, parks at: echo %.3f mm, FE %.3f mm (off %.3f mm, limit 0.06)" % (D['park'], nom['park'], err))
        err = abs(D['peak'] - tw * nom['peak']) / (tw * nom['peak'])
        ck.add(err <= 0.05, "as drawn, strain mid-snap: echo %.3f %%, FE %.3f %% x %g = %.3f %% (%.1f %% off, limit 5 %%)"
               % (D['peak'], nom['peak'], tw, tw * nom['peak'], 100 * err))
        err = abs(D['parked'] - nom['parked']) / nom['parked']
        ck.add(err <= 0.05, "as drawn, strain parked: echo %.3f %%, FE %.3f %% (%.1f %% off, limit 5 %%)" % (D['parked'], nom['parked'], 100 * err))
        ck.add(nom['quarter_mid'] < 0, "as drawn the arches snap shoulders first (quarter point %+.3f mm from the chord mid-snap; "
               "the clearance above the top arch is sized for that)" % nom['quarter_mid'])

    # -- (b) the pad-fit window -----------------------------------------------------------------------------
    print("## The pad-fit window (pad error per side; + = the pads print proud)\n")
    print("Finite elements in the printed frame, rigid walls and %g N/mm walls behind each pad, beside the design file's "
          "model and its echo. Travel in mm from where the stem was printed; strain mid-snap includes arch_twist %g.\n" % (WALL_K, tw))
    print("| case | closed rest | push to open, N | takes over at | hold-open force, N | parks at | strain mid-snap x twist, % | strain parked, % |")
    print("|---|---|---|---|---|---|---|---|")
    win = {}
    for name, e in (("pad_lo", D['pad_lo']), ("line to line", 0.0), ("pad_hi", D['pad_hi'])):
        lab = name if e == 0.0 else "%s %+.4f" % (name, e)
        rig = nom if e == 0.0 else fe_half("pad error %+.4f, rigid walls" % e, h=D['h'], e=e, **geo)
        spr = fe_half("pad error %+.4f, %g N/mm walls" % (e, WALL_K), h=D['h'], e=e, k=WALL_K, **geo)
        win[name] = (rig, spr)
        print(fe_window_row("%s: FE, rigid walls" % lab, rig, tw))
        print(fe_window_row("%s: FE, %g N/mm walls" % (lab, WALL_K), spr, tw))
        print(window_row("%s: model" % lab, M.rest(e), M.f_open(e), None, M.flip(e), M.f_close(e), None, M.park(e),
                         100 * M.strain(e), 100 * M.rest_strain(e)))
        if name == "pad_lo":
            print(window_row("%s: echo" % lab, D['lo_rest'], D['lo_open'], None, None, D['lo_close'], None, D['lo_park']))
        elif e == 0.0:
            print(window_row("%s: echo" % lab, None, D['f_open'], None, D['flip'], D['f_close'], None, D['park'], D['peak'], D['parked']))
        else:
            print(window_row("%s: echo" % lab, D['hi_rest'], D['hi_open'], None, None, D['hi_close'], None, D['hi_park'],
                             D['peak_hi'], D['parked_hi']))
    print("\nLimits: hold-open at least %g N, park at least s_see + 0.2 = %g and at most s_max - 0.1 = %g mm, strain at most "
          "%g %% mid-snap and %g %% parked. (%.1f s)\n" % (D['hold_min'], D['s_see'] + 0.2, D['s_max'] - 0.1, D['strain_max'],
                                                          D['rest_max'], sum(r['secs'] for p in win.values() for r in p)))

    rig0, spr0 = win['line to line']
    if all(usable(r) and r['bistable'] for r in (rig0, spr0)):
        print("With %g N/mm walls, line to line: push to open %+.1f %%, hold-open force %+.1f %%, park %+.3f mm against rigid walls.\n"
              % (WALL_K, 100 * (spr0['open'] / rig0['open'] - 1), 100 * (spr0['hold'] / rig0['hold'] - 1), spr0['park'] - rig0['park']))

    lo_r, lo_s = win['pad_lo']
    hi_r = win['pad_hi'][0]
    if not (usable(lo_r) and lo_r['bistable']):
        ck.add(False, "loose end (pad_lo %+.4f, rigid walls): the run %s" % (D['pad_lo'], why_not(lo_r)))
    else:
        ck.add(lo_r['hold'] >= 0.93 * D['hold_min'], "loose end, hold-open force: FE %.3f N, at least 0.93 x %g = %.3f N"
               % (lo_r['hold'], D['hold_min'], 0.93 * D['hold_min']))
        ck.add(lo_r['park'] >= D['s_see'] + 0.2 - 0.06, "loose end, parks at: FE %.3f mm, at least s_see + 0.2 - 0.06 = %.3f mm"
               % (lo_r['park'], D['s_see'] + 0.14))
    if not usable(lo_s):
        ck.add(False, "loose end with %g N/mm walls: the run %s" % (WALL_K, why_not(lo_s)))
    else:
        ck.add(lo_s['bistable'], "loose end with %g N/mm walls the door is still bistable (hold-open %.3f N)" % (WALL_K, lo_s['hold']))
    if not (usable(hi_r) and hi_r['bistable']):
        ck.add(False, "tight end (pad_hi %+.4f, rigid walls): the run %s" % (D['pad_hi'], why_not(hi_r)))
    else:
        ck.add(tw * hi_r['peak'] <= 1.05 * D['strain_max'], "tight end, strain mid-snap: FE %.3f %% x %g = %.3f %%, at most 1.05 x %g = %.3f %%"
               % (hi_r['peak'], tw, tw * hi_r['peak'], D['strain_max'], 1.05 * D['strain_max']))
        ck.add(hi_r['parked'] <= D['rest_max'], "tight end, strain parked: FE %.3f %%, at most %g %%" % (hi_r['parked'], D['rest_max']))
        ck.add(hi_r['park'] <= D['s_max'] - 0.1 + 0.06, "tight end, parks at: FE %.3f mm, at most s_max - 0.1 + 0.06 = %.3f mm"
               % (hi_r['park'], D['s_max'] - 0.04))

    if not a.quick:
        # -- (c) twist --------------------------------------------------------------------------------------
        print("## The stem tipping (arch_twist)\n")
        print("All %d arches, both halves, on one rigid stem pushed %.2f mm off its axis (pitch %g, %d elements per half, "
              "%.2f mm steps): peak strain up to the park with the stem free to tip and with the tip blocked.\n"
              % (D['n'], PUSH_OFF, D['pitch'], LADDER_EL, LADDER_STEP))
        print("| case | rise | strain mid-snap, free to tip, % | tip blocked, % | ratio | largest tip | arch_twist |")
        print("|---|---|---|---|---|---|---|")
        t_lad = time.time()
        for tag, h in (("line-to-line fit", D['h']), ("tight end (pad_hi %+.4f)" % D['pad_hi'], D['h'] * M.hp(D['pad_hi']))):
            fr = fe_ladder("ladder, %s, free to tip" % tag, D['l'], h, D['t'], D['depth'], D['E'], D['n'], D['c'], tilt=True,
                           pitch=D['pitch'])
            bl = fe_ladder("ladder, %s, tip blocked" % tag, D['l'], h, D['t'], D['depth'], D['E'], D['n'], D['c'], tilt=False,
                           pitch=D['pitch'])
            if usable(fr) and usable(bl) and fr.get('bistable') and bl.get('bistable'):
                ratio = fr['peak'] / bl['peak']
                print("| %s | %.4f | %.3f | %.3f | %.3f | %.2f deg | %g |" % (tag, h, fr['peak'], bl['peak'], ratio, math.degrees(fr['tilt']), tw))
                ck.add(ratio <= tw + 0.02, "twist, %s: free/blocked strain %.3f / %.3f = %.3f, at most arch_twist + 0.02 = %.2f"
                       % (tag, fr['peak'], bl['peak'], ratio, tw + 0.02))
            else:
                bad = [why_not(r) for r in (fr, bl) if not (usable(r) and r.get('bistable'))]
                print("| %s | %.4f | (no numbers: %s) |" % (tag, h, "; ".join(bad)))
                ck.add(False, "twist, %s: the ladder run %s" % (tag, "; ".join(bad)))
        print("\n(%.1f s)\n" % (time.time() - t_lad))

        # -- (d) shape bias ---------------------------------------------------------------------------------
        print("## A printed shape bias (arch_bias in the design file; + pulls the quarter points toward the chord)\n")
        print("Decision 7 in NOTES.md rests on this table: which way the arches snap, and what a deliberate bias would cost.\n")
        print(SHAPE_HEAD)
        t_b = time.time()
        for b in (0.08, 0.04, 0.03, 0.0, -0.02, -0.03, -0.04, -0.05, -0.06, -0.08, -0.12):
            r = nom if b == 0.0 else fe_half("bias %+.2f" % b, h=D['h'], bias=b, **geo)
            print(shape_row("bias %+.2f" % b, r))
            if abs(b) == 0.03:
                if usable(r) and r['bistable']:
                    ck.add(r['quarter_mid'] < 0, "a %+.2f mm shape error leaves the arches snapping shoulders first (quarter point %+.3f mm)"
                           % (b, r['quarter_mid']))
                else:
                    ck.add(False, "a %+.2f mm shape error: the run %s" % (b, why_not(r)))
        print("\n(%.1f s)\n" % (time.time() - t_b))

        # -- (e) range ----------------------------------------------------------------------------------------
        print("## The design file's model over the range it was fitted to\n")
        print("Finite elements (rigid walls, printed frame) against the model; %d arches, depth %g, E %g. Tolerances: open %g %%, "
              "close %g n K h, park %g h, strains %g %% (mid-snap strain with the stem square).\n"
              % (D['n'], D['depth'], D['E'], 100 * RANGE_TOL['open'], RANGE_TOL['close'], RANGE_TOL['park'], 100 * RANGE_TOL['strain']))
        print("| span | t | rise | stem | Q | x | hp | pad error | push to open: FE, model | hold-open: FE, model (n K h off) | "
              "parks at: FE, model (h off) | strain mid-snap: FE, model | strain parked: FE, model | |")
        print("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
        t_r = time.time()
        for (l, t, h, c, hps) in RANGE:
            g = dict(geo, l=l, t=t, c=c)
            mm = DoorModel(D['n'], l, h, t, D['depth'], D['E'], c)
            nkh = D['n'] * mm.K() * h
            for hp in hps:
                e = (hp * hp - 1) * PI**2 * h * h / (8 * l)
                tag = "range: span %g, t %g, rise %g, stem %g, hp %.2f" % (l, t, h, c, hp)
                r = fe_half(tag, h=h, e=e, **g)
                head = "| %g | %g | %g | %g | %.2f | %.3f | %.2f | %+.4f |" % (l, t, h, c, h / t, c / l, hp, e)
                if not (usable(r) and r['bistable']):
                    print(head + " %s |" % no_numbers(r))
                    ck.add(False, "%s: the run %s" % (tag, why_not(r)))
                    continue
                m = dict(open=mm.f_open(e), hold=mm.f_close(e), park=mm.park(e), peak=100 * mm.strain(e), parked=100 * mm.rest_strain(e))
                errs = dict(open=abs(m['open'] - r['open']) / r['open'], hold=abs(m['hold'] - r['hold']) / nkh,
                            park=abs(m['park'] - r['park']) / h, peak=abs(m['peak'] - r['peak']) / r['peak'],
                            parked=abs(m['parked'] - r['parked']) / r['parked'])
                lims = dict(open=RANGE_TOL['open'], hold=RANGE_TOL['close'], park=RANGE_TOL['park'], peak=RANGE_TOL['strain'],
                            parked=RANGE_TOL['strain'])
                over = [k for k in errs if errs[k] > lims[k]]
                print(head + " %.3f, %.3f | %.3f, %.3f (%.3f) | %.3f, %.3f (%.3f) | %.3f, %.3f | %.3f, %.3f | %s |"
                      % (r['open'], m['open'], r['hold'], m['hold'], errs['hold'], r['park'], m['park'], errs['park'],
                         r['peak'], m['peak'], r['parked'], m['parked'], "ok" if not over else "OFF: " + ", ".join(over)))
                ck.add(not over, "%s: %s" % (tag, "within tolerance" if not over else "; ".join(
                    "%s off by %s (limit %s)" % (k, ("%.1f %%" % (100 * errs[k])) if k in ('open', 'peak', 'parked') else
                                                 ("%.3f %s" % (errs[k], "n K h" if k == 'hold' else "h")),
                                                 ("%g %%" % (100 * lims[k])) if k in ('open', 'peak', 'parked') else
                                                 ("%g %s" % (lims[k], "n K h" if k == 'hold' else "h"))) for k in over)))
        print("\n(%.1f s)\n" % (time.time() - t_r))

    # -- convergence, then the verdict ------------------------------------------------------------------------
    unconv = [tag for tag, r in RUNS if not r.get('conv')]
    ck.add(not unconv, "every finite-element run converged (%d runs)%s" % (len(RUNS), "" if not unconv else ": not " + "; ".join(unconv)))
    print("## Checks\n")
    print("\n".join(ck.lines))
    print("\n%d finite-element runs, %.1f s in all%s." % (len(RUNS), time.time() - T0, " (--quick)" if a.quick else ""))
    if ck.failed:
        print("\nDISAGREES with the design file (%d of %d checks failed):\n  %s" % (len(ck.failed), len(ck.lines), "\n  ".join(ck.failed)))
        return 1
    print("\nThe design file's door numbers agree with the finite elements (%d checks)." % len(ck.lines))
    return 0


if __name__ == "__main__":
    sys.exit(main())
