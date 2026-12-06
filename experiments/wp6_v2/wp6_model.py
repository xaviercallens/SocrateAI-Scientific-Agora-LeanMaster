"""WP6 v2 -- the frozen instance (protocol section 2) as exact trigonometric polynomials, and the mode-coefficient integrands.

Mode m >= 1 uses the unnormalised cos(w r); the orthonormal factor sqrt(2/D) retained by S1.2 is applied at assembly
(coefficient products carry 2/D).  Axis map (S1.1): z(v = 1-r) = W(r)/(1-r),
  W = (eps/2)(Q(0) + Q(r)) + int_r^a [Q - (eps c_y/2) P],   V[tau] = int tau(r) d/dr[W/(1-r)] dr
    = int tau [ W/(1-r)^2 + W'/(1-r) ] dr.
Position coefficient alpha_m[tau]: Q = cos(w r):  W_q = (eps/2)(1 + cos w r) - sin(w r)/w   (w a = 2 pi m).
Momentum coefficient beta_m[tau] (V's p_m-coefficient is (eps c_y/2) beta_m): W = sin(w r)/w, W' = cos(w r).
"""
from fractions import Fraction
import math
from wp6lib import TP, R, r, w, iw, lam, ilam, Le, q, I_, cosw, sinw, cosl, sinl, reduce_inv
from mpmath import iv


class Instance:
    def __init__(self, eps, delta_over_D, psi_kind, k=8):
        self.eps = Fraction(eps)
        self.D = (1 - self.eps) / 2
        self.delta = self.D * Fraction(delta_over_D)
        self.lo, self.hi = self.delta / 4, self.delta / 2
        self.psi_kind = psi_kind
        lo, hi = q(self.lo), q(self.hi)
        if psi_kind == 'sym8':
            psi = ((r - lo) * (hi - r)) ** 8
        elif psi_kind == 'asym8_12':
            psi = (r - lo) ** 8 * (hi - r) ** 12
        else:
            raise ValueError(psi_kind)
        self.psi = TP.const(psi)
        one = TP.const(R(1))
        # u = psi (1 + cos lam r)/lam
        self.u = self.psi * (one + cosl()) * ilam
        self.up = self.u.diff()
        omr = TP.const(1 - r)
        self.tauS = omr * omr * self.up
        self.tauSp = self.tauS.diff()
        e2 = q(self.eps / 2)
        # W_q without its Q(0) part (eps/2)*phi_m(0); the Q(0) part is handled separately (q0_coefficient)
        self.Wq = cosw() * e2 - sinw() * iw
        self.Wqp = self.Wq.diff()
        self.Wp = sinw() * iw
        self.Wpp = self.Wp.diff()          # = cos w r

    # ---- Q(0) coefficient: (eps/2) int tau/(1-r)^2 dr  (times phi_m(0) = 1 in the unnormalised basis)
    def u_vanishes_at_endpoints(self):
        from wp6lib import ring_eval_r
        return all(ring_eval_r(p, e) == 0 for p in self.u.d.values() for e in (self.lo, self.hi))

    def q0_integrand_g(self, N):
        h2, h1 = self.taylor_h(N)
        return self.tauSp * h2 * q(self.eps / 2)

    # ---- tau_S: exact (tau_S/(1-r)^2 = u', tau_S/(1-r) = (1-r) u')
    def alpha_tau_integrand(self):
        return self.up * self.Wq + TP.const(1 - r) * self.up * self.Wqp

    def beta_tau_integrand(self):
        return self.up * self.Wp + TP.const(1 - r) * self.up * self.Wpp

    def alpha_tau_reduced_integrand(self):
        """protocol S1.3 reduced form: u'[(eps/2)Q + (eps/2)(1-r)Q' - (1-r)G] + u G, G = Q (position part)"""
        e2 = q(self.eps / 2)
        Q = cosw(); Qp = Q.diff()
        # reduced form minus its Q(0)-free check: the Q(0) part of the reduced form is absent by construction
        return self.up * (Q * e2 + TP.const(1 - r) * Qp * e2 - TP.const(1 - r) * Q) + self.u * Q

    def beta_tau_reduced_integrand(self):
        """momentum part of the reduced form: G_p = -(eps c_y/2) P  ->  coefficient (eps c_y/2) * [-u(1-r)phi']"""
        return -(self.u * TP.const(1 - r) * cosw().diff())

    # ---- g = F_eps tau_S'
    def taylor_h(self, N):
        """Taylor polynomials (degree N, about r = 0) of F/(1-r)^2 and F/(1-r), F = -r - (1-r)ln(1-r) - r ln eps:
           F/(1-r)^2 = -(1+Le) sum n r^n + sum H_n r^n ;  F/(1-r) = -(1+Le) sum r^n + sum r^n / n."""
        h2 = R.zero; h1 = R.zero
        H = Fraction(0)
        for n in range(1, N + 1):
            H += Fraction(1, n)
            h2 += (-(1 + Le) * q(n) + q(H)) * r ** n
            h1 += (-(1 + Le) + q(Fraction(1, n))) * r ** n
        return h2, h1

    def taylor_remainders(self, N, Le_abs_1p):
        """rigorous sup over [0, hi] of the Taylor remainders (all series have nonnegative coefficients, so the remainder
        is increasing in r and bounded by the full tail at x = hi).  Le_abs_1p = upper bound of |1 + ln eps|."""
        x = iv.mpf(self.hi.numerator) / self.hi.denominator
        rho_a = x ** (N + 1) * ((N + 1) - N * x) / (1 - x) ** 2      # sum_{n>N} n x^n
        rho_b = rho_a                                                  # sum_{n>N} H_n x^n <= sum n x^n (H_n <= n)
        rho_c = x ** (N + 1) / (1 - x)                                 # sum_{n>N} x^n
        rho_d = x ** (N + 1) / ((N + 1) * (1 - x))                     # sum_{n>N} x^n / n
        R2 = Le_abs_1p * rho_a + rho_b
        R1 = Le_abs_1p * rho_c + rho_d
        return R2.b, R1.b

    def alpha_g_integrand(self, N):
        h2, h1 = self.taylor_h(N)
        return self.tauSp * (self.Wq * h2 + self.Wqp * h1)

    def beta_g_integrand(self, N):
        h2, h1 = self.taylor_h(N)
        return self.tauSp * (self.Wp * h2 + self.Wpp * h1)

    # ---- sup bounds over [lo, hi] for remainder control
    def sup_tp(self, tp, lam_iv, Le_iv):
        """rigorous upper bound of sup_{[lo,hi]} |tp| (|exp(i..)| = 1; Taylor shift to the centre c, |t| <= h)"""
        c = (self.lo + self.hi) / 2; h = (self.hi - self.lo) / 2
        hiv = iv.mpf(h.numerator) / h.denominator
        tot = iv.mpf(0)
        for (a, b), p in tp.d.items():
            assert a == 0, 'sup bound written for w-free trig polys'
            ps = p.compose(r, r + q(c))
            for mon, cf in ps.terms():
                val = (iv.mpf(int(cf.x.numerator)) / int(cf.x.denominator)) ** 2 + \
                      (iv.mpf(int(cf.y.numerator)) / int(cf.y.denominator)) ** 2
                val = iv.sqrt(val) * lam_iv ** mon[3] / lam_iv ** mon[4] * abs(Le_iv) ** mon[5] * hiv ** mon[0]
                assert mon[1] == 0 and mon[2] == 0
                tot += val
        return tot.b
