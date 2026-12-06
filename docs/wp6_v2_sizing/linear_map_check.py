# Sizing/consistency only (no extraction of c): check that the d'Alembert formula solves linearized (A.44) with (A.45b) data.
import sympy as sp
r, l, eps, c, w, q, p, rho = sp.symbols('r l epsilon c_y omega q p rho', real=True)
a = 1 - eps
Q = lambda s: q*sp.cos(w*s)          # one radial mode of Q (coefficient q)
P = lambda s: p*sp.cos(w*s)          # one radial mode of P (coefficient p)
G = lambda s: Q(s) - eps*c/2*P(s)
T = 1 - r - l; x = r - l
rh = lambda xi: (xi + a)/2
up, lo = rh(x + (T - eps)), rh(x - (T - eps))
f = sp.Rational(1, 2)*eps*(Q(up) + Q(lo)) + sp.integrate(G(rho), (rho, lo, up))
Z = f/T
pde = sp.simplify(sp.diff(Z, r, l) - (sp.diff(Z, r) + sp.diff(Z, l))/T)
hyp_val = sp.simplify(Z.subs(l, a - r) - Q(r))
hyp_mom = sp.simplify((sp.diff(Z, r) + sp.diff(Z, l)).subs(l, a - r) - c*P(r))
print('PDE residual =', pde); print('Z - Q on hypotenuse =', hyp_val); print('(d_r+d_l)Z - c_y P on hypotenuse =', hyp_mom)
