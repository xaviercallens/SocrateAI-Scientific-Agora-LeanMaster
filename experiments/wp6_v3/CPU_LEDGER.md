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
| 2 S3.1 R0 closed form b_n (n symbolic) + checks | 2026-12-06 22:15 | 180.7 | 0.1852 |  wall 181s; ok |
| 2 S3.1 R0 machinery vs closed form, C_b | 2026-12-06 22:15 | 0.1 | 0.1852 |  wall 0s; ok |
| 2 C9 + S3.2 R0 m_ = sum_(n>=2) bh_n^2/(2n), T=20000 | 2026-12-06 22:15 | 29.5 | 0.1934 |  wall 29s; ok |
| 2 S3.1 R1 closed form b_n (n symbolic) + checks | 2026-12-06 22:19 | 215.1 | 0.2532 |  wall 215s; ok |
| 2 S3.1 R1 machinery vs closed form, C_b | 2026-12-06 22:19 | 0.1 | 0.2532 |  wall 0s; ok |
| 2 C9 + S3.2 R1 m_ = sum_(n>=2) bh_n^2/(2n), T=20000 | 2026-12-06 22:19 | 29.7 | 0.2615 |  wall 30s; ok |
| 2 S3.1 R2 = R0 zeta/D identity check | 2026-12-06 22:19 | 0.0 | 0.2615 |  wall 0s; ok |
| 3 R0 closed forms | 2026-12-07 05:38 | 12.7 | 0.2650 |  wall 13s; ok |
| 3 R0 K=1/4 J=10 dps=60 | 2026-12-07 05:40 | 73.4 | 0.2854 |  wall 73s; ok |
| 3 R0 K=1/4 controls C1 C3 C4 C6 C7 | 2026-12-07 05:40 | 38.9 | 0.2962 |  wall 39s; ok |
| 3 R0 closed forms | 2026-12-07 08:14 | 12.4 | 0.2996 |  wall 12s; ok |
| 3 R0 K=1/4 J=10 dps=60 | 2026-12-07 08:16 | 74.3 | 0.3203 |  wall 74s; ok |
| 3 R0 K=1/4 controls C1 C3 C4 C6 C7 | 2026-12-07 08:16 | 39.5 | 0.3312 |  wall 40s; ok |
| 3 R0 K=1/2 J=20 dps=60 | 2026-12-07 08:17 | 70.9 | 0.3509 |  wall 71s; ok |
| 3 R0 K=1 J=40 dps=60 | 2026-12-07 08:19 | 70.3 | 0.3705 |  wall 70s; ok |
| 3 R0 K=2 J=80 dps=60 | 2026-12-07 08:20 | 74.0 | 0.3910 |  wall 74s; ok |
| 3 R0 K=4 J=160 dps=60 | 2026-12-07 08:21 | 75.1 | 0.4119 |  wall 75s; ok |
| 3 R0 K=8 J=320 dps=60 | 2026-12-07 08:22 | 81.4 | 0.4345 |  wall 81s; ok |
| 3 R0 K=8 controls C1 C3 C4 C6 C7 | 2026-12-07 08:23 | 29.7 | 0.4428 |  wall 30s; ok |
| 3 R0 closed forms | 2026-12-07 11:32 | 12.4 | 0.4462 |  wall 12s; ok |
| 3 R0 K=1/4 J=10 dps=60 | 2026-12-07 11:34 | 74.5 | 0.4669 |  wall 74s; ok |
| 3 R0 K=1/4 controls C1 C3 C4 C6 C7 | 2026-12-07 11:34 | 39.0 | 0.4777 |  wall 39s; ok |
| 3 R0 K=1/2 J=20 dps=60 | 2026-12-07 11:36 | 70.6 | 0.4973 |  wall 71s; ok |
| 3 R0 K=1 J=40 dps=60 | 2026-12-07 11:37 | 70.9 | 0.5170 |  wall 71s; ok |
| 3 R0 K=2 J=80 dps=60 | 2026-12-07 11:38 | 72.5 | 0.5372 |  wall 73s; ok |
| 3 R0 K=4 J=160 dps=60 | 2026-12-07 11:39 | 75.1 | 0.5580 |  wall 75s; ok |
| 3 R0 K=8 J=320 dps=60 | 2026-12-07 11:41 | 81.8 | 0.5807 |  wall 82s; ok |
| 3 R0 K=8 controls C1 C3 C4 C6 C7 | 2026-12-07 11:41 | 29.8 | 0.5890 |  wall 30s; ok |
| 3 R0 K=16 J=640 dps=60 | 2026-12-07 11:43 | 92.2 | 0.6146 |  wall 92s; ok |
| 3 R0 K=32 J=1280 dps=60 | 2026-12-07 11:44 | 113.2 | 0.6461 |  wall 113s; ok |
| 3 R0 K=64 J=2560 dps=60 | 2026-12-07 11:47 | 157.2 | 0.6897 |  wall 157s; ok |
| 3 R1 closed forms | 2026-12-07 11:47 | 12.4 | 0.6932 |  wall 12s; ok |
| 3 R1 K=8 J=320 dps=60 | 2026-12-07 11:49 | 83.2 | 0.7163 |  wall 83s; ok |
| 3 R1 K=16 J=640 dps=60 | 2026-12-07 11:50 | 89.9 | 0.7413 |  wall 90s; ok |
| 3 R1 K=32 J=1280 dps=60 | 2026-12-07 11:52 | 113.2 | 0.7727 |  wall 113s; ok |
| 3 R1 K=64 J=2560 dps=60 | 2026-12-07 11:55 | 152.4 | 0.8151 |  wall 152s; ok |
| 3 R2 closed forms | 2026-12-07 11:55 | 15.0 | 0.8192 |  wall 15s; ok |
| 3 R2 K=8 J=512 dps=60 | 2026-12-07 11:56 | 93.4 | 0.8452 |  wall 93s; ok |
| 3 R2 K=16 J=1024 dps=60 | 2026-12-07 11:58 | 107.6 | 0.8751 |  wall 108s; ok |
| 3 R2 K=32 J=2048 dps=60 | 2026-12-07 12:01 | 146.1 | 0.9156 |  wall 146s; ok |
| 3 R2 K=64 J=4096 dps=60 | 2026-12-07 12:04 | 218.5 | 0.9763 |  wall 219s; ok |
| 5 Rinf engine validation on R0 polynomial instance K=1/4 (descriptive tool check) | 2026-12-07 12:25 | 1120.0 | 1.2874 |  wall 1120s; ok |
| 5 Rinf K=8 J=320 | 2026-12-07 13:37 | 1784.5 | 1.7831 |  wall 1785s; ok |
| 5 Rinf K=16 J=640 | 2026-12-07 14:17 | 2426.3 | 2.4571 |  wall 2427s; ok |
| 5 Rinf K=32 J=1280 | 2026-12-07 15:22 | 3898.8 | 3.5401 |  wall 3899s; ok |
