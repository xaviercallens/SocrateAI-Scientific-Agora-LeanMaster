"""WP6 v3 draft -- light sizing / bookkeeping checks done BEFORE freeze (producer's own checks, not S3.0).

No quantity of the frozen instance that enters the new v3 terms (m, c_Q, c_P, D) is evaluated here.
  (1) Fock check, TOY random coefficients: s<MM> = sum b^2/(2n), s Re<MV> = sum b alpha/(2n),
      s Im<MV> = kappa (eps/4) sum b beta, s<VV> = sum alpha^2/(2n) + kappa^2 (eps/2)^2 sum beta^2 n/2,
      with (Dq_n)^2 = 1/(2 s n), (Dp_n)^2 = hbar^2 s n/2, V = sum alpha_n q_n + (eps c_y/2) beta_n p_n, kappa = c_y hbar s;
      and the first variation of S = 2(<MM><VV> - |<MV>|^2): s^2 dS/4 = m B(tau,g) - c_Q[tau] c_Q[g] - kappa^2 c_P[tau] c_P[g].
  (2) vanishing order of b = d/dr (d^2/dr^2 + w1^2) zeta at the ends of supp zeta (R0 zeta) -> decay order of b_n.
  (3) planted kernel identity sum_{m>=1} cos(m th)/m = -ln|2 sin(th/2)| (th = 1, 2/3), and the Taylor convergence
      ratio of ln(2 sin(pi r/2D)) on the two supports (geometry only).
nice -n 19 ~/venv/bin/python -I sizing.py"""
import numpy as np, sympy as sp, mpmath as mp

# ---- (1) Fock bookkeeping, toy coefficients
rng = np.random.default_rng(0)
s, hbar, eps, cy = 3.0, 1.0, 0.25, 0.8
kappa = cy * hbar * s
modes = [1, 2]; nmax = 40
a1 = np.diag(np.sqrt(np.arange(1, nmax)), 1); I1 = np.eye(nmax)
def at(k, o): return np.kron(o, I1) if k == 0 else np.kron(I1, o)
q, p = [], []
for k, n in enumerate(modes):
    dq = np.sqrt(1 / (2 * s * n)); a = at(k, a1)
    q.append(dq * (a + a.T)); p.append(1j * hbar / (2 * dq) * (a.T - a))
vac = np.zeros(nmax ** 2); vac[0] = 1
ev = lambda O: vac @ O @ vac
b = rng.normal(size=2); al = rng.normal(size=2); be = rng.normal(size=2)
alg = rng.normal(size=2); beg = rng.normal(size=2)
M = sum(b[i] * q[i] for i in range(2))
Vop = lambda A_, B_: sum(A_[i] * q[i] + (eps * cy / 2) * B_[i] * p[i] for i in range(2))
V, dV = Vop(al, be), Vop(alg, beg)
n_ = np.array(modes, float)
m_ = np.sum(b ** 2 / (2 * n_))
cQ = lambda A_: np.sum(b * A_ / (2 * n_)); cP = lambda B_: (eps / 4) * np.sum(b * B_)
BQ = lambda A1, A2: np.sum(A1 * A2 / (2 * n_)); BP = lambda B1, B2: (eps / 2) ** 2 * np.sum(B1 * B2 * n_ / 2)
chk = {
  's<MM>':      (s * ev(M @ M), m_),
  's Re<MV>':   (s * ev(M @ V).real, cQ(al)),
  's Im<MV>':   (s * ev(M @ V).imag, kappa * cP(be)),
  's<VV>':      (s * ev(V @ V).real, BQ(al, al) + kappa ** 2 * BP(be, be)),
  's Re<VdV>':  (s * ev(V @ dV).real, BQ(al, alg) + kappa ** 2 * BP(be, beg)),
}
def S_of(Vx): return 2 * (ev(M @ M) * ev(Vx @ Vx) - abs(ev(M @ Vx)) ** 2).real
h = 1e-6
dS = (S_of(V + h * dV) - S_of(V - h * dV)) / (2 * h)
D = m_ * (BQ(al, alg) + kappa ** 2 * BP(be, beg)) - cQ(al) * cQ(alg) - kappa ** 2 * cP(be) * cP(beg)
chk['s^2 dS/4 vs D'] = (s ** 2 * dS / 4, D)
chk['s^2 S/2 >= 0'] = (s ** 2 * S_of(V) / 2, m_ * (BQ(al, al) + kappa ** 2 * BP(be, be)) - cQ(al) ** 2 - kappa ** 2 * cP(be) ** 2)
ok1 = True
for k, (x, y) in chk.items():
    print(f'(1) {k:16s} Fock {x:+.12f}  formula {y:+.12f}  diff {abs(x-y):.1e}')
    ok1 &= abs(x - y) < 1e-6
print('(1) PASS' if ok1 else '(1) FAIL')

# ---- (2) vanishing order of b at the ends of supp zeta (R0 zeta), decay order of b_n
r = sp.Symbol('r'); e = sp.Rational(1, 4); Dd = (1 - e) / 2; w1 = sp.pi / Dd
zeta = ((r - Dd / 2) * (3 * Dd / 4 - r)) ** 6
bb = sp.diff(sp.diff(zeta, r, 2) + w1 ** 2 * zeta, r)
def vorder(f, x0):
    k = 0
    while sp.simplify(sp.diff(f, r, k).subs(r, x0)) == 0: k += 1
    return k
o1, o2 = vorder(bb, Dd / 2), vorder(bb, 3 * Dd / 4)
print(f'(2) b vanishes to order {o1}, {o2} at D/2, 3D/4 -> |b_n| = O(n^-{min(o1,o2)+1}) (integration by parts)')

# ---- (3) planted kernel identity and Taylor ratio of ln(2 sin(pi r/2D))
mp.mp.dps = 30
for th in (mp.mpf(1), mp.mpf(2) / 3):
    lhs = mp.nsum(lambda m: mp.cos(m * th) / m, [1, mp.inf])
    print(f'(3) th={mp.nstr(th,4)}: sum cos(m th)/m = {mp.nstr(lhs,20)}, -ln|2 sin(th/2)| = {mp.nstr(-mp.log(abs(2*mp.sin(th/2))),20)}')
# supports in x = pi r/(2D): tau_S support r in (delta/4, delta/2), delta = D/5 -> x in (pi/40, pi/20); b support r in (D/2, 3D/4) -> x in (pi/4, 3pi/8)
for name, lo, hi in (('tau_S (R0)', mp.pi / 40, mp.pi / 20), ('b (R0)', mp.pi / 4, 3 * mp.pi / 8)):
    c = (lo + hi) / 2; hw = (hi - lo) / 2; dist = min(c, mp.pi - c)
    print(f'(3) {name}: centre x0 = {mp.nstr(c,5)}, half-width {mp.nstr(hw,5)}, distance to nearest zero of sin {mp.nstr(dist,5)}, ratio {mp.nstr(hw/dist,4)}')
