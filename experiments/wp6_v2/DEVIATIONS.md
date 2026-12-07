# WP6 v2 — deviations and protocol issues (run of `prereg-wp6-v2`, ce25793)

Rule: an issue found during the run is written here **before** the step it touches is evaluated. Nothing here changes a
choice, the grid, a threshold or a verdict definition; anything that would needs `prereg-wp6-v3`.

## D1 — The step "b only in the second polarization ⇒ M¹ = 0" (protocol §1) appears wrong. Status: OPEN, blocks S1.7.

**Update 2026-12-06: CONFIRMED by an independent check** (`d1_independent_check/README.md`). The check also finds that v2 misses a factor 2 and a commutator cross term. Owner decision: let the v2 grid finish, then draft `prereg-wp6-v3`.

Recorded 2026-12-06, before any evaluation of 𝔅(τ_S, g) (protocol §5.3–5.4).

- Text (p. 87 of the v3 PDF, l. 5941–5944): "Transporting the first variation of the prescribed polarization in (C.24)
  yields 2(−M², M¹)/v² near S, with M^α = ∫₀^D b Q^α dr … Thus the quadratic source is (8πG_N)⁻¹∫_S (M¹V² − M²V¹) dA_S".
  The index α sits on Q; b is the scalar profile "in the second polarization" (l. 5935–5936).
- Diagnostic (Tier C, exact SymPy, `d1_christoffel_diagnostic.py`; this is **not** step S1.5, which the freeze note did not
  adopt): with g = diag(1, e^{2z¹}) (4.15c), Γ¹₂₂(0) = −1, Γ²₁₂(0) = 1, and H⁰ = (0, b), the first-order connection term is
  Γ(dZ, H⁰) = (−b dZ², b dZ¹). The second component carries the *first*-polarization field with the profile b. This is the
  pattern (−M², M¹) with M¹ = ∫ b Q¹ dr, which is a nonzero operator (its expectation vanishes, its variance does not).
- Consequence if D1 holds (Tier C): with equal widths in both polarizations, the one-loop sum is
  ⟨(M¹V² − M²V¹)²⟩ = 2(⟨MM⟩⟨V V⟩ − ⟨M V⟩²), and the (C.27) N² coefficient is proportional to
  ⟨MM⟩·𝔅(τ_S, g) − ⟨M V[τ_S]⟩·⟨M V[g]⟩, not to ⟨(M²)²⟩·𝔅(τ_S, g) alone. The map z⁽¹⁾ of S1.1 is nonlocal
  (it integrates Q, P from 1 − v to a), so ⟨M V[τ_S]⟩ = Σ_n b_n α_n[τ_S]/(2sn) is not zero by disjoint supports.
- Therefore the frozen identity "sign c^{(C.27)}(J) = −sign 𝔅(τ_S, F_ϵ τ_S′)" (§1, S1.7) is conditional on M¹ = 0, which D1
  disputes.
- **What this run does:** S1.1–S1.6 run exactly as written (𝔅_Q, 𝔅_P and 𝔅(τ_S, τ_S) are pre-registered outputs, and
  𝔅(τ_S, g) is the main term under either reading). At S1.7 the certified sign of 𝔅 is reported as a statement about 𝔅
  only; the frozen mapping to c^{(C.27)} is given only as "conditional on M¹ = 0, disputed by D1". **No SUCCÈS / ÉCHEC label
  is attached.** The cross term ⟨M V[τ_S]⟩⟨M V[g]⟩ is **not computed in v2**; including it is a decision for the owner
  (`prereg-wp6-v3`).
- The control P5 ("𝔅(τ_S, τ_S)·⟨(M²)²⟩ > 0") is run as written. Under D1 the corresponding positivity would be
  ⟨MM⟩𝔅(τ_S,τ_S) − ⟨M V[τ_S]⟩², which is ≥ 0 by Cauchy–Schwarz; neither version can fail except through a tooling bug.

## D2 — Bookkeeping of s and c_y in 𝔅_P (notation only). Status: settled by S1.2 (stage 2): the (Δq, Δp) weighting below reproduces k_y exactly.

- S1.6 writes 𝔅_P = Σ_m β_m[τ_S]β_m[g](sm/2)(ϵ/2)² and 𝔅 = 𝔅_Q + κ²𝔅_P with κ = c_y ℏ s and 𝔅_Q = Σ α α/(2sm). Taken
  literally the two halves differ by a factor s².
- With (Δq_m)² = 1/(2sm), (Δp_m)² = ℏ²sm/2 (minimal Gaussian, [q, p] = iℏ) and the P-coefficient (ϵc_y/2)β_m of V¹, the
  covariance is (1/s)[Σ α α/(2m) + κ²(ϵ/2)² Σ β β m/2]. The run uses **𝔅 = (1/s)(𝔅_Q + κ²𝔅_P), 𝔅_Q = Σ αα/(2m),
  𝔅_P = (ϵ/2)² Σ ββ m/2**. The common factor 1/s > 0 does not affect any sign, and the Q/P weight is the one κ² carries.
- S1.2 checks this weighting independently: the coefficient of n in ⟨d⁽²⁾⟩ must reproduce k_y ∝ [ω₁² + (c_y ℏ s)²] with
  the same (Δq, Δp).

## D3 — S1.5 not executed.

The freeze note lists what was adopted (R0–R3, R∞, grid, thresholds, CPU cap); S1.5 was "optional, on Xavier's decision
at freeze" and is not listed. P1 stays Tier L. The D1 diagnostic above is a separate, labelled check of one index
pattern, not the transport computation of S1.5.

## D4 — Tail-decay exponent derived per coefficient (execution detail, not a criterion change).

S1.6 states |α_m| ≤ C_k/|m − J|^k. The exponent actually used is read off the exact closed form (integration by parts
carried to completion: the boundary terms vanish to the order at which the integrand vanishes at the endpoints). For
α[g], β[g] (built from τ_S′, hence ψ″) this order is lower than for α[τ_S]. If T must grow because of it, that is logged
in PROGRESS.md and CPU_LEDGER.md.

## D5 — 200 digits also for m ≤ 8 (execution detail, precision only).

S1.6 prescribes 200 digits for |m − J| ≤ 8. The same loss of digits occurs for small m (frequency ω_m small against the
λ-free part of the integrand): at 60 digits the enclosure of α_m[g] at m = 1 is valid but has relative width ≈ 5e-8
(stage 4 cross-check). The run therefore also uses 200 digits for m ≤ 8. Every value stays an interval enclosure; only
widths change.

## D6 — Out-of-order partial evaluations of 𝔅(τ_S, g) in a timing test (disclosure).

At about 09:00 UTC on 2026-12-06, the stage-5 controls had all passed but were not yet committed. A timing script then
(`/tmp/wp6_t3.py`, not kept) computed partial sums of 𝔅(τ_S, g) at J = 10 and J = 640 with T = 200, out of the K order
of §5.1.
- At J = 10 both SQ_tg and SP_tg enclosures contained 0, because the tail dominated.
- At J = 640 the SP_tg enclosure already excluded 0: it was negative, [−8.5e-68, −3.2e-68] unnormalised.
- No choice, grid point or threshold was changed afterwards (§5.3).
- The only later decisions are execution decisions on tails and CPU (D7). They are written below, before the first
  grid run.

## D7 — The S1.6 tail rule (tail < 10⁻³⁰ |𝔅|) is not reachable within the CPU cap. Execution rule fixed before any grid run.

Recorded 2026-12-06 ~09:30 UTC, before the first stage-6 grid run. The only 𝔅(τ_S, g) values seen before this are the
timing-test partial sums of D6.

**Cause.** The protocol's tail plan (S1.6) assumed that every mode coefficient decays like C_k/|m − J|^k. That holds for
α_m[τ_S], β_m[τ_S] and β_m[g]. It does not hold for α_m[g], which carries the m-independent term
(ϵ/2)φ_m(0)∫g/(1 − r)² dr. This is the Q(0) piece of the S1.1 map: the formula's Q(a) equals Q(0). It is nonzero for
g = F_ϵτ_S′; it vanishes only for τ_S (P6).
- With absolute-value tail bounds, the SQ_tg tail therefore falls only like T⁻⁷. Example at J = 640: 1.3e-88 at
  T = 10⁴, 5.7e-92 at T = 3·10⁴, 1.2e-95 at T = 10⁵, in unnormalised units.
- The other three tails fall like T⁻¹³ or faster.
- Applying the literal rule to 𝔅 = 𝔅_Q + κ²𝔅_P (the P part dominates on the κ range) needs T ≈ 5·10⁴–10⁵ per point,
  against the protocol's estimate of T ≈ 10³.
- With the measured cost of 32 ms per mode for all four coefficients (shared-trig evaluator, one core), that is
  30–60 CPU-min per point. The 17 certified points of R0, R1 and R2 then need 9–17 CPU-h, at or above the 16 h cap.

**Execution rule, fixed now:**
1. The rule is applied literally on 𝔅, not separately on SQ and SP. The tail on 𝔅(κ) is
   (2/D)[tail_SQ + κ²(ϵ/2)² tail_SP], and it must be < 10⁻³⁰ |𝔅(κ)| at κ ∈ {κ₀/4, κ₀, 4κ₀}, for both the (τ_S, g)
   pair and the (τ_S, τ_S) pair. 𝔅 is affine in κ², so the two ends decide the sign over the range.
2. T starts at 2000 and grows by ×1.6 until the rule holds or the point's CPU allotment is used up.
3. **Allotment: 45 CPU-min per certified point.** Budget arithmetic: 16 h − 0.48 h used − 2 h reserved for R∞ = 13.5 h,
   divided by 17 points (R0: 9, R1: 4, R2: 4).
4. Order as frozen (§5.1): R0 by increasing K, then R1 (G_haut), then R2 (G_haut).
5. At each point the result records whether the rule was met (`tail_rule_met`) and the achieved ratio tail/|𝔅|.
   - A sign counts as "certified in the sense of §4" when the enclosure, tail included, excludes 0.
   - When the rule is not met, the report says "T-rule of S1.6 not met, ratio X". It does not say that S1.6 was executed
     as pre-registered.
6. If the cap ends the run, that is motive (d) of §4 under §5.2.

**Not done this session (options for the owner or for `prereg-wp6-v3`).** Each would remove the problem, but each is new
code and arguably a change of method:
- Abel or summation-by-parts tail bounds for the c₀ family, which oscillates in m.
- A position-space closed form for Cov(Q(0), V[τ_S]), using the kernel −(1/D) ln|2 sin(πr/2D)|.

## D8: R∞ of v2 is not run (owner decision, 2026-12-06). Status: DECIDED.

Xavier decided on 2026-12-06 that the v2 grid finishes R0–R2 but that v2's R∞ (`stage9_rinf.py`, uncertified quadrature) is not run. The reason is that v3 (`prereg-wp6-v3`, draft PR LeanMaster #19) recomputes R∞ with the ⟨MV⟩ cross terms of D1. v3 gets its own 16 h CPU budget and starts after the v2 runner ends. The v2 verdict stays SUSPENDED (D1).
