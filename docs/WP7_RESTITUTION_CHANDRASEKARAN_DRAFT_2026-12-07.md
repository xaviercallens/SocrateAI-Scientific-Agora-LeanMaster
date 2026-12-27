# DRAFT, not sent. For review by Xavier Callens, who will send it himself.

---

**Cover email (draft)**

> Subject: arXiv 2611.34924: what we checked, and a few questions
>
> Dear Professor Chandrasekaran,
>
> Our group (SocrateAI / LeanMaster) has checked a few narrow pieces of your paper "An algebraic quantization of gravity
> from the null cone". We used Lean 4 for the arithmetic, and interval arithmetic for one instance of Appendix C.4.
> We do not evaluate the physics. The attached note says what we checked, what we did not check, and where our reading may
> differ from yours. We would be glad to be corrected. The work was done by AI agents (Claude) under my direction, and it is
> all public. With best regards, Xavier Callens

---

# What the LeanMaster project checked in arXiv 2611.34924

**To:** Venkatesa Chandrasekaran · **From:** Xavier Callens (SocrateAI) · **Date:** draft of 2026-12-07

**Repository:** [github.com/xaviercallens/SocrateAI-Scientific-Agora-LeanMaster](https://github.com/xaviercallens/SocrateAI-Scientific-Agora-LeanMaster).
Paths below are at commit `7975824` (main, 2026-12-07). Your v1–v3 are pinned as text in `papers/foundations/2611_34924v{1,2,3}.txt`;
"l." means a line of those files.

**Tiers.** As: checked by the Lean kernel (axioms `propext`, `Classical.choice` and `Quot.sound` only, no `sorry`), with no
independent replay of the proofs. L: your text. C: our reasoning or symbolic algebra, not a proof. X: numerics.

## 1. The logarithmic coefficient: arithmetic only (WP1)

**Your text (L).**
- v1 (5.67c)–(5.69), l. 3301–3320. In v2 the same derivation is renumbered (5.72c)–(5.74), l. 3707–3724.
- v3 takes another route: (5.93)–(5.95), l. 4029–4046, and (5.100)–(5.104), l. 4143–4178. There
  c_D = 167/90 + 1 = 257/90, q = 257/302 and c_M = c_D − 1 + 1/2 = 106/45.

**What the Lean kernel checked (As).** Module `DualScaleP0`. Statements proposed in PR #10 (`8cb3555`), frozen by
X. Callens on 2026-12-05, merged with their Lean terms in PR #12 (`5207ce2`).
- [`DualScaleP0/Statements.lean`](https://github.com/xaviercallens/SocrateAI-Scientific-Agora-LeanMaster/blob/79758248fbd710272dd4f0d05906dcee1c99c0c1/DualScaleP0/Statements.lean)
  l. 19, `WP1Chain`, checked by the kernel as `wp1_chain` (`Proofs.lean` l. 8). Over ℚ:
  (257/302)/(2(1 − 257/302)) − 1/2 = 106/45.
- l. 23, `WP1QUnique`, checked as `wp1_q_unique` (l. 11). For rational q ≠ 1, q/(2(1 − q)) − 1/2 = 106/45 holds if and
  only if q = 257/302.
- Controls (`Controls.lean`):
  - `wp1_positive_v3_route` (l. 18): your v3 numbers give the same q and the same 106/45.
  - `wp1_negative` (l. 14): q = 1/2 does not give 106/45.

**Not shown.**
- The inputs: the heat-kernel coefficient, the measure factor, s∗ ∝ ℓ², and the v3 terms 167/90 and +1.
- That q = 257/302 follows from the physics.
- Agreement with Sen. That agreement is your statement (L); we have not pinned Sen's paper.

v1/v2 and v3 reach 257/90 through different intermediate terms. We did not check which route is intended (C).

## 2. Uniqueness of the state by density (WP4)

**Your text (L).**
- v2 §7.2, l. 4075–4088. At l. 4085–4086: "it would suffice to show that the prescribed overlaps fix ω on products of
  sources whose span is norm dense in A. Continuity would then fix it on the full algebra."
- v3 §7.1 (l. 4489 onward) now states the density at l. 4496–4497: "Products of the source unitaries and their adjoints
  span a norm dense subspace of A." From l. 4498 it asks a different question: do matching and gluing fix these matrix
  elements from |Ω_A⟩ alone?

**What the Lean kernel checked (As).**
- `WP4UniqueByDensity` (`Statements.lean` l. 28), checked as `wp4_unique_by_density` (`Proofs.lean` l. 21). On a complex
  normed space, two continuous linear functionals that agree on a set whose span is dense are equal. The Lean term is
  Mathlib's `ContinuousLinearMap.ext_on`.
- `wp4_negative` (`Controls.lean` l. 26) shows the conclusion fails without density.

**Not shown.**
- The density itself.
- Anything about positivity, normalization or purity of ω.
- The v3 question at l. 4498.

It only makes explicit that, in v2's formulation, density is the one missing hypothesis. (The same module also holds
statements unrelated to your paper, labelled D2 and FK.)

## 3. Appendix C.4: sign of the N² coefficient in (4.19c) (WP6)

**Your text (L, v3).** (4.19c) at l. 2075: a₂,N,L = −c_{b,τ,L}N² + o_L(N²), c > 0. Quadratic source l. 5941–5948;
(C.27) l. 5954–5967; "Only (C.27) contributes…" l. 5977; sign argument l. 5978–5985. In v2: l. 2076, 5432–5433, 5453,
5469 and 5470–5477. v1 does not contain this argument.

**What we computed.** Protocol frozen before the run: tag `prereg-wp6-v3` (`4bb5010`, PR #19),
[`docs/PREREG_WP6_V3_DRAFT_2026-12-06.md`](https://github.com/xaviercallens/SocrateAI-Scientific-Agora-LeanMaster/blob/79758248fbd710272dd4f0d05906dcee1c99c0c1/docs/PREREG_WP6_V3_DRAFT_2026-12-06.md).
It extracts c^{(C.27)}, the N² coefficient of the (C.27) contraction alone, on fixed instances:
- R0: polynomial ψ (C⁷, not C^∞), ε = 1/4, δ = D/5;
- R1: ε = 1/8;
- R2: δ = D/8, with an asymmetric ψ;
- R∞: a C^∞ bump, by uncertified quadrature with an estimated error.

The verdict uses J = 40K or 64K with K ∈ {16, 32, 64}. The corner enters only through κ = c_yℏs, which we scan over
[κ₀/4, 4κ₀] as a stand-in.

**Our reading of the one-loop sum (C). We would be glad to have it corrected.**
- **The source.** Your l. 5944 writes the source with both terms, (M¹V² − M²V¹), where M^α = ∫bQ^α dr. M¹ is a nonzero
  operator even though b lies in the second polarization.
- **An error of ours.** An earlier version of our protocol set M¹ = 0. That error was in our protocol, not in your text.
  See D1 in [`experiments/wp6_v2/DEVIATIONS.md`](https://github.com/xaviercallens/SocrateAI-Scientific-Agora-LeanMaster/blob/79758248fbd710272dd4f0d05906dcee1c99c0c1/experiments/wp6_v2/DEVIATIONS.md)
  and `experiments/wp6_v2/d1_independent_check/README.md`. Because of it, the v2 run (PR #20, `69120b2`) is labelled
  SUSPENDED.
- **The cross term.** With equal widths for n > 0 (l. 2064–2066), the one-loop sum is 2(⟨MM⟩⟨VV⟩ − |⟨MV⟩|²). Its
  variation under τ_S ↦ τ_S + k_yF_ετ_S′ therefore contains −Re⟨MV⟩Re⟨MδV⟩ − Im⟨MV⟩Im⟨MδV⟩ next to ⟨MM⟩Re⟨VδV⟩.
- **Your sign argument.** As we read l. 5978–5985, it treats the ⟨MM⟩Re⟨VδV⟩ part. We found no statement on the ⟨MV⟩ part in
  l. 5930–5990. This may well be intentional, for example if you consider that part subleading in λ.
- **A second derivation.** A separate AI agent (same model family) read only your v3 text and reached the same formula
  (`docs/wp6_v3_s30_blind/`).

**Result (X: interval enclosures of a Tier C formula).** PR #21 (`7975824`),
[`experiments/wp6_v3/RESULTS.md`](https://github.com/xaviercallens/SocrateAI-Scientific-Agora-LeanMaster/blob/79758248fbd710272dd4f0d05906dcee1c99c0c1/experiments/wp6_v3/RESULTS.md),
verdict "SUCCÈS (instance)".
- **Sign.** c^{(C.27)} > 0 at all 27 verdict points (R0, R1, R2, three K, three κ). That is the sign your (4.19c) states.
  R∞ gives the same sign at K = 8, 16 and 32, with an estimated relative error ≤ 1.3·10⁻¹⁰.
- **Cross term.** It never changes the sign. Its ratio ρ to the main term is:
  - ≤ 9.3·10⁻¹⁹ at κ₀;
  - ≤ 1.5·10⁻¹⁷ over the κ range;
  - ≤ 2.4·10⁻¹⁶ in R∞.
- **Decay.** From K ≈ 8 upward, ρ falls by about 8 each time J doubles. That is consistent with λ⁻³, the rate we expected
  (C) without using it for the verdict. It is an observed rate, not an asymptotic result.
- **Agreements with your text (C).** k_y > 0; the Q^α(0) coefficient for τ_S vanishes (l. 5946–5947), exactly on our
  instance; the orientation of the variation agrees.

**Limits.**
- The result covers these frozen instances only.
- The premise at l. 5977 is untested, so we say nothing about c_{b,τ,L} itself.
- The radial profile 2(−M², M¹)/v² and the zero near the other end (l. 5941–5944) are taken from your text. We checked
  only the index pattern.
- The step at l. 5965–5967 is taken from your text as well.
- The formula is not proved in Lean.
- The sign of the main term on the verdict points was already known from the v2 run before v3 was frozen. What v3 adds is
  mainly the size of the cross term and the R∞ set.
- Two tooling controls failed during the run, then were fixed and disclosed (V3-D14, V3-D15 in
  `experiments/wp6_v3/DEVIATIONS.md`). Neither fix changed a choice, a grid point or a threshold.

## 4. What we did not check

- The rest of the paper. That includes the derivation of the inputs to (5.68)/(5.95), the clock, the spectrum, spatial
  topology and finite dimensionality.
- The planned packages WP2 (scalar focusing) and WP5 (finite-dimensional entanglement product). They were not done.

## 5. Questions

1. **Cross term.** Once M¹ ≠ 0, the one-loop sum contains −|⟨MV⟩|². Is its variation meant to be covered by l. 5978–5985,
   for instance as subleading in λ? Or have we misread the structure of the source?
2. **Threshold.** The sign holds "for sufficiently large fixed J" (l. 5985). Do you have an explicit threshold for J, or an
   explicit one-loop sum, that a finite computation could test?
3. **Density in v3 §7.1.** Which argument supports l. 4496–4497? Does it settle the open question of v2 §7.2?
4. **Transported profile.** Is there a derivation of 2(−M², M¹)/v² near S, and of its vanishing near the other end
   (l. 5941–5944), that we could follow?

---

Generated-by: Claude (Opus 5.5), 2026-12-07 | Verified-by: re-read every cited line of the pinned texts
`papers/foundations/2611_34924v{1,2,3}.txt` at origin/main 7975824 (searched v3 l. 5930–5990 and v2 l. 5420–5480 for any
treatment of ⟨MV⟩: none found); recomputed the rational arithmetic of §1 with Python `fractions`; read `DualScaleP0/*.lean`
and the gate record of PR #12 (Lean not rebuilt for this memo; no independent replay exists); took every sign and ρ of §3
from `experiments/wp6_v3/results/results.json` and checked them against `RESULTS.md` | Reviewed-by: Xavier (en attente)
