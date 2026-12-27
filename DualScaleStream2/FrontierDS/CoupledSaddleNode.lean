import DualScaleStream2.FrontierDS.Window

/-!
# Post-G5 Track B4: Coupled-Moduli Schur-Complement Saddle-Node Window Truncation

Responds to Claude Code V2 recommendation `reco_agy.md` §B.4 (`amcp-2471296408854e88`):
formalizes why off-radial moduli coupling (manifesting in 10D `OM5.Homogeneous` as a
saddle-node bifurcation at `ε_max ≈ 0.0125 < 1/48`) deterministically truncates the
upper edge of the three-term de Sitter window `1/4 < A C / B^2 < (m+1)^2 / (4 m (m+2))`.

Main kernel-checked theorems:
1. `block_hessian_2x2_pos_iff_schur`: exact Sylvester / Schur-complement positivity
   criterion for a coupled radial + transverse 2×2 Hessian.
2. `schur_coupled_window_iff`: exact equivalence (`↔`) for any `m ≥ 1` and dimensionless
   Schur softening threshold `σ ≥ 0`:
     `g'(x) > σ (m+1) B  ↔  1/4 < A C / B^2 < (1 - σ^2) * upperEdge m`.
3. `schur_eps_max_formula`: exact relative upper edge
     `ε_max(m, σ) = (1 - (m+1)^2 σ^2) / (m (m+2))`.
4. `schur_window_collapse`: complete window collapse whenever `σ ≥ 1 / (m+1)`
   (for Stage 2 `m = 6`, merely `σ ≥ 1/7 ≈ 14.3%`).
5. Exact Stage-2 rational landmarks (`σ = 0 → 49/192`, `σ = 5/49 → 99/392` and `ε = 1/98`,
   `σ = 1/7 → 1/4` collapse) plus explicit Lean non-vacuity and negative controls.
-/

namespace SocrateAI.FrontierDS

/-- Coupled upper edge under a dimensionless Schur-complement softening threshold `σ`. -/
noncomputable def schurUpperEdge (m : ℕ) (σ : ℝ) : ℝ :=
  (1 - σ ^ 2) * upperEdge m

/-- Relative upper edge `ε_max = 4 * r_max - 1` under Schur coupling `σ`. -/
noncomputable def schurEpsMax (m : ℕ) (σ : ℝ) : ℝ :=
  4 * schurUpperEdge m σ - 1

/-- Sylvester / Schur-complement positivity criterion for a coupled 2×2 Hessian. -/
theorem block_hessian_2x2_pos_iff_schur {a b c : ℝ} (hc : 0 < c) :
    (∀ u v : ℝ, (u ≠ 0 ∨ v ≠ 0) → 0 < a * u ^ 2 + 2 * b * u * v + c * v ^ 2)
    ↔ b ^ 2 / c < a := by
  have hident : ∀ u v : ℝ,
      a * u ^ 2 + 2 * b * u * v + c * v ^ 2 =
        (a - b ^ 2 / c) * u ^ 2 + c * (v + b / c * u) ^ 2 := by
    intro u v
    field_simp [hc.ne']
    ring
  constructor
  · intro hpos
    have h1 := hpos 1 (-b / c) (Or.inl one_ne_zero)
    have hval : a * (1 : ℝ) ^ 2 + 2 * b * 1 * (-b / c) + c * (-b / c) ^ 2 = a - b ^ 2 / c := by
      field_simp [hc.ne']
      ring
    linarith
  · intro hschur u v huv
    rw [hident u v]
    have hterm2 : 0 ≤ c * (v + b / c * u) ^ 2 := mul_nonneg hc.le (sq_nonneg _)
    rcases huv with hu | hv
    · have hu2 : 0 < u ^ 2 := sq_pos_of_ne_zero hu
      have hterm1 : 0 < (a - b ^ 2 / c) * u ^ 2 := mul_pos (by linarith) hu2
      linarith
    · by_cases hu : u = 0
      · subst hu
        have hv2 : 0 < v ^ 2 := sq_pos_of_ne_zero hv
        have h2pos : 0 < c * v ^ 2 := mul_pos hc hv2
        simp [h2pos]
      · have hu2 : 0 < u ^ 2 := sq_pos_of_ne_zero hu
        have hterm1 : 0 < (a - b ^ 2 / c) * u ^ 2 := mul_pos (by linarith) hu2
        linarith

/-- Master coupled saddle-node equivalence: enforcing radial curvature above the
    dimensionless Schur threshold `σ (m + 1) B` shrinks the exact de Sitter window
    to `(1/4, (1 - σ^2) * upperEdge m)`. -/
theorem schur_coupled_window_iff (m : ℕ) (hm : 1 ≤ m) {A B C σ : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) (hσ0 : 0 ≤ σ) :
    (∃ x : ℝ, 0 < x
        ∧ (m : ℝ) * A - ((m : ℝ) + 1) * B * x + ((m : ℝ) + 2) * C * x ^ 2 = 0
        ∧ 0 < A - B * x + C * x ^ 2
        ∧ σ * ((m : ℝ) + 1) * B < 2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B)
    ↔ (1 / 4 < A * C / B ^ 2 ∧ A * C / B ^ 2 < schurUpperEdge m σ) := by
  have hmR : (0 : ℝ) < (m : ℝ) := by exact_mod_cast (lt_of_lt_of_le Nat.zero_lt_one hm)
  have hm1 : (0 : ℝ) < (m : ℝ) + 1 := by linarith
  have hm2 : (0 : ℝ) < (m : ℝ) + 2 := by linarith
  have hB2 : (0 : ℝ) < B ^ 2 := by positivity
  have hden : (0 : ℝ) < 4 * (m : ℝ) * ((m : ℝ) + 2) := by positivity
  constructor
  · rintro ⟨x, hx, hg0, hP, hgpσ⟩
    have hσB_nn : 0 ≤ σ * ((m : ℝ) + 1) * B := by positivity
    have hgp0 : 0 < 2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B := lt_of_le_of_lt hσB_nn hgpσ
    have hlower : 1 / 4 < A * C / B ^ 2 :=
      ((dS_window m hm hA hB hC).mp ⟨x, hx, hg0, hP, hgp0⟩).1
    have hsq : (2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) ^ 2 =
        ((m : ℝ) + 1) ^ 2 * B ^ 2 - 4 * (m : ℝ) * ((m : ℝ) + 2) * A * C := by
      linear_combination 4 * ((m : ℝ) + 2) * C * hg0
    have hsq_gt : (σ * ((m : ℝ) + 1) * B) ^ 2 <
        (2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) ^ 2 := by
      nlinarith
    have h4AC_lt : 4 * (m : ℝ) * ((m : ℝ) + 2) * (A * C) <
        (1 - σ ^ 2) * ((m : ℝ) + 1) ^ 2 * B ^ 2 := by
      nlinarith [hsq, hsq_gt]
    have hupper : A * C / B ^ 2 < schurUpperEdge m σ := by
      unfold schurUpperEdge upperEdge
      rw [mul_div_assoc', div_lt_div_iff₀ hB2 hden]
      linarith
    exact ⟨hlower, hupper⟩
  · rintro ⟨hlo, hhi⟩
    have h4AC : B ^ 2 < 4 * A * C := by
      rw [div_lt_div_iff₀ (by norm_num : (0 : ℝ) < 4) hB2] at hlo
      linarith
    have hhi_exp : A * C * (4 * (m : ℝ) * ((m : ℝ) + 2)) <
        (1 - σ ^ 2) * ((m : ℝ) + 1) ^ 2 * B ^ 2 := by
      unfold schurUpperEdge upperEdge at hhi
      rw [mul_div_assoc', div_lt_div_iff₀ hB2 hden] at hhi
      linarith
    set Δ := ((m : ℝ) + 1) ^ 2 * B ^ 2 - 4 * (m : ℝ) * ((m : ℝ) + 2) * A * C
    have hΔ_gt_σ : (σ * ((m : ℝ) + 1) * B) ^ 2 < Δ := by
      dsimp only [Δ]; nlinarith
    have hΔpos : 0 < Δ := lt_of_le_of_lt (sq_nonneg _) hΔ_gt_σ
    have hΔ_lt : Δ < B ^ 2 := by
      have hdiff : Δ - B ^ 2 = (m : ℝ) * ((m : ℝ) + 2) * (B ^ 2 - 4 * A * C) := by
        dsimp only [Δ]; ring
      have hneg : (m : ℝ) * ((m : ℝ) + 2) * (B ^ 2 - 4 * A * C) < 0 :=
        mul_neg_of_pos_of_neg (by positivity) (by linarith)
      linarith
    have hsqrt_pos : 0 < Real.sqrt Δ := Real.sqrt_pos.mpr hΔpos
    have hsqrt_lt : Real.sqrt Δ < B := (Real.sqrt_lt' hB).mpr hΔ_lt
    have hsqrt_gt_σ : σ * ((m : ℝ) + 1) * B < Real.sqrt Δ := by
      have hσB_nn : 0 ≤ σ * ((m : ℝ) + 1) * B := by positivity
      have hsqΔ : Real.sqrt Δ ^ 2 = Δ := Real.sq_sqrt hΔpos.le
      nlinarith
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
    · have hval : 2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B = Real.sqrt Δ := by
        dsimp only [x, d]
        field_simp [hm2.ne', hC.ne']
        ring
      rw [hval]
      exact hsqrt_gt_σ

/-- Exact closed form of the relative coupled window upper edge `ε_max(m, σ)`. -/
theorem schur_eps_max_formula (m : ℕ) (hm : 1 ≤ m) (σ : ℝ) :
    schurEpsMax m σ = (1 - ((m : ℝ) + 1) ^ 2 * σ ^ 2) / ((m : ℝ) * ((m : ℝ) + 2)) := by
  have hmR : (0 : ℝ) < (m : ℝ) := by exact_mod_cast (lt_of_lt_of_le Nat.zero_lt_one hm)
  have hm2 : (0 : ℝ) < (m : ℝ) + 2 := by linarith
  unfold schurEpsMax schurUpperEdge upperEdge
  field_simp [hmR.ne', hm2.ne']
  ring

/-- Relative coordinate form (`ε = 4 A C / B^2 - 1`) of the coupled Schur window. -/
theorem schur_coupled_window_eps_iff (m : ℕ) (hm : 1 ≤ m) {A B C σ : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) (hσ0 : 0 ≤ σ) :
    (∃ x : ℝ, 0 < x
        ∧ (m : ℝ) * A - ((m : ℝ) + 1) * B * x + ((m : ℝ) + 2) * C * x ^ 2 = 0
        ∧ 0 < A - B * x + C * x ^ 2
        ∧ σ * ((m : ℝ) + 1) * B < 2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B)
    ↔ (0 < 4 * (A * C / B ^ 2) - 1 ∧ 4 * (A * C / B ^ 2) - 1 < schurEpsMax m σ) := by
  rw [schur_coupled_window_iff m hm hA hB hC hσ0]
  unfold schurEpsMax
  constructor <;> rintro ⟨h1, h2⟩ <;> constructor <;> linarith

/-- Exact collapse theorem: whenever `σ ≥ 1 / (m + 1)`, the coupled de Sitter window is empty. -/
theorem schur_window_collapse (m : ℕ) (hm : 1 ≤ m) {A B C σ : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hC : 0 < C) (hσ : 1 / ((m : ℝ) + 1) ≤ σ) :
    ¬ ∃ x : ℝ, 0 < x
        ∧ (m : ℝ) * A - ((m : ℝ) + 1) * B * x + ((m : ℝ) + 2) * C * x ^ 2 = 0
        ∧ 0 < A - B * x + C * x ^ 2
        ∧ σ * ((m : ℝ) + 1) * B < 2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B := by
  have hmR : (0 : ℝ) < (m : ℝ) := by exact_mod_cast (lt_of_lt_of_le Nat.zero_lt_one hm)
  have hm1 : (0 : ℝ) < (m : ℝ) + 1 := by linarith
  have hσ0 : 0 ≤ σ := le_trans (by positivity) hσ
  intro hex
  have hwin := (schur_coupled_window_eps_iff m hm hA hB hC hσ0).mp hex
  have heps_pos : 0 < schurEpsMax m σ := lt_trans hwin.1 hwin.2
  rw [schur_eps_max_formula m hm σ] at heps_pos
  have hprod : 1 ≤ ((m : ℝ) + 1) * σ := by
    have := mul_le_mul_of_nonneg_left hσ hm1.le
    rwa [mul_one_div_cancel hm1.ne'] at this
  have hsq : 1 ≤ ((m : ℝ) + 1) ^ 2 * σ ^ 2 := by
    nlinarith
  have hden : (0 : ℝ) < (m : ℝ) * ((m : ℝ) + 2) := by positivity
  have hle : (1 - ((m : ℝ) + 1) ^ 2 * σ ^ 2) / ((m : ℝ) * ((m : ℝ) + 2)) ≤ 0 :=
    div_nonpos_of_nonpos_of_nonneg (by linarith) hden.le
  linarith

/-- Stage-2 specialization at `σ = 0`: recovers the 1D radial edge `49/192` (`ε = 1/48`). -/
theorem schur_tier2_zero :
    schurUpperEdge 6 0 = 49 / 192 ∧ schurEpsMax 6 0 = 1 / 48 := by
  unfold schurEpsMax schurUpperEdge upperEdge
  norm_num

/-- Stage-2 specialization at `σ = 5/49`: exact pre-registered E4 half-window `99/392` (`ε = 1/98`). -/
theorem schur_tier2_half_window :
    schurUpperEdge 6 (5 / 49) = 99 / 392 ∧ schurEpsMax 6 (5 / 49) = 1 / 98 := by
  unfold schurEpsMax schurUpperEdge upperEdge
  norm_num

/-- Stage-2 specialization at `σ = 1/7`: exact collapse threshold `r = 1/4` (`ε = 0`). -/
theorem schur_tier2_collapse_edge :
    schurUpperEdge 6 (1 / 7) = 1 / 4 ∧ schurEpsMax 6 (1 / 7) = 0 := by
  unfold schurEpsMax schurUpperEdge upperEdge
  norm_num

/-- Non-vacuity witness: `A = 2511/10000, B = C = 1` survives coupled softening at `σ = 5/49`. -/
theorem ctl_schur_survives_interior :
    ∃ x : ℝ, 0 < x
      ∧ (6 : ℝ) * (2511 / 10000) - ((6 : ℝ) + 1) * 1 * x + ((6 : ℝ) + 2) * 1 * x ^ 2 = 0
      ∧ 0 < (2511 / 10000 : ℝ) - 1 * x + 1 * x ^ 2
      ∧ (5 / 49 : ℝ) * ((6 : ℝ) + 1) * 1 < 2 * ((6 : ℝ) + 2) * 1 * x - ((6 : ℝ) + 1) * 1 := by
  have hiff := schur_coupled_window_iff 6 (by decide)
    (A := 2511 / 10000) (B := 1) (C := 1) (σ := 5 / 49)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  apply hiff.mpr
  rw [schur_tier2_half_window.1]
  norm_num

/-- Coupled truncation witness: `A = 253/1000, B = C = 1` has a 1D radial dS minimum
    (`253/1000 < 49/192`), yet has NO coupled minimum at `σ = 5/49` (`253/1000 > 99/392`). -/
theorem ctl_schur_killed_by_coupling :
    (∃ x : ℝ, 0 < x
      ∧ (6 : ℝ) * (253 / 1000) - ((6 : ℝ) + 1) * 1 * x + ((6 : ℝ) + 2) * 1 * x ^ 2 = 0
      ∧ 0 < (253 / 1000 : ℝ) - 1 * x + 1 * x ^ 2
      ∧ 0 < 2 * ((6 : ℝ) + 2) * 1 * x - ((6 : ℝ) + 1) * 1)
    ∧ ¬ (∃ x : ℝ, 0 < x
      ∧ (6 : ℝ) * (253 / 1000) - ((6 : ℝ) + 1) * 1 * x + ((6 : ℝ) + 2) * 1 * x ^ 2 = 0
      ∧ 0 < (253 / 1000 : ℝ) - 1 * x + 1 * x ^ 2
      ∧ (5 / 49 : ℝ) * ((6 : ℝ) + 1) * 1 < 2 * ((6 : ℝ) + 2) * 1 * x - ((6 : ℝ) + 1) * 1) := by
  constructor
  · have h1d := dS_window 6 (by decide) (A := 253 / 1000) (B := 1) (C := 1)
      (by norm_num) (by norm_num) (by norm_num)
    apply h1d.mpr
    rw [upperEdge_six]
    norm_num
  · intro hex
    have hiff := schur_coupled_window_iff 6 (by decide)
      (A := 253 / 1000) (B := 1) (C := 1) (σ := 5 / 49)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    have hwin := hiff.mp hex
    rw [schur_tier2_half_window.1] at hwin
    norm_num at hwin

/-- Negative control: at `σ = 1/7`, even the interior witness `2511/10000` is eliminated. -/
theorem ctl_schur_collapse_witness :
    ¬ ∃ x : ℝ, 0 < x
      ∧ (6 : ℝ) * (2511 / 10000) - ((6 : ℝ) + 1) * 1 * x + ((6 : ℝ) + 2) * 1 * x ^ 2 = 0
      ∧ 0 < (2511 / 10000 : ℝ) - 1 * x + 1 * x ^ 2
      ∧ (1 / 7 : ℝ) * ((6 : ℝ) + 1) * 1 < 2 * ((6 : ℝ) + 2) * 1 * x - ((6 : ℝ) + 1) * 1 := by
  exact schur_window_collapse 6 (by decide)
    (A := 2511 / 10000) (B := 1) (C := 1) (σ := 1 / 7)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-- Negative control for Sylvester criterion: `a = 1, b = 2, c = 1` is indefinite (`b^2/c = 4 ≥ 1`). -/
theorem ctl_hessian_2x2_indefinite :
    ¬ (∀ u v : ℝ, (u ≠ 0 ∨ v ≠ 0) → 0 < (1 : ℝ) * u ^ 2 + 2 * (2 : ℝ) * u * v + (1 : ℝ) * v ^ 2) := by
  intro hpos
  have h := (block_hessian_2x2_pos_iff_schur (a := 1) (b := 2) (c := 1) (by norm_num)).mp hpos
  norm_num at h

end SocrateAI.FrontierDS
