"""WP6 v3 tool tests (DEVIATIONS V3-D9) -- no new quantity of the frozen instance is evaluated here.
 (i)  V_Q[tau](.) functional code applied to the Taylor polynomial of cos(w_m x) (with Lagrange remainder) must reproduce
      v2's alpha_m[tS] and alpha_m[g] (v2 quantities, incl. the Q(0) constant c0[g]) at R0, J = 10, a few m.
 (ii) kernel Taylor/Cauchy code on a synthetic profile b_syn = zeta' (not b): K_syn(x) and K_syn'(x) at x in {0, delta/4,
      delta/2} against the mode sum sum_n bh_n^syn ph_n(x)/(2n) with a rigorous tail.
"""
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common3
from common3 import Step, RESULTS, NTAYLOR, jdump
import os, sys, time, json
from fractions import Fraction
import sympy as sp
import mpmath
from mpmath import iv
from wp6lib import ClosedForm, Evaluator, TP, R, r, q, sinw, ivq, mag, tail_sum_bound
from wp6_model import Instance
from s1_6_driver import ModeBatch
from kernel3 import RatPoly, KernelPoly, VQ_tauS, VQ_g, poly_moments, logsin_taylor
from v3lib import zeta_poly

out = {}


class CosPoly:
    """Taylor polynomial of cos(w x) about x0 on |x - x0| <= h, interval coefficients, Lagrange remainders"""

    def __init__(self, wv, x0, h, N):
        self.x0, self.hx = Fraction(x0), Fraction(h)
        c0, s0 = iv.cos(wv * ivq(x0)), iv.sin(wv * ivq(x0))
        self.coef = []
        fact = iv.mpf(1)
        for k in range(N + 1):
            if k > 0:
                fact *= k
            d = [c0, -s0, -c0, s0][k % 4]            # k-th derivative of cos at x0, divided by w^k
            self.coef.append(d * wv ** k / fact)
        hv = ivq(h)
        self.eK = ((wv * hv) ** (N + 1) / (fact * (N + 1))).b
        self.eKp = (wv * (wv * hv) ** N / fact).b


PREV = json.load(open(os.path.join(RESULTS, 'tooltests.json'))) if os.path.exists(os.path.join(RESULTS, 'tooltests.json')) else {}
if PREV.get('i_pass'):
    out['i'], out['i_pass'] = PREV['i'], PREV['i_pass']
else:
  with Step('tooltest (i) V_Q functional vs v2 alpha_m', 'V3-D9 tool test'):
    inst = Instance('1/4', '1/5', 'sym8')
    J = 10; dps = 60
    iv.dps = dps
    D = inst.D
    Dfac = iv.pi * D.denominator / D.numerator
    lam = Dfac * J
    Le = iv.log(ivq(inst.eps))
    cfs = {'alpha_tau': ClosedForm(inst.alpha_tau_integrand(), inst.lo, inst.hi),
           'beta_tau': ClosedForm(inst.beta_tau_integrand(), inst.lo, inst.hi),
           'alpha_g': ClosedForm(inst.alpha_g_integrand(NTAYLOR), inst.lo, inst.hi),
           'beta_g': ClosedForm(inst.beta_g_integrand(NTAYLOR), inst.lo, inst.hi),
           'q0_g': ClosedForm(inst.q0_integrand_g(NTAYLOR), inst.lo, inst.hi)}
    batch = ModeBatch(cfs, inst, J, dps, NTAYLOR)
    rows = []
    for m in (1, 3, 10, 17):
        iv.dps = dps
        at, bt, ag, bg = batch.values(m)
        iv.dps = dps
        wv = Dfac * m
        x0, h = inst.delta / 4, inst.delta / 4
        t0 = time.time()
        P = RatPoly(CosPoly(wv, x0, h, 70))
        vt, it = VQ_tauS(inst, P, J, dps, lam, Le, Dfac)
        vg, ig = VQ_g(inst, P, J, dps, lam, Le, Dfac, NTAYLOR)
        ok_t = not (vt.b < at.a or at.b < vt.a)
        ok_g = not (vg.b < ag.a or ag.b < vg.a)
        rel_t = mpmath.mpf(abs((vt.mid - at.mid) / at.mid).b)
        rel_g = mpmath.mpf(abs((vg.mid - ag.mid) / ag.mid).b)
        rows.append({'m': m, 'tauS_intersect': ok_t, 'g_intersect': ok_g, 'rel_diff_tauS': mpmath.nstr(rel_t, 3),
                     'rel_diff_g': mpmath.nstr(rel_g, 3), 'err_tauS': it['error_bound'], 'err_g': ig['error_bound'],
                     'rdeg_tauS': it['r_degree'], 'rdeg_g': ig['r_degree'], 'wall_s': round(time.time() - t0, 1)})
        print(rows[-1], flush=True)
    out['i'] = rows
    out['i_pass'] = all(x['tauS_intersect'] and x['g_intersect'] for x in rows)

with Step('tooltest (ii) kernel code on synthetic b_syn = zeta\'', 'V3-D9 tool test'):
    iv.dps = 60
    D = Fraction(3, 8)
    rr = sp.Symbol('r')
    zeta = ((rr - sp.Rational(3, 16)) * (sp.Rational(9, 32) - rr)) ** 6
    bs = sp.Poly(sp.diff(zeta, rr), rr)
    lo, hi = D / 2, 3 * D / 4
    cb, hb = (lo + hi) / 2, (hi - lo) / 2
    delta = D / 5
    x0, hx = delta / 4, delta / 4
    Bex = poly_moments(bs, sp.Rational(lo.numerator, lo.denominator), sp.Rational(hi.numerator, hi.denominator),
                       sp.Rational(cb.numerator, cb.denominator), 200)
    B = [iv.mpf(int(sp.numer(v))) / int(sp.denom(v)) for v in Bex]
    # L1 bound: width * sup |b_syn| (interval evaluation on [lo, hi])
    X = iv.mpf([ivq(lo).a, ivq(hi).b])
    acc = iv.mpf(0)
    for (k,), c in bs.terms():
        acc += (iv.mpf(int(sp.numer(c))) / int(sp.denom(c))) * X ** k
    L1 = (ivq(hi - lo) * mag(acc)).b
    t0 = time.time()
    kp = KernelPoly(D, B, L1, cb, hb, x0, hx)
    P = RatPoly(kp)
    out['ii_kernel_info'] = kp.info
    out['ii_build_s'] = round(time.time() - t0, 1)
    # mode sum: bh_n^syn = sqrt(2/D) w_n Z_n
    cf = ClosedForm(TP.const(zeta_poly(D)) * sinw(), lo, hi)
    Dfac = iv.pi * D.denominator / D.numerator
    E = Evaluator(cf, iv.mpf(1), iv.mpf(0), Dfac, 0)
    nf = iv.sqrt(2 / ivq(D))
    Nm = 3000
    xs = [Fraction(0), x0, 2 * x0]
    sums = {x: [iv.mpf(0), iv.mpf(0)] for x in xs}
    for n in range(1, Nm + 1):
        w = Dfac * n
        bn = nf * w * E.value(n)
        for x in xs:
            sums[x][0] += bn * nf * iv.cos(w * ivq(x)) / (2 * n)
            sums[x][1] += bn * nf * (-w * iv.sin(w * ivq(x))) / (2 * n)
    # tail: |Z_n| <= sum C n^(k-p);  |bh_n| <= nf (pi/D) n |Z_n|;  value term /(2n), derivative term * w/(2n) = (pi/D)/2
    tt = E.tail_terms(0)
    tv, td = iv.mpf(0), iv.mpf(0)
    for C, k, p in tt:
        e1 = p - k - 1 + 1          # value: n^(1+k-p) / n = n^-(p-k)
        tv += nf * (Dfac) * iv.mpf(C) * nf / 2 * iv.mpf(Nm) ** (1 - (p - k)) / ((p - k) - 1)
        td += nf * (Dfac) ** 2 * iv.mpf(C) * nf / 2 * iv.mpf(Nm) ** (1 - (p - k - 1)) / ((p - k - 1) - 1)
    rows = []
    for x in xs:
        pv = ivq(P.value_at(x))
        pd = ivq(sum(j * cj * (x - P.x0) ** (j - 1) for j, cj in enumerate(P.c) if j > 0))
        posv = iv.mpf([pv.a - P.err, pv.b + P.err]); posd = iv.mpf([pd.a - P.errp, pd.b + P.errp])
        mv = iv.mpf([sums[x][0].a - tv.b, sums[x][0].b + tv.b]); md = iv.mpf([sums[x][1].a - td.b, sums[x][1].b + td.b])
        rows.append({'x': str(x), 'K_pos': [mpmath.nstr(mpmath.mpf(posv.a), 25), mpmath.nstr(mpmath.mpf(posv.b), 25)],
                     'K_modes': [mpmath.nstr(mpmath.mpf(mv.a), 25), mpmath.nstr(mpmath.mpf(mv.b), 25)],
                     'K_intersect': not (posv.b < mv.a or mv.b < posv.a),
                     'Kp_intersect': not (posd.b < md.a or md.b < posd.a),
                     'K_rel_diff': mpmath.nstr(mpmath.mpf(abs((posv.mid - mv.mid) / mv.mid).b), 3),
                     'Kp_rel_diff': mpmath.nstr(mpmath.mpf(abs((posd.mid - md.mid) / md.mid).b), 3)})
        print(rows[-1], flush=True)
    out['ii'] = rows
    out['ii_pass'] = all(x['K_intersect'] and x['Kp_intersect'] for x in rows)
    out['ii_mode_tail'] = [mpmath.nstr(tv.b, 3), mpmath.nstr(td.b, 3)]
print('PASS (i)', out['i_pass'], ' PASS (ii)', out['ii_pass'])
jdump(out, os.path.join(RESULTS, 'tooltests.json'))
