/-
Copyright (c) 2026 SocrateAI Scientific Agora. All rights reserved.
Bridge referencing definitions from gbdl/ds-frontier (commit 17e778f1a80e3e3f0ec495c77283360f00e2feb4):
  MIT License — Copyright (c) 2026 G. Bruno De Luca.
-/

import FrontierBridge.Radial

/-!
# Gate G1 (Step 0): Volume-modulus canonical normalization for `OM5.Homogeneous`

Formalizes the 7-dimensional log-length kinetic metric from De Luca, Silverstein, Torroba
(arXiv:2612.30255v1, §4.4, right after eq. (4.33)):
  `K_{ij} / M_4^2 = δ_{ij} + 1/2`
and the Stage 2 radial direction from §4.3, eq. (4.18):
  `(X, Y) = ρ^(5/2) (X̄, Ȳ)`, `(U, V, F, W, Z) = ρ (Ū, V̄, F̄, W̄, Z̄)`,
corresponding to `v = (5/2, 5/2, 1, 1, 1, 1, 1)` on the 7 log-lengths `b_i = ln(L_i / L̄_i)`.

Proves:
- `kineticQuad_einstein_formula` and `kineticMatrix_pos_def` (rank-1 decomposition and positivity);
- `radial_kinetic_norm`: `vᵀ K v / M_4^2 = 135 / 2`;
- `canonical_exponents` & `canonical_tail_slope_gt_sqrt2`: canonical exponents `(6, 7, 8) √(2/15)`
  and asymptotic tail slope `6 √(2/15) > √2`;
- `scaleByLogVec_radialVec_eq_radial` & `radial_log_ratios`: exact identification of `radialVec`
  with `OM5.Homogeneous.Lengths` along `SocrateAI.FrontierDS.Bridge.radial` (used in B3);
- `referenceEnergy_canonical_radial`: `OM5.Homogeneous.referenceEnergy` expressed directly in the
  canonically normalized field `φ` (in units of `M_4`);
- Positive control (`ctl_diagonal_metric`) and negative control (`ctl_nonradial_differs`).
-/

namespace SocrateAI.FrontierDS.Bridge
open OM5.Homogeneous

/-- Dimensionless 7×7 Einstein-frame kinetic metric `K_{ij} / M_4^2 = δ_{ij} + 1/2`
    on the 7 log-lengths `(b_X, b_Y, b_U, b_V, b_F, b_W, b_Z)` (arXiv:2612.30255v1, §4.4). -/
noncomputable def kineticMatrix (i j : Fin 7) : ℝ :=
  (if i = j then (1 : ℝ) else 0) + 1 / 2

/-- Diagonal 7×7 metric for positive control verification. -/
noncomputable def diagMetric (d : Fin 7 → ℝ) (i j : Fin 7) : ℝ :=
  if i = j then d i else 0

/-- Quadratic form `vᵀ M v` on `ℝ^7`. -/
noncomputable def kineticQuad (M : Fin 7 → Fin 7 → ℝ) (v : Fin 7 → ℝ) : ℝ :=
  ∑ i : Fin 7, ∑ j : Fin 7, v i * M i j * v j

/-- Stage 2 radial log-length vector `v = (5/2, 5/2, 1, 1, 1, 1, 1)` (arXiv:2612.30255v1, eq. 4.18). -/
noncomputable def radialVec : Fin 7 → ℝ :=
  ![(5 : ℝ) / 2, 5 / 2, 1, 1, 1, 1, 1]

/-- Isotropic volume direction `(1, 1, 1, 1, 1, 1, 1)` (non-radial direction, negative control). -/
noncomputable def isoVec : Fin 7 → ℝ :=
  ![(1 : ℝ), 1, 1, 1, 1, 1, 1]

/-- Direct projection of `OM5.Homogeneous.Lengths` into `Fin 7 → ℝ`. -/
noncomputable def lengthsToFin (L : Lengths) : Fin 7 → ℝ :=
  ![L.X, L.Y, L.U, L.V, L.F, L.W, L.Z]

/-- Multiplicative scaling of `OM5.Homogeneous.Lengths` by `ρ^(v i)` along a log-length vector `v`. -/
noncomputable def scaleByLogVec (L : Lengths) (v : Fin 7 → ℝ) (ρ : ℝ) : Lengths :=
  ⟨ρ ^ v 0 * L.X, ρ ^ v 1 * L.Y, ρ ^ v 2 * L.U, ρ ^ v 3 * L.V,
   ρ ^ v 4 * L.F, ρ ^ v 5 * L.W, ρ ^ v 6 * L.Z⟩

/-- Canonical exponential slope `k * √(2 / 135)` for a `ρ^(-k)` term with `φ / M_4 = √(135/2) ln ρ`. -/
noncomputable def canonicalExp (k : ℝ) : ℝ :=
  k * Real.sqrt (2 / 135)

/-- Exact rank-1 decomposition of the Einstein-frame kinetic quadratic form. -/
theorem kineticQuad_einstein_formula (v : Fin 7 → ℝ) :
    kineticQuad kineticMatrix v =
      (∑ i : Fin 7, v i ^ 2) + (1 / 2 : ℝ) * (∑ i : Fin 7, v i) ^ 2 := by
  unfold kineticQuad kineticMatrix
  have h1 : ∀ i : Fin 7, ∑ j : Fin 7, v i * ((if i = j then (1 : ℝ) else 0) + 1 / 2) * v j =
      v i ^ 2 + (1 / 2 : ℝ) * v i * ∑ j : Fin 7, v j := by
    intro i
    have hsplit : (fun j : Fin 7 => v i * ((if i = j then (1 : ℝ) else 0) + 1 / 2) * v j) =
        (fun j : Fin 7 => (if i = j then v i ^ 2 else 0) + (1 / 2 : ℝ) * v i * v j) := by
      funext j
      split_ifs with h
      · subst h; ring
      · ring
    rw [hsplit, Finset.sum_add_distrib, Finset.sum_ite_eq, ← Finset.mul_sum]
    simp
  simp_rw [h1, Finset.sum_add_distrib, ← Finset.sum_mul, ← Finset.mul_sum]
  ring

/-- Strict positive definiteness of `K_{ij} / M_4^2 = δ_{ij} + 1/2`. -/
theorem kineticMatrix_pos_def {v : Fin 7 → ℝ} (hv : v ≠ 0) :
    0 < kineticQuad kineticMatrix v := by
  rw [kineticQuad_einstein_formula]
  have hne : ∃ i : Fin 7, v i ≠ 0 := by
    by_contra h
    push Not at h
    exact hv (funext h)
  obtain ⟨i, hi⟩ := hne
  have hsum_pos : 0 < ∑ j : Fin 7, v j ^ 2 :=
    Finset.sum_pos' (fun j _ => sq_nonneg (v j)) ⟨i, Finset.mem_univ i, sq_pos_of_ne_zero hi⟩
  have h2 : 0 ≤ (1 / 2 : ℝ) * (∑ j : Fin 7, v j) ^ 2 := by positivity
  linarith

/-- G1 main theorem 1: exact kinetic norm `vᵀ K v / M_4^2 = 135 / 2` along the Stage 2 radial slice. -/
theorem radial_kinetic_norm :
    kineticQuad kineticMatrix radialVec = 135 / 2 := by
  rw [kineticQuad_einstein_formula]
  simp [Fin.sum_univ_seven, radialVec]
  norm_num

/-- G1 main theorem 2: canonical exponents of `(ρ⁻¹⁸, ρ⁻²¹, ρ⁻²⁴)` equal `(6, 7, 8) √(2/15)`. -/
theorem canonical_exponents :
    canonicalExp 18 = 6 * Real.sqrt (2 / 15)
      ∧ canonicalExp 21 = 7 * Real.sqrt (2 / 15)
      ∧ canonicalExp 24 = 8 * Real.sqrt (2 / 15) := by
  unfold canonicalExp
  have h3 : (3 : ℝ) * Real.sqrt (2 / 135) = Real.sqrt (2 / 15) := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 3),
      ← Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 3 ^ 2)]
    norm_num
  refine ⟨?_, ?_, ?_⟩
  · calc (18 : ℝ) * Real.sqrt (2 / 135) = 6 * (3 * Real.sqrt (2 / 135)) := by ring
      _ = 6 * Real.sqrt (2 / 15) := by rw [h3]
  · calc (21 : ℝ) * Real.sqrt (2 / 135) = 7 * (3 * Real.sqrt (2 / 135)) := by ring
      _ = 7 * Real.sqrt (2 / 15) := by rw [h3]
  · calc (24 : ℝ) * Real.sqrt (2 / 135) = 8 * (3 * Real.sqrt (2 / 135)) := by ring
      _ = 8 * Real.sqrt (2 / 15) := by rw [h3]

/-- Exact asymptotic deceleration inequality for P2: leading tail slope `6 √(2/15) > √2`. -/
theorem canonical_tail_slope_gt_sqrt2 :
    Real.sqrt 2 < canonicalExp 18 := by
  rw [canonical_exponents.1]
  have h : (6 : ℝ) * Real.sqrt (2 / 15) = Real.sqrt (24 / 5) := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 6),
      ← Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 6 ^ 2)]
    norm_num
  rw [h]
  exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)

/-- G1 main theorem 3: scaling `OM5.Homogeneous.Lengths` by `radialVec` with `ρ = t^2` (`t > 0`)
    equals `SocrateAI.FrontierDS.Bridge.radial` used in `referenceEnergy_radial` (B3). -/
theorem scaleByLogVec_radialVec_eq_radial (L : Lengths) {t : ℝ} (ht : 0 < t) :
    scaleByLogVec L radialVec (t ^ 2) = radial L t := by
  have h5 : (t ^ 2) ^ ((5 : ℝ) / 2) = t ^ 5 := by
    rw [← Real.rpow_natCast t 2, ← Real.rpow_mul ht.le]
    norm_num
  have h1 : (t ^ 2) ^ (1 : ℝ) = t ^ 2 := Real.rpow_one (t ^ 2)
  simp [scaleByLogVec, radial, radialVec, h5, h1]

/-- Log-length ratios along `radial L t` (`OM5.Homogeneous.Lengths`) equal `radialVec i * ln(t^2)`. -/
theorem radial_log_ratios {L : Lengths} (hL : L.Positive) {t : ℝ} (ht : 0 < t) (i : Fin 7) :
    Real.log (lengthsToFin (radial L t) i / lengthsToFin L i) =
      radialVec i * Real.log (t ^ 2) := by
  have _ := ht
  obtain ⟨hx, hy, hu, hv, hf, hw, hz⟩ := hL
  have hlog5 : Real.log (t ^ 5) = ((5 : ℝ) / 2) * Real.log (t ^ 2) := by
    rw [Real.log_pow, Real.log_pow]
    push_cast
    ring
  fin_cases i <;>
    simp [lengthsToFin, radial, radialVec, hx.ne', hy.ne', hu.ne', hv.ne', hf.ne', hw.ne', hz.ne',
      hlog5]

/-- G1 main theorem 4: `OM5.Homogeneous.referenceEnergy` along the canonically normalized radial slice
    `ρ = exp(√(2/135) φ)` (`t = exp(√(2/135) φ / 2)`, `φ` in units of `M_4`). -/
theorem referenceEnergy_canonical_radial {L : Lengths} (hL : L.Positive) (refVol φ : ℝ) :
    referenceEnergy refVol (radial L (Real.exp (Real.sqrt (2 / 135) * φ / 2))) zeroShears 0 =
      weyl refVol L *
        (coefA L * Real.exp (-canonicalExp 18 * φ)
         - coefB L * Real.exp (-canonicalExp 21 * φ)
         + coefC L * Real.exp (-canonicalExp 24 * φ)) := by
  set α : ℝ := Real.sqrt (2 / 135) * φ / 2
  rw [referenceEnergy_radial hL (Real.exp_pos α) refVol]
  congr 1
  have hdiv : ∀ (c : ℝ) (n : ℕ), c / (Real.exp α) ^ n = c * Real.exp (-((n : ℝ) * α)) := by
    intro c n
    rw [← Real.exp_nat_mul α n, div_eq_mul_inv, ← Real.exp_neg]
  rw [hdiv (coefA L) 36, hdiv (coefB L) 42, hdiv (coefC L) 48]
  unfold canonicalExp
  have h36 : -(((36 : ℕ) : ℝ) * α) = -(18 * Real.sqrt (2 / 135)) * φ := by
    dsimp [α]; ring
  have h42 : -(((42 : ℕ) : ℝ) * α) = -(21 * Real.sqrt (2 / 135)) * φ := by
    dsimp [α]; ring
  have h48 : -(((48 : ℕ) : ℝ) * α) = -(24 * Real.sqrt (2 / 135)) * φ := by
    dsimp [α]; ring
  rw [h36, h42, h48]

/-- Positive control (G1 §2.5): applying `kineticQuad` to a known diagonal metric reproduces
    the hand-computed sum `1 + 2 + 3 + 4 + 5 + 6 + 7 = 28`. -/
theorem ctl_diagonal_metric :
    kineticQuad (diagMetric ![(1 : ℝ), 2, 3, 4, 5, 6, 7]) isoVec = 28 := by
  unfold kineticQuad diagMetric isoVec
  have hdiag : ∀ i : Fin 7,
      ∑ j : Fin 7,
        (![(1 : ℝ), 1, 1, 1, 1, 1, 1] i) *
          (if i = j then (![(1 : ℝ), 2, 3, 4, 5, 6, 7] i) else 0) *
          (![(1 : ℝ), 1, 1, 1, 1, 1, 1] j) =
      ![(1 : ℝ), 2, 3, 4, 5, 6, 7] i := by
    intro i
    have hs : ∀ j : Fin 7,
        (![(1 : ℝ), 1, 1, 1, 1, 1, 1] i) *
          (if i = j then (![(1 : ℝ), 2, 3, 4, 5, 6, 7] i) else 0) *
          (![(1 : ℝ), 1, 1, 1, 1, 1, 1] j) =
        if i = j then (![(1 : ℝ), 2, 3, 4, 5, 6, 7] i) else 0 := by
      intro j
      split_ifs with h
      · subst h; fin_cases i <;> simp
      · ring
    simp_rw [hs]
    simp [Finset.sum_ite_eq]
  simp_rw [hdiag]
  simp [Fin.sum_univ_seven]
  norm_num

/-- Negative control (G1 §2.5): the non-radial isotropic direction `(1,1,1,1,1,1,1)` yields
    `63 / 2 ≠ 135 / 2` under the exact same Einstein kinetic metric. -/
theorem ctl_nonradial_differs :
    kineticQuad kineticMatrix isoVec = 63 / 2
      ∧ kineticQuad kineticMatrix isoVec ≠ 135 / 2 := by
  have hval : kineticQuad kineticMatrix isoVec = 63 / 2 := by
    rw [kineticQuad_einstein_formula]
    simp [Fin.sum_univ_seven, isoVec]
    norm_num
  exact ⟨hval, by rw [hval]; norm_num⟩

end SocrateAI.FrontierDS.Bridge
