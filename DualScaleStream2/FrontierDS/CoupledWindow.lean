import DualScaleStream2.FrontierDS.Window
import DualScaleStream2.FrontierDS.Controls
import DualScaleStream2.FrontierDS.DeSitterContract

/-!
# Gate G2: Coupled Double-Scale Form of the Three-Term de Sitter Window

Formalizes the coupled dual-scale factorization of `V3 m A B C x = x^m (A - B x + C x^2)`:
  `V3 m A B C x / x^(m + 1) = A / x + C * x - B`
and characterizes both window boundaries as **exact equivalences** (not vacuous implications):
- AM-GM bound `A / x + C * x ≥ 2 √(A C)` with equality iff `x = √(A / C)`;
- Lower (Minkowski) edge equivalence: `B = 2 √(A C) ↔ (∀ x > 0, 0 ≤ V3) ∧ (∃ x > 0, V3 = 0)`;
- Upper (merger) edge equivalence: `A C / B^2 = upperEdge m ↔ ∃ x > 0, g(x) = 0 ∧ g'(x) = 0`;
- Reuses `T1′` (`dS_window_isLocalMin`) and `T5` (`window_violates_dSC`) directly;
- Ships explicit numerical witnesses of non-vacuity for interior, lower edge, and upper edge.
-/

namespace SocrateAI.FrontierDS

/-- Coupled dual-scale factorization: `V(x) / x^(m + 1) = A / x + C x - B` for `x > 0`. -/
theorem coupled_decomp (m : ℕ) (A B C : ℝ) {x : ℝ} (hx : 0 < x) :
    V3 m A B C x / x ^ (m + 1) = A / x + C * x - B := by
  unfold V3
  rw [pow_succ]
  field_simp [hx.ne']
  ring

/-- Coupled AM-GM lower bound: `2 √(A C) ≤ A / x + C x` for `A, C, x > 0`. -/
theorem coupled_amgm {A C x : ℝ} (hA : 0 < A) (hC : 0 < C) (hx : 0 < x) :
    2 * Real.sqrt (A * C) ≤ A / x + C * x := by
  have hsq : 0 ≤ (Real.sqrt A - Real.sqrt C * x) ^ 2 := sq_nonneg _
  have hmul : Real.sqrt (A * C) = Real.sqrt A * Real.sqrt C := Real.sqrt_mul hA.le C
  have h1 : (Real.sqrt A - Real.sqrt C * x) ^ 2 = A - 2 * Real.sqrt (A * C) * x + C * x ^ 2 := by
    rw [hmul]
    have hAsq : Real.sqrt A ^ 2 = A := Real.sq_sqrt hA.le
    have hCsq : Real.sqrt C ^ 2 = C := Real.sq_sqrt hC.le
    nlinarith [hAsq, hCsq]
  have h2 : 2 * Real.sqrt (A * C) * x ≤ A + C * x ^ 2 := by linarith
  have h3 : (2 * Real.sqrt (A * C) * x) / x ≤ (A + C * x ^ 2) / x :=
    div_le_div_of_nonneg_right h2 hx.le
  have hL : (2 * Real.sqrt (A * C) * x) / x = 2 * Real.sqrt (A * C) := by field_simp [hx.ne']
  have hR : (A + C * x ^ 2) / x = A / x + C * x := by field_simp [hx.ne']
  linarith

/-- Exact equality characterization in the coupled AM-GM bound: equality iff `x = √(A / C)`. -/
theorem coupled_amgm_eq_iff {A C x : ℝ} (hA : 0 < A) (hC : 0 < C) (hx : 0 < x) :
    A / x + C * x = 2 * Real.sqrt (A * C) ↔ x = Real.sqrt (A / C) := by
  have hmul : Real.sqrt (A * C) = Real.sqrt A * Real.sqrt C := Real.sqrt_mul hA.le C
  have hdiv : Real.sqrt (A / C) = Real.sqrt A / Real.sqrt C := Real.sqrt_div hA.le C
  have hAsq : Real.sqrt A ^ 2 = A := Real.sq_sqrt hA.le
  have hCsq : Real.sqrt C ^ 2 = C := Real.sq_sqrt hC.le
  have hCpos : 0 < Real.sqrt C := Real.sqrt_pos.mpr hC
  have hident : (Real.sqrt A - Real.sqrt C * x) ^ 2 = (A / x + C * x - 2 * Real.sqrt (A * C)) * x := by
    rw [hmul]
    have hnum : (A / x + C * x - 2 * (Real.sqrt A * Real.sqrt C)) * x =
        A + C * x ^ 2 - 2 * (Real.sqrt A * Real.sqrt C) * x := by field_simp [hx.ne']
    rw [hnum]
    nlinarith [hAsq, hCsq]
  constructor
  · intro heq
    have hsq0 : (Real.sqrt A - Real.sqrt C * x) ^ 2 = 0 := by rw [hident, heq, sub_self, zero_mul]
    have hdiff0 : Real.sqrt A - Real.sqrt C * x = 0 := sq_eq_zero_iff.mp hsq0
    rw [hdiv, eq_div_iff hCpos.ne']
    linarith
  · intro hxeq
    have hdiff0 : Real.sqrt A - Real.sqrt C * x = 0 := by
      rw [hxeq, hdiv]
      field_simp [hCpos.ne']
      ring
    have hmul0 : (A / x + C * x - 2 * Real.sqrt (A * C)) * x = 0 := by
      rw [← hident, hdiff0, zero_pow (by decide)]
    have hsub0 : A / x + C * x - 2 * Real.sqrt (A * C) = 0 := (mul_eq_zero.mp hmul0).resolve_right hx.ne'
    linarith

/-- Strict positivity equivalence: `V3 > 0` on all `x > 0` iff `B < 2 √(A C)`. -/
theorem coupled_pos_iff (m : ℕ) {A B C : ℝ} (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) :
    (∀ x : ℝ, 0 < x → 0 < V3 m A B C x) ↔ B < 2 * Real.sqrt (A * C) := by
  have _ := hB
  constructor
  · intro hpos
    set x₀ := Real.sqrt (A / C)
    have hx₀ : 0 < x₀ := Real.sqrt_pos.mpr (div_pos hA hC)
    have hv : 0 < V3 m A B C x₀ := hpos x₀ hx₀
    have hd : 0 < V3 m A B C x₀ / x₀ ^ (m + 1) := div_pos hv (pow_pos hx₀ (m + 1))
    rw [coupled_decomp m A B C hx₀, (coupled_amgm_eq_iff hA hC hx₀).mpr rfl] at hd
    linarith
  · intro hBlt x hx
    have hge := coupled_amgm hA hC hx
    have hd : 0 < V3 m A B C x / x ^ (m + 1) := by
      rw [coupled_decomp m A B C hx]; linarith
    have hxp : 0 < x ^ (m + 1) := pow_pos hx (m + 1)
    have hmul := mul_pos hd hxp
    rwa [div_mul_cancel₀ _ hxp.ne'] at hmul

/-- Lower (Minkowski) edge equivalence: `V3 ≥ 0` on `x > 0` with a positive zero iff `B = 2 √(A C)`. -/
theorem coupled_lower_edge_iff (m : ℕ) {A B C : ℝ} (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) :
    ((∀ x : ℝ, 0 < x → 0 ≤ V3 m A B C x) ∧ (∃ x : ℝ, 0 < x ∧ V3 m A B C x = 0))
      ↔ B = 2 * Real.sqrt (A * C) := by
  have _ := hB
  constructor
  · rintro ⟨hnn, ⟨x, hx, hx0⟩⟩
    set x₀ := Real.sqrt (A / C)
    have hx₀ : 0 < x₀ := Real.sqrt_pos.mpr (div_pos hA hC)
    have hle : B ≤ 2 * Real.sqrt (A * C) := by
      have hv := hnn x₀ hx₀
      have hd : 0 ≤ V3 m A B C x₀ / x₀ ^ (m + 1) := div_nonneg hv (pow_pos hx₀ (m + 1)).le
      rw [coupled_decomp m A B C hx₀, (coupled_amgm_eq_iff hA hC hx₀).mpr rfl] at hd
      linarith
    have hge : 2 * Real.sqrt (A * C) ≤ B := by
      have hd : V3 m A B C x / x ^ (m + 1) = 0 := by rw [hx0, zero_div]
      rw [coupled_decomp m A B C hx] at hd
      have ham := coupled_amgm hA hC hx
      linarith
    linarith
  · intro hBeq
    constructor
    · intro x hx
      have ham := coupled_amgm hA hC hx
      have hd : 0 ≤ V3 m A B C x / x ^ (m + 1) := by rw [coupled_decomp m A B C hx]; linarith
      have hxp : 0 < x ^ (m + 1) := pow_pos hx (m + 1)
      have hmul := mul_nonneg hd hxp.le
      rwa [div_mul_cancel₀ _ hxp.ne'] at hmul
    · set x₀ := Real.sqrt (A / C)
      have hx₀ : 0 < x₀ := Real.sqrt_pos.mpr (div_pos hA hC)
      refine ⟨x₀, hx₀, ?_⟩
      have hd : V3 m A B C x₀ / x₀ ^ (m + 1) = 0 := by
        rw [coupled_decomp m A B C hx₀, (coupled_amgm_eq_iff hA hC hx₀).mpr rfl, hBeq, sub_self]
      have hxp : x₀ ^ (m + 1) ≠ 0 := (pow_pos hx₀ (m + 1)).ne'
      exact (div_eq_zero_iff.mp hd).resolve_right hxp

/-- Equivalence between the coupled lower-edge form (`B < / = 2 √(AC)`) and ratio form (`1/4 < / = AC/B²`). -/
theorem coupled_lower_edge_ratio_iff {A B C : ℝ} (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) :
    (B < 2 * Real.sqrt (A * C) ↔ 1 / 4 < A * C / B ^ 2)
      ∧ (B = 2 * Real.sqrt (A * C) ↔ A * C / B ^ 2 = 1 / 4) := by
  have hAC : 0 < A * C := mul_pos hA hC
  have hs_sq : Real.sqrt (A * C) ^ 2 = A * C := Real.sq_sqrt hAC.le
  have hs_pos : 0 < Real.sqrt (A * C) := Real.sqrt_pos.mpr hAC
  have hB2 : 0 < B ^ 2 := by positivity
  constructor
  · rw [div_lt_div_iff₀ (by norm_num : (0 : ℝ) < 4) hB2]
    constructor
    · intro h; nlinarith [hs_sq, hs_pos, hB]
    · intro h; nlinarith [hs_sq, hs_pos, hB]
  · rw [div_eq_div_iff hB2.ne' (by norm_num : (4 : ℝ) ≠ 0)]
    constructor
    · intro h; nlinarith [hs_sq, hs_pos, hB]
    · intro h; nlinarith [hs_sq, hs_pos, hB]

/-- Upper (merger) edge equivalence: degenerate positive critical point iff `A C / B² = upperEdge m`. -/
theorem coupled_upper_edge_iff (m : ℕ) (hm : 1 ≤ m) {A B C : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) :
    (∃ x : ℝ, 0 < x
        ∧ (m : ℝ) * A - ((m : ℝ) + 1) * B * x + ((m : ℝ) + 2) * C * x ^ 2 = 0
        ∧ 2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B = 0)
      ↔ A * C / B ^ 2 = upperEdge m := by
  have _ := hA
  have hmR : (0 : ℝ) < (m : ℝ) := by exact_mod_cast (lt_of_lt_of_le Nat.zero_lt_one hm)
  have hm1 : (0 : ℝ) < (m : ℝ) + 1 := by linarith
  have hm2 : (0 : ℝ) < (m : ℝ) + 2 := by linarith
  have hB2 : (0 : ℝ) < B ^ 2 := by positivity
  have hden : (0 : ℝ) < 4 * (m : ℝ) * ((m : ℝ) + 2) := by positivity
  unfold upperEdge
  rw [div_eq_div_iff hB2.ne' hden.ne']
  constructor
  · rintro ⟨x, _, hg0, hgp0⟩
    have hsq : (2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) ^ 2 =
        ((m : ℝ) + 1) ^ 2 * B ^ 2 - 4 * (m : ℝ) * ((m : ℝ) + 2) * A * C := by
      linear_combination 4 * ((m : ℝ) + 2) * C * hg0
    rw [hgp0] at hsq
    linarith
  · intro heq
    set x := ((m : ℝ) + 1) * B / (2 * ((m : ℝ) + 2) * C)
    have hdx : 2 * ((m : ℝ) + 2) * C ≠ 0 := by positivity
    refine ⟨x, by dsimp only [x]; positivity, ?_, ?_⟩
    · dsimp only [x]
      field_simp [hdx]
      linarith
    · dsimp only [x]
      field_simp [hdx]
      ring

/-- Coupled window equivalence (reusing `T1′` `dS_window_isLocalMin`): positive local minimum iff
    `B < 2 √(A C)` and `A C / B² < upperEdge m`. -/
theorem coupled_window_iff (m : ℕ) (hm : 1 ≤ m) {A B C : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) :
    (∃ x : ℝ, 0 < x ∧ IsLocalMin (V3 m A B C) x ∧ 0 < V3 m A B C x)
      ↔ (B < 2 * Real.sqrt (A * C) ∧ A * C / B ^ 2 < upperEdge m) := by
  rw [dS_window_isLocalMin m hm hA hB hC, (coupled_lower_edge_ratio_iff hA hB hC).1]

/-- Coupled de Sitter contract violation (reusing `T5` `window_violates_dSC`). -/
theorem coupled_window_violates_dSC (m : ℕ) (hm : 1 ≤ m) {A B C c c' : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) (hc : 0 < c) (hc' : 0 < c')
    (hlo : B < 2 * Real.sqrt (A * C)) (hhi : A * C / B ^ 2 < upperEdge m) :
    ¬ ∃ h : RefinedDeSitterContract, h.V = V3 m A B C ∧ h.c = c ∧ h.c' = c' := by
  exact window_violates_dSC m hm hA hB hC hc hc'
    ((coupled_lower_edge_ratio_iff hA hB hC).1.mp hlo) hhi

/-- Non-vacuity witness (interior of Stage 2 window: `m = 6, A = 2511/10000, B = 1, C = 1`). -/
theorem ctl_coupled_witness_interior :
    ∃ x : ℝ, 0 < x ∧ IsLocalMin (V3 6 (2511 / 10000) 1 1) x ∧ 0 < V3 6 (2511 / 10000) 1 1 x := by
  rw [dS_window_isLocalMin 6 (by norm_num) (by norm_num) (by norm_num) (by norm_num), upperEdge_six]
  norm_num

/-- Non-vacuity and negative control at Minkowski lower edge (`m = 6, A = 1, B = 2, C = 1`). -/
theorem ctl_coupled_witness_lower_edge :
    (∀ x : ℝ, 0 < x → 0 ≤ V3 6 1 2 1 x)
      ∧ (∃ x : ℝ, 0 < x ∧ V3 6 1 2 1 x = 0)
      ∧ ¬ (∃ x : ℝ, 0 < x ∧ IsLocalMin (V3 6 1 2 1) x ∧ 0 < V3 6 1 2 1 x) := by
  have hedge : ((∀ x : ℝ, 0 < x → 0 ≤ V3 6 1 2 1 x) ∧ (∃ x : ℝ, 0 < x ∧ V3 6 1 2 1 x = 0)) := by
    rw [coupled_lower_edge_iff 6 (by norm_num) (by norm_num) (by norm_num)]
    norm_num
  refine ⟨hedge.1, hedge.2, ?_⟩
  rw [dS_window_isLocalMin 6 (by norm_num) (by norm_num) (by norm_num) (by norm_num)]
  intro ⟨hlo, _⟩
  norm_num at hlo

/-- Non-vacuity and negative control at merger upper edge (`m = 6, A = 49, B = 192, C = 192`). -/
theorem ctl_coupled_witness_upper_edge :
    (49 : ℝ) * 192 / (192 : ℝ) ^ 2 = upperEdge 6
      ∧ ¬ (∃ x : ℝ, 0 < x ∧ IsLocalMin (V3 6 49 192 192) x ∧ 0 < V3 6 49 192 192 x) := by
  rw [upperEdge_six]
  refine ⟨by norm_num, ?_⟩
  rw [dS_window_isLocalMin 6 (by norm_num) (by norm_num) (by norm_num) (by norm_num), upperEdge_six]
  intro ⟨_, hhi⟩
  norm_num at hhi

end SocrateAI.FrontierDS
