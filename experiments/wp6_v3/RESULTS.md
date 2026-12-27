# WP6 v3: results (run of 2026-12-07)

Protocol: `docs/PREREG_WP6_V3_DRAFT_2026-12-06.md`, tag `prereg-wp6-v3` (4bb5010). Verdict set: G_haut′ = {16, 32, 64}.
Machine-readable output: `results/results.json`, written by `stage6_assemble.py` from the stored results. CPU used:
3.54 h of the 16 h cap (`CPU_LEDGER.md`).

## Verdict: SUCCÈS (instance)

The verdict carries this mention: **deux contrôles d'outillage en échec puis corrigés (V3-D14, V3-D15)**, by decision of
Xavier on 2026-12-07 ("fix + disclose, continue v3"). Both are described below. Neither change touches a choice, a grid
point, a threshold or rule R7.

1. **R0, R1, R2.** 𝔇 is certified < 0 on all of [κ₀/4, 4κ₀] at every K ∈ {16, 32, 64}. That is 27 points out of 27, so
   c^{(C.27)} > 0 there.
   - The interval enclosures are rigorous; the relative width is μ ≈ 2.76·10⁻⁸ and comes from the enclosure of 𝔪.
   - The sign is the same in R0, R1 and R2 and at both κ bounds, so there is no dependence on the choices (motif (c)).
2. **R∞**, with the C^∞ bump and estimated error (V3-D11), at K = 8, 16 and 32:
   - 𝔇 < 0 at κ₀/4, κ₀ and 4κ₀ at all three K;
   - the estimated error is E/|𝔇| ≤ 1.3·10⁻¹⁰, so every sign counts;
   - R∞'s own C9-type check passes (b̂₂ ≠ 0, 𝔪 > 0).
3. **Controls.** All the pass controls passed after the two fixes: C1, C3, C4, C6 and C7 at R0 K = 1/4 and K = 8; C2 at
   every point; C5(i–iii), C7 planted, C8 and C9 at stages 1–2; S3.1.

| set | K | 𝔇(κ₀) (lower end) | ρ = (𝔠_Q𝔠_Q + κ²𝔠_P𝔠_P)/(𝔪𝔅) at κ₀ |
|---|---|---|---|
| R0 | 16 / 32 / 64 | −1.151e-85 / −2.283e-85 / −4.557e-85 | 9.3e-19 / 1.2e-19 / 1.5e-20 |
| R1 | 16 / 32 / 64 | −2.434e-81 / −4.828e-81 / −9.636e-81 | 1.1e-20 / 1.4e-21 / 1.7e-22 |
| R2 | 16 / 32 / 64 | −5.527e-110 / −1.093e-109 / −2.181e-109 | 1.8e-19 / 2.3e-20 / 2.9e-21 |
| R∞ | 8 / 16 / 32 | −4.756e10 / −9.392e10 / −1.873e11 (estimated) | 1.5e-17 / 1.9e-18 / 2.4e-19 |

**What was blind and what was not.**
- 𝔇 is affine in κ²: 𝔇 = 𝔪(B_Q + κ²B_P) − 𝔠_Q𝔠_Q − κ²𝔠_P𝔠_P. A certified sign at both endpoints κ₀/4 and 4κ₀ therefore
  holds on the whole interval.
- On G_haut′, the sign of 𝔅(τ_S, g) was known from v2 before the freeze (protocol §1, "vu avant le protocole"), and 𝔪 > 0
  is structural.
- The G_haut′ points use v2's sealed 𝔅 (a404fee), except R0 K = 16, where v3 recomputed it (D6). At every point v3's own
  𝔅 enclosure intersects v2's.
- |ρ| ≤ 9.3·10⁻¹⁹ at κ₀ on G_haut′ (≤ 1.5·10⁻¹⁷ over [κ₀/4, 4κ₀], maximum at R0 K = 16, κ₀/4; ≤ 2.4·10⁻¹⁶ in R∞, K = 8, κ₀/4).
  So the R0–R2 half of the SUCCÈS is largely set by v2's 𝔅 < 0. *(Precision added 2026-12-07: an earlier wording gave
  "|ρ| ≤ 10⁻¹⁸" without saying that it holds at κ₀ only.)*
- What v3 adds as fresh evidence:
  - the cross term ⟨MV⟩ is negligible and does not invert the sign;
  - R∞, never run before.

Descriptive outputs, which do not decide anything:
- 𝔇/J is stable in R0 (relative changes of 0.8 % and 0.2 %).
- The cross term ⟨MV⟩ does not change the sign: 𝔇 ≈ 𝔪𝔅(τ_S, g). From K ≈ 8 upward, |ρ| falls by about a factor of 8 each time K doubles (at R0 K = 1 → 2 the factor is about 1.07), which matches the
  frozen Tier C expectation O(λ⁻³) (protocol §S3.6, "ne compte pas").
- No 𝔠_P enclosure excludes 0. The writer's Tier C prediction 𝔠_P = 0 is therefore not refuted.
- There is no "inversion par le terme croisé".
- The K ≤ 8 points are reported as "vu avant le protocole (v2)" and enter no condition.

## Tooling deviations recorded during the run (before each fix, in `DEVIATIONS.md`)

- **V3-D14.** C1 failed at R0 K = 1/4.
  - Cause: the reader of v2's stored decimals parsed them at 53 bits (mpmath's default `mp` context), not exactly. The
    v3 computation itself agreed with v2.
  - Fix: exact `Fraction(Decimal(str))` parsing.
  - Failed record kept as `1/4_attempt1_V3-D14_reader_bug`.
- **V3-D15.** C4 failed at R0 K = 8.
  - Cause: mpmath's interval product is not bit-for-bit symmetric under negation when an operand carries more bits
    (200-digit coefficients near m ≤ 8 and |m − J| ≤ 8) than the working precision. 𝔇(−g) and −𝔇(g) agreed to about
    60 digits.
  - Fix: round the coefficients outward to working precision before any product. This is rigorous and costs at most
    1 ulp.
  - R0 K ≤ 8 was recomputed; the old records are kept as `…_attempt2_V3-D15_c4`.
- **Assembly.** `stage6_assemble.py` excludes the superseded attempt keys and reads μ as the upper end of its interval
  (commit 7752449).

## What this result does not show

- The tier is **X**: interval enclosures of a Tier C formula. R∞ is X with an estimated error, not certified. The formula
  for 𝔇 is a corrected reading of (4.19c)/(C.27) (D1), re-derived blind before the freeze (S3.0: ACCORD), and not proved
  in Lean.
- "SUCCÈS (instance)" concerns the frozen instances R0–R2 and the R∞ bump at the listed grid points. It is not a
  statement for all profiles, all ε or all K.
- Premise **P4** (l. 5977, "only (C.27) contributes to the quadratic power") is untested.
- The profile and the far zero of **P1** stay Tier L.
- So the sign c^{(C.27)} > 0 found here is the sign of the (C.27) coefficient, not of c_{b,τ,L}.
- No physical identification is made or implied.

---
Generated-by: Claude (Opus 5.5), 2026-12-07 | Verified-by: `stage6_assemble.py` from stored results, numbers
cross-checked by the coordinator against `results/*.json`; producer = verifier for the run code (no third-party
re-execution) | Reviewed-by: Xavier (en attente)
