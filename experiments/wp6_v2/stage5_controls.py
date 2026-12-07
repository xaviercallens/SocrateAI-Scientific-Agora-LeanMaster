"""Stage 5: pre-registered controls before the main extraction (protocol S3.1 'Controles', order of S5.1).
  (i)   <(M^2)^2> > 0: b_0 = b_1 = 0 exactly, b_2 != 0 certified (R0 zeta)
  (ii)  P5: B(tau_S, tau_S) > 0 certified at J = 10 (first grid point), for kappa in [kappa0/4, 4 kappa0]
  (iii) negative: g == 0 through the same pipeline -> exactly 0
  (iv)  negative: second term of tau (near d = 1 - eps) -> exactly 0 (weight of the transported variation is 0 there, P1)
  (v)   structure: (L+1)^4 factor from explicit angular sums (L = 0 vs L = 2)
nice -n 19 ~/venv/bin/python -I stage5_controls.py"""
import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import Step, RESULTS
import sympy as sp
from mpmath import iv
import mpmath
from wp6lib import ClosedForm, TP, R
from wp6_model import Instance
from s1_6_driver import Coef, certified_sums, assemble, ivs

out = {}
I0 = Instance('1/4', '1/5', 'sym8')
with Step('5i <(M2)^2> > 0: b_n'):
    r = sp.Symbol('r', real=True)
    eps = sp.Rational(1, 4); D = (1 - eps)/2
    om = lambda n: sp.pi*n/D
    zeta = ((r - D/2)*(3*D/4 - r))**6
    b = sp.diff(sp.diff(zeta, r, 2) + om(1)**2*zeta, r)
    bn = {}
    for n in range(0, 4):
        phi = sp.sqrt(1/D) if n == 0 else sp.sqrt(2/D)*sp.cos(om(n)*r)
        val = sp.simplify(sp.integrate(sp.expand(b*phi), (r, D/2, 3*D/4)))
        bn[n] = val
    iv.dps = 60
    from wp6lib import sympy_to_iv as toiv
    out['b_n'] = {n: {'exact': str(v), 'enclosure': None if v == 0 else [str(toiv(v).a), str(toiv(v).b)]} for n, v in bn.items()}
    b2 = toiv(bn[2])
    out['M2_variance_positive'] = bool(bn[0] == 0 and bn[1] == 0 and (b2.a > 0 or b2.b < 0))
    print('b_n', {n: out['b_n'][n]['exact'][:80] for n in bn}, 'b2 enclosure', b2, '->', out['M2_variance_positive'])

with Step('5ii P5 B(tauS,tauS)>0 at J=10'):
    J = 10; dps = 60
    cfa, cfb = ClosedForm(I0.alpha_tau_integrand(), I0.lo, I0.hi), ClosedForm(I0.beta_tau_integrand(), I0.lo, I0.hi)
    cA, cB = Coef(cfa, I0, J, dps), Coef(cfb, I0, J, dps)
    res, info = certified_sums(cA, cB, None, None, J, dps)
    res['SQ_tg'] = res['SP_tg'] = iv.mpf(0)
    vals, signs = assemble(I0, res, dps)
    out['P5_J10'] = {'B_tt_kappa0': ivs(vals['B_tt_kappa0']), 'B_Q_tt': ivs(vals['B_Q_tt']), 'B_P_tt': ivs(vals['B_P_tt']),
                     'sign_on_kappa_range': signs['B_tt_sign_on_[k0/4,4k0]'], 'M': info['M'], 'tails': info['tails']}
    out['P5_pass_J10'] = signs['B_tt_sign_on_[k0/4,4k0]'] == '+'
    print('P5', out['P5_J10'], out['P5_pass_J10'])

with Step('5iii negative control g == 0'):
    zero_cf = ClosedForm(TP(), I0.lo, I0.hi)
    cAg, cBg = Coef(zero_cf, I0, J, dps), Coef(zero_cf, I0, J, dps)
    res0, info0 = certified_sums(cA, cB, cAg, cBg, J, dps, T0=50, Tmax=50)
    vals0, _ = assemble(I0, res0, dps)
    exact0 = all(v.a == 0 and v.b == 0 for k, v in vals0.items() if k.startswith('B_') and 'tg' in k)
    out['negative_g0'] = {k: ivs(v) for k, v in vals0.items() if 'tg' in k}
    out['negative_g0_pass'] = bool(exact0)
    print('g==0 ->', out['negative_g0'], exact0)

with Step('5iv negative control second tau term'):
    # tau_2(d): degree-17 smoothing, 0 below 1-eps-delta/2, 1 above 1-eps+delta/2: S(t) = int_0^t s^8(1-s)^8 ds / B(9,9)
    t = sp.Symbol('t')
    S = sp.integrate(t**8*(1 - t)**8, (t, 0, t))/sp.integrate(t**8*(1 - t)**8, (t, 0, 1))
    smooth_ok = [sp.simplify(S.subs(t, 0)), sp.simplify(S.subs(t, 1))] + \
                [sp.simplify(sp.diff(S, t, k).subs(t, x0)) for k in range(1, 9) for x0 in (0, 1)]
    # P1 (Tier L): the transported first variation is zero near the far end, so the quadratic-source weight there is the
    # zero trigonometric polynomial; its V-coefficients are integrals of 0.
    weight_far = TP()
    cf2 = ClosedForm(weight_far, I0.lo, I0.hi)
    out['second_tau_term'] = {'S(0),S(1),S^(k)(0,1),k=1..8': [str(x) for x in smooth_ok], 'classes_in_closed_form': len(cf2.classes),
                              'contribution': '0 exactly (zero integrand under P1)',
                              'note': 'tautological given P1: catches only a bookkeeping bug that would attach a nonzero weight there'}
    out['second_tau_term_pass'] = len(cf2.classes) == 0 and cf2.zero_class == 0 and smooth_ok[:2] == [0, 1] and all(x == 0 for x in smooth_ok[2:])
    print('second tau term', out['second_tau_term_pass'])

with Step('5v (L+1)^4 factor'):
    th, ph = sp.symbols('theta phi', real=True)
    def BL2(L):
        return sp.simplify(sp.trigsimp(sum(sp.Znm(l, mm, th, ph).expand(func=True)**2 for l in range(L + 1) for mm in range(-l, l + 1))))
    def nharm(L):
        return sum(2*l + 1 for l in range(L + 1))
    # c^(C.27) is proportional to k_y (proportional to B_L^2, C.27) times the one-loop pairing summed over the (L+1)^2
    # harmonics of the angular integral (Tier C factorisation); all other factors are L-independent.
    ratio = sp.simplify(BL2(2)*nharm(2)/(BL2(0)*nharm(0)))
    out['L_factor'] = {'B_0^2': str(BL2(0)), 'B_2^2': str(BL2(2)), 'n_harm(0), n_harm(2)': [nharm(0), nharm(2)], 'ratio': str(ratio)}
    out['L_factor_pass'] = ratio == 81
    print('L factor', out['L_factor'])

out['all_controls_pass'] = all(out[k] for k in ('M2_variance_positive', 'P5_pass_J10', 'negative_g0_pass', 'second_tau_term_pass', 'L_factor_pass'))
print('ALL CONTROLS PASS:', out['all_controls_pass'])
json.dump(out, open(os.path.join(RESULTS, 'stage5_controls.json'), 'w'), indent=1, default=str)
