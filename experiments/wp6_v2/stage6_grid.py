"""Stage 6 = S1.6/S1.7 for one robustness set on its K grid, increasing K, checkpointed per J.
Usage: nice -n 19 ~/venv/bin/python -I stage6_grid.py R0 [K ...]
Each completed J is appended to results/<set>_grid.json and to CPU_LEDGER.md; a restart skips completed J.
Per D1, the sign reported is the sign of B(tau_S, g) only; the frozen mapping to c^(C.27) is conditional on M^1 = 0."""
import sys, os, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import Step, RESULTS, check_cap
from fractions import Fraction
from mpmath import iv
import mpmath
from wp6lib import ClosedForm
from wp6_model import Instance
from s1_6_driver import Coef, certified_sums, assemble, g_error_models, ivs

SETS = {'R0': ('1/4', '1/5', 'sym8'), 'R1': ('1/8', '1/5', 'sym8'), 'R2': ('1/4', '1/8', 'asym8_12')}
NTAYLOR = 30
setname = sys.argv[1]
Ks = [Fraction(k) for k in (sys.argv[2:] or ['1/4', '1/2', '1', '2', '4', '8', '16', '32', '64'])]
eps, dD, psik = SETS[setname]
inst = Instance(eps, dD, psik)
JperK = 8 * inst.D / inst.delta                     # K = J delta/(8D)
path = os.path.join(RESULTS, f'{setname}_grid.json')
data = json.load(open(path)) if os.path.exists(path) else {'set': setname, 'points': {}}
t0 = time.time()
cfs = {'alpha_tau': ClosedForm(inst.alpha_tau_integrand(), inst.lo, inst.hi),
       'beta_tau': ClosedForm(inst.beta_tau_integrand(), inst.lo, inst.hi),
       'alpha_g': ClosedForm(inst.alpha_g_integrand(NTAYLOR), inst.lo, inst.hi),
       'beta_g': ClosedForm(inst.beta_g_integrand(NTAYLOR), inst.lo, inst.hi),
       'q0_g': ClosedForm(inst.q0_integrand_g(NTAYLOR), inst.lo, inst.hi)}
print(f'closed forms built in {time.time()-t0:.1f}s', flush=True)
for K in Ks:
    J = JperK * K
    assert J.denominator == 1
    J = int(J)
    key = str(K)
    if key in data['points'] and data['points'][key].get('done'):
        print('skip K', key); continue
    check_cap()
    dps = 60
    while True:
        with Step(f'6 {setname} K={key} J={J} dps={dps}'):
            ea, eb, ec0, einfo = g_error_models(inst, J, NTAYLOR, dps)
            cA_t = Coef(cfs['alpha_tau'], inst, J, dps)
            cB_t = Coef(cfs['beta_tau'], inst, J, dps)
            cA_g = Coef(cfs['alpha_g'], inst, J, dps, err_laurent=ea, const_cf=cfs['q0_g'], const_err=ec0)
            cB_g = Coef(cfs['beta_g'], inst, J, dps, err_laurent=eb)
            tc = time.process_time()
            res, info = certified_sums(cA_t, cB_t, cA_g, cB_g, J, dps, log=lambda s: print(s, flush=True))
            vals, signs = assemble(inst, res, dps)
            cpu = time.process_time() - tc
        zero_in = signs['B_tg_kappa0'] == '0?' or signs['B_tt_kappa0'] == '0?'
        if zero_in and dps < 120:
            print(f'K={key}: enclosure contains 0 at {dps} digits -> 120 digits (ladder)', flush=True)
            dps = 120
            continue
        break
    pt = {'K': key, 'J': J, 'digits': dps, 'M': info['M'], 'T': info['T'], 'tail_target_met': info['tail_target_met'],
          'tails_unnormalised': info['tails'], 'taylor': einfo, 'cpu_s': cpu,
          'values': {k: ivs(v) for k, v in vals.items()}, 'signs': signs,
          'P5_pass': signs['B_tt_sign_on_[k0/4,4k0]'] == '+',
          'B_tg_kappa0_over_J': ivs(vals['B_tg_kappa0'] / J), 'done': True}
    data['points'][key] = pt
    json.dump(data, open(path, 'w'), indent=1)
    print(f"K={key} J={J}: B_tg(kappa0) in {pt['values']['B_tg_kappa0']} sign {signs['B_tg_kappa0']}; "
          f"over kappa range {signs['B_tg_sign_on_[k0/4,4k0]']}; P5 {pt['P5_pass']}; M={info['M']}; cpu {cpu:.0f}s", flush=True)
    if not pt['P5_pass']:
        print('P5 FAILED -> stop (non concluant, outillage)'); break
