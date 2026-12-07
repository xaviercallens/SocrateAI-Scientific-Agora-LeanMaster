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
| 2 | S1.2 ⟨d⁽²⁾⟩ and normalisation (k_y) | **done, PASS**: in the orthonormal basis √(2/D)cos(ω_n r), self-dual, with (Δq_n)² = 1/(2sn), (Δp_n)² = ℏ²sn/2, the non-oscillating coefficient of n, integrated against ¼min(r,x)(1−x), equals (k_y/s)F_ϵ(r) exactly (difference 0, ratio 1, ϵ symbolic). Unnormalised cos gives ratio (1−ϵ)/4 (rejected). Basis retained: orthonormal. k_y > 0 (product of positive factors). Addition theorem Σ_m Z_lm² = (2l+1)/4π verified for l ≤ 2. D2 settled. | `stage2_s1_2_normalisation.py`, `results/stage2_s1_2.json` |
| 3 | S1.3 V¹ reduced form check, α_m(J), β_m(J) closed forms (R0), structure α₀ = β₀ = 0 | **done, PASS**: reduced form = direct form exactly for generic Q, P (residual 0 after the boundary term u·(ϵQ(0)/2 + ∫G), u = 0 at both ends exactly); Q(0) coefficient of V[τ_S] = 0 exactly; mode 0: α₀ integrand ≡ 0, β₀ integrand = (ϵu)′ → 0; closed forms (J, m symbolic; m = J by exact polynomial integral) built in the ring QQ(i)[r, ω, 1/ω, λ, 1/λ, ln ϵ]; tool cross-check vs 50-digit quadrature (rel. diff ≤ 1e-20) and direct vs reduced overlap at J = 10, 40, 160. Exact data on BIGDATA with sha256 in the json. | `stage3_s1_3_V1.py`, `wp6lib.py`, `wp6_model.py`, `results/stage3_s1_3.json` |
| 4 | S1.4 g = F_ϵ τ_S′ coefficients with Taylor remainder; P3 derivation | **done, PASS**: P3 re-derived (d_y = r + d⁽²⁾ from (4.17c) at first order in Ξ; Fubini step exact for test integrands; τ(d_y) = τ_S + τ_S′d⁽²⁾); F_ϵ closed form re-checked (F(0) = 0, F′ matches the definition); Taylor polynomials of F/(1−r)² and F/(1−r) at order N = 30 equal SymPy series exactly; remainder sup on [0, δ/2] ≤ 2.8e-43 and 2.7e-45 (< 1e-40); closed forms α[g], β[g] (r-degree 48) and the Q(0) coefficient c₀[g] = (ϵ/2)∫g/(1−r)² (nonzero, m-independent) built; quadrature cross-check rel. diff ≤ 1e-21 using 200 digits near resonance (at 60 digits the enclosures at |m − J| = 1 or m = 1 are valid but wide, rel. width up to 2e-4) | `stage4_s1_4_variation.py`, `results/stage4_s1_4.json` |
| 5 | controls before extraction: ⟨(M²)²⟩ > 0 (b_n ≠ 0, n ≥ 2), P5 𝔅(τ_S,τ_S) > 0, g ≡ 0 → 0, second τ term → 0, (L+1)⁴ | **done, ALL PASS**: b₀ = b₁ = 0 exactly, b₂ ∈ [2.0303e-14, 2.0303e-14] ≠ 0 (orthonormal basis); P5 at J = 10: 𝔅(τ_S,τ_S)(κ₀) ∈ [2.42747098063180689828e-61, …] > 0 on all of [κ₀/4, 4κ₀] (M = 21 979, each of SQ_tt, SP_tt tail < 1e-30 of itself); g ≡ 0 → all 𝔅_tg enclosures exactly [0, 0]; second τ term: zero integrand under P1 (tautological, catches only a bookkeeping bug); (L+1)⁴: B₂²·9/(B₀²·1) = 81 from explicit harmonic sums. P5 and the second-term control are near-tautological (they catch tooling sign bugs only). | `stage5_controls.py`, `results/stage5_controls.json` |
| 6 | S1.6 R0 by increasing K: 1/4 … 64 | **RUNNING** (detached, started 2026-12-06 ~09:35 UTC): `run_grid.sh` → R0 all K, then R1 and R2 on G_haut; rule of D7 (45 CPU-min per point; T-rule pursued, achieved ratio recorded) | `results/R0_grid.json` (one entry per finished K), log `/mnt/disks/disk-socrateai-local-1/leanmaster/wp6_v2/grid.log` |
| 7 | S1.7 assembly (sign of 𝔅 only; mapping to c conditional, D1) | todo | |
| 8 | R1, R2 (G_haut, same runner), R3 (κ range: in every grid point), R4 (factor 81, structural) | queued in `run_grid.sh` | `results/R1_grid.json`, `results/R2_grid.json` |
| 9 | R∞ (uncertified quadrature) | todo | |

## Results so far (Tier X: interval enclosures; mapping to c conditional on M¹ = 0, disputed by D1)

| set | K | J | 𝔅(τ_S, g)(κ₀), normalised up to the factor 1/s | sign on [κ₀/4, 4κ₀] (R3) | P5 | M | T-rule (D7) | CPU |
|---|---|---|---|---|---|---|---|---|
| R0 | 1/4 | 10 | [−9.25424298917671503871e-63, −9.25424298917671503871e-63] (enclosure width ≈ 7e-82) | − (𝔅_Q < 0 and 𝔅_P < 0 separately) | pass | 80 984 | not met: worst tail/|𝔅| = 6.0e-28 (at κ₀/4) | 45 min |

Read: 𝔅(τ_S, g) is certified negative at K = 1/4, tail included, on the whole κ range. *If* M¹ = 0 (D1), this means
c^{(C.27)}(10) > 0, which is the sign stated in (4.19c). This is one grid point, not a verdict.

## Next step

1. Check whether the grid runner is alive: `pgrep -af stage6_grid`; progress: `tail -f /mnt/disks/disk-socrateai-local-1/leanmaster/wp6_v2/grid.log`.
   - To stop it: `pkill -f run_grid.sh; pkill -f stage6_grid.py`. A point in progress is lost; finished points stay in
     `results/<set>_grid.json`.
   - To resume: `cd ~/LeanMaster-wt-wp6run/experiments/wp6_v2 && setsid nohup ./run_grid.sh >/dev/null 2>&1 </dev/null &`.
     Finished points are skipped.
2. Commit `results/*_grid.json` and `CPU_LEDGER.md` after each finished point or batch of points.
3. When R0–R2 are done, or the cap is reached, run stage 7: `stage7_assemble.py` builds `results/results.json` and the
   summary. Per D1 it reports the sign of 𝔅 only and attaches no SUCCÈS/ÉCHEC label.
4. Then run R∞ (`stage9_rinf.py`; uncertified mpmath quadrature, K ∈ {8, 16, 32}) within the remaining CPU budget.
5. R∞ still needs its own ⟨(M²)²⟩ control before its sums: b_n ≠ 0 for some n ≥ 2 with the C^∞ ζ. This has not
   been done. `stage9_rinf.py` has only been smoke-tested on one α[τ_S] coefficient and has never produced a 𝔅 value.
   R4 is structural only (factor 81, sign = R0 sign); it was not computed.
6. While the runner is alive:
   - Do not edit `run_grid.sh`; bash reads it as it runs.
   - Only append to `CPU_LEDGER.md`; the runner appends to it too.
   - The cap check runs only at the start of each point, so the ~2.5 h R∞ reserve has to be respected by hand.
   - Projected CPU when R0–R2 finish: about 13.2 h, if every point uses its full 45 min.
   - Runner PIDs at handback: run_grid.sh 1259478, python 1259501
1279367. Started ~09:35 UTC; expected end about 22:30 UTC
     on 2026-12-06.
7. Control gap: no pre-registered control independently tests the sign of g = F_ϵτ_S′.
   - The quadrature cross-check reuses the same formula.
   - g ≡ 0 only excludes spurious terms.
   - P5 and the second-term control are positivity or zero checks.
   The sign of 𝔅(τ_S, g) relative to the paper therefore rests on the P3 derivation (d_y = r + d⁽²⁾, F_ϵ > 0), which is
   Tier C.
8. Owner decisions pending: D1 (M¹ reading; cross term ⟨M V[τ_S]⟩⟨M V[g]⟩ for v3) and D7 (tail rule; Abel or
   kernel tail methods for v3).

## 2026-12-06 21:02 UTC: grid finished; stage 7 assembled (coordinator)

- The R0 (K = 1/4 … 64), R1 and R2 (K = 8 … 64) grids are complete. Following D8, no R∞ was run. Results are in `results/R*_grid.json`, and `stage7_assemble.py` (exit 0) wrote them to `results/results.json`.
- In every grid point of R0, R1 and R2, 𝔅(τ_S, g) is certified < 0 on [κ₀/4, 4κ₀], and P5 holds. 𝔅/J stabilises: the relative variation is 3.4 % from K = 8 to 16 (R0, R1) and 4.4 % (R2), and smaller beyond.
- The S1.6 tail rule (D7) is met at some points only; see `T-rule` in the stage-7 output.
- **Verdict: SUSPENDED (D1).** D1 has been confirmed independently. No SUCCÈS/ÉCHEC label is attached. The corrected question is taken up by `prereg-wp6-v3` (LeanMaster #19, frozen 2026-12-06), which reuses these 𝔅 enclosures as inputs, checked by control C1.
- Tier X (certified interval enclosures of a Tier C formula). Nothing here bears on quantum gravity.
