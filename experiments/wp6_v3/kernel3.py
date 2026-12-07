"""WP6 v3 -- position-space method (protocol section 3.3), used as the mandatory control C7 (and optional accelerator).

Kernel (Tier C, protocol section 1.4.1): G(r, x) = sum_{n>=1} ph_n(r) ph_n(x)/(2n) = -(1/2D)[f(r - x) + f(r + x)],
f(y) = ln|2 sin(pi y / 2D)|.  For a smooth b on (D/2, 3D/4):
  K(x) = int b(r) G(r, x) dr = sum_n bh_n ph_n(x)/(2n),
and, for every tau, cQ[tau] = sum_n bh_n ah_n[tau]/(2n) = V_Q[tau](K): plug Q := K into the position part of V.
  V_Q[tau](Q) = int tau [W/(1-r)^2 + W'/(1-r)] dr,   W = (eps/2)(Q(0) + Q(r)) + int_r^a Q,  a = 2D.
Since K has no n = 0 component, int_r^a K = -int_0^r K, so only K on [0, delta/2] is needed.
For tau_S the reduced form (v2 S1.3) applies: V_Q[tS](Q) = int [u'((eps/2)Q + (eps/2)(1-r)Q' - (1-r)Q) + uQ] dr.
The c0 family: sum_m ah_m[tS] ph_m(0)/(2m) = V_Q[tS](K0), K0(x) = G(0, x) = -(1/D) f(x).

Expansion: F(z) = ln(2 sin z) is analytic for 0 < Re z < pi and Re(sin z) > 0 there, so |Im F| < pi/2.  Taylor about
z0 with Cauchy radius R (z0 - R > 0, z0 + R < pi):  |F_k| <= M_F / R^k,  M_F <= max(|ln(2 cosh R)|, |ln(2 smin)|) + pi/2,
smin = min(sin(z0 - R), sin(z0 + R)) (|sin z| >= Re sin z = sin x cosh y >= sin x).  Remainder after degree N on |s| <= h:
  value <= M_F q^(N+1)/(1-q),  derivative (d/ds) <= (M_F/R) q^N ((N+1) - N q)/(1-q)^2,  q = h/R.
"""
from fractions import Fraction
import math
import mpmath
from mpmath import iv
from wp6lib import TP, R, r, q, ClosedForm, Evaluator, ivq, mag


# ------------------------------------------------------------------ Taylor coefficients of F(z0 + s) = ln(2 sin(z0 + s))
def logsin_taylor(z0, N):
    """interval Taylor coefficients F_0..F_N of ln(2 sin(z0 + s)) in s (z0 an interval, 0 < z0 < pi)"""
    a = []
    fact = iv.mpf(1)
    for k in range(N + 1):
        if k > 0:
            fact = fact * k
        ph = k % 4
        v = [iv.sin(z0), iv.cos(z0), -iv.sin(z0), -iv.cos(z0)][ph]
        a.append(v / fact)
    L = [iv.log(2 * a[0])]
    for k in range(1, N + 1):
        acc = k * a[k]
        for j in range(1, k):
            acc -= j * L[j] * a[k - j]
        L.append(acc / (k * a[0]))
    return L


def cauchy_bounds(z0, h, N, Rfrac=mpmath.mpf('0.9')):
    """rigorous (value, derivative) remainder bounds after degree N for |s| <= h, and the ratio q"""
    d1, d2 = iv.mpf(z0.a), iv.mpf((iv.pi - iv.mpf(z0.b)).a)
    dist = d1 if d1.a <= d2.a else d2                        # lower bound of the distance to {0, pi}
    Rr = iv.mpf(dist.a) * Rfrac
    Rr = iv.mpf(Rr.a)                                        # exact number below the true distance
    zlo, zhi = iv.mpf(z0.a) - Rr, iv.mpf(z0.b) + Rr
    assert zlo.a > 0 and zhi.b < iv.pi.a
    smin = min(iv.sin(zlo).a, iv.sin(zhi).a)
    assert smin > 0
    MF = max(abs(iv.log(iv.exp(Rr) + iv.exp(-Rr))).b, abs(iv.log(2 * iv.mpf(smin))).b) + iv.pi.b / 2
    qq = iv.mpf(h) / Rr
    assert qq.b < 1, ('h >= R', h, Rr)
    val = iv.mpf(MF) * qq ** (N + 1) / (1 - qq)
    der = iv.mpf(MF) / Rr * qq ** N * ((N + 1) - N * qq) / (1 - qq) ** 2
    return val.b, der.b, mpmath.mpf(qq.b), MF


def choose_N(z0, h, target=mpmath.mpf('1e-40'), Nmax=400):
    for N in range(10, Nmax):
        v, d, qq, MF = cauchy_bounds(z0, h, N)
        if v <= target and d <= target:
            return N
    raise ValueError('no N <= Nmax reaches the target')


# ------------------------------------------------------------------ exact moments of a rational polynomial (b and zeta)
def poly_moments(P, lo, hi, c, imax):
    """int_lo^hi P(r) (r - c)^i dr, i = 0..imax, exact (P: sympy Poly in r with rational coefficients)"""
    import sympy as sp
    rr = P.gens[0]
    out = []
    for i in range(imax + 1):
        Q = (P * sp.Poly((rr - c) ** i, rr)).integrate()
        out.append(Q.eval(hi) - Q.eval(lo))
    return out


# ------------------------------------------------------------------ K(x) as a polynomial in t = x - x0
class KernelPoly:
    """K(x) = int b(r) G(r, x) dr on |x - x0| <= hx, b supported in [cb - hb, cb + hb], as
    sum_j K_j t^j + remainder, with interval K_j and rigorous sup bounds eK, eKp of the remainder and of its derivative.
    B: interval moments B_i = int b (r - cb)^i dr (i <= N); L1b: upper bound of int |b|."""

    def __init__(self, D, B, L1b, cb, hb, x0, hx, N=None, target=mpmath.mpf('1e-40')):
        D, cb, hb, x0, hx = (Fraction(v) for v in (D, cb, hb, x0, hx))
        Div = ivq(D)
        c = iv.pi / (2 * Div)                           # z = c y
        self.info = {}
        self.N = N
        branches = []
        for sgn_ in (-1, +1):                            # y = r - x  (sgn -1)  and  y = r + x  (sgn +1)
            y0 = cb + sgn_ * x0
            z0 = c * ivq(y0)
            hz = (c * ivq(hb + hx)).b
            branches.append((sgn_, z0, hz))
        if self.N is None:
            self.N = max(choose_N(z0, hz, target) for _, z0, hz in branches)
        N = self.N
        Kc = [iv.mpf(0)] * (N + 1)
        eK = iv.mpf(0)
        eKp = iv.mpf(0)
        from math import comb
        for sgn_, z0, hz in branches:
            Fk = logsin_taylor(z0, N)
            v, d, qq, MF = cauchy_bounds(z0, hz, N)
            self.info[f'branch_{"minus" if sgn_ < 0 else "plus"}'] = {
                'z0': mpmath.nstr(mpmath.mpf(z0.a), 10), 'h_z': mpmath.nstr(hz, 10), 'q': mpmath.nstr(qq, 6),
                'M_F': mpmath.nstr(MF, 6), 'N': N, 'remainder_value': mpmath.nstr(v, 5), 'remainder_deriv': mpmath.nstr(d, 5)}
            # (y - y0) = (r - cb) + sgn_ * t ;  F(z0 + c (y - y0)) = sum_k F_k c^k sum_i C(k,i) (r-cb)^i (sgn t)^(k-i)
            ck = iv.mpf(1)
            for k in range(N + 1):
                if k > 0:
                    ck = ck * c
                fk = Fk[k] * ck
                for j in range(k + 1):              # power of t
                    i = k - j
                    Kc[j] += fk * comb(k, j) * B[i] * (sgn_ ** j)
            eK += v * L1b
            eKp += d * c * L1b                        # dF/dt = c dF/ds (chain rule, |sgn| = 1)
        pref = -1 / (2 * Div)
        self.coef = [pref * x for x in Kc]
        self.eK = (eK / (2 * Div)).b
        self.eKp = (eKp / (2 * Div)).b
        self.x0, self.hx = x0, hx


class K0Poly:
    """K0(x) = -(1/D) ln(2 sin(pi x / 2D)) on |x - x0| <= hx (x0 - hx > 0)"""

    def __init__(self, D, x0, hx, N=None, target=mpmath.mpf('1e-40')):
        D, x0, hx = Fraction(D), Fraction(x0), Fraction(hx)
        Div = ivq(D)
        c = iv.pi / (2 * Div)
        z0 = c * ivq(x0)
        hz = (c * ivq(hx)).b
        self.N = N or choose_N(z0, hz, target)
        Fk = logsin_taylor(z0, self.N)
        v, d, qq, MF = cauchy_bounds(z0, hz, self.N)
        ck = iv.mpf(1)
        self.coef = []
        for k in range(self.N + 1):
            if k > 0:
                ck = ck * c
            self.coef.append(-Fk[k] * ck / Div)
        self.eK = (iv.mpf(v) / Div).b
        self.eKp = (iv.mpf(d) * c / Div).b
        self.x0, self.hx = x0, hx
        self.info = {'z0': mpmath.nstr(mpmath.mpf(z0.a), 10), 'h_z': mpmath.nstr(hz, 10), 'q': mpmath.nstr(qq, 6),
                     'M_F': mpmath.nstr(MF, 6), 'N': self.N, 'remainder_value': mpmath.nstr(v, 5), 'remainder_deriv': mpmath.nstr(d, 5)}


# ------------------------------------------------------------------ rationalised polynomial + uniform error
def iv_to_fraction_mid(x):
    a, b = x._mpi_
    fa = mpf_tuple_fraction(a)
    fb = mpf_tuple_fraction(b)
    mid = (fa + fb) / 2
    rad = max(abs(fa - mid), abs(fb - mid))
    return mid, rad


def mpf_tuple_fraction(t):
    s, man, e, bc = t[:4]
    v = Fraction(int(man)) * (Fraction(2) ** int(e))
    return -v if s else v


class RatPoly:
    """P(t) = sum c_j t^j, t = x - x0, with exact rational c_j (midpoints) and a uniform error on |t| <= h:
    |K - P| <= eK + sum rad_j h^j,  |K' - P'| <= eKp + sum j rad_j h^(j-1)."""

    def __init__(self, kp):
        self.x0, self.h = kp.x0, kp.hx
        self.c, rads = [], []
        for x in kp.coef:
            m, rd = iv_to_fraction_mid(x)
            self.c.append(m); rads.append(rd)
        h = self.h
        self.e = Fraction(0); self.ep = Fraction(0)
        for j, rd in enumerate(rads):
            self.e += rd * h ** j
            if j > 0:
                self.ep += j * rd * h ** (j - 1)
        ivE = ivq(self.e) + iv.mpf(kp.eK)
        ivEp = ivq(self.ep) + iv.mpf(kp.eKp)
        self.err, self.errp = ivE.b, ivEp.b

    def ring(self):
        """P as a polynomial in r (ring element)"""
        t = r - q(self.x0)
        out = R.zero
        pw = R(1)
        for cj in self.c:
            if cj != 0:
                out += q(cj) * pw
            pw = pw * t
        return out

    def ring_deriv(self):
        t = r - q(self.x0)
        out = R.zero
        pw = R(1)
        for j, cj in enumerate(self.c):
            if j > 0 and cj != 0:
                out += q(cj * j) * pw
            if j > 0:
                pw = pw * t
        return out

    def value_at(self, x):
        t = Fraction(x) - self.x0
        return sum(cj * t ** j for j, cj in enumerate(self.c))

    def ring_integral_from0(self):
        """int_0^r P(x) dx as a polynomial in r"""
        t = r - q(self.x0)
        out = R.zero
        pw = t
        for j, cj in enumerate(self.c):
            if cj != 0:
                out += q(cj / (j + 1)) * pw - q(cj / (j + 1) * (-self.x0) ** (j + 1))
            pw = pw * t
        return out

    def sup_abs_on(self, lo, hi):
        """rigorous upper bound of |P| on [lo, hi] (interval Horner)"""
        tI = iv.mpf([ivq(Fraction(lo) - self.x0).a, ivq(Fraction(hi) - self.x0).b])
        acc = iv.mpf(0)
        for cj in reversed(self.c):
            acc = acc * tI + ivq(cj)
        return mag(acc)


# ------------------------------------------------------------------ functionals V_Q[tau](K)
def ivF_sup(inst):
    """rigorous sup over [lo, hi] of |F/(1-r)^2| and |F/(1-r)|, F = -r - (1-r) ln(1-r) - r ln eps (interval extension)"""
    x = iv.mpf([ivq(inst.lo).a, ivq(inst.hi).b])
    e = ivq(inst.eps)
    F = -x - (1 - x) * iv.log(1 - x) - x * iv.log(e)
    return mag(F / (1 - x) ** 2), mag(F / (1 - x))


def VQ_tauS(inst, P, J, dps, lam_iv, Le_iv, Dfac):
    """V_Q[tS](K) with K ~ P (RatPoly); reduced form; returns enclosure (closed form + error)"""
    Pr = P.ring(); Pp = P.ring_deriv()
    e2 = q(inst.eps / 2)
    one_r = TP.const(1 - r)
    integrand = inst.up * (TP.const(Pr) * e2 + one_r * TP.const(Pp) * e2 - one_r * TP.const(Pr)) + inst.u * TP.const(Pr)
    cf = ClosedForm(integrand, inst.lo, inst.hi)
    iv.dps = dps
    val = Evaluator(cf, lam_iv, Le_iv, Dfac, J).value(1)
    width = ivq(inst.hi - inst.lo)
    L1up = width * inst.sup_tp(inst.up, lam_iv, Le_iv)
    L1u = width * inst.sup_tp(inst.u, lam_iv, Le_iv)
    epsv = ivq(inst.eps)
    err = L1up * ((epsv / 2) * P.err + (epsv / 2) * P.errp + P.err) + L1u * P.err
    return iv.mpf([val.a - err.b, val.b + err.b]), {'closed_form_mid': mpmath.nstr(mpmath.mpf(val.a), 20),
                                                     'error_bound': mpmath.nstr(err.b, 5), 'r_degree': Pr.degree(r)}


def width_iv(inst):
    return ivq(inst.hi - inst.lo)


def VQ_g(inst, P, J, dps, lam_iv, Le_iv, Dfac, NT):
    """V_Q[g](K), g = F tS', F/(1-r)^2 ~ h2, F/(1-r) ~ h1 (degree NT, v2 S1.4); K ~ P on [0, delta/2].
    W = (eps/2)(K(0) + K(r)) - int_0^r K,  W' = (eps/2) K' - K."""
    h2, h1 = inst.taylor_h(NT)
    e2 = q(inst.eps / 2)
    K0 = P.value_at(0)
    W = TP.const(e2 * (q(K0) + P.ring()) - P.ring_integral_from0())
    Wp = TP.const(e2 * P.ring_deriv() - P.ring())
    integrand = inst.tauSp * (W * h2 + Wp * h1)
    cf = ClosedForm(integrand, inst.lo, inst.hi)
    iv.dps = dps
    val = Evaluator(cf, lam_iv, Le_iv, Dfac, J).value(1)
    epsv = ivq(inst.eps)
    # Taylor-remainder data recomputed in memory exactly as v2's g_error_models (no string round trip)
    R2v, R1v = inst.taylor_remainders(NT, abs(1 + Le_iv).b)
    IA = width_iv(inst) * iv.mpf(inst.sup_tp(inst.tauSp, lam_iv, Le_iv))
    R2, R1 = iv.mpf(R2v), iv.mpf(R1v)
    # error of K on [0, delta/2] (P built on |x - x0| <= h covering [0, delta/2])
    eW = epsv * P.err + ivq(inst.hi) * P.err                       # (eps/2)(eK(0) + eK(r)) + r eK
    eWp = (epsv / 2) * P.errp + P.err
    # sup of the computed W, W' on [lo, hi]: interval Horner on the ring polynomials (crude, rigorous)
    def sup_ring(p):
        x = iv.mpf([ivq(inst.lo).a, ivq(inst.hi).b])
        acc = iv.mpf(0)
        for mon, cfc in p.terms():
            assert all(v == 0 for v in mon[1:])
            acc += (iv.mpf(int(cfc.x.numerator)) / int(cfc.x.denominator)) * x ** mon[0]
        return mag(acc)
    supW = iv.mpf(sup_ring(W.d[(0, 0)])) + eW
    supWp = iv.mpf(sup_ring(Wp.d[(0, 0)])) + eWp
    sH2, sH1 = ivF_sup(inst)
    err = IA * (R2 * supW + R1 * supWp) + IA * (iv.mpf(sH2) * eW + iv.mpf(sH1) * eWp)
    return iv.mpf([val.a - err.b, val.b + err.b]), {'closed_form_mid': mpmath.nstr(mpmath.mpf(val.a), 20),
                                                     'error_bound': mpmath.nstr(err.b, 5),
                                                     'r_degree': integrand.d[(0, 0)].degree(r) if (0, 0) in integrand.d else None}
