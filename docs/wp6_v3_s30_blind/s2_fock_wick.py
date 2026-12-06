"""Truncated-Fock check of the Wick/Gram structure of the one-loop sum.
Pi2 = M1 V2 - M2 V1 (l.5944), M^a = position smearing, V^a = position + momentum smearing.
Two modes per polarization, UNEQUAL widths and coefficients per polarization. Real centred minimal Gaussian."""
import numpy as np

rng = np.random.default_rng(7)
dim = 7
hbar = 0.7
a = np.diag(np.sqrt(np.arange(1, dim)), 1)
I = np.eye(dim)


def embed(op, k, nm=4):
    mats = [I] * nm
    mats[k] = op
    out = mats[0]
    for m in mats[1:]:
        out = np.kron(out, m)
    return out


dq = rng.uniform(0.3, 1.5, 4)
q = [embed(dq[k] * (a + a.T), k) for k in range(4)]
p = [embed(1j * hbar / (2 * dq[k]) * (a.T - a), k) for k in range(4)]
vac = np.zeros(dim**4, complex)
vac[0] = 1
# check CCR on low states and minimal uncertainty
c = q[0] @ p[0] - p[0] @ q[0]
assert np.allclose((c @ vac), 1j * hbar * vac)

pol = {1: [0, 1], 2: [2, 3]}


def lin(cq, cp, modes):
    return sum(cq[i] * q[m] + cp[i] * p[m] for i, m in enumerate(modes))


def ev(X):
    return vac.conj() @ (X @ vac)


worst = 0
for trial in range(6):
    M = {al: lin(rng.normal(size=2), [0, 0], pol[al]) for al in (1, 2)}
    V = {al: lin(rng.normal(size=2), rng.normal(size=2), pol[al]) for al in (1, 2)}
    W = {al: lin(rng.normal(size=2), rng.normal(size=2), pol[al]) for al in (1, 2)}  # V[tau'] (e.g. delta V)
    Pi_V = M[1] @ V[2] - M[2] @ V[1]
    Pi_W = M[1] @ W[2] - M[2] @ W[1]
    lhs_norm = ev(Pi_V.conj().T @ Pi_V).real
    m = {al: ev(M[al] @ M[al]).real for al in (1, 2)}
    vV = {al: ev(V[al] @ V[al]).real for al in (1, 2)}
    xV = {al: ev(M[al] @ V[al]) for al in (1, 2)}
    rhs_norm = m[1] * vV[2] + m[2] * vV[1] - 2 * (xV[1] * np.conj(xV[2])).real
    # bilinear
    lhs_bil = ev(Pi_V.conj().T @ Pi_W).real
    xW = {al: ev(M[al] @ W[al]) for al in (1, 2)}
    vVW = {al: ev(V[al] @ W[al]).real for al in (1, 2)}   # Re<V W>
    rhs_bil = (m[1] * vVW[2] + m[2] * vVW[1]
               - (xW[1] * np.conj(xV[2])).real - (np.conj(xV[1]) * xW[2]).real)
    worst = max(worst, abs(lhs_norm - rhs_norm), abs(lhs_bil - rhs_bil))
    print(f'trial {trial}: |Pi|^2 = {lhs_norm:+.6f} formula {rhs_norm:+.6f}; '
          f'Re<Pi_V,Pi_W> = {lhs_bil:+.6f} formula {rhs_bil:+.6f}; Im<MV>_1 = {xV[1].imag:+.4f}')
print('max abs deviation', worst)
assert worst < 1e-9

# equal polarizations: one-loop = 2[ m v - |x|^2 ]  (Gram defect); show the |x|^2 term (incl. commutator part) is not zero generically
cq, cpv, cqv = rng.normal(size=2), rng.normal(size=2), rng.normal(size=2)
q2 = [embed(dq[k - 2 + 0] * (a + a.T), k) for k in (2, 3)]
p2 = [embed(1j * hbar / (2 * dq[k - 2]) * (a.T - a), k) for k in (2, 3)]
q1, p1 = q[:2], p[:2]
M1 = cq[0] * q1[0] + cq[1] * q1[1]
M2 = cq[0] * q2[0] + cq[1] * q2[1]
V1 = sum(cqv[i] * q1[i] + cpv[i] * p1[i] for i in range(2))
V2 = sum(cqv[i] * q2[i] + cpv[i] * p2[i] for i in range(2))
Pi = M1 @ V2 - M2 @ V1
mm, vvv, xx = ev(M1 @ M1).real, ev(V1 @ V1).real, ev(M1 @ V1)
print('equal pols: |Pi|^2 =', ev(Pi.conj().T @ Pi).real, ' 2(mv-|x|^2) =', 2 * (mm * vvv - abs(xx)**2),
      ' |x|^2 =', abs(xx)**2, ' (Re x, Im x) =', (xx.real, xx.imag))
# relative sign check: with + instead of - the |x|^2 term flips
Pi_plus = M1 @ V2 + M2 @ V1
print('if source were M1V2 + M2V1: |Pi|^2 =', ev(Pi_plus.conj().T @ Pi_plus).real, ' 2(mv+|x|^2) =', 2 * (mm * vvv + abs(xx)**2))
print('PASS fock_wick')
