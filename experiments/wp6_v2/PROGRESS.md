# WP6 v2 — run checkpoint (resume from here)

Protocol: `docs/PREREG_WP6_V2_SYMBOLIC_DRAFT_2026-12-06.md`, tag `prereg-wp6-v2` (ce25793), frozen 2026-12-06.
Branch `wp6/run-v2-2026-12-06`, worktree `~/LeanMaster-wt-wp6run`. Not pushed, no tag, no PR.
Run every script with `nice -n 19 ~/venv/bin/python -I experiments/wp6_v2/<script>.py` (one core). CPU: `CPU_LEDGER.md`.
Open protocol issues: `DEVIATIONS.md` (D1 blocks the S1.7 mapping to c and any SUCCÈS/ÉCHEC label).

## Stage list (order of protocol §5.1)

| # | stage | status | output |
|---|---|---|---|
| 0 | setup: config.json, ENV.txt, ledger, DEVIATIONS (D1–D4) | done | this commit |
| 1a | S1.1 linear map re-run (tool control) | **done, PASS**: PDE, hypotenuse value and momentum residuals 0; axis formula residual 0 on the modes ω_n (the formula's Q(0) is Q(a) = Q(0) by symmetry) | `stage1_tool_controls.py`, `results/stage1_tool_controls.json` |
| 1b | planted sums Σ1/m⁴, Σcos(mθ)/m² through the tail machinery (positive control) | **done, PASS**: enclosures (M = 2000, `wp6lib.tail_sum_bound`) contain π⁴/90 and the Bernoulli values at θ = 1, 2/3, 5, and exclude shifted values | same |
| 2 | S1.2 ⟨d⁽²⁾⟩ and normalisation (k_y) | todo | |
| 3 | S1.3 V¹ reduced form check, α_m(J), β_m(J) closed forms (R0), structure α₀ = β₀ = 0 | todo | |
| 4 | S1.4 g = F_ϵ τ_S′ coefficients with Taylor remainder; P3 derivation | todo | |
| 5 | controls before extraction: ⟨(M²)²⟩ > 0 (b_n ≠ 0, n ≥ 2), P5 𝔅(τ_S,τ_S) > 0, g ≡ 0 → 0, second τ term → 0, (L+1)⁴ | todo | |
| 6 | S1.6 R0 by increasing K: 1/4 … 64 | todo | |
| 7 | S1.7 assembly (sign of 𝔅 only; mapping to c conditional, D1) | todo | |
| 8 | R1, R2, R3, R4 | todo | |
| 9 | R∞ (uncertified quadrature) | todo | |

## Next step

Stage 2 (S1.2).
