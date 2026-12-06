"""Stage 4 = S1.4 (R0): P3 derivation, g = F_eps tau_S' mode coefficients with Taylor expansion (order N, remainder bound),
exact closed forms, and a non-certified quadrature cross-check against the exact F_eps.
nice -n 19 ~/venv/bin/python -I stage4_s1_4_variation.py"""
import sys, os, json, hashlib, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import Step, RESULTS, BIGDATA
import sympy as sp
from fractions import Fraction
from wp6lib import ClosedForm, Evaluator, check_real, R, r as rr_, Le as Le_
from wp6_model import Instance
from mpmath import iv, mp
import mpmath

NTAYLOR = 30
out = {'N_taylor': NTAYLOR}
with Step('4a S1.4 P3 derivation + F_eps + series checks'):
    # P3: d_y(v) = int_v^1 exp(Xi(v')) dv' (4.17c), Xi(v) = (1/4) int_eps^v s |d_s z|^2 ds (4.16).  First order in Xi:
    # d_y = (1 - v) + int_v^1 Xi(v') dv' = r + (1/4) int_eps^1 s f(s) (1 - max(s, v)) ds ; s = 1 - x, v = 1 - r gives
    # (1/4) int_0^{1-eps} min(r, x)(1 - x) f(1 - x) dx = d^(2)(r) of (C.27): positive sign.  Check the Fubini step exactly
    # for test integrands f(s) = s^k:
    s, v, vp, e = sp.symbols('s v vp epsilon', positive=True)
    fub = []
    for k in range(4):
        f = s**k
        lhs = sp.integrate(sp.integrate(s*f/4, (s, e, vp)), (vp, v, 1))
        rhs = sp.integrate(s*f/4*(1 - v), (s, e, v)) + sp.integrate(s*f/4*(1 - s), (s, v, 1))
        fub.append(str(sp.simplify(lhs - rhs)))
    out['P3_fubini_residuals_f=s^k,k<4'] = fub
    out['P3'] = ('tau(d_y) = tau_S(r + d2) = tau_S(r) + tau_S\'(r) d2 + O(d2^2); Weyl-ordered contraction <d2> = (k_y/s) F Sum n '
                 '(S1.2) gives tau_S -> tau_S + k_y F tau_S\' Sum n / s (Tier C, first order)')
    print('P3 Fubini residuals', fub)
    # F_eps closed form: derivative check + value at 0 (branch-free), as in the audit
    x, r = sp.symbols('x r', positive=True)
    F = -r - (1 - r)*sp.log(1 - r) - r*sp.log(e)
    dF_def = sp.integrate(1/(1 - x), (x, r, 1 - e))           # d/dr of int_0^{1-eps} min(r,x)/(1-x) dx
    out['F_closed_form_checks'] = {'F(0)': str(F.subs(r, 0)),
                                   'dF - dF_def': str(sp.simplify(sp.expand_log(sp.diff(F, r) - dF_def, force=True)))}
    # Taylor coefficients of F/(1-r)^2 and F/(1-r) vs the ring polynomials h2, h1
    I0 = Instance('1/4', '1/5', 'sym8')
    h2, h1 = I0.taylor_h(NTAYLOR)
    Ls = sp.Symbol('Le')
    Fs = -r - (1 - r)*sp.log(1 - r) - r*Ls
    ok = True
    for name, expr, hp in (('h2', Fs/(1 - r)**2, h2), ('h1', Fs/(1 - r), h1)):
        ser = sp.expand(sp.series(expr, r, 0, NTAYLOR + 1).removeO())
        hs = sp.expand(hp.as_expr().subs({sp.Symbol('r'): r, sp.Symbol('Le'): Ls}))
        d = sp.expand(ser - hs)
        out[f'series_check_{name}'] = str(d)
        ok &= (d == 0)
    out['series_checks_pass'] = bool(ok)
    print('F checks', out['F_closed_form_checks'], 'series pass', ok)

with Step('4b S1.4 g closed forms R0 + remainder bounds'):
    t0 = time.time()
    a_g = I0.alpha_g_integrand(NTAYLOR); b_g = I0.beta_g_integrand(NTAYLOR); q0_g = I0.q0_integrand_g(NTAYLOR)
    out['realness'] = [check_real(a_g), check_real(b_g), check_real(q0_g)]
    cfs = {'alpha_g': ClosedForm(a_g, I0.lo, I0.hi), 'beta_g': ClosedForm(b_g, I0.lo, I0.hi),
           'q0_g': ClosedForm(q0_g, I0.lo, I0.hi)}
    out['closed_forms'] = {}
    for name, cf in cfs.items():
        txt = repr({str(ab): {str(e2): [str(v) for v in ders] for e2, ders in D.items()} | {'resonant': str(res)}
                    for ab, D, res in cf.classes}) + '\nzero_class:' + str(cf.zero_class)
        h = hashlib.sha256(txt.encode()).hexdigest()
        path = os.path.join(BIGDATA, f'R0_{name}_N{NTAYLOR}_closedform.txt'); open(path, 'w').write(txt)
        nterm = sum(len(v.terms()) for ab, D, res in cf.classes for ders in D.values() for v in ders)
        out['closed_forms'][name] = {'classes': [list(c[0]) for c in cf.classes], 'endpoint_derivative_terms': nterm,
                                     'r_degree': max([len(ders) - 1 for ab, D, res in cf.classes for ders in D.values()] or [0]),
                                     'vanishing_orders': {str(k): v for k, v in cf.vanishing_orders().items()},
                                     'sha256': h}
    out['build_s'] = time.time() - t0
    iv.dps = 60
    Le_iv = iv.log(iv.mpf(1) / 4)
    R2, R1 = I0.taylor_remainders(NTAYLOR, abs(1 + Le_iv).b)
    out['taylor_remainder_sup'] = {'F/(1-r)^2': str(R2), 'F/(1-r)': str(R1),
                                   'below_1e-40': bool(R2 < mpmath.mpf('1e-40') and R1 < mpmath.mpf('1e-40'))}
    print(json.dumps(out['closed_forms'], indent=0)[:800]); print(out['taylor_remainder_sup'], 'build', out['build_s'])

with Step('4c S1.4 quadrature cross-check (tool, non-certified)'):
    D = I0.D
    Dfac = iv.pi * D.denominator / D.numerator
    mp.dps = 50
    lo, hi = mpmath.mpf(3) / 160, mpmath.mpf(3) / 80
    eps_ = mpmath.mpf(1) / 4; Dm = mpmath.mpf(3) / 8
    Ff = lambda x: -x - (1 - x) * mpmath.log(1 - x) - x * mpmath.log(eps_)
    checks = []
    def build(J, dps):
        iv.dps = dps
        Df = iv.pi * D.denominator / D.numerator
        return {k: Evaluator(cf, Df * J, iv.log(iv.mpf(1) / 4), Df, J) for k, cf in cfs.items()}
    for J in (10, 160):
        E60, E200 = build(J, 60), build(J, 200)
        iv.dps = 60
        E = E60
        lamf = J * mpmath.pi / Dm
        Pp = lambda x: (x - lo) * (hi - x)
        psi = lambda x: Pp(x) ** 8
        dpsi = lambda x: 8 * Pp(x) ** 7 * (hi + lo - 2 * x)
        ddpsi = lambda x: 56 * Pp(x) ** 6 * (hi + lo - 2 * x) ** 2 - 16 * Pp(x) ** 7
        up = lambda x: (dpsi(x) * (1 + mpmath.cos(lamf * x)) - psi(x) * lamf * mpmath.sin(lamf * x)) / lamf
        upp = lambda x: (ddpsi(x) * (1 + mpmath.cos(lamf * x)) - 2 * dpsi(x) * lamf * mpmath.sin(lamf * x)
                         - psi(x) * lamf ** 2 * mpmath.cos(lamf * x)) / lamf
        tauSp = lambda x: -2 * (1 - x) * up(x) + (1 - x) ** 2 * upp(x)   # analytic (mpmath.diff was too noisy)
        g = lambda x: Ff(x) * tauSp(x)
        nodes = mpmath.linspace(lo, hi, 40)
        q0q = eps_ / 2 * mpmath.quad(lambda x: g(x) / (1 - x) ** 2, nodes)
        q0v = E['q0_g'].value(1)
        for m in (1, J, J + 1, 2 * J + 7):
            wf = m * mpmath.pi / Dm
            Wq = lambda x: eps_ / 2 * mpmath.cos(wf * x) - mpmath.sin(wf * x) / wf
            Wqp = lambda x: -eps_ / 2 * wf * mpmath.sin(wf * x) - mpmath.cos(wf * x)
            ag = mpmath.quad(lambda x: g(x) * (Wq(x) / (1 - x) ** 2 + Wqp(x) / (1 - x)), nodes)
            bg = mpmath.quad(lambda x: g(x) * (mpmath.sin(wf * x) / wf / (1 - x) ** 2 + mpmath.cos(wf * x) / (1 - x)), nodes)
            near = abs(m - J) <= 8 or m <= 8          # protocol S1.6: 200 digits near resonance (and, here, small m)
            iv.dps = 200 if near else 60
            EE = E200 if near else E60
            va, vb = EE['alpha_g'].value(m), EE['beta_g'].value(m)
            iv.dps = 60
            checks.append({'J': J, 'm': m, 'digits': 200 if near else 60, 'alpha_g_mid': mpmath.nstr(mpmath.mpf(va.mid), 15),
                           'alpha_g_quad': mpmath.nstr(ag, 15),
                           'alpha_rel_width': float(mpmath.mpf(va.delta) / abs(ag)),
                           'alpha_rel': float(abs(mpmath.mpf(va.mid) / ag - 1)), 'beta_rel': float(abs(mpmath.mpf(vb.mid) / bg - 1))})
            iv.dps = 60
            w60 = E60['alpha_g'].value(m)
            checks[-1]['alpha_rel_width_at_60_digits'] = float(mpmath.mpf(w60.delta) / abs(ag))
        checks.append({'J': J, 'q0_g_mid': mpmath.nstr(mpmath.mpf(q0v.mid), 15), 'q0_g_quad': mpmath.nstr(q0q, 15),
                       'q0_rel': float(abs(mpmath.mpf(q0v.mid) / q0q - 1))})
    out['cross_checks'] = checks
    out['cross_checks_pass'] = all(all(v < 1e-15 for k, v in c.items() if k.endswith('_rel') or k == 'alpha_rel_width') for c in checks)
    for c in checks:
        print(c)
    print('cross-check pass', out['cross_checks_pass'])
json.dump(out, open(os.path.join(RESULTS, 'stage4_s1_4.json'), 'w'), indent=1)
