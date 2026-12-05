import DualScaleP0.Statements

/-! Proofs of the frozen statements of `DualScaleP0.Statements`. Tier A: kernel-checked; axioms `propext`,
`Classical.choice`, `Quot.sound` only (`#print axioms` in `DualScaleP0/Audit.lean`). -/

namespace DualScaleP0

theorem wp1_chain : WP1Chain := by
  unfold WP1Chain; norm_num

theorem wp1_q_unique : WP1QUnique := by
  intro q hq
  have h1 : (1 - q) ≠ 0 := sub_ne_zero.mpr (Ne.symm hq)
  constructor
  · intro h
    field_simp at h
    linarith
  · rintro rfl; norm_num

/-- WP4 is Mathlib's `ContinuousLinearMap.ext_on`; the content is that the open question reduces to the density. -/
theorem wp4_unique_by_density : WP4UniqueByDensity.{u} := by
  intro A _ _ S hdense ω₁ ω₂ hagree
  exact ContinuousLinearMap.ext_on hdense hagree

theorem forced_transition_at_geometric_mean : ForcedTransitionAtGeometricMean := by
  intro a L ha hL φ hmono hswap
  have haL : 0 < a * L := mul_pos ha hL
  have hs : 0 < Real.sqrt (a * L) := Real.sqrt_pos.mpr haL
  have hsq : Real.sqrt (a * L) * Real.sqrt (a * L) = a * L := Real.mul_self_sqrt haL.le
  constructor
  · intro ℓ hℓ hlt
    have hgt : ℓ < a * L / ℓ := by
      rw [lt_div_iff₀ hℓ]; nlinarith
    have := hmono ℓ (a * L / ℓ) hℓ hgt.le
    rw [hswap ℓ hℓ hlt.ne] at this
    revert this; cases φ ℓ <;> decide
  · intro ℓ hlt
    have hℓ : 0 < ℓ := hs.trans hlt
    have hlt' : a * L / ℓ < ℓ := by
      rw [div_lt_iff₀ hℓ]; nlinarith
    have := hmono (a * L / ℓ) ℓ (div_pos haL hℓ) hlt'.le
    rw [hswap ℓ hℓ hlt.ne'] at this
    revert this; cases φ ℓ <;> decide

theorem fk_selfdual_point : FKSelfdualPoint := by
  intro q p _hq hp0 hp1 hfix
  set x := p / (1 - p) with hx
  have h1p : 0 < 1 - p := by linarith
  have hxpos : 0 < x := div_pos hp0 h1p
  have hx2 : x * x = q := by
    field_simp at hfix; nlinarith [hfix]
  have hxs : x = Real.sqrt q := by
    rw [← hx2, Real.sqrt_mul_self hxpos.le]
  have hp : p = x * (1 - p) := by rw [hx]; field_simp
  rw [← hxs]
  field_simp
  linarith [hp]

end DualScaleP0
