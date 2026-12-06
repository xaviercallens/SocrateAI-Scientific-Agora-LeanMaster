"""S3.0 blind derivation -- computational checks (SymPy), not Tier A.
Inputs are equations of arXiv 2611.34924v3 (line numbers in DERIVATION.md)."""
import sympy as sp

ok = {}

# ---------------------------------------------------------------- 1. kernel identity
# (4.17c) d_y(v) = int_v^1 exp(Xi(v')) dv'  ; Xi(v') = 1/4 int_eps^{v'} s |dz/ds|^2 ds  (4.16)
# second order: d2(v) = int_v^1 dv' int_eps^{v'} f(s) ds, f(s)=1/4 s |z'(s)|^2
# claim (l.5954): d2 = int_0^{1-eps} min(r,x) f(1-x) dx  with r=1-v, x=1-s
v, vp, s, x, eps = sp.symbols('v vp s x epsilon', positive=True)
for f in [s**3 + 2*s, sp.exp(s), sp.sin(3*s) * s]:
    lhs = sp.integrate(sp.integrate(f, (s, eps, vp)), (vp, v, 1))
    r = 1 - v
    # min(r,x): x<r -> x ; x>r -> r   (0<r<1-eps assumed, i.e. eps<v<1)
    fx = f.subs(s, 1 - x)
    rhs = sp.integrate(x * fx, (x, 0, r)) + sp.integrate(r * fx, (x, r, 1 - eps))
    d = sp.simplify(sp.expand(lhs - rhs))
    ok[f'kernel_min({f})'] = (d == 0)

# ---------------------------------------------------------------- 2. F_eps closed form, positivity
r = sp.symbols('r', positive=True)
F = sp.integrate(x / (1 - x), (x, 0, r)) + sp.integrate(r / (1 - x), (x, r, 1 - eps))
F = sp.simplify(F)
print('F_eps(r) =', F)
Fclosed = -r - (1 - r) * sp.log(1 - r) - r * sp.log(eps)
ok['F_closed_form'] = all(abs(complex(sp.N((F - Fclosed).subs({eps: e, r: rr}), 30))) < 1e-20
                         for e in [sp.Rational(1, 10), sp.Rational(1, 3)] for rr in [sp.Rational(1, 7), sp.Rational(1, 2)])
# dF/dr = ln(1-r)... second derivative; positivity: integrand min(r,x)/(1-x) > 0 on (0,1-eps) for r>0
dF = sp.simplify(sp.diff(Fclosed, r))
print('dF/dr =', dF, ' (= -ln(eps) + ln(1-r) >= 0 for r <= 1-eps)')
ok['F(0)=0'] = sp.simplify(Fclosed.subs(r, 0)) == 0
ok['dF/dr>=0 numerically'] = all(float(dF.subs({eps: e, r: rr})) >= 0
                                 for e in [0.05, 0.1, 0.5] for rr in [0.01, 0.3, 1 - e])

# ---------------------------------------------------------------- 3. delta h
# h = tau/v, v = 1-r, delta tau = F tau'  =>  delta h = F h' - F h / v   (l.5979-5980)
tau = sp.Function('tau')(r)
Ff = sp.Function('F')(r)
vv = 1 - r
h = tau / vv
dh = Ff * sp.diff(tau, r) / vv
ok['delta_h'] = sp.simplify(dh - (Ff * sp.diff(h, r) - Ff * h / vv)) == 0

# ---------------------------------------------------------------- 4. k_y coefficient match (C.27)
# leading derivative (l.5964): dz/dx = eps (Q' + c_y P) / (2(1-x));  d2 integrand 1/4 (1-x) |dz|^2 per pol.
# Fourier: Q = sum q_n sqrt(2/D) cos(w_n r),  w_n = n w1, w1 = pi/D.
# premise W: (Dq_n)^2 = 1/(2 s n) (l.2065); premise P: Dp_n = hbar/(2 Dq_n), <{q,p}>=0 (NOT stated in text).
# per-angle factor B_L^2 (l.5898).  sin^2, cos^2 averaged to 1/2 against the slowly varying kernel.
n, sS, hbar, cy, D, BL2, w1 = sp.symbols('n s hbar c_y D B_L2 omega_1', positive=True)
dq2 = 1 / (2 * sS * n)
dp2 = hbar**2 / (4 * dq2)
wn = n * w1
per_pol_per_mode = (sp.Rational(2) / D) * sp.Rational(1, 2) * (wn**2 * dq2 + cy**2 * dp2) * BL2
integrand_coeff = sp.Rational(1, 4) * eps**2 / 4 * 2 * per_pol_per_mode   # times min(r,x)/(1-x)
ky = eps**2 * BL2 * (w1**2 + (cy * hbar * sS)**2) / (16 * D)
ok['k_y_match'] = sp.simplify(integrand_coeff - ky * n / sS) == 0
print('per-mode coefficient of min(r,x)/(1-x):', sp.factor(integrand_coeff))

# c_y hbar s is G-independent: c_y = 16 pi G/(eps^2 rho^2), s = A/(4 G hbar)
G, A, rho = sp.symbols('G_N A rho_S', positive=True)
cyhs = (16 * sp.pi * G / (eps**2 * rho**2)) * hbar * (A / (4 * G * hbar))
print('c_y hbar s =', sp.simplify(cyhs))
ok['cy_hbar_s_G_free'] = sp.diff(sp.simplify(cyhs), G) == 0

# ---------------------------------------------------------------- 5. expansion of R
# R = (1/s) B(tau+eta g, tau+eta g) + ... , eta = k * sum_{n=1}^N n / s ; B symmetric bilinear
Nn, k, Btt, Btg, Bgg = sp.symbols('N k B_tt B_tg B_gg', real=True)
eta_s = k * Nn * (Nn + 1) / 2          # eta * s
t = sp.symbols('t')  # t = 1/s
Rexp = t * (Btt + 2 * (eta_s * t) * Btg + (eta_s * t)**2 * Bgg)
a2 = sp.expand(Rexp).coeff(t, 2)
print('a2 (d2-contraction part) =', sp.factor(a2))
lead = sp.limit(a2 / Nn**2, Nn, sp.oo)
ok['a2_leading = k*B(tau,g)'] = sp.simplify(lead - k * Btg) == 0
# so with a2 = -c N^2: c = -k B(tau,g) = -(k/2) d/dt a1[tau+t g]
ok['c = -(k/2) d a1'] = sp.simplify(-k * Btg - (-(k / 2) * sp.diff(Btt + 2 * t * Btg + t**2 * Bgg, t).subs(t, 0))) == 0

# ---------------------------------------------------------------- 6. Christoffel antisymmetry
# g = diag(1, exp(2 z1)) (4.15c); b in 2nd polarization (l.5935): H = (0, b)
z1, z2, Q1, Q2, b = sp.symbols('z1 z2 Q1 Q2 b', real=True)
zz = [z1, z2]
g = sp.diag(1, sp.exp(2 * z1))
gi = g.inv()
Gam = [[[sp.simplify(sum(gi[a, d] * (sp.diff(g[d, bb], zz[c]) + sp.diff(g[d, c], zz[bb]) - sp.diff(g[bb, c], zz[d]))
                         for d in range(2)) / 2) for c in range(2)] for bb in range(2)] for a in range(2)]
H = [0, b]
dz = [Q1, Q2]
dH = [sp.simplify(-sum(Gam[a][bb][c] * dz[bb] * H[c] for bb in range(2) for c in range(2)).subs({z1: 0, z2: 0}))
      for a in range(2)]
print('parallel-transport first variation of H^a at z=0:', dH, '  (compare 2(-M2, M1)/v^2, l.5943)')
ok['transport_antisymmetric'] = sp.simplify(dH[0] - b * Q2) == 0 and sp.simplify(dH[1] + b * Q1) == 0
# quadratic source g_ab(0) dz^a dH^b  ~  dz1*Q2 - dz2*Q1  :  antisymmetric pairing M^1 V^2 - M^2 V^1 up to overall sign
dz1, dz2 = sp.symbols('dz1 dz2')
src = sp.expand(dz1 * dH[0] + dz2 * dH[1])
print('g(0)_ab dz^a dH^b =', src)

for key, val in ok.items():
    print(f'{"PASS" if val else "FAIL"}  {key}')
assert all(ok.values())
