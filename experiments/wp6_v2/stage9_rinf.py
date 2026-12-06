"""Stage 9 = R-infinity (protocol section 2.2): psi(r) = exp(-1/(1-t^2)), t = 8(r - 3 delta/8)/delta on (delta/4, delta/2),
eps = 1/4, delta = D/5 (J = 40 K), K in {8, 16, 32}.  The only set inside the family for psi.  NOT certified (Tier X):
mpmath quadrature with estimated error; the sum over m stops when the last block is below 1e-12 of the running total or
the per-point CPU allotment (35 min) is used.  Same formulas as R0 (direct form, exact F_eps, Q(0) constant in alpha[g]).
Run only after R0, R1, R2 (order of section 5.1):  nice -n 19 ~/venv/bin/python -I stage9_rinf.py [K ...]"""
import sys, os, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import Step, RESULTS
import mpmath
from mpmath import mp
import mpmath.calculus.quadrature

mp.dps = 30
eps = mpmath.mpf(1) / 4; D = (1 - eps) / 2; delta = D / 5
lo, hi = delta / 4, delta / 2; c = 3 * delta / 8; hw = delta / 8
Le = mpmath.log(eps)
CPU_ALLOT = 35 * 60

def psi_derivs(r):
    """psi, psi', psi'' for psi = exp(-1/(1-t^2)), t = (r-c)/hw"""
    t = (r - c) / hw
    if abs(t) >= 1:
        return 0, 0, 0
    q = 1 - t * t
    E = mpmath.exp(-1 / q)
    d1t = E * (-2 * t / q ** 2)                                    # d psi/dt
    d2t = E * ((2 * t / q ** 2) ** 2 - (2 * q ** 2 + 8 * t * t * q) / q ** 4)
    return E, d1t / hw, d2t / hw ** 2

def make(J):
    lam = J * mpmath.pi / D
    def up_upp(r):
        p, p1, p2 = psi_derivs(r)
        cl, sl = mpmath.cos(lam * r), mpmath.sin(lam * r)
        up = (p1 * (1 + cl) - p * lam * sl) / lam
        upp = (p2 * (1 + cl) - 2 * p1 * lam * sl - p * lam ** 2 * cl) / lam
        return up, upp
    def tauSp(r):
        up, upp = up_upp(r)
        return -2 * (1 - r) * up + (1 - r) ** 2 * upp
    F = lambda r: -r - (1 - r) * mpmath.log(1 - r) - r * Le
    return up_upp, tauSp, F, lam

class GL:
    """composite Gauss-Legendre rule on [lo, hi] (nsub panels x npt points, mpmath at mp.dps); integrand weights are
    precomputed once per J, and cos/sin(omega_m r) are advanced in m by exact rotation, re-seeded every 64 modes."""

    def __init__(self, J, nsub, npt=24):
        up_upp, tauSp, F, lam = make(J)
        # Gauss-Legendre nodes on [-1, 1] via mpmath (legendre roots by Newton)
        nodes, weights = gl_nodes(npt)
        self.r, self.w = [], []
        h = (hi - lo) / nsub
        for k in range(nsub):
            a = lo + k * h
            for x, wt in zip(nodes, weights):
                self.r.append(a + h * (x + 1) / 2); self.w.append(wt * h / 2)
        self.a1, self.a2, self.g2, self.g1 = [], [], [], []
        for r, wt in zip(self.r, self.w):
            up, upp = up_upp(r)
            g = F(r) * (-2 * (1 - r) * up + (1 - r) ** 2 * upp)
            self.a1.append(wt * up); self.a2.append(wt * up * (1 - r))
            self.g2.append(wt * g / (1 - r) ** 2); self.g1.append(wt * g / (1 - r))
        self.c0 = eps / 2 * mpmath.fsum(self.g2)
        self.th = [mpmath.pi * r / D for r in self.r]
        self.C = [mpmath.cos(t) for t in self.th]; self.S = [mpmath.sin(t) for t in self.th]
        self.m = 0
        self.c = [mpmath.mpf(1)] * len(self.r); self.s = [mpmath.mpf(0)] * len(self.r)

    def next(self):
        self.m += 1
        if self.m % 64 == 0:
            self.c = [mpmath.cos(self.m * t) for t in self.th]; self.s = [mpmath.sin(self.m * t) for t in self.th]
        else:
            self.c, self.s = ([c * C - s * S for c, s, C, S in zip(self.c, self.s, self.C, self.S)],
                              [s * C + c * S for c, s, C, S in zip(self.c, self.s, self.C, self.S)])
        w = self.m * mpmath.pi / D
        f = mpmath.fdot
        a1c, a1s, a2c, a2s = f(self.a1, self.c), f(self.a1, self.s), f(self.a2, self.c), f(self.a2, self.s)
        g2c, g2s, g1c, g1s = f(self.g2, self.c), f(self.g2, self.s), f(self.g1, self.c), f(self.g1, self.s)
        at = eps / 2 * a1c - a1s / w - eps / 2 * w * a2s - a2c
        bt = a1s / w + a2c
        ag = eps / 2 * g2c - g2s / w - eps / 2 * w * g1s - g1c + self.c0
        bg = g2s / w + g1c
        return self.m, at, bt, ag, bg


def gl_nodes(n):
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


if __name__ == '__main__':
    Ks = [int(k) for k in (sys.argv[1:] or ['8', '16', '32'])]
    path = os.path.join(RESULTS, 'Rinf.json')
    data = json.load(open(path)) if os.path.exists(path) else {'set': 'Rinf', 'certified': False, 'points': {}}
    for K in Ks:
        if str(K) in data['points']:
            continue
        J = 40 * K
        with Step(f'9 Rinf K={K} J={J}'):
            t0 = time.process_time()
            nsub = 40 + 6 * K                     # panels: frequencies up to about (J + 6000) pi / D
            G = GL(J, nsub)
            S = {'SQ_tg': 0, 'SP_tg': 0, 'SQ_tt': 0, 'SP_tt': 0}
            block, last_block = 0, []
            while True:
                m, at, bt, ag, bg = G.next()
                terms = (at * ag / (2 * m), bt * bg * m / 2, at * at / (2 * m), bt * bt * m / 2)
                for k, v in zip(S, terms):
                    S[k] += v
                block = max(block, max(abs(v) for v in terms[:2]))
                if m > J and (m - J) % 200 == 0:
                    tot = max(abs(S['SQ_tg']), abs(S['SP_tg']))
                    last_block.append(float(block / tot) if tot else 1.0)
                    print(f'  Rinf J={J} m={m} last-block/|sum| ~ {last_block[-1]:.2e} cpu {time.process_time()-t0:.0f}s', flush=True)
                    if last_block[-1] < 1e-12 or time.process_time() - t0 > CPU_ALLOT:
                        break
                    block = 0
            Dn = 2 / D
            k0 = 16 * mpmath.pi ** 2 / eps ** 2
            res = {}
            for kn, kv in (('k0/4', k0 / 4), ('k0', k0), ('4k0', 4 * k0)):
                w = kv ** 2 * (eps / 2) ** 2
                res[f'B_tg@{kn}'] = mpmath.nstr(Dn * (S['SQ_tg'] + w * S['SP_tg']), 15)
                res[f'B_tt@{kn}'] = mpmath.nstr(Dn * (S['SQ_tt'] + w * S['SP_tt']), 15)
            data['points'][str(K)] = {'K': K, 'J': J, 'M': m, 'values_uncertified': res, 'last_block_rel': last_block[-3:],
                                      'cpu_s': time.process_time() - t0, 'tier': 'X (uncertified quadrature, estimated error)'}
            json.dump(data, open(path, 'w'), indent=1)
            print(K, res, flush=True)
