import DualScaleStream2.FrontierDS.Window
import Mathlib.Analysis.SpecialFunctions.ExpDeriv

/-!
# Refined de Sitter contract (Exercise 33.8) and three-term counterexample (T5)

Connects `SocrateAI.FrontierDS.Window` to the refined de Sitter conjecture contract of
Exercise 33.8 (`papers/book/chapters/ch33_triad.tex`) and contrasts it with the single-power
integer identity `Lean5Corpus.Problems.FluxSwampland.no_flat_desitter_vacuum`
(`desitter_swampland_master_contract`).

Note on field normalization: under any smooth positive reparametrization `x(φ) = exp(-s γ φ)`
(`γ > 0`, `s > 0`), `dV/dφ = 0` iff `dV/dx = 0`, and at a stationary point
`d²V/dφ² = (dx/dφ)² · d²V/dx² > 0` iff `d²V/dx² > 0`. Thus both clauses of the refined de Sitter
conjecture fail simultaneously at the positive local minimum, independently of the canonical
kinetic normalization factor `γ > 0`. Whether a string/M-theory compactification actually lands
in the 2.08 % window with controlled EFT remainders is a Tier L/C physics question, not algebra.
-/

namespace SocrateAI.FrontierDS

/-- Contrat de la conjecture de Sitter raffinée (exercice 33.8 du livre *The Dual-Scale String*) :
    en tout point φ, soit |V'(φ)| ≥ c·V(φ), soit V''(φ) ≤ −c'·V(φ). -/
structure RefinedDeSitterContract where
  V : ℝ → ℝ
  c : ℝ
  c' : ℝ
  hc : 0 < c
  hc' : 0 < c'
  bound : ∀ φ : ℝ, |deriv V φ| ≥ c * V φ ∨ deriv (deriv V) φ ≤ -c' * V φ

/-- Postcondition de l'exercice 33.8 : aucun minimum local positif (V > 0, V' = 0, V'' ≥ 0)
    ne peut satisfaire un `RefinedDeSitterContract`. -/
theorem refined_ds_no_minimum (h : RefinedDeSitterContract) (φ₀ : ℝ)
    (hV : 0 < h.V φ₀)
    (hd1 : deriv h.V φ₀ = 0)
    (hd2 : 0 ≤ deriv (deriv h.V) φ₀) : False := by
  rcases h.bound φ₀ with h1 | h2
  · rw [hd1, abs_zero] at h1
    have hpos : 0 < h.c * h.V φ₀ := mul_pos h.hc hV
    linarith
  · have hneg : -h.c' * h.V φ₀ < 0 := by nlinarith [h.hc', hV]
    linarith

/-- T5 — Tout potentiel à trois termes dans la fenêtre (1/4, upperEdge m) viole le contrat de
    Sitter raffiné (et a fortiori la conjecture forte) pour tous c > 0 et c' > 0, en coordonnées
    réduites x > 0. -/
theorem window_violates_dSC (m : ℕ) (hm : 1 ≤ m) {A B C c c' : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) (hc : 0 < c) (hc' : 0 < c')
    (hlo : 1 / 4 < A * C / B ^ 2) (hhi : A * C / B ^ 2 < upperEdge m) :
    ¬ ∃ h : RefinedDeSitterContract, h.V = V3 m A B C ∧ h.c = c ∧ h.c' = c' := by
  have _ := And.intro hc hc'
  rintro ⟨h, hVeq, -, -⟩
  obtain ⟨x, hx, hg0, hP, hgp⟩ := (dS_window m hm hA hB hC).mpr ⟨hlo, hhi⟩
  let g : ℝ → ℝ := fun y => (m : ℝ) * A - ((m : ℝ) + 1) * B * y + ((m : ℝ) + 2) * C * y ^ 2
  have hderiv1 : ∀ y : ℝ, HasDerivAt (V3 m A B C) (y ^ (m - 1) * g y) y := by
    intro y
    have hEq : V3 m A B C = fun z => A * z ^ m - B * z ^ (m + 1) + C * z ^ (m + 2) := by
      ext z; unfold V3; ring
    rw [hEq]
    have hd1 := (hasDerivAt_pow m y).const_mul A
    have hd2 := (hasDerivAt_pow (m + 1) y).const_mul B
    have hd3 := (hasDerivAt_pow (m + 2) y).const_mul C
    refine ((hd1.sub hd2).add hd3).congr_deriv ?_
    have hpow1 : y ^ m = y ^ (m - 1) * y := by
      conv_lhs => rw [← Nat.sub_add_cancel hm]; rw [pow_succ]
    have hpow2 : y ^ (m + 1) = y ^ (m - 1) * y ^ 2 := by rw [pow_succ, hpow1]; ring
    have hsub2 : m + 2 - 1 = m + 1 := by omega
    simp only [Nat.add_sub_cancel, hsub2]
    dsimp only [g]; rw [hpow1, hpow2]; push_cast; ring
  have hderiv_fun : deriv (V3 m A B C) = fun y => y ^ (m - 1) * g y := by
    ext y; exact (hderiv1 y).deriv
  have hgderiv : HasDerivAt g (2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) x := by
    dsimp only [g]
    have h1 : HasDerivAt (fun _ : ℝ => (m : ℝ) * A) 0 x := hasDerivAt_const x _
    have h2 : HasDerivAt (fun y : ℝ => ((m : ℝ) + 1) * B * y) (((m : ℝ) + 1) * B * 1) x :=
      (hasDerivAt_id x).const_mul _
    have h3 : HasDerivAt (fun y : ℝ => ((m : ℝ) + 2) * C * y ^ 2)
        (((m : ℝ) + 2) * C * ((2 : ℕ) * x ^ (2 - 1))) x :=
      (hasDerivAt_pow 2 x).const_mul _
    refine ((h1.sub h2).add h3).congr_deriv ?_
    norm_num; ring
  have hderiv2 : HasDerivAt (deriv (V3 m A B C))
      (((m - 1 : ℕ) : ℝ) * x ^ (m - 1 - 1) * g x +
        x ^ (m - 1) * (2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B)) x := by
    rw [hderiv_fun]
    exact (hasDerivAt_pow (m - 1) x).mul hgderiv
  have hVpos : 0 < h.V x := by
    rw [hVeq]; unfold V3; exact mul_pos (pow_pos hx m) hP
  have hd1_zero : deriv h.V x = 0 := by
    rw [hVeq, hderiv_fun]; dsimp only [g] at hg0 ⊢; rw [hg0, mul_zero]
  have hd2_nonneg : 0 ≤ deriv (deriv h.V) x := by
    rw [hVeq, hderiv2.deriv]; dsimp only [g]; rw [hg0, mul_zero, zero_add]
    exact (mul_pos (pow_pos hx (m - 1)) hgp).le
  exact refined_ds_no_minimum h x hVpos hd1_zero hd2_nonneg

/-- T5b — Même violation en coordonnée canonique φ (x = exp(−s γ φ), γ > 0, s > 0), montrant
    l'invariance de l'obstruction par normalisation canonique du champ. -/
theorem window_violates_dSC_canonical (m : ℕ) (hm : 1 ≤ m) {A B C s γ c c' : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) (hs : 0 < s) (hγ : 0 < γ)
    (hc : 0 < c) (hc' : 0 < c')
    (hlo : 1 / 4 < A * C / B ^ 2) (hhi : A * C / B ^ 2 < upperEdge m) :
    ¬ ∃ h : RefinedDeSitterContract,
        h.V = (fun φ => V3 m A B C (Real.exp (-s * γ * φ))) ∧ h.c = c ∧ h.c' = c' := by
  have _ := And.intro hc hc'
  rintro ⟨h, hVeq, -, -⟩
  obtain ⟨x, hx, hg0, hP, hgp⟩ := (dS_window m hm hA hB hC).mpr ⟨hlo, hhi⟩
  set k := s * γ
  have hk : 0 < k := mul_pos hs hγ
  set φ₀ := -Real.log x / k
  have hexp0 : Real.exp (-s * γ * φ₀) = x := by
    have harg : -s * γ * φ₀ = Real.log x := by
      dsimp only [φ₀, k]; field_simp [hk.ne']
    rw [harg, Real.exp_log hx]
  let E : ℝ → ℝ := fun φ => Real.exp (-s * γ * φ)
  have hEderiv : ∀ φ : ℝ, HasDerivAt E (-k * E φ) φ := by
    intro φ
    dsimp only [E]
    have hlin : HasDerivAt (fun t : ℝ => -s * γ * t) (-s * γ * 1) φ :=
      (hasDerivAt_id φ).const_mul (-s * γ)
    refine ((Real.hasDerivAt_exp (-s * γ * φ)).comp φ hlin).congr_deriv ?_
    dsimp only [k]; ring
  let g : ℝ → ℝ := fun y => (m : ℝ) * A - ((m : ℝ) + 1) * B * y + ((m : ℝ) + 2) * C * y ^ 2
  have hV3deriv : ∀ y : ℝ, HasDerivAt (V3 m A B C) (y ^ (m - 1) * g y) y := by
    intro y
    have hEq : V3 m A B C = fun z => A * z ^ m - B * z ^ (m + 1) + C * z ^ (m + 2) := by
      ext z; unfold V3; ring
    rw [hEq]
    have hd1 := (hasDerivAt_pow m y).const_mul A
    have hd2 := (hasDerivAt_pow (m + 1) y).const_mul B
    have hd3 := (hasDerivAt_pow (m + 2) y).const_mul C
    refine ((hd1.sub hd2).add hd3).congr_deriv ?_
    have hpow1 : y ^ m = y ^ (m - 1) * y := by
      conv_lhs => rw [← Nat.sub_add_cancel hm]; rw [pow_succ]
    have hpow2 : y ^ (m + 1) = y ^ (m - 1) * y ^ 2 := by rw [pow_succ, hpow1]; ring
    have hsub2 : m + 2 - 1 = m + 1 := by omega
    simp only [Nat.add_sub_cancel, hsub2]
    dsimp only [g]; rw [hpow1, hpow2]; push_cast; ring
  have hcomp1 : ∀ φ : ℝ, HasDerivAt (fun t => V3 m A B C (E t))
      ((E φ ^ (m - 1) * g (E φ)) * (-k * E φ)) φ := fun φ =>
    (hV3deriv (E φ)).comp φ (hEderiv φ)
  have hderiv_fun : deriv (fun t => V3 m A B C (E t)) =
      fun φ => (-k * E φ ^ m) * g (E φ) := by
    ext φ
    rw [(hcomp1 φ).deriv]
    have hpow : E φ ^ m = E φ ^ (m - 1) * E φ := by
      conv_lhs => rw [← Nat.sub_add_cancel hm]; rw [pow_succ]
    rw [hpow]; ring
  have hgderiv_x : HasDerivAt g (2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) x := by
    dsimp only [g]
    have h1 : HasDerivAt (fun _ : ℝ => (m : ℝ) * A) 0 x := hasDerivAt_const x _
    have h2 : HasDerivAt (fun y : ℝ => ((m : ℝ) + 1) * B * y) (((m : ℝ) + 1) * B * 1) x :=
      (hasDerivAt_id x).const_mul _
    have h3 : HasDerivAt (fun y : ℝ => ((m : ℝ) + 2) * C * y ^ 2)
        (((m : ℝ) + 2) * C * ((2 : ℕ) * x ^ (2 - 1))) x :=
      (hasDerivAt_pow 2 x).const_mul _
    refine ((h1.sub h2).add h3).congr_deriv ?_
    norm_num; ring
  have hgcomp0 : HasDerivAt (fun φ => g (E φ))
      ((2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) * (-k * E φ₀)) φ₀ := by
    have hgx' : HasDerivAt g (2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) (E φ₀) := by
      simpa only [E, hexp0] using hgderiv_x
    exact hgx'.comp φ₀ (hEderiv φ₀)
  have hpre0 : HasDerivAt (fun φ => -k * E φ ^ m)
      (-k * ((m : ℝ) * E φ₀ ^ (m - 1) * (-k * E φ₀))) φ₀ := by
    exact (((hasDerivAt_pow m (E φ₀)).comp φ₀ (hEderiv φ₀)).const_mul (-k))
  have hcomp2 : HasDerivAt (deriv (fun t => V3 m A B C (E t)))
      ((-k * ((m : ℝ) * E φ₀ ^ (m - 1) * (-k * E φ₀))) * g (E φ₀) +
       (-k * E φ₀ ^ m) * ((2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) * (-k * E φ₀))) φ₀ := by
    rw [hderiv_fun]
    exact hpre0.mul hgcomp0
  have hVpos : 0 < h.V φ₀ := by
    rw [hVeq]; change 0 < V3 m A B C (E φ₀); rw [show E φ₀ = x from hexp0]
    unfold V3; exact mul_pos (pow_pos hx m) hP
  have hd1_zero : deriv h.V φ₀ = 0 := by
    rw [hVeq]; change deriv (fun t => V3 m A B C (E t)) φ₀ = 0
    rw [hderiv_fun]; dsimp only; rw [show E φ₀ = x from hexp0]; dsimp only [g] at hg0 ⊢; rw [hg0, mul_zero]
  have hd2_nonneg : 0 ≤ deriv (deriv h.V) φ₀ := by
    rw [hVeq]; change 0 ≤ deriv (deriv (fun t => V3 m A B C (E t))) φ₀
    rw [hcomp2.deriv, show E φ₀ = x from hexp0]
    dsimp only [g] at hg0 ⊢
    rw [hg0, mul_zero, zero_add]
    have hsimp : (-k * x ^ m) * ((2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) * (-k * x)) =
        k ^ 2 * x ^ (m + 1) * (2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) := by
      rw [pow_succ]; ring
    rw [hsimp]
    exact (mul_pos (mul_pos (sq_pos_of_pos hk) (pow_pos hx (m + 1))) hgp).le
  exact refined_ds_no_minimum h φ₀ hVpos hd1_zero hd2_nonneg

end SocrateAI.FrontierDS
