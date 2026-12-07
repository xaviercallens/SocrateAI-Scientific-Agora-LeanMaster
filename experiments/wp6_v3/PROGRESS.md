# WP6 v3 — run checkpoint (resume from here)

Protocol: `docs/PREREG_WP6_V3_DRAFT_2026-12-06.md`, tag `prereg-wp6-v3` (merge commit 4bb5010), FROZEN 2026-12-06.
Branch `wp6/run-v3-2026-12-06`, worktree `~/LeanMaster-wt-wp6v3run` (from v2's run head a404fee, origin/main merged).
Push with `git -C ~/LeanMaster-wt-wp6v3run push -u origin wp6/run-v3-2026-12-06` (never force). No PR, no tag, no merge.
Run every script as
`OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 nice -n 19 ~/venv/bin/python -I experiments/wp6_v3/<script>.py`.
CPU: `CPU_LEDGER.md` (cap 16 h). Deviations and readings: `DEVIATIONS.md`.

## Stage list (order of protocol §5.1)

| # | stage | status | output |
|---|---|---|---|
| 0 | setup: config.json, ENV.txt, ledger, DEVIATIONS V3-D1…D10 | done | this commit |

## 2026-12-07: run complete
- Grid R0/R1/R2: K ≤ 64 done after V3-D14/V3-D15 (4d1d31d).
- R∞ tool check (ae1c8df), then R∞ K = 8, 16, 32.
- Assembly gives **SUCCÈS (instance)** with the mention V3-D14/V3-D15.
- CPU used: 3.54 h of 16 h. Summary: `RESULTS.md`.
