# WP6 v2 — CPU ledger (cap 16 CPU-hours, one core, nice -n 19)

Columns: step | UTC | CPU seconds (self + children, getrusage) | cumulative CPU hours | note

| step | UTC | cpu_s | cum_h | note |
|---|---|---|---|---|
| 1a S1.1 linear map re-run | 2026-12-06 08:36 | 2.2 | 0.0006 |  wall 2s; ok |
| 1b planted sums | 2026-12-06 08:36 | 0.7 | 0.0008 |  wall 1s; ok |
| 1a S1.1 linear map re-run | 2026-12-06 08:36 | 2.2 | 0.0014 |  wall 2s; ok |
| 1b planted sums | 2026-12-06 08:36 | 0.6 | 0.0016 |  wall 1s; ok |
| 2 S1.2 <d2> and normalisation | 2026-12-06 08:38 | 88.3 | 0.0261 |  wall 88s; ok |
| 2 S1.2 <d2> and normalisation | 2026-12-06 08:40 | 92.5 | 0.0518 |  wall 93s; ok |
| 3a S1.3 reduced form identity (generic Q,P) | 2026-12-06 08:43 | 0.3 | 0.0519 |  wall 0s; ok |
| 3b S1.3 exact structure + closed forms R0 | 2026-12-06 08:43 | 0.7 | 0.0521 |  wall 1s; ok |
| 3c S1.3 numeric cross-checks (tool, non-certified quadrature) | 2026-12-06 08:43 | 15.2 | 0.0563 |  wall 15s; ok |
| 3a S1.3 reduced form identity (generic Q,P) | 2026-12-06 08:44 | 0.3 | 0.0564 |  wall 0s; ok |
| 3b S1.3 exact structure + closed forms R0 | 2026-12-06 08:44 | 0.7 | 0.0566 |  wall 1s; ok |
| 3c S1.3 numeric cross-checks (tool, non-certified quadrature) | 2026-12-06 08:44 | 42.9 | 0.0685 |  wall 43s; ok |
