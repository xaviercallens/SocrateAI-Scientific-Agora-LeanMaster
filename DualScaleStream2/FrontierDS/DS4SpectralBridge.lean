import DualScaleStream2.FrontierDS.BlockSchurBridge
import Mathlib.Analysis.Real.Sqrt

/-!
# Post-G5 Rung R8: `dS₄` Spectral Mass-Certification & Block-Diagonal Shear-Kinetic Bridge

Formally verifies in the Lean 4 kernel the exact variational, spectral, and conformal-weight
theorems underlying the 128-bit Arb canonical mass-spectrum certificates (`R3b`, `R3c`) on
`OM5.Homogeneous` (`arXiv:2612.30255` §4.4):

1. **Rayleigh–Ritz & Shifted Positive-Definiteness Engine:**
   - `shifted_posdef_rayleigh_lower`: `H - (m_lo² V / 3) K ≻ 0` certifies `m_lo² < 3 uᵀHu / (V uᵀKu)`
     for every non-zero `u ∈ ℝⁿ`.
   - `rayleigh_ritz_upper_witness`: any non-zero witness `v` with `vᵀHv < (m_hi² V / 3) vᵀKv`
     certifies `rayleighMassSq < m_hi²` and refutes positive-semidefiniteness of the shifted pencil.
   - `courant_fischer_rank1_lower`: exact Courant–Fischer rank-1 interlacing theorem certifying
     `m₂² < 3 uᵀHu / (V uᵀKu)` on the entire `K`-orthogonal complement `{u | v₁ᵀKu = 0}` whenever
     `H + α (Kv₁)(Kv₁)ᵀ - (m₂² V / 3) K ≻ 0`.

2. **Arbitrary `(n + m)` Block Schur Elimination & Dynamical Shear-Kinetic Upper Bound:**
   - `block_schur_nm_identity`: exact completing-the-square identity for arbitrary `(n + m)`
     block Hessians (covering `n = 7` lengths + `m = 3` shears on `OM5`).
   - `schur_complement_le_bare` & `schur_complement_lt_bare_of_coupled`: static Schur elimination
     never increases the Rayleigh quotient and strictly lowers it whenever `Bᵀ u ≠ 0`.
   - `block_diagonal_kinetic_le_schur` & `block_diagonal_kinetic_preserves_complementary`:
     **exact variational theorem** proving that for *any* positive-semidefinite block-diagonal
     shear kinetic metric `K₂ ⪰ 0`, lifting a Schur-eliminated mode `u` via `w = -D⁻¹ Bᵀ u`
     yields a dynamical `(n + m)`-dimensional mass ratio `≤` the static-Schur mass ratio (`≤` bare).
     Hence any Arb-certified static-Schur complementary-series crossing (`m₁^Schur / H₄ < 3/2`)
     cannot be pushed back above `3/2` by adding any positive block-diagonal dynamical shear inertia.
     *Honest scope:* off-diagonal kinetic cross-terms `K₁₂ ≠ 0` and 11D EFT corrections remain outside
     the block-diagonal theorem.

3. **`dS₄` Complementary-Series Equivalence & `R3b` Conditional Witness:**
   - `ds4_complementary_series_iff`, `ds4_roots_satisfy_poly`, `ds4_complementary_edge_collapse`,
     `ds4_deltaMinus_strictMono`.
   - `s2_near_saddle_complementary_witness`: takes the 128-bit Arb bounds for
     `POS_S2_near_saddle_10025` (`m₁^Schur / H₄ ∈ [1.33163, 1.33242]`) as hypotheses and
     proves `Δ₋ ∈ (0.809, 0.812)` and `Δ₊ ∈ (2.188, 2.191)`. Lean does not check the enclosure.
   - Five compiled negative controls (`ctl_principal_series_no_real_dim`,
     `ctl_edge_three_halves_no_strict_complementary`, `ctl_s1_witness_in_principal_series`,
     `ctl_schur_equal_when_uncoupled`, `ctl_courant_fischer_fails_along_v1`).
-/

namespace SocrateAI.FrontierDS

open Matrix

/-- Quadratic form `vᵀ M v` on `Fin n → ℝ`. -/
def quadForm {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) (v : Fin n → ℝ) : ℝ :=
  v ⬝ᵥ (M *ᵥ v)

/-- Strict positive-definiteness of a symmetric `n × n` real matrix. -/
def IsStrictPosDef {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) : Prop :=
  Mᵀ = M ∧ ∀ v : Fin n → ℝ, v ≠ 0 → 0 < quadForm M v

/-- Positive-semidefiniteness of a symmetric `n × n` real matrix. -/
def IsPosSemidefQuad {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) : Prop :=
  Mᵀ = M ∧ ∀ v : Fin n → ℝ, 0 ≤ quadForm M v

/-- Canonical squared mass ratio `m² / H₄² = 3 (vᵀ H v) / (V · vᵀ K v)` using `3 H₄² = V`. -/
noncomputable def rayleighMassSq {n : ℕ} (H K : Matrix (Fin n) (Fin n) ℝ) (V : ℝ)
    (v : Fin n → ℝ) : ℝ :=
  (3 * quadForm H v) / (V * quadForm K v)

/-- Rank-1 Courant–Fischer shift `α (K v₁)(K v₁)ᵀ`. -/
def rankOneShift {n : ℕ} (α : ℝ) (K : Matrix (Fin n) (Fin n) ℝ) (v₁ : Fin n → ℝ) :
    Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun i j => α * (K *ᵥ v₁) i * (K *ᵥ v₁) j

/-- Static Schur complement `A - B D⁻¹ Bᵀ` for an `(n + m)`-dimensional block Hessian. -/
noncomputable def schurComplement {n m : ℕ} (A : Matrix (Fin n) (Fin n) ℝ)
    (B : Matrix (Fin n) (Fin m) ℝ) (D : Matrix (Fin m) (Fin m) ℝ) :
    Matrix (Fin n) (Fin n) ℝ :=
  A - B * D⁻¹ * Bᵀ

/-- Quadratic form of the `(n + m) × (n + m)` symmetric block Hessian `[[A, B], [Bᵀ, D]]`. -/
def blockQuadNM {n m : ℕ} (A : Matrix (Fin n) (Fin n) ℝ)
    (B : Matrix (Fin n) (Fin m) ℝ) (D : Matrix (Fin m) (Fin m) ℝ)
    (u : Fin n → ℝ) (w : Fin m → ℝ) : ℝ :=
  quadForm A u + 2 * (u ⬝ᵥ (B *ᵥ w)) + quadForm D w

/-- Block-diagonal `(n + m)`-dimensional kinetic quadratic form `uᵀ K₁ u + wᵀ K₂ w`. -/
def blockDiagKinetic {n m : ℕ} (K₁ : Matrix (Fin n) (Fin n) ℝ)
    (K₂ : Matrix (Fin m) (Fin m) ℝ) (u : Fin n → ℝ) (w : Fin m → ℝ) : ℝ :=
  quadForm K₁ u + quadForm K₂ w

/-- `dS₄` scalar conformal-weight quadratic `Δ (3 - Δ) - μ²` where `μ = m / H₄`. -/
def ds4ConformalPoly (μ Δ : ℝ) : ℝ :=
  Δ * (3 - Δ) - μ ^ 2

/-- Lower `dS₄` complementary-series conformal dimension `Δ₋ = 3/2 - √(9/4 - μ²)`. -/
noncomputable def ds4DeltaMinus (μ : ℝ) : ℝ :=
  3 / 2 - Real.sqrt (9 / 4 - μ ^ 2)

/-- Upper `dS₄` complementary-series conformal dimension `Δ₊ = 3/2 + √(9/4 - μ²)`. -/
noncomputable def ds4DeltaPlus (μ : ℝ) : ℝ :=
  3 / 2 + Real.sqrt (9 / 4 - μ ^ 2)

/-! ### 1. Shifted Positive-Definiteness, Rayleigh–Ritz, and Courant–Fischer Rank-1 Interlacing -/

/-- If `H - (m_lo² V / 3) K ≻ 0` with `K ≻ 0` and `V > 0`, then every non-zero mode satisfies
    `m_lo² < 3 (uᵀ H u) / (V · uᵀ K u)`. -/
theorem shifted_posdef_rayleigh_lower {n : ℕ} {H K : Matrix (Fin n) (Fin n) ℝ}
    {V m_lo : ℝ} (hV : 0 < V) (hK : IsStrictPosDef K)
    (hShift : IsStrictPosDef (H - ((m_lo ^ 2 * V) / 3) • K))
    (u : Fin n → ℝ) (hu : u ≠ 0) :
    m_lo ^ 2 < rayleighMassSq H K V u := by
  have hS := hShift.2 u hu
  have hKu : 0 < quadForm K u := hK.2 u hu
  have hden : 0 < V * quadForm K u := mul_pos hV hKu
  simp only [quadForm, Matrix.sub_mulVec, Matrix.smul_mulVec, dotProduct_sub,
    dotProduct_smul, smul_eq_mul] at hS
  rw [rayleighMassSq, lt_div_iff₀ hden]
  unfold quadForm at hKu hden ⊢
  linarith

/-- Any non-zero trial vector `v` with `vᵀ H v < (m_hi² V / 3) vᵀ K v` certifies
    `rayleighMassSq H K V v < m_hi²` and refutes positive-semidefiniteness of the shifted pencil. -/
theorem rayleigh_ritz_upper_witness {n : ℕ} {H K : Matrix (Fin n) (Fin n) ℝ}
    {V m_hi : ℝ} (hV : 0 < V) (hK : IsStrictPosDef K)
    {v : Fin n → ℝ} (hv : v ≠ 0)
    (hWit : quadForm H v < ((m_hi ^ 2 * V) / 3) * quadForm K v) :
    rayleighMassSq H K V v < m_hi ^ 2 ∧
      ¬ IsPosSemidefQuad (H - ((m_hi ^ 2 * V) / 3) • K) := by
  have hKv : 0 < quadForm K v := hK.2 v hv
  have hden : 0 < V * quadForm K v := mul_pos hV hKv
  constructor
  · rw [rayleighMassSq, div_lt_iff₀ hden]
    linarith
  · intro hpsd
    have hnn := hpsd.2 v
    simp only [quadForm, Matrix.sub_mulVec, Matrix.smul_mulVec, dotProduct_sub,
      dotProduct_smul, smul_eq_mul] at hnn
    unfold quadForm at hWit
    linarith

/-- Exact quadratic form of the rank-1 Courant–Fischer shift `α (K v₁)(K v₁)ᵀ`. -/
theorem rankOneShift_quadForm {n : ℕ} (α : ℝ) {K : Matrix (Fin n) (Fin n) ℝ}
    (hKsym : Kᵀ = K) (v₁ u : Fin n → ℝ) :
    quadForm (rankOneShift α K v₁) u = α * (v₁ ⬝ᵥ (K *ᵥ u)) ^ 2 := by
  have hsym : u ⬝ᵥ (K *ᵥ v₁) = v₁ ⬝ᵥ (K *ᵥ u) := by
    rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, hKsym, dotProduct_comm]
  have hsym' : (K *ᵥ v₁) ⬝ᵥ u = v₁ ⬝ᵥ (K *ᵥ u) := by
    rw [dotProduct_comm, hsym]
  set Kv : Fin n → ℝ := K *ᵥ v₁
  have hQuad : quadForm (rankOneShift α K v₁) u =
      ∑ i : Fin n, u i * ∑ j : Fin n, (α * Kv i * Kv j) * u j := by
    rfl
  rw [hQuad]
  have hinner : ∀ i : Fin n,
      (∑ j : Fin n, (α * Kv i * Kv j) * u j) = α * Kv i * (Kv ⬝ᵥ u) := by
    intro i
    simp only [dotProduct, Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    ring
  simp_rw [hinner]
  set S : ℝ := Kv ⬝ᵥ u
  have houter :
      (∑ i : Fin n, u i * (α * Kv i * S)) =
        α * (u ⬝ᵥ Kv) * S := by
    simp only [dotProduct, Finset.mul_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    ring
  rw [houter, hsym, hsym']
  ring

/-- **Courant–Fischer Rank-1 Interlacing Lower Bound:** If `H + α (K v₁)(K v₁)ᵀ - (m₂² V / 3) K ≻ 0`,
    then every non-zero mode `u` in the `K`-orthogonal complement `v₁ᵀ K u = 0` satisfies
    `m₂² < 3 (uᵀ H u) / (V · uᵀ K u)`. -/
theorem courant_fischer_rank1_lower {n : ℕ} {H K : Matrix (Fin n) (Fin n) ℝ}
    {V α m₂ : ℝ} {v₁ : Fin n → ℝ}
    (hV : 0 < V) (hK : IsStrictPosDef K)
    (hShift : IsStrictPosDef (H + rankOneShift α K v₁ - ((m₂ ^ 2 * V) / 3) • K))
    (u : Fin n → ℝ) (hu : u ≠ 0) (horth : v₁ ⬝ᵥ (K *ᵥ u) = 0) :
    m₂ ^ 2 < rayleighMassSq H K V u := by
  have hS := hShift.2 u hu
  have hKu : 0 < quadForm K u := hK.2 u hu
  have hden : 0 < V * quadForm K u := mul_pos hV hKu
  have hR1 : quadForm (rankOneShift α K v₁) u = 0 := by
    rw [rankOneShift_quadForm α hK.1 v₁ u, horth]
    ring
  have hExpand :
      quadForm (H + rankOneShift α K v₁ - ((m₂ ^ 2 * V) / 3) • K) u =
        quadForm H u + quadForm (rankOneShift α K v₁) u - ((m₂ ^ 2 * V) / 3) * quadForm K u := by
    unfold quadForm
    rw [Matrix.sub_mulVec, Matrix.add_mulVec, Matrix.smul_mulVec]
    rw [dotProduct_sub, dotProduct_add, dotProduct_smul, smul_eq_mul]
  rw [hExpand, hR1] at hS
  rw [rayleighMassSq, lt_div_iff₀ hden]
  linarith

/-! ### 2. Arbitrary `(n + m)` Block Schur Elimination & Dynamical Shear-Kinetic Upper Bound -/

/-- Exact `(n + m)`-dimensional completing-the-square identity for a symmetric block Hessian
    `[[A, B], [Bᵀ, D]]` with invertible symmetric `D`. -/
theorem block_schur_nm_identity {n m : ℕ} (A : Matrix (Fin n) (Fin n) ℝ)
    (B : Matrix (Fin n) (Fin m) ℝ) (D : Matrix (Fin m) (Fin m) ℝ)
    (hDsym : Dᵀ = D) (hDdet : IsUnit D.det)
    (u : Fin n → ℝ) (w : Fin m → ℝ) :
    blockQuadNM A B D u w =
      quadForm (schurComplement A B D) u + quadForm D (w + D⁻¹ *ᵥ (Bᵀ *ᵥ u)) := by
  set x : Fin m → ℝ := D⁻¹ *ᵥ (Bᵀ *ᵥ u)
  have hDx : D *ᵥ x = Bᵀ *ᵥ u := by
    dsimp [x]
    rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv D hDdet, Matrix.one_mulVec]
  have hSchur : quadForm (schurComplement A B D) u = quadForm A u - quadForm D x := by
    unfold quadForm schurComplement
    rw [Matrix.sub_mulVec, dotProduct_sub]
    have hterm : u ⬝ᵥ ((B * D⁻¹ * Bᵀ) *ᵥ u) = x ⬝ᵥ (D *ᵥ x) := by
      have hmul : (B * D⁻¹ * Bᵀ) *ᵥ u = B *ᵥ x := by
        dsimp [x]
        rw [Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec]
      rw [hmul, Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, ← hDx, dotProduct_comm]
    rw [hterm]
  have hQuadSum : quadForm D (w + x) = quadForm D w + 2 * (u ⬝ᵥ (B *ᵥ w)) + quadForm D x := by
    unfold quadForm
    rw [Matrix.mulVec_add, add_dotProduct, dotProduct_add, dotProduct_add]
    have hsym : x ⬝ᵥ (D *ᵥ w) = w ⬝ᵥ (D *ᵥ x) := by
      rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, hDsym, dotProduct_comm]
    have hcross : w ⬝ᵥ (D *ᵥ x) = u ⬝ᵥ (B *ᵥ w) := by
      rw [hDx, dotProduct_comm, Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose]
    rw [hsym, hcross]
    ring
  rw [hSchur, hQuadSum]
  unfold blockQuadNM
  ring

/-- Static Schur elimination never increases any quadratic form when `D ≻ 0`. -/
theorem schur_complement_le_bare {n m : ℕ} (A : Matrix (Fin n) (Fin n) ℝ)
    (B : Matrix (Fin n) (Fin m) ℝ) (D : Matrix (Fin m) (Fin m) ℝ)
    (hD : IsStrictPosDef D) (hDdet : IsUnit D.det) (u : Fin n → ℝ) :
    quadForm (schurComplement A B D) u ≤ quadForm A u := by
  have hid := block_schur_nm_identity A B D hD.1 hDdet u 0
  have h0 : blockQuadNM A B D u 0 = quadForm A u := by
    simp [blockQuadNM, quadForm]
  rw [h0, zero_add] at hid
  have hnn : 0 ≤ quadForm D (D⁻¹ *ᵥ (Bᵀ *ᵥ u)) := by
    by_cases hx : D⁻¹ *ᵥ (Bᵀ *ᵥ u) = 0
    · rw [hx]; simp [quadForm]
    · exact (hD.2 _ hx).le
  linarith

/-- Non-zero block coupling `Bᵀ u ≠ 0` strictly lowers the Schur-complement quadratic form
    relative to the bare block `A`. -/
theorem schur_complement_lt_bare_of_coupled {n m : ℕ} (A : Matrix (Fin n) (Fin n) ℝ)
    (B : Matrix (Fin n) (Fin m) ℝ) (D : Matrix (Fin m) (Fin m) ℝ)
    (hD : IsStrictPosDef D) (hDdet : IsUnit D.det)
    {u : Fin n → ℝ} (hCoup : Bᵀ *ᵥ u ≠ 0) :
    quadForm (schurComplement A B D) u < quadForm A u := by
  have hid := block_schur_nm_identity A B D hD.1 hDdet u 0
  have h0 : blockQuadNM A B D u 0 = quadForm A u := by
    simp [blockQuadNM, quadForm]
  rw [h0, zero_add] at hid
  have hxne : D⁻¹ *ᵥ (Bᵀ *ᵥ u) ≠ 0 := by
    intro hx0
    apply hCoup
    have := congrArg (D *ᵥ ·) hx0
    rw [Matrix.mulVec_mulVec, Matrix.mul_nonsing_inv D hDdet, Matrix.one_mulVec,
      Matrix.mulVec_zero] at this
    exact this
  have hpos : 0 < quadForm D (D⁻¹ *ᵥ (Bᵀ *ᵥ u)) := hD.2 _ hxne
  linarith

/-- **Dynamical Block-Diagonal Shear-Kinetic Upper Bound:** For any positive-semidefinite
    block-diagonal shear kinetic metric `K₂ ⪰ 0` and any non-zero `u` with non-negative
    Schur curvature, lifting `u` via `w = -(D⁻¹ *ᵥ (Bᵀ *ᵥ u))` yields a dynamical `(n + m)`
    mass ratio bounded above by the static-Schur mass ratio (and hence by the bare mass ratio). -/
theorem block_diagonal_kinetic_le_schur {n m : ℕ}
    (A : Matrix (Fin n) (Fin n) ℝ) (B : Matrix (Fin n) (Fin m) ℝ)
    (D : Matrix (Fin m) (Fin m) ℝ)
    (K₁ : Matrix (Fin n) (Fin n) ℝ) (K₂ : Matrix (Fin m) (Fin m) ℝ)
    {V : ℝ} (hV : 0 < V)
    (hD : IsStrictPosDef D) (hDdet : IsUnit D.det)
    (hK₁ : IsStrictPosDef K₁) (hK₂ : IsPosSemidefQuad K₂)
    {u : Fin n → ℝ} (hu : u ≠ 0)
    (hSchurNN : 0 ≤ quadForm (schurComplement A B D) u) :
    let w := -(D⁻¹ *ᵥ (Bᵀ *ᵥ u))
    (3 * blockQuadNM A B D u w) / (V * blockDiagKinetic K₁ K₂ u w) ≤
      rayleighMassSq (schurComplement A B D) K₁ V u ∧
      rayleighMassSq (schurComplement A B D) K₁ V u ≤ rayleighMassSq A K₁ V u := by
  intro w
  have hid := block_schur_nm_identity A B D hD.1 hDdet u w
  have hwzero : w + D⁻¹ *ᵥ (Bᵀ *ᵥ u) = 0 := neg_add_cancel _
  rw [hwzero] at hid
  have hnum : blockQuadNM A B D u w = quadForm (schurComplement A B D) u := by
    simpa [quadForm] using hid
  have hK₁u : 0 < quadForm K₁ u := hK₁.2 u hu
  have hK₂w : 0 ≤ quadForm K₂ w := hK₂.2 w
  have hden1 : 0 < V * quadForm K₁ u := mul_pos hV hK₁u
  have hdenLe : V * quadForm K₁ u ≤ V * blockDiagKinetic K₁ K₂ u w := by
    unfold blockDiagKinetic
    nlinarith
  constructor
  · rw [hnum, rayleighMassSq]
    exact div_le_div_of_nonneg_left (by linarith) hden1 hdenLe
  · unfold rayleighMassSq
    have hle := schur_complement_le_bare A B D hD hDdet u
    exact div_le_div_of_nonneg_right (by linarith) hden1.le

/-- Corollary: any static-Schur complementary-series witness (`m₁^Schur / H₄ < 3/2`) automatically
    lifts to a dynamical `(n + m)`-dimensional complementary-series mode for *every*
    positive-semidefinite block-diagonal shear kinetic metric `K₂ ⪰ 0`. -/
theorem block_diagonal_kinetic_preserves_complementary {n m : ℕ}
    (A : Matrix (Fin n) (Fin n) ℝ) (B : Matrix (Fin n) (Fin m) ℝ)
    (D : Matrix (Fin m) (Fin m) ℝ)
    (K₁ : Matrix (Fin n) (Fin n) ℝ) (K₂ : Matrix (Fin m) (Fin m) ℝ)
    {V : ℝ} (hV : 0 < V)
    (hD : IsStrictPosDef D) (hDdet : IsUnit D.det)
    (hK₁ : IsStrictPosDef K₁) (hK₂ : IsPosSemidefQuad K₂)
    {u : Fin n → ℝ} (hu : u ≠ 0)
    (hSchurNN : 0 ≤ quadForm (schurComplement A B D) u)
    (hComp : rayleighMassSq (schurComplement A B D) K₁ V u < 9 / 4) :
    ∃ w : Fin m → ℝ,
      (3 * blockQuadNM A B D u w) / (V * blockDiagKinetic K₁ K₂ u w) < 9 / 4 := by
  refine ⟨-(D⁻¹ *ᵥ (Bᵀ *ᵥ u)), ?_⟩
  have hle := (block_diagonal_kinetic_le_schur A B D K₁ K₂ hV hD hDdet hK₁ hK₂ hu hSchurNN).1
  exact lt_of_le_of_lt hle hComp

/-! ### 3. `dS₄` Complementary-Series Equivalence & `R3b` Conditional Witness -/

/-- Exact `dS₄` complementary-series equivalence: for `μ = m / H₄ > 0`, a strictly sub-edge real
    conformal dimension `Δ < 3/2` solving `Δ (3 - Δ) = μ²` exists iff `μ < 3/2`. -/
theorem ds4_complementary_series_iff {μ : ℝ} (hμ : 0 < μ) :
    (∃ Δ : ℝ, ds4ConformalPoly μ Δ = 0 ∧ Δ < 3 / 2) ↔ μ < 3 / 2 := by
  constructor
  · rintro ⟨Δ, hΔ, hlt⟩
    unfold ds4ConformalPoly at hΔ
    have hsq : 0 < (3 / 2 - Δ) ^ 2 := sq_pos_of_pos (by linarith)
    nlinarith
  · intro hlt
    refine ⟨ds4DeltaMinus μ, ?_, ?_⟩
    · have hdisc : 0 ≤ 9 / 4 - μ ^ 2 := by nlinarith
      have hsq : Real.sqrt (9 / 4 - μ ^ 2) ^ 2 = 9 / 4 - μ ^ 2 := Real.sq_sqrt hdisc
      unfold ds4ConformalPoly ds4DeltaMinus
      nlinarith
    · have hdisc : 0 < 9 / 4 - μ ^ 2 := by nlinarith
      have hsp : 0 < Real.sqrt (9 / 4 - μ ^ 2) := Real.sqrt_pos.mpr hdisc
      unfold ds4DeltaMinus
      linarith

/-- For `0 < μ < 3/2`, both `ds4DeltaMinus μ` and `ds4DeltaPlus μ` solve `Δ (3 - Δ) = μ²`,
    satisfy `0 < Δ₋ < 3/2 < Δ₊ < 3`, sum to `3`, and multiply to `μ²`. -/
theorem ds4_roots_satisfy_poly {μ : ℝ} (hμ0 : 0 < μ) (hμ1 : μ < 3 / 2) :
    ds4ConformalPoly μ (ds4DeltaMinus μ) = 0 ∧
      ds4ConformalPoly μ (ds4DeltaPlus μ) = 0 ∧
      0 < ds4DeltaMinus μ ∧ ds4DeltaMinus μ < 3 / 2 ∧
      3 / 2 < ds4DeltaPlus μ ∧ ds4DeltaPlus μ < 3 ∧
      ds4DeltaMinus μ + ds4DeltaPlus μ = 3 ∧
      ds4DeltaMinus μ * ds4DeltaPlus μ = μ ^ 2 := by
  have hdisc : 0 < 9 / 4 - μ ^ 2 := by nlinarith
  have hsq : Real.sqrt (9 / 4 - μ ^ 2) ^ 2 = 9 / 4 - μ ^ 2 := Real.sq_sqrt hdisc.le
  have hsp : 0 < Real.sqrt (9 / 4 - μ ^ 2) := Real.sqrt_pos.mpr hdisc
  have hslt : Real.sqrt (9 / 4 - μ ^ 2) < 3 / 2 := by
    nlinarith
  unfold ds4ConformalPoly ds4DeltaMinus ds4DeltaPlus
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> nlinarith

/-- At the complementary/principal boundary `μ = 3/2`, the unique real root collapses to `Δ = 3/2`. -/
theorem ds4_complementary_edge_collapse (Δ : ℝ) :
    ds4ConformalPoly (3 / 2) Δ = 0 ↔ Δ = 3 / 2 := by
  unfold ds4ConformalPoly
  constructor
  · intro h
    nlinarith [sq_nonneg (Δ - 3 / 2)]
  · intro h
    subst h
    norm_num

/-- On `(0, 3/2)`, `ds4DeltaMinus` is strictly increasing in `μ`. -/
theorem ds4_deltaMinus_strictMono {μ₁ μ₂ : ℝ} (h1 : 0 < μ₁) (h12 : μ₁ < μ₂)
    (h2 : μ₂ < 3 / 2) :
    ds4DeltaMinus μ₁ < ds4DeltaMinus μ₂ := by
  have hlt : 9 / 4 - μ₂ ^ 2 < 9 / 4 - μ₁ ^ 2 := by nlinarith
  have hnn : 0 ≤ 9 / 4 - μ₂ ^ 2 := by nlinarith
  have hsq : Real.sqrt (9 / 4 - μ₂ ^ 2) < Real.sqrt (9 / 4 - μ₁ ^ 2) :=
    Real.sqrt_lt_sqrt hnn hlt
  unfold ds4DeltaMinus
  linarith

/-- **Consequence of the `R3b` enclosure (`POS_S2_near_saddle_10025`):** if `μ = m₁^Schur / H₄`
    lies in the 128-bit Arb enclosure `[1.33163, 1.33242]` (`arb_s2_spectrum_cert.json`,
    `163affc0`), which is a hypothesis here and is not checked by Lean, then
    the mode lies strictly inside the `dS₄` complementary series with
    `Δ₋ ∈ (0.809, 0.812)` and `Δ₊ ∈ (2.188, 2.191)`. -/
theorem s2_near_saddle_complementary_witness {μ : ℝ}
    (hlo : (133163 : ℝ) / 100000 ≤ μ) (hhi : μ ≤ (133242 : ℝ) / 100000) :
    μ < 3 / 2 ∧
      (809 : ℝ) / 1000 < ds4DeltaMinus μ ∧ ds4DeltaMinus μ < (812 : ℝ) / 1000 ∧
      (2188 : ℝ) / 1000 < ds4DeltaPlus μ ∧ ds4DeltaPlus μ < (2191 : ℝ) / 1000 := by
  have hμlt : μ < 3 / 2 := by linarith
  have hdisc_lo : ((688 : ℝ) / 1000) ^ 2 < 9 / 4 - μ ^ 2 := by nlinarith
  have hdisc_hi : 9 / 4 - μ ^ 2 < ((691 : ℝ) / 1000) ^ 2 := by nlinarith
  have hdisc_nn : 0 ≤ 9 / 4 - μ ^ 2 := by nlinarith
  have hsq : Real.sqrt (9 / 4 - μ ^ 2) ^ 2 = 9 / 4 - μ ^ 2 := Real.sq_sqrt hdisc_nn
  have hs_nn : 0 ≤ Real.sqrt (9 / 4 - μ ^ 2) := Real.sqrt_nonneg _
  have hs_lo : (688 : ℝ) / 1000 < Real.sqrt (9 / 4 - μ ^ 2) := by nlinarith
  have hs_hi : Real.sqrt (9 / 4 - μ ^ 2) < (691 : ℝ) / 1000 := by nlinarith
  unfold ds4DeltaMinus ds4DeltaPlus
  exact ⟨hμlt, by linarith, by linarith, by linarith, by linarith⟩

/-! ### 4. Mandatory Compiled Negative Controls -/

/-- Negative control 1: in the `dS₄` principal series (`μ > 3/2`), no real conformal weight solves
    `Δ (3 - Δ) = μ²`. -/
theorem ctl_principal_series_no_real_dim {μ : ℝ} (hμ : 3 / 2 < μ) :
    ¬ ∃ Δ : ℝ, ds4ConformalPoly μ Δ = 0 := by
  rintro ⟨Δ, hΔ⟩
  unfold ds4ConformalPoly at hΔ
  nlinarith [sq_nonneg (Δ - 3 / 2)]

/-- Negative control 2: at the exact boundary `μ = 3/2`, no strict complementary-series weight
    `Δ < 3/2` exists. -/
theorem ctl_edge_three_halves_no_strict_complementary :
    ¬ ∃ Δ : ℝ, ds4ConformalPoly (3 / 2) Δ = 0 ∧ Δ < 3 / 2 := by
  rintro ⟨Δ, hΔ, hlt⟩
  have hEq := (ds4_complementary_edge_collapse Δ).mp hΔ
  linarith

/-- Negative control 3: at the `OM5` witness (`POS_S1_witness_9996`, Arb-certified
    `m₁^Schur / H₄ ∈ [9.54197, 9.54676]`), the lightest mode lies strictly in the principal series
    with no real conformal weight. -/
theorem ctl_s1_witness_in_principal_series {μ : ℝ}
    (hlo : (954197 : ℝ) / 100000 ≤ μ) (hhi : μ ≤ (954676 : ℝ) / 100000) :
    3 / 2 < μ ∧ ¬ ∃ Δ : ℝ, ds4ConformalPoly μ Δ = 0 := by
  have _ := hhi
  have hgt : 3 / 2 < μ := by linarith
  exact ⟨hgt, ctl_principal_series_no_real_dim hgt⟩

/-- Negative control 4: when the block coupling vanishes (`B = 0`), static Schur elimination
    reduces identically to the bare block `A`. -/
theorem ctl_schur_equal_when_uncoupled {n m : ℕ} (A : Matrix (Fin n) (Fin n) ℝ)
    (D : Matrix (Fin m) (Fin m) ℝ) (u : Fin n → ℝ) :
    quadForm (schurComplement A (0 : Matrix (Fin n) (Fin m) ℝ) D) u = quadForm A u := by
  simp [quadForm, schurComplement]

/-- Negative control 5: along `v₁ ≠ 0` itself, the rank-1 shift `α (K v₁)(K v₁)ᵀ` (`α > 0`, `K ≻ 0`)
    contributes a strictly positive penalty, showing the `K`-orthogonality hypothesis
    `v₁ ⬝ᵥ (K *ᵥ u) = 0` in `courant_fischer_rank1_lower` is essential and non-vacuous. -/
theorem ctl_courant_fischer_fails_along_v1 {n : ℕ} {α : ℝ} (hα : 0 < α)
    {K : Matrix (Fin n) (Fin n) ℝ} (hK : IsStrictPosDef K)
    {v₁ : Fin n → ℝ} (hv₁ : v₁ ≠ 0) :
    0 < quadForm (rankOneShift α K v₁) v₁ := by
  rw [rankOneShift_quadForm α hK.1 v₁ v₁]
  exact mul_pos hα (sq_pos_of_pos (hK.2 v₁ hv₁))

end SocrateAI.FrontierDS
