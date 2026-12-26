import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# Three-term de Sitter stabilization window (arXiv:2612.30255)

Portable module (no dependency on `OM5.*`; intended to compile identically under both
LeanMaster's toolchain `v4.34.0-rc2` and `bridges/ds-frontier`'s `v4.35.0`).

Formalizes the algebraic and local-minimum equivalences for the three-term potential
`V(x) = x^m (A - B x + C x^2)` (`x = ρ^(-s)`, `m = p/s`), the specializations to
Stage 2 (`m = 6`, upper edge `49/192`, eq. 4.23 of De Luca–Silverstein–Torroba) and
Stage 1 (`m = 3`, upper edge `4/15`), the Stage 1 perfect-square identity (eq. 1.1),
and the exact relative window width.
-/

namespace SocrateAI.FrontierDS

/-- Potentiel réduit : V(x) = x^m (A − B x + C x²), avec x = ρ^(−s), m = p/s. -/
noncomputable def V3 (m : ℕ) (A B C x : ℝ) : ℝ := x ^ m * (A - B * x + C * x ^ 2)

/-- Borne haute de la fenêtre. -/
noncomputable def upperEdge (m : ℕ) : ℝ := ((m : ℝ) + 1) ^ 2 / (4 * (m : ℝ) * ((m : ℝ) + 2))

/-- T1 — fenêtre algébrique. -/
theorem dS_window (m : ℕ) (hm : 1 ≤ m) {A B C : ℝ} (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) :
    (∃ x : ℝ, 0 < x ∧ (m : ℝ) * A - ((m : ℝ) + 1) * B * x + ((m : ℝ) + 2) * C * x ^ 2 = 0
        ∧ 0 < A - B * x + C * x ^ 2 ∧ 0 < 2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B)
    ↔ (1 / 4 < A * C / B ^ 2 ∧ A * C / B ^ 2 < upperEdge m) := by
  have _ := hA
  have hmR : (0 : ℝ) < (m : ℝ) := by exact_mod_cast (lt_of_lt_of_le Nat.zero_lt_one hm)
  have hm2 : (0 : ℝ) < (m : ℝ) + 2 := by linarith
  have hB2 : (0 : ℝ) < B ^ 2 := by positivity
  have hden : (0 : ℝ) < 4 * (m : ℝ) * ((m : ℝ) + 2) := by positivity
  constructor
  · rintro ⟨x, hx, hg0, hP, hgp⟩
    have hsq : (2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) ^ 2 =
        ((m : ℝ) + 1) ^ 2 * B ^ 2 - 4 * (m : ℝ) * ((m : ℝ) + 2) * A * C := by
      linear_combination 4 * ((m : ℝ) + 2) * C * hg0
    have hΔpos : 0 < ((m : ℝ) + 1) ^ 2 * B ^ 2 - 4 * (m : ℝ) * ((m : ℝ) + 2) * A * C := by
      rw [← hsq]; positivity
    have hupper : A * C / B ^ 2 < upperEdge m := by
      unfold upperEdge
      rw [div_lt_div_iff₀ hB2 hden]
      linarith
    have h2ABx : 0 < 2 * A - B * x := by
      have hcomb : ((m : ℝ) + 2) * (A - B * x + C * x ^ 2) -
          ((m : ℝ) * A - ((m : ℝ) + 1) * B * x + ((m : ℝ) + 2) * C * x ^ 2) = 2 * A - B * x := by
        ring
      have hmul : 0 < ((m : ℝ) + 2) * (A - B * x + C * x ^ 2) := mul_pos hm2 hP
      linarith
    have hlower : 1 / 4 < A * C / B ^ 2 := by
      rw [div_lt_div_iff₀ (by norm_num : (0 : ℝ) < 4) hB2]
      by_contra hle
      push Not at hle
      have h4AC : 4 * A * C ≤ B ^ 2 := by linarith
      have hΔge : B ^ 2 ≤ (2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) ^ 2 := by
        rw [hsq]
        have hdiff : ((m : ℝ) + 1) ^ 2 * B ^ 2 - 4 * (m : ℝ) * ((m : ℝ) + 2) * A * C - B ^ 2 =
            (m : ℝ) * ((m : ℝ) + 2) * (B ^ 2 - 4 * A * C) := by ring
        have hnn : 0 ≤ (m : ℝ) * ((m : ℝ) + 2) * (B ^ 2 - 4 * A * C) := by
          exact mul_nonneg (by positivity) (by linarith)
        linarith
      have hlin : B ≤ 2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B := by
        nlinarith
      have h2Cx : B ≤ 2 * C * x := by
        have htmp : ((m : ℝ) + 2) * B ≤ ((m : ℝ) + 2) * (2 * C * x) := by linarith
        exact le_of_mul_le_mul_left htmp hm2
      have hB2_le : B ^ 2 ≤ 2 * B * C * x := by nlinarith
      have h2BCx_lt : 2 * B * C * x < 4 * A * C := by nlinarith
      linarith
    exact ⟨hlower, hupper⟩
  · rintro ⟨hlo, hhi⟩
    unfold upperEdge at hhi
    have h4AC : B ^ 2 < 4 * A * C := by
      rw [div_lt_div_iff₀ (by norm_num : (0 : ℝ) < 4) hB2] at hlo
      linarith
    have hΔpos : 0 < ((m : ℝ) + 1) ^ 2 * B ^ 2 - 4 * (m : ℝ) * ((m : ℝ) + 2) * A * C := by
      rw [div_lt_div_iff₀ hB2 hden] at hhi
      linarith
    set Δ := ((m : ℝ) + 1) ^ 2 * B ^ 2 - 4 * (m : ℝ) * ((m : ℝ) + 2) * A * C
    have hsqrt_pos : 0 < Real.sqrt Δ := Real.sqrt_pos.mpr hΔpos
    have hΔ_lt : Δ < B ^ 2 := by
      have hdiff : Δ - B ^ 2 = (m : ℝ) * ((m : ℝ) + 2) * (B ^ 2 - 4 * A * C) := by
        dsimp only [Δ]; ring
      have hneg : (m : ℝ) * ((m : ℝ) + 2) * (B ^ 2 - 4 * A * C) < 0 := by
        exact mul_neg_of_pos_of_neg (by positivity) (by linarith)
      linarith
    have hsqrt_lt : Real.sqrt Δ < B := by
      rw [Real.sqrt_lt' hB]
      exact hΔ_lt
    set d := 2 * ((m : ℝ) + 2) * C
    have hd : 0 < d := by positivity
    set x := (((m : ℝ) + 1) * B + Real.sqrt Δ) / d
    refine ⟨x, ?_, ?_, ?_, ?_⟩
    · positivity
    · have hsqΔ : Real.sqrt Δ ^ 2 = Δ := Real.sq_sqrt hΔpos.le
      dsimp only [x, d]
      field_simp [hm2.ne', hC.ne']
      linear_combination hsqΔ
    · have hBx : B * x < 2 * A := by
        have hnum : (((m : ℝ) + 1) * B + Real.sqrt Δ) * B < ((m : ℝ) + 2) * B ^ 2 := by
          nlinarith
        have hstep1 : B * x < B ^ 2 / (2 * C) := by
          dsimp only [x, d]
          rw [mul_div_assoc', div_lt_div_iff₀ (by positivity) (by positivity)]
          nlinarith
        have hstep2 : B ^ 2 / (2 * C) < 2 * A := by
          rw [div_lt_iff₀ (by positivity)]
          linarith
        linarith
      have hgx : (m : ℝ) * A - ((m : ℝ) + 1) * B * x + ((m : ℝ) + 2) * C * x ^ 2 = 0 := by
        have hsqΔ : Real.sqrt Δ ^ 2 = Δ := Real.sq_sqrt hΔpos.le
        dsimp only [x, d]
        field_simp [hm2.ne', hC.ne']
        linear_combination hsqΔ
      have hcomb : ((m : ℝ) + 2) * (A - B * x + C * x ^ 2) = 2 * A - B * x := by
        linear_combination hgx
      nlinarith
    · have hlin : 2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B = Real.sqrt Δ := by
        dsimp only [x, d]
        field_simp [hm2.ne', hC.ne']
        ring
      rw [hlin]
      exact hsqrt_pos

/-- T1′ — forme par minimum local. -/
theorem dS_window_isLocalMin (m : ℕ) (hm : 1 ≤ m) {A B C : ℝ} (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) :
    (∃ x : ℝ, 0 < x ∧ IsLocalMin (V3 m A B C) x ∧ 0 < V3 m A B C x)
    ↔ (1 / 4 < A * C / B ^ 2 ∧ A * C / B ^ 2 < upperEdge m) := by
  have hmR : (0 : ℝ) < (m : ℝ) := by exact_mod_cast (lt_of_lt_of_le Nat.zero_lt_one hm)
  have hm2 : (0 : ℝ) < (m : ℝ) + 2 := by linarith
  let g : ℝ → ℝ := fun y => (m : ℝ) * A - ((m : ℝ) + 1) * B * y + ((m : ℝ) + 2) * C * y ^ 2
  have hderiv : ∀ y : ℝ, HasDerivAt (V3 m A B C) (y ^ (m - 1) * g y) y := by
    intro y
    have hVeq : V3 m A B C = fun z => A * z ^ m - B * z ^ (m + 1) + C * z ^ (m + 2) := by
      ext z; unfold V3; ring
    rw [hVeq]
    have hd1 : HasDerivAt (fun z : ℝ => A * z ^ m) (A * ((m : ℝ) * y ^ (m - 1))) y :=
      (hasDerivAt_pow m y).const_mul A
    have hd2 : HasDerivAt (fun z : ℝ => B * z ^ (m + 1)) (B * (((m + 1 : ℕ) : ℝ) * y ^ m)) y :=
      (hasDerivAt_pow (m + 1) y).const_mul B
    have hd3 : HasDerivAt (fun z : ℝ => C * z ^ (m + 2)) (C * (((m + 2 : ℕ) : ℝ) * y ^ (m + 1))) y :=
      (hasDerivAt_pow (m + 2) y).const_mul C
    refine ((hd1.sub hd2).add hd3).congr_deriv ?_
    have hpow1 : y ^ m = y ^ (m - 1) * y := by
      conv_lhs => rw [← Nat.sub_add_cancel hm]
      rw [pow_succ]
    have hpow2 : y ^ (m + 1) = y ^ (m - 1) * y ^ 2 := by
      rw [pow_succ, hpow1]; ring
    dsimp only [g]
    rw [hpow1, hpow2]
    push_cast
    ring
  rw [← dS_window m hm hA hB hC]
  constructor
  · rintro ⟨x, hx, hmin, hVpos⟩
    have hg0 : g x = 0 := by
      have hz := hmin.hasDerivAt_eq_zero (hderiv x)
      have hxp : (0 : ℝ) < x ^ (m - 1) := pow_pos hx (m - 1)
      exact (mul_eq_zero.mp hz).resolve_left hxp.ne'
    have hP : 0 < A - B * x + C * x ^ 2 := by
      unfold V3 at hVpos
      have hxm : (0 : ℝ) < x ^ m := pow_pos hx m
      nlinarith
    set M := 2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B
    have hgp : 0 < M := by
      by_contra hM
      push Not at hM
      have hgfac : ∀ y : ℝ, g y = (y - x) * (M + ((m : ℝ) + 2) * C * (y - x)) := by
        intro y; dsimp only [g, M]; linear_combination hg0
      rcases lt_or_eq_of_le hM with hMlt | hMeq
      · -- M < 0: V3 strictly decreases to the right of x
        set δ := min (x / 2) ((-M) / (2 * ((m : ℝ) + 2) * C))
        have hδ : 0 < δ := lt_min (by linarith) (div_pos (by linarith) (by positivity))
        have hev : ∀ᶠ y in nhds x, V3 m A B C x ≤ V3 m A B C y := hmin
        rw [Metric.eventually_nhds_iff] at hev
        obtain ⟨ε, hε, hball⟩ := hev
        set r := min δ (ε / 2)
        have hr : 0 < r := lt_min hδ (by linarith)
        set y := x + r
        have hxy : x < y := by linarith
        have hVy : V3 m A B C x ≤ V3 m A B C y := by
          apply hball
          rw [Real.dist_eq, abs_lt]
          have : r ≤ ε / 2 := min_le_right _ _
          constructor <;> linarith
        have hcont : ContinuousOn (V3 m A B C) (Set.Icc x y) :=
          fun z _ => (hderiv z).continuousAt.continuousWithinAt
        have hdiff : ∀ z ∈ Set.Ioo x y, HasDerivAt (V3 m A B C) (z ^ (m - 1) * g z) z :=
          fun z _ => hderiv z
        obtain ⟨c, ⟨hxc, hcy⟩, hslope⟩ := exists_hasDerivAt_eq_slope (V3 m A B C)
          (fun z => z ^ (m - 1) * g z) hxy hcont hdiff
        have hslope_nn : 0 ≤ c ^ (m - 1) * g c := by
          rw [hslope]
          exact div_nonneg (by linarith) (by linarith)
        have hc_pos : 0 < c := by linarith
        have hcr : c - x < (-M) / (2 * ((m : ℝ) + 2) * C) := by
          have h1 : r ≤ δ := min_le_left _ _
          have h2 : δ ≤ (-M) / (2 * ((m : ℝ) + 2) * C) := min_le_right _ _
          linarith
        have hfac_neg : M + ((m : ℝ) + 2) * C * (c - x) < 0 := by
          have hmul : ((m : ℝ) + 2) * C * (c - x) < (-M) / 2 := by
            have := (lt_div_iff₀ (by positivity : (0 : ℝ) < 2 * ((m : ℝ) + 2) * C)).mp hcr
            linarith
          linarith
        have hgc_neg : g c < 0 := by
          rw [hgfac c]
          exact mul_neg_of_pos_of_neg (by linarith) hfac_neg
        have hder_neg : c ^ (m - 1) * g c < 0 := mul_neg_of_pos_of_neg (pow_pos hc_pos _) hgc_neg
        linarith
      · -- M = 0: V3 strictly increases on (0, x], contradicting local min at x
        have hev : ∀ᶠ y in nhds x, V3 m A B C x ≤ V3 m A B C y := hmin
        rw [Metric.eventually_nhds_iff] at hev
        obtain ⟨ε, hε, hball⟩ := hev
        set r := min (x / 2) (ε / 2)
        have hr : 0 < r := lt_min (by linarith) (by linarith)
        set y := x - r
        have hyx : y < x := by linarith
        have hy_pos : 0 < y := by
          have : r ≤ x / 2 := min_le_left _ _
          linarith
        have hVy : V3 m A B C x ≤ V3 m A B C y := by
          apply hball
          rw [Real.dist_eq, abs_lt]
          have : r ≤ ε / 2 := min_le_right _ _
          constructor <;> linarith
        have hcont : ContinuousOn (V3 m A B C) (Set.Icc y x) :=
          fun z _ => (hderiv z).continuousAt.continuousWithinAt
        have hdiff : ∀ z ∈ Set.Ioo y x, HasDerivAt (V3 m A B C) (z ^ (m - 1) * g z) z :=
          fun z _ => hderiv z
        obtain ⟨c, ⟨hyc, hcx⟩, hslope⟩ := exists_hasDerivAt_eq_slope (V3 m A B C)
          (fun z => z ^ (m - 1) * g z) hyx hcont hdiff
        have hslope_np : c ^ (m - 1) * g c ≤ 0 := by
          rw [hslope]
          exact div_nonpos_of_nonpos_of_nonneg (by linarith) (by linarith)
        have hc_pos : 0 < c := by linarith
        have hgc_pos : 0 < g c := by
          rw [hgfac c, hMeq, zero_add]
          have hsq : 0 < (c - x) ^ 2 := sq_pos_of_ne_zero (by linarith)
          have : (c - x) * (((m : ℝ) + 2) * C * (c - x)) = ((m : ℝ) + 2) * C * (c - x) ^ 2 := by ring
          rw [this]
          positivity
        have hder_pos : 0 < c ^ (m - 1) * g c := mul_pos (pow_pos hc_pos _) hgc_pos
        linarith
    exact ⟨x, hx, hg0, hP, hgp⟩
  · rintro ⟨x, hx, hg0, hP, hgp⟩
    refine ⟨x, hx, ?_, ?_⟩
    · set M := 2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B
      have hgfac : ∀ y : ℝ, g y = (y - x) * (M + ((m : ℝ) + 2) * C * (y - x)) := by
        intro y; dsimp only [g, M]; linear_combination hg0
      set δ := min (x / 2) (M / (2 * ((m : ℝ) + 2) * C))
      have hδ : 0 < δ := lt_min (by linarith) (div_pos hgp (by positivity))
      have hsign : ∀ y ∈ Set.Ioo (x - δ) (x + δ),
          0 < y ∧ 0 < M + ((m : ℝ) + 2) * C * (y - x) := by
        intro y ⟨h1, h2⟩
        have hδx : δ ≤ x / 2 := min_le_left _ _
        have hδM : δ ≤ M / (2 * ((m : ℝ) + 2) * C) := min_le_right _ _
        refine ⟨by linarith, ?_⟩
        have hmul : -M / 2 < ((m : ℝ) + 2) * C * (y - x) := by
          have h3 : (-M) / (2 * ((m : ℝ) + 2) * C) < y - x := by
            rw [neg_div]; linarith
          have h4 := (div_lt_iff₀ (by positivity : (0 : ℝ) < 2 * ((m : ℝ) + 2) * C)).mp h3
          linarith
        linarith
      have hmem : Set.Ioo (x - δ) (x + δ) ∈ nhds x := Ioo_mem_nhds (by linarith) (by linarith)
      refine Filter.eventually_of_mem hmem ?_
      intro y hy
      rcases lt_trichotomy y x with hyx | rfl | hxy
      · have hcont : ContinuousOn (V3 m A B C) (Set.Icc y x) :=
          fun z _ => (hderiv z).continuousAt.continuousWithinAt
        have hdiff : ∀ z ∈ Set.Ioo y x, HasDerivAt (V3 m A B C) (z ^ (m - 1) * g z) z :=
          fun z _ => hderiv z
        obtain ⟨c, ⟨hyc, hcx⟩, hslope⟩ := exists_hasDerivAt_eq_slope (V3 m A B C)
          (fun z => z ^ (m - 1) * g z) hyx hcont hdiff
        have hcin : c ∈ Set.Ioo (x - δ) (x + δ) := ⟨by linarith [hy.1], by linarith⟩
        obtain ⟨hcpos, hfacpos⟩ := hsign c hcin
        have hgc : g c ≤ 0 := by
          rw [hgfac c]
          exact mul_nonpos_of_nonpos_of_nonneg (by linarith) hfacpos.le
        have hder : c ^ (m - 1) * g c ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (pow_nonneg hcpos.le _) hgc
        rw [hslope, div_le_iff₀ (by linarith : 0 < x - y)] at hder
        linarith
      · exact le_rfl
      · have hcont : ContinuousOn (V3 m A B C) (Set.Icc x y) :=
          fun z _ => (hderiv z).continuousAt.continuousWithinAt
        have hdiff : ∀ z ∈ Set.Ioo x y, HasDerivAt (V3 m A B C) (z ^ (m - 1) * g z) z :=
          fun z _ => hderiv z
        obtain ⟨c, ⟨hxc, hcy⟩, hslope⟩ := exists_hasDerivAt_eq_slope (V3 m A B C)
          (fun z => z ^ (m - 1) * g z) hxy hcont hdiff
        have hcin : c ∈ Set.Ioo (x - δ) (x + δ) := ⟨by linarith, by linarith [hy.2]⟩
        obtain ⟨hcpos, hfacpos⟩ := hsign c hcin
        have hgc : 0 ≤ g c := by
          rw [hgfac c]
          exact mul_nonneg (by linarith) hfacpos.le
        have hder : 0 ≤ c ^ (m - 1) * g c := mul_nonneg (pow_nonneg hcpos.le _) hgc
        rw [hslope, le_div_iff₀ (by linarith : 0 < y - x)] at hder
        linarith
    · unfold V3
      exact mul_pos (pow_pos hx m) hP

/-- Borne haute à l'étage 2 (m = 6) : 49/192. -/
theorem upperEdge_six : upperEdge 6 = 49 / 192 := by
  unfold upperEdge
  norm_num

/-- Borne haute à l'étage 1 (m = 3) : 4/15. -/
theorem upperEdge_three : upperEdge 3 = 4 / 15 := by
  unfold upperEdge
  norm_num

/-- T2a — spécialisation étage 2 (m = 6, éq. 4.23 de arXiv:2612.30255). -/
theorem dS_window_tier2 {A B C : ℝ} (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) :
    (∃ x : ℝ, 0 < x ∧ 6 * A - 7 * B * x + 8 * C * x ^ 2 = 0
        ∧ 0 < A - B * x + C * x ^ 2 ∧ 0 < 16 * C * x - 7 * B)
    ↔ (1 / 4 < A * C / B ^ 2 ∧ A * C / B ^ 2 < 49 / 192) := by
  have h := dS_window 6 (by norm_num) hA hB hC
  rw [upperEdge_six] at h
  norm_num at h
  convert h using 1
  constructor <;> rintro ⟨x, hx, h1, h2, h3⟩ <;> exact ⟨x, hx, by linarith, h2, by linarith⟩

/-- T2b — spécialisation étage 1 (m = 3, borne 4/15). -/
theorem dS_window_tier1 {A B C : ℝ} (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) :
    (∃ x : ℝ, 0 < x ∧ 3 * A - 4 * B * x + 5 * C * x ^ 2 = 0
        ∧ 0 < A - B * x + C * x ^ 2 ∧ 0 < 10 * C * x - 4 * B)
    ↔ (1 / 4 < A * C / B ^ 2 ∧ A * C / B ^ 2 < 4 / 15) := by
  have h := dS_window 3 (by norm_num) hA hB hC
  rw [upperEdge_three] at h
  norm_num at h
  convert h using 1
  constructor <;> rintro ⟨x, hx, h1, h2, h3⟩ <;> exact ⟨x, hx, by linarith, h2, by linarith⟩

/-- T3a — étage 1 de l'article, identité du carré parfait, éq. (1.1). -/
theorem tier1_perfect_square {A B L : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B) (hL : 0 < L) :
    A / L ^ 9 - 2 * Real.sqrt (A * B) / L ^ 12 + B / L ^ 15
      = (1 / L ^ 7) * (Real.sqrt A / L - Real.sqrt B / L ^ 4) ^ 2 := by
  have hsqA : Real.sqrt A ^ 2 = A := Real.sq_sqrt hA
  have hsqB : Real.sqrt B ^ 2 = B := Real.sq_sqrt hB
  have hmul : Real.sqrt (A * B) = Real.sqrt A * Real.sqrt B := Real.sqrt_mul hA B
  rw [hmul]
  field_simp [hL.ne']
  linear_combination -hsqA * L ^ 6 - hsqB

/-- T3b — le carré parfait de l'étage 1 se situe exactement sur le bord Minkowski 1/4. -/
theorem tier1_on_minkowski_edge {A B : ℝ} (hA : 0 < A) (hB : 0 < B) :
    A * B / (2 * Real.sqrt (A * B)) ^ 2 = 1 / 4 := by
  have hAB : 0 < A * B := mul_pos hA hB
  have hsq : (2 * Real.sqrt (A * B)) ^ 2 = 4 * (A * B) := by
    rw [mul_pow, Real.sq_sqrt hAB.le]
    ring
  rw [hsq]
  field_simp [hAB.ne']

/-- T4 — largeur exacte de la fenêtre : upperEdge m − 1/4 = 1 / (4 m (m + 2)). -/
theorem window_width (m : ℕ) (hm : 1 ≤ m) :
    upperEdge m - 1 / 4 = 1 / (4 * (m : ℝ) * ((m : ℝ) + 2)) := by
  have hmR : (0 : ℝ) < (m : ℝ) := by exact_mod_cast (lt_of_lt_of_le Nat.zero_lt_one hm)
  have hm2 : (0 : ℝ) < (m : ℝ) + 2 := by linarith
  unfold upperEdge
  field_simp [hmR.ne', hm2.ne']
  ring

end SocrateAI.FrontierDS
