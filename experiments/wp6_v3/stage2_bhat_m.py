"""WP6 v3 stage 2 = S3.1 (bh_n for all n, exact closed form with n symbolic), S3.2 (m_ = s<MM>) and C9, per set.
  OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 nice -n 19 ~/venv/bin/python -I stage2_bhat_m.py [R0 R1 R2]
R2 has the same eps (hence D) and zeta as R0: checked exactly, then the R0 data are reused for R2."""
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common3
from common3 import Step, RESULTS, BIGDATA, SETS, jdump, sha256_file
import json, time, hashlib
from fractions import Fraction
import sympy as sp
import mpmath
from mpmath import iv
from v3lib import BHat, ivstr, ivexact
from wp6lib import sympy_to_iv

T_M = 20000          # mode-sum length for m_ (tail C_b^2/(14 T^7))
path = os.path.join(RESULTS, 'stage2_bhat_m.json')
out = json.load(open(path)) if os.path.exists(path) else {}
V2S5 = json.load(open(os.path.join(common3.V2, 'results', 'stage5_controls.json')))
sets = sys.argv[1:] or ['R0', 'R1', 'R2']
r = sp.Symbol('r', real=True)
n = sp.Symbol('n', integer=True, positive=True)

for st in sets:
    if out.get(st, {}).get('done'):
        print('skip', st); continue
    eps = sp.Rational(SETS[st][0]); D = (1 - eps) / 2
    rec = {'eps': str(eps), 'D': str(D)}
    if st == 'R2':
        with Step('2 S3.1 R2 = R0 zeta/D identity check'):
            eps0 = sp.Rational(SETS['R0'][0]); D0 = (1 - eps0) / 2
            z0 = ((r - D0 / 2) * (3 * D0 / 4 - r)) ** 6
            z2 = ((r - D / 2) * (3 * D / 4 - r)) ** 6
            same = (D == D0) and sp.expand(z0 - z2) == 0
            rec['same_as_R0'] = bool(same)
            assert same and out.get('R0', {}).get('done'), 'R2 needs R0 first and identical zeta/D'
            rec.update({k: v for k, v in out['R0'].items() if k not in ('eps', 'D')})
            rec['note'] = 'zeta and D identical to R0 (exact): b_n, C_b and m_ are those of R0'
            out[st] = rec
            jdump(out, path)
        continue
    with Step(f'2 S3.1 {st} closed form b_n (n symbolic) + checks'):
        t0 = time.time()
        zeta = ((r - D / 2) * (3 * D / 4 - r)) ** 6
        w1 = sp.pi / D
        wn = n * sp.pi / D
        b = sp.diff(sp.diff(zeta, r, 2) + w1 ** 2 * zeta, r)
        Z = sp.integrate(sp.expand(zeta * sp.sin(wn * r)), (r, D / 2, 3 * D / 4))
        Z = sp.simplify(Z)
        bh = sp.sqrt(2 / D) * wn * (w1 ** 2 - wn ** 2) * Z            # IBP form (V3-D4), n >= 1
        txt = sp.srepr(bh)
        cpath = os.path.join(BIGDATA, f'{st}_bhat_closed_form_srepr.txt')
        open(cpath, 'w').write(txt)
        rec['closed_form'] = {'expr': str(bh)[:4000], 'srepr_path': cpath, 'srepr_sha256': hashlib.sha256(txt.encode()).hexdigest(),
                              'build_s': round(time.time() - t0, 1)}
        # (i) identity: direct int b cos(w_n r) vs IBP form, symbolic n
        direct = sp.sqrt(2 / D) * sp.integrate(sp.expand(b * sp.cos(wn * r)), (r, D / 2, 3 * D / 4))
        diff_sym = sp.simplify(sp.expand(direct - bh))
        rec['identity_symbolic_n_residual'] = str(diff_sym)
        # exact check at n = 1..12 as well (independent of simplify's power)
        res_k = {}
        for k in range(1, 13):
            dk = sp.nsimplify(sp.simplify(direct.subs(n, k) - bh.subs(n, k)))
            res_k[k] = str(dk)
        rec['identity_n1_12_residuals'] = res_k
        # n = 0: bh_0 = int b sqrt(1/D) dr
        bh0 = sp.simplify(sp.sqrt(1 / D) * sp.integrate(sp.expand(b), (r, D / 2, 3 * D / 4)))
        exact = {0: bh0}
        for k in (1, 2, 3):
            exact[k] = sp.simplify(bh.subs(n, k))
        rec['exact_b0_b3'] = {k: str(v) for k, v in exact.items()}
        # (ii) against v2 stage 5 (R0) or a new direct computation (R1)
        cmp = {}
        for k in range(4):
            if st == 'R0':
                ref = sp.sympify(V2S5['b_n'][str(k)]['exact'])
                src = 'v2 stage 5 exact'
            else:
                phi = sp.sqrt(1 / D) if k == 0 else sp.sqrt(2 / D) * sp.cos(k * sp.pi / D * r)
                ref = sp.simplify(sp.integrate(sp.expand(b * phi), (r, D / 2, 3 * D / 4)))
                src = 'direct SymPy integral (as v2 stage 5)'
            cmp[k] = {'ref': str(ref)[:300], 'source': src, 'difference': str(sp.simplify(exact[k] - ref))}
        rec['check_vs_reference'] = cmp
        ok_i = (diff_sym == 0) and all(v == '0' for v in res_k.values())
        ok_ii = all(v['difference'] == '0' for v in cmp.values())
        rec['S3.1_identity_pass'] = bool(ok_i); rec['S3.1_reference_pass'] = bool(ok_ii)
        print(st, 'identity', ok_i, 'reference', ok_ii, flush=True)
    with Step(f'2 S3.1 {st} machinery vs closed form, C_b'):
        Dq = Fraction(str(D))
        BH = BHat(Dq)
        iv.dps = 60
        rows = []
        okm = True
        for k in (2, 3, 7, 50, 1001):
            v = BH.value(k)
            ref = sp.N(bh.subs(n, k), 80)
            mp_ref = iv.mpf(str(ref))
            inter = not (v.b < mp_ref.a - abs(mp_ref.a) * mpmath.mpf('1e-60') or mp_ref.b + abs(mp_ref.b) * mpmath.mpf('1e-60') < v.a)
            rows.append({'n': k, 'machinery': ivstr(v), 'sympy_N80': str(ref)[:40], 'consistent': inter})
            okm &= inter
        Cb = BH.C_b()
        rec['machinery_vs_closed_form'] = rows
        rec['machinery_pass'] = bool(okm)
        rec['C_b'] = mpmath.nstr(Cb, 20)
        rec['C_b_exact'] = ivexact(iv.mpf(Cb))
        print(st, 'machinery', okm, 'C_b', rec['C_b'], flush=True)
    with Step(f'2 C9 + S3.2 {st} m_ = sum_(n>=2) bh_n^2/(2n), T={T_M}'):
        iv.dps = 60
        b2 = BH.value(2)
        c9 = (exact[0] == 0) and (exact[1] == 0) and (b2.a > 0 or b2.b < 0)
        acc = iv.mpf(0)
        t0 = time.process_time()
        for k in range(2, T_M + 1):
            acc += BH.value(k) ** 2 / (2 * k)
        tail = (iv.mpf(Cb) ** 2 / (2 * 7 * iv.mpf(T_M) ** 7)).b
        mm = iv.mpf([acc.a, acc.b + tail])            # all terms >= 0: tail only raises the upper end
        rec['C9'] = {'b0': str(exact[0]), 'b1': str(exact[1]), 'b2_enclosure': ivstr(b2), 'pass': bool(c9 and mm.a > 0)}
        rec['m'] = {'enclosure': ivstr(mm), 'exact_endpoints': ivexact(mm), 'T': T_M, 'tail_bound': mpmath.nstr(tail, 5),
                    'partial_sum': ivstr(acc), 'mu_m': mpmath.nstr(((mm.b - mm.a) / (mm.a + mm.b)), 5),
                    'certified_positive': bool(mm.a > 0), 'cpu_s': round(time.process_time() - t0, 1)}
        rec['done'] = rec['S3.1_identity_pass'] and rec['S3.1_reference_pass'] and rec['machinery_pass'] and rec['C9']['pass']
        print(st, 'C9', rec['C9'], 'm', rec['m']['enclosure'], 'tail', rec['m']['tail_bound'], flush=True)
    out[st] = rec
    jdump(out, path)
print({st: out[st].get('done') for st in out})
