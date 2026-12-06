# WP6 v3 — CPU ledger (cap 16 CPU-h, v3's own budget; protocol §3.7)

One core, `nice -n 19`, BLAS threads pinned to 1. S3.0 (≈ 14.5 CPU-min, done before the freeze) is not counted here.
Columns: step | UTC | CPU seconds | cumulative CPU hours | note.

| step | UTC | CPU s | cumulative h | note |
|---|---|---|---|---|
| tooltest (i) V_Q functional vs v2 alpha_m | 2026-12-06 22:02 | 59.5 | 0.0165 | V3-D9 tool test wall 60s; ok |
| tooltest (ii) kernel code on synthetic b_syn = zeta' | 2026-12-06 22:02 | 13.0 | 0.0201 | V3-D9 tool test wall 13s; EXCEPTION AttributeError |
| tooltest (i) V_Q functional vs v2 alpha_m | 2026-12-06 22:03 | 59.7 | 0.0367 | V3-D9 tool test wall 60s; ok |
| tooltest (ii) kernel code on synthetic b_syn = zeta' | 2026-12-06 22:04 | 19.8 | 0.0422 | V3-D9 tool test wall 20s; ok |
