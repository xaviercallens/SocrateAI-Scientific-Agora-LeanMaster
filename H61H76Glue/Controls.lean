import H61H76Glue.Proofs

/-!
# H61H76Glue — controls

At least one negative and one positive control per part (repository rule).

H61, the dressed involution:
* positive: the affine branch `D = 1 - y u` satisfies the law in every commutative ring (own proof, the same
  computation as upstream `H61Coefficients.affine_branch`), so C1 and C3 are not vacuous there;
  `condenser_h61_series` (C7) is the second, independent non-vacuity witness; `mobius_gauge_h61_series` shows that
  the same series over `ℚ` meets every hypothesis of the Möbius gauge G2;
* negative: `D = 1 + u²` in `ℚ⟦x⟧⟦u⟧` violates the law (through upstream `coeff_two_four`), and its dressed variable
  with `c = 1/2` is **not** odd under `h` (through the converse C4). So the law cannot be dropped from C1.

H76, the quartic obstruction:
* negative (sharpness): with `k = 8`, `I₄ = 8 ≡ 8 (mod 16)` is reached, so `k ≤ 7` cannot be relaxed in Q1; with
  `k = 9`, `I₄ = 137` is reached (`9² + 7² + 7 · 1²`), so `k = 8` cannot be relaxed in Q2;
* positive, independent route: Q1 proved a second time from the residues `{0, 1, 9}` of Q0 alone, without the
  upstream descent of H76; and the three residues of Q0 all occur;
* positive: `16 · 137 = 2192` is reached with `k = 8` (upstream `eight_2192`, here in `A₂` coordinates), so the
  obstruction at 137 does not propagate to `16 · 137` with 8 terms.
-/

open PowerSeries

namespace H61H76Glue.Controls

open H61H76Glue

/-! ## H61 -/

/-- Positive: the affine branch `D = 1 - y u` satisfies the law, for any commutative ring `R` and any `y`. -/
theorem affine_law {R : Type*} [CommRing R] (y : R) (D : (PowerSeries R)ˣ)
    (hD : (D : PowerSeries R) = 1 - C y * X) : Law D := by
  show (D : PowerSeries R) * substHom (hasSubst_hMap D) (D : PowerSeries R) = 1
  have h : substHom (hasSubst_hMap D) (D : PowerSeries R) =
      1 - C y * (-X * ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R)) := by
    rw [hD, map_sub, map_one, map_mul, substHom_C, substHom_X]
    rfl
  have hDe : (D : PowerSeries R) * ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) = 1 := Units.mul_inv D
  rw [h]
  linear_combination hD + C y * X * hDe

/-- Positive: on the affine branch, `ũ(h(u)) = -ũ(u)` and `Λ(h(u)) Λ(u) = 1`, for every `c`. -/
theorem affine_condenser {R : Type*} [CommRing R] (y c : R) (D : (PowerSeries R)ˣ)
    (hD : (D : PowerSeries R) = 1 - C y * X) :
    (dressed c D).subst (hMap D) = -dressed c D ∧ (cayley c D).subst (hMap D) * cayley c D = 1 :=
  ⟨dressed_subst_of_law c D (affine_law y D hD), cayley_subst_mul_of_law c D (affine_law y D hD)⟩

/-- The unit `1 + u²` of `ℚ⟦x⟧⟦u⟧`. -/
noncomputable def quadUnit : (PowerSeries (PowerSeries ℚ))ˣ :=
  (PowerSeries.isUnit_iff_constantCoeff.mpr (by simp) :
    IsUnit (1 + X ^ 2 : PowerSeries (PowerSeries ℚ))).unit

theorem quadUnit_val : (quadUnit : PowerSeries (PowerSeries ℚ)) = 1 + X ^ 2 := rfl

/-- Negative, step 1: `1 + u²` violates the law (upstream `coeff_two_four` gives `2 d₂ = 0`, here `d₂ = 1`). -/
theorem quadUnit_not_law : ¬ Law quadUnit := by
  intro law
  have h0 : constantCoeff (quadUnit : PowerSeries (PowerSeries ℚ)) = 1 := by
    rw [quadUnit_val]; simp
  have h := (imported_coeff_two_four ℚ quadUnit h0 law).1
  rw [quadUnit_val] at h
  have h2 : coeff 2 (1 + X ^ 2 : PowerSeries (PowerSeries ℚ)) = 1 := by
    rw [map_add, coeff_one, coeff_X_pow]; simp
  rw [h2, mul_one] at h
  have h3 := congrArg (constantCoeff (R := ℚ)) h
  rw [map_ofNat, map_zero] at h3
  norm_num at h3

/-- Negative, step 2: with `c = 1/2`, the dressed variable of `1 + u²` is not odd under `h`. The law cannot be
dropped from C1. -/
theorem quadUnit_not_anti_invariant :
    (dressed (C (1 / 2 : ℚ)) quadUnit).subst (hMap quadUnit) ≠ -dressed (C (1 / 2 : ℚ)) quadUnit := by
  intro h
  have hc : IsUnit (C (1 / 2 : ℚ) : PowerSeries ℚ) :=
    (isUnit_iff_ne_zero.mpr (by norm_num : (1 / 2 : ℚ) ≠ 0)).map C
  exact quadUnit_not_law ((condenser_iff (PowerSeries ℚ) (C (1 / 2 : ℚ)) quadUnit hc).mp h)

/-- Positive (non-vacuity of G2): over `S = ℚ`, `2` is a unit of `ℚ⟦x⟧`, and the zero `D` of the series of H61, with
`c = -d₁/2`, meets every hypothesis of `MobiusGauge`. -/
theorem mobius_gauge_h61_series :
    IsUnit (2 : PowerSeries ℚ) ∧ ∃ D : (PowerSeries (PowerSeries ℚ))ˣ,
      DualScale.Elenchus.Autoresearch.H61Full.Gsum DualScale.Elenchus.Autoresearch.H61Full.qpochInv D X = 0 ∧
      constantCoeff (D : PowerSeries (PowerSeries ℚ)) = 1 ∧ Law D ∧
      2 * (-(C (1 / 2 : ℚ) * coeff 1 (D : PowerSeries (PowerSeries ℚ)))) +
        coeff 1 (D : PowerSeries (PowerSeries ℚ)) = 0 := by
  have h2 : IsUnit (2 : PowerSeries ℚ) := by
    rw [isUnit_iff_constantCoeff, map_ofNat]
    exact isUnit_iff_ne_zero.mpr (by norm_num)
  obtain ⟨D, h0, hG, law, -⟩ := condenser_h61_series ℚ
  refine ⟨h2, D, hG, h0, law, ?_⟩
  have hh : (2 : PowerSeries ℚ) * C (1 / 2 : ℚ) = 1 := by
    rw [← map_ofNat C 2, ← map_mul]
    norm_num
  linear_combination (-(coeff 1 (D : PowerSeries (PowerSeries ℚ)))) * hh

/-! ## H76 -/

/-- Negative (sharpness of Q1): with `k = 8`, `I₄ = 8`. -/
theorem eight_terms_reach_eight : quarticI4 (fun _ : Fin 8 => (1 : ℤ)) (fun _ => 0) = 8 := by
  simp [quarticI4]

/-- Negative (sharpness of Q1): the statement of Q1 with `k = 8` is false. -/
theorem no_eight_mod_sixteen_fails_at_eight :
    ¬ ∀ (a b : Fin 8 → ℤ) (n : ℤ), n % 16 = 8 → quarticI4 a b ≠ n :=
  fun h => h _ _ 8 (by norm_num) eight_terms_reach_eight

/-- Negative (sharpness of Q2): with `k = 9`, `I₄ = 137 = 9² + 7² + 7 · 1²`, from `(3,0)`, `(2,1)` and seven `(1,0)`. -/
theorem nine_terms_reach_137 :
    quarticI4 ![3, 2, 1, 1, 1, 1, 1, 1, 1] ![0, 1, 0, 0, 0, 0, 0, 0, 0] = 137 := by
  simp [quarticI4, Fin.sum_univ_succ]

/-- Positive: `16 · 137 = 2192` is reached with `k = 8`: `43² + 13² + 9² + 9² + 3² + 1 + 1 + 1`, from `(6,1)`,
`(3,1)`, `(3,0)`, `(3,0)`, `(1,1)`, `(1,0)`, `(1,0)`, `(1,0)`. -/
theorem eight_terms_reach_2192 :
    quarticI4 ![6, 3, 3, 3, 1, 1, 1, 1] ![1, 1, 0, 0, 1, 0, 0, 0] = 2192 := by
  simp [quarticI4, Fin.sum_univ_succ]

/-- Positive: the three residues of Q0 all occur, from `(0,0)`, `(1,0)` and `(1,1)`. -/
theorem residues_all_occur :
    (0 ^ 2 + 0 * 0 + 0 ^ 2 : ℤ) ^ 2 % 16 = 0 ∧ (1 ^ 2 + 1 * 0 + 0 ^ 2 : ℤ) ^ 2 % 16 = 1 ∧
      (1 ^ 2 + 1 * 1 + 1 ^ 2 : ℤ) ^ 2 % 16 = 9 := by
  norm_num

/-- For at most 7 terms with residues in `{0, 1, 9}` modulo 16, the sum is `0` modulo 16, or its residue modulo 8
is between `1` and the number of terms. -/
theorem sum_residue_invariant (k : ℕ) (hk : k ≤ 7) (r : Fin k → ℤ)
    (hr : ∀ i, r i % 16 = 0 ∨ r i % 16 = 1 ∨ r i % 16 = 9) :
    (∑ i, r i) % 16 = 0 ∨ (1 ≤ (∑ i, r i) % 16 % 8 ∧ (∑ i, r i) % 16 % 8 ≤ (k : ℤ)) := by
  induction k with
  | zero => left; simp
  | succ k ih =>
    rw [Fin.sum_univ_castSucc]
    have h1 := ih (by omega) (fun i => r (Fin.castSucc i)) (fun i => hr _)
    have h2 := hr (Fin.last k)
    generalize (∑ i : Fin k, r (Fin.castSucc i)) = A at h1 ⊢
    generalize r (Fin.last k) = t at h2 ⊢
    push_cast
    omega

/-- Positive, independent route: Q1 from the residues `{0, 1, 9}` of Q0 alone, without the upstream descent. -/
theorem quartic_no_eight_mod_sixteen_by_residues : QuarticNoEightModSixteen := by
  intro k hk a b n hn heq
  have h := sum_residue_invariant k hk (fun i => (a i ^ 2 + a i * b i + b i ^ 2) ^ 2)
    (fun i => loeschian_sq_mod16 (a i) (b i))
  have heq' : (∑ i, (a i ^ 2 + a i * b i + b i ^ 2) ^ 2) = n := heq
  rw [heq'] at h
  omega

end H61H76Glue.Controls
