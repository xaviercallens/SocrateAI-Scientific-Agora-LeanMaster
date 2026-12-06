# WP6 v3 — CPU ledger (cap 16 CPU-h, v3's own budget; protocol §3.7)

One core, `nice -n 19`, BLAS threads pinned to 1. S3.0 (≈ 14.5 CPU-min, done before the freeze) is not counted here.
Columns: step | UTC | CPU seconds | cumulative CPU hours | note.

| step | UTC | CPU s | cumulative h | note |
|---|---|---|---|---|
| tooltest (i) V_Q functional vs v2 alpha_m | 2026-12-06 22:02 | 59.5 | 0.0165 | V3-D9 tool test wall 60s; ok |
| tooltest (ii) kernel code on synthetic b_syn = zeta' | 2026-12-06 22:02 | 13.0 | 0.0201 | V3-D9 tool test wall 13s; EXCEPTION AttributeError |
| tooltest (i) V_Q functional vs v2 alpha_m | 2026-12-06 22:03 | 59.7 | 0.0367 | V3-D9 tool test wall 60s; ok |
| tooltest (ii) kernel code on synthetic b_syn = zeta' | 2026-12-06 22:04 | 19.8 | 0.0422 | V3-D9 tool test wall 20s; ok |
| 1 C5(i) M has no momentum coefficient (exact) | 2026-12-06 22:05 | 0.0 | 0.0422 |  wall 0s; ok |
| 1 C5(ii) Fock model, random coefficients, through the v3 assembly code | 2026-12-06 22:06 | 9.6 | 0.0449 |  wall 10s; ok |
| 1 C5(iii) int b = 0 and supports (exact) | 2026-12-06 22:10 | 283.8 | 0.1237 |  wall 284s; ok |
| 1 C7 planted identity sum cos(m th)/m = -ln|2 sin(th/2)| | 2026-12-06 22:11 | 36.1 | 0.1337 |  wall 36s; ok |
| 1 C8 angular factor (L+1)^4 for both families | 2026-12-06 22:12 | 40.7 | 0.1350 |  wall 41s; ok |
