"""WP6 v3 stage 3 = S3.3-S3.5 on the grid, in the frozen order (section 5.1): R0 by increasing K, then R1 and R2 on
{8, 16, 32, 64}.  C2 at every point; C1, C3, C4, C6 and C7 (full) at R0 K = 1/4 and K = 8.  Resumable: finished points
are skipped (results/<set>_grid.json).  Hard gate V3-D8: no R0 K >= 16 and no R1/R2 before all pass controls passed.
  OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 nice -n 19 ~/venv/bin/python -I stage3_grid.py R0 [K ...]
"""
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common3
from common3 import Step, RESULTS, SETS, K_ALL, G_HIGH_V2, G_HIGH_PRIME, NTAYLOR, check_cap, jdump, cpu_seconds
import json, time
from fractions import Fraction
import sympy as sp
import mpmath
from mpmath import iv
from wp6lib import ClosedForm, Evaluator, TP, R, r, q, tail_sum_bound, enclose, ivq, mag
from wp6_model import Instance
from s1_6_driver import ModeBatch
from v3lib import (BHat, KEYS, accumulate, tail_term_lists, hat_sums, assemble3, kappas, sgn, mu_of, ivstr, ivexact,
                   ivload, v2_interval, intersects)

CPU_ALLOT_S = 45 * 60
T0 = 2000
CONTROL_POINTS = {('R0', '1/4'), ('R0', '8')}
D6_POINTS = {('R0', '1/4'), ('R0', '16')}          # V3-D2: v2 B not reused, v3 recomputation is the input
MU_MAX = mpmath.mpf('1e-6')
LABEL_SEEN = 'vu avant le protocole (v2)'

setname = sys.argv[1]
Ks = sys.argv[2:] or (K_ALL if setname == 'R0' else G_HIGH_V2)
eps, dD, psik = SETS[setname]
inst = Instance(eps, dD, psik)
JperK = 8 * inst.D / inst.delta
path = os.path.join(RESULTS, f'{setname}_grid.json')
data = json.load(open(path)) if os.path.exists(path) else {'set': setname, 'points': {}}
cpath = os.path.join(RESULTS, 'controls_R0.json')
controls = json.load(open(cpath)) if os.path.exists(cpath) else {}
S2J = json.load(open(os.path.join(RESULTS, 'stage2_bhat_m.json')))
srec = S2J[setname]
assert srec.get('done'), 'stage 2 (S3.1/S3.2/C9) not done for this set'
M_HAT = ivload(srec['m']['exact_endpoints'])
C_B = ivload(srec['C_b_exact']).b
V2GRID = json.load(open(os.path.join(common3.V2, 'results', f'{setname}_grid.json')))


def gate_ok():
    """V3-D8: stage-1 tool controls and C9 passed, all pass controls at R0 K = 1/4 and 8 passed, and C2 passed at every
    R0 point K <= 8"""
    s1 = json.load(open(os.path.join(RESULTS, 'stage1_tool_controls.json')))
    if not (s1.get('all_pass') and srec['C9']['pass'] and S2J['R0']['C9']['pass']):
        return False
    if not all(controls.get(k, {}).get('all_pass') for k in ('1/4', '8')):
        return False
    r0 = json.load(open(os.path.join(RESULTS, 'R0_grid.json')))['points']
    return all(r0.get(k, {}).get('done') and r0[k]['C2_pass'] for k in K_ALL[:6])


def same_bits(x, y):
    return x._mpi_ == y._mpi_


def v2_hat_B(K):
    p = V2GRID['points'].get(K)
    if p is None or not p.get('done'):
        return None
    v = p['values']
    return {'BQ_tg': v2_interval(v['B_Q_tg']), 'BP_tg': v2_interval(v['B_P_tg']),
            'BQ_tt': v2_interval(v['B_Q_tt']), 'BP_tt': v2_interval(v['B_P_tt'])}


def build_cfs():
    return {'alpha_tau': ClosedForm(inst.alpha_tau_integrand(), inst.lo, inst.hi),
            'beta_tau': ClosedForm(inst.beta_tau_integrand(), inst.lo, inst.hi),
            'alpha_g': ClosedForm(inst.alpha_g_integrand(NTAYLOR), inst.lo, inst.hi),
            'beta_g': ClosedForm(inst.beta_g_integrand(NTAYLOR), inst.lo, inst.hi),
            'q0_g': ClosedForm(inst.q0_integrand_g(NTAYLOR), inst.lo, inst.hi)}


def run_sums(cfs, BH, J, dps, K, variants=False, log=print):
    """R7 schedule.  Returns enclosures (unnormalised, tails included) for the main pipeline, and for the C4 variants."""
    iv.dps = dps
    batch = ModeBatch(cfs, inst, J, dps, NTAYLOR)
    tl_terms = tail_term_lists(batch, BH.tail_terms_bh())
    acc = {k: iv.mpf(0) for k in KEYS}
    accN = {k: iv.mpf(0) for k in KEYS} if variants else None        # g -> -g
    accZ = {k: iv.mpf(0) for k in KEYS} if variants else None        # g == 0
    zero = iv.mpf(0)
    kap = kappas(inst.eps)
    v2B = v2_hat_B(K)
    use_v3B = (setname, K) in D6_POINTS or v2B is None
    need_mu = K in G_HIGH_PRIME
    c0 = time.process_time()
    m, T = 0, T0
    hist = []
    while True:
        M = J + T
        while m < M:
            m += 1
            at, bt, ag, bg = batch.values(m)
            # V3-D15: round outward to the working precision before any product (rigorous, <= 1 ulp), so that the
            # g -> -g variant is bit-for-bit the interval negation (mpmath products of over-precise operands are not).
            at, bt, ag, bg = at + 0, bt + 0, ag + 0, bg + 0
            bh = BH.value(m)
            accumulate(acc, m, bh, at, bt, ag, bg)
            if variants:
                accumulate(accN, m, bh, at, bt, -ag, -bg)
                accumulate(accZ, m, bh, at, bt, zero, zero)
        tl = {k: tail_sum_bound(v, J, M) for k, v in tl_terms.items()}
        enc = {k: enclose(acc[k], tl[k]) for k in KEYS}
        H3 = hat_sums(inst, enc, M_HAT)
        H = dict(H3)
        if not use_v3B:
            H.update(v2B)
        res = assemble3(H, kap)
        Ds = {kn: res[kn]['D'] for kn in kap}
        S2s = {kn: res[kn]['S2'] for kn in kap}
        mus = {kn: mu_of(Ds[kn]) for kn in kap}
        certified = sgn(Ds['k0/4']) in '+-' and sgn(Ds['k0/4']) == sgn(Ds['4k0'])
        c2 = all(sgn(S2s[kn]) == '+' for kn in kap)
        mu_ok = all(mus[kn] <= MU_MAX for kn in kap)
        used = time.process_time() - c0
        hist.append({'M': M, 'cpu_s': round(used, 1), 'mu': {kn: mpmath.nstr(mus[kn], 3) for kn in kap},
                     'sign_D': {kn: sgn(Ds[kn]) for kn in kap}, 'C2': c2})
        log(f'  {setname} K={K} J={J} M={M} mu(k0/4,k0,4k0)=' + ','.join(mpmath.nstr(mus[kn], 3) for kn in kap) +
            f' certified={certified} C2={c2} cpu {used:.0f}s')
        done = certified and c2 and (mu_ok or not need_mu)
        if done:
            break
        per_m = used / m
        remaining_m = int((CPU_ALLOT_S - used) / per_m) if per_m > 0 else 0
        if remaining_m < 50:
            break
        T = min(int(T * 1.6), (m + remaining_m) - J)
    extra = None
    if variants:
        tlZ = dict(tl)
        for k in ('SQ_tg', 'SP_tg', 'XQ_g', 'XP_g'):
            tlZ[k] = mpmath.mpf(0)                                     # the zero family has zero tail
        extra = {'neg': {k: enclose(accN[k], tl[k]) for k in KEYS}, 'zero': {k: enclose(accZ[k], tlZ[k]) for k in KEYS}}
    info = {'M': M, 'T': M - J, 'history': hist, 'cpu_s': round(time.process_time() - c0, 1), 'certified': certified,
            'C2': c2, 'mu_ok': mu_ok, 'need_mu': need_mu, 'B_source': 'v3 recomputation' if use_v3B else f'v2 {common3.V2_COMMIT}',
            'tails': {k: mpmath.nstr(v, 4) for k, v in tl.items()}}
    return enc, H3, H, res, info, extra, batch


def pack_res(res):
    out = {}
    for kn, row in res.items():
        out[kn] = {k: {'enc': ivstr(v), 'exact': ivexact(v)} if v is not None else None for k, v in row.items()}
        out[kn]['sign_D'] = sgn(row['D'])
        out[kn]['mu_D'] = mpmath.nstr(mu_of(row['D']), 5)
        out[kn]['sign_S2'] = sgn(row['S2'])
        out[kn]['sign_mB_tg'] = sgn(row['mB_tg'])
    return out


# ------------------------------------------------------------------------------------------------ controls (R0, K = 1/4, 8)
def n0_coefficients(J, dps, batch):
    """alpha_0[g], beta_0[g] (unnormalised, phi = 1) with Taylor error; alpha_0[tS] = beta_0[tS] = 0 exactly (v2 stage 3)"""
    a_ = q(2 * inst.D)
    h2, h1 = inst.taylor_h(NTAYLOR)
    W0 = TP.const(q(inst.eps) + a_ - r); W0p = TP.const(R(-1))
    Wb0 = TP.const(r - a_); Wb0p = TP.const(R(1))
    a0 = ClosedForm(inst.tauSp * (W0 * h2 + W0p * h1), inst.lo, inst.hi)
    b0 = ClosedForm(inst.tauSp * (Wb0 * h2 + Wb0p * h1), inst.lo, inst.hi)
    # exact checks of the tau_S zeros (as v2 stage 3)
    alpha0_t = inst.up * W0 + TP.const(1 - r) * inst.up * W0p
    beta0_t = inst.up * Wb0 + TP.const(1 - r) * inst.up * Wb0p
    zero_a = alpha0_t.is_zero()
    zero_b = (beta0_t - (inst.u * q(inst.eps)).diff()).is_zero() and inst.u_vanishes_at_endpoints()
    iv.dps = dps
    D = inst.D
    Dfac = iv.pi * D.denominator / D.numerator
    Le = iv.log(ivq(inst.eps))
    lam = Dfac * J
    va = Evaluator(a0, lam, Le, Dfac, J).value(1)
    vb = Evaluator(b0, lam, Le, Dfac, J).value(1)
    R2v, R1v = inst.taylor_remainders(NTAYLOR, abs(1 + Le).b)
    IA = ivq(inst.hi - inst.lo) * iv.mpf(inst.sup_tp(inst.tauSp, lam, Le))
    ea = IA * (iv.mpf(R2v) * (ivq(inst.eps) + ivq(2 * D)) + iv.mpf(R1v))
    eb = IA * (iv.mpf(R2v) * ivq(2 * D) + iv.mpf(R1v))
    nf0 = iv.sqrt(1 / ivq(D))
    return {'ah0_g': nf0 * enclose(va, ea.b), 'beh0_g': nf0 * enclose(vb, eb.b), 'alpha0_tS_exact_zero': zero_a,
            'beta0_tS_exact_zero': zero_b}


def general_assembly(H, n0, w1, w2, kap):
    """unequal n = 0 widths per polarisation (V3-D7, C6); bh_0 = 0 and ah_0[tS] = beh_0[tS] = 0 enter as exact zeros"""
    e = ivq(inst.eps)
    b0 = iv.mpf(0); a0t = iv.mpf(0); be0t = iv.mpf(0)
    a0g, be0g = n0['ah0_g'], n0['beh0_g']
    out = {}
    for kn, kv in kap.items():
        k2 = kv ** 2
        m1 = H['m'] + b0 ** 2 * w1; m2 = H['m'] + b0 ** 2 * w2
        def Bx(BQ, BP, a1, a2, p1, p2, w):
            return (BQ + a1 * a2 * w) + k2 * (BP + (e / 2) ** 2 * p1 * p2 / (4 * w))
        B1tg = Bx(H['BQ_tg'], H['BP_tg'], a0t, a0g, be0t, be0g, w1); B2tg = Bx(H['BQ_tg'], H['BP_tg'], a0t, a0g, be0t, be0g, w2)
        B1tt = Bx(H['BQ_tt'], H['BP_tt'], a0t, a0t, be0t, be0t, w1); B2tt = Bx(H['BQ_tt'], H['BP_tt'], a0t, a0t, be0t, be0t, w2)
        c1t = H['cQ_t'] + b0 * a0t * w1; c2t = H['cQ_t'] + b0 * a0t * w2
        c1g = H['cQ_g'] + b0 * a0g * w1; c2g = H['cQ_g'] + b0 * a0g * w2
        pt = H['cP_t'] + (e / 4) * b0 * be0t; pg = H['cP_g'] + (e / 4) * b0 * be0g
        mB = (m1 * B2tg + m2 * B1tg) / 2
        crossQ = (c1t * c2g + c1g * c2t) / 2
        crossP = k2 * ((pt * pg + pg * pt) / 2)
        Dk = mB - crossQ - crossP
        S2 = (m1 * B2tt + m2 * B1tt) / 2 - c1t * c2t - k2 * (pt * pt)        # plain products, as assemble3 (V3-D12)
        out[kn] = {'D': Dk, 'S2': S2}
    return out


def position_controls(J, dps, H):
    """C7 at this point: c0 family, cQ[tS], cQ[g] by the position-space method (kernel3)"""
    from kernel3 import KernelPoly, K0Poly, RatPoly, VQ_tauS, VQ_g, poly_moments
    rr = sp.Symbol('r')
    D = sp.Rational(inst.D.numerator, inst.D.denominator)
    zeta = sp.Poly(((rr - D / 2) * (3 * D / 4 - rr)) ** 6, rr)
    z1, z3 = zeta.diff(rr), zeta.diff(rr).diff(rr).diff(rr)
    lo, hi = D / 2, 3 * D / 4
    cb = (lo + hi) / 2
    iv.dps = dps
    A3 = poly_moments(z3, lo, hi, cb, 200)
    A1 = poly_moments(z1, lo, hi, cb, 200)
    w1sq = (iv.pi / ivq(inst.D)) ** 2
    toiv = lambda v: iv.mpf(int(sp.numer(v))) / int(sp.denom(v))
    B = [toiv(a3) + w1sq * toiv(a1) for a3, a1 in zip(A3, A1)]
    X = iv.mpf([toiv(lo).a, toiv(hi).b])
    def sup_poly(P):
        acc = iv.mpf(0)
        for (k,), c in P.terms():
            acc += toiv(c) * X ** k
        return mag(acc)
    L1b = (toiv(hi - lo) * (iv.mpf(sup_poly(z3)) + w1sq * iv.mpf(sup_poly(z1)))).b
    Fr = lambda v: Fraction(int(sp.numer(v)), int(sp.denom(v)))
    kp = KernelPoly(inst.D, B, L1b, Fr(cb), Fr((hi - lo) / 2), inst.delta / 4, inst.delta / 4)
    P = RatPoly(kp)
    k0p = K0Poly(inst.D, 3 * inst.delta / 8, inst.delta / 8)
    P0 = RatPoly(k0p)
    Dfac = iv.pi * inst.D.denominator / inst.D.numerator
    lam = Dfac * J
    Le = iv.log(ivq(inst.eps))
    x0v, x0i = VQ_tauS(inst, P0, J, dps, lam, Le, Dfac)
    ctv, cti = VQ_tauS(inst, P, J, dps, lam, Le, Dfac)
    cgv, cgi = VQ_g(inst, P, J, dps, lam, Le, Dfac, NTAYLOR)
    rows = {}
    for name, pos, modes, inf in (('c0_family', x0v, H['X0'], x0i), ('cQ_tS', ctv, H['cQ_t'], cti), ('cQ_g', cgv, H['cQ_g'], cgi)):
        rows[name] = {'position': ivstr(pos), 'mode_sum': ivstr(modes), 'intersect': intersects(pos, modes),
                      'rel_diff_mid': mpmath.nstr(mpmath.mpf(abs((pos.mid - modes.mid) / modes.mid).b), 3)
                      if not (modes.mid.a == 0) else None, 'position_info': inf}
    return rows, {'kernel': kp.info, 'kernel_N': kp.N, 'K0': k0p.info, 'P_err': mpmath.nstr(P.err, 4), 'P_errp': mpmath.nstr(P.errp, 4)}


def do_controls(K, J, dps, enc, H3, H, res, extra, batch):
    kap = kappas(inst.eps)
    out = {'K': K, 'J': J}
    # C1 (i): assembly with cQ = cP = 0 must give exactly m_ B(tS, g; kappa)
    H0 = dict(H);
    for k in ('cQ_t', 'cQ_g', 'cP_t', 'cP_g'):
        H0[k] = iv.mpf(0)
    r0 = assemble3(H0, kap)
    c1a = all(same_bits(r0[kn]['D'], H['m'] * (H['BQ_tg'] + kap[kn] ** 2 * H['BP_tg'])) for kn in kap)
    # C1 (ii): v3's recomputed B vs v2's stored enclosures
    v2B = v2_hat_B(K)
    c1b_rows = {}
    for k in ('BQ_tg', 'BP_tg', 'BQ_tt', 'BP_tt'):
        c1b_rows[k] = {'v3': ivstr(H3[k]), 'v2': ivstr(v2B[k]), 'intersect': intersects(H3[k], v2B[k])}
    for kn, kv in kap.items():
        for pair in ('tg', 'tt'):
            b3 = H3['BQ_' + pair] + kv ** 2 * H3['BP_' + pair]
            b2 = v2B['BQ_' + pair] + kv ** 2 * v2B['BP_' + pair]
            c1b_rows[f'B_{pair}@{kn}'] = {'v3': ivstr(b3), 'v2': ivstr(b2), 'intersect': intersects(b3, b2)}
    out['C1'] = {'D_equals_mB_bitwise': c1a, 'B_v3_vs_v2': c1b_rows,
                 'pass': bool(c1a and all(v['intersect'] for v in c1b_rows.values()))}
    # C3: coefficients of tS fed in place of g's -> D must equal S2 bit for bit (V3-D7), hence > 0
    Ht = dict(H); Ht['cQ_g'] = H['cQ_t']; Ht['cP_g'] = H['cP_t']; Ht['BQ_tg'] = H['BQ_tt']; Ht['BP_tg'] = H['BP_tt']
    r3 = assemble3(Ht, kap)
    c3 = {kn: {'D(g:=tS)': ivstr(r3[kn]['D']), 'S2': ivstr(res[kn]['S2']), 'bitwise_equal': same_bits(r3[kn]['D'], res[kn]['S2']),
               'positive': sgn(r3[kn]['D']) == '+'} for kn in kap}
    out['C3'] = {'rows': c3, 'pass': all(v['bitwise_equal'] and v['positive'] for v in c3.values())}
    # C4: g -> -g at coefficient level gives exactly -D; g == 0 gives exactly 0  (both through the v3 pipeline, v3 B)
    Hv = hat_sums(inst, enc, M_HAT)
    rv = assemble3(Hv, kap)
    Hn = hat_sums(inst, extra['neg'], M_HAT); rn = assemble3(Hn, kap)
    Hz = hat_sums(inst, extra['zero'], M_HAT); rz = assemble3(Hz, kap)
    c4 = {kn: {'neg_exact': same_bits(rn[kn]['D'], -rv[kn]['D']),
               'zero_exact': rz[kn]['D'].a == 0 and rz[kn]['D'].b == 0} for kn in kap}
    c4['cQ_g,cP_g zero'] = all(Hz[k].a == 0 and Hz[k].b == 0 for k in ('cQ_g', 'cP_g'))
    out['C4'] = {'rows': c4, 'pass': all((v['neg_exact'] and v['zero_exact']) for kn, v in c4.items() if kn in kap) and c4['cQ_g,cP_g zero']}
    # C6: n = 0 widths, unequal between polarisations
    n0 = n0_coefficients(J, dps, batch)
    c6rows = []
    ws = [Fraction(1, 8), Fraction(1, 2), Fraction(2)]
    ok6 = n0['alpha0_tS_exact_zero'] and n0['beta0_tS_exact_zero']
    for w1 in ws:
        for w2 in ws:
            g = general_assembly(H, n0, ivq(w1), ivq(w2), kap)
            same = all(same_bits(g[kn]['D'], res[kn]['D']) and same_bits(g[kn]['S2'], res[kn]['S2']) for kn in kap)
            c6rows.append({'w1': str(w1), 'w2': str(w2), 'bitwise_identical': same})
            ok6 &= same
    out['C6'] = {'ah0_g': ivstr(n0['ah0_g']), 'beh0_g': ivstr(n0['beh0_g']), 'alpha0_tS_exact_zero': n0['alpha0_tS_exact_zero'],
                 'beta0_tS_exact_zero': n0['beta0_tS_exact_zero'], 'bh0': '0 (exact, stage 2)', 'rows': c6rows, 'pass': bool(ok6)}
    # C7: position-space method
    rows7, info7 = position_controls(J, dps, H)
    out['C7'] = {'rows': rows7, 'info': info7, 'pass': all(v['intersect'] for v in rows7.values())}
    out['all_pass'] = all(out[c]['pass'] for c in ('C1', 'C3', 'C4', 'C6', 'C7'))
    return out


# ------------------------------------------------------------------------------------------------ main loop
t0 = time.time()
cfs = None
BHS = {}                                            # BHat per working precision (the 120-digit rise applies to bh too, V3-D12)
for K in Ks:
    J = JperK * Fraction(K)
    assert J.denominator == 1
    J = int(J)
    if K in data['points'] and data['points'][K].get('done'):
        print('skip K', K, flush=True); continue
    needs_gate = (setname != 'R0') or Fraction(K) >= 16
    if needs_gate and not gate_ok():
        raise SystemExit(f'GATE (V3-D8): controls at R0 K = 1/4 and 8 not all passed, or C2 missing; refusing {setname} K={K}')
    check_cap()
    if cfs is None:
        with Step(f'3 {setname} closed forms'):
            cfs = build_cfs()
        print(f'closed forms built in {time.time()-t0:.1f}s', flush=True)
    is_ctrl = (setname, K) in CONTROL_POINTS
    dps = 60
    while True:
        with Step(f'3 {setname} K={K} J={J} dps={dps}'):
            if dps not in BHS:
                BHS[dps] = BHat(inst.D, dps)
            enc, H3, H, res, info, extra, batch = run_sums(cfs, BHS[dps], J, dps, K, variants=is_ctrl,
                                                           log=lambda s: print(s, flush=True))
        zero_in = any(sgn(res[kn]['D']) == '0?' for kn in res) or any(sgn(res[kn]['S2']) == '0?' for kn in res)
        if zero_in and dps < 120:
            print(f'{setname} K={K}: enclosure of D or S2 contains 0 at {dps} digits -> single rise to 120 digits', flush=True)
            dps = 120
            continue
        break
    kap = kappas(inst.eps)
    pt = {'K': K, 'J': J, 'digits': dps, 'label': LABEL_SEEN if Fraction(K) <= 8 else 'G_haut_prime (verdict set)',
          **info,
          'hat': {k: {'enc': ivstr(v), 'exact': ivexact(v)} for k, v in H.items()},
          'hat_v3_B': {k: {'enc': ivstr(H3[k]), 'exact': ivexact(H3[k])} for k in ('BQ_tg', 'BP_tg', 'BQ_tt', 'BP_tt')},
          'kappa': pack_res(res)}
    v2B = v2_hat_B(K)
    if v2B is not None:
        pt['B_v3_vs_v2_intersect'] = {k: intersects(H3[k], v2B[k]) for k in v2B}
    pt['sign_D_on_[k0/4,4k0]'] = sgn(res['k0/4']['D']) if sgn(res['k0/4']['D']) == sgn(res['4k0']['D']) else 'mixed/undecided'
    pt['C2_pass'] = all(sgn(res[kn]['S2']) == '+' for kn in kap)
    pt['C5iv_cP'] = {'cP_t': ivstr(H['cP_t']), 'cP_g': ivstr(H['cP_g']),
                     'cP_t_excludes_0': sgn(H['cP_t']) != '0?', 'cP_g_excludes_0': sgn(H['cP_g']) != '0?',
                     'note': 'Tier C prediction cP = 0 (section 1.4.1): reported, not a pass control'}
    pt['cross_term_inversion'] = {kn: (sgn(res[kn]['D']) in '+-' and sgn(res[kn]['mB_tg']) in '+-' and
                                       sgn(res[kn]['D']) != sgn(res[kn]['mB_tg'])) for kn in kap}
    pt['D_over_J_kappa0'] = ivstr(res['k0']['D'] / J)
    pt['D_over_J_kappa0_exact'] = ivexact(res['k0']['D'] / J)
    if is_ctrl:
        with Step(f'3 {setname} K={K} controls C1 C3 C4 C6 C7'):
            ctrl = do_controls(K, J, dps, enc, H3, H, res, extra, batch)
        controls[K] = ctrl
        jdump(controls, cpath)
        pt['controls'] = {c: ctrl[c]['pass'] for c in ('C1', 'C3', 'C4', 'C6', 'C7')}
        print(f'CONTROLS {setname} K={K}:', pt['controls'], flush=True)
    pt['done'] = True
    data['points'][K] = pt
    jdump(data, path)
    print(f"{setname} K={K} J={J}: D(k0) {pt['kappa']['k0']['D']['enc']} sign {pt['kappa']['k0']['sign_D']} "
          f"range {pt['sign_D_on_[k0/4,4k0]']} mu(k0) {pt['kappa']['k0']['mu_D']} C2 {pt['C2_pass']} M={info['M']} "
          f"B from {info['B_source']} cpu {info['cpu_s']}s", flush=True)
    if not pt['C2_pass']:
        print('C2 FAILED -> stop (INDETERMINE (e), outillage)', flush=True); break
    if is_ctrl and not controls[K]['all_pass']:
        print('PASS CONTROL FAILED -> stop (INDETERMINE (e), outillage); record in DEVIATIONS before any fix', flush=True); break
