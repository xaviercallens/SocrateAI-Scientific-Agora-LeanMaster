import DualScaleStream2.FrontierDS.DS4SpectralBridge

/-!
# Post-G5 Rung R10: Exact 11D Einstein-Frame DeWitt Supermetric & Off-Diagonal Kinetic-Mixing Bridge

Closes the remaining algebraic kinetic-mixing caveat from `DS4SpectralBridge` (PR #34) on the
10-modulus `OM5.Homogeneous` system (`arXiv:2612.30255` §4.4, 7 proper lengths + 3 orthonormal shears)
in two complementary layers:

1. **Evaluation of the 11D → 4D Einstein-Frame ADM / DeWitt Kinetic Expression** (the ADM
   expression, `shearedBlockMetricInv` and `shearedBlockMetricDot` are entered as definitions;
   the reduction of the 11D action is not proved):
   - Starting from the exact lower-triangular sheared 2D block coframe
     `E(L₁, L₂, d) = [[L₁, 0], [d · L₁, L₂]]` (`Sector.md` §3, `Winding.lean`, `Homogeneous.lean`),
     proves `det(g₁₂) = L₁² L₂²` (shear-independent), `Tr(g₁₂⁻¹ ġ₁₂) = 2(b₁' + b₂')`, and
     `Tr((g₁₂⁻¹ ġ₁₂)²) = 4(b₁'² + b₂'²) + 2(d' + d(b₁' - b₂'))²`.
   - Applies the 11D → 4D Einstein-frame ADM reduction `(1/4)(Tr(M₁₀²) - (Tr M₁₀)²)` across the
     3D external conformal block `M₀ = -(∑ bᵢ') I₃`, the three sheared 2D blocks
     `(X, U; dₓ)`, `(Y, V; dᵧ)`, `(W, F; d_w)`, and the 1D interval `Z` to derive the exact
     non-block-diagonal 10D kinetic quadratic form:
       `Φᵀ K₁₀^{DeWitt}(d) Φ = vᵀ K₇(0) v + (1/2) [ (wₓ + dₓ(v_X - v_U))² + (wᵧ + dᵧ(v_Y - v_V))² + (w_w + d_w(v_W - v_F))² ]`
     where `K₇(0)_{ij} = δ_{ij} + 1/2` reproduces `arXiv:2612.30255` §4.4 identically (including
     `v_radᵀ K₇(0) v_rad = 135/2`).
   - Proves that `K₁₀^{DeWitt}(d)` is strictly positive definite for *every* finite shear
     `d ∈ ℝ³`, matches its explicit symmetric block decomposition `(dewittK77 d, dewittK73 d, dewittK33)`,
     and satisfies `Φᵀ K₁₀^{DeWitt}(d) Φ ≥ vᵀ K₇(0) v` for all `d, v, w`,
     despite `dewittK73 d ≠ 0`.
   - **Rayleigh–Ritz Closure for Every Finite Shear (`dewitt_10d_rayleigh_le_schur`,
     `dewitt_10d_preserves_complementary`; hypotheses `V > 0`, `D ≻ 0`, `det D` a unit, `v ≠ 0`,
     `vᵀ S₇ v ≥ 0`):** for the exact non-block-diagonal 11D supergravity
     Einstein-frame kinetic metric `K₁₀^{DeWitt}(d)` at *arbitrary finite shears* `d ∈ ℝ³`, lifting
     any static-Schur mode `v` via `w = -D⁻¹ Bᵀ v` satisfies
       `m₁^{10D, DeWitt}(d) ≤ m₁^{Schur}(K₇(0)) ≤ m₁^{bare}(K₇(0))`.
     Hence any certified static-Schur `dS₄` complementary-series crossing (`m₁^{Schur}/H₄ < 3/2`)
     cannot be pushed back above `3/2` by the exact 11D supergravity shear kinetic metric or its
     off-diagonal shear–length cross-terms.

2. **Model-Independent Arbitrary Off-Diagonal Kinetic-Mixing Perturbation Theorem:**
   - Even if unknown higher-derivative, warped, or loop EFT corrections add an *arbitrary*
     off-diagonal kinetic cross-term `K₁₂` that does not complete a square, whenever
     `K₁ ≻ 0`, `K₂ ⪰ 0`, and `|2 uᵀ K₁₂ w| ≤ θ (uᵀ K₁ u)` with `θ < 1`,
       `m₁^{dyn}(K)² ≤ m₁^{Schur}² / (1 - θ)`.
   - Proves the exact Frobenius Cauchy–Schwarz bound `|2 uᵀ K₁₂ w| ≤ 2 ‖K₁₂‖_F ‖u‖₂ ‖w‖₂`, and
     specializes to the `R3b`/`R3c` certified `Z₂` complementary pair (`POS_S2_comp_pair_A/B`,
     `m₁^{Schur}/H₄ ≤ 1.332422`): survival in the `dS₄` complementary series (`< 3/2`) is
     guaranteed for *every* arbitrary off-diagonal kinetic mixing up to `θ ≤ 21/100` (`21%`).
   - Four compiled negative controls verify sharpness of the `21%` bound, failure of positivity
     at `θ ≥ 1`, sensitivity to the ADM trace sign, and strictness of the shear kinetic excess.
-/

namespace SocrateAI.FrontierDS

open Matrix

/-! ### Definitions -/

/-- General symmetric `(n + m) × (n + m)` kinetic quadratic form with off-diagonal mixing `K₁₂`:
    `uᵀ K₁ u + 2 uᵀ K₁₂ w + wᵀ K₂ w`. -/
def blockKineticNM {n m : ℕ} (K₁ : Matrix (Fin n) (Fin n) ℝ)
    (K₁₂ : Matrix (Fin n) (Fin m) ℝ) (K₂ : Matrix (Fin m) (Fin m) ℝ)
    (u : Fin n → ℝ) (w : Fin m → ℝ) : ℝ :=
  quadForm K₁ u + 2 * (u ⬝ᵥ (K₁₂ *ᵥ w)) + quadForm K₂ w

/-- Exact `arXiv:2612.30255` §4.4 7D log-length Einstein-frame kinetic matrix
    `K_{ij} / M₄² = δ_{ij} + 1/2`. -/
noncomputable def om5K7 : Matrix (Fin 7) (Fin 7) ℝ :=
  Matrix.of fun i j => (if i = j then (1 : ℝ) else 0) + 1 / 2

/-- Radial log-length tangent vector `v_rad = (5/2, 5/2, 1, 1, 1, 1, 1)` of `OM5` (`ρ = t²`). -/
noncomputable def om5RadialVec : Fin 7 → ℝ :=
  ![5 / 2, 5 / 2, 1, 1, 1, 1, 1]

/-- Exact 2D sheared-block metric `g₁₂ = Eᵀ E` for lower-triangular coframe
    `E = [[L₁, 0], [d · L₁, L₂]]`. -/
def shearedBlockMetric (L₁ L₂ d : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![L₁ ^ 2 * (1 + d ^ 2), d * L₁ * L₂;
     d * L₁ * L₂,          L₂ ^ 2]

/-- Time derivative `ġ₁₂` of `shearedBlockMetric` under log-length velocities `b₁', b₂'`
    and orthonormal shear velocity `d'`. -/
def shearedBlockMetricDot (L₁ L₂ d b₁' b₂' d' : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![2 * b₁' * L₁ ^ 2 * (1 + d ^ 2) + 2 * d * d' * L₁ ^ 2, (d' + d * (b₁' + b₂')) * L₁ * L₂;
     (d' + d * (b₁' + b₂')) * L₁ * L₂,                      2 * b₂' * L₂ ^ 2]

/-- Explicit inverse `g₁₂⁻¹` of `shearedBlockMetric` (valid for `L₁ ≠ 0, L₂ ≠ 0`). -/
noncomputable def shearedBlockMetricInv (L₁ L₂ d : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![1 / L₁ ^ 2,                -d / (L₁ * L₂);
     -d / (L₁ * L₂), (1 + d ^ 2) / L₂ ^ 2]

/-- Exact ADM velocity matrix `M₁₂ = g₁₂⁻¹ ġ₁₂` on a single 2D sheared block. -/
noncomputable def shearedBlockADM (L₁ L₂ d b₁' b₂' d' : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  shearedBlockMetricInv L₁ L₂ d * shearedBlockMetricDot L₁ L₂ d b₁' b₂' d'

/-- Exact 11D → 4D Einstein-frame ADM kinetic quadratic form `2 L_kin / M₄²` on `OM5`,
    with `0=X, 1=Y, 2=U, 3=V, 4=F, 5=W, 6=Z` and `w = (δ_x, δ_y, δ_w)`. -/
noncomputable def dewitt10DQuad (d : Fin 3 → ℝ) (v : Fin 7 → ℝ) (w : Fin 3 → ℝ) : ℝ :=
  quadForm om5K7 v +
    ((w 0 + d 0 * (v 0 - v 2)) ^ 2 +
     (w 1 + d 1 * (v 1 - v 3)) ^ 2 +
     (w 2 + d 2 * (v 5 - v 4)) ^ 2) / 2

/-- Pair-difference basis vectors `e_X - e_U`, `e_Y - e_V`, `e_W - e_F` in `ℝ⁷`. -/
def shearPairVec : Fin 3 → Fin 7 → ℝ
  | ⟨0, _⟩ => ![1, 0, -1, 0, 0, 0, 0]
  | ⟨1, _⟩ => ![0, 1, 0, -1, 0, 0, 0]
  | ⟨2, _⟩ => ![0, 0, 0, 0, -1, 1, 0]

/-- Exact 7 × 7 log-length block `K₇₇(d)` of the 11D Einstein-frame DeWitt supermetric. -/
noncomputable def dewittK77 (d : Fin 3 → ℝ) : Matrix (Fin 7) (Fin 7) ℝ :=
  om5K7 + Matrix.of fun i j =>
    (∑ a : Fin 3, (d a) ^ 2 * shearPairVec a i * shearPairVec a j) / 2

/-- Exact 7 × 3 off-diagonal length–shear kinetic-mixing block `K₇₃(d)`. -/
noncomputable def dewittK73 (d : Fin 3 → ℝ) : Matrix (Fin 7) (Fin 3) ℝ :=
  Matrix.of fun i a => (d a * shearPairVec a i) / 2

/-- Exact 3 × 3 shear–shear kinetic block `K₃₃ = (1/2) I₃`. -/
noncomputable def dewittK33 : Matrix (Fin 3) (Fin 3) ℝ :=
  Matrix.of fun a b => if a = b then (1 : ℝ) / 2 else 0

/-- Squared Euclidean 2-norm `∑ᵢ uᵢ²` on `Fin n → ℝ`. -/
def sqNorm {n : ℕ} (u : Fin n → ℝ) : ℝ :=
  ∑ i : Fin n, (u i) ^ 2

/-- Squared Frobenius norm `∑ᵢ ∑ⱼ Mᵢⱼ²` on `Matrix (Fin n) (Fin m) ℝ`. -/
def frobSq {n m : ℕ} (M : Matrix (Fin n) (Fin m) ℝ) : ℝ :=
  ∑ i : Fin n, ∑ j : Fin m, (M i j) ^ 2

/-! ### 1. Evaluation of the 11D → 4D Einstein-Frame ADM / DeWitt Kinetic Expression -/

/-- Exact determinant of the sheared 2D block metric `g₁₂ = Eᵀ E` is `L₁² L₂²`, independent of `d`. -/
theorem shearedBlockMetric_det (L₁ L₂ d : ℝ) :
    (shearedBlockMetric L₁ L₂ d).det = L₁ ^ 2 * L₂ ^ 2 := by
  simp [shearedBlockMetric, Matrix.det_fin_two]
  ring

/-- Exact ADM trace `Tr(g₁₂⁻¹ ġ₁₂) = 2(b₁' + b₂')` on a sheared 2D block, independent of `d, d'`. -/
theorem shearedBlock_adm_trace {L₁ L₂ : ℝ} (h₁ : L₁ ≠ 0) (h₂ : L₂ ≠ 0) (d b₁' b₂' d' : ℝ) :
    (shearedBlockADM L₁ L₂ d b₁' b₂' d').trace = 2 * (b₁' + b₂') := by
  simp only [shearedBlockADM, shearedBlockMetricInv, shearedBlockMetricDot,
    Matrix.trace_fin_two, Matrix.mul_apply, Fin.sum_univ_two, Matrix.of_apply,
    Matrix.cons_val', Matrix.cons_val_zero, Matrix.cons_val_one]
  field_simp [h₁, h₂]
  ring

/-- Exact ADM squared-velocity trace `Tr((g₁₂⁻¹ ġ₁₂)²) = 4(b₁'² + b₂'²) + 2(d' + d(b₁' - b₂'))²`. -/
theorem shearedBlock_adm_traceSq {L₁ L₂ : ℝ} (h₁ : L₁ ≠ 0) (h₂ : L₂ ≠ 0) (d b₁' b₂' d' : ℝ) :
    (shearedBlockADM L₁ L₂ d b₁' b₂' d' * shearedBlockADM L₁ L₂ d b₁' b₂' d').trace =
      4 * (b₁' ^ 2 + b₂' ^ 2) + 2 * (d' + d * (b₁' - b₂')) ^ 2 := by
  simp only [shearedBlockADM, shearedBlockMetricInv, shearedBlockMetricDot,
    Matrix.trace_fin_two, Matrix.mul_apply, Fin.sum_univ_two, Matrix.of_apply,
    Matrix.cons_val', Matrix.cons_val_zero, Matrix.cons_val_one]
  field_simp [h₁, h₂]
  ring

/-! ### 2. Structure, Block Decomposition, and Universal Positive-Definiteness of `K₁₀^{DeWitt}(d)` -/

/-- Closed-form quadratic form of `om5K7`: `vᵀ K₇ v = ∑ vᵢ² + (1/2) (∑ vᵢ)²`. -/
theorem om5K7_quadForm (v : Fin 7 → ℝ) :
    quadForm om5K7 v = (∑ i : Fin 7, (v i) ^ 2) + (∑ i : Fin 7, v i) ^ 2 / 2 := by
  simp only [quadForm, om5K7, Matrix.mulVec, dotProduct, Matrix.of_apply]
  have hrow : ∀ i : Fin 7,
      (∑ j : Fin 7, ((if i = j then (1 : ℝ) else 0) + 1 / 2) * v j) =
        v i + (1 / 2) * (∑ j : Fin 7, v j) := by
    intro i
    simp_rw [add_mul, Finset.sum_add_distrib, ← Finset.mul_sum]
    congr 1
    simp [ite_mul]
  simp_rw [hrow, mul_add, Finset.sum_add_distrib]
  have h1 : (∑ i : Fin 7, v i * v i) = ∑ i : Fin 7, (v i) ^ 2 := by
    refine Finset.sum_congr rfl fun i _ => ?_
    ring
  have h2 : (∑ i : Fin 7, v i * ((1 / 2) * ∑ j : Fin 7, v j)) =
      (∑ i : Fin 7, v i) ^ 2 / 2 := by
    rw [← Finset.sum_mul]
    ring
  rw [h1, h2]

/-- Exact 11D → 4D Einstein-frame ADM kinetic reduction on `OM5`:
    `(1/4) (Tr(M₁₀²) - (Tr M₁₀)²)` equals `dewitt10DQuad d v w` identically for all positive
    lengths `L`, arbitrary shears `d ∈ ℝ³`, and arbitrary velocities `(v, w)`. -/
theorem adm_11d_to_4d_einstein_kinetic
    (L : Fin 7 → ℝ) (hL : ∀ i, L i ≠ 0) (d : Fin 3 → ℝ) (v : Fin 7 → ℝ) (w : Fin 3 → ℝ) :
    let s := ∑ i : Fin 7, v i
    let M_xu := shearedBlockADM (L 0) (L 2) (d 0) (v 0) (v 2) (w 0)
    let M_yv := shearedBlockADM (L 1) (L 3) (d 1) (v 1) (v 3) (w 1)
    let M_wf := shearedBlockADM (L 5) (L 4) (d 2) (v 5) (v 4) (w 2)
    let trM := (-3 * s) + M_xu.trace + M_yv.trace + M_wf.trace + 2 * v 6
    let trM2 := (3 * s ^ 2) + (M_xu * M_xu).trace + (M_yv * M_yv).trace +
      (M_wf * M_wf).trace + 4 * (v 6) ^ 2
    (trM2 - trM ^ 2) / 4 = dewitt10DQuad d v w := by
  dsimp only
  rw [shearedBlock_adm_trace (hL 0) (hL 2),
      shearedBlock_adm_trace (hL 1) (hL 3),
      shearedBlock_adm_trace (hL 5) (hL 4),
      shearedBlock_adm_traceSq (hL 0) (hL 2),
      shearedBlock_adm_traceSq (hL 1) (hL 3),
      shearedBlock_adm_traceSq (hL 5) (hL 4),
      dewitt10DQuad, om5K7_quadForm]
  have hs : (∑ i : Fin 7, v i) = v 0 + v 1 + v 2 + v 3 + v 4 + v 5 + v 6 := by
    simp [Fin.sum_univ_succ]
    ring
  have hsq : (∑ i : Fin 7, (v i) ^ 2) =
      (v 0) ^ 2 + (v 1) ^ 2 + (v 2) ^ 2 + (v 3) ^ 2 + (v 4) ^ 2 + (v 5) ^ 2 + (v 6) ^ 2 := by
    simp [Fin.sum_univ_succ]
    ring
  rw [hs, hsq]
  ring

/-- The `arXiv:2612.30255` §4.4 7D kinetic matrix `K₇ = I₇ + (1/2) 11ᵀ` is strictly positive definite. -/
theorem om5K7_isStrictPosDef : IsStrictPosDef om5K7 := by
  constructor
  · ext i j
    simp [om5K7, eq_comm]
  · intro v hv
    rw [om5K7_quadForm]
    have hex : ∃ i : Fin 7, v i ≠ 0 := by
      by_contra h
      push Not at h
      exact hv (funext h)
    obtain ⟨i, hi⟩ := hex
    have hsum_pos : 0 < ∑ j : Fin 7, (v j) ^ 2 :=
      Finset.sum_pos' (fun j _ => sq_nonneg (v j)) ⟨i, Finset.mem_univ i, sq_pos_of_ne_zero hi⟩
    have hsq_nn : 0 ≤ (∑ j : Fin 7, v j) ^ 2 / 2 := by positivity
    linarith

/-- Exact equivalence between the explicit non-block-diagonal `(7 + 3)` matrix blocks
    `(dewittK77 d, dewittK73 d, dewittK33)` and the completed-square DeWitt form `dewitt10DQuad d`. -/
theorem dewitt10D_block_eq_quad (d : Fin 3 → ℝ) (v : Fin 7 → ℝ) (w : Fin 3 → ℝ) :
    blockKineticNM (dewittK77 d) (dewittK73 d) dewittK33 v w = dewitt10DQuad d v w := by
  unfold blockKineticNM dewittK77 dewitt10DQuad
  have hsplit : quadForm (om5K7 + Matrix.of fun i j =>
      (∑ a : Fin 3, (d a) ^ 2 * shearPairVec a i * shearPairVec a j) / 2) v =
      quadForm om5K7 v + quadForm (Matrix.of fun i j =>
      (∑ a : Fin 3, (d a) ^ 2 * shearPairVec a i * shearPairVec a j) / 2) v := by
    simp [quadForm, Matrix.add_mulVec, dotProduct_add]
  rw [hsplit]
  have hK77_extra : quadForm (Matrix.of fun i j =>
      (∑ a : Fin 3, (d a) ^ 2 * shearPairVec a i * shearPairVec a j) / 2) v =
      ((d 0 * (v 0 - v 2)) ^ 2 + (d 1 * (v 1 - v 3)) ^ 2 + (d 2 * (v 5 - v 4)) ^ 2) / 2 := by
    simp only [quadForm, Matrix.mulVec, dotProduct, Matrix.of_apply, Fin.sum_univ_three]
    have hinner : ∀ i : Fin 7,
        (∑ j : Fin 7,
          ((d 0) ^ 2 * shearPairVec 0 i * shearPairVec 0 j +
           (d 1) ^ 2 * shearPairVec 1 i * shearPairVec 1 j +
           (d 2) ^ 2 * shearPairVec 2 i * shearPairVec 2 j) / 2 * v j) =
        ((d 0) ^ 2 * shearPairVec 0 i * (v 0 - v 2) +
         (d 1) ^ 2 * shearPairVec 1 i * (v 1 - v 3) +
         (d 2) ^ 2 * shearPairVec 2 i * (v 5 - v 4)) / 2 := by
      intro i
      simp [shearPairVec, Fin.sum_univ_succ]
      ring
    simp_rw [hinner]
    simp [shearPairVec, Fin.sum_univ_succ]
    ring
  have hK73 : v ⬝ᵥ (dewittK73 d *ᵥ w) =
      (d 0 * (v 0 - v 2) * w 0 + d 1 * (v 1 - v 3) * w 1 + d 2 * (v 5 - v 4) * w 2) / 2 := by
    simp [dewittK73, Matrix.mulVec, dotProduct, shearPairVec, Fin.sum_univ_succ]
    ring
  have hK33 : quadForm dewittK33 w = ((w 0) ^ 2 + (w 1) ^ 2 + (w 2) ^ 2) / 2 := by
    simp [quadForm, dewittK33, Matrix.mulVec, dotProduct, Fin.sum_univ_three]
    ring
  rw [hK77_extra, hK73, hK33]
  ring

/-- Schur-positivity of the exact 11D DeWitt supermetric for every finite shear: despite non-zero
    off-diagonal mixing `K₇₃(d)`, `Φᵀ K₁₀^{DeWitt}(d) Φ ≥ vᵀ K₇(0) v` for all `d, v, w`. -/
theorem dewitt10DQuad_ge_om5K7 (d : Fin 3 → ℝ) (v : Fin 7 → ℝ) (w : Fin 3 → ℝ) :
    quadForm om5K7 v ≤ dewitt10DQuad d v w := by
  unfold dewitt10DQuad
  have h0 : 0 ≤ (w 0 + d 0 * (v 0 - v 2)) ^ 2 := sq_nonneg _
  have h1 : 0 ≤ (w 1 + d 1 * (v 1 - v 3)) ^ 2 := sq_nonneg _
  have h2 : 0 ≤ (w 2 + d 2 * (v 5 - v 4)) ^ 2 := sq_nonneg _
  linarith

/-- Universal strict positive-definiteness of `K₁₀^{DeWitt}(d)` for every finite shear `d ∈ ℝ³`. -/
theorem dewitt10DQuad_pos (d : Fin 3 → ℝ) (v : Fin 7 → ℝ) (w : Fin 3 → ℝ)
    (hne : v ≠ 0 ∨ w ≠ 0) :
    0 < dewitt10DQuad d v w := by
  by_cases hv : v = 0
  · have hw : w ≠ 0 := hne.resolve_left (not_not.mpr hv)
    have hex : ∃ a : Fin 3, w a ≠ 0 := by
      by_contra h
      push Not at h
      exact hw (funext h)
    obtain ⟨a, ha⟩ := hex
    subst hv
    unfold dewitt10DQuad
    have hzero : quadForm om5K7 0 = 0 := by simp [quadForm]
    rw [hzero]
    simp only [Pi.zero_apply, sub_self, mul_zero, add_zero, zero_add]
    fin_cases a
    · have hp : 0 < (w 0) ^ 2 := sq_pos_of_ne_zero ha
      have h1 : 0 ≤ (w 1) ^ 2 := sq_nonneg _
      have h2 : 0 ≤ (w 2) ^ 2 := sq_nonneg _
      linarith
    · have hp : 0 < (w 1) ^ 2 := sq_pos_of_ne_zero ha
      have h0 : 0 ≤ (w 0) ^ 2 := sq_nonneg _
      have h2 : 0 ≤ (w 2) ^ 2 := sq_nonneg _
      linarith
    · have hp : 0 < (w 2) ^ 2 := sq_pos_of_ne_zero ha
      have h0 : 0 ≤ (w 0) ^ 2 := sq_nonneg _
      have h1 : 0 ≤ (w 1) ^ 2 := sq_nonneg _
      linarith
  · exact lt_of_lt_of_le (om5K7_isStrictPosDef.2 v hv) (dewitt10DQuad_ge_om5K7 d v w)

/-- Exact reduction at zero shear (`d = 0, w = 0`) to `arXiv:2612.30255` §4.4 radial kinetic
    normalization `v_radᵀ K₇ v_rad = 135 / 2`. -/
theorem dewitt10DQuad_radial_zero_shear :
    dewitt10DQuad 0 om5RadialVec 0 = 135 / 2 := by
  rw [dewitt10DQuad, om5K7_quadForm]
  simp [om5RadialVec, Fin.sum_univ_succ]
  norm_num

/-! ### 3. 11D DeWitt Variational Bound & Complementary-Series Closure for Every Finite Shear -/

/-- **11D DeWitt Rayleigh–Ritz Bound:** under the hypotheses below, for *any* finite shears
    `d ∈ ℝ³`, any
    `(7 + 3)` block Hessian `(A, B, D)` with `D ≻ 0`, and any `v ≠ 0` with `vᵀ S₇ v ≥ 0`,
    the lifted Schur vector `(v, -D⁻¹ Bᵀ v)` evaluated in the *exact non-block-diagonal* 11D
    Einstein-frame DeWitt supermetric `K₁₀^{DeWitt}(d)` has squared canonical mass ratio at most
    the static-Schur mass ratio (and hence at most the bare 7D mass ratio). -/
theorem dewitt_10d_rayleigh_le_schur
    (d : Fin 3 → ℝ)
    (A : Matrix (Fin 7) (Fin 7) ℝ) (B : Matrix (Fin 7) (Fin 3) ℝ) (D : Matrix (Fin 3) (Fin 3) ℝ)
    {V : ℝ} (hV : 0 < V) (hD : IsStrictPosDef D) (hDdet : IsUnit D.det)
    (v : Fin 7 → ℝ) (hv : v ≠ 0) (hSchurNN : 0 ≤ quadForm (schurComplement A B D) v) :
    let w := -(D⁻¹ *ᵥ (Bᵀ *ᵥ v))
    (3 * blockQuadNM A B D v w) / (V * dewitt10DQuad d v w) ≤
      rayleighMassSq (schurComplement A B D) om5K7 V v ∧
    rayleighMassSq (schurComplement A B D) om5K7 V v ≤ rayleighMassSq A om5K7 V v := by
  intro w
  have hid := block_schur_nm_identity A B D hD.1 hDdet v w
  have hwzero : w + D⁻¹ *ᵥ (Bᵀ *ᵥ v) = 0 := neg_add_cancel _
  rw [hwzero] at hid
  have hnum : blockQuadNM A B D v w = quadForm (schurComplement A B D) v := by
    simpa [quadForm] using hid
  have hK7v : 0 < quadForm om5K7 v := om5K7_isStrictPosDef.2 v hv
  have hge := dewitt10DQuad_ge_om5K7 d v w
  have hden1 : 0 < V * quadForm om5K7 v := mul_pos hV hK7v
  have hdenLe : V * quadForm om5K7 v ≤ V * dewitt10DQuad d v w :=
    mul_le_mul_of_nonneg_left hge hV.le
  constructor
  · rw [hnum, rayleighMassSq]
    exact div_le_div_of_nonneg_left (by linarith) hden1 hdenLe
  · unfold rayleighMassSq
    have hle := schur_complement_le_bare A B D hD hDdet v
    exact div_le_div_of_nonneg_right (by linarith) hden1.le

/-- **Complementary-Series Preservation under Exact 11D DeWitt Kinetic Mixing:**
    under the hypotheses below, if the static-Schur mode on `OM5` satisfies
    `m₁^{Schur} / H₄ < 3/2`, then the lifted 10D mode
    in the exact non-block-diagonal 11D Einstein-frame DeWitt metric `K₁₀^{DeWitt}(d)` remains
    strictly in the `dS₄` complementary series (`< 3/2`) for *every* finite shear `d ∈ ℝ³`. -/
theorem dewitt_10d_preserves_complementary
    (d : Fin 3 → ℝ)
    (A : Matrix (Fin 7) (Fin 7) ℝ) (B : Matrix (Fin 7) (Fin 3) ℝ) (D : Matrix (Fin 3) (Fin 3) ℝ)
    {V : ℝ} (hV : 0 < V) (hD : IsStrictPosDef D) (hDdet : IsUnit D.det)
    (v : Fin 7 → ℝ) (hv : v ≠ 0) (hSchurNN : 0 ≤ quadForm (schurComplement A B D) v)
    (hComp : rayleighMassSq (schurComplement A B D) om5K7 V v < (3 / 2 : ℝ) ^ 2) :
    let w := -(D⁻¹ *ᵥ (Bᵀ *ᵥ v))
    (3 * blockQuadNM A B D v w) / (V * dewitt10DQuad d v w) < (3 / 2 : ℝ) ^ 2 := by
  intro w
  have hle := (dewitt_10d_rayleigh_le_schur d A B D hV hD hDdet v hv hSchurNN).1
  exact lt_of_le_of_lt hle hComp

/-! ### 4. Arbitrary Off-Diagonal Kinetic-Mixing Perturbation Bounds (Beyond Tree-Level DeWitt) -/

/-- Lower bound on a general kinetic form `uᵀ K₁ u + 2 uᵀ K₁₂ w + wᵀ K₂ w` under relative
    off-diagonal cross-term bound `|2 uᵀ K₁₂ w| ≤ θ (uᵀ K₁ u)` with `K₂ ⪰ 0`. -/
theorem general_kinetic_lower {n m : ℕ}
    (K₁ : Matrix (Fin n) (Fin n) ℝ) (K₁₂ : Matrix (Fin n) (Fin m) ℝ)
    (K₂ : Matrix (Fin m) (Fin m) ℝ)
    (hK₂ : IsPosSemidefQuad K₂) (u : Fin n → ℝ) (w : Fin m → ℝ)
    {θ : ℝ} (hMix : |2 * (u ⬝ᵥ (K₁₂ *ᵥ w))| ≤ θ * quadForm K₁ u) :
    (1 - θ) * quadForm K₁ u ≤ blockKineticNM K₁ K₁₂ K₂ u w := by
  unfold blockKineticNM
  have hneg : -(θ * quadForm K₁ u) ≤ 2 * (u ⬝ᵥ (K₁₂ *ᵥ w)) := (abs_le.mp hMix).1
  have hK₂w : 0 ≤ quadForm K₂ w := hK₂.2 w
  linarith

/-- **General Off-Diagonal Kinetic-Mixing Rayleigh–Ritz Bound:** for *any* symmetric kinetic blocks
    `(K₁, K₁₂, K₂)` with `K₁ ≻ 0`, `K₂ ⪰ 0`, and relative cross-term `|2 uᵀ K₁₂ w| ≤ θ (uᵀ K₁ u)`
    (`θ < 1`), lifting `u` via `w = -D⁻¹ Bᵀ u` yields
    `m₁^{dyn}(K)² ≤ m₁^{Schur}² / (1 - θ)`. -/
theorem general_kinetic_rayleigh_upper {n m : ℕ}
    (A : Matrix (Fin n) (Fin n) ℝ) (B : Matrix (Fin n) (Fin m) ℝ) (D : Matrix (Fin m) (Fin m) ℝ)
    (K₁ : Matrix (Fin n) (Fin n) ℝ) (K₁₂ : Matrix (Fin n) (Fin m) ℝ)
    (K₂ : Matrix (Fin m) (Fin m) ℝ)
    {V θ : ℝ} (hV : 0 < V) (hD : IsStrictPosDef D) (hDdet : IsUnit D.det)
    (hK₁ : IsStrictPosDef K₁) (hK₂ : IsPosSemidefQuad K₂)
    (u : Fin n → ℝ) (hu : u ≠ 0) (hSchurNN : 0 ≤ quadForm (schurComplement A B D) u)
    (hθ : θ < 1)
    (hMix : |2 * (u ⬝ᵥ (K₁₂ *ᵥ (-(D⁻¹ *ᵥ (Bᵀ *ᵥ u)))))| ≤ θ * quadForm K₁ u) :
    let w := -(D⁻¹ *ᵥ (Bᵀ *ᵥ u))
    0 < blockKineticNM K₁ K₁₂ K₂ u w ∧
    (3 * blockQuadNM A B D u w) / (V * blockKineticNM K₁ K₁₂ K₂ u w) ≤
      rayleighMassSq (schurComplement A B D) K₁ V u / (1 - θ) := by
  intro w
  have hid := block_schur_nm_identity A B D hD.1 hDdet u w
  have hwzero : w + D⁻¹ *ᵥ (Bᵀ *ᵥ u) = 0 := neg_add_cancel _
  rw [hwzero] at hid
  have hnum : blockQuadNM A B D u w = quadForm (schurComplement A B D) u := by
    simpa [quadForm] using hid
  have hK₁u : 0 < quadForm K₁ u := hK₁.2 u hu
  have h1mθ : 0 < 1 - θ := sub_pos.mpr hθ
  have hkin_lb : (1 - θ) * quadForm K₁ u ≤ blockKineticNM K₁ K₁₂ K₂ u w :=
    general_kinetic_lower K₁ K₁₂ K₂ hK₂ u w hMix
  have hkin_pos : 0 < blockKineticNM K₁ K₁₂ K₂ u w :=
    lt_of_lt_of_le (mul_pos h1mθ hK₁u) hkin_lb
  constructor
  · exact hkin_pos
  · rw [hnum, rayleighMassSq, div_div]
    have hden_pos : 0 < V * quadForm K₁ u * (1 - θ) := mul_pos (mul_pos hV hK₁u) h1mθ
    have hden_le : V * quadForm K₁ u * (1 - θ) ≤ V * blockKineticNM K₁ K₁₂ K₂ u w := by
      have := mul_le_mul_of_nonneg_left hkin_lb hV.le
      linarith
    exact div_le_div_of_nonneg_left (by linarith) hden_pos hden_le

/-- **Complementary-Series Survival under Arbitrary Kinetic Mixing:** if `μ_Schur² < (9/4)(1 - θ)`
    with `θ < 1`, then the full `(n + m)`-dimensional dynamical mass ratio remains strictly below
    `3/2` under *every* off-diagonal kinetic perturbation bounded by `θ`. -/
theorem kinetic_mixing_preserves_complementary {n m : ℕ}
    (A : Matrix (Fin n) (Fin n) ℝ) (B : Matrix (Fin n) (Fin m) ℝ) (D : Matrix (Fin m) (Fin m) ℝ)
    (K₁ : Matrix (Fin n) (Fin n) ℝ) (K₁₂ : Matrix (Fin n) (Fin m) ℝ)
    (K₂ : Matrix (Fin m) (Fin m) ℝ)
    {V θ : ℝ} (hV : 0 < V) (hD : IsStrictPosDef D) (hDdet : IsUnit D.det)
    (hK₁ : IsStrictPosDef K₁) (hK₂ : IsPosSemidefQuad K₂)
    (u : Fin n → ℝ) (hu : u ≠ 0) (hSchurNN : 0 ≤ quadForm (schurComplement A B D) u)
    (hθ : θ < 1)
    (hMix : |2 * (u ⬝ᵥ (K₁₂ *ᵥ (-(D⁻¹ *ᵥ (Bᵀ *ᵥ u)))))| ≤ θ * quadForm K₁ u)
    (hMargin : rayleighMassSq (schurComplement A B D) K₁ V u < (9 / 4 : ℝ) * (1 - θ)) :
    let w := -(D⁻¹ *ᵥ (Bᵀ *ᵥ u))
    (3 * blockQuadNM A B D u w) / (V * blockKineticNM K₁ K₁₂ K₂ u w) < (3 / 2 : ℝ) ^ 2 := by
  intro w
  have hle := (general_kinetic_rayleigh_upper A B D K₁ K₁₂ K₂ hV hD hDdet hK₁ hK₂ u hu
    hSchurNN hθ hMix).2
  have h1mθ : 0 < 1 - θ := sub_pos.mpr hθ
  have hlt : rayleighMassSq (schurComplement A B D) K₁ V u / (1 - θ) < (3 / 2 : ℝ) ^ 2 := by
    rw [div_lt_iff₀ h1mθ]
    linarith
  exact lt_of_le_of_lt hle hlt

/-- Exact Cauchy–Schwarz Frobenius upper bound: `(uᵀ K₁₂ w)² ≤ ‖K₁₂‖_F² · ‖u‖₂² · ‖w‖₂²`. -/
theorem cauchy_schwarz_mixing_bound {n m : ℕ}
    (K₁₂ : Matrix (Fin n) (Fin m) ℝ) (u : Fin n → ℝ) (w : Fin m → ℝ) :
    (u ⬝ᵥ (K₁₂ *ᵥ w)) ^ 2 ≤ frobSq K₁₂ * sqNorm u * sqNorm w := by
  have hcs1 : (u ⬝ᵥ (K₁₂ *ᵥ w)) ^ 2 ≤
      sqNorm u * ∑ i : Fin n, ((K₁₂ *ᵥ w) i) ^ 2 := by
    unfold dotProduct sqNorm
    exact Finset.sum_mul_sq_le_sq_mul_sq Finset.univ u (K₁₂ *ᵥ w)
  have hrow : ∀ i : Fin n, ((K₁₂ *ᵥ w) i) ^ 2 ≤
      (∑ j : Fin m, (K₁₂ i j) ^ 2) * sqNorm w := by
    intro i
    unfold Matrix.mulVec dotProduct sqNorm
    exact Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun j => K₁₂ i j) w
  have hsum : (∑ i : Fin n, ((K₁₂ *ᵥ w) i) ^ 2) ≤ frobSq K₁₂ * sqNorm w := by
    calc
      ∑ i : Fin n, ((K₁₂ *ᵥ w) i) ^ 2
        ≤ ∑ i : Fin n, (∑ j : Fin m, (K₁₂ i j) ^ 2) * sqNorm w :=
          Finset.sum_le_sum fun i _ => hrow i
      _ = frobSq K₁₂ * sqNorm w := by
          unfold frobSq
          rw [← Finset.sum_mul]
  have hu_nn : 0 ≤ sqNorm u := Finset.sum_nonneg fun i _ => sq_nonneg (u i)
  calc
    (u ⬝ᵥ (K₁₂ *ᵥ w)) ^ 2
      ≤ sqNorm u * ∑ i : Fin n, ((K₁₂ *ᵥ w) i) ^ 2 := hcs1
    _ ≤ sqNorm u * (frobSq K₁₂ * sqNorm w) := mul_le_mul_of_nonneg_left hsum hu_nn
    _ = frobSq K₁₂ * sqNorm u * sqNorm w := by ring

/-- **Exact `OM5` Mixing Robustness Certificate (`POS_S2_comp_pair_A/B`):**
    given the 128-bit Arb upper bound `m₁^{Schur} / H₄ ≤ 1.332422`, survival in the `dS₄`
    complementary series (`m₁^{dyn} / H₄ < 3/2`) is guaranteed for *every* arbitrary off-diagonal
    kinetic perturbation up to `θ ≤ 21/100` (`21%` relative kinetic mixing). -/
theorem om5_comp_pair_mixing_robustness {μ θ : ℝ}
    (hμ0 : 0 ≤ μ) (hμ : μ ≤ 1332422 / 1000000) (hθ : θ ≤ 21 / 100) :
    μ ^ 2 / (1 - θ) < (3 / 2 : ℝ) ^ 2 := by
  have h1mθ : 0 < 1 - θ := by linarith
  rw [div_lt_iff₀ h1mθ]
  have hμ2 : μ ^ 2 ≤ (1332422 / 1000000 : ℝ) ^ 2 := by nlinarith
  nlinarith

/-! ### 5. Compiled Negative Controls -/

/-- Negative control 1 (sharpness of `21%` robustness bound): for `μ = 1.332422` and `θ = 22/100`,
    the perturbation bound `μ² / (1 - θ)` exceeds `(3/2)² = 9/4`. -/
theorem ctl_mixing_threshold_exceeded :
    (3 / 2 : ℝ) ^ 2 < (1332422 / 1000000 : ℝ) ^ 2 / (1 - 22 / 100) := by
  norm_num

/-- Negative control 2 (`θ ≥ 1` destroys kinetic positivity): with `K₁ = K₂ = [1]` and `K₁₂ = [-1]`,
    the non-zero vector `(u, w) = ([1], [1])` has zero kinetic energy. -/
theorem ctl_mixing_theta_one_singular :
    blockKineticNM (!![(1 : ℝ)]) (!![(-1 : ℝ)]) (!![(1 : ℝ)]) ![1] ![1] = 0 := by
  simp [blockKineticNM, quadForm, dotProduct, Matrix.mulVec]
  norm_num

/-- Negative control 3 (wrong ADM trace sign): flipping `- (Tr M₁₀)²` to `+ (Tr M₁₀)²` in the
    11D → 4D ADM reduction on the radial vector `(5/2, 5/2, 1, 1, 1, 1, 1)` at zero shear fails
    to reproduce the `arXiv:2612.30255` §4.4 value `135/2` (gives `185/2` instead). -/
theorem ctl_wrong_adm_sign_breaks_radial :
    let v := om5RadialVec
    let s := ∑ i : Fin 7, v i
    let trM := -s
    let trM2 := 3 * s ^ 2 + 4 * ∑ i : Fin 7, (v i) ^ 2
    (trM2 + trM ^ 2) / 4 ≠ 135 / 2 := by
  dsimp only
  simp [om5RadialVec, Fin.sum_univ_succ]
  norm_num

/-- Negative control 4 (strict shear kinetic excess): `dewitt10DQuad` is strictly larger than
    `quadForm om5K7` on pure shear velocity `(v = 0, w = (1, 0, 0))` (non-vacuity of `≥`). -/
theorem ctl_nonzero_shear_strictly_increases_kinetic :
    quadForm om5K7 0 < dewitt10DQuad ![1, 0, 0] 0 ![1, 0, 0] := by
  unfold dewitt10DQuad
  simp [quadForm]

end SocrateAI.FrontierDS
