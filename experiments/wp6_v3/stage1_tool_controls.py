"""WP6 v3 stage 1 = tool controls of section 5.1 step 2: C5(i), C5(ii), C5(iii), C7 (planted identity), C8.
No quantity of the frozen instance is evaluated here (C5(iii) is exact structure only: int b = 0 and supports).
  OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 nice -n 19 ~/venv/bin/python -I stage1_tool_controls.py"""
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common3
from common3 import Step, RESULTS, jdump
from fractions import Fraction
from types import SimpleNamespace
import sympy as sp
import mpmath
from mpmath import iv
from v3lib import KEYS, accumulate, hat_sums, assemble3, ivstr
from kernel3 import logsin_taylor, cauchy_bounds, choose_N

out = {}
fl = lambda x: (float(mpmath.mpf(x._mpi_[0])) + float(mpmath.mpf(x._mpi_[1]))) / 2
iv.dps = 60

# ------------------------------------------------------------------------------------------------ C5(i)
with Step('1 C5(i) M has no momentum coefficient (exact)'):
    rr = sp.Symbol('r'); Qf, Pf = sp.Function('Q'), sp.Function('P')
    bsym = sp.Function('b')
    Mexpr = sp.Integral(bsym(rr) * Qf(rr), (rr, 0, sp.Symbol('D')))
    dP = sp.diff(Mexpr.function, Pf(rr))
    out['C5i'] = {'M': str(Mexpr), 'dM_dP_integrand': str(dP),
                  'note': 'M = int_0^D b Q dr (l. 5942): no P; in the code M enters only through bh_n (position), '
                          'and the commutator part of <MV> is bh_n x (momentum coefficient of V) only'}
    out['C5i_pass'] = dP == 0
    print('C5(i)', out['C5i_pass'])

# ------------------------------------------------------------------------------------------------ C5(ii)
with Step('1 C5(ii) Fock model, random coefficients, through the v3 assembly code'):
    import numpy as np
    rng = np.random.default_rng(0)
    s, hbar, eps, cy = 3.0, 1.0, 0.25, 0.8
    kappa = cy * hbar * s
    modes = [1, 2]; nmax = 40
    a1 = np.diag(np.sqrt(np.arange(1, nmax)), 1); I1 = np.eye(nmax)
    def at_(k, o): return np.kron(o, I1) if k == 0 else np.kron(I1, o)
    qo, po = [], []
    for k, n in enumerate(modes):
        dq = np.sqrt(1 / (2 * s * n)); a = at_(k, a1)
        qo.append(dq * (a + a.T)); po.append(1j * hbar / (2 * dq) * (a.T - a))
    vac = np.zeros(nmax ** 2); vac[0] = 1
    ev = lambda O: vac @ O @ vac
    b = rng.normal(size=2); al = rng.normal(size=2); be = rng.normal(size=2)
    alg = rng.normal(size=2); beg = rng.normal(size=2)
    M = sum(b[i] * qo[i] for i in range(2))
    Vop = lambda A_, B_: sum(A_[i] * qo[i] + (eps * cy / 2) * B_[i] * po[i] for i in range(2))
    V, dV = Vop(al, be), Vop(alg, beg)
    def S_of(Vx): return 2 * (ev(M @ M) * ev(Vx @ Vx) - abs(ev(M @ Vx)) ** 2).real
    h = 1e-6
    dS = (S_of(V + h * dV) - S_of(V - h * dV)) / (2 * h)
    fock = {'m': s * ev(M @ M).real, 'cQ_t': s * ev(M @ V).real, 'k cP_t': s * ev(M @ V).imag,
            'B_tt': s * ev(V @ V).real, 'B_tg': s * ev(V @ dV).real, 'D': s ** 2 * dS / 4, 'S2': s ** 2 * S_of(V) / 2}
    # v3 code path: accumulate (unnormalised = hat here: D = 2 so sqrt(2/D) = 1), hat_sums, assemble3
    inst_toy = SimpleNamespace(D=Fraction(2), eps=Fraction(1, 4))
    acc = {k: iv.mpf(0) for k in KEYS}
    m_ = iv.mpf(0)
    f = lambda x: iv.mpf(float(x))
    for i, n in enumerate(modes):
        accumulate(acc, n, f(b[i]), f(al[i]), f(be[i]), f(alg[i]), f(beg[i]))
        m_ += f(b[i]) ** 2 / (2 * n)
    H = hat_sums(inst_toy, acc, m_)
    res = assemble3(H, {'toy': f(kappa)})['toy']
    code = {'m': H['m'], 'cQ_t': H['cQ_t'], 'k cP_t': f(kappa) * H['cP_t'], 'B_tt': res['B_tt'], 'B_tg': res['B_tg'],
            'D': res['D'], 'S2': res['S2']}
    rows = {}
    ok = True
    for k in fock:
        c = code[k]; x = fock[k]
        d = abs(fl(c) - x)
        rows[k] = {'fock': x, 'code': fl(c), 'abs_diff': d}
        ok &= d < 1e-8 * max(1.0, abs(x))
    out['C5ii'] = rows
    out['C5ii_pass'] = bool(ok)
    print('C5(ii)', rows, ok)

# ------------------------------------------------------------------------------------------------ C5(iii)
with Step('1 C5(iii) int b = 0 and supports (exact)'):
    r = sp.Symbol('r')
    res = {}
    allok = True
    for name, eps_, dD in (('R0', sp.Rational(1, 4), sp.Rational(1, 5)), ('R1', sp.Rational(1, 8), sp.Rational(1, 5)),
                           ('R2', sp.Rational(1, 4), sp.Rational(1, 8))):
        D = (1 - eps_) / 2; delta = D * dD
        zeta = ((r - D / 2) * (3 * D / 4 - r)) ** 6
        bb = sp.diff(sp.diff(zeta, r, 2) + (sp.pi / D) ** 2 * zeta, r)
        intb = sp.simplify(sp.integrate(sp.expand(bb), (r, D / 2, 3 * D / 4)))
        # identity used for the momentum densities: sin(w r)/w = int_0^r cos(w x) dx  (exact)
        w, x = sp.symbols('w x', positive=True)
        ident = sp.simplify(sp.integrate(sp.cos(w * x), (x, 0, r)) - sp.sin(w * r) / w)
        supp_dens = (0, delta / 2)
        mirror = (2 * D - delta / 2, 2 * D)
        disjoint = bool(supp_dens[1] < D / 2 and mirror[0] > 3 * D / 4)
        res[name] = {'int_b': str(intb), 'sin_over_w_identity_residual': str(ident),
                     'momentum_density_support': [str(v) for v in supp_dens], 'mirror_image': [str(v) for v in mirror],
                     'supp_b': [str(D / 2), str(3 * D / 4)], 'disjoint': disjoint}
        allok &= (intb == 0) and ident == 0 and disjoint
    res['derivation'] = ('beta_m[tau] = int tau [(sin(w r)/w)/(1-r)^2 + cos(w r)/(1-r)] dr; with sin(w r)/w = int_0^r cos(w x) dx and '
                         'Fubini, beta_m[tau] = int_0^{delta/2} cos(w x) [(H_inf - H(x)) + tau(x)/(1-x)] dx, H(x) = int_{delta/4}^{min(x, delta/2)} '
                         'tau/(1-r)^2: density supported in [0, delta/2] (mirror [2D - delta/2, 2D] on [0, a = 2D]); tau = tau_S or g, '
                         'both supported in [delta/4, delta/2]. Together with bh_0 = 0 (C9) and int b = 0, Parseval gives the Tier C '
                         'prediction cP = 0 (reported in C5(iv), not a pass control).')
    out['C5iii'] = res
    out['C5iii_pass'] = bool(allok)
    print('C5(iii)', out['C5iii_pass'])

# ------------------------------------------------------------------------------------------------ C7 planted identity
with Step('1 C7 planted identity sum cos(m th)/m = -ln|2 sin(th/2)|'):
    iv.dps = 60
    rows = []
    for th_s, th in (('1', iv.mpf(1)), ('2/3', iv.mpf(2) / 3)):
        z = th / 2
        z0 = z + iv.mpf('0.05')                     # expand off-centre so that the polynomial is really used
        hh = mpmath.mpf('0.06')
        N = choose_N(z0, hh)
        Fk = logsin_taylor(z0, N)
        v, d, qq, MF = cauchy_bounds(z0, hh, N)
        sv = z - z0
        acc = iv.mpf(0)
        for c in reversed(Fk):
            acc = acc * sv + c
        taylor = -iv.mpf([acc.a - v, acc.b + v])
        Mm = 200000
        S = iv.mpf(0)
        for m in range(1, Mm + 1):
            S += iv.cos(m * th) / m
        tail = (1 / ((Mm + 1) * abs(iv.sin(th / 2)))).b      # Abel: |sum_{m>M} cos(m th)/m| <= 1/((M+1)|sin(th/2)|)
        modes = iv.mpf([S.a - tail, S.b + tail])
        inter = not (taylor.b < modes.a or modes.b < taylor.a)
        shifted = taylor + iv.mpf('1e-4')
        excl = shifted.a > modes.b or shifted.b < modes.a
        rows.append({'theta': th_s, 'N': N, 'q': mpmath.nstr(qq, 5), 'taylor_enclosure': ivstr(taylor, 30),
                     'mode_sum_enclosure': ivstr(modes, 30), 'intersect': inter, 'shifted_by_1e-4_excluded': excl})
        print(rows[-1], flush=True)
    out['C7_planted'] = rows
    out['C7_planted_pass'] = all(x['intersect'] and x['shifted_by_1e-4_excluded'] for x in rows)

# ------------------------------------------------------------------------------------------------ C8
with Step('1 C8 angular factor (L+1)^4 for both families'):
    th, ph = sp.symbols('theta phi', real=True)
    def harm(L):
        return [sp.Znm(l, mm, th, ph).expand(func=True) for l in range(L + 1) for mm in range(-l, l + 1)]
    def BL2(L):
        return sp.simplify(sp.trigsimp(sum(Y ** 2 for Y in harm(L))))
    def gram(L):
        Ys = harm(L)
        G = sp.zeros(len(Ys))
        for i in range(len(Ys)):
            for j in range(i, len(Ys)):
                val = sp.integrate(sp.integrate(sp.expand(Ys[i] * Ys[j] * sp.sin(th)), (ph, 0, 2 * sp.pi)), (th, 0, sp.pi))
                G[i, j] = G[j, i] = sp.simplify(val)
        return G
    cw, pw, kq = sp.symbols('c p kappa', real=True)
    w_mv = cw + sp.I * kq * pw                       # <M V> radial factor incl. commutator part
    fam = {}
    for L in (0, 2):
        G = gram(L)
        n = G.shape[0]
        # int int K_L(y,y') K_L(y',y) dA dA' = sum_ij G_ij G_ji ; |<MV>|^2 family: <M(y)V(y')><V(y)M(y')> = K K w conj(w)
        A_MMVV = sp.simplify(sum(G[i, j] * G[j, i] for i in range(n) for j in range(n)))
        A_MV = sp.simplify(sum(G[i, j] * G[j, i] * w_mv * sp.conjugate(w_mv) for i in range(n) for j in range(n)) /
                           (w_mv * sp.conjugate(w_mv)))
        fam[L] = {'B_L^2': BL2(L), 'A_MMVV': A_MMVV, 'A_MV': A_MV}
    r_MMVV = sp.simplify(fam[2]['B_L^2'] * fam[2]['A_MMVV'] / (fam[0]['B_L^2'] * fam[0]['A_MMVV']))
    r_MV = sp.simplify(fam[2]['B_L^2'] * fam[2]['A_MV'] / (fam[0]['B_L^2'] * fam[0]['A_MV']))
    out['C8'] = {'B_0^2': str(fam[0]['B_L^2']), 'B_2^2': str(fam[2]['B_L^2']), 'A(0)': [str(fam[0]['A_MMVV']), str(fam[0]['A_MV'])],
                 'A(2)': [str(fam[2]['A_MMVV']), str(fam[2]['A_MV'])], 'ratio_MM_VV': str(r_MMVV), 'ratio_absMV2': str(r_MV),
                 'note': 'near-tautological (orthonormality + addition theorem); catches only a bookkeeping error'}
    out['C8_pass'] = (r_MMVV == 81 and r_MV == 81)
    print('C8', out['C8'], out['C8_pass'])

out['all_pass'] = all(out[k] for k in ('C5i_pass', 'C5ii_pass', 'C5iii_pass', 'C7_planted_pass', 'C8_pass'))
print('STAGE 1 ALL PASS:', out['all_pass'])
jdump(out, os.path.join(RESULTS, 'stage1_tool_controls.json'))
