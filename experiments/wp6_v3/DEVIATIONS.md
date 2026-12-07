# WP6 v3 — deviations, readings and execution details (run of `prereg-wp6-v3`, 4bb5010)

Rule (protocol §5.5): an issue found during the run is written here **before** the step it touches is evaluated. Nothing
here changes a choice, the grid, a threshold, R7 or a verdict definition; anything that would needs `prereg-wp6-v4`.

Entries V3-D1 … V3-D10 were written on 2026-12-06 at about 22:00 UTC, **before any evaluation** of 𝔪, 𝔠_Q, 𝔠_P, 𝔇 or the
corrected 𝒮 on the frozen instance, and before any v3 script had run.

## V3-D1 — Record of the v2 outputs reused (§3.6). Execution detail.

- v2 run branch `wp6/run-v2-2026-12-06`, head `a404fee` (runner finished 21:02 UTC, "GRID DONE").
- sha256 at reuse time:
  - `experiments/wp6_v2/results/R0_grid.json`: `c20335c8681b87aded8419b33c05245a6d35b745ecb9614a5b6aaa4bc55fd6f9`
  - `experiments/wp6_v2/results/R1_grid.json`: `3d7ad39457dd3d6987fe57980794d399f3704eefd6f90cb1642d93758c79c291`
  - `experiments/wp6_v2/results/R2_grid.json`: `0b9ac612889a4319e769e3943ae871ca32ac2b324052f62c532ca800f3df782e`
- The R0 hash differs from the freeze-note hash (`d408eb…`, 15:06 UTC). That is expected: the v2 runner kept writing
  R0 (K = 32, 64) after the freeze, and R1/R2 did not exist yet. The reused file is the final one at `a404fee`.
- What this run's coordinator-agent saw of v2 before starting: the K = 1/4 entry's keys and values (to learn the file
  format; this point is "vu avant le protocole" anyway), v2's PROGRESS.md (which states that 𝔅(τ_S, g) is certified < 0
  at every R0–R2 point and quotes the 𝔅/J stabilisation percentages), and the CPU ledger. The protocol (§7.1) already
  says the main term 𝔪𝔅 is not blind on G_haut′ at v3 time.

## V3-D2 — v2 points touched by v2's D6 are not reused (conservative reading of §3.6). Reading, fixed before evaluation.

§3.6: "un point v2 que D6 ou un incident a touché n'est pas réutilisé". v2's D6 was a timing test that computed partial
sums of 𝔅(τ_S, g) at J = 10 and J = 640 (R0 instance) before the grid. The stored grid enclosures were computed later
from scratch, so a literal reading could reuse them; the conservative reading is used:
- **R0 K = 1/4 (J = 10) and R0 K = 16 (J = 640)**: 𝔅_Q, 𝔅_P for (τ_S, g) and (τ_S, τ_S) are **recomputed by v3** with
  the v2 machinery under R7 (same mode loop as the cross sums), and the v3 enclosures are the inputs of 𝔇 there.
- R1 K = 16 also has J = 640 but a different instance (ϵ = 1/8); D6 did not touch it; it is reused.
- C1 at K = 1/4 still compares the v3 recomputation with the stored v2 enclosure (a comparison, not a reuse).

## V3-D3 — Rigorous re-reading of the stored v2 decimals. Execution detail.

v2 stored each endpoint as a printed decimal (`nstr` of a degenerate interval, round-to-nearest, about 66 digits of a
60-digit computation). v3 reads the lower endpoint pushed down and the upper endpoint pushed up by a relative 10⁻⁶⁰
(more than half an ulp at 60 digits and more than the printing error). Effect on μ: ≤ 10⁻⁵⁹, negligible against R7.4.

## V3-D4 — b̂_n computed through an exact integration by parts. Execution detail (verified, not assumed).

b = ∂_r(∂_r² + ω₁²)ζ and ζ vanishes to order 6 at both ends of its support, so
∫ b cos(ω_n r) dr = ω_n(ω₁² − ω_n²) ∫ ζ sin(ω_n r) dr exactly, i.e. b̂_n = √(2/D)(π/D)³ n(1 − n²) Z_n,
Z_n = ∫_{D/2}^{3D/4} ζ sin(ω_n r) dr (closed form in v2's exact machinery, `wp6lib.ClosedForm`; ζ has rational
coefficients, while b carries π²). Stage 2 checks, exactly in SymPy: (i) the identity for symbolic n; (ii) the
closed form at n = 0…3 against v2 stage 5's exact b̂₀…b̂₃ (and new exact b̂₀…b̂₃ for R1, whose D differs);
(iii) interval values of the machinery against the SymPy closed form at several n. b̂₀ = b̂₁ = 0 are used as exact zeros
(n(1 − n²) = 0), justified by (i)–(ii). C_b (|b̂_n| ≤ C_b n⁻⁴) is read from the closed form's endpoint data
(`Evaluator.tail_terms` with J = 0, times √(2/D)(π/D)³, using n|1 − n²| ≤ n³).

## V3-D5 — Readings of the precision ladder and of R7.4 placement. Readings, fixed before evaluation.

1. The single rise to 120 digits (R7.5, §2) is triggered only when an enclosure of **𝔇** (or of s²𝒮/2 for C2) contains 0
   after the allocation. An enclosure of 𝔠_P containing 0 is the expected Tier C outcome (§1.4.1) and triggers nothing.
2. R7.4 (μ ≤ 10⁻⁶ at κ₀/4, κ₀ and 4κ₀) is pursued at the points of G_haut′ = {16, 32, 64} of R0, R1 and R2. At the other
   points T grows only until R7.3 holds. μ is reported everywhere.
3. 𝔪 does not depend on J: it is computed once per set with a mode sum to T_𝔪 and the tail bound C_b²/(2·7·T_𝔪⁷) of S3.2,
   which is a valid (looser) form of Σ_{n>T} C_b²/(2n⁹).
4. In the cross sums, |b̂_m| ≤ C_b m⁻⁴ ≤ C_b (m − J)⁻⁴ for m > J is combined with v2's tail terms of α, β
   (`wp6lib.mul_terms`, `tail_sum_bound`), exactly as v2 combines α with α.
5. While running the mode loop for the cross sums, v3 also accumulates 𝔅_Q, 𝔅_P (cost negligible). Outside the two D6
   points (V3-D2) and C1 they are **descriptive only**: the reported intersection with v2 at every point is a cross-check,
   and 𝔇 uses the v2 enclosure as §3.6 prescribes.

## V3-D6 — Reading of "reste ≤ 10⁻⁴⁰" in the position-space method (§3.3), and the convergence ratios used. Reading.

The bound applies to the Taylor remainder of ln(2 sin z) itself (an O(1) function) on the expansion domain, with a Cauchy
estimate (radius R = 0.9 × distance to the nearest singularity; |Im ln(2 sin z)| < π/2 because Re sin z > 0 for
0 < Re z < π). The kernel variable for 𝔠_Q is r ∓ x with r ∈ supp b and x ∈ [0, δ/2]; its half-width/distance ratios are
therefore larger than the single-support values quoted in §3.3/§7.3 (1/3 for K₀ on supp τ_S, 0.2 for supp b). The ratios
actually used are computed and stored by the run (expected ≈ 0.30 for r − x and ≈ 0.26 for r + x in R0, then
q = ratio/0.9). The degree N is chosen so that both the value and derivative remainders are ≤ 10⁻⁴⁰.

## V3-D7 — Readings of controls C1, C3, C6 and C7. Readings, fixed before evaluation.

- **C1** "doit rendre exactement 𝔇 = 𝔪 · 𝔅": the assembly with 𝔠_Q ≡ 𝔠_P ≡ 0 is compared **bit for bit** with the
  interval product 𝔪 · 𝔅(τ_S, g; κ) at the three κ. The second half of C1 (v3's recomputed 𝔅_Q, 𝔅_P for (τ_S, g) and
  (τ_S, τ_S) intersect v2's stored enclosures) is checked at R0 K = 1/4 and K = 8, for each of the four sums and for
  𝔅 at the three κ.
- **C3** "même encadrement que C2": **bit-identical** (same code path, same inputs, g's coefficients replaced by τ_S's).
- **C4**: g → −g is run at the coefficient level (every α_m[g], β_m[g] and c₀[g] negated before accumulation) and must
  give exactly −𝔇; g ≡ 0 must give exactly 𝔇 = 0 (and 𝔠_Q[g] = 𝔠_P[g] = 0).
- **C6**: the n = 0 terms are included explicitly in a separate assembly: b̂₀ = 0 (exact), α₀[τ_S] = 0 and β₀[τ_S] = 0
  (exact, v2 stage 3: integrand ≡ 0 and total derivative of ϵu), and interval enclosures of α₀[g], β₀[g] from closed forms.
  With per-polarisation widths s(Δq₀)² ∈ {1/8, 1/2, 2} (unequal between polarisations), the n = 0 contributions use the
  general unequal-polarisation form of the one-loop sum (⟨M¹M¹⟩⟨V²V²⟩ + ⟨M²M²⟩⟨V¹V¹⟩ − ⟨M¹V¹⟩⟨V²M²⟩ − ⟨V¹M¹⟩⟨M²V²⟩),
  and the enclosures of 𝔇 and s²𝒮/2 must be bit-identical to the n ≥ 1 assembly.
- **C7** at K = 1/4 and K = 8: the c₀ family Σ_m α̂_m[τ_S]φ̂_m(0)/(2m), 𝔠_Q[τ_S] and 𝔠_Q[g] each by the mode sum (with
  tail) and by the position-space method (kernel Taylor polynomial with Cauchy remainder, plus v2's Taylor remainder for
  F_ϵ in g); the enclosures must intersect. The planted identity is run with the same Taylor+Cauchy code at θ ∈ {1, 2/3}.

## V3-D8 — Hard gate on the order. Execution rule.

No R0 point with K ≥ 16 and no R1/R2 point is evaluated before every pass control (C1–C9 as scheduled by §5.1, in
particular C1, C3, C4, C6, C7 at R0 K = 1/4 and K = 8, and C2 at every point so far) has passed. The grid script checks
`results/controls_R0.json` before it starts any such point.

## V3-D9 — Tool tests before the registered run (disclosure).

Before the registered stages, tool tests were run on objects that are **not** the new quantities of the frozen instance:
(i) the V_Q[τ](·) functional code applied to the Taylor polynomial of cos(ω_m x) (with its remainder), compared with v2's
α_m[τ_S], α_m[g] (v2 quantities) at a few (J, m); (ii) the kernel Taylor/Cauchy code on a synthetic profile b_syn = ζ′
(≠ b), compared with its mode sum; (iii) ClosedForm timings for high-degree polynomials. They are logged in
`CPU_LEDGER.md` as tool tests. None evaluates 𝔪, 𝔠_Q, 𝔠_P, 𝔇 or 𝒮 on the frozen instance.

## V3-D10 — 45 CPU-min allocation and growth of T. Execution detail.

As in v2 (D7 rule 2–3): M = J + T, T₀ = 2000, T ← ⌊1.6 T⌋ (capped by the remaining allocation of the point) until the
stopping condition of V3-D5.2 holds or the 45 CPU-min allocation of the point is used.

## V3-D11 — R∞ engine, error estimate and κ reading. Fixed 2026-12-06 ≈ 22:25 UTC, before any R∞ evaluation.

- Engine: v2's composite Gauss–Legendre design (`stage9_rinf.py`: 24-point panels, 40 + 6K panels on (δ/4, δ/2), cos/sin by
  exact rotation re-seeded every 64 modes, exact F_ϵ, Q(0) constant c₀[g]), copied into `stage5_rinf.py` (v2's module
  imports v2's own ledger helper, so it is not imported). Extended with b̂_n for the bump ζ (same integration by parts as
  V3-D4; panels on (D/2, 3D/4) sized for ≤ 10 rad per panel at the largest mode), 𝔪, 𝔠_Q, 𝔠_P and 𝔇, at 30 digits.
- Truncation: modes m ≤ J + 4000 (fixed before running). Error estimate E = |𝔇_A − 𝔇_B| + E_trunc, where A and B are
  two quadrature resolutions (panel counts n and ⌊3n/2⌋ for both supports) and E_trunc is the absolute change of 𝔇_B
  over the last 500 modes. The sign counts when E < |𝔇| (§S3.7). Reported at κ₀/4, κ₀ and 4κ₀.
- κ reading for the SUCCÈS condition "R∞ : 𝔇 < 0 en ses trois points": required at κ₀/4, κ₀ and 4κ₀ (the R3 sweep is "en
  chaque point"); the value at κ₀ is also reported on its own.
- R∞'s own C9-type check: b̂₂ ≠ 0 beyond its estimated error, and 𝔪 > 0.
- Before the registered R∞ points, the engine is run once on the **R0 polynomial instance at K = 1/4** (J = 10) and compared
  with the certified R0 enclosure there. This is a descriptive tool check of the error estimator; the R0 K = 1/4 point is
  "vu avant le protocole (v2)" for its main term, and v3's own certified 𝔇 there is computed first.

## V3-D5.4 addendum — sharper rigorous tail of b̂_m in the cross sums. Recorded 2026-12-06 ≈ 22:25 UTC, after stage 2 (𝔪 known) and before any evaluation of 𝔠_Q, 𝔠_P or 𝔇.

Stage 2 gave C_b ≈ 1.91 (R0) and 8.26 (R1): the single constant is dominated by the high-order endpoint terms (j up to 12),
which decay like n^{2−j}, whereas b̂₂ ≈ 2·10⁻¹⁴. With |b̂_m| ≤ C_b(m − J)⁻⁴, the cross-sum tails would be about as large
as the sums themselves at T = 2000. The cross sums therefore use the term-by-term bound read from the same closed form:
|b̂_m| ≤ Σ_j √(2/D)(π/D)³ C_j m^{−(p_j − k_j − 3)} ≤ Σ_j … (m − J)^{−(p_j − k_j − 3)} (each exponent ≥ 4), i.e.
`BHat.tail_terms_bh()`. It is still rigorous and still "read on the closed form"; only the tail bound sharpens. 𝔪 keeps the
literal S3.2 formula C_b²/(2·7·T⁷) (T = 20000; μ_𝔪 ≈ 2.8·10⁻⁸ in R0, 2.8·10⁻⁸ in R1).

## V3-D12 — Resume after the stall: code review fixes. Recorded 2026-12-07 ≈ 02:25 UTC, before any evaluation of 𝔠_Q, 𝔠_P, 𝔇 or 𝒮 corrected.

The first run agent stalled after 22:20 UTC on 2026-12-06; the coordinator saved its uncommitted files unreviewed as WIP
commit `975b083`. A second run agent reviewed `v3lib.py` and `stage3_grid.py` against the frozen protocol before running
them. Nothing below changes a choice, the grid, a threshold, R7 or a verdict definition; the fixes are code-level.

1. **C3 could fail spuriously.** `assemble3` computed s²𝒮/2 with dependency-aware squares (`x ** 2`) but 𝔇 with products
   (`x * y`). With g's coefficients replaced by τ_S's, C3 requires a bit-identical result (V3-D7). For an interval x that
   contains 0 (the Tier C prediction for 𝔠_P[τ_S], §1.4.1), mpmath gives x ** 2 = [0, max] but x * x = [ab, max]: the two
   differ, and C3 would have failed for a reason that is not a tool error. Fix: s²𝒮/2 is computed with plain products in
   the same operation order as 𝔇 (x * x is a rigorous, at most slightly wider, enclosure of x²). The C6 general assembly
   uses the same products. This can only widen the enclosure of s²𝒮/2 (C2 is harder to pass, not easier).
2. **The 120-digit rise did not reach b̂_n.** `BHat` was built once at 60 digits, so a rise to 120 digits (R7.5) would
   have left b̂_n (n > 8) at 60 digits. Fix: one `BHat` per working precision.
3. **Gate V3-D8 strengthened.** The gate now also requires `stage1_tool_controls.json` all-pass and C9 passed (R0 and the
   current set), in addition to the controls at R0 K = 1/4 and 8 and C2 at every R0 point K ≤ 8.

Reviewed and kept as written (checked against §1.1 and v2's `s1_6_driver`): the hat normalisations (√(2/D) per
α, β; ϵ/4 in 𝔠_P; (2/D)(ϵ/2)² in 𝔅_P), the tail-term lists (1/m ≤ 1/(m − J) for m > J), the R7 schedule and stopping
rule, C1 (bit-wise 𝔪𝔅 with 𝔠 ≡ 0, and intersection with v2 at K = 1/4 and 8), C4 (coefficient-level negation and zero
family with zero tails), C6 (unequal n = 0 widths; the general one-loop formula was re-derived by this agent:
s²𝒮/2 = (𝔪₁𝔅₂ + 𝔪₂𝔅₁)/2 − c₁c₂ − κ²p², and its variation), C7 (`kernel3`, tool-tested under V3-D9).

## V3-D13 — Audit of the two late entries V3-D11 and the V3-D5.4 addendum. Recorded 2026-12-07 ≈ 02:25 UTC.

Evidence used: file modification times in the worktree (UTC), the CPU ledger, and the contents of `results/` and of
`/mnt/disks/disk-socrateai-local-1/leanmaster/wp6_v3/`.

- Times: `results/stage2_bhat_m.json` and `stage2.log` 22:19:58; `stage5_rinf.py` 22:14:32; `stage6_assemble.py`
  22:15:23; `DEVIATIONS.md`, `v3lib.py`, `stage3_grid.py` 22:20:43 (last write). Both entries quote stage-2 numbers
  (C_b of R1, μ_𝔪), so they were written between ≈ 22:16 and 22:20:43 UTC. Their headers say "≈ 22:25 UTC": that time
  is wrong by about 5 minutes (the real time is earlier). No consequence for the ordering.
- Nothing after stage 2 was evaluated before the stall: the ledger has no stage-3 or R∞ entry, `results/` holds only
  `tooltests.json`, `stage1_tool_controls.json` and `stage2_bhat_m.json`, and the big-data directory only the two b̂
  closed forms and `stage2.log`. So **both entries precede every evaluation of 𝔠_Q, 𝔠_P, 𝔇, 𝒮 corrected and R∞**.
- **V3-D11 (R∞ engine).** Written after the draft `stage5_rinf.py` existed (22:14:32) but before any R∞ run. It fixes an
  estimator that §S3.7 leaves open (§S3.7 asks only for "erreur estimée < |valeur|"). Its κ reading (𝔇 < 0 at κ₀/4, κ₀
  and 4κ₀) is the stricter one. **Consistent with the frozen protocol.** Note: the engine is a copy of v2's
  `stage9_rinf.py`, which v2 never ran (v2 D8); it is untested until V3-D11's own R0 K = 1/4 tool check.
- **V3-D5.4 addendum (b̂ tail in the cross sums).** Written after 𝔪 had been evaluated (stage 2), so it falls under §5.4
  ("après la première évaluation … rien ne change : ni choix, ni grille, ni seuil, ni règle R7"). It changes none of
  these: R7.1 asks for "la borne de queue rigoureuse" without fixing its form; the C_b/n⁴ form is prescribed only for 𝔪
  (S3.2), which keeps it. The addendum replaces a run reading (V3-D5.4) by a sharper bound read from the same closed form.
  Checked by this agent: |b̂_m| = √(2/D)(π/D)³ m|1 − m²||Z_m| ≤ √(2/D)(π/D)³ m³ Σ_j C_j m^{k_j − p_j}
  (`Evaluator.tail_terms(0)` bounds |Z_m| for every m ≥ 1, classes a = 1), and m^{−q} ≤ (m − J)^{−q} for m > J, q ≥ 4.
  It is rigorous. It changes enclosure widths only, never a centre, so it cannot move a sign; it was motivated by C_b
  (a bound constant), not by the value of 𝔪. **Consistent with the frozen protocol**, with one formal remark: it is a
  change of a run reading made after 𝔪's evaluation, disclosed here.

## V3-D14 — C1 failed at R0 K = 1/4 because of a bug in the control's v2 reader, not in the computation. Recorded 2026-12-07 ≈ 06:10 UTC by the coordinator, BEFORE any fix. Status: OPEN, needs Xavier's decision.

- **Run.** `run_v3_grid.sh` started 05:38 UTC. R0 K = 1/4 (J = 10) ran. The controls gave C1 FAIL; C3, C4, C6 and C7 PASS. The script stopped as §5.1 requires: "PASS CONTROL FAILED → stop (INDÉTERMINÉ (e), outillage)". The gate V3-D8 refused R1, so nothing else was evaluated.
  - Evaluated at that point (K ≤ 8, does not count for the verdict): 𝔇(κ₀) ∈ [−3.420315098e-86, −3.420314910e-86], negative on the κ range.
- **What failed.** Only the second half of C1: the "v3 recomputation intersects the stored v2 enclosure" test.
  - It failed for the four τ_S×τ_S quantities: BQ_tt, BP_tt, and B_tt at κ₀/4, κ₀ and 4κ₀.
  - The bitwise half, 𝔇 = 𝔪·𝔅 with 𝔠 ≡ 0, passed.
  - The (τ_S, g) quantities intersected.
- **Cause (coordinator diagnosis).** `v3lib.v2_interval` parses v2's printed decimals with `mpmath.mpf(str)` in the global `mp` context. `stage3_grid.py` only sets `iv.dps`, so `mp` is at its default precision of 53 bits.
  - Every v2 value was therefore rounded to a double before the 10⁻⁶⁰ widening of V3-D3. Example: v2 stores B_Q_tt = 2.669684889296131259818723115e-66, but the control read 2.669684889296131025034943e-66.
  - The τ_S×τ_S enclosures are narrow (relative width ≈ 2e-17), narrower than the double rounding (≈ 1e-16), so they miss the misread value.
  - The (τ_S, g) enclosures are wider (≈ 1e-13), so they still contained it.
- **Check at full precision** (by hand, comparing the printed v2 strings with the printed v3 endpoints): every v2 value lies inside its v3 enclosure.
  - BQ_tt …131259818… ∈ […131231759…, …131286820…]
  - BP_tt …349122385… ∈ […349082639…, …349160651…]
  - B_tt at κ₀/4, κ₀ and 4κ₀ likewise.
  - So the computation agrees with v2. The control's comparison step was wrong.
- **What the protocol says.** §3.5: "tout échec ⇒ INDÉTERMINÉ (e), outillage". §5.4: after the first evaluation nothing changes (choice, grid, threshold, R7), and any change goes through v4.
  - A fix of the reader changes none of these, but it is a code change made after a control failed. This is for Xavier to decide.
- **Fix if allowed (not applied).** Parse with exact `Fraction(Decimal(str))`, or set `mpmath.mp.dps` ≥ 70 locally inside `v2_interval`. Then re-run C1 at R0 K = 1/4, re-using the stored v3 enclosures or recomputing the point, and continue the grid.

**V3-D14, decision (Xavier, 2026-12-07): "Fix + disclose, continue v3".**
- `v2_interval` now parses exactly, as `Fraction(Decimal(str))`. Checked: B_Q_tt reads 2.66968488929613125981872311…e-66 even with `mp.prec` = 53, inside the v3 enclosure.
- The failed attempt is kept in the results under the key `1/4_attempt1_V3-D14_reader_bug`, in `R0_grid.json` and in `controls_R0.json`.
- R0 K = 1/4 is recomputed in full.
- The verdict will carry the mention "contrôle d'outillage C1 en échec puis corrigé (V3-D14)".
- Note for `stage6_assemble.py`: it must ignore the `…_attempt1…` keys when it builds the grid.

## V3-D15 — C4 failed at R0 K = 8: mpmath's interval product is not bitwise symmetric under negation when an operand has more bits than the working precision. Recorded 2026-12-07 ≈ 11:40 UTC by the coordinator, BEFORE any fix. Status: OPEN, needs Xavier's decision.

**The run.** Relaunched at 08:14 UTC after V3-D14.
- R0 K = 1/4 passed all of C1, C3, C4, C6 and C7.
- R0 K = 1/2, 1, 2 and 4 were done, with C2 passed.
- At R0 K = 8, C4 failed and the other controls passed: C1, C3, C6, C7.
- The run stopped at 08:23 UTC, as §5.1 requires, and gate V3-D8 refused R1. Nothing at K ≥ 16 has been evaluated.

**What failed.** §3.5 C4 says: "g → −g doit donner exactement −𝔇 (négation d'intervalle)". The test (`same_bits`) found that 𝔇(−g) and −𝔇(g) are not bit-identical at κ₀/4, κ₀ and 4κ₀. They agree to about 60 significant digits; the enclosure widths are about 1e-7 relative (μ ≈ 2.8e-8). The g ≡ 0 half of C4 passed exactly.

**Diagnosis** (coordinator; scripts in the job tmp dir `c4diag/diag*.py`, re-runs of R0 K = 8, about 6 CPU-min, not logged as grid points).
- `ModeBatch.values(m)` computes the coefficients at 200 digits when m ≤ 8 or |m − J| ≤ 8. So `ag`, `bg` (and `at`, `bt`) carry 667-bit endpoints into products evaluated at `iv.prec` = 203.
- For such operands the mpmath product `at*(−ag)` is not bit-identical to `−(at*ag)`. The first asymmetry appears at m = 2, already in the bare product.
- For operands at or below the working precision, 2,000 random trials gave no asymmetry in ×, ÷ or +.
- With the four coefficients rounded outward to the working precision before accumulation (`x + 0` in the iv context; rigorous; it widens by at most 1 ulp at 203 bits), the g and −g sums stay bit-identical for every m ≤ J + 2400 at R0 K = 8 (the run used M = 2320).
- `enclose()` was checked as well. It operates on interval endpoints in the iv context (203-bit, outward-rounded), so the enclosures are rigorous even though `mp.prec` = 53 during the run.
- **Conclusion:** sign bookkeeping, the purpose of C4, is correct. The literal "exactement" fails only because of this mpmath rounding behaviour.

**Possible fix (not applied).** Round `at`, `bt`, `ag`, `bg` outward to the working precision right after `batch.values(m)`, in the main pipeline and in the variants alike. This changes the main enclosures by at most about 1e-61 relative, and it makes the literal C4 testable. R0 K = 1/4 … 8 (about 10 CPU-min) would be recomputed, and the old points kept as `…_attempt…` keys.

**V3-D15, decision (Xavier, 2026-12-07): "Rounding fix, recompute K ≤ 8, continue".**
- In `run_sums`, `at`, `bt`, `ag` and `bg` are now rounded outward to the working precision (`x + 0`) right after `batch.values(m)`. This is done once for the main pipeline and for the variants alike.
- R0 K = 1/4, 1/2, 1, 2, 4 and 8 are recomputed. The previous records are kept under the `…_attempt2_V3-D15_c4` keys, and `…_attempt1_V3-D14_reader_bug` stays as well.
- The verdict will carry the mention "deux contrôles d'outillage en échec puis corrigés (V3-D14, V3-D15)".

**V3-D11 tool check, result (2026-12-07, 12:25 UTC, 1120 CPU-s; `results/rinf_engine_validation.json`).**
- The GL engine was run on the R0 polynomial instance at K = 1/4. Its values lie inside v3's certified R0 enclosures:
  - 𝔇(κ₀/4) = −2.13805312439984e-87 and 𝔇(κ₀) = −3.42031490985081e-86;
  - b̂₂ = 2.03030856503712e-14, 𝔪 = 3.69594240593319e-24, 𝔠_Q,t and 𝔠_Q,g;
  - 𝔠_P,t and 𝔠_P,g fall inside enclosures that contain 0.
- The estimated error is E/|𝔇| ≈ 2.5e-20, dominated by E_trunc; E_quad sits at the 30-digit floor.
- This is a descriptive check: R∞ itself remains Tier X, with an estimated error.
