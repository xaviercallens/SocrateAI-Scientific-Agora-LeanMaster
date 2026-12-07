"""Stage 7 = S1.7 assembly: results/results.json from results/<set>_grid.json.
Per D1 (DEVIATIONS.md): only the certified sign of B(tau_S, g) is reported as a result; the frozen mapping
sign c^(C.27) = -sign B is printed as CONDITIONAL on M^1 = 0 (disputed), and no SUCCES/ECHEC label is attached.
Per D7: each point says whether the S1.6 T-rule was met and gives the achieved tail/|B| ratio.
nice -n 19 ~/venv/bin/python -I stage7_assemble.py"""
import sys, os, json, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import RESULTS, HERE, sha256_file
from fractions import Fraction
from mpmath import iv
import mpmath
iv.dps = 60

def I(pair):
    return iv.mpf([mpmath.mpf(pair[0].strip('[]').split(',')[0]), mpmath.mpf(pair[1].strip('[]').split(',')[-1])])

out = {'protocol': 'prereg-wp6-v2 (ce25793)', 'verdict': 'SUSPENDED: D1 (M^1 = 0 reading disputed); no SUCCES/ECHEC label',
       'scripts_sha256': {os.path.basename(p): sha256_file(p) for p in sorted(glob.glob(os.path.join(HERE, '*.py')) + glob.glob(os.path.join(HERE, '*.sh')))},
       'sets': {}}
for path in sorted(glob.glob(os.path.join(RESULTS, 'R*_grid.json'))):
    d = json.load(open(path))
    st = d['set']
    pts = sorted(d['points'].values(), key=lambda p: Fraction(p['K']))
    rows = []
    for p in pts:
        B0 = I(p['values']['B_tg_kappa0'])
        rows.append({'K': p['K'], 'J': p['J'], 'digits': p['digits'], 'M': p['M'], 'cpu_s': round(p['cpu_s']),
                     'B_tg(kappa0)': p['values']['B_tg_kappa0'], 'sign_B_tg(kappa0)': p['signs']['B_tg_kappa0'],
                     'sign_B_tg_on_[k0/4,4k0] (R3)': p['signs']['B_tg_sign_on_[k0/4,4k0]'],
                     'B_tt(kappa0) (P5)': p['values']['B_tt_kappa0'], 'P5_pass': p['P5_pass'],
                     'B_Q_tg': p['values']['B_Q_tg'], 'B_P_tg': p['values']['B_P_tg'],
                     'T_rule_met': p['tail_rule_met'], 'tail_ratios': p['tail_ratios'],
                     'conditional_sign_c (if M^1 = 0)': {'-': '+', '+': '-'}.get(p['signs']['B_tg_kappa0'], 'undecided'),
                     'B_tg(kappa0)/J': p['B_tg_kappa0_over_J']})
    # stabilisation of B/J on G_high (relative successive variations), and K*
    gh = [r for r in rows if Fraction(r['K']) in (8, 16, 32, 64)]
    var = []
    for a, b in zip(gh, gh[1:]):
        xa, xb = I(a['B_tg(kappa0)/J']), I(b['B_tg(kappa0)/J'])
        rv = abs(xb - xa) / abs(xa)
        var.append({'K': f"{a['K']}->{b['K']}", 'rel_variation': [mpmath.nstr(rv.a, 6), mpmath.nstr(rv.b, 6)]})
    neg = [Fraction(r['K']) for r in rows if r['sign_B_tg(kappa0)'] == '-']
    Ks = [Fraction(r['K']) for r in rows]
    Kstar = None
    for k in Ks:
        if all(r['sign_B_tg(kappa0)'] == '-' for r in rows if Fraction(r['K']) >= k):
            Kstar = str(k); break
    out['sets'][st] = {'points': rows, 'G_high_rel_variation_B_over_J': var,
                       'K_star (smallest K with B certified < 0 at all larger grid K done)': Kstar,
                       'K_done': [str(k) for k in Ks]}
    if st == 'R0':
        out['sets']['R4'] = {'note': 'L = 2: c^(C.27)(L=2) = 81 c^(C.27)(L=0) by the factorisation (B_L^2 x (L+1)^2, stage 5); '
                                     'the sign of B(tau_S, g) does not depend on L, so R4 signs equal R0 signs (structural, Tier C)'}
json.dump(out, open(os.path.join(RESULTS, 'results.json'), 'w'), indent=1)
for st, v in out['sets'].items():
    if 'points' not in v: continue
    print(st, 'K*', v['K_star (smallest K with B certified < 0 at all larger grid K done)'])
    for r in v['points']:
        print(f"  K={r['K']:>4} J={r['J']:>5} sign B(k0)={r['sign_B_tg(kappa0)']} R3={r['sign_B_tg_on_[k0/4,4k0] (R3)']} "
              f"P5={r['P5_pass']} T-rule={r['T_rule_met']} M={r['M']} B/J={r['B_tg(kappa0)/J'][0][:30]}")
    print('  G_high variations', v['G_high_rel_variation_B_over_J'])
