# Sizing only: size of the closed-form mode coefficients alpha_m(J), beta_m(J) of V^1[tau_S] for polynomial bumps.
# No sum over m, no assembly of B or c. Generic case (m != J, m, J > 0); resonant cases m = J are separate formulas.
import sympy as sp, time, sys
k = int(sys.argv[1])
r = sp.symbols('r', real=True); m, J = sp.symbols('m J', positive=True, integer=True)
eps = sp.Rational(1, 4); D = (1 - eps)/2; delta = D/8; lo, hi = delta/4, delta/2
lam = J*sp.pi/D; om = m*sp.pi/D
psi = ((r - lo)*(hi - r))**k
u = psi*(1 + sp.cos(lam*r))/lam
phi = sp.cos(om*r)
def exact_int(expr):
    e = sp.expand(expr.rewrite(sp.exp))
    terms = {}
    for t in sp.Add.make_args(e):
        poly, ex = sp.S(1), sp.S(0)
        for f in sp.Mul.make_args(t):
            if isinstance(f, sp.exp): ex += f.args[0]
            elif isinstance(f, sp.Pow) and isinstance(f.base, sp.exp): ex += f.base.args[0]*f.exp
            else: poly *= f
        nu = sp.simplify(ex/(sp.I*r))            # frequency nu: term = poly(r) * exp(i nu r)
        terms[nu] = terms.get(nu, 0) + poly
    total = 0
    for nu, pl in terms.items():
        pl = sp.expand(pl); deg = sp.degree(pl, r)
        if nu == 0:
            F = sp.integrate(pl, r)
        else:
            F = sp.exp(sp.I*nu*r)*sum((-1)**j*sp.diff(pl, r, j)/(sp.I*nu)**(j + 1) for j in range(deg + 1))
        total += F.subs(r, hi) - F.subs(r, lo)
    return total, len(terms)
t0 = time.time()
up = sp.diff(u, r)
A, nA = exact_int(up*(eps/2*phi + eps/2*(1 - r)*sp.diff(phi, r) - (1 - r)*phi) + u*phi)
B, nB = exact_int(-u*(1 - r)*sp.diff(phi, r))
eA, eB = sp.expand(A), sp.expand(B)
print(f'k={k}: alpha_m(J) {len(sp.Add.make_args(eA))} terms ({nA} frequencies), beta_m(J) {len(sp.Add.make_args(eB))} terms '
      f'({nB} frequencies); {time.time()-t0:.1f} s')
