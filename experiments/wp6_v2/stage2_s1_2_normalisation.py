"""Stage 2 = S1.2: exact mode-by-mode variance of d_x z^(1) on the axis, coefficient of n, integration against
(1/4) min(r,x)(1-x), comparison with (k_y/s) F_eps(r) of (C.27) in the orthonormal candidate basis.
nice -n 19 ~/venv/bin/python -I stage2_s1_2_normalisation.py"""
import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import Step, RESULTS
import sympy as sp

out = {}
with Step('2 S1.2 <d2> and normalisation'):
    x, rr = sp.symbols('x r', positive=True)
    eps = sp.Symbol('epsilon', positive=True)
    n = sp.Symbol('n', positive=True, integer=True)
    s, cy, hbar, B2 = sp.symbols('s c_y hbar B2', positive=True)
    D = (1 - eps)/2; a = 1 - eps
    om = sp.pi*n/D; om1 = sp.pi/D
    kappa = cy*hbar*s
    th = sp.Symbol('theta')                       # theta = omega_n x, kept as an independent symbol
    def coeff_n(Nb):
        # q-mode: Q = q Nb cos(om rho); W = (eps/2)(Q(0)+Q(x)) + int_x^a Q ;  Z(x) = z(v = 1-x) = W/(1-x)
        Wq = eps/2*Nb*(1 + sp.cos(th)) - Nb*sp.sin(th)/om          # int_x^a cos(om rho) = -sin(om x)/om (om a = 2 pi n)
        Wq_x = -eps/2*Nb*om*sp.sin(th) - Nb*sp.cos(th)               # d/dx with d theta/dx = om
        dZq = Wq/(1 - x)**2 + Wq_x/(1 - x)
        # p-mode: P = p Nb cos(om rho) (self-dual); W = -(eps c_y/2) int_x^a P = (eps c_y/2) Nb sin(om x)/om
        Wp = eps*cy/2*Nb*sp.sin(th)/om
        Wp_x = eps*cy/2*Nb*sp.cos(th)
        dZp = Wp/(1 - x)**2 + Wp_x/(1 - x)
        var = dZq**2/(2*s*n) + dZp**2*hbar**2*s*n/2                  # (Dq_n)^2 = 1/(2sn), (Dp_n)^2 = hbar^2 s n/2
        var = sp.expand(sp.expand_trig(var))
        # non-oscillating part: replace sin^2 -> 1/2, cos^2 -> 1/2, sin cos -> 0, sin -> 0, cos -> 0 (average over theta)
        avg = sp.integrate(var, (th, 0, 2*sp.pi))/(2*sp.pi)
        avg = sp.expand(avg)
        tt = sp.Symbol('t', positive=True)                      # t = 1/n: expansion in powers of n
        ser = sp.expand(sp.simplify(avg.subs(n, 1/tt)*tt**3))   # avg * t^3 is a polynomial in t (checked below)
        poly = sp.Poly(ser, tt)
        assert all(sp.simplify(cf.diff(tt)) == 0 for cf in poly.coeffs())
        cdict = {mon[0] - 3: sp.simplify(cf) for mon, cf in zip(poly.monoms(), poly.coeffs())}   # power of t
        c1 = cdict.get(-1, sp.Integer(0))                       # t^-1 = n^1
        rest = {f'n^{-k}': str(v) for k, v in cdict.items() if k != -1}
        assert all(k >= 0 for k in cdict if k != -1), 'growth faster than n'
        return c1, rest, var
    res = {}
    for name, Nb in (('orthonormal sqrt(2/D)', sp.sqrt(2/D)), ('unnormalised cos', sp.Integer(1))):
        c1, rest, var = coeff_n(Nb)
        per_pol = c1
        total = 2*B2*per_pol                                          # two polarizations, angular sum B_L^2 at fixed angle
        # <d2>(r) coefficient of sum n = (1/4) int min(r,x)(1-x) total dx.  If total = T0/(1-x)^2 with T0 x-independent,
        # this is (T0/4) int min(r,x)/(1-x) dx = (T0/4) F_eps(r) by the definition of F_eps in (C.27); no closed form needed.
        T0 = sp.simplify(total*(1 - x)**2)
        x_indep = sp.simplify(sp.diff(T0, x)) == 0
        ky = eps**2*B2/(16*D)*(om1**2 + kappa**2)
        diff = sp.simplify(T0/4 - ky/s)
        ratio = sp.simplify((T0/4)/(ky/s))
        res[name] = {'coeff_of_n_per_polarization_noosc': str(c1), 'lower_order_noosc_part': rest,
                     'T0_x_independent': bool(x_indep),
                     'coeff_of_sum_n_in_<d2>_minus_ky_F_over_s': str(diff), 'ratio_to_ky_F_over_s': str(ratio)}
        print(name, res[name])
    out['S1.2'] = res
    out['S1.2']['retained_basis'] = 'orthonormal sqrt(2/D)' if res['orthonormal sqrt(2/D)']['coeff_of_sum_n_in_<d2>_minus_ky_F_over_s'] == '0' else 'NONE (check)'
    out['S1.2']['k_y_positive'] = 'k_y = eps^2 B_L^2 (omega_1^2 + kappa^2)/(16 D) > 0 exactly for 0<eps<1 (product of positive factors)'
    out['S1.2']['weighting'] = 'Q-part weight 1/(2sn), P-part hbar^2 s n/2 with coefficient eps c_y/2: same (Dq, Dp) as D2 of DEVIATIONS.md'
    # angular factor: addition theorem for real spherical harmonics, l <= 2 (used for B_L^2 and the (L+1)^4 control)
    t, ph = sp.symbols('theta_s phi_s', real=True)
    add = {}
    for L in range(3):
        ssum = sum(sp.Znm(L, mm, t, ph).expand(func=True)**2 for mm in range(-L, L + 1))
        add[L] = str(sp.simplify(sp.trigsimp(sp.expand(ssum)) - sp.Rational(2*L + 1, 1)/(4*sp.pi)))
    out['addition_theorem_residual_l=0,1,2'] = add
    print('addition theorem residuals', add)
os.makedirs(RESULTS, exist_ok=True)
json.dump(out, open(os.path.join(RESULTS, 'stage2_s1_2.json'), 'w'), indent=1)
