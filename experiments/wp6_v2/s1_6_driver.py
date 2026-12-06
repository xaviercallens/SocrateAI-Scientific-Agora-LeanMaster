"""WP6 v2 -- S1.6 certified sums for one instance and one J.

  SQ_xy = sum_{m>=1} alpha_m[x] alpha_m[y] / (2m),   SP_xy = sum_{m>=1} beta_m[x] beta_m[y] m / 2      (unnormalised cos)
  B_Q = (2/D) SQ,  B_P = (2/D) (eps/2)^2 SP,   B(kappa) = B_Q + kappa^2 B_P   (common factor 1/s > 0 dropped, D2)
Mode 0 contributes 0 exactly (alpha_0[tau_S] = beta_0[tau_S] = 0, stage 3).
Partial sums to M = J + T in interval arithmetic; tail bounded with the closed-form bounds of wp6lib (D4); T grows until the
tail bound is below 1e-30 of the certified magnitude of each sum (S1.6).  200 digits for |m - J| <= 8 and m <= 8 (D5).
"""
import time
from fractions import Fraction
from mpmath import iv
import mpmath
from wp6lib import ClosedForm, Evaluator, tail_sum_bound, mul_terms, enclose, mag, TP


class Coef:
    """one mode-coefficient family m -> enclosure, at a fixed J, with tail-bound terms"""

    def __init__(self, cf, inst, J, dps_base, err_laurent=None, const_cf=None, const_err=0):
        self.cf, self.J, self.inst = cf, J, inst
        self.ev = {}
        self.const = {}
        for dps in sorted({dps_base, 200}):
            iv.dps = dps
            D = inst.D
            Dfac = iv.pi * D.denominator / D.numerator
            Le = iv.log(iv.mpf(inst.eps.numerator) / inst.eps.denominator)
            self.ev[dps] = Evaluator(cf, Dfac * J, Le, Dfac, J)
            if const_cf is not None:
                cv = Evaluator(const_cf, Dfac * J, Le, Dfac, J).value(1)   # m-independent (classes a = 0 only)
                self.const[dps] = enclose(cv, const_err)
            else:
                self.const[dps] = iv.mpf(0)
        self.dps_base = dps_base
        self.err = err_laurent or {}            # {k: C}: |error_m| <= sum C w^k  (Taylor remainder)
        iv.dps = dps_base

    def near(self, m):
        return abs(m - self.J) <= 8 or m <= 8

    def value(self, m):
        dps = 200 if self.near(m) else self.dps_base
        iv.dps = dps
        v = self.ev[dps].value(m) + self.const[dps]
        if self.err:
            wv = self.ev[dps].Dfac * m
            e = iv.mpf(0)
            for k, C in self.err.items():
                e += iv.mpf(C) * (wv ** k if k >= 0 else 1 / wv ** (-k))
            v = enclose(v, e.b)
        iv.dps = self.dps_base
        return iv.mpf([v.a, v.b])           # re-rounded at base precision (outward)

    def tail_terms(self):
        iv.dps = self.dps_base
        E = self.ev[self.dps_base]
        terms = E.tail_terms(self.J)
        c = self.const[self.dps_base]
        if not (c.a == 0 and c.b == 0):
            terms.append((mag(c), 0, 0))
        for k, C in self.err.items():
            Ck = iv.mpf(C) * (E.Dfac ** k if k >= 0 else 1 / E.Dfac ** (-k))
            terms.append((mag(Ck), k, 0) if k >= 0 else (mag(Ck), 0, -k))
        return terms


def g_error_models(inst, J, N, dps):
    """Taylor-remainder error models for alpha_m[g], beta_m[g] and the Q(0) constant (all rigorous upper bounds)."""
    iv.dps = dps
    D = inst.D
    lamv = iv.pi * D.denominator / D.numerator * J
    Le = iv.log(iv.mpf(inst.eps.numerator) / inst.eps.denominator)
    R2, R1 = inst.taylor_remainders(N, abs(1 + Le).b)
    supTp = inst.sup_tp(inst.tauSp, lamv, Le)
    width = iv.mpf((inst.hi - inst.lo).numerator) / (inst.hi - inst.lo).denominator
    IA = (width * supTp).b                              # >= int |tau_S'| dr
    e2 = iv.mpf(inst.eps.numerator) / inst.eps.denominator / 2
    # alpha (rest): |W_q| <= eps/2 + 1/w, |W_q'| <= eps w/2 + 1
    err_a = {-1: (IA * R2).b, 0: (IA * (R2 * e2 + R1)).b, 1: (IA * R1 * e2).b}
    # beta: |sin/w| <= 1/w, |cos| <= 1
    err_b = {-1: (IA * R2).b, 0: (IA * R1).b}
    err_c0 = (e2 * IA * R2).b
    return err_a, err_b, err_c0, {'R2': str(R2), 'R1': str(R1), 'sup_tauS_prime': str(supTp), 'int_abs_tauS_prime_bound': str(IA)}


def certified_sums(cA_t, cB_t, cA_g, cB_g, J, dps, T0=200, rel_target=mpmath.mpf('1e-30'), Tmax=40000, log=print):
    """returns dict of enclosures for SQ_tg, SP_tg, SQ_tt, SP_tt (unnormalised) with tails included"""
    iv.dps = dps
    acc = {k: iv.mpf(0) for k in ('SQ_tg', 'SP_tg', 'SQ_tt', 'SP_tt')}
    with_g = cA_g is not None
    m = 0
    T = T0
    # tail-term lists (m-independent for fixed J)
    tA_t, tB_t = cA_t.tail_terms(), cB_t.tail_terms()
    tA_g = cA_g.tail_terms() if with_g else []
    tB_g = cB_g.tail_terms() if with_g else []
    def tails(M):
        half = lambda ts, dk, dp: [(c / 2, k + dk, p + dp) for c, k, p in ts]
        out = {}
        out['SQ_tt'] = tail_sum_bound(half(mul_terms(tA_t, tA_t), 0, 1), J, M)
        out['SP_tt'] = tail_sum_bound(half(mul_terms(tB_t, tB_t), 1, 0), J, M)
        if with_g:
            out['SQ_tg'] = tail_sum_bound(half(mul_terms(tA_t, tA_g), 0, 1), J, M)
            out['SP_tg'] = tail_sum_bound(half(mul_terms(tB_t, tB_g), 1, 0), J, M)
        else:
            out['SQ_tg'] = out['SP_tg'] = mpmath.mpf(0)
        return out
    t0 = time.time()
    maxw = {}
    while True:
        M = J + T
        while m < M:
            m += 1
            at, bt = cA_t.value(m), cB_t.value(m)
            acc['SQ_tt'] += at * at / (2 * m)
            acc['SP_tt'] += bt * bt * m / 2
            if with_g:
                ag, bg = cA_g.value(m), cB_g.value(m)
                acc['SQ_tg'] += at * ag / (2 * m)
                acc['SP_tg'] += bt * bg * m / 2
        tl = tails(M)
        ok = True
        for k in acc:
            v = acc[k]
            magmin = min(abs(v.a), abs(v.b)) if (v.a > 0 or v.b < 0) else mpmath.mpf(0)
            if tl[k] > rel_target * magmin and not (k.endswith('tg') and not with_g):
                ok = False
        log(f'  J={J} M={M} tails ' + ' '.join(f'{k}:{mpmath.nstr(tl[k], 3)}' for k in tl) + f' ({time.time()-t0:.0f}s)')
        if ok or T >= Tmax:
            break
        T = int(T * 1.6)
    res = {k: enclose(acc[k], tl[k]) for k in acc}
    return res, {'M': M, 'T': T, 'tails': {k: str(v) for k, v in tl.items()}, 'tail_target_met': ok,
                 'partial': {k: [str(v.a), str(v.b)] for k, v in acc.items()}}


def assemble(inst, res, dps):
    """B_Q, B_P (with orthonormal factor 2/D and (eps/2)^2), kappa0 = 16 pi^2/eps^2, sign over kappa in [kappa0/4, 4 kappa0]"""
    iv.dps = dps
    D = iv.mpf(inst.D.numerator) / inst.D.denominator
    e = iv.mpf(inst.eps.numerator) / inst.eps.denominator
    nf = 2 / D
    BQ_tg, BP_tg = nf * res['SQ_tg'], nf * (e / 2) ** 2 * res['SP_tg']
    BQ_tt, BP_tt = nf * res['SQ_tt'], nf * (e / 2) ** 2 * res['SP_tt']
    k0 = 16 * iv.pi ** 2 / e ** 2
    B = lambda kap: BQ_tg + kap ** 2 * BP_tg
    Bt = lambda kap: BQ_tt + kap ** 2 * BP_tt
    def sign(x):
        return '+' if x.a > 0 else ('-' if x.b < 0 else '0?')
    out = {'B_Q_tg': BQ_tg, 'B_P_tg': BP_tg, 'B_Q_tt': BQ_tt, 'B_P_tt': BP_tt,
           'kappa0': k0, 'B_tg_kappa0': B(k0), 'B_tg_kappa0/4': B(k0 / 4), 'B_tg_4kappa0': B(4 * k0),
           'B_tt_kappa0': Bt(k0), 'B_tt_kappa0/4': Bt(k0 / 4), 'B_tt_4kappa0': Bt(4 * k0)}
    s = {k: sign(v) for k, v in out.items() if k.startswith('B_t')}
    # B(kappa) is affine in kappa^2: its sign on the whole interval is decided by the two ends
    s['B_tg_sign_on_[k0/4,4k0]'] = s['B_tg_kappa0/4'] if s['B_tg_kappa0/4'] == s['B_tg_4kappa0'] else 'mixed/undecided'
    s['B_tt_sign_on_[k0/4,4k0]'] = s['B_tt_kappa0/4'] if s['B_tt_kappa0/4'] == s['B_tt_4kappa0'] else 'mixed/undecided'
    return out, s


def ivs(x):
    return [mpmath.nstr(x.a, 20), mpmath.nstr(x.b, 20)]
