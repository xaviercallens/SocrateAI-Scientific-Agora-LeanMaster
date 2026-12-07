"""WP6 v3 stage 5 = S3.7, R-infinity (protocol section 2 / S3.7): psi = exp(-1/(1-t^2)) bump on (delta/4, delta/2),
zeta = the same bump on (D/2, 3D/4), eps = 1/4, delta = D/5 (J = 40 K), K in {8, 16, 32}.  NOT certified (Tier X with
estimated error): composite Gauss-Legendre quadrature in mpmath (30 digits), the GL engine of v2's stage9_rinf.py
(copied here with its provenance, because v2's module imports v2's own ledger helper), extended with bh_n (bump zeta),
m_, cQ, cP and D (DEVIATIONS V3-D11).
Error estimate (V3-D11): E = |D_A - D_B| (two quadrature resolutions, panels n and 3n/2) + E_trunc, where E_trunc is the
absolute change of D over the last 500 modes (sums of super-polynomially decaying terms).  The sign counts if E < |D|.
  OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 nice -n 19 ~/venv/bin/python -I stage5_rinf.py [K ...]
  ... stage5_rinf.py --validate   (descriptive tool check of the engine on the R0 polynomial instance at K = 1/4)
"""
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common3
from common3 import Step, RESULTS, jdump
import json, time, math
import mpmath
from mpmath import mp

mp.dps = 30
eps = mpmath.mpf(1) / 4; D = (1 - eps) / 2; delta = D / 5
lo, hi = delta / 4, delta / 2
Le = mpmath.log(eps)
T_MODES = 4000            # modes beyond J
BLOCK = 500


def gl_nodes(n):
    """Gauss-Legendre nodes/weights on [-1, 1] (copied from v2 stage9_rinf.py)"""
    xs, ws = [], []
    for i in range(1, n + 1):
        x = mpmath.cos(mpmath.pi * (i - mpmath.mpf(1) / 4) / (n + mpmath.mpf(1) / 2))
        for _ in range(100):
            p0, p1 = mpmath.mpf(1), x
            for k in range(2, n + 1):
                p0, p1 = p1, ((2 * k - 1) * x * p1 - (k - 1) * p0) / k
            dp = n * (x * p1 - p0) / (x * x - 1)
            dx = p1 / dp; x -= dx
            if abs(dx) < mpmath.mpf(10) ** (-mp.dps + 2):
                break
        xs.append(x); ws.append(2 / ((1 - x * x) * dp * dp))
    return xs, ws


NODES = gl_nodes(24)


def panels(a, b, nsub):
    xs, ws = NODES
    R, W = [], []
    h = (b - a) / nsub
    for k in range(nsub):
        a0 = a + k * h
        for x, wt in zip(xs, ws):
            R.append(a0 + h * (x + 1) / 2); W.append(wt * h / 2)
    return R, W


# ---- profiles
def bump(t):
    if abs(t) >= 1:
        return 0, 0, 0
    q_ = 1 - t * t
    E = mpmath.exp(-1 / q_)
    d1 = E * (-2 * t / q_ ** 2)
    d2 = E * ((2 * t / q_ ** 2) ** 2 - (2 * q_ ** 2 + 8 * t * t * q_) / q_ ** 4)
    return E, d1, d2


def psi_bump(r):
    c, hw = 3 * delta / 8, delta / 8
    E, d1, d2 = bump((r - c) / hw)
    return E, d1 / hw, d2 / hw ** 2


def psi_poly(r):
    """R0 polynomial psi = ((r - lo)(hi - r))^8 (validation only)"""
    P = (r - lo) * (hi - r)
    if P <= 0:
        return 0, 0, 0
    dP = hi + lo - 2 * r
    return P ** 8, 8 * P ** 7 * dP, 56 * P ** 6 * dP ** 2 - 16 * P ** 7


def zeta_bump(r):
    E, _, _ = bump((r - 5 * D / 8) / (D / 8))
    return E


def zeta_poly(r):
    return ((r - D / 2) * (3 * D / 4 - r)) ** 6 if D / 2 < r < 3 * D / 4 else 0


class Engine:
    """alpha_m, beta_m of tau_S and g (exact F_eps, Q(0) constant c0[g]) and bh_m, consecutive m (v2 GL design)"""

    def __init__(self, J, nsub, nsub_b, psi, zeta):
        lam = J * mpmath.pi / D
        self.r, self.w = panels(lo, hi, nsub)
        F = lambda r: -r - (1 - r) * mpmath.log(1 - r) - r * Le
        self.a1, self.a2, self.g2, self.g1 = [], [], [], []
        for r, wt in zip(self.r, self.w):
            p, p1, p2 = psi(r)
            cl, sl = mpmath.cos(lam * r), mpmath.sin(lam * r)
            up = (p1 * (1 + cl) - p * lam * sl) / lam
            upp = (p2 * (1 + cl) - 2 * p1 * lam * sl - p * lam ** 2 * cl) / lam
            g = F(r) * (-2 * (1 - r) * up + (1 - r) ** 2 * upp)
            self.a1.append(wt * up); self.a2.append(wt * up * (1 - r))
            self.g2.append(wt * g / (1 - r) ** 2); self.g1.append(wt * g / (1 - r))
        self.c0 = eps / 2 * mpmath.fsum(self.g2)
        self.th = [mpmath.pi * r / D for r in self.r]
        self.rb, self.wb = panels(D / 2, 3 * D / 4, nsub_b)
        self.zb = [wt * zeta(r) for r, wt in zip(self.rb, self.wb)]
        self.thb = [mpmath.pi * r / D for r in self.rb]
        self.nf = mpmath.sqrt(2 / D)
        self.w1 = mpmath.pi / D

        self.C = [mpmath.cos(t) for t in self.th]; self.S_ = [mpmath.sin(t) for t in self.th]
        self.Cb = [mpmath.cos(t) for t in self.thb]; self.Sb = [mpmath.sin(t) for t in self.thb]
        self.c = [mpmath.mpf(1)] * len(self.th); self.s = [mpmath.mpf(0)] * len(self.th)
        self.cb = [mpmath.mpf(1)] * len(self.thb); self.sb = [mpmath.mpf(0)] * len(self.thb)
        self.m = 0

    def next(self):
        """mode m+1; cos/sin(m theta) advanced by exact rotation, re-seeded every 64 modes (v2 design)"""
        self.m += 1
        m = self.m
        if m % 64 == 0:
            self.c = [mpmath.cos(m * t) for t in self.th]; self.s = [mpmath.sin(m * t) for t in self.th]
            self.cb = [mpmath.cos(m * t) for t in self.thb]; self.sb = [mpmath.sin(m * t) for t in self.thb]
        else:
            self.c, self.s = ([c * C - s * S for c, s, C, S in zip(self.c, self.s, self.C, self.S_)],
                              [s * C + c * S for c, s, C, S in zip(self.c, self.s, self.C, self.S_)])
            self.cb, self.sb = ([c * C - s * S for c, s, C, S in zip(self.cb, self.sb, self.Cb, self.Sb)],
                                [s * C + c * S for c, s, C, S in zip(self.cb, self.sb, self.Cb, self.Sb)])
        w = m * mpmath.pi / D
        c, s = self.c, self.s
        f = mpmath.fdot
        a1c, a1s, a2c, a2s = f(self.a1, c), f(self.a1, s), f(self.a2, c), f(self.a2, s)
        g2c, g2s, g1c, g1s = f(self.g2, c), f(self.g2, s), f(self.g1, c), f(self.g1, s)
        at = eps / 2 * a1c - a1s / w - eps / 2 * w * a2s - a2c
        bt = a1s / w + a2c
        ag = eps / 2 * g2c - g2s / w - eps / 2 * w * g1s - g1c + self.c0
        bg = g2s / w + g1c
        if m >= 2:
            Z = f(self.zb, self.sb)
            bh = self.nf * w * (self.w1 ** 2 - w ** 2) * Z
        else:
            bh = mpmath.mpf(0)                         # n(1 - n^2) = 0 at n = 1 (exact)
        return at, bt, ag, bg, bh


KEYS = ('SQ_tg', 'SP_tg', 'SQ_tt', 'SP_tt', 'XQ_t', 'XQ_g', 'XP_t', 'XP_g', 'MM')


def assemble(S):
    nf2 = 2 / D
    nf = mpmath.sqrt(nf2)
    k0 = 16 * mpmath.pi ** 2 / eps ** 2
    m_ = S['MM']
    cQt, cQg = nf * S['XQ_t'], nf * S['XQ_g']
    cPt, cPg = eps / 4 * nf * S['XP_t'], eps / 4 * nf * S['XP_g']
    out = {}
    for kn, kv in (('k0/4', k0 / 4), ('k0', k0), ('4k0', 4 * k0)):
        k2 = kv ** 2
        Btg = nf2 * (S['SQ_tg'] + k2 * (eps / 2) ** 2 * S['SP_tg'])
        Btt = nf2 * (S['SQ_tt'] + k2 * (eps / 2) ** 2 * S['SP_tt'])
        out[kn] = {'D': m_ * Btg - cQt * cQg - k2 * cPt * cPg, 'S2': m_ * Btt - cQt ** 2 - k2 * cPt ** 2,
                   'mB_tg': m_ * Btg, 'cQcQ': cQt * cQg, 'k2cPcP': k2 * cPt * cPg}
    return out, {'m': m_, 'cQ_t': cQt, 'cQ_g': cQg, 'cP_t': cPt, 'cP_g': cPg}


def run(J, nsub, nsub_b, psi, zeta, log):
    E = Engine(J, nsub, nsub_b, psi, zeta)
    S = {k: mpmath.mpf(0) for k in KEYS}
    snap = None
    M = J + T_MODES
    for m in range(1, M + 1):
        at, bt, ag, bg, bh = E.next()
        if m == 2:
            b2 = bh
        S['SQ_tt'] += at * at / (2 * m); S['SP_tt'] += bt * bt * m / 2
        S['SQ_tg'] += at * ag / (2 * m); S['SP_tg'] += bt * bg * m / 2
        S['XQ_t'] += bh * at / (2 * m); S['XQ_g'] += bh * ag / (2 * m)
        S['XP_t'] += bh * bt; S['XP_g'] += bh * bg
        S['MM'] += bh * bh / (2 * m)
        if m == M - BLOCK:
            snap = dict(S)
        if m % 500 == 0:
            log(f'    J={J} nsub={nsub} m={m}')
    return S, snap, M, b2


def point(J, psi, zeta, nsub_A, log):
    nb_A = max(64, math.ceil((J + T_MODES) * math.pi / 4 / 10))     # <= 10 rad per 24-point panel
    res = {}
    for tag, ns, nb in (('A', nsub_A, nb_A), ('B', (3 * nsub_A) // 2, (3 * nb_A) // 2)):
        t0 = time.process_time()
        S, snap, M, b2 = run(J, ns, nb, psi, zeta, log)
        out, hat = assemble(S)
        outs, _ = assemble(snap)
        res[tag] = {'S': S, 'out': out, 'hat': hat, 'out_snap': outs, 'M': M, 'nsub': ns, 'nsub_b': nb,
                    'cpu_s': time.process_time() - t0, 'b2': b2}
    rows = {}
    for kn in res['A']['out']:
        DA, DB = res['A']['out'][kn]['D'], res['B']['out'][kn]['D']
        Eq = abs(DA - DB)
        Et = abs(DB - res['B']['out_snap'][kn]['D'])
        Etot = Eq + Et
        rows[kn] = {'D': mpmath.nstr(DB, 15), 'D_A': mpmath.nstr(DA, 15), 'E_quad': mpmath.nstr(Eq, 3),
                    'E_trunc': mpmath.nstr(Et, 3), 'E_total': mpmath.nstr(Etot, 3), 'E_over_absD': mpmath.nstr(Etot / abs(DB), 3),
                    'sign_D': '+' if DB > 0 else '-', 'sign_counts': bool(Etot < abs(DB)),
                    'S2': mpmath.nstr(res['B']['out'][kn]['S2'], 15), 'mB_tg': mpmath.nstr(res['B']['out'][kn]['mB_tg'], 15),
                    'cQcQ': mpmath.nstr(res['B']['out'][kn]['cQcQ'], 15), 'k2cPcP': mpmath.nstr(res['B']['out'][kn]['k2cPcP'], 15),
                    'rho': mpmath.nstr((res['B']['out'][kn]['cQcQ'] + res['B']['out'][kn]['k2cPcP']) / res['B']['out'][kn]['mB_tg'], 6)}
    hatB = {k: mpmath.nstr(v, 15) for k, v in res['B']['hat'].items()}
    hatA = {k: mpmath.nstr(v, 15) for k, v in res['A']['hat'].items()}
    return {'rows': rows, 'hat_B': hatB, 'hat_A': hatA, 'b2_B': mpmath.nstr(res['B']['b2'], 15), 'b2_A': mpmath.nstr(res['A']['b2'], 15),
            'M': res['B']['M'], 'nsub': [res['A']['nsub'], res['B']['nsub']], 'nsub_b': [res['A']['nsub_b'], res['B']['nsub_b']],
            'cpu_s': [round(res['A']['cpu_s']), round(res['B']['cpu_s'])]}


if __name__ == '__main__':
    log = lambda s: print(s, flush=True)
    if sys.argv[1:2] == ['--validate']:
        path = os.path.join(RESULTS, 'rinf_engine_validation.json')
        with Step('5 Rinf engine validation on R0 polynomial instance K=1/4 (descriptive tool check)'):
            pt = point(10, psi_poly, zeta_poly, 40, log)
        jdump({'note': 'descriptive tool check: GL engine on the R0 polynomial instance at K = 1/4 (J = 10); compare with the '
                       'certified R0 enclosure in results/R0_grid.json', 'point': pt}, path)
        print(json.dumps(pt['rows'], indent=0))
        sys.exit(0)
    Ks = [int(k) for k in (sys.argv[1:] or ['8', '16', '32'])]
    path = os.path.join(RESULTS, 'Rinf.json')
    data = json.load(open(path)) if os.path.exists(path) else {'set': 'Rinf', 'certified': False,
                                                               'tier': 'X (uncertified quadrature, estimated error)', 'points': {}}
    for K in Ks:
        if str(K) in data['points']:
            print('skip', K); continue
        J = 40 * K
        with Step(f'5 Rinf K={K} J={J}'):
            pt = point(J, psi_bump, zeta_bump, 40 + 6 * K, log)
        b2 = mpmath.mpf(pt['b2_B'])
        pt['C9_like'] = {'b2_nonzero': abs(b2) > abs(mpmath.mpf(pt['b2_B']) - mpmath.mpf(pt['b2_A'])),
                         'm_positive': mpmath.mpf(pt['hat_B']['m']) > 0}
        data['points'][str(K)] = {'K': K, 'J': J, **pt}
        jdump(data, path)
        print(K, json.dumps(pt['rows'], indent=0), flush=True)
