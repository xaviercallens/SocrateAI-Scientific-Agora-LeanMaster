"""WP6 v3 -- new code for S3.1-S3.5 (protocol section 3.1): b_n for all n, the cross sums, and the assembly of D(kappa).

Notation (protocol section 1.1; all quantities real, the factor s taken out as in D2):
  m_    = sum_{n>=2} bh_n^2/(2n)                       (= s<MM>)
  cQ[t] = sum_{n>=1} bh_n ah_n[t]/(2n)                 (= s Re<M V[t]>)
  cP[t] = (eps/4) sum_{n>=1} bh_n beh_n[t]             (= s Im<M V[t]> / kappa)
  B(a,b;kappa) = BQ + kappa^2 BP (v2 definition)
  D(kappa)   = m_ B(tS, g; kappa) - cQ[tS] cQ[g] - kappa^2 cP[tS] cP[g]       (= s^2 dS/4)
  S2(kappa)  = m_ B(tS, tS; kappa) - cQ[tS]^2 - kappa^2 cP[tS]^2             (= s^2 S/2)
Hats: bh_n are orthonormal (phi_n = sqrt(2/D) cos(w_n r)); v2's alpha_m, beta_m are in the unnormalised cos basis and get
sqrt(2/D) each.  Every number is an mpmath.iv enclosure.
b_n: exact integration by parts (zeta vanishes to order 6 at both ends of its support, b = d/dr (d^2/dr^2 + w_1^2) zeta):
  int b cos(w_n r) dr = w_n (w_1^2 - w_n^2) int zeta sin(w_n r) dr,   so  bh_n = sqrt(2/D) (pi/D)^3 n (1 - n^2) Z_n,
with Z_n = int_{D/2}^{3D/4} zeta sin(w_n r) dr in v2's exact closed-form machinery (checked against SymPy in stage 2).
"""
import time
from fractions import Fraction
import mpmath
from mpmath import iv
from wp6lib import TP, R, r, q, sinw, ClosedForm, Evaluator, tail_sum_bound, mul_terms, merge_terms, enclose, mag


# ------------------------------------------------------------------------------------------------ b_n (S3.1)
def zeta_poly(D):
    D = Fraction(D)
    return ((r - q(D / 2)) * (q(3 * D / 4) - r)) ** 6


class BHat:
    """bh_n for one value of D (zeta of the frozen sets).  bh_0 = bh_1 = 0 exactly (S3.1 SymPy closed form, C9)."""

    def __init__(self, D, dps_base=60):
        self.D = Fraction(D)
        self.lo, self.hi = self.D / 2, 3 * self.D / 4
        self.cf = ClosedForm(TP.const(zeta_poly(self.D)) * sinw(), self.lo, self.hi)
        self.dps_base = dps_base
        self.ev, self.pre = {}, {}
        for d in sorted({dps_base, 200}):
            iv.dps = d
            Dfac = iv.pi * self.D.denominator / self.D.numerator
            self.ev[d] = Evaluator(self.cf, iv.mpf(1), iv.mpf(0), Dfac, 0)
            self.pre[d] = iv.sqrt(iv.mpf(2 * self.D.denominator) / self.D.numerator) * Dfac ** 3
        iv.dps = dps_base
        self.cache = {}

    def value(self, n):
        if n <= 1:
            return iv.mpf(0)
        if n in self.cache:
            return self.cache[n]
        d = 200 if n <= 8 else self.dps_base
        old = iv.dps
        iv.dps = d
        v = self.pre[d] * (n * (1 - n * n)) * self.ev[d].value(n)
        iv.dps = self.dps_base
        v = iv.mpf([v.a, v.b])
        iv.dps = old
        self.cache[n] = v
        return v

    def tail_terms_Z(self):
        iv.dps = self.dps_base
        return self.ev[self.dps_base].tail_terms(0)

    def tail_terms_bh(self):
        """rigorous |bh_m| <= sum_terms C (m - J)^-q for m > J >= 0: |bh_m| <= pre m^3 sum C m^(k-p), m^-q <= (m-J)^-q.
        Returned in wp6lib's (C, k, p) format (C m^k/(m-J)^p) with k = 0, p = q = p - k - 3 >= 4."""
        iv.dps = self.dps_base
        out = []
        for C, k, p in self.tail_terms_Z():
            qd = p - k - 3
            assert qd >= 4
            out.append(((self.pre[self.dps_base] * iv.mpf(C)).b, 0, qd))
        return merge_terms(out)

    def C_b(self):
        """rigorous C_b with |bh_n| <= C_b n^-4 for all n >= 1 (n|1-n^2| <= n^3 and |Z_n| <= sum C n^(k-p))"""
        iv.dps = self.dps_base
        tot = iv.mpf(0)
        for C, k, p in self.tail_terms_Z():
            assert k - p + 3 <= -4, ('b_n decay slower than n^-4', k, p)
            tot += iv.mpf(C)
        return (self.pre[self.dps_base] * tot).b


# ------------------------------------------------------------------------------------------------ cross sums (S3.3)
KEYS = ('SQ_tg', 'SP_tg', 'SQ_tt', 'SP_tt', 'XQ_t', 'XQ_g', 'XP_t', 'XP_g', 'X0')


def accumulate(acc, m, bh, at, bt, ag, bg):
    """one mode m >= 1.  Unnormalised alpha/beta (v2), orthonormal bh.  X0 = sum alpha_m[tS]/(2m) (c0 family)."""
    acc['SQ_tt'] += at * at / (2 * m)
    acc['SP_tt'] += bt * bt * m / 2
    acc['SQ_tg'] += at * ag / (2 * m)
    acc['SP_tg'] += bt * bg * m / 2
    acc['X0'] += at / (2 * m)
    if not (bh.a == 0 and bh.b == 0):
        acc['XQ_t'] += bh * at / (2 * m)
        acc['XQ_g'] += bh * ag / (2 * m)
        acc['XP_t'] += bh * bt
        acc['XP_g'] += bh * bg


def tail_term_lists(batch, tb):
    """tb: rigorous tail terms of |bh_m| (BHat.tail_terms_bh, V3-D5.4 addendum)"""
    half = lambda ts, dk, dp: [(c / 2, k + dk, p + dp) for c, k, p in ts]
    return {'SQ_tt': half(mul_terms(batch.tails['at'], batch.tails['at']), 0, 1),
            'SP_tt': half(mul_terms(batch.tails['bt'], batch.tails['bt']), 1, 0),
            'SQ_tg': half(mul_terms(batch.tails['at'], batch.tails['ag']), 0, 1),
            'SP_tg': half(mul_terms(batch.tails['bt'], batch.tails['bg']), 1, 0),
            'XQ_t': half(mul_terms(tb, batch.tails['at']), 0, 1),
            'XQ_g': half(mul_terms(tb, batch.tails['ag']), 0, 1),
            'XP_t': mul_terms(tb, batch.tails['bt']),
            'XP_g': mul_terms(tb, batch.tails['bg']),
            'X0': half(merge_terms(batch.tails['at']), 0, 1)}


def hat_sums(inst, enc, m_):
    """unnormalised enclosures (tails included) -> hat quantities of protocol section 1.1"""
    D = iv.mpf(inst.D.numerator) / inst.D.denominator
    e = iv.mpf(inst.eps.numerator) / inst.eps.denominator
    nf = iv.sqrt(2 / D)
    out = {'m': m_,
           'cQ_t': nf * enc['XQ_t'], 'cQ_g': nf * enc['XQ_g'],
           'cP_t': (e / 4) * nf * enc['XP_t'], 'cP_g': (e / 4) * nf * enc['XP_g'],
           'BQ_tg': (2 / D) * enc['SQ_tg'], 'BP_tg': (2 / D) * (e / 2) ** 2 * enc['SP_tg'],
           'BQ_tt': (2 / D) * enc['SQ_tt'], 'BP_tt': (2 / D) * (e / 2) ** 2 * enc['SP_tt'],
           'X0': (2 / D) * enc['X0']}
    return out


def kappas(eps_frac):
    e = iv.mpf(Fraction(eps_frac).numerator) / Fraction(eps_frac).denominator
    k0 = 16 * iv.pi ** 2 / e ** 2
    return {'k0/4': k0 / 4, 'k0': k0, '4k0': 4 * k0}


def sgn(x):
    return '+' if x.a > 0 else ('-' if x.b < 0 else '0?')


def mu_of(x):
    """relative margin mu = E/|centre| (E = radius); inf if centre = 0"""
    c = (x.a + x.b) / 2
    E = (x.b - x.a) / 2
    return mpmath.inf if c == 0 else abs(E / c)


def assemble3(H, kap):
    """H: hat quantities (intervals): m, cQ_t, cQ_g, cP_t, cP_g, BQ_tg, BP_tg, BQ_tt, BP_tt.
    Returns D(kappa), S2(kappa) and the secondary outputs at each kappa in kap (dict name -> interval)."""
    out = {}
    for kn, kv in kap.items():
        k2 = kv ** 2
        Btg = H['BQ_tg'] + k2 * H['BP_tg']
        Btt = H['BQ_tt'] + k2 * H['BP_tt']
        mB = H['m'] * Btg
        crossQ = H['cQ_t'] * H['cQ_g']
        crossP = k2 * (H['cP_t'] * H['cP_g'])
        Dk = mB - crossQ - crossP
        # plain products (not dependency-aware squares): same operation sequence as D, so that C3 (g's coefficients
        # replaced by tS's) is bit-identical to S2 even when cP_t contains 0 (x*x is a valid, wider enclosure of x^2;
        # V3-D12)
        S2 = H['m'] * Btt - H['cQ_t'] * H['cQ_t'] - k2 * (H['cP_t'] * H['cP_t'])
        row = {'D': Dk, 'S2': S2, 'mB_tg': mB, 'cQcQ': crossQ, 'k2cPcP': crossP, 'B_tg': Btg, 'B_tt': Btt}
        # secondary (descriptive, section S3.6)
        try:
            row['rho'] = (crossQ + crossP) / mB
        except ZeroDivisionError:
            row['rho'] = None
        try:
            row['absMV_over_sqrt_MM_VV'] = iv.sqrt((H['cQ_t'] ** 2 + k2 * H['cP_t'] ** 2) / (H['m'] * Btt))
        except (ZeroDivisionError, ValueError):
            row['absMV_over_sqrt_MM_VV'] = None
        out[kn] = row
    return out


def ivstr(x, nd=25):
    """display only (round-to-nearest decimals); the rigorous record is ivexact"""
    if x is None:
        return None
    from mpmath.libmp import to_str
    return [to_str(x._mpi_[0], nd), to_str(x._mpi_[1], nd)]


def ivexact(x):
    """exact binary endpoints 'sign:man_hex:exp' (lossless; reload with ivload)"""
    if x is None:
        return None
    def enc(t):
        s, man, e, bc = t[:4]
        return f'{s}:{int(man):x}:{e}'
    return [enc(x._mpi_[0]), enc(x._mpi_[1])]


def ivload(p):
    def dec(t):
        s, man, e = t.split(':')
        v = Fraction(int(man, 16)) * (Fraction(2) ** int(e))
        return -v if s == '1' else v
    lo, hi = dec(p[0]), dec(p[1])
    a = iv.mpf(lo.numerator) / lo.denominator
    b = iv.mpf(hi.numerator) / hi.denominator
    return iv.mpf([a.a, b.b])


# ------------------------------------------------------------------------------------------------ v2 inputs (S3.4/3.6)
def v2_interval(pair, widen=mpmath.mpf('1e-60')):
    """v2 stores [str(x.a), str(x.b)], each a printed degenerate interval '[v, v]' (round-to-nearest decimal).
    Rigorous re-reading: lower endpoint pushed down, upper pushed up, by a relative 1e-60 (> half an ulp at 60 digits and
    > the printing error at 66 digits).  DEVIATIONS V3-D3."""
    # V3-D14: parse the printed decimals EXACTLY (Fraction of Decimal), never through the global mp context, whose
    # default 53-bit precision rounded every v2 value to a double (C1 failed spuriously at R0 K = 1/4).
    from decimal import Decimal
    flo = Fraction(Decimal(pair[0].strip('[]').split(',')[0].strip()))
    fhi = Fraction(Decimal(pair[1].strip('[]').split(',')[-1].strip()))
    lo = iv.mpf(flo.numerator) / flo.denominator
    hi = iv.mpf(fhi.numerator) / fhi.denominator
    ilo = lo - abs(lo) * widen
    ihi = hi + abs(hi) * widen
    return iv.mpf([ilo.a, ihi.b])


def intersects(x, y):
    return not (x.b < y.a or y.b < x.a)
