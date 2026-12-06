"""WP6 v2 (prereg-wp6-v2, ce25793) -- shared configuration and CPU ledger helper.

All choices come from docs/PREREG_WP6_V2_SYMBOLIC_DRAFT_2026-12-06.md section 2 (frozen 2026-12-06).
Run every script as:  nice -n 19 ~/venv/bin/python -I experiments/wp6_v2/<script>.py
"""
import json, os, resource, time, hashlib, datetime

HERE = os.path.dirname(os.path.abspath(__file__))
RESULTS = os.path.join(HERE, 'results')
BIGDATA = '/mnt/disks/disk-socrateai-local-1/leanmaster/wp6_v2'
LEDGER = os.path.join(HERE, 'CPU_LEDGER.md')
CPU_CAP_HOURS = 16.0


def load_config():
    with open(os.path.join(HERE, 'config.json')) as f:
        return json.load(f)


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
    """Append one line: | step | UTC date | CPU seconds | cumulative hours | note |"""
    prev = ledger_total_hours()
    now = datetime.datetime.utcnow().strftime('%Y-%m-%d %H:%M')
    with open(LEDGER, 'a') as f:
        f.write(f'| {step} | {now} | {cpu_s:.1f} | {prev + cpu_s/3600.0:.4f} | {note} |\n')


class Step:
    """with Step('S1.1'): ...  -> appends the CPU time of the block to CPU_LEDGER.md"""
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
