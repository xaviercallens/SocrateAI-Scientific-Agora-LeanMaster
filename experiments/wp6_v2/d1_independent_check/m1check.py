"""Independent check of the C.4 'M^1 = 0' claim (Chandrasekaran 2611.34924v3).
Part 1: Christoffels of g = diag(1, exp(2 z1)) (eq. 4.15c), exact SymPy.
Part 2: first-order transport term Gamma^a_{bc} dZ^b H0^c for H0=(0,b) and control H0=(b,0).
Part 3: isometry check (z1+c, e^{-c} z2) so the result is independent of the constant background z.
Part 4: quantum Wick check (truncated Fock space, numpy) of <A A> for A = M1 V2 - M2 V1,
        M = positions only, V = positions + momenta, equal widths in both polarizations.
"""
import sympy as sp
import numpy as np

z1, z2, c = sp.symbols('z1 z2 c', real=True)
Z = [z1, z2]
g = sp.diag(1, sp.exp(2*z1))
gi = g.inv()
Gam = [[[sp.simplify(sum(gi[a, d]*(sp.diff(g[d, b], Z[cc]) + sp.diff(g[d, cc], Z[b]) - sp.diff(g[b, cc], Z[d]))
                         for d in range(2))/2) for cc in range(2)] for b in range(2)] for a in range(2)]
print("== Part 1: Christoffel symbols Gamma^a_{bc} (indices 1,2), general z ==")
for a in range(2):
    for b in range(2):
        for cc in range(2):
            if Gam[a][b][cc] != 0:
                print(f"  Gamma^{a+1}_{{{b+1}{cc+1}}} = {Gam[a][b][cc]}   at z=0: {Gam[a][b][cc].subs(z1, 0)}")
# Gaussian curvature sanity (should be -1: hyperbolic plane, l.5140)
# K = -(1/sqrt(g22)) d^2 sqrt(g22)/dz1^2 for metric dz1^2 + G(z1) dz2^2
K = sp.simplify(-sp.diff(sp.sqrt(g[1, 1]), z1, 2)/sp.sqrt(g[1, 1]))
print("  Gaussian curvature K =", K)

dZ1, dZ2, b = sp.symbols('dZ1 dZ2 b', real=True)
dZ = [dZ1, dZ2]
def first_order(H0, at=None):
    out = []
    for a in range(2):
        e = sum(Gam[a][bb][cc]*dZ[bb]*H0[cc] for bb in range(2) for cc in range(2))
        out.append(sp.simplify(e if at is None else e.subs(z1, at)))
    return out
print("\n== Part 2: first-order term Gamma(dZ, H0) ==")
print("  H0=(0,b) general z :", first_order([0, b]))
print("  H0=(0,b) at z=0    :", first_order([0, b], at=0))
print("  control H0=(b,0) z=0:", first_order([b, 0], at=0))
# with orthonormal-frame components at general z (frame e1=d/dz1, e2=e^{-z1} d/dz2)
print("  H0=(0,b) general z, orthonormal frame comps:",
      [sp.simplify(first_order([0, b*sp.exp(-z1)])[0]), sp.simplify(sp.exp(z1)*first_order([0, b*sp.exp(-z1)])[1])])

print("\n== Part 3: isometry (z1,z2)->(z1+c, e^{-c} z2) ==")
phi = sp.Matrix([z1 + c, sp.exp(-c)*z2])
J = phi.jacobian(Z)
gpull = sp.simplify(J.T*g.subs(z1, z1 + c)*J)
print("  pulled-back metric:", gpull, " equals g:", sp.simplify(gpull - g) == sp.zeros(2))

print("\n== Part 4: quantum Wick check of <A A>, A = M1 V2 - M2 V1 ==")
rng = np.random.default_rng(0)
nmax = 6           # Fock truncation per oscillator (quartic vacuum moments need <=4 quanta: exact)
nmodes = 2         # modes per polarization
hbar = 1.0
widths = [0.7, 1.3]  # Delta q_n, SAME for both polarizations
a1 = np.diag(np.sqrt(np.arange(1, nmax)), 1)
I1 = np.eye(nmax)
def kron_list(ops):
    out = ops[0]
    for o in ops[1:]:
        out = np.kron(out, o)
    return out
nosc = 2*nmodes
def op_at(k, o):
    ops = [I1]*nosc; ops[k] = o; return kron_list(ops)
# oscillator k: pol = k // nmodes, mode = k % nmodes; ground state = Gaussian with <q^2>=dq^2
q = []; p = []
for k in range(nosc):
    dq = widths[k % nmodes]
    a = op_at(k, a1)
    q.append(dq*(a + a.T)); p.append(1j*hbar/(2*dq)*(a.T - a))
dim = nmax**nosc
vac = np.zeros(dim); vac[0] = 1.0
def ev(O): return vac @ O @ vac
# coefficients: same for both polarizations (equal widths / same profiles)
bM = rng.normal(size=nmodes)          # M = sum b_n q_n  (positions only)
vQ = rng.normal(size=nmodes); vP = rng.normal(size=nmodes)  # V = sum vQ q + vP p
def M(pol): return sum(bM[n]*q[pol*nmodes + n] for n in range(nmodes))
def V(pol): return sum(vQ[n]*q[pol*nmodes + n] + vP[n]*p[pol*nmodes + n] for n in range(nmodes))
M1, M2, V1, V2 = M(0), M(1), V(0), V(1)
A = M1 @ V2 - M2 @ V1
print("  A hermitian:", np.allclose(A, A.conj().T))
AA = ev(A @ A).real
MM = ev(M1 @ M1); VV = ev(V1 @ V1); MV = ev(M1 @ V1)
pred = 2*(MM*VV - abs(MV)**2).real
claim = ev(M2 @ M2).real*ev(V1 @ V1).real
print(f"  <A A> (Fock)                 = {AA:.12f}")
print(f"  2(<MM><VV> - |<MV>|^2)       = {pred:.12f}")
print(f"  claim <(M2)^2><(V1)^2>       = {claim:.12f}")
print(f"  <MV> (ordered) = {MV:.6f}; commutator [M,V] = {ev(M1@V1 - V1@M1):.6f}")
print(f"  <A>  = {ev(A):.3e}; <M1> = {ev(M1):.3e}; <(M1)^2> = {ev(M1@M1).real:.6f}")
assert abs(AA - pred) < 1e-8 and AA >= 0

# Symbolic Wick identity with ordered two-point functions for independent, identical polarizations
mm, vv, mv, vm = sp.symbols('MM VV MV VM')
wick = mm*vv + mm*vv - mv*vm - mv*vm   # <M1M1><V2V2> + <M2M2><V1V1> - <M1V1><V2M2> - <M2V2><V1M1>
print("\n  symbolic: <AA> =", sp.factor(wick), " with VM = conj(MV)")
# N^2 coefficient: variation under tau -> tau + eta*dtau, V -> V + eta*dV (V linear in tau)
eta = sp.symbols('eta'); mdv, vdv, dvm, dvv = sp.symbols('MdV VdV dVM dVdV')
S_tau = 2*(mm*vv - mv*vm)
# <(V+eta dV)(V+eta dV)> = VV + eta(VdV + dVV) ; <M(V+eta dV)> = MV + eta MdV ; <(V+eta dV)M> = VM + eta dVM
S_eta = 2*(mm*(vv + eta*(vdv + sp.Symbol('dVV'))) - (mv + eta*mdv)*(vm + eta*dvm))
print("  dS/deta|0 =", sp.expand(sp.diff(S_eta, eta).subs(eta, 0)))
