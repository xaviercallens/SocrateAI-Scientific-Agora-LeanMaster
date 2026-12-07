"""WP6 v3 (prereg-wp6-v3, merge commit 4bb5010) -- shared configuration, paths and CPU ledger.

Protocol: docs/PREREG_WP6_V3_DRAFT_2026-12-06.md (FROZEN 2026-12-06, tag prereg-wp6-v3).
v2 code (experiments/wp6_v2/, branch wp6/run-v2-2026-12-06 at a404fee) is imported read-only (protocol section 3.6).
This module deliberately has a different name from v2's common.py: v2's ledger and results are never written.
Run every script as:
  OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 nice -n 19 ~/venv/bin/python -I experiments/wp6_v3/<script>.py
"""
import sys, os
sys.dont_write_bytecode = True          # nothing written into experiments/wp6_v2/__pycache__
for _k in ('OMP_NUM_THREADS', 'OPENBLAS_NUM_THREADS', 'MKL_NUM_THREADS'):
    os.environ.setdefault(_k, '1')
HERE = os.path.dirname(os.path.abspath(__file__))
V2 = os.path.normpath(os.path.join(HERE, '..', 'wp6_v2'))
if V2 not in sys.path:
    sys.path.insert(0, V2)
if HERE not in sys.path:
    sys.path.insert(0, HERE)
import json, resource, time, hashlib, datetime

RESULTS = os.path.join(HERE, 'results')
BIGDATA = '/mnt/disks/disk-socrateai-local-1/leanmaster/wp6_v3'
LEDGER = os.path.join(HERE, 'CPU_LEDGER.md')
CPU_CAP_HOURS = 16.0
os.makedirs(RESULTS, exist_ok=True)
os.makedirs(BIGDATA, exist_ok=True)

# frozen sets (protocol section 2 = v2 section 2, unchanged)
SETS = {'R0': ('1/4', '1/5', 'sym8'), 'R1': ('1/8', '1/5', 'sym8'), 'R2': ('1/4', '1/8', 'asym8_12')}
K_ALL = ['1/4', '1/2', '1', '2', '4', '8', '16', '32', '64']
G_HIGH_V2 = ['8', '16', '32', '64']
G_HIGH_PRIME = ['16', '32', '64']          # verdict set (Xavier's decision 2026-12-06)
NTAYLOR = 30                               # v2 S1.4 Taylor order for F_eps (reused)

V2_COMMIT = 'a404fee'


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        h.update(f.read())
    return h.hexdigest()


def cpu_seconds():
    s = resource.getrusage(resource.RUSAGE_SELF)
    c = resource.getrusage(resource.RUSAGE_CHILDREN)
    return s.ru_utime + s.ru_stime + c.ru_utime + c.ru_stime


def ledger_total_hours():
    tot = 0.0
    if not os.path.exists(LEDGER):
        return 0.0
    for line in open(LEDGER):
        if line.startswith('| ') and not line.startswith('| step') and not line.startswith('|---'):
            parts = [p.strip() for p in line.strip().strip('|').split('|')]
            try:
                tot += float(parts[2])
            except (ValueError, IndexError):
                pass
    return tot / 3600.0


def check_cap():
    used = ledger_total_hours()
    if used >= CPU_CAP_HOURS:
        raise SystemExit(f'CPU cap reached: {used:.3f} h >= {CPU_CAP_HOURS} h (stopping rule section 5.2)')
    return used


def ledger_append(step, cpu_s, note=''):
    prev = ledger_total_hours()
    now = datetime.datetime.utcnow().strftime('%Y-%m-%d %H:%M')
    with open(LEDGER, 'a') as f:
        f.write(f'| {step} | {now} | {cpu_s:.1f} | {prev + cpu_s/3600.0:.4f} | {note} |\n')


class Step:
    """with Step('name'): ...  -> appends the CPU time of the block to v3's CPU_LEDGER.md"""
    def __init__(self, name, note=''):
        self.name, self.note = name, note

    def __enter__(self):
        check_cap()
        self.t0 = cpu_seconds()
        self.w0 = time.time()
        return self

    def __exit__(self, *exc):
        dt = cpu_seconds() - self.t0
        status = 'ok' if exc[0] is None else f'EXCEPTION {exc[0].__name__}'
        ledger_append(self.name, dt, f'{self.note} wall {time.time()-self.w0:.0f}s; {status}')
        return False


def jdump(obj, path):
    tmp = path + '.tmp'
    with open(tmp, 'w') as f:
        json.dump(obj, f, indent=1, default=str)
    os.replace(tmp, path)
