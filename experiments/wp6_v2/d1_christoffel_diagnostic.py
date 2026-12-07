"""D1 diagnostic (NOT step S1.5, which was not adopted at freeze): which polarization components does the
first variation of the transported polarization carry when b lies in the second polarization only?
Metric (4.15c): g = diag(1, exp(2 z^1)).  The connection term in (C.24a) at first order around z = 0 is
Gamma^alpha_{beta gamma}(0) dZ^beta H0^gamma with H0 = (0, b).  Exact SymPy, no numerics."""
import sympy as sp
z1, z2, b, dZ1, dZ2 = sp.symbols('z1 z2 b dZ1 dZ2')
z = [z1, z2]
g = sp.diag(1, sp.exp(2*z1)); gi = g.inv()
Gam = [[[sp.simplify(sum(gi[a, d]*(sp.diff(g[d, bb], z[c]) + sp.diff(g[d, c], z[bb]) - sp.diff(g[bb, c], z[d]))
        for d in range(2))/2) for c in range(2)] for bb in range(2)] for a in range(2)]
G0 = [[[Gam[a][bb][c].subs({z1: 0, z2: 0}) for c in range(2)] for bb in range(2)] for a in range(2)]
print('Gamma^1_22(0) =', G0[0][1][1], ' Gamma^2_12(0) =', G0[1][0][1], ' Gamma^2_21(0) =', G0[1][1][0])
H0 = [0, b]; dZ = [dZ1, dZ2]
conn = [sp.expand(sum(G0[a][bb][c]*dZ[bb]*H0[c] for bb in range(2) for c in range(2))) for a in range(2)]
print('Gamma(dZ, H0) components (alpha = 1, 2):', conn)
print('=> component 2 is b*dZ^1: the first-polarization field enters with the scalar profile b,')
print('   i.e. the pattern (-M^2, M^1) with M^alpha = int b Q^alpha, and M^1 = int b Q^1 is not the zero operator.')
