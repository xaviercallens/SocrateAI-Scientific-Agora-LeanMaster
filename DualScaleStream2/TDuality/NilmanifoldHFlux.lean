import DualScaleStream2.TDuality.Factorized
import DualScaleStream2.DFT.GeneralizedMetric
import DualScaleStream2.DFT.BShift

/-!
# Post-G5 Rung R5 (C4): Formal `O(3,3;ℤ)` T-Duality Nilmanifold ↔ H-Flux Bridge

Formalizes the canonical Kachru–Schulz–Tripathy–Trivedi (hep-th/0211182) / Hull (hep-th/0406102) /
De Luca–Silverstein–Torroba (arXiv:2612.30255 §2) T-duality between:
  - A flat 3-torus `T³` with radii `(R_x, R_y, R_z)` and `N` units of NS–NS `H`-flux
    realized in the gauge `B_{01} = b = N z`, `B_{10} = -b` (`H_{012} = N`); and
  - The twisted Heisenberg 3-nilmanifold `N₃ / Γ_N` with vanishing `B' = 0` and twisted metric
    `ds'² = R_x² dx² + R_z² dz² + R_y⁻² (dy' + b dx)²`.

Directly instantiates and bridges existing `DualScaleStream2` infrastructure:
  - `DualScaleStream2.TDuality.factorized (1 : Fin 3)` (`D₁ ∈ O(3,3;ℤ)` along `y`);
  - `DualScaleStream2.TDuality.thetaShift` and `DualScaleStream2.TDuality.basisChange`;
  - `DualScaleStream2.DFT.genMetric` (Hull–Zwiebach `6×6` generalized metric).

Main kernel-checked theorems (11 core + 2 mandatory negative controls):
1. `factorizedY_isODD`, `factorizedY_mul_self`: `D₁ ∈ O(3,3;ℤ)` and `D₁² = 1`.
2. `torusMetric_det`, `torusMetric_inv`, `nilMetric_det`, `nilMetric_inv`: exact `3×3`
   determinants (proving `det G_nil` is independent of `b = N z` — Buscher dilaton invariance)
   and closed-form matrix inverses.
3. `buscher_D1_conjugates_hflux_to_nilmanifold`: exact `6×6` Buscher conjugation
   `D₁ᵀ · genMetric (torusMetric R_x R_y R_z) (bFluxField b) · D₁ = genMetric (nilMetric R_x R_y R_z b) 0`.
4. `monodromy_thetaShift_conjugates_to_heisenberg_diffeo` & `heisenberg_diffeo_isODD`:
   exact topology-changing `O(3,3;ℤ)` conjugation sending the large `B`-field gauge shift
   `thetaShift(Θ_N)` into the geometric `SL(3;ℤ)` Heisenberg lattice diffeomorphism
   `basisChange(A_N, (A_Nᵀ)⁻¹)`.
5. `heisenberg_shear_shifts_nilMetric`: exact geometric patch-gluing law
   `A_N · G_nil(b) · A_Nᵀ = G_nil(b + N)` under `z ↦ z + 1`.
6. `nilmanifold_curvature_eq_hflux_energy`: algebraic identity between the two literature formulas
   `nilRicci` and `hFluxEnergy`,
   `-nilRicci(N, R_x, R_y⁻¹, R_z) = hFluxEnergy(N, R_x, R_y, R_z) = N² / (2 R_x² R_y² R_z²)`.
7. Mandatory negative controls: `ctl_nilmanifold_curv_strictly_neg` (`N ≠ 0 → nilRicci < 0`)
   and `ctl_wrong_sign_nilmanifold_fails_buscher` (sign flip in twist breaks `6×6` Buscher law).

What is not proved here: `nilRicci` and `hFluxEnergy` are literature formulas entered as
definitions. That `nilRicci` is the scalar curvature of `nilMetric`, and that `hFluxEnergy` is
`(1/12) |H|²` for `H = dB`, is not proved.
-/

namespace DualScaleStream2.TDuality.NilmanifoldHFlux

open Matrix DualScaleStream2.TDuality DualScaleStream2.DFT

/-- Factorized `O(3,3;ℤ)` T-duality `D₁` along the `y` (`1 : Fin 3`) isometry circle. -/
def factorizedY : Matrix (Charge 3) (Charge 3) ℤ :=
  factorized (1 : Fin 3)

/-- Real embedding of `D₁ ∈ O(3,3;ℤ)` acting on the `6×6` DFT generalized metric. -/
noncomputable def factorizedYR : Matrix (Charge 3) (Charge 3) ℝ :=
  factorizedY.map (Int.cast : ℤ → ℝ)

/-- Diagonal metric on a rectangular 3-torus `T³` with radii `(Rx, Ry, Rz)`. -/
def torusMetric (Rx Ry Rz : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![Rx ^ 2, 0, 0; 0, Ry ^ 2, 0; 0, 0, Rz ^ 2]

/-- Kalb–Ramond 2-form `B_{01} = b`, `B_{10} = -b` realizing `H_{012} = N` when `b = N z`. -/
def bFluxField (b : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![0, b, 0; -b, 0, 0; 0, 0, 0]

/-- T-dual Heisenberg nilmanifold metric `ds'² = Rx² dx² + Rz² dz² + Ry⁻² (dy' + b dx)²`. -/
noncomputable def nilMetric (Rx Ry Rz b : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![Rx ^ 2 + b ^ 2 / Ry ^ 2, b / Ry ^ 2, 0;
     b / Ry ^ 2, 1 / Ry ^ 2, 0;
     0, 0, Rz ^ 2]

/-- Closed-form inverse of `nilMetric Rx Ry Rz b`. -/
noncomputable def nilMetricInv (Rx Ry Rz b : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![1 / Rx ^ 2, -b / Rx ^ 2, 0;
     -b / Rx ^ 2, Ry ^ 2 + b ^ 2 / Rx ^ 2, 0;
     0, 0, 1 / Rz ^ 2]

/-- Antisymmetric integer `B`-field shift matrix `Θ_N` for base-circle monodromy `z ↦ z + 1`. -/
def fluxMonodromyTheta (N : ℤ) : Matrix (Fin 3) (Fin 3) ℤ :=
  !![0, N, 0; -N, 0, 0; 0, 0, 0]

/-- Geometric Heisenberg lattice shear `A_N ∈ SL(3;ℤ)` gluing fiber coordinates under `z ↦ z + 1`. -/
def heisenbergShear (N : ℤ) : Matrix (Fin 3) (Fin 3) ℤ :=
  !![1, N, 0; 0, 1, 0; 0, 0, 1]

/-- Contragredient shear `(A_Nᵀ)⁻¹ ∈ SL(3;ℤ)` acting on winding charges. -/
def heisenbergShearDual (N : ℤ) : Matrix (Fin 3) (Fin 3) ℤ :=
  !![1, 0, 0; -N, 1, 0; 0, 0, 1]

/-- Ricci scalar of the Heisenberg nilmanifold with twist `N` and dual radius `Ry'`.
    Literature formula entered as a definition; it is not computed from `nilMetric`. -/
noncomputable def nilRicci (N Rx Ry' Rz : ℝ) : ℝ :=
  -(N ^ 2 * Ry' ^ 2) / (2 * Rx ^ 2 * Rz ^ 2)

/-- NS–NS 3-form flux energy density `(1/12) |H|²` on `T³` with `H_{012} = N`.
    Literature formula entered as a definition; it is not derived from `H`. -/
noncomputable def hFluxEnergy (N Rx Ry Rz : ℝ) : ℝ :=
  N ^ 2 / (2 * Rx ^ 2 * Ry ^ 2 * Rz ^ 2)

/-- `D₁` lies in `O(3,3;ℤ)`. -/
theorem factorizedY_isODD : IsODD factorizedY :=
  factorized_isODD (1 : Fin 3)

/-- `D₁` is an involution (`D₁² = 1`). -/
theorem factorizedY_mul_self : factorizedY * factorizedY = 1 :=
  factorized_mul_self (1 : Fin 3)

/-- Determinant of the flat 3-torus metric. -/
theorem torusMetric_det (Rx Ry Rz : ℝ) :
    (torusMetric Rx Ry Rz).det = Rx ^ 2 * Ry ^ 2 * Rz ^ 2 := by
  unfold torusMetric
  rw [Matrix.det_fin_three]
  simp

/-- Closed-form inverse of the flat 3-torus metric. -/
theorem torusMetric_inv {Rx Ry Rz : ℝ} (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    (torusMetric Rx Ry Rz)⁻¹ = !![1 / Rx ^ 2, 0, 0; 0, 1 / Ry ^ 2, 0; 0, 0, 1 / Rz ^ 2] := by
  apply Matrix.inv_eq_right_inv
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [torusMetric, Matrix.mul_apply, Fin.sum_univ_three] <;>
    field_simp

/-- Buscher determinant invariance: `det G_nil(b) = Rx² Ry⁻² Rz²` is independent of `b = N z`. -/
theorem nilMetric_det (Rx Ry Rz b : ℝ) (hRy : Ry ≠ 0) :
    (nilMetric Rx Ry Rz b).det = Rx ^ 2 * (1 / Ry ^ 2) * Rz ^ 2 := by
  unfold nilMetric
  rw [Matrix.det_fin_three]
  simp
  field_simp
  ring

/-- Closed-form inverse of the twisted Heisenberg nilmanifold metric. -/
theorem nilMetric_inv {Rx Ry Rz b : ℝ} (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    (nilMetric Rx Ry Rz b)⁻¹ = nilMetricInv Rx Ry Rz b := by
  apply Matrix.inv_eq_right_inv
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [nilMetric, nilMetricInv, Matrix.mul_apply, Fin.sum_univ_three] <;>
    field_simp <;> ring

/-- Exact `6×6` Buscher generalized-metric conjugation: factorized T-duality `D₁` along `y`
    maps the flat `T³` with `H`-flux (`B_{01} = b`) to the twisted Heisenberg nilmanifold
    with vanishing `B' = 0`. -/
theorem buscher_D1_conjugates_hflux_to_nilmanifold {Rx Ry Rz b : ℝ}
    (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    factorizedYRᵀ * genMetric (torusMetric Rx Ry Rz) (bFluxField b) * factorizedYR =
      genMetric (nilMetric Rx Ry Rz b) 0 := by
  let P : Matrix (Fin 3) (Fin 3) ℝ := !![0, 0, 0; 0, 1, 0; 0, 0, 0]
  let Q : Matrix (Fin 3) (Fin 3) ℝ := !![1, 0, 0; 0, 0, 0; 0, 0, 1]
  have hD1 : factorizedYR = fromBlocks Q P P Q := by
    ext i j
    rcases i with i | i <;> rcases j with j | j <;> fin_cases i <;> fin_cases j <;>
      simp [factorizedYR, factorizedY, factorized, proj, Matrix.single, P, Q]
  have hPT : Pᵀ = P := by
    ext i j; fin_cases i <;> fin_cases j <;> simp [P]
  have hQT : Qᵀ = Q := by
    ext i j; fin_cases i <;> fin_cases j <;> simp [Q]
  have hD1T : factorizedYRᵀ = fromBlocks Q P P Q := by
    rw [hD1, fromBlocks_transpose, hPT, hQT]
  rw [hD1T, hD1]
  unfold genMetric
  rw [torusMetric_inv hRx hRy hRz, nilMetric_inv hRx hRy hRz]
  simp only [Matrix.zero_mul, Matrix.mul_zero, sub_zero, neg_zero]
  rw [fromBlocks_multiply, fromBlocks_multiply, fromBlocks_inj]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [torusMetric, bFluxField, nilMetric, nilMetricInv, P, Q] <;>
      field_simp)

/-- Topology-changing `O(3,3;ℤ)` monodromy conjugation: under `D₁`, the integer `B`-field
    large gauge shift `thetaShift(Θ_N)` around `z ↦ z + 1` is conjugated directly into
    the geometric `SL(3;ℤ)` Heisenberg lattice diffeomorphism `basisChange(A_N, (A_Nᵀ)⁻¹)`. -/
theorem monodromy_thetaShift_conjugates_to_heisenberg_diffeo (N : ℤ) :
    factorizedY * thetaShift (fluxMonodromyTheta N) * factorizedY =
      basisChange (heisenbergShear N) (heisenbergShearDual N) := by
  unfold factorizedY factorized thetaShift basisChange
  rw [fromBlocks_multiply, fromBlocks_multiply, fromBlocks_inj]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [proj, Matrix.single, fluxMonodromyTheta, heisenbergShear, heisenbergShearDual,
        Matrix.mul_apply, Fin.sum_univ_three])

/-- The dual geometric Heisenberg monodromy `basisChange(A_N, (A_Nᵀ)⁻¹)` lies in `O(3,3;ℤ)`. -/
theorem heisenberg_diffeo_isODD (N : ℤ) :
    IsODD (basisChange (heisenbergShear N) (heisenbergShearDual N)) := by
  apply basisChange_isODD
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [heisenbergShear, heisenbergShearDual, Matrix.mul_apply, Fin.sum_univ_three]

/-- Geometric nilmanifold patch-gluing law: the `SL(3;ℤ)` Heisenberg shear `A_N` shifts the
    fiber twist `b ↦ b + N` while preserving the metric form (`A_N G_nil(b) A_Nᵀ = G_nil(b+N)`). -/
theorem heisenberg_shear_shifts_nilMetric (N : ℤ) (Rx Ry Rz b : ℝ) :
    (heisenbergShear N).map (Int.cast : ℤ → ℝ) * nilMetric Rx Ry Rz b *
        ((heisenbergShear N).map (Int.cast : ℤ → ℝ))ᵀ =
      nilMetric Rx Ry Rz (b + (N : ℝ)) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [heisenbergShear, nilMetric, Matrix.mul_apply, Fin.sum_univ_three] <;>
    ring

/-- Algebraic identity between the two literature formulas `nilRicci` and `hFluxEnergy` under
    `Ry' = Ry⁻¹`: `-nilRicci N Rx Ry⁻¹ Rz = hFluxEnergy N Rx Ry Rz`. -/
theorem nilmanifold_curvature_eq_hflux_energy {N Rx Ry Rz : ℝ}
    (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    -nilRicci N Rx (Ry⁻¹) Rz = hFluxEnergy N Rx Ry Rz := by
  unfold nilRicci hFluxEnergy
  field_simp

/-- Negative control 1: a non-zero twist `N ≠ 0` makes the formula `nilRicci` strictly negative.
    That this formula is the scalar curvature of `nilMetric` is not proved here. -/
theorem ctl_nilmanifold_curv_strictly_neg {N Rx Ry' Rz : ℝ}
    (hN : N ≠ 0) (hRx : Rx ≠ 0) (hRy' : Ry' ≠ 0) (hRz : Rz ≠ 0) :
    nilRicci N Rx Ry' Rz < 0 := by
  unfold nilRicci
  have hnum : 0 < N ^ 2 * Ry' ^ 2 := by positivity
  have hden : 0 < 2 * Rx ^ 2 * Rz ^ 2 := by positivity
  exact div_neg_of_neg_of_pos (neg_lt_zero.mpr hnum) hden

/-- Negative control 2: flipping the sign of the nilmanifold off-diagonal twist (`b ↦ -b`)
    strictly breaks the `6×6` Buscher conjugation at `Rx = Ry = Rz = b = 1`. -/
theorem ctl_wrong_sign_nilmanifold_fails_buscher :
    factorizedYRᵀ * genMetric (torusMetric 1 1 1) (bFluxField 1) * factorizedYR ≠
      genMetric (nilMetric 1 1 1 (-1)) 0 := by
  rw [buscher_D1_conjugates_hflux_to_nilmanifold one_ne_zero one_ne_zero one_ne_zero]
  intro h
  have h01 := congrFun (congrFun h (Sum.inl 0)) (Sum.inl 1)
  simp [genMetric, nilMetric] at h01
  norm_num at h01

end DualScaleStream2.TDuality.NilmanifoldHFlux
