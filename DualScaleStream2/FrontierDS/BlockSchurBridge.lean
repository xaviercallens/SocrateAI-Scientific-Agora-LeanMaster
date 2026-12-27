import DualScaleStream2.FrontierDS.CoupledSaddleNode
import Mathlib.Data.Matrix.Mul
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

/-!
# Post-G5 Rung R4: Arbitrary-Dimension `(1 + n)` Block-Hessian Schur-Complement Bridge

Lifts `CoupledSaddleNode.lean` (`2×2` Sylvester criterion) to an arbitrary finite transverse
moduli dimension `n : ℕ` (including `n = 9` for the full 10-dimensional moduli space of
`OM5.Homogeneous`: 1 radial direction + 9 transverse lengths/shears).

Main kernel-checked theorems:
1. `block_schur_quadratic_identity`: exact completing-the-square identity for the `(1 + n)`
   block quadratic form `a u² + 2 u (w · v) + v · (H_⊥ v)` when `H_⊥ᵀ = H_⊥` and `H_⊥ w_⊥ = w`.
2. `block_schur_pos_iff`: strict positive-definiteness of the `(1 + n)` coupled Hessian is
   equivalent (`↔`) to the Schur-complement inequality `w · w_⊥ < a` when `H_⊥ ≻ 0`.
3. `block_schur_pos_iff_inv`: matrix-inverse corollary using `H_⊥⁻¹ *ᵥ w` for `IsUnit H_⊥.det`.
4. `schur_shift_nonneg` & `schur_shift_pos_of_ne_zero`: any non-zero off-radial coupling
   strictly lowers the effective radial curvature (`0 < w · w_⊥`).
5. `schur_window_antitone` & `schur_window_strict_anti`: exact monotonicity of `schurUpperEdge`
   and `schurEpsMax` in the Schur softening parameter `σ ≥ 0`.
6. `block_schur_coupled_window_iff`: full `(1 + n)`-dimensional coupled Hessian positivity at
   a positive radial stationary point is equivalent (`↔`) to the truncated de Sitter window
   `1/4 < A C / B² < schurUpperEdge m ((w · w_⊥) / ((m + 1) B))`.
7. `block_schur_10d_om5_specialization`: specialization to `(1 + 9) = 10` moduli and Stage 2
   (`m = 6`, 1D edge `49/192`).
8. Mandatory negative controls (`ctl_block_schur_fails_at_equality`,
   `ctl_nonzero_coupling_strictly_shrinks_10d`, `ctl_strong_coupling_collapses_10d`).
-/

namespace SocrateAI.FrontierDS

open Matrix

/-- Quadratic form of the `(1 + n) × (1 + n)` block Hessian `[[a, wᵀ], [w, Hperp]]`
    evaluated on a radial perturbation `u : ℝ` and transverse perturbation `v : Fin n → ℝ`. -/
def blockQuad {n : ℕ} (a : ℝ) (w : Fin n → ℝ) (Hperp : Matrix (Fin n) (Fin n) ℝ)
    (u : ℝ) (v : Fin n → ℝ) : ℝ :=
  a * u ^ 2 + 2 * u * (w ⬝ᵥ v) + v ⬝ᵥ (Hperp *ᵥ v)

/-- Exact `(1 + n)`-dimensional completing-the-square identity for a symmetric transverse
    Hessian `Hperp` and coupling vector `w = Hperp *ᵥ wperp`. -/
theorem block_schur_quadratic_identity {n : ℕ} (a : ℝ) (w wperp : Fin n → ℝ)
    (Hperp : Matrix (Fin n) (Fin n) ℝ)
    (hSym : Hperpᵀ = Hperp) (hSol : Hperp *ᵥ wperp = w)
    (u : ℝ) (v : Fin n → ℝ) :
    blockQuad a w Hperp u v =
      (a - w ⬝ᵥ wperp) * u ^ 2 + (v + u • wperp) ⬝ᵥ (Hperp *ᵥ (v + u • wperp)) := by
  have hcross : wperp ⬝ᵥ (Hperp *ᵥ v) = w ⬝ᵥ v := by
    rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, hSym, hSol]
  rw [Matrix.mulVec_add, Matrix.mulVec_smul, hSol]
  rw [add_dotProduct, dotProduct_add, dotProduct_add]
  rw [dotProduct_smul, smul_dotProduct, smul_dotProduct, dotProduct_smul]
  simp only [smul_eq_mul, hcross, dotProduct_comm v w, dotProduct_comm wperp w]
  unfold blockQuad
  ring

/-- Exact `(1 + n)`-dimensional Schur-complement positivity criterion: when the symmetric
    transverse Hessian `Hperp` is strictly positive definite and `Hperp *ᵥ wperp = w`,
    the full `(1 + n)` coupled Hessian is strictly positive definite iff `w ⬝ᵥ wperp < a`. -/
theorem block_schur_pos_iff {n : ℕ} {a : ℝ} {w wperp : Fin n → ℝ}
    {Hperp : Matrix (Fin n) (Fin n) ℝ}
    (hSym : Hperpᵀ = Hperp)
    (hPD : ∀ v : Fin n → ℝ, v ≠ 0 → 0 < v ⬝ᵥ (Hperp *ᵥ v))
    (hSol : Hperp *ᵥ wperp = w) :
    (∀ (u : ℝ) (v : Fin n → ℝ), (u ≠ 0 ∨ v ≠ 0) → 0 < blockQuad a w Hperp u v)
    ↔ w ⬝ᵥ wperp < a := by
  have hNN : ∀ v : Fin n → ℝ, 0 ≤ v ⬝ᵥ (Hperp *ᵥ v) := by
    intro v
    by_cases hv : v = 0
    · subst hv; simp
    · exact (hPD v hv).le
  constructor
  · intro hpos
    have h1 := hpos 1 (-wperp) (Or.inl one_ne_zero)
    rw [block_schur_quadratic_identity a w wperp Hperp hSym hSol 1 (-wperp)] at h1
    simp at h1
    linarith
  · intro hschur u v huv
    rw [block_schur_quadratic_identity a w wperp Hperp hSym hSol u v]
    have h2 : 0 ≤ (v + u • wperp) ⬝ᵥ (Hperp *ᵥ (v + u • wperp)) := hNN (v + u • wperp)
    rcases huv with hu | hv
    · have hu2 : 0 < u ^ 2 := sq_pos_of_ne_zero hu
      have h1 : 0 < (a - w ⬝ᵥ wperp) * u ^ 2 := mul_pos (by linarith) hu2
      linarith
    · by_cases hu : u = 0
      · subst hu
        simpa using hPD v hv
      · have hu2 : 0 < u ^ 2 := sq_pos_of_ne_zero hu
        have h1 : 0 < (a - w ⬝ᵥ wperp) * u ^ 2 := mul_pos (by linarith) hu2
        linarith

/-- Matrix-inverse form of `block_schur_pos_iff` using `Hperp⁻¹ *ᵥ w` directly. -/
theorem block_schur_pos_iff_inv {n : ℕ} {a : ℝ} {w : Fin n → ℝ}
    {Hperp : Matrix (Fin n) (Fin n) ℝ}
    (hSym : Hperpᵀ = Hperp)
    (hDet : IsUnit Hperp.det)
    (hPD : ∀ v : Fin n → ℝ, v ≠ 0 → 0 < v ⬝ᵥ (Hperp *ᵥ v)) :
    (∀ (u : ℝ) (v : Fin n → ℝ), (u ≠ 0 ∨ v ≠ 0) → 0 < blockQuad a w Hperp u v)
    ↔ w ⬝ᵥ (Hperp⁻¹ *ᵥ w) < a := by
  have hSol : Hperp *ᵥ (Hperp⁻¹ *ᵥ w) = w := by
    rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv Hperp hDet, Matrix.one_mulVec]
  exact block_schur_pos_iff hSym hPD hSol

/-- Under a strictly positive-definite transverse Hessian `Hperp`, the Schur shift
    `w ⬝ᵥ wperp` is always non-negative. -/
theorem schur_shift_nonneg {n : ℕ} {w wperp : Fin n → ℝ}
    {Hperp : Matrix (Fin n) (Fin n) ℝ}
    (hPD : ∀ v : Fin n → ℝ, v ≠ 0 → 0 < v ⬝ᵥ (Hperp *ᵥ v))
    (hSol : Hperp *ᵥ wperp = w) :
    0 ≤ w ⬝ᵥ wperp := by
  by_cases hwp : wperp = 0
  · subst hwp; simp
  · rw [← hSol, dotProduct_comm]
    exact (hPD wperp hwp).le

/-- Any non-zero off-radial coupling `w ≠ 0` induces a strictly positive Schur shift
    `0 < w ⬝ᵥ wperp`, strictly lowering the effective radial curvature. -/
theorem schur_shift_pos_of_ne_zero {n : ℕ} {w wperp : Fin n → ℝ}
    {Hperp : Matrix (Fin n) (Fin n) ℝ}
    (hPD : ∀ v : Fin n → ℝ, v ≠ 0 → 0 < v ⬝ᵥ (Hperp *ᵥ v))
    (hSol : Hperp *ᵥ wperp = w)
    (hw : w ≠ 0) :
    0 < w ⬝ᵥ wperp := by
  have hwp : wperp ≠ 0 := by
    intro h0
    apply hw
    rw [← hSol, h0, Matrix.mulVec_zero]
  rw [← hSol, dotProduct_comm]
  exact hPD wperp hwp

/-- Monotonicity of coupled window edges in the Schur softening parameter `σ ≥ 0`. -/
theorem schur_window_antitone (m : ℕ) (hm : 1 ≤ m) {σ₁ σ₂ : ℝ}
    (hσ₁ : 0 ≤ σ₁) (hle : σ₁ ≤ σ₂) :
    schurUpperEdge m σ₂ ≤ schurUpperEdge m σ₁ ∧ schurEpsMax m σ₂ ≤ schurEpsMax m σ₁ := by
  have hmR : (0 : ℝ) < (m : ℝ) := by exact_mod_cast (lt_of_lt_of_le Nat.zero_lt_one hm)
  have hue : 0 < upperEdge m := by unfold upperEdge; positivity
  have hsq : σ₁ ^ 2 ≤ σ₂ ^ 2 := by nlinarith
  have h1 : schurUpperEdge m σ₂ ≤ schurUpperEdge m σ₁ := by
    unfold schurUpperEdge
    nlinarith
  exact ⟨h1, by unfold schurEpsMax; linarith⟩

/-- Strict shrinkage of the coupled de Sitter window whenever the Schur softening increases. -/
theorem schur_window_strict_anti (m : ℕ) (hm : 1 ≤ m) {σ₁ σ₂ : ℝ}
    (hσ₁ : 0 ≤ σ₁) (hlt : σ₁ < σ₂) :
    schurUpperEdge m σ₂ < schurUpperEdge m σ₁ ∧ schurEpsMax m σ₂ < schurEpsMax m σ₁ := by
  have hmR : (0 : ℝ) < (m : ℝ) := by exact_mod_cast (lt_of_lt_of_le Nat.zero_lt_one hm)
  have hue : 0 < upperEdge m := by unfold upperEdge; positivity
  have hsq : σ₁ ^ 2 < σ₂ ^ 2 := by nlinarith
  have h1 : schurUpperEdge m σ₂ < schurUpperEdge m σ₁ := by
    unfold schurUpperEdge
    nlinarith
  exact ⟨h1, by unfold schurEpsMax; linarith⟩

/-- Master `(1 + n)`-dimensional coupled de Sitter window equivalence:
    a positive radial stationary point whose full `(1 + n)` block Hessian is strictly
    positive definite exists iff `A C / B²` lies inside `(1/4, schurUpperEdge m σ)`
    with `σ = (w ⬝ᵥ wperp) / ((m + 1) B)`. -/
theorem block_schur_coupled_window_iff (m : ℕ) (hm : 1 ≤ m) {n : ℕ}
    {A B C : ℝ} (hA : 0 < A) (hB : 0 < B) (hC : 0 < C)
    {w wperp : Fin n → ℝ} {Hperp : Matrix (Fin n) (Fin n) ℝ}
    (hSym : Hperpᵀ = Hperp)
    (hPD : ∀ v : Fin n → ℝ, v ≠ 0 → 0 < v ⬝ᵥ (Hperp *ᵥ v))
    (hSol : Hperp *ᵥ wperp = w) :
    (∃ x : ℝ, 0 < x
        ∧ (m : ℝ) * A - ((m : ℝ) + 1) * B * x + ((m : ℝ) + 2) * C * x ^ 2 = 0
        ∧ 0 < A - B * x + C * x ^ 2
        ∧ ∀ (u : ℝ) (v : Fin n → ℝ), (u ≠ 0 ∨ v ≠ 0) →
            0 < blockQuad (2 * ((m : ℝ) + 2) * C * x - ((m : ℝ) + 1) * B) w Hperp u v)
    ↔ (1 / 4 < A * C / B ^ 2
        ∧ A * C / B ^ 2 < schurUpperEdge m ((w ⬝ᵥ wperp) / (((m : ℝ) + 1) * B))) := by
  have hmR : (0 : ℝ) < (m : ℝ) := by exact_mod_cast (lt_of_lt_of_le Nat.zero_lt_one hm)
  have hm1 : (0 : ℝ) < (m : ℝ) + 1 := by linarith
  have hm1B : (0 : ℝ) < ((m : ℝ) + 1) * B := by positivity
  set σ := (w ⬝ᵥ wperp) / (((m : ℝ) + 1) * B)
  have hσ0 : 0 ≤ σ := div_nonneg (schur_shift_nonneg hPD hSol) hm1B.le
  have hσ_mul : σ * ((m : ℝ) + 1) * B = w ⬝ᵥ wperp := by
    dsimp only [σ]
    field_simp [hm1.ne', hB.ne']
  rw [← schur_coupled_window_iff m hm hA hB hC hσ0]
  constructor
  · rintro ⟨x, hx, hg0, hP, hPDblock⟩
    have hcurv := (block_schur_pos_iff hSym hPD hSol).mp hPDblock
    rw [← hσ_mul] at hcurv
    exact ⟨x, hx, hg0, hP, hcurv⟩
  · rintro ⟨x, hx, hg0, hP, hcurv⟩
    rw [hσ_mul] at hcurv
    exact ⟨x, hx, hg0, hP, (block_schur_pos_iff hSym hPD hSol).mpr hcurv⟩

/-- 10-dimensional `OM5` specialization (`1` radial + `9` transverse moduli, Stage 2 `m = 6`):
    full 10D coupled Hessian positivity at a positive radial stationary point is equivalent
    to `A C / B² ∈ (1/4, (1 - σ²) · 49/192)` with `σ = (w ⬝ᵥ wperp) / (7 B)`. -/
theorem block_schur_10d_om5_specialization
    {A B C : ℝ} (hA : 0 < A) (hB : 0 < B) (hC : 0 < C)
    {w wperp : Fin 9 → ℝ} {Hperp : Matrix (Fin 9) (Fin 9) ℝ}
    (hSym : Hperpᵀ = Hperp)
    (hPD : ∀ v : Fin 9 → ℝ, v ≠ 0 → 0 < v ⬝ᵥ (Hperp *ᵥ v))
    (hSol : Hperp *ᵥ wperp = w) :
    (∃ x : ℝ, 0 < x
        ∧ (6 : ℝ) * A - 7 * B * x + 8 * C * x ^ 2 = 0
        ∧ 0 < A - B * x + C * x ^ 2
        ∧ ∀ (u : ℝ) (v : Fin 9 → ℝ), (u ≠ 0 ∨ v ≠ 0) →
            0 < blockQuad (16 * C * x - 7 * B) w Hperp u v)
    ↔ (1 / 4 < A * C / B ^ 2
        ∧ A * C / B ^ 2 < (1 - ((w ⬝ᵥ wperp) / (7 * B)) ^ 2) * (49 / 192)) := by
  have hmain := block_schur_coupled_window_iff 6 (by decide) hA hB hC hSym hPD hSol
  have hedge2 : schurUpperEdge 6 ((w ⬝ᵥ wperp) / ((((6 : ℕ) : ℝ) + 1) * B)) =
      (1 - ((w ⬝ᵥ wperp) / (7 * B)) ^ 2) * (49 / 192) := by
    unfold schurUpperEdge upperEdge
    norm_num
  rw [hedge2] at hmain
  convert hmain using 2
  ext x
  have h16 : (2 : ℝ) * (((6 : ℕ) : ℝ) + 2) * C * x - (((6 : ℕ) : ℝ) + 1) * B =
      16 * C * x - 7 * B := by ring
  have hg : ((6 : ℕ) : ℝ) * A - (((6 : ℕ) : ℝ) + 1) * B * x + (((6 : ℕ) : ℝ) + 2) * C * x ^ 2 =
      (6 : ℝ) * A - 7 * B * x + 8 * C * x ^ 2 := by ring
  rw [h16, hg]

/-- Negative control 1 (saddle-node boundary): when `a = w ⬝ᵥ wperp`, the `(1 + n)` block
    Hessian has a null direction `(1, -wperp)` and fails strict positive definiteness. -/
theorem ctl_block_schur_fails_at_equality {n : ℕ} {w wperp : Fin n → ℝ}
    {Hperp : Matrix (Fin n) (Fin n) ℝ}
    (hSym : Hperpᵀ = Hperp)
    (hSol : Hperp *ᵥ wperp = w) :
    ¬ (∀ (u : ℝ) (v : Fin n → ℝ), (u ≠ 0 ∨ v ≠ 0) →
        0 < blockQuad (w ⬝ᵥ wperp) w Hperp u v) := by
  intro hpos
  have h1 := hpos 1 (-wperp) (Or.inl one_ne_zero)
  rw [block_schur_quadratic_identity (w ⬝ᵥ wperp) w wperp Hperp hSym hSol 1 (-wperp)] at h1
  simp at h1

/-- Negative control 2 (10D strict truncation): a non-zero uniform coupling `w_i = 1/21`
    against `Hperp = 1` on `Fin 9` strictly shrinks the Stage-2 upper edge below `49/192`. -/
theorem ctl_nonzero_coupling_strictly_shrinks_10d :
    let w : Fin 9 → ℝ := fun _ => 1 / 21
    schurUpperEdge 6 ((w ⬝ᵥ w) / 7) < 49 / 192 := by
  dsimp only
  have hdot : ((fun _ : Fin 9 => (1 : ℝ) / 21) ⬝ᵥ (fun _ : Fin 9 => (1 : ℝ) / 21)) = 1 / 49 := by
    simp [dotProduct]
    norm_num
  rw [hdot]
  unfold schurUpperEdge upperEdge
  norm_num

/-- Negative control 3 (10D complete collapse): a uniform coupling `w_i = 1/3` against
    `Hperp = 1` on `Fin 9` with `B = 1` gives `w ⬝ᵥ w = 1`, `σ = 1/7`, completely collapsing
    the 10D coupled de Sitter window for all `A, C > 0`. -/
theorem ctl_strong_coupling_collapses_10d {A C : ℝ} (hA : 0 < A) (hC : 0 < C) :
    let w : Fin 9 → ℝ := fun _ => 1 / 3
    ¬ ∃ x : ℝ, 0 < x
        ∧ (6 : ℝ) * A - 7 * 1 * x + 8 * C * x ^ 2 = 0
        ∧ 0 < A - 1 * x + C * x ^ 2
        ∧ ∀ (u : ℝ) (v : Fin 9 → ℝ), (u ≠ 0 ∨ v ≠ 0) →
            0 < blockQuad (16 * C * x - 7 * 1) w (1 : Matrix (Fin 9) (Fin 9) ℝ) u v := by
  dsimp only
  have hSym : (1 : Matrix (Fin 9) (Fin 9) ℝ)ᵀ = 1 := Matrix.transpose_one
  have hPD : ∀ v : Fin 9 → ℝ, v ≠ 0 → 0 < v ⬝ᵥ ((1 : Matrix (Fin 9) (Fin 9) ℝ) *ᵥ v) := by
    intro v hv
    rw [Matrix.one_mulVec]
    have ⟨i, hi⟩ : ∃ i, v i ≠ 0 := Function.ne_iff.mp hv
    exact Finset.sum_pos' (fun j _ => mul_self_nonneg (v j))
      ⟨i, Finset.mem_univ i, mul_self_pos.mpr hi⟩
  have hSol : (1 : Matrix (Fin 9) (Fin 9) ℝ) *ᵥ (fun _ => (1 : ℝ) / 3) = (fun _ => (1 : ℝ) / 3) :=
    Matrix.one_mulVec _
  have hdot : ((fun _ : Fin 9 => (1 : ℝ) / 3) ⬝ᵥ (fun _ : Fin 9 => (1 : ℝ) / 3)) = 1 := by
    simp [dotProduct]
    norm_num
  intro hex
  have hwin := (block_schur_10d_om5_specialization hA one_pos hC hSym hPD hSol).mp hex
  rw [hdot] at hwin
  norm_num at hwin
  linarith

end SocrateAI.FrontierDS
