import DualScaleStream2.TDuality.NilmanifoldHFlux

/-!
# Post-G5 Rung R7 (C5): Complete `O(3,3;ℤ)` Non-Geometric T-Fold Chain (`H → f → Q`)

Extends `DualScaleStream2.TDuality.NilmanifoldHFlux` (C4, `H_{012} → f^1_{02}`) by applying
the second factorized T-duality `D₀ ∈ O(3,3;ℤ)` along the `x` (`0 : Fin 3`) isometry circle,
formalizing the canonical Shelton–Taylor–Wecht (hep-th/0508133) / Hull (hep-th/0406102) /
Plauschinn (arXiv:1811.11203) / Andriot–Larfors–Lüst–Patalong (arXiv:1106.4015) T-duality chain:
  `H_{012}` (flat `T³` + `B`-field)
    `--[D₁]-->` `f^1_{02}` (Heisenberg nilmanifold `Nil₃(N)`, geometric)
    `--[D₀]-->` `Q_2^{01}` (non-geometric T-fold with `β`-transform monodromy).

## Scope & Honest Boundary (Tier A Algebra vs. Tier L Physics)
What IS proved here (pure `O(3,3;ℤ)` and `6×6` real matrix algebra, zero `sorry`):
1. `factorizedX_isODD`, `factorizedXY_isODD`, `factorizedXY_mul_self`: `D₀, D₀₁ ∈ O(3,3;ℤ)`,
   `D₀ D₁ = D₁ D₀`, and `D₀₁² = 1`.
2. `betaShift_isODD`, `betaShift_mul`: lower-triangular `β`-transformations `[[I, 0], [β, I]]`
   lie in `O(d,d;ℤ)` for any antisymmetric integer bivector `βᵀ = -β` and form an additive subgroup.
3. `tfoldMetric_det`, `tfoldMetric_inv`: closed-form determinant
   `det g_Tfold = Rx² Ry² Rz² / (Rx² Ry² + b²)²` (proving Buscher dilaton-volume invariance
   `det g_Tfold · (Rx² Ry² + b²)² = det G_torus`) and exact matrix inverse.
4. `buscher_D0_conjugates_nilmanifold_to_tfold` & `buscher_D01_conjugates_hflux_to_tfold`:
   exact `6×6` Buscher conjugations mapping both the Heisenberg nilmanifold `(G_nil, 0)`
   (via `D₀`) and the `H`-flux torus `(G_torus, B_flux)` (via `D₀₁ = D₀ D₁`) onto the
   non-geometric T-fold background `(g_Tfold(b), B_Tfold(b))`.
5. `tfold_beta_frame_factorization`: exact Andriot–Larfors–Lüst–Patalong / Plauschinn
   `β`-frame identity `betaShiftR(β(b)) · H(G_dual, 0) · betaShiftR(β(b))ᵀ = H(g_Tfold(b), B_Tfold(b))`,
   showing that the T-fold is locally a flat dual torus twisted by a linear bivector `β^{01} = b`.
6. `monodromy_heisenberg_conjugates_to_betaShift`, `monodromy_thetaShift_conjugates_to_betaShift`,
   and `tfold_monodromy_shifts_genMetric`: under `z ↦ z + 1`, the `O(3,3;ℤ)` monodromy is
   `betaShift(Θ_N)`, shifting `b ↦ b + N` in the generalized metric.
7. **Three-way Geometricity Classification (Crown Jewel):** Defining the geometric subgroup
   `IsGeometric g ↔ ∃ A B Θ, Aᵀ B = 1 ∧ Θᵀ = -Θ ∧ g = basisChange A B * thetaShift Θ`,
   both `H`-flux (`thetaShift`) and `f`-flux (`basisChange`) monodromies are geometric for all `N`,
   whereas `qflux_monodromy_isGeometric_iff` proves
   `IsGeometric (betaShift (fluxMonodromyTheta N)) ↔ N = 0`.
8. **Mandatory Negative Controls:**
   - `ctl_qflux_monodromy_nongeometric`: `N ≠ 0 → ¬ IsGeometric (betaShift (fluxMonodromyTheta N))`;
   - `ctl_tfold_volume_strictly_shrinks`: `b ≠ 0 → (tfoldMetric Rx Ry Rz b).det < (tfoldMetric Rx Ry Rz 0).det`;
   - `ctl_wrong_sign_tfold_fails_buscher`: flipping `b ↦ -b` in `B_Tfold` breaks `6×6` Buscher conjugation.

What is **NOT** proved here: the putative third non-isometric arrow `Q_2^{01} → R^{012}` (because
`z` is not an isometry direction once `b = N z` depends on `z`, so standard Buscher rules do not
apply), worldsheet CFT modular invariance, or 10D/11D supergravity backreaction.
-/

namespace DualScaleStream2.TDuality.NonGeometricQFlux

open Matrix DualScaleStream2.TDuality DualScaleStream2.DFT DualScaleStream2.TDuality.NilmanifoldHFlux

/-- Factorized `O(3,3;ℤ)` T-duality `D₀` along the `x` (`0 : Fin 3`) isometry circle. -/
def factorizedX : Matrix (Charge 3) (Charge 3) ℤ :=
  factorized (0 : Fin 3)

/-- Composite `O(3,3;ℤ)` fiber T-duality `D₀₁ = D₀ · D₁` along both `(x, y)` fiber circles. -/
def factorizedXY : Matrix (Charge 3) (Charge 3) ℤ :=
  factorizedX * factorizedY

/-- Real embedding of `D₀ ∈ O(3,3;ℤ)` acting on the `6×6` DFT generalized metric. -/
noncomputable def factorizedXR : Matrix (Charge 3) (Charge 3) ℝ :=
  factorizedX.map (Int.cast : ℤ → ℝ)

/-- Real embedding of `D₀₁ ∈ O(3,3;ℤ)` acting on the `6×6` DFT generalized metric. -/
noncomputable def factorizedXYR : Matrix (Charge 3) (Charge 3) ℝ :=
  factorizedXY.map (Int.cast : ℤ → ℝ)

/-- Integer lower-triangular `β`-transformation `[[I, 0], [β, I]]` in `O(d,d;ℤ)` for antisymmetric `β`. -/
def betaShift {d : ℕ} (β : Matrix (Fin d) (Fin d) ℤ) : Matrix (Charge d) (Charge d) ℤ :=
  fromBlocks 1 0 β 1

/-- Real lower-triangular `β`-transformation `[[I, 0], [β, I]]` acting on the DFT generalized metric. -/
noncomputable def betaShiftR {d : ℕ} (β : Matrix (Fin d) (Fin d) ℝ) : Matrix (Charge d) (Charge d) ℝ :=
  fromBlocks 1 0 β 1

/-- Geometric subgroup `GL(d,ℤ) ltimes Λ²ℤᵈ ⊂ O(d,d;ℤ)` consisting of lattice diffeomorphisms
    composed with integer `B`-field gauge shifts (upper block-triangular `O(d,d;ℤ)` matrices). -/
def IsGeometric {d : ℕ} (g : Matrix (Charge d) (Charge d) ℤ) : Prop :=
  ∃ A B Θ : Matrix (Fin d) (Fin d) ℤ,
    Aᵀ * B = 1 ∧ Θᵀ = -Θ ∧ g = basisChange A B * thetaShift Θ

/-- Flat fiber-dualized 3-torus metric `diag(Rx⁻², Ry⁻², Rz²)` used in the `β`-frame factorization. -/
noncomputable def dualTorusMetric (Rx Ry Rz : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![1 / Rx ^ 2, 0, 0; 0, 1 / Ry ^ 2, 0; 0, 0, Rz ^ 2]

/-- Non-geometric T-fold metric `g_Tfold(b)` obtained by dualizing both `(x, y)` fiber circles
    of `T³` with `H`-flux: `ds''² = (Rx² Ry² + b²)⁻¹ (Ry² dx'² + Rx² dy'²) + Rz² dz²`. -/
noncomputable def tfoldMetric (Rx Ry Rz b : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![Ry ^ 2 / (Rx ^ 2 * Ry ^ 2 + b ^ 2), 0, 0;
     0, Rx ^ 2 / (Rx ^ 2 * Ry ^ 2 + b ^ 2), 0;
     0, 0, Rz ^ 2]

/-- Closed-form inverse of `tfoldMetric Rx Ry Rz b`. -/
noncomputable def tfoldMetricInv (Rx Ry Rz b : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![Rx ^ 2 + b ^ 2 / Ry ^ 2, 0, 0;
     0, Ry ^ 2 + b ^ 2 / Rx ^ 2, 0;
     0, 0, 1 / Rz ^ 2]

/-- Non-geometric T-fold Kalb–Ramond 2-form `B_Tfold(b)` with `B_{01} = -b / (Rx² Ry² + b²)`. -/
noncomputable def tfoldBField (Rx Ry b : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![0, -b / (Rx ^ 2 * Ry ^ 2 + b ^ 2), 0;
     b / (Rx ^ 2 * Ry ^ 2 + b ^ 2), 0, 0;
     0, 0, 0]

/-- `D₀` lies in `O(3,3;ℤ)`. -/
theorem factorizedX_isODD : IsODD factorizedX :=
  factorized_isODD (0 : Fin 3)

/-- `D₀₁ = D₀ · D₁` lies in `O(3,3;ℤ)`. -/
theorem factorizedXY_isODD : IsODD factorizedXY := by
  unfold IsODD factorizedXY
  have hX : factorizedXᵀ * eta 3 * factorizedX = eta 3 := factorizedX_isODD
  have hY : factorizedYᵀ * eta 3 * factorizedY = eta 3 := factorizedY_isODD
  rw [Matrix.transpose_mul]
  calc
    factorizedYᵀ * factorizedXᵀ * eta 3 * (factorizedX * factorizedY)
        = factorizedYᵀ * (factorizedXᵀ * eta 3 * factorizedX) * factorizedY := by
          simp only [Matrix.mul_assoc]
    _ = factorizedYᵀ * eta 3 * factorizedY := by rw [hX]
    _ = eta 3 := hY

/-- `D₀₁` is an involution (`D₀₁² = 1`). -/
theorem factorizedXY_mul_self : factorizedXY * factorizedXY = 1 := by
  have hX2 : factorizedX * factorizedX = 1 := factorized_mul_self (0 : Fin 3)
  have hY2 : factorizedY * factorizedY = 1 := factorizedY_mul_self
  have hcomm : factorizedY * factorizedX = factorizedX * factorizedY :=
    factorized_comm (1 : Fin 3) (0 : Fin 3)
  unfold factorizedXY
  calc
    factorizedX * factorizedY * (factorizedX * factorizedY)
        = factorizedX * (factorizedY * factorizedX) * factorizedY := by
          simp only [Matrix.mul_assoc]
    _ = factorizedX * (factorizedX * factorizedY) * factorizedY := by rw [hcomm]
    _ = (factorizedX * factorizedX) * (factorizedY * factorizedY) := by
          simp only [Matrix.mul_assoc]
    _ = 1 * 1 := by rw [hX2, hY2]
    _ = 1 := Matrix.one_mul 1

/-- Every antisymmetric integer bivector shift `betaShift β` lies in `O(d,d;ℤ)`. -/
theorem betaShift_isODD {d : ℕ} (β : Matrix (Fin d) (Fin d) ℤ) (hβ : βᵀ = -β) :
    IsODD (betaShift β) := by
  unfold IsODD betaShift eta
  rw [fromBlocks_transpose, fromBlocks_multiply, fromBlocks_multiply, Matrix.transpose_one,
    Matrix.transpose_zero, hβ]
  simp

/-- `betaShift` is an additive homomorphism `betaShift β₁ * betaShift β₂ = betaShift (β₁ + β₂)`. -/
theorem betaShift_mul {d : ℕ} (β₁ β₂ : Matrix (Fin d) (Fin d) ℤ) :
    betaShift β₁ * betaShift β₂ = betaShift (β₁ + β₂) := by
  unfold betaShift
  rw [fromBlocks_multiply]
  simp [add_comm]

/-- Exact T-fold determinant: `det g_Tfold(b) = Rx² Ry² Rz² / (Rx² Ry² + b²)²`. -/
theorem tfoldMetric_det (Rx Ry Rz b : ℝ) :
    (tfoldMetric Rx Ry Rz b).det =
      Rx ^ 2 * Ry ^ 2 * Rz ^ 2 / (Rx ^ 2 * Ry ^ 2 + b ^ 2) ^ 2 := by
  by_cases h : Rx ^ 2 * Ry ^ 2 + b ^ 2 = 0
  · unfold tfoldMetric
    rw [Matrix.det_fin_three]
    simp [h]
  · unfold tfoldMetric
    rw [Matrix.det_fin_three]
    simp
    field_simp

/-- Buscher dilaton-volume identity: `(det g_Tfold(b)) · (Rx² Ry² + b²)² = det G_torus`. -/
theorem tfold_buscher_dilaton_invariant {Rx Ry Rz b : ℝ}
    (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) :
    (tfoldMetric Rx Ry Rz b).det * (Rx ^ 2 * Ry ^ 2 + b ^ 2) ^ 2 =
      (torusMetric Rx Ry Rz).det := by
  rw [tfoldMetric_det, torusMetric_det]
  have hden : Rx ^ 2 * Ry ^ 2 + b ^ 2 ≠ 0 := by positivity
  field_simp

/-- Closed-form inverse of `tfoldMetric Rx Ry Rz b`. -/
theorem tfoldMetric_inv {Rx Ry Rz b : ℝ}
    (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    (tfoldMetric Rx Ry Rz b)⁻¹ = tfoldMetricInv Rx Ry Rz b := by
  apply Matrix.inv_eq_right_inv
  have hden : Rx ^ 2 * Ry ^ 2 + b ^ 2 ≠ 0 := by positivity
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [tfoldMetric, tfoldMetricInv, Matrix.mul_apply, Fin.sum_univ_three] <;>
    field_simp

/-- Arrow 2 (`f → Q`): exact `6×6` Buscher conjugation by `D₀` mapping the Heisenberg
    nilmanifold `(G_nil(b), 0)` to the non-geometric T-fold `(g_Tfold(b), B_Tfold(b))`. -/
theorem buscher_D0_conjugates_nilmanifold_to_tfold {Rx Ry Rz b : ℝ}
    (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    factorizedXRᵀ * genMetric (nilMetric Rx Ry Rz b) 0 * factorizedXR =
      genMetric (tfoldMetric Rx Ry Rz b) (tfoldBField Rx Ry b) := by
  let Px : Matrix (Fin 3) (Fin 3) ℝ := !![1, 0, 0; 0, 0, 0; 0, 0, 0]
  let Qx : Matrix (Fin 3) (Fin 3) ℝ := !![0, 0, 0; 0, 1, 0; 0, 0, 1]
  have hD0 : factorizedXR = fromBlocks Qx Px Px Qx := by
    ext i j
    rcases i with i | i <;> rcases j with j | j <;> fin_cases i <;> fin_cases j <;>
      simp [factorizedXR, factorizedX, factorized, proj, Matrix.single, Px, Qx]
  have hPxT : Pxᵀ = Px := by
    ext i j; fin_cases i <;> fin_cases j <;> simp [Px]
  have hQxT : Qxᵀ = Qx := by
    ext i j; fin_cases i <;> fin_cases j <;> simp [Qx]
  have hD0T : factorizedXRᵀ = fromBlocks Qx Px Px Qx := by
    rw [hD0, fromBlocks_transpose, hPxT, hQxT]
  have hden : Rx ^ 2 * Ry ^ 2 + b ^ 2 ≠ 0 := by positivity
  rw [hD0T, hD0]
  unfold genMetric
  rw [nilMetric_inv hRx hRy hRz, tfoldMetric_inv hRx hRy hRz]
  simp only [Matrix.zero_mul, Matrix.mul_zero, sub_zero, neg_zero]
  rw [fromBlocks_multiply, fromBlocks_multiply, fromBlocks_inj]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [nilMetric, nilMetricInv, tfoldMetric, tfoldMetricInv, tfoldBField, Px, Qx,
        Matrix.mul_apply, Fin.sum_univ_three] <;>
      field_simp <;> ring)

/-- Composite arrow (`H → Q`): exact `6×6` Buscher conjugation by `D₀₁ = D₀ D₁` mapping
    the flat `T³` with `H`-flux directly to the non-geometric T-fold. -/
theorem buscher_D01_conjugates_hflux_to_tfold {Rx Ry Rz b : ℝ}
    (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    factorizedXYRᵀ * genMetric (torusMetric Rx Ry Rz) (bFluxField b) * factorizedXYR =
      genMetric (tfoldMetric Rx Ry Rz b) (tfoldBField Rx Ry b) := by
  have hcomm : factorizedXY = factorizedY * factorizedX := by
    unfold factorizedXY
    exact factorized_comm (0 : Fin 3) (1 : Fin 3)
  have hXYR : factorizedXYR = factorizedYR * factorizedXR := by
    unfold factorizedXYR factorizedYR factorizedXR
    rw [hcomm]
    ext i j
    exact (Int.castRingHom ℝ).map_matrix_mul factorizedY factorizedX i j
  rw [hXYR, Matrix.transpose_mul]
  calc
    factorizedXRᵀ * factorizedYRᵀ * genMetric (torusMetric Rx Ry Rz) (bFluxField b) *
        (factorizedYR * factorizedXR)
        = factorizedXRᵀ *
            (factorizedYRᵀ * genMetric (torusMetric Rx Ry Rz) (bFluxField b) * factorizedYR) *
            factorizedXR := by simp only [Matrix.mul_assoc]
    _ = factorizedXRᵀ * genMetric (nilMetric Rx Ry Rz b) 0 * factorizedXR := by
          rw [buscher_D1_conjugates_hflux_to_nilmanifold hRx hRy hRz]
    _ = genMetric (tfoldMetric Rx Ry Rz b) (tfoldBField Rx Ry b) :=
          buscher_D0_conjugates_nilmanifold_to_tfold hRx hRy hRz

/-- Exact `β`-frame factorization (Andriot–Larfors–Lüst–Patalong / Plauschinn):
    the T-fold generalized metric is identically the flat dual-torus metric twisted by
    the lower-triangular bivector shift `betaShiftR (bFluxField b)`. -/
theorem tfold_beta_frame_factorization {Rx Ry Rz b : ℝ}
    (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    betaShiftR (bFluxField b) * genMetric (dualTorusMetric Rx Ry Rz) 0 *
        (betaShiftR (bFluxField b))ᵀ =
      genMetric (tfoldMetric Rx Ry Rz b) (tfoldBField Rx Ry b) := by
  have hdualInv :
      (dualTorusMetric Rx Ry Rz)⁻¹ = !![Rx ^ 2, 0, 0; 0, Ry ^ 2, 0; 0, 0, 1 / Rz ^ 2] := by
    apply Matrix.inv_eq_right_inv
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [dualTorusMetric, Matrix.mul_apply, Fin.sum_univ_three] <;>
      field_simp
  have hBT : (bFluxField b)ᵀ = !![0, -b, 0; b, 0, 0; 0, 0, 0] := by
    ext i j; fin_cases i <;> fin_cases j <;> simp [bFluxField]
  have hden : Rx ^ 2 * Ry ^ 2 + b ^ 2 ≠ 0 := by positivity
  unfold betaShiftR genMetric
  rw [hdualInv, tfoldMetric_inv hRx hRy hRz]
  simp only [Matrix.zero_mul, Matrix.mul_zero, sub_zero, neg_zero]
  rw [fromBlocks_transpose, fromBlocks_multiply, fromBlocks_multiply, Matrix.transpose_one,
    Matrix.transpose_zero, hBT, fromBlocks_inj]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [dualTorusMetric, bFluxField, tfoldMetric, tfoldMetricInv, tfoldBField,
        Matrix.mul_apply, Fin.sum_univ_three] <;>
      field_simp <;> ring)

/-- Arrow 2 monodromy conjugation (`f → Q`): `D₀` conjugates the geometric `SL(3;ℤ)`
    Heisenberg lattice shear into the non-geometric `Q`-flux `β`-transform `betaShift(Θ_N)`. -/
theorem monodromy_heisenberg_conjugates_to_betaShift (N : ℤ) :
    factorizedX * basisChange (heisenbergShear N) (heisenbergShearDual N) * factorizedX =
      betaShift (fluxMonodromyTheta N) := by
  unfold factorizedX factorized basisChange betaShift
  rw [fromBlocks_multiply, fromBlocks_multiply, fromBlocks_inj]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [proj, Matrix.single, fluxMonodromyTheta, heisenbergShear, heisenbergShearDual,
        Matrix.mul_apply, Fin.sum_univ_three])

/-- Composite monodromy conjugation (`H → Q`): `D₀₁` conjugates the `B`-field gauge shift
    `thetaShift(Θ_N)` directly into `betaShift(Θ_N)`. -/
theorem monodromy_thetaShift_conjugates_to_betaShift (N : ℤ) :
    factorizedXY * thetaShift (fluxMonodromyTheta N) * factorizedXY =
      betaShift (fluxMonodromyTheta N) := by
  have hcomm : factorizedX * factorizedY = factorizedY * factorizedX :=
    factorized_comm (0 : Fin 3) (1 : Fin 3)
  calc
    factorizedXY * thetaShift (fluxMonodromyTheta N) * factorizedXY
        = (factorizedX * factorizedY) * thetaShift (fluxMonodromyTheta N) *
            (factorizedY * factorizedX) := by
          unfold factorizedXY; nth_rw 2 [hcomm]
    _ = factorizedX * (factorizedY * thetaShift (fluxMonodromyTheta N) * factorizedY) *
          factorizedX := by simp only [Matrix.mul_assoc]
    _ = factorizedX * basisChange (heisenbergShear N) (heisenbergShearDual N) *
          factorizedX := by rw [monodromy_thetaShift_conjugates_to_heisenberg_diffeo]
    _ = betaShift (fluxMonodromyTheta N) :=
          monodromy_heisenberg_conjugates_to_betaShift N

/-- Non-geometric T-fold patching law under `z ↦ z + 1`: conjugating `H(g_Tfold(b), B_Tfold(b))`
    by the integer `O(3,3;ℤ)` `β`-transform `betaShiftR(Θ_N)` shifts `b ↦ b + N`. -/
theorem tfold_monodromy_shifts_genMetric (N : ℤ) {Rx Ry Rz b : ℝ}
    (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    betaShiftR ((fluxMonodromyTheta N).map (Int.cast : ℤ → ℝ)) *
        genMetric (tfoldMetric Rx Ry Rz b) (tfoldBField Rx Ry b) *
        (betaShiftR ((fluxMonodromyTheta N).map (Int.cast : ℤ → ℝ)))ᵀ =
      genMetric (tfoldMetric Rx Ry Rz (b + (N : ℝ))) (tfoldBField Rx Ry (b + (N : ℝ))) := by
  have hmul :
      betaShiftR ((fluxMonodromyTheta N).map (Int.cast : ℤ → ℝ)) * betaShiftR (bFluxField b) =
        betaShiftR (bFluxField (b + (N : ℝ))) := by
    unfold betaShiftR
    rw [fromBlocks_multiply, fromBlocks_inj]
    refine ⟨by simp, by simp, ?_, by simp⟩
    ext i j
    fin_cases i <;> fin_cases j <;>
      (simp [fluxMonodromyTheta, bFluxField]; try ring)
  rw [← tfold_beta_frame_factorization hRx hRy hRz,
    ← tfold_beta_frame_factorization hRx hRy hRz (b := b + (N : ℝ))]
  calc
    betaShiftR ((fluxMonodromyTheta N).map (Int.cast : ℤ → ℝ)) *
        (betaShiftR (bFluxField b) * genMetric (dualTorusMetric Rx Ry Rz) 0 *
          (betaShiftR (bFluxField b))ᵀ) *
        (betaShiftR ((fluxMonodromyTheta N).map (Int.cast : ℤ → ℝ)))ᵀ
        = (betaShiftR ((fluxMonodromyTheta N).map (Int.cast : ℤ → ℝ)) * betaShiftR (bFluxField b)) *
            genMetric (dualTorusMetric Rx Ry Rz) 0 *
            (betaShiftR ((fluxMonodromyTheta N).map (Int.cast : ℤ → ℝ)) *
              betaShiftR (bFluxField b))ᵀ := by
          rw [Matrix.transpose_mul]; simp only [Matrix.mul_assoc]
    _ = betaShiftR (bFluxField (b + (N : ℝ))) * genMetric (dualTorusMetric Rx Ry Rz) 0 *
          (betaShiftR (bFluxField (b + (N : ℝ))))ᵀ := by rw [hmul]

/-- Geometricity comparison (1): the `H`-flux `B`-shift monodromy lies in the geometric subgroup. -/
theorem hflux_monodromy_isGeometric (N : ℤ) :
    IsGeometric (thetaShift (fluxMonodromyTheta N)) := by
  refine ⟨1, 1, fluxMonodromyTheta N, by simp, ?_, ?_⟩
  · ext i j; fin_cases i <;> fin_cases j <;> simp [fluxMonodromyTheta]
  · unfold basisChange thetaShift
    rw [fromBlocks_multiply]
    simp

/-- Geometricity comparison (2): the `f`-flux Heisenberg shear monodromy lies in the geometric subgroup. -/
theorem nilmanifold_monodromy_isGeometric (N : ℤ) :
    IsGeometric (basisChange (heisenbergShear N) (heisenbergShearDual N)) := by
  refine ⟨heisenbergShear N, heisenbergShearDual N, 0, ?_, by simp, ?_⟩
  · ext i j; fin_cases i <;> fin_cases j <;>
      simp [heisenbergShear, heisenbergShearDual, Matrix.mul_apply, Fin.sum_univ_three]
  · unfold basisChange thetaShift
    rw [fromBlocks_multiply]
    simp

/-- **Crown Jewel — Non-Geometricity Classification:** the `Q`-flux T-fold monodromy
    `betaShift (fluxMonodromyTheta N)` belongs to the geometric subgroup `GL(3,ℤ) ltimes Λ²ℤ³`
    if and only if the flux quantum vanishes (`N = 0`). -/
theorem qflux_monodromy_isGeometric_iff (N : ℤ) :
    IsGeometric (betaShift (fluxMonodromyTheta N)) ↔ N = 0 := by
  constructor
  · rintro ⟨A, B, Θ, _, _, h⟩
    have hEntry := congrFun (congrFun h (Sum.inr 0)) (Sum.inl 1)
    simp [betaShift, basisChange, thetaShift, fromBlocks_multiply, fluxMonodromyTheta] at hEntry
    exact hEntry
  · rintro rfl
    refine ⟨1, 1, 0, by simp, by simp, ?_⟩
    unfold betaShift basisChange thetaShift
    rw [fromBlocks_multiply, fromBlocks_inj]
    refine ⟨by simp, by simp, ?_, by simp⟩
    ext i j; fin_cases i <;> fin_cases j <;> simp [fluxMonodromyTheta]

/-- Negative control 1: for any non-zero flux `N ≠ 0`, the T-fold monodromy cannot be realized
    by any combination of `GL(3,ℤ)` diffeomorphisms and integer `B`-field gauge shifts. -/
theorem ctl_qflux_monodromy_nongeometric {N : ℤ} (hN : N ≠ 0) :
    ¬ IsGeometric (betaShift (fluxMonodromyTheta N)) :=
  mt (qflux_monodromy_isGeometric_iff N).mp hN

/-- Negative control 2: for any non-zero `b ≠ 0`, the T-fold fiber volume strictly contracts
    relative to `b = 0` (`det g_Tfold(b) < det g_Tfold(0)`) while remaining strictly positive. -/
theorem ctl_tfold_volume_strictly_shrinks {Rx Ry Rz b : ℝ}
    (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) (hb : b ≠ 0) :
    0 < (tfoldMetric Rx Ry Rz b).det ∧
      (tfoldMetric Rx Ry Rz b).det < (tfoldMetric Rx Ry Rz 0).det := by
  rw [tfoldMetric_det, tfoldMetric_det]
  have hnum : 0 < Rx ^ 2 * Ry ^ 2 * Rz ^ 2 := by positivity
  have hbase : 0 < Rx ^ 2 * Ry ^ 2 := by positivity
  have hb2 : 0 < b ^ 2 := sq_pos_of_ne_zero hb
  have hden0 : 0 < (Rx ^ 2 * Ry ^ 2 + 0 ^ 2) ^ 2 := by positivity
  have hdenb : 0 < (Rx ^ 2 * Ry ^ 2 + b ^ 2) ^ 2 := by positivity
  refine ⟨div_pos hnum hdenb, ?_⟩
  apply div_lt_div_of_pos_left hnum hden0
  nlinarith

/-- Negative control 3: flipping the sign of `B_Tfold` (`b ↦ -b`) breaks the `6×6` Buscher
    conjugation at `Rx = Ry = Rz = b = 1`. -/
theorem ctl_wrong_sign_tfold_fails_buscher :
    factorizedXYRᵀ * genMetric (torusMetric 1 1 1) (bFluxField 1) * factorizedXYR ≠
      genMetric (tfoldMetric 1 1 1 1) (tfoldBField 1 1 (-1)) := by
  rw [buscher_D01_conjugates_hflux_to_tfold one_ne_zero one_ne_zero one_ne_zero]
  intro h
  have h01 := congrFun (congrFun h (Sum.inl 0)) (Sum.inr 1)
  rw [genMetric, genMetric, tfoldMetric_inv one_ne_zero one_ne_zero one_ne_zero] at h01
  simp [tfoldBField, tfoldMetricInv] at h01
  norm_num at h01

end DualScaleStream2.TDuality.NonGeometricQFlux
