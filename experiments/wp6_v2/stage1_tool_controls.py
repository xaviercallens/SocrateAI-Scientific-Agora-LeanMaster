"""Stage 1: tool controls of protocol section 5.1 -- S1.1 (linear map, re-run) and planted sums through the tail machinery.
nice -n 19 ~/venv/bin/python -I stage1_tool_controls.py"""
import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import Step, RESULTS
import sympy as sp
from mpmath import iv
from wp6lib import tail_sum_bound, enclose

out = {}
with Step('1a S1.1 linear map re-run'):
    r, l, eps, c, w, qq, p, rho = sp.symbols('r l epsilon c_y omega q p rho', real=True)
    a = 1 - eps
    Q = lambda s: qq*sp.cos(w*s); P = lambda s: p*sp.cos(w*s)
    G = lambda s: Q(s) - eps*c/2*P(s)
    T = 1 - r - l; x = r - l
    rh = lambda xi: (xi + a)/2
    up, lo = rh(x + (T - eps)), rh(x - (T - eps))
    f = sp.Rational(1, 2)*eps*(Q(up) + Q(lo)) + sp.integrate(G(rho), (rho, lo, up))
    Z = f/T
    pde = sp.simplify(sp.diff(Z, r, l) - (sp.diff(Z, r) + sp.diff(Z, l))/T)
    hyp_val = sp.simplify(Z.subs(l, a - r) - Q(r))
    hyp_mom = sp.simplify(((sp.diff(Z, r) + sp.diff(Z, l)).subs(l, a - r) - c*P(r)).subs(w, sp.Symbol('W', positive=True)))
    # axis formula used by S1.2-S1.4: on l = 0 with v = 1 - r
    v = sp.Symbol('v', positive=True)
    z_axis_formula = eps/(2*v)*(Q(0) + Q(1 - v)) + sp.integrate(G(rho), (rho, 1 - v, a))/v
    axis_generic = sp.simplify(Z.subs(l, 0).subs(r, 1 - v) - z_axis_formula)   # = eps q (cos(w a) - 1)/(2v): Q(a) vs Q(0)
    nn = sp.Symbol('n', integer=True, positive=True)
    axis = sp.simplify(axis_generic.subs(w, 2*sp.pi*nn/a))      # modes cos(pi n r / D), D = a/2: Q(a) = Q(0)
    out_axis_generic = str(axis_generic)
    out['S1.1'] = {'pde_residual': str(pde), 'hyp_value_residual': str(hyp_val),
                   'hyp_momentum_residual_omega_nonzero': str(hyp_mom), 'axis_formula_residual_generic_omega': out_axis_generic,
                   'axis_formula_residual_on_modes_omega_n': str(axis),
                   'note': 'axis formula has Q(a) where the protocol writes Q(0); equal on the symmetric modes (Q(a-r) = Q(r))'}
    ok = all(str(x) == '0' for x in (pde, hyp_val, hyp_mom, axis))
    out['S1.1']['pass'] = ok
    print('S1.1', out['S1.1'])

with Step('1b planted sums'):
    iv.dps = 60
    res = {}
    M = 2000
    # sum 1/m^4 = pi^4/90, tail bound via the S1.6 routine: terms C m^k/(m-J)^p with J = 0
    s4 = iv.mpf(0)
    for m in range(1, M + 1):
        s4 += 1 / iv.mpf(m) ** 4
    t4 = tail_sum_bound([(1, 0, 4)], 0, M)
    enc4 = enclose(s4, t4)
    ex4 = iv.pi ** 4 / 90
    res['sum_inv_m4'] = {'M': M, 'enclosure': [str(enc4.a), str(enc4.b)], 'tail_bound': str(t4),
                         'contains_exact': bool(ex4.a >= enc4.a and ex4.b <= enc4.b),
                         'excludes_exact_plus_1e-10': bool((ex4 + iv.mpf('1e-10')).a > enc4.b)}
    # sum cos(m theta)/m^2 = pi^2/6 - pi theta/2 + theta^2/4  (0 <= theta <= 2 pi), Bernoulli polynomial
    for th_s in ('1', '2/3', '5'):
        th = iv.mpf(sp.Rational(th_s).p) / sp.Rational(th_s).q
        sc = iv.mpf(0)
        for m in range(1, M + 1):
            sc += iv.cos(m * th) / iv.mpf(m) ** 2
        tc = tail_sum_bound([(1, 0, 2)], 0, M)
        enc = enclose(sc, tc)
        ex = iv.pi ** 2 / 6 - iv.pi * th / 2 + th ** 2 / 4
        res[f'sum_cos_m_theta_over_m2_theta={th_s}'] = {
            'M': M, 'enclosure': [str(enc.a), str(enc.b)], 'tail_bound': str(tc),
            'contains_exact': bool(ex.a >= enc.a and ex.b <= enc.b),
            'excludes_exact_plus_2tail': bool((ex + 2 * iv.mpf(tc) + iv.mpf('1e-6')).a > enc.b)}
    out['planted'] = res
    out['planted_pass'] = all(v['contains_exact'] for v in res.values()) and \
        all(v.get('excludes_exact_plus_1e-10', v.get('excludes_exact_plus_2tail')) for v in res.values())
    for k, v in res.items():
        print(k, v)
    print('planted pass:', out['planted_pass'])

os.makedirs(RESULTS, exist_ok=True)
json.dump(out, open(os.path.join(RESULTS, 'stage1_tool_controls.json'), 'w'), indent=1)
