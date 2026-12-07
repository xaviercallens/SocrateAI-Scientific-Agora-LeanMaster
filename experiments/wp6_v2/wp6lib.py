"""WP6 v2 -- exact trigonometric-polynomial algebra, closed-form integration, interval evaluation and rigorous tail bounds.

Representation (Tier C design, checked by the pre-registered controls):
  * A TrigPoly is a dict {(a, b): p} meaning  sum_{a,b} p(r) * exp(i (a*w + b*lam) r),
    where w = omega_m = m pi / D (mode frequency) and lam = lambda = J pi / D, and p is an element of the polynomial ring
    QQ_I[r, w, iw, lam, ilam, Le]  (iw = 1/w, ilam = 1/lam, Le = ln eps).  Everything is exact (Gaussian rationals).
  * Integral over [lo, hi] (rational endpoints) of p(r) e^{i nu r}, nu != 0, is the exact closed form
        [ e^{i nu r} sum_j (-1)^j p^{(j)}(r) / (i nu)^{j+1} ]_lo^hi       (integration by parts carried to completion),
    nu = 0 (resonance, or the class (0,0)) uses the exact polynomial antiderivative.  So J and m stay symbolic until the
    final interval evaluation.
  * Interval evaluation uses mpmath.iv (outward rounding); every returned number is an enclosure.
  * Tail bounds: |coefficient_m| <= sum_terms C m^k / (m - J)^p for m > J, read off the same closed form.
"""
from sympy.polys.rings import ring
from sympy.polys.domains import QQ_I, QQ
from fractions import Fraction
from mpmath import iv, mp
import itertools

R, r, w, iw, lam, ilam, Le = ring('r w iw lam ilam Le', QQ_I)
I_ = R(QQ_I(0, 1))
ONE = R(1)
GEN = {'r': 0, 'w': 1, 'iw': 2, 'lam': 3, 'ilam': 4, 'Le': 5}


def q(x):
    """exact rational -> ring constant"""
    x = Fraction(x)
    return R(QQ_I(QQ(x.numerator, x.denominator), 0))


def reduce_inv(p):
    """cancel w*iw and lam*ilam in every monomial"""
    out = {}
    for mon, c in p.terms():
        mon = list(mon)
        t = min(mon[1], mon[2]); mon[1] -= t; mon[2] -= t
        t = min(mon[3], mon[4]); mon[3] -= t; mon[4] -= t
        mon = tuple(mon)
        out[mon] = out.get(mon, QQ_I(0, 0)) + c
    res = R.zero
    for mon, c in out.items():
        if c != 0:
            res += R({mon: c})
    return res


class TP:
    """trigonometric polynomial  sum_{(a,b)} p_ab(r) exp(i(a w + b lam) r)"""
    __slots__ = ('d',)

    def __init__(self, d=None):
        self.d = {k: v for k, v in (d or {}).items() if v != 0}

    @staticmethod
    def const(p):
        return TP({(0, 0): p})

    def __add__(self, o):
        if not isinstance(o, TP):
            o = TP.const(o)
        d = dict(self.d)
        for k, v in o.d.items():
            d[k] = d.get(k, R.zero) + v
        return TP(d)

    __radd__ = __add__

    def __neg__(self):
        return TP({k: -v for k, v in self.d.items()})

    def __sub__(self, o):
        return self + (-o if isinstance(o, TP) else TP.const(-o))

    def __mul__(self, o):
        if not isinstance(o, TP):
            return TP({k: reduce_inv(v * o) for k, v in self.d.items()})
        d = {}
        for (k1, v1), (k2, v2) in itertools.product(self.d.items(), o.d.items()):
            k = (k1[0] + k2[0], k1[1] + k2[1])
            d[k] = d.get(k, R.zero) + v1 * v2
        return TP({k: reduce_inv(v) for k, v in d.items()})

    __rmul__ = __mul__

    def diff(self):
        d = {}
        for (a, b), p in self.d.items():
            d[(a, b)] = reduce_inv(p.diff(r) + I_ * (a * w + b * lam) * p)
        return TP(d)

    def is_zero(self):
        return not self.d

    def nterms(self):
        return sum(len(v.terms()) for v in self.d.values())


def cosw():  return TP({(1, 0): q(Fraction(1, 2)), (-1, 0): q(Fraction(1, 2))})
def sinw():  return TP({(1, 0): -I_ / 2, (-1, 0): I_ / 2})
def cosl():  return TP({(0, 1): q(Fraction(1, 2)), (0, -1): q(Fraction(1, 2))})
def sinl():  return TP({(0, 1): -I_ / 2, (0, -1): I_ / 2})


def conj_ring(p):
    return R({mon: QQ_I(c.x, -c.y) for mon, c in p.terms()}) if p != 0 else R.zero


def check_real(tp):
    """a real-valued integrand must satisfy p_{-a,-b} = conj(p_{a,b})"""
    for (a, b), p in tp.d.items():
        if tp.d.get((-a, -b), R.zero) != conj_ring(p):
            return False
    return True


def ring_eval_r(p, x):
    """substitute r = x (Fraction) exactly"""
    x = Fraction(x)
    return p.subs(r, QQ_I(QQ(x.numerator, x.denominator), 0)) if p != 0 else p


class ClosedForm:
    """exact closed form of int_lo^hi f(r) dr for a real TrigPoly f.
    For each canonical class (a,b) (a > 0, or a == 0 and b > 0): D[e][j] = p^{(j)}(e) (ring elements without r) for both
    endpoints, plus the exact resonant value int p dr (used when a*m + b*J == 0).  Class (0,0): exact polynomial integral.
    Result = 2 Re sum_canonical + (0,0) part."""

    def __init__(self, tp, lo, hi):
        assert check_real(tp), 'integrand not real'
        self.lo, self.hi = Fraction(lo), Fraction(hi)
        self.classes = []
        self.zero_class = R.zero
        for (a, b), p in tp.d.items():
            if (a, b) == (0, 0):
                self.zero_class = self._poly_integral(p)
                continue
            if not (a > 0 or (a == 0 and b > 0)):
                continue
            deg = p.degree(r)
            D = {}
            for e in (self.lo, self.hi):
                ders, pj = [], p
                for j in range(deg + 1):
                    ders.append(ring_eval_r(pj, e))
                    pj = pj.diff(r)
                D[e] = ders
            self.classes.append(((a, b), D, self._poly_integral(p)))

    def _poly_integral(self, p):
        # antiderivative in r, exact
        res = R.zero
        for mon, c in p.terms():
            k = mon[0]
            rest = list(mon); rest[0] = 0
            base = R({tuple(rest): c})
            num = (self.hi ** (k + 1) - self.lo ** (k + 1)) / (k + 1)
            res += base * q(num)
        return res

    def vanishing_orders(self):
        """smallest j with p^{(j)}(e) != 0, per class and endpoint"""
        out = {}
        for (ab, D, _) in self.classes:
            for e, ders in D.items():
                out[(ab, str(e))] = next((j for j, v in enumerate(ders) if v != 0), None)
        return out


# ---------------------------------------------------------------- interval evaluation
def ivq(x):
    x = Fraction(x)
    return iv.mpf(x.numerator) / x.denominator


def ivQ(c):
    """PythonMPQ -> iv"""
    return iv.mpf(int(c.numerator)) / int(c.denominator)


class Evaluator:
    """Specialise a ClosedForm to fixed lam, Le (interval values); then evaluate at any mode m quickly."""

    def __init__(self, cf, lam_iv, Le_iv, Dfac_iv, J):
        self.cf, self.J = cf, J
        self.lam = lam_iv
        self.Dfac = Dfac_iv  # pi / D as interval: omega_m = m * Dfac
        self.lo, self.hi = ivq(cf.lo), ivq(cf.hi)
        self.zero = self._spec(cf.zero_class, lam_iv, Le_iv)
        self.cls = []
        for (ab, D, res) in cf.classes:
            Ds = {e: [self._spec(v, lam_iv, Le_iv) for v in ders] for e, ders in D.items()}
            self.cls.append((ab, Ds, self._spec(res, lam_iv, Le_iv)))

    @staticmethod
    def _spec(p, lam_iv, Le_iv):
        """ring element (no r) -> {k: (re, im)} Laurent coefficients in w"""
        out = {}
        for mon, c in p.terms():
            assert mon[0] == 0
            k = mon[1] - mon[2]
            fac = lam_iv ** mon[3] / lam_iv ** mon[4] * Le_iv ** mon[5]
            re, im = ivQ(c.x) * fac, ivQ(c.y) * fac
            a = out.get(k)
            out[k] = (re, im) if a is None else (a[0] + re, a[1] + im)
        return out

    @staticmethod
    def _lval(sp, wv):
        re = im = iv.mpf(0)
        for k, (a, b) in sp.items():
            f = wv ** k if k >= 0 else 1 / wv ** (-k)
            re += a * f; im += b * f
        return re, im

    def value(self, m):
        """enclosure of the real integral for mode m (m >= 1 integer)"""
        wv = self.Dfac * m
        tot = self._lval(self.zero, wv)[0]
        acc = iv.mpf(0)
        for (a, b), Ds, res in self.cls:
            if a * m + b * self.J == 0:            # resonance nu = 0: exact polynomial integral
                acc += self._lval(res, wv)[0]
                continue
            nu = a * wv + b * self.lam
            inv = 1 / nu
            for e, ders, sgn in ((self.hi, Ds[self.cf.hi], 1), (self.lo, Ds[self.cf.lo], -1)):
                # E = sum_{j even} (-1)^{j/2} p^(j)/nu^{j+1},  O = sum_{j odd} (-1)^{(j-1)/2} p^(j)/nu^{j+1}
                Er = Ei = Or = Oi = iv.mpf(0)
                pw = inv
                for j, sp in enumerate(ders):
                    if sp:
                        vr, vi = self._lval(sp, wv)
                        s = 1 if (j // 2) % 2 == 0 else -1
                        if j % 2 == 0:
                            Er += s * vr * pw; Ei += s * vi * pw
                        else:
                            Or += s * vr * pw; Oi += s * vi * pw
                    pw = pw * inv
                c, sn = iv.cos(nu * e), iv.sin(nu * e)
                # Re[(A + iB) closed form] = (O_A c + E_A s) - (O_B s - E_B c)
                acc += sgn * ((Or * c + Er * sn) - (Oi * sn - Ei * c))
        return tot + 2 * acc

    def tail_terms(self, J):
        """bound |value(m)| <= sum C m^k/(m-J)^p for m > J (classes with a = 1, |b| <= 1: |nu| >= (m-J) pi/D).
        Returns list of (C_upper (mpf), k, p)."""
        terms = []
        Dinv = 1 / self.Dfac                     # D/pi
        for k, (a, b) in self.zero.items():      # constant-in-nu class (0,0): |w^k| coefficient
            terms.append((mag(a), k, 0))
        for (aa, bb), Ds, res in self.cls:
            assert aa == 1 and abs(bb) <= 1, 'tail bound written for classes a=1, |b|<=1'
            for e, ders in Ds.items():
                for j, sp in enumerate(ders):
                    for k, (x, y) in sp.items():
                        C = (2 * (iv.mpf(mag(x)) + iv.mpf(mag(y))) * Dinv ** (j + 1)).b   # rigorous upper bound
                        terms.append((C, k, j + 1))
        return normalise_terms(terms, self.Dfac)


def mag(x):
    """rigorous upper bound of |x| for an interval x"""
    return max(abs(x.a), abs(x.b)) if isinstance(x, iv.mpf) else abs(x)


def normalise_terms(terms, Dfac):
    """convert w^k into m^k: w = m * pi/D;  negative k: m^k <= (m-J)^k (m >= m-J > 0)"""
    out = []
    for C, k, p in terms:
        C = iv.mpf(C) * (Dfac ** k if k >= 0 else 1 / Dfac ** (-k))
        C = mag(C)
        if k < 0:
            out.append((C, 0, p - k))
        else:
            out.append((C, k, p))
    return out


def merge_terms(ts):
    """sum the constants of terms with equal (k, p), rounding upwards"""
    acc = {}
    for c, k, p in ts:
        acc[(k, p)] = acc.get((k, p), iv.mpf(0)) + iv.mpf(c)
    return [(v.b, k, p) for (k, p), v in acc.items()]


def mul_terms(t1, t2):
    t1, t2 = merge_terms(t1), merge_terms(t2)
    return merge_terms([((iv.mpf(c1) * iv.mpf(c2)).b, k1 + k2, p1 + p2) for (c1, k1, p1) in t1 for (c2, k2, p2) in t2])


def tail_sum_bound(terms, J, M):
    """rigorous upper bound of  sum_{m >= M+1} sum_terms C m^k/(m-J)^p,  M >= J+1, T = M - J.
    m^k <= (1 + J/T)^k (m-J)^k for m - J > T;  sum_{n >= T+1} n^{-q} <= T^{1-q}/(q-1) (q > 1)."""
    T = M - J
    assert T >= 1
    tot = iv.mpf(0)
    for C, k, p in terms:
        qq = p - k
        if qq <= 1:
            raise ValueError(f'tail term does not decay fast enough: k={k}, p={p}')
        tot += iv.mpf(C) * (1 + iv.mpf(J) / T) ** k * iv.mpf(T) ** (1 - qq) / (qq - 1)
    return tot.b


def enclose(center, rad):
    """interval center +- rad (rad >= 0 upper bound)"""
    return iv.mpf([center.a - rad, center.b + rad])


def sympy_to_iv(e):
    """rigorous interval value of a closed SymPy number built from rationals, pi, sqrt, sin, cos, log, exp, +, *, ^int"""
    import sympy as sp
    if e.is_Integer:
        return iv.mpf(int(e))
    if e.is_Rational:
        return iv.mpf(int(e.p)) / int(e.q)
    if e is sp.pi:
        return iv.pi
    if isinstance(e, sp.Add):
        s = iv.mpf(0)
        for a in e.args:
            s += sympy_to_iv(a)
        return s
    if isinstance(e, sp.Mul):
        s = iv.mpf(1)
        for a in e.args:
            s *= sympy_to_iv(a)
        return s
    if isinstance(e, sp.Pow):
        b, x = e.args
        if x.is_Integer:
            bb = sympy_to_iv(b)
            return bb ** int(x) if int(x) >= 0 else 1 / bb ** (-int(x))
        if x == sp.Rational(1, 2):
            return iv.sqrt(sympy_to_iv(b))
        if x == -sp.Rational(1, 2):
            return 1 / iv.sqrt(sympy_to_iv(b))
    fmap = {sp.sin: iv.sin, sp.cos: iv.cos, sp.log: iv.log, sp.exp: iv.exp}
    if e.func in fmap:
        return fmap[e.func](sympy_to_iv(e.args[0]))
    raise ValueError(f'sympy_to_iv: unsupported {e.func}')


class MultiEval:
    """Faster evaluation of several ClosedForms on the same [lo, hi] at the same mode m (shared trig, shared powers).
    Same closed form as Evaluator.value, rearranged:  int p e^{i nu r} = [e^{i nu r} S]_lo^hi,
    S = sum_j (-1)^j p^(j) (i nu)^-(j+1) = y * sum_k w^k H_k(i t),  y = 1/(i nu) = -i t, t = 1/nu,
    H_k(z) = sum_j c_jk z^j (Horner).  Result = 2 Re(sum over canonical classes) + zero class."""

    def __init__(self, cfs, lam_iv, Le_iv, Dfac_iv, J):
        self.n = len(cfs)
        self.J, self.lam, self.Dfac = J, lam_iv, Dfac_iv
        self.lo, self.hi = ivq(cfs[0].lo), ivq(cfs[0].hi)
        self.classes = sorted({ab for cf in cfs for ab, _, _ in cf.classes})
        self.zero = [Evaluator._spec(cf.zero_class, lam_iv, Le_iv) for cf in cfs]
        # data[i][ab] = (res_spec, {e: (vmin, {k: [(cr, ci) or None for j = vmin..deg]})})
        self.data = []
        for cf in cfs:
            dd = {}
            for ab, D, res in cf.classes:
                ends = {}
                for e, ders in D.items():
                    specs = [Evaluator._spec(v, lam_iv, Le_iv) for v in ders]
                    nz = [j for j, s in enumerate(specs) if s]
                    if not nz:
                        continue
                    v0, deg = nz[0], nz[-1]
                    ks = sorted({k for s in specs for k in s})
                    per_k = {k: [specs[j].get(k) for j in range(v0, deg + 1)] for k in ks}
                    ends[e] = (v0, per_k)
                dd[ab] = (Evaluator._spec(res, lam_iv, Le_iv), ends)
            self.data.append(dd)
        self.e_of = {cfs[0].lo: self.lo, cfs[0].hi: self.hi}
        self.sgn = {cfs[0].lo: -1, cfs[0].hi: 1}

    def values(self, m):
        wv = self.Dfac * m
        wp = {}
        def wpow(k):
            if k not in wp:
                wp[k] = wv ** k if k >= 0 else 1 / wv ** (-k)
            return wp[k]
        out = []
        for i in range(self.n):
            out.append(Evaluator._lval(self.zero[i], wv)[0] if self.zero[i] else iv.mpf(0))
        acc = [iv.mpf(0)] * self.n
        for (a, b) in self.classes:
            if a * m + b * self.J == 0:
                for i in range(self.n):
                    if (a, b) in self.data[i]:
                        acc[i] += Evaluator._lval(self.data[i][(a, b)][0], wv)[0]
                continue
            nu = a * wv + b * self.lam
            t = 1 / nu
            cs = {}
            for e, eiv in self.e_of.items():
                cs[e] = (iv.cos(nu * eiv), iv.sin(nu * eiv))
            tpow = {}
            for i in range(self.n):
                if (a, b) not in self.data[i]:
                    continue
                for e, (v0, per_k) in self.data[i][(a, b)][1].items():
                    Sr = Si = iv.mpf(0)
                    for k, coeffs in per_k.items():
                        Hr = Hi = iv.mpf(0)
                        for c in reversed(coeffs):         # Horner in z = i t: (Hr + i Hi) z = -Hi t + i Hr t
                            Hr, Hi = -Hi * t, Hr * t
                            if c is not None:
                                Hr += c[0]; Hi += c[1]
                        f = wpow(k)
                        Sr += Hr * f; Si += Hi * f
                    # multiply by z^v0 = (i t)^v0
                    if v0 not in tpow:
                        tpow[v0] = t ** v0
                    tv = tpow[v0]
                    ph = v0 % 4                            # i^v0
                    if ph == 1:
                        Sr, Si = -Si, Sr
                    elif ph == 2:
                        Sr, Si = -Sr, -Si
                    elif ph == 3:
                        Sr, Si = Si, -Sr
                    Sr, Si = Sr * tv, Si * tv
                    # S = y * (Sr + i Si), y = -i t  ->  (t Si) + i (-t Sr)
                    Sr, Si = t * Si, -t * Sr
                    c_, s_ = cs[e]
                    acc[i] += self.sgn[e] * (c_ * Sr - s_ * Si)
        return [out[i] + 2 * acc[i] for i in range(self.n)]
