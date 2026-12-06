# WP6 v2 — CPU ledger (cap 16 CPU-hours, one core, nice -n 19)

Columns: step | UTC | CPU seconds (self + children, getrusage) | cumulative CPU hours | note

| step | UTC | cpu_s | cum_h | note |
|---|---|---|---|---|
| 1a S1.1 linear map re-run | 2026-12-06 08:36 | 2.2 | 0.0006 | wall 2s; ok |
| 1b planted sums | 2026-12-06 08:36 | 0.7 | 0.0008 | wall 1s; ok |
| 1a S1.1 linear map re-run | 2026-12-06 08:36 | 2.2 | 0.0014 | wall 2s; ok |
| 1b planted sums | 2026-12-06 08:36 | 0.6 | 0.0016 | wall 1s; ok |
| 2 S1.2 <d2> and normalisation | 2026-12-06 08:38 | 88.3 | 0.0261 | wall 88s; ok |
| 2 S1.2 <d2> and normalisation | 2026-12-06 08:40 | 92.5 | 0.0518 | wall 93s; ok |
| 3a S1.3 reduced form identity (generic Q,P) | 2026-12-06 08:43 | 0.3 | 0.0519 | wall 0s; ok |
| 3b S1.3 exact structure + closed forms R0 | 2026-12-06 08:43 | 0.7 | 0.0521 | wall 1s; ok |
| 3c S1.3 numeric cross-checks (tool, non-certified quadrature) | 2026-12-06 08:43 | 15.2 | 0.0563 | wall 15s; ok |
| 3a S1.3 reduced form identity (generic Q,P) | 2026-12-06 08:44 | 0.3 | 0.0564 | wall 0s; ok |
| 3b S1.3 exact structure + closed forms R0 | 2026-12-06 08:44 | 0.7 | 0.0566 | wall 1s; ok |
| 3c S1.3 numeric cross-checks (tool, non-certified quadrature) | 2026-12-06 08:44 | 42.9 | 0.0685 | wall 43s; ok |
| 4a S1.4 P3 derivation + F_eps + series checks | 2026-12-06 08:45 | 1.5 | 0.0689 | wall 2s; EXCEPTION TypeError |
| 4a S1.4 P3 derivation + F_eps + series checks | 2026-12-06 08:45 | 2.4 | 0.0696 | wall 2s; ok |
| 4b S1.4 g closed forms R0 + remainder bounds | 2026-12-06 08:46 | 11.7 | 0.0728 | wall 12s; ok |
| 4c S1.4 quadrature cross-check (tool, non-certified) | 2026-12-06 08:46 | 38.8 | 0.0836 | wall 39s; ok |
| 4a S1.4 P3 derivation + F_eps + series checks | 2026-12-06 08:46 | 2.4 | 0.0843 | wall 2s; ok |
| 4b S1.4 g closed forms R0 + remainder bounds | 2026-12-06 08:47 | 11.8 | 0.0876 | wall 12s; ok |
| 4c S1.4 quadrature cross-check (tool, non-certified) | 2026-12-06 08:47 | 22.8 | 0.0939 | wall 23s; ok |
| 4a S1.4 P3 derivation + F_eps + series checks | 2026-12-06 08:47 | 2.4 | 0.0946 | wall 2s; ok |
| 4b S1.4 g closed forms R0 + remainder bounds | 2026-12-06 08:47 | 11.9 | 0.0979 | wall 12s; ok |
| 4c S1.4 quadrature cross-check (tool, non-certified) | 2026-12-06 08:48 | 24.2 | 0.1046 | wall 24s; ok |
| 5i <(M2)^2> > 0: b_n | 2026-12-06 08:51 | 46.4 | 0.1175 | wall 46s; EXCEPTION ValueError |
| 5i <(M2)^2> > 0: b_n | 2026-12-06 08:52 | 46.8 | 0.1305 | wall 47s; ok |
| 5ii P5 B(tauS,tauS)>0 at J=10 | 2026-12-06 08:59 | 442.3 | 0.2533 | wall 442s; ok |
| 5iii negative control g == 0 | 2026-12-06 08:59 | 6.2 | 0.2551 | wall 6s; ok |
| 5iv negative control second tau term | 2026-12-06 08:59 | 0.2 | 0.2551 | wall 0s; ok |
| 5v (L+1)^4 factor | 2026-12-06 08:59 | 1.0 | 0.2554 | wall 1s; ok |
| tool tests t1, t2 (closed form vs quadrature, dps 30 vs 50) | 2026-12-06 08:40 | 15.0 | 0.2596 | tool test, wall-time upper estimate, nice 19 |
| tool test t3 (per-mode timing; partial B(tau_S,g) at J=10, 640, T=200; see D6) | 2026-12-06 09:01 | 130.0 | 0.2957 | tool test, wall-time upper estimate |
| tool test t4 (MultiEval vs Evaluator) | 2026-12-06 09:05 | 60.0 | 0.3123 | tool test, wall-time upper estimate |
| tool test t5 (tail bound vs T table, J=10, 640, 2560; no sums) | 2026-12-06 09:13 | 600.0 | 0.4790 | tool test, wall-time upper estimate |
| tool tests: R-inf smoke tests (tau_S coefficient only, no B(tau_S,g)) | 2026-12-06 09:54 | 40.0 | 0.4901 | tool test, wall-time upper estimate |
| 6 R0 K=1/4 J=10 dps=60 | 2026-12-06 10:33 | 2701.7 | 1.2406 |  wall 2702s; ok |
