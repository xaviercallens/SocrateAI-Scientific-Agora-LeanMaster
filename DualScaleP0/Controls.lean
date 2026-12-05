import DualScaleP0.Proofs

/-! Positive and negative controls, one of each per frozen statement (owner's rule: "un contrôle négatif et un contrôle
positif par module"). A negative control shows that a perturbed statement is false, so the frozen one is not vacuous; a
positive control instantiates the hypotheses on a concrete case, so they are satisfiable. -/

namespace DualScaleP0.Controls

open DualScaleP0

/-! ### WP1 -/

/-- Negative: q = 1/2 does not give 106/45. -/
theorem wp1_negative : ¬ (((1 : ℚ) / 2) / (2 * (1 - 1 / 2)) - 1 / 2 = 106 / 45) := by norm_num

/-- Positive: v3's independent route, c_D = 167/90 + 1, q = 2 c_D / (1 + 2 c_D), c_M = c_D − 1 + 1/2 (v3 (5.95), (5.104)),
meets the frozen chain at the same q. -/
theorem wp1_positive_v3_route :
    let cD : ℚ := 167 / 90 + 1
    2 * cD / (1 + 2 * cD) = 257 / 302 ∧ cD - 1 + 1 / 2 = 106 / 45 ∧
    ((257 : ℚ) / 302) / (2 * (1 - 257 / 302)) - 1 / 2 = cD - 1 + 1 / 2 := by norm_num

/-! ### WP4 -/

/-- Negative: without the density hypothesis the conclusion fails (S = ∅ in ℂ, ω₁ = id, ω₂ = 0). -/
theorem wp4_negative :
    ¬ ∀ (S : Set ℂ) (ω₁ ω₂ : ℂ →L[ℂ] ℂ), (∀ s ∈ S, ω₁ s = ω₂ s) → ω₁ = ω₂ := by
  intro H
  have h := H ∅ (ContinuousLinearMap.id ℂ ℂ) 0 (by simp)
  have := congrArg (fun f : ℂ →L[ℂ] ℂ => f 1) h
  simp at this

/-- Positive: the density hypothesis is satisfiable (S = univ) and the frozen statement then applies. -/
theorem wp4_positive (ω₁ ω₂ : ℂ →L[ℂ] ℂ) (h : ∀ s, ω₁ s = ω₂ s) : ω₁ = ω₂ :=
  wp4_unique_by_density ℂ Set.univ (by simp [Submodule.span_univ]) ω₁ ω₂ (fun s _ => h s)

/-! ### D2 (a) -/

/-- Negative (the report's control): with the "same side" swap φ (aL/ℓ) = φ ℓ, the constant `true` satisfies the
hypotheses and no transition is forced. -/
theorem forced_transition_negative :
    ¬ ∀ (φ : ℝ → Bool),
      (∀ x y, 0 < x → x ≤ y → φ x ≤ φ y) →
      (∀ ℓ, 0 < ℓ → ℓ ≠ Real.sqrt (1 * 1) → φ (1 * 1 / ℓ) = φ ℓ) →
      (∀ ℓ, 0 < ℓ → ℓ < Real.sqrt (1 * 1) → φ ℓ = false) := by
  intro H
  have := H (fun _ => true) (fun _ _ _ _ => le_rfl) (fun _ _ _ => rfl) (1 / 2) (by norm_num) (by simp; norm_num)
  simp at this

/-- Positive: the step φ ℓ = (1 < ℓ) satisfies the hypotheses at a = L = 1, and the frozen theorem places its jump at 1. -/
theorem forced_transition_positive :
    (∀ ℓ : ℝ, 0 < ℓ → ℓ < 1 → decide (1 < ℓ) = false) ∧ (∀ ℓ : ℝ, 1 < ℓ → decide (1 < ℓ) = true) := by
  have h := @forced_transition_at_geometric_mean 1 1 one_pos one_pos (fun ℓ => decide (1 < ℓ))
    (by
      intro x y _ hxy
      by_cases hx : 1 < x
      · have : 1 < y := lt_of_lt_of_le hx hxy
        simp [hx, this]
      · simp [hx])
    (by
      intro ℓ hℓ hne
      simp only [mul_one, Real.sqrt_one] at hne ⊢
      rcases lt_or_gt_of_ne hne with hlt | hgt
      · have h1 : 1 < ℓ⁻¹ := by rw [← one_div, lt_div_iff₀ hℓ]; linarith
        simp [h1, not_lt.mpr hlt.le]
      · have h1 : ℓ⁻¹ ≤ 1 := by rw [← one_div, div_le_iff₀ hℓ]; linarith
        simp [not_lt.mpr h1, hgt])
  simp only [mul_one, Real.sqrt_one] at h
  exact h

/-! ### FK -/

/-- Negative (the report's control): q = 4, p = 1/2 violates the fixed-point condition. -/
theorem fk_negative : ¬ ((1 / 2 : ℝ) / (1 - 1 / 2) = 4 / ((1 / 2) / (1 - 1 / 2))) := by norm_num

/-- Positive: q = 1, p = 1/2 satisfies the hypotheses, and the frozen theorem gives p = √1 / (1 + √1) = 1/2. -/
theorem fk_positive : (1 / 2 : ℝ) = Real.sqrt 1 / (1 + Real.sqrt 1) :=
  fk_selfdual_point one_pos (by norm_num) (by norm_num) (by norm_num)

end DualScaleP0.Controls
