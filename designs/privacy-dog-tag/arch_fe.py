#!/usr/bin/env python3
"""arch_fe.py - finite-element check of the snap door's arches (privacy-dog-tag).

The design file sizes its snap arches with a closed-form model (Qiu, Lang and
Slocum 2004) and then corrects it for one thing that model leaves out: the
middle of every arch is part of a rigid stem. The correction factors in
privacy-dog-tag.scad (search for "stem_c") were fitted to this script, and
decision 7 in NOTES.md (why the arches carry no shape bias) rests on it too.
Run it again after changing the door:

    python3 designs/privacy-dog-tag/arch_fe.py            # every table, about two minutes
    python3 designs/privacy-dog-tag/arch_fe.py --quick    # the nominal row and the comparison only
    python3 designs/privacy-dog-tag/arch_fe.py --echo build/tag.echo
        # take span, rise, thickness, arch count and the forces from the file
        # that  openscad -o build/tag.echo designs/privacy-dog-tag/privacy-dog-tag.scad  writes

It exits 1 if the design file's own numbers (push to open, push to close,
parking position, strains) are further from the finite-element result than the
tolerances at the bottom of this file. Needs numpy and scipy. Not run by CI.

The model: half of one clamped-clamped cosine arch as geometrically exact 2D
beam elements (co-rotational Euler-Bernoulli), clamped at its root and to the
stem, the stem moved in steps. Symmetry about the stem is what suppresses the
antisymmetric mode, as the stem does in the part. At each step the stable
equilibrium is found by minimising the strain energy, so the path cannot
follow an unstable branch by accident. It is elastic and quasi-static: no
fillets, no stress concentration, no creep, no friction. Units: mm, N, MPa.

Shape of the unloaded arch, x from the root:
    y = h/2 * (1 - cos(2 pi x / l)) - bias * (1 - cos(4 pi x / l))
A positive bias pulls the quarter points toward the chord, the same sign as
arch_bias in the design file.
"""
import argparse
import re
import sys

import numpy as np
from scipy.linalg import LinAlgError, cho_factor, cho_solve, eigh

PI = np.pi

# The design's defaults (what privacy-dog-tag.scad echoes). --echo replaces them.
DESIGN = dict(l=42.0, h=2.76959, t=0.45, depth=1.6, E=2000.0, n=4, c=2.75,
              s_see=4.3, s_max=5.9,
              f_open=2.3498, f_close=0.702798, park=5.16236, flip=3.62932,
              peak=2.20691, rest=1.56638, peak_tight=2.54199)


class HalfArch:
    """Half an arch, root at x = 0, clamped to the stem at x = l/2 - c/2."""

    def __init__(self, l, h, t, depth, E, c=0.0, bias=0.0, n_el=80):
        self.l, self.h, self.t = l, h, t
        self.EA = E * depth * t
        self.EI = E * depth * t**3 / 12.0
        self.x0 = np.linspace(0.0, l / 2.0 - c / 2.0, n_el + 1)
        self.y0 = h / 2.0 * (1 - np.cos(2 * PI * self.x0 / l)) - bias * (1 - np.cos(4 * PI * self.x0 / l))
        self.n = n_el + 1
        self.ndof = 3 * self.n
        self.l0 = np.hypot(np.diff(self.x0), np.diff(self.y0))
        self.b0 = np.arctan2(np.diff(self.y0), np.diff(self.x0))
        e = np.arange(n_el)
        self.edof = np.stack([3 * e, 3 * e + 1, 3 * e + 2, 3 * e + 3, 3 * e + 4, 3 * e + 5], axis=1)
        last = 3 * (self.n - 1)
        fixed = np.array([0, 1, 2, last, last + 1, last + 2])    # root clamped; stem end: no x, no rotation, y prescribed
        self.free = np.setdiff1d(np.arange(self.ndof), fixed)
        self.vdof = last + 1
        self.iq = int(np.argmin(np.abs(self.x0 - l / 4.0)))      # node nearest the quarter point

    def _kin(self, q):
        qe = q[self.edof]
        dx = (self.x0[1:] + qe[:, 3]) - (self.x0[:-1] + qe[:, 0])
        dy = (self.y0[1:] + qe[:, 4]) - (self.y0[:-1] + qe[:, 1])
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
        return float(np.sum(0.5 * self.EA * ul**2 / self.l0 + 2 * self.EI / self.l0 * (t1**2 + t1 * t2 + t2**2)))

    def force_stiffness(self, q, need_k=True):
        ln, c, s, ul, t1, t2, N, M1, M2 = self._kin(q)
        z0, o1 = np.zeros(len(ln)), np.ones(len(ln))
        r = np.stack([-c, -s, z0, c, s, z0], axis=1)
        z = np.stack([s, -c, z0, -s, c, z0], axis=1)
        b2 = -z / ln[:, None] + np.stack([z0, z0, o1, z0, z0, z0], axis=1)
        b3 = -z / ln[:, None] + np.stack([z0, z0, z0, z0, z0, o1], axis=1)
        f = np.zeros(self.ndof)
        np.add.at(f, self.edof, r * N[:, None] + b2 * M1[:, None] + b3 * M2[:, None])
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

    def run(self, d_max=None, n_steps=430):
        """Push the stem from 0 to d_max. Returns rows of
        (travel, force of the whole arch, largest curvature, quarter-point y, converged)."""
        ds = np.linspace(0.0, d_max if d_max is not None else 2.15 * self.h, n_steps + 1)
        q = np.zeros(self.ndof)
        rows = []
        for d in ds:
            q[self.vdof] = -d
            q, ok = self.solve(q)
            f, _ = self.force_stiffness(q, False)
            M1, M2 = self._kin(q)[7:9]
            kap = max(np.max(np.abs(M1)), np.max(np.abs(M2))) / self.EI
            rows.append((d, -2.0 * f[self.vdof], kap, self.y0[self.iq] + q[3 * self.iq + 1], float(ok)))
        return np.array(rows)


def analyse(l, h, t, depth, E, n, c, bias=0.0, n_el=80, n_steps=430):
    """One arch through its whole stroke, reported for n arches."""
    rows = HalfArch(l, h, t, depth, E, c=c, bias=bias, n_el=n_el).run(n_steps=n_steps)
    d, f, kap, yq = rows[:, 0], rows[:, 1], rows[:, 2], rows[:, 3]
    it = int(np.argmax(f[: len(f) // 2]))
    ib = int(np.argmin(f))
    out = dict(open=n * f[it], open_at=d[it], converged=bool(np.all(rows[:, 4] > 0.5)),
               quarter_mid=float(np.interp(h, d, yq)), quarter_min=float(yq.min()), quarter_max=float(yq.max()),
               bistable=bool(f[ib] < 0))
    if not out['bistable']:
        return out
    j = it
    while j < ib and f[j] > 0:
        j += 1
    out['flip'] = d[j - 1] - f[j - 1] * (d[j] - d[j - 1]) / (f[j] - f[j - 1])
    j = ib
    while j < len(f) - 1 and f[j] < 0:
        j += 1
    out['park'] = d[j - 1] - f[j - 1] * (d[j] - d[j - 1]) / (f[j] - f[j - 1])
    out['close'] = -n * f[ib]
    out['close_at'] = d[ib]
    out['peak'] = 100 * np.max(kap[d <= out['park']]) * t / 2
    out['rest'] = 100 * float(np.interp(out['park'], d, kap)) * t / 2
    return out


def closed_form(l, h, t, depth, E, n, c):
    """The design file's model: the point-pushed arch, then the stem corrections."""
    Q = h / t
    r = np.sqrt(0.25 - 4 / (3 * Q * Q))
    s = np.sqrt(1 - 16 / (3 * Q * Q))
    k = E * depth * t**3 / 12 * h / l**3
    C = h * h / 4 - 4 / 3 * t * t
    ideal = dict(open=n * k * PI**4 * (8 - 6 * (1 - s)), close=n * k * PI**4 * (6 * (1 + s) - 8),
                 park=h * (1.5 + r), flip=h * 4 / 3,
                 peak=100 * (2 * PI / l)**2 * (h / 2 + np.sqrt(5 * C)) * t / 2,
                 rest=100 * (2 * PI / l)**2 * (h * (1.5 + r) / 2) * t / 2)
    x = c / l
    stem = dict(open=ideal['open'] * (0.95 - 1.1 * x), close=ideal['close'] * 0.97 / (1 + 11.3 * x),
                park=ideal['park'] - 1.52 * x * h, flip=h * (4 / 3 - 0.35 * x),
                peak=ideal['peak'] * 1.03, rest=ideal['rest'] * (1 + 2.2 * x))
    return ideal, stem


def rise_for(park, l, t, c):
    """Rise at which the stem-corrected model parks the door at `park` (as arch_rise_for in the design file)."""
    h = park / 1.86
    for _ in range(12):
        h = park / (1.5 + np.sqrt(0.25 - 4 / (3 * (h / t)**2)) - 1.52 * c / l)
    return h


def read_echo(path, design):
    """Pull the door's numbers out of an OpenSCAD .echo file."""
    text = open(path).read()
    if 'ERROR' in text:
        sys.exit("the echo file holds an OpenSCAD error:\n" + text[:400])
    m = re.search(r"door: (\d+) arches, span ([\d.]+), rise ([\d.]+), t ([\d.]+).*?Push to open ([\d.]+) N; takes over at "
                  r"([\d.]+) mm; parks at ([\d.]+) mm \(digits clear from ([\d.]+), hard stop at ([\d.]+)\); push to close ([\d.]+) N", text)
    s = re.search(r"bending strain: ([\d.]+) % peak mid-snap, ([\d.]+) % parked open.*?tight end of the pad fit ([\d.]+) %", text)
    if not m or not s:
        sys.exit("no door echo found in " + path)
    d = dict(design)
    d.update(n=int(m.group(1)), l=float(m.group(2)), h=float(m.group(3)), t=float(m.group(4)), f_open=float(m.group(5)),
             flip=float(m.group(6)), park=float(m.group(7)), s_see=float(m.group(8)), s_max=float(m.group(9)),
             f_close=float(m.group(10)), peak=float(s.group(1)), rest=float(s.group(2)), peak_tight=float(s.group(3)))
    return d


def row(tag, r):
    if not r.get('bistable'):
        return "| %-34s | open %.2f N | NOT BISTABLE |" % (tag, r['open'])
    way = "shoulders first" if r['quarter_mid'] < 0 else "centre first"
    return ("| %-34s | %.2f N at %.2f | %.2f | %.2f N at %.2f | %.2f | %.2f / %.2f | %s (%+.2f, furthest %+.2f) |%s"
            % (tag, r['open'], r['open_at'], r['flip'], r['close'], r['close_at'], r['park'], r['peak'], r['rest'], way,
               r['quarter_mid'], r['quarter_min'], "" if r['converged'] else " NOT CONVERGED"))


HEAD = ("| case | push to open | takes over at | hold-open force | parks at | strain % mid-snap / parked | "
        "mid-snap shape (quarter point, mm from the chord; + is the printed side) |")


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument('--quick', action='store_true', help="the nominal row and the comparison only")
    ap.add_argument('--echo', help="read the design's numbers from an OpenSCAD .echo file")
    a = ap.parse_args()
    D = read_echo(a.echo, DESIGN) if a.echo else dict(DESIGN)
    geo = dict(l=D['l'], t=D['t'], depth=D['depth'], E=D['E'], n=D['n'])
    print("arch: span %(l)g, rise %(h)g, thickness %(t)g, depth %(depth)g, E %(E)g, %(n)d arches, stem %(c)g wide\n" % D)

    ideal, stem = closed_form(h=D['h'], c=D['c'], **geo)
    nom = analyse(h=D['h'], c=D['c'], **geo)
    print("| | point-pushed arch (closed form) | with the stem corrections | design file echo | finite elements |")
    for key, label, fmt in (('open', 'push to open, N', '%.2f'), ('flip', 'takes over at, mm', '%.2f'), ('park', 'parks at, mm', '%.2f'),
                            ('close', 'hold-open force, N', '%.2f'), ('peak', 'strain mid-snap, %', '%.2f'), ('rest', 'strain parked, %', '%.2f')):
        echo = {'open': D['f_open'], 'close': D['f_close']}.get(key, D.get(key))
        print(("| %-20s | " + fmt + " | " + fmt + " | " + fmt + " | " + fmt + " |") % (label, ideal[key], stem[key], echo, nom[key]))

    bad = []
    for key, echo, tol, rel in (('open', D['f_open'], 0.05, True), ('close', D['f_close'], 0.08, True), ('park', D['park'], 0.05, False),
                                ('peak', D['peak'], 0.05, True), ('rest', D['rest'], 0.05, True)):
        err = abs(echo - nom[key]) / (nom[key] if rel else 1.0)
        if err > tol:
            bad.append("%s: design file %.3f, finite elements %.3f" % (key, echo, nom[key]))
    if nom['quarter_mid'] > 0:
        bad.append("the arch snaps centre first: the clearance above the top arch was sized for shoulders first")

    print("\n" + HEAD)
    print(row("as drawn", nom))
    if not a.quick:
        for c in (D['c'] - 0.35, D['c'] + 0.35):
            print(row("stem %.2f wide" % c, analyse(h=D['h'], c=c, **geo)))
        for b in (0.03, -0.03, -0.045, -0.06):
            r = analyse(h=D['h'], c=D['c'], bias=b, **geo)
            print(row("shape error %+.3f" % b, r))
            if abs(b) <= 0.03 and r['quarter_mid'] > 0:
                bad.append("a %.2f mm shape error flips the way the arch snaps" % b)
        h_lo, h_hi = rise_for(D['s_see'], D['l'], D['t'], D['c']), rise_for(D['s_max'], D['l'], D['t'], D['c'])
        lo, hi = analyse(h=h_lo, c=D['c'], **geo), analyse(h=h_hi, c=D['c'], **geo)
        print(row("loose end of the fit (rise %.3f)" % h_lo, lo))
        print(row("tight end of the fit (rise %.3f)" % h_hi, hi))
        if abs(hi['peak'] - D['peak_tight']) / hi['peak'] > 0.05:
            bad.append("tight-end strain: design file %.3f %%, finite elements %.3f %%" % (D['peak_tight'], hi['peak']))

        print("\nA deliberate shape bias (arch_bias in the design file; + pulls the quarter points toward the chord):\n" + HEAD)
        for b in (0.08, 0.04, 0.0, -0.02, -0.04, -0.05, -0.06, -0.08, -0.12):
            print(row("bias %+.2f" % b, analyse(h=D['h'], c=D['c'], bias=b, **geo)))

        print("\nThe stem corrections against finite elements over the range the design file allows:")
        print("| span | rise | t | stem | parks at: FE, model | push to open: FE, model | hold-open: FE, model | strain mid-snap: FE, model | strain parked: FE, model |")
        for (l, h, t, c) in ((42, 2.45, 0.45, 2.75), (42, 3.2, 0.45, 2.75), (42, 2.8, 0.45, 1.95), (42, 2.8, 0.45, 3.1), (40.5, 2.8, 0.45, 2.75),
                             (46, 2.8, 0.45, 2.75), (54, 2.8, 0.45, 2.75), (54, 2.8, 0.60, 2.75), (64, 2.8, 0.70, 2.75), (42, 2.8, 0.42, 2.75)):
            g = dict(geo, l=float(l), t=t)
            r, (_, m) = analyse(h=h, c=c, **g), closed_form(h=h, c=c, **g)
            print("| %g | %.2f | %.2f | %.2f | %.2f, %.2f | %.2f, %.2f | %.2f, %.2f | %.2f, %.2f | %.2f, %.2f |"
                  % (l, h, t, c, r['park'], m['park'], r['open'], m['open'], r['close'], m['close'], r['peak'], m['peak'], r['rest'], m['rest']))

    if bad:
        print("\nDISAGREES with the design file:\n  " + "\n  ".join(bad))
        return 1
    print("\nThe design file's door numbers agree with the finite-element model"
          " (forces within 5 % and 8 %, parking position within 0.05 mm, strains within 5 %).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
