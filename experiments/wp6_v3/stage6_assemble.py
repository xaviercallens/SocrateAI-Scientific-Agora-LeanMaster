"""WP6 v3 stage 6 = results.json and the verdict exactly per protocol section 4 with its precedence list.
  nice -n 19 ~/venv/bin/python -I stage6_assemble.py
The verdict code only reads the stored results; it decides nothing that the protocol does not fix.  An ECHEC label (and in
particular 'inversion par le terme croise') is flagged for Xavier before any restitution (section 9, item 10)."""
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common3
from common3 import RESULTS, HERE, G_HIGH_PRIME, K_ALL, G_HIGH_V2, ledger_total_hours, CPU_CAP_HOURS, sha256_file, jdump
import json, glob
from fractions import Fraction
import mpmath
from mpmath import iv
from v3lib import ivload, sgn, mu_of
iv.dps = 60

def L(path):
    p = os.path.join(RESULTS, path)
    return json.load(open(p)) if os.path.exists(p) else None

st1, st2, ctrl = L('stage1_tool_controls.json'), L('stage2_bhat_m.json'), L('controls_R0.json') or {}
grids = {s: (L(f'{s}_grid.json') or {'points': {}})['points'] for s in ('R0', 'R1', 'R2')}
# superseded attempts (V3-D14, V3-D15) are kept in the files for the record but never enter the tables or the verdict
attempts = {s: sorted(k for k in g if 'attempt' in k) for s, g in grids.items()}
grids = {s: {k: v for k, v in g.items() if 'attempt' not in k} for s, g in grids.items()}
rinf = (L('Rinf.json') or {'points': {}})['points']
KAP = ('k0/4', 'k0', '4k0')

def Dv(s, K, kn):
    return ivload(grids[s][K]['kappa'][kn]['D']['exact'])

def fld(s, K, kn, f):
    return ivload(grids[s][K]['kappa'][kn][f]['exact'])

out = {'protocol': 'prereg-wp6-v3 (4bb5010)', 'tier': 'X (interval enclosures of a Tier C formula); R-inf: X with estimated error',
       'scripts_sha256': {os.path.basename(p): sha256_file(p) for p in sorted(glob.glob(os.path.join(HERE, '*.py')))},
       'cpu_hours_used': round(ledger_total_hours(), 3)}

# ---------------------------------------------------------------- control status
pc = {}
pc['C5i'] = bool(st1 and st1['C5i_pass']); pc['C5ii'] = bool(st1 and st1['C5ii_pass']); pc['C5iii'] = bool(st1 and st1['C5iii_pass'])
pc['C7_planted'] = bool(st1 and st1['C7_planted_pass']); pc['C8'] = bool(st1 and st1['C8_pass'])
pc['C9'] = {s: bool(st2 and st2.get(s, {}).get('C9', {}).get('pass')) for s in ('R0', 'R1', 'R2')}
pc['S3.1'] = {s: bool(st2 and st2.get(s, {}).get('done')) for s in ('R0', 'R1', 'R2')}
for K in ('1/4', '8'):
    c = ctrl.get(K, {})
    for name in ('C1', 'C3', 'C4', 'C6', 'C7'):
        pc[f'{name}@R0 K={K}'] = bool(c.get(name, {}).get('pass'))
pc['C2_all_points'] = all(p.get('C2_pass') for s in grids for p in grids[s].values())
out['pass_controls'] = pc
flat = [v for v in pc.values() if isinstance(v, bool)] + [v for d in pc.values() if isinstance(d, dict) for v in d.values()]
controls_ok = all(flat)
# formula disagreement (section 3.0): C1 (bitwise part), C3 or the Fock model C5(ii) contradicting the assembly of D
formula_bad = (not pc['C5ii']) or any(not ctrl.get(K, {}).get('C1', {}).get('D_equals_mB_bitwise', True) for K in ('1/4', '8')) \
    or any(not ctrl.get(K, {}).get('C3', {}).get('pass', True) for K in ('1/4', '8') if K in ctrl)

# ---------------------------------------------------------------- tables
table = {}
for s in ('R0', 'R1', 'R2'):
    rows = []
    for K in sorted(grids[s], key=Fraction):
        p = grids[s][K]
        row = {'K': K, 'J': p['J'], 'label': p['label'], 'M': p['M'], 'digits': p['digits'], 'B_source': p['B_source'],
               'cpu_s': p['cpu_s'], 'C2': p['C2_pass'], 'sign_D_on_range': p['sign_D_on_[k0/4,4k0]']}
        for kn in KAP:
            k = p['kappa'][kn]
            row[kn] = {'D': k['D']['enc'], 'mu': k['mu_D'], 'sign': k['sign_D'], 'mB_tg': k['mB_tg']['enc'],
                       'cQcQ': k['cQcQ']['enc'], 'k2cPcP': k['k2cPcP']['enc'], 'S2': k['S2']['enc'],
                       'rho': k['rho']['enc'] if k.get('rho') else None,
                       'absMV_over_sqrt_MM_VV': k['absMV_over_sqrt_MM_VV']['enc'] if k.get('absMV_over_sqrt_MM_VV') else None}
        row['m'] = p['hat']['m']['enc']; row['cQ_t'] = p['hat']['cQ_t']['enc']; row['cQ_g'] = p['hat']['cQ_g']['enc']
        row['cP_t'] = p['hat']['cP_t']['enc']; row['cP_g'] = p['hat']['cP_g']['enc']
        row['cP_t_excludes_0'] = p['C5iv_cP']['cP_t_excludes_0']; row['cP_g_excludes_0'] = p['C5iv_cP']['cP_g_excludes_0']
        row['cross_term_inversion'] = p['cross_term_inversion']
        row['D_over_J_kappa0'] = p['D_over_J_kappa0']
        rows.append(row)
    table[s] = rows
out['grid'] = table
out['Rinf'] = rinf

# smallest K of R0 from which D is certified < 0 on the range (descriptive)
kstar = None
for K in sorted(grids['R0'], key=Fraction, reverse=True):
    if grids['R0'][K]['sign_D_on_[k0/4,4k0]'] == '-':
        kstar = K
    else:
        break
out['descriptive_smallest_K_R0_D_certified_negative_from_there_on'] = kstar

# ---------------------------------------------------------------- verdict (section 4, precedence)
GP = G_HIGH_PRIME
complete = all(K in grids[s] and grids[s][K].get('done') for s in ('R0', 'R1', 'R2') for K in GP)
cap_hit = ledger_total_hours() >= CPU_CAP_HOURS
signs = {}
for s in ('R0', 'R1', 'R2'):
    for K in GP:
        if K in grids[s]:
            for kn in KAP:
                signs[(s, K, kn)] = grids[s][K]['kappa'][kn]['sign_D']
cert_signs = {v for v in signs.values() if v in '+-'}
any_zero = any(v == '0?' for v in signs.values())
dep_choices = complete and len(cert_signs) > 1          # (c): R0 vs R1/R2 or a kappa bound differ on G'

def stabilised():
    try:
        x = [Dv('R0', K, 'k0') / grids['R0'][K]['J'] for K in GP]
    except KeyError:
        return False, None
    c = [v.mid for v in x]
    vals = []
    for a, b in ((c[0], c[1]), (c[1], c[2])):
        rel = abs((b - a) / a)
        vals.append(rel)
    ok = all(v.b <= mpmath.mpf('0.10') for v in vals)
    return ok, [mpmath.nstr(mpmath.mpf(v.b), 4) for v in vals]

stab_ok, stab_vals = stabilised()
out['stabilisation_R0_D_over_J_kappa0'] = {'rel_variations_16_32_and_32_64': stab_vals, 'le_10_percent': stab_ok}
def mu_upper(x):
    """mu_D is stored as an interval string '[lo, hi]' (or a number); use its upper end (conservative)"""
    x = str(x).strip()
    return mpmath.mpf(x.strip('[]').split(',')[-1]) if x.startswith('[') else mpmath.mpf(x)

mu_ok_k0 = complete and all(mu_upper(grids['R0'][K]['kappa']['k0']['mu_D']) <= mpmath.mpf('1e-6') for K in GP)
echec_inst = complete and all(signs.get(('R0', K, 'k0')) == '+' for K in GP) and mu_ok_k0 and stab_ok
inversion = echec_inst and all(grids['R0'][K]['kappa']['k0']['sign_mB_tg'] == '-' for K in GP)
rinf_pts = [rinf.get(k) for k in ('8', '16', '32')]
rinf_complete = all(p is not None for p in rinf_pts)
rinf_neg = rinf_complete and all(all(p['rows'][kn]['sign_D'] == '-' and p['rows'][kn]['sign_counts'] for kn in KAP) for p in rinf_pts)
rinf_pos = rinf_complete and all(all(p['rows'][kn]['sign_D'] == '+' and p['rows'][kn]['sign_counts'] for kn in KAP) for p in rinf_pts)
echec_fam = echec_inst and rinf_pos
succ_R = complete and all(grids[s][K]['sign_D_on_[k0/4,4k0]'] == '-' for s in ('R0', 'R1', 'R2') for K in GP)
success = succ_R and rinf_neg
ind_f = succ_R and not rinf_neg
ind_a = complete and (any_zero or (all(signs.get(('R0', K, 'k0')) == '+' for K in GP) and not mu_ok_k0))
ind_b = complete and not success and not echec_inst

if formula_bad:
    verdict = 'DESACCORD DE FORMULE'
elif not controls_ok:
    verdict = 'INDETERMINE (e) outillage'
elif not complete and cap_hit:
    verdict = 'INDETERMINE (d) plafond CPU'
elif not complete:
    verdict = 'NOT YET: grid on G_haut\' incomplete (run still in progress)'
elif dep_choices:
    verdict = 'INDETERMINE (c) dependance aux choix'
elif echec_fam:
    verdict = 'ECHEC dans la famille'
elif echec_inst:
    verdict = 'ECHEC sur l\'instance figee' + (' -- inversion par le terme croise' if inversion else '')
elif success:
    verdict = 'SUCCES (instance)'
elif ind_f:
    verdict = 'INDETERMINE (f) R-inf manquant' if not rinf_complete else 'INDETERMINE (f) R-inf: estimated error >= |D| (or sign not negative) at some point'
elif ind_a:
    verdict = 'INDETERMINE (a)'
elif ind_b:
    verdict = 'INDETERMINE (b)'
else:
    verdict = 'INDETERMINE (g) non couvert'
out['verdict'] = verdict
out['tooling_deviations'] = ('deux contrôles d\'outillage en échec puis corrigés (V3-D14 : lecteur des décimales v2 ; '
                             'V3-D15 : arrondi des coefficients avant produit), décisions de Xavier du 2026-12-07')
out['superseded_attempts_excluded'] = attempts
out['verdict_inputs'] = {'controls_ok': controls_ok, 'formula_bad': formula_bad, 'grid_complete_on_G_prime': complete,
                         'cap_hit': cap_hit, 'signs_on_G_prime': {f'{s} K={K} {kn}': v for (s, K, kn), v in signs.items()},
                         'dependence_on_choices': dep_choices, 'mu_le_1e-6_R0_k0': mu_ok_k0, 'echec_instance': echec_inst,
                         'inversion_par_le_terme_croise': inversion, 'Rinf_complete': rinf_complete, 'Rinf_all_negative_counted': rinf_neg,
                         'Rinf_all_positive_counted': rinf_pos, 'success_R0_R2': succ_R}
out['secondary'] = 'DESACCORD STRUCTUREL not applicable (S3.9 not adopted, P1 stays Tier L)'
out['flag_for_Xavier'] = ('ECHEC label: submit to Xavier before any restitution (WP7)' if verdict.startswith('ECHEC') else None)
out['cross_term_inversion_points'] = [f'{s} K={r["K"]} {kn}' for s in table for r in table[s] for kn, v in r['cross_term_inversion'].items() if v]
jdump(out, os.path.join(RESULTS, 'results.json'))
print('VERDICT:', verdict)
print(json.dumps(out['verdict_inputs'], indent=1)[:3000])
