import Mathlib.NumberTheory.ZetaValues
import Mathlib.Tactic

/-!
# Gate G2 / E3: Twisted Casimir Energy in D = 4 (`-∑ cos(n α) / n^4`)

Formalizes the exact Bernoulli closed form of the 4D twisted Casimir series
  `twistedCasimirEnergy α = - ∑' n : ℕ, cos (n * α) / n^4`
directly from Mathlib's `hasSum_one_div_nat_pow_mul_cos`, and proves both existence and
uniqueness of its zero `α₀` in `]0.48 π, 0.49 π[` (and across the full half-period `[0, π]`),
together with explicit sign controls at `α = 0` (periodic, attractive) and `α = π`
(antiperiodic, repulsive).
-/

namespace SocrateAI.FrontierDS

/-- Summand `cos(n α) / n^4` (vanishes at `n = 0` by Lean's `div_zero`, so `∑' n : ℕ` equals `∑_{n ≥ 1}`). -/
noncomputable def twistedCasimirTerm (α : ℝ) (n : ℕ) : ℝ :=
  Real.cos ((n : ℝ) * α) / (n : ℝ) ^ 4

/-- 4D twisted Casimir energy profile `- ∑_{n=1}^∞ cos(n α) / n^4`. -/
noncomputable def twistedCasimirEnergy (α : ℝ) : ℝ :=
  -(∑' n : ℕ, twistedCasimirTerm α n)

/-- Fourth Bernoulli polynomial `B_4(x) = x^4 - 2 x^3 + x^2 - 1/30 = (x (1 - x))^2 - 1/30`. -/
noncomputable def twistedCasimirPoly (x : ℝ) : ℝ :=
  x ^ 4 - 2 * x ^ 3 + x ^ 2 - 1 / 30

/-- Exact algebraic root `α₀ = π (1 - √(1 - 4/√30)) ≈ 0.4806703776 π`. -/
noncomputable def twistedCasimirZero : ℝ :=
  Real.pi * (1 - Real.sqrt (1 - 4 / Real.sqrt 30))

/-- Evaluation of Mathlib's `Polynomial.bernoulli 4` in `ℝ`. -/
theorem bernoulli_four_eval (x : ℝ) :
    (Polynomial.map (algebraMap ℚ ℝ) (Polynomial.bernoulli 4)).eval x = twistedCasimirPoly x := by
  have hb0 : _root_.bernoulli 0 = 1 := by
    rw [bernoulli_eq_bernoulli'_of_ne_one zero_ne_one, bernoulli'_zero]
  have hb1 : _root_.bernoulli 1 = -1 / 2 := _root_.bernoulli_one
  have hb2 : _root_.bernoulli 2 = 1 / 6 := by
    rw [_root_.bernoulli_two]; norm_num
  have hb3 : _root_.bernoulli 3 = 0 :=
    bernoulli_eq_zero_of_odd (by decide : Odd 3) (by decide : 1 < 3)
  have hb4 : _root_.bernoulli 4 = -1 / 30 := by
    have hs := sum_bernoulli 5
    rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_succ,
      Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_zero] at hs
    rw [hb0, hb1, hb2, hb3] at hs
    have hc0 : Nat.choose 5 0 = 1 := by decide
    have hc1 : Nat.choose 5 1 = 5 := by decide
    have hc2 : Nat.choose 5 2 = 10 := by decide
    have hc3 : Nat.choose 5 3 = 10 := by decide
    have hc4 : Nat.choose 5 4 = 5 := by decide
    rw [hc0, hc1, hc2, hc3, hc4] at hs
    push_cast at hs
    linarith
  have hpoly : Polynomial.bernoulli 4 =
      Polynomial.monomial 4 (1 : ℚ) + Polynomial.monomial 3 (-2 : ℚ) +
      Polynomial.monomial 2 (1 : ℚ) + Polynomial.monomial 0 (-1 / 30 : ℚ) := by
    rw [Polynomial.bernoulli]
    rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_succ,
      Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_zero]
    have hc0 : Nat.choose 4 0 = 1 := by decide
    have hc1 : Nat.choose 4 1 = 4 := by decide
    have hc2 : Nat.choose 4 2 = 6 := by decide
    have hc3 : Nat.choose 4 3 = 4 := by decide
    have hc4 : Nat.choose 4 4 = 1 := by decide
    rw [hb0, hb1, hb2, hb3, hb4, hc0, hc1, hc2, hc3, hc4]
    norm_num
  rw [hpoly]
  simp only [Polynomial.map_add, Polynomial.map_monomial, Polynomial.eval_add,
    Polynomial.eval_monomial, eq_ratCast, Rat.cast_one, Rat.cast_neg, Rat.cast_ofNat,
    Rat.cast_div, twistedCasimirPoly]
  ring

/-- Exact Fourier-Bernoulli sum of `∑ cos(n α) / n^4` on `[0, 2π]` from `hasSum_one_div_nat_pow_mul_cos`. -/
theorem twistedCasimir_hasSum {α : ℝ} (h0 : 0 ≤ α) (h2pi : α ≤ 2 * Real.pi) :
    HasSum (twistedCasimirTerm α)
      (-(Real.pi ^ 4 / 3 * twistedCasimirPoly (α / (2 * Real.pi)))) := by
  have hpi : 0 < Real.pi := Real.pi_pos
  have hx : α / (2 * Real.pi) ∈ Set.Icc (0 : ℝ) 1 := by
    constructor
    · exact div_nonneg h0 (by positivity)
    · exact (div_le_one (by positivity)).mpr h2pi
  have h := hasSum_one_div_nat_pow_mul_cos (k := 2) (by decide) hx
  have hfun : (fun n : ℕ => 1 / (n : ℝ) ^ (2 * 2) * Real.cos (2 * Real.pi * (n : ℝ) * (α / (2 * Real.pi)))) =
      twistedCasimirTerm α := by
    ext n
    unfold twistedCasimirTerm
    have harg : 2 * Real.pi * (n : ℝ) * (α / (2 * Real.pi)) = (n : ℝ) * α := by
      field_simp [hpi.ne']
    rw [harg]
    norm_num
    ring
  have hval : (-1 : ℝ) ^ (2 + 1) * (2 * Real.pi) ^ (2 * 2) / 2 / ((2 * 2).factorial : ℝ) *
      (Polynomial.map (algebraMap ℚ ℝ) (Polynomial.bernoulli (2 * 2))).eval (α / (2 * Real.pi)) =
      -(Real.pi ^ 4 / 3 * twistedCasimirPoly (α / (2 * Real.pi))) := by
    have h22 : 2 * 2 = 4 := by decide
    have hf4 : (4 : ℕ).factorial = 24 := by decide
    rw [h22, hf4, bernoulli_four_eval]
    push_cast
    ring
  rw [hfun, hval] at h
  exact h

/-- Closed form of `- ∑ cos(n α) / n^4` on `[0, 2π]`. -/
theorem twistedCasimirEnergy_closed_form {α : ℝ} (h0 : 0 ≤ α) (h2pi : α ≤ 2 * Real.pi) :
    twistedCasimirEnergy α = Real.pi ^ 4 / 3 * twistedCasimirPoly (α / (2 * Real.pi)) := by
  unfold twistedCasimirEnergy
  rw [(twistedCasimir_hasSum h0 h2pi).tsum_eq]
  ring

/-- Negative-sign control at periodic twist `α = 0`: `-ζ(4) = -π^4 / 90 < 0` (attractive). -/
theorem twistedCasimirEnergy_zero_neg :
    twistedCasimirEnergy 0 = -(Real.pi ^ 4 / 90) ∧ twistedCasimirEnergy 0 < 0 := by
  have hpi : 0 < Real.pi := Real.pi_pos
  have heq : twistedCasimirEnergy 0 = -(Real.pi ^ 4 / 90) := by
    rw [twistedCasimirEnergy_closed_form le_rfl (by positivity)]
    unfold twistedCasimirPoly
    norm_num
    ring
  refine ⟨heq, ?_⟩
  rw [heq]
  have hpos : 0 < Real.pi ^ 4 / 90 := by positivity
  linarith

/-- Positive-sign control at antiperiodic twist `α = π`: `+7 π^4 / 720 > 0` (repulsive). -/
theorem twistedCasimirEnergy_pi_pos :
    twistedCasimirEnergy Real.pi = 7 * Real.pi ^ 4 / 720 ∧ 0 < twistedCasimirEnergy Real.pi := by
  have hpi : 0 < Real.pi := Real.pi_pos
  have heq : twistedCasimirEnergy Real.pi = 7 * Real.pi ^ 4 / 720 := by
    rw [twistedCasimirEnergy_closed_form hpi.le (by linarith)]
    have hdiv : Real.pi / (2 * Real.pi) = 1 / 2 := by field_simp [hpi.ne']
    rw [hdiv]
    unfold twistedCasimirPoly
    ring
  refine ⟨heq, ?_⟩
  rw [heq]
  positivity

/-- Sign flip across the bracket endpoints `0.48 π` and `0.49 π`. -/
theorem twistedCasimirEnergy_endpoints_sign :
    twistedCasimirEnergy ((48 / 100 : ℝ) * Real.pi) < 0 ∧
      0 < twistedCasimirEnergy ((49 / 100 : ℝ) * Real.pi) := by
  have hpi : 0 < Real.pi := Real.pi_pos
  have hpref : 0 < Real.pi ^ 4 / 3 := by positivity
  constructor
  · rw [twistedCasimirEnergy_closed_form (by positivity) (by linarith)]
    have hdiv : (48 / 100 : ℝ) * Real.pi / (2 * Real.pi) = 24 / 100 := by
      field_simp [hpi.ne']; ring
    rw [hdiv]
    unfold twistedCasimirPoly
    have hneg : (24 / 100 : ℝ) ^ 4 - 2 * (24 / 100) ^ 3 + (24 / 100) ^ 2 - 1 / 30 < 0 := by
      norm_num
    exact mul_neg_of_pos_of_neg hpref hneg
  · rw [twistedCasimirEnergy_closed_form (by positivity) (by linarith)]
    have hdiv : (49 / 100 : ℝ) * Real.pi / (2 * Real.pi) = 49 / 200 := by
      field_simp [hpi.ne']; ring
    rw [hdiv]
    unfold twistedCasimirPoly
    have hpos : 0 < (49 / 200 : ℝ) ^ 4 - 2 * (49 / 200) ^ 3 + (49 / 200) ^ 2 - 1 / 30 := by
      norm_num
    exact mul_pos hpref hpos

/-- Explicit closed-form witness `α₀ ∈ (0.48 π, 0.49 π)` with `twistedCasimirEnergy α₀ = 0`. -/
theorem twistedCasimirEnergy_zero_witness :
    (48 / 100 : ℝ) * Real.pi < twistedCasimirZero ∧
      twistedCasimirZero < (49 / 100 : ℝ) * Real.pi ∧
      twistedCasimirEnergy twistedCasimirZero = 0 := by
  have hpi : 0 < Real.pi := Real.pi_pos
  have hs_pos : 0 < Real.sqrt 30 := Real.sqrt_pos.mpr (by norm_num)
  have hs_sq : Real.sqrt 30 ^ 2 = 30 := Real.sq_sqrt (by norm_num)
  have hs_gt : (4 : ℝ) / (7399 / 10000) < Real.sqrt 30 := by
    have h1 : (4 / (7399 / 10000 : ℝ)) ^ 2 < 30 := by norm_num
    nlinarith [hs_sq, hs_pos]
  have hs_lt : Real.sqrt 30 < (4 : ℝ) / (7296 / 10000) := by
    have h1 : (30 : ℝ) < (4 / (7296 / 10000 : ℝ)) ^ 2 := by norm_num
    nlinarith [hs_sq, hs_pos]
  have h4s_lt : 4 / Real.sqrt 30 < 7399 / 10000 := by
    rw [div_lt_iff₀ hs_pos]
    have := mul_lt_mul_of_pos_left hs_gt (by norm_num : (0 : ℝ) < 7399 / 10000)
    linarith
  have h4s_gt : 7296 / 10000 < 4 / Real.sqrt 30 := by
    rw [lt_div_iff₀ hs_pos]
    have := mul_lt_mul_of_pos_left hs_lt (by norm_num : (0 : ℝ) < 7296 / 10000)
    linarith
  have hrad_pos : 0 < 1 - 4 / Real.sqrt 30 := by linarith
  have hr_sq : Real.sqrt (1 - 4 / Real.sqrt 30) ^ 2 = 1 - 4 / Real.sqrt 30 :=
    Real.sq_sqrt hrad_pos.le
  have hr_nn : 0 ≤ Real.sqrt (1 - 4 / Real.sqrt 30) := Real.sqrt_nonneg _
  have hr_gt : (51 / 100 : ℝ) < Real.sqrt (1 - 4 / Real.sqrt 30) := by
    have h1 : (51 / 100 : ℝ) ^ 2 < 1 - 4 / Real.sqrt 30 := by linarith
    nlinarith [hr_sq, hr_nn]
  have hr_lt : Real.sqrt (1 - 4 / Real.sqrt 30) < (52 / 100 : ℝ) := by
    have h1 : 1 - 4 / Real.sqrt 30 < (52 / 100 : ℝ) ^ 2 := by linarith
    nlinarith [hr_sq, hr_nn]
  have hlo : (48 / 100 : ℝ) * Real.pi < twistedCasimirZero := by
    unfold twistedCasimirZero
    nlinarith [hpi, hr_lt]
  have hhi : twistedCasimirZero < (49 / 100 : ℝ) * Real.pi := by
    unfold twistedCasimirZero
    nlinarith [hpi, hr_gt]
  refine ⟨hlo, hhi, ?_⟩
  rw [twistedCasimirEnergy_closed_form (by linarith) (by linarith)]
  have hdiv : twistedCasimirZero / (2 * Real.pi) = (1 - Real.sqrt (1 - 4 / Real.sqrt 30)) / 2 := by
    unfold twistedCasimirZero
    field_simp [hpi.ne']
  rw [hdiv]
  unfold twistedCasimirPoly
  set r := Real.sqrt (1 - 4 / Real.sqrt 30)
  have hpoly_zero : ((1 - r) / 2) ^ 4 - 2 * ((1 - r) / 2) ^ 3 + ((1 - r) / 2) ^ 2 - 1 / 30 = 0 := by
    have hfactor : ((1 - r) / 2) ^ 4 - 2 * ((1 - r) / 2) ^ 3 + ((1 - r) / 2) ^ 2 =
        ((1 - r ^ 2) / 4) ^ 2 := by ring
    rw [hfactor, hr_sq]
    have hsimp : (1 - (1 - 4 / Real.sqrt 30)) / 4 = 1 / Real.sqrt 30 := by ring
    rw [hsimp, div_pow, one_pow, hs_sq]
    norm_num
  rw [hpoly_zero, mul_zero]

/-- E3 headline theorem: existence and uniqueness of a zero of `-∑ cos(n α) / n^4` in `]0.48 π, 0.49 π[`. -/
theorem twistedCasimirEnergy_unique_zero_in_interval :
    ∃! α : ℝ, (48 / 100 : ℝ) * Real.pi < α ∧ α < (49 / 100 : ℝ) * Real.pi ∧
      twistedCasimirEnergy α = 0 := by
  have hpi : 0 < Real.pi := Real.pi_pos
  have hw := twistedCasimirEnergy_zero_witness
  refine ⟨twistedCasimirZero, hw, ?_⟩
  rintro α ⟨hlo, hhi, hz⟩
  rw [twistedCasimirEnergy_closed_form (by linarith) (by linarith)] at hz
  have hpref : Real.pi ^ 4 / 3 ≠ 0 := by positivity
  have hp0 : twistedCasimirPoly (α / (2 * Real.pi)) = 0 := (mul_eq_zero.mp hz).resolve_left hpref
  set x := α / (2 * Real.pi)
  have hx0 : 0 ≤ x := div_nonneg (by linarith) (by positivity)
  have hx_half : x ≤ 1 / 2 := by
    dsimp only [x]
    rw [div_le_iff₀ (by positivity)]
    linarith
  have hsq_u : (x * (1 - x)) ^ 2 = (1 / Real.sqrt 30) ^ 2 := by
    unfold twistedCasimirPoly at hp0
    rw [div_pow, one_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 30)]
    linarith [show (x * (1 - x)) ^ 2 = x ^ 4 - 2 * x ^ 3 + x ^ 2 by ring]
  have hu_nn : 0 ≤ x * (1 - x) := mul_nonneg hx0 (by linarith)
  have hs_nn : 0 ≤ 1 / Real.sqrt 30 := by positivity
  have hu_eq : x * (1 - x) = 1 / Real.sqrt 30 := by nlinarith
  have hrad_nn : 0 ≤ 1 - 4 / Real.sqrt 30 := by
    have h1 : 4 * (x * (1 - x)) ≤ 1 := by nlinarith
    rw [hu_eq] at h1
    have h2 : 4 * (1 / Real.sqrt 30) = 4 / Real.sqrt 30 := by ring
    linarith
  have hsq_v : (1 - 2 * x) ^ 2 = Real.sqrt (1 - 4 / Real.sqrt 30) ^ 2 := by
    rw [Real.sq_sqrt hrad_nn]
    have h1 : (1 - 2 * x) ^ 2 = 1 - 4 * (x * (1 - x)) := by ring
    rw [h1, hu_eq]
    ring
  have hv_nn : 0 ≤ 1 - 2 * x := by linarith
  have hr_nn : 0 ≤ Real.sqrt (1 - 4 / Real.sqrt 30) := Real.sqrt_nonneg _
  have hv_eq : 1 - 2 * x = Real.sqrt (1 - 4 / Real.sqrt 30) := by nlinarith
  have hα : α = 2 * Real.pi * x := by dsimp only [x]; field_simp [hpi.ne']
  unfold twistedCasimirZero
  nlinarith [hα, hv_eq]

/-- Stronger global half-period uniqueness: unique zero on `[0, π]`. -/
theorem twistedCasimirEnergy_unique_zero_half_period :
    ∃! α : ℝ, 0 ≤ α ∧ α ≤ Real.pi ∧ twistedCasimirEnergy α = 0 := by
  have hpi : 0 < Real.pi := Real.pi_pos
  have hw := twistedCasimirEnergy_zero_witness
  refine ⟨twistedCasimirZero, ⟨by linarith [hw.1], by linarith [hw.2.1], hw.2.2⟩, ?_⟩
  rintro α ⟨h0, hpi_le, hz⟩
  rw [twistedCasimirEnergy_closed_form h0 (by linarith)] at hz
  have hpref : Real.pi ^ 4 / 3 ≠ 0 := by positivity
  have hp0 : twistedCasimirPoly (α / (2 * Real.pi)) = 0 := (mul_eq_zero.mp hz).resolve_left hpref
  set x := α / (2 * Real.pi)
  have hx0 : 0 ≤ x := div_nonneg h0 (by positivity)
  have hx_half : x ≤ 1 / 2 := by
    dsimp only [x]
    rw [div_le_iff₀ (by positivity)]
    linarith
  have hsq_u : (x * (1 - x)) ^ 2 = (1 / Real.sqrt 30) ^ 2 := by
    unfold twistedCasimirPoly at hp0
    rw [div_pow, one_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 30)]
    linarith [show (x * (1 - x)) ^ 2 = x ^ 4 - 2 * x ^ 3 + x ^ 2 by ring]
  have hu_nn : 0 ≤ x * (1 - x) := mul_nonneg hx0 (by linarith)
  have hs_nn : 0 ≤ 1 / Real.sqrt 30 := by positivity
  have hu_eq : x * (1 - x) = 1 / Real.sqrt 30 := by nlinarith
  have hrad_nn : 0 ≤ 1 - 4 / Real.sqrt 30 := by
    have h1 : 4 * (x * (1 - x)) ≤ 1 := by nlinarith
    rw [hu_eq] at h1
    have h2 : 4 * (1 / Real.sqrt 30) = 4 / Real.sqrt 30 := by ring
    linarith
  have hsq_v : (1 - 2 * x) ^ 2 = Real.sqrt (1 - 4 / Real.sqrt 30) ^ 2 := by
    rw [Real.sq_sqrt hrad_nn]
    have h1 : (1 - 2 * x) ^ 2 = 1 - 4 * (x * (1 - x)) := by ring
    rw [h1, hu_eq]
    ring
  have hv_nn : 0 ≤ 1 - 2 * x := by linarith
  have hr_nn : 0 ≤ Real.sqrt (1 - 4 / Real.sqrt 30) := Real.sqrt_nonneg _
  have hv_eq : 1 - 2 * x = Real.sqrt (1 - 4 / Real.sqrt 30) := by nlinarith
  have hα : α = 2 * Real.pi * x := by dsimp only [x]; field_simp [hpi.ne']
  unfold twistedCasimirZero
  nlinarith [hα, hv_eq]

end SocrateAI.FrontierDS
