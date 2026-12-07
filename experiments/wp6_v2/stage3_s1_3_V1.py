"""Stage 3 = S1.3 (R0): reduced form of V^1[tau_S] (exact, generic Q, P), Q(0) coefficient, mode 0 (alpha_0 = beta_0 = 0),
closed forms alpha_m(J), beta_m(J) with J and m symbolic, resonant case m = J, and a non-certified quadrature cross-check.
nice -n 19 ~/venv/bin/python -I stage3_s1_3_V1.py"""
import sys, os, json, hashlib, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import Step, RESULTS, BIGDATA
import sympy as sp
from fractions import Fraction
from wp6lib import TP, R, r, w, iw, lam, ilam, Le, q, ClosedForm, Evaluator, check_real, ring_eval_r
from wp6_model import Instance
from mpmath import iv, mp
import mpmath

out = {}
with Step('3a S1.3 reduced form identity (generic Q,P)'):
    x = sp.Symbol('r')
    eps, cy, Q0 = sp.symbols('epsilon c_y Q0')
    Q, P, u, Gi = sp.Function('Q'), sp.Function('P'), sp.Function('u'), sp.Function('Gi')
    G = Q(x) - eps*cy/2*P(x)
    W = eps/2*(Q0 + Q(x)) + Gi(x)                          # Gi(r) = int_r^a G, so Gi' = -G
    tau = (1 - x)**2*sp.diff(u(x), x)
    I_direct = tau*sp.diff(W/(1 - x), x)
    I_red = sp.diff(u(x), x)*(eps/2*Q(x) + eps/2*(1 - x)*sp.diff(Q(x), x) - (1 - x)*G) + u(x)*G
    X = u(x)*(eps/2*Q0 + Gi(x))
    resid = sp.simplify((I_direct - I_red - sp.diff(X, x)).subs(sp.Derivative(Gi(x), x), -G).doit())
    out['reduced_form_identity'] = {'I_direct - I_reduced - d/dr[u (eps Q0/2 + int_r^a G)]': str(resid),
                                    'note': 'boundary term u*(...) vanishes at lo, hi because u does (checked exactly below)'}
    print('reduced form residual:', resid)

with Step('3b S1.3 exact structure + closed forms R0'):
    I0 = Instance('1/4', '1/5', 'sym8')
    out['u_vanishes_at_endpoints'] = I0.u_vanishes_at_endpoints()
    out['Q0_coefficient_tauS'] = '(eps/2) int tau_S/(1-r)^2 = (eps/2)[u]_lo^hi = 0 exactly' if out['u_vanishes_at_endpoints'] else 'NONZERO?'
    # mode 0 (phi_0 = const): W_q = (eps/2)(1+1) + (a - r), W_q' = -1 ; beta: W = -(a - r), W' = 1   (a = 1 - eps)
    a_ = 1 - I0.eps
    W0 = TP.const(q(I0.eps) + q(a_) - r); W0p = TP.const(R(-1))
    alpha0 = I0.up * W0 + TP.const(1 - r) * I0.up * W0p
    Wb0 = TP.const(r - q(a_)); Wb0p = TP.const(R(1))
    beta0 = I0.up * Wb0 + TP.const(1 - r) * I0.up * Wb0p
    # beta0 integrand = eps * u' : total derivative of eps*u, which vanishes at both ends
    beta0_minus_deriv = beta0 - (I0.u * q(I0.eps)).diff()
    out['alpha_0[tau_S]'] = 'integrand identically 0' if alpha0.is_zero() else 'NONZERO integrand'
    out['beta_0[tau_S]'] = 'integrand = d/dr(eps u), u = 0 at ends -> 0' if (beta0_minus_deriv.is_zero() and out['u_vanishes_at_endpoints']) else 'CHECK FAILED'
    print('alpha0:', out['alpha_0[tau_S]'], '| beta0:', out['beta_0[tau_S]'])
    t0 = time.time()
    a_t, b_t = I0.alpha_tau_integrand(), I0.beta_tau_integrand()
    a_r, b_r = I0.alpha_tau_reduced_integrand(), I0.beta_tau_reduced_integrand()
    cfs = {name: ClosedForm(tp, I0.lo, I0.hi) for name, tp in
           (('alpha_tau', a_t), ('beta_tau', b_t), ('alpha_tau_reduced', a_r), ('beta_tau_reduced', b_r))}
    out['closed_forms'] = {}
    os.makedirs(BIGDATA, exist_ok=True)
    for name, cf in cfs.items():
        txt = repr({str(ab): {str(e): [str(v) for v in ders] for e, ders in D.items()} | {'resonant': str(res)}
                    for ab, D, res in cf.classes}) + '\nzero_class:' + str(cf.zero_class)
        h = hashlib.sha256(txt.encode()).hexdigest()
        path = os.path.join(BIGDATA, f'R0_{name}_closedform.txt'); open(path, 'w').write(txt)
        nterm = sum(len(v.terms()) for ab, D, res in cf.classes for ders in D.values() for v in ders)
        out['closed_forms'][name] = {'classes': [list(c[0]) for c in cf.classes], 'endpoint_derivative_terms': nterm,
                                     'vanishing_orders': {str(k): v for k, v in cf.vanishing_orders().items()},
                                     'sha256': h, 'file': path}
    out['closed_form_build_s'] = time.time() - t0
    print(json.dumps(out['closed_forms'], indent=0)[:1500])

with Step('3c S1.3 numeric cross-checks (tool, non-certified quadrature)'):
    iv.dps = 60
    checks = []
    D = I0.D
    Dfac = iv.pi * D.denominator / D.numerator
    Lev = iv.log(iv.mpf(I0.eps.numerator) / I0.eps.denominator)
    mp.dps = 50     # 30 digits were not enough for the quadrature (checked: dps 30 vs 50 differ at 1e-14)
    lo, hi = mpmath.mpf(I0.lo.numerator) / I0.lo.denominator, mpmath.mpf(I0.hi.numerator) / I0.hi.denominator
    eps_ = mpmath.mpf(1) / 4; Dm = mpmath.mpf(3) / 8
    for J in (10, 40, 160):
        E = {k: Evaluator(cf, Dfac * J, Lev, Dfac, J) for k, cf in cfs.items()}
        lamf = J * mpmath.pi / Dm
        psi = lambda x: ((x - lo) * (hi - x)) ** 8
        dpsi = lambda x: 8 * ((x - lo) * (hi - x)) ** 7 * (hi + lo - 2 * x)
        up = lambda x: (dpsi(x) * (1 + mpmath.cos(lamf * x)) - psi(x) * lamf * mpmath.sin(lamf * x)) / lamf
        for m in sorted({1, 2, J - 1, J, J + 1, 3 * J, J + 300}):
            wf = m * mpmath.pi / Dm
            fa = lambda x: up(x) * (eps_ / 2 * mpmath.cos(wf * x) - mpmath.sin(wf * x) / wf) + (1 - x) * up(x) * (-eps_ / 2 * wf * mpmath.sin(wf * x) - mpmath.cos(wf * x))
            fb = lambda x: up(x) * mpmath.sin(wf * x) / wf + (1 - x) * up(x) * mpmath.cos(wf * x)
            qa = mpmath.quad(fa, mpmath.linspace(lo, hi, 60)); qb = mpmath.quad(fb, mpmath.linspace(lo, hi, 60))
            va, vb, var, vbr = (E[k].value(m) for k in ('alpha_tau', 'beta_tau', 'alpha_tau_reduced', 'beta_tau_reduced'))
            ov = lambda A, B: bool(not (A.b < B.a or A.a > B.b))
            rel = lambda v, qv: float(abs((mpmath.mpf(v.mid) - qv) / qv)) if qv != 0 else None
            checks.append({'J': J, 'm': m, 'alpha_mid': mpmath.nstr(mpmath.mpf(va.mid), 12), 'alpha_quad': mpmath.nstr(qa, 12),
                           'alpha_rel_diff_quad': rel(va, qa), 'beta_rel_diff_quad': rel(vb, qb),
                           'direct_vs_reduced_overlap_alpha': ov(va, var), 'direct_vs_reduced_overlap_beta': ov(vb, vbr),
                           'alpha_rel_width': float(mpmath.mpf(va.delta) / abs(mpmath.mpf(va.mid)))})
    out['cross_checks'] = checks
    out['cross_checks_pass'] = all(c['direct_vs_reduced_overlap_alpha'] and c['direct_vs_reduced_overlap_beta'] and
                                   c['alpha_rel_diff_quad'] < 1e-20 and c['beta_rel_diff_quad'] < 1e-20 for c in checks)
    for c in checks:
        print(c)
    print('cross checks pass:', out['cross_checks_pass'])
json.dump(out, open(os.path.join(RESULTS, 'stage3_s1_3.json'), 'w'), indent=1)
