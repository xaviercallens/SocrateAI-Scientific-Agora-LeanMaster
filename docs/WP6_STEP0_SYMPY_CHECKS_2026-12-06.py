# WP6 step-0 audit: exact symbolic checks only (sympy), no numerics. Run: nice -n 19 ~/venv/bin/python -I docs/WP6_STEP0_SYMPY_CHECKS_2026-12-06.py
import sympy as sp
r, x, eps, A, G, hbar, rho, L, N, n, l, Q, t = sp.symbols('r x epsilon A G_N hbar varrho_S L N n ell Q t', positive=True)
out = {}
# 1. F_eps(r) = int_0^{1-eps} min(r,x)/(1-x) dx, for 0 < r < 1-eps (split at x = r)
F = sp.integrate(x/(1-x), (x, 0, r)) + sp.integrate(r/(1-x), (x, r, 1-eps))
closed = -r - (1-r)*sp.log(1-r) - r*sp.log(eps)
d = sp.simplify(sp.expand_log(F - closed, force=True))
out['F_eps_difference'] = d
# independent check: derivative wrt r of the defining integral is int_r^{1-eps} dx/(1-x) = log(1-r) - log(eps)
out['F_eps_dr_check'] = sp.simplify(sp.expand_log(sp.diff(closed, r) - (sp.log(1-r) - sp.log(eps)), force=True))
out['F_eps_at_0'] = sp.simplify(closed.subs(r, 0))
# 2. c_y hbar s with c_y = 16 pi G/(eps^2 rho^2), s = A/(4 G hbar)
cy = 16*sp.pi*G/(eps**2*rho**2); s = A/(4*G*hbar)
out['cy_hbar_s_minus_claim'] = sp.simplify(cy*hbar*s - 4*sp.pi*A/(eps**2*rho**2))
out['cy_hbar_s_round_background'] = sp.simplify((cy*hbar*s).subs(rho, sp.sqrt(A/(4*sp.pi))))
# 3. B_L^2: sum_{l<=L} (2l+1)/(4 pi) = (L+1)^2/(4 pi)   (addition theorem sum_m Y_lm^2 = (2l+1)/(4pi), assumed)
out['B_L2_minus_claim'] = sp.simplify(sp.summation((2*l+1)/(4*sp.pi), (l, 0, L)) - (L+1)**2/(4*sp.pi))
out['sum_n_minus_claim'] = sp.simplify(sp.summation(n, (n, 1, N)) - N*(N+1)/2)
# 4. int_{R^2} (1+e^{2Q}|u|^2)^{-2} d^2u = pi e^{-2Q}  (polar coordinates)
rr = sp.symbols('rr', positive=True)
I = 2*sp.pi*sp.integrate(rr/(1+sp.exp(2*Q)*rr**2)**2, (rr, 0, sp.oo))
out['gauss_weight_minus_claim'] = sp.simplify(I - sp.pi*sp.exp(-2*Q))
for k, v in out.items(): print(k, '=', v)
print('sympy', sp.__version__)
# 1b. F_eps: replace the principal-branch log(r-1) = log(1-r) + i*pi (valid for 0 < r < 1) in the raw difference
d2 = sp.simplify(sp.expand(d.subs(sp.log(r-1), sp.log(1-r) + sp.I*sp.pi)))
print('F_eps_difference_after_branch =', d2)
# 1c. Leibniz derivative of the defining integral, computed by sympy from the unevaluated integrals
Fint = sp.Integral(x/(1-x), (x, 0, r)) + r*sp.Integral(1/(1-x), (x, r, 1-eps))
dF = sp.diff(Fint, r).doit()
print('dF_defining_minus_closed =', sp.simplify(sp.expand_log(sp.simplify(dF.subs(sp.log(r-1), sp.log(1-r)+sp.I*sp.pi).subs(sp.log(-eps), sp.log(eps)+sp.I*sp.pi)) - sp.diff(closed, r), force=True)))
