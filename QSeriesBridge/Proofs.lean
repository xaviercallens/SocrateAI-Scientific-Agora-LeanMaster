import QSeriesBridge.Statements

/-!
# QSeriesBridge — proofs

Route: `(1 − X^r)⁻¹ = expand r (mk 1)`; hence `((1 − X^r)⁻¹)^(e+1)` has coefficient `k` equal to
`choose (e + k/r) e` when `r ∣ k`, else `0` (Mathlib's `invOneSubPow`); the truncated product is `mk (PE e M)` for a
computable convolution `PE`; its values at `e = 23` are read off by `decide` and matched with `DualScaleDyons.p24_values`.
Stability: the factor `r` is `≡ 1 mod X^r`. Written by a subagent in a scratch file (2026-12-06), recompiled by the
coordinator; generalized from the exponent 24 to `e + 1` so the exponent control can reuse it.
-/

open PowerSeries

namespace QSeriesBridge

/-- Coefficient `k` of `(1 − X^r)^{−(e+1)}`. -/
def cE (e r k : ℕ) : ℕ := if r ∣ k then Nat.choose (e + k / r) e else 0

/-- Cauchy convolution of `ℕ`-valued sequences. -/
def conv (a b : ℕ → ℕ) (n : ℕ) : ℕ := ∑ i ∈ Finset.range (n + 1), a i * b (n - i)

/-- Coefficients of `∏_{r=1}^{M} (1 − X^r)^{−(e+1)}`. -/
def PE (e : ℕ) : ℕ → ℕ → ℕ
  | 0 => fun k => if k = 0 then 1 else 0
  | M + 1 => conv (PE e M) (cE e (M + 1))

theorem mk_mul_mk (a b : ℕ → ℕ) :
    (mk (fun k => (a k : ℚ)) : ℚ⟦X⟧) * mk (fun k => (b k : ℚ)) = mk (fun k => (conv a b k : ℚ)) := by
  ext n
  rw [coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk]
  simp [conv]

theorem inv_one_sub_X_pow (r : ℕ) (hr : r ≠ 0) :
    ((1 - X ^ r : ℚ⟦X⟧)⁻¹) = expand r hr (mk 1) := by
  symm
  rw [PowerSeries.eq_inv_iff_mul_eq_one]
  · have h1 : (1 - X ^ r : ℚ⟦X⟧) = expand r hr (1 - X) := by simp [expand_X]
    rw [h1, ← map_mul, mk_one_mul_one_sub_eq_one, map_one]
  · simp [hr]

theorem factor_eq (e r : ℕ) (hr : r ≠ 0) :
    ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ (e + 1) = mk (fun k => (cE e r k : ℚ)) := by
  have hV : (mk 1 : ℚ⟦X⟧) ^ (e + 1) = (invOneSubPow ℚ (e + 1)).val := by
    rw [invOneSubPow_eq_inv_one_sub_pow, Units.val_pow_eq_pow_val]
    rfl
  rw [inv_one_sub_X_pow r hr, ← map_pow, hV, invOneSubPow_val_succ_eq_mk_add_choose]
  ext k
  rw [coeff_expand]
  simp only [coeff_mk, cE]
  split_ifs <;> simp

theorem prod_eq (e M : ℕ) :
    (∏ r ∈ Finset.Icc 1 M, ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ (e + 1)) = mk (fun k => (PE e M k : ℚ)) := by
  induction M with
  | zero =>
    ext k
    simp [PE, coeff_one]
  | succ M ih =>
    rw [Finset.prod_Icc_succ_top (by omega), ih, factor_eq e (M + 1) (by omega), mk_mul_mk]
    rfl

theorem PE23_5_values : (List.range 6).map (PE 23 5) = [1, 24, 324, 3200, 25650, 176256] := by
  decide

theorem PE23_5_eq_p24 : ∀ n, n < 6 → ((PE 23 5 n : ℕ) : ℤ) = DualScaleDyons.p24 n := by
  have hP := PE23_5_values
  have hp := DualScaleDyons.p24_values
  simp only [List.range_succ, List.range_zero, List.nil_append, List.cons_append,
    List.map_cons, List.map_nil, List.cons.injEq] at hP hp
  intro n hn
  interval_cases n <;> simp [hP, hp]

theorem p24_product_values : P24ProductValues := by
  intro n hn
  rw [prod_eq 23, coeff_mk, ← PE23_5_eq_p24 n (by omega)]
  push_cast
  rfl

theorem p24_negative_control : P24NegativeControl := by
  unfold P24NegativeControl
  rw [prod_eq 23, coeff_mk, show PE 23 5 3 = 3200 by decide]
  norm_num

/-- `(1 − X^r)^{−(e+1)} ≡ 1 mod X^r`: coefficients `1 … r−1` vanish. -/
theorem cE_of_pos_of_lt {e r k : ℕ} (hk : 0 < k) (hkr : k < r) : cE e r k = 0 := by
  unfold cE
  split_ifs with h
  · exact absurd (Nat.le_of_dvd hk h) (by omega)
  · rfl

theorem PE_succ_of_le {e n M : ℕ} (h : n ≤ M) : PE e (M + 1) n = PE e M n := by
  show conv (PE e M) (cE e (M + 1)) n = PE e M n
  unfold conv
  rw [Finset.sum_range_succ, Finset.sum_eq_zero]
  · simp [cE]
  · intro i hi
    rw [Finset.mem_range] at hi
    rw [cE_of_pos_of_lt (by omega) (by omega), mul_zero]

theorem PE_stable {e n M : ℕ} (h : n ≤ M) : PE e M n = PE e n n := by
  induction M, h using Nat.le_induction with
  | base => rfl
  | succ M hM ih => rw [PE_succ_of_le hM, ih]

theorem p24_product_stable : P24ProductStable := by
  intro n M h
  rw [prod_eq 23, prod_eq 23, coeff_mk, coeff_mk, PE_stable h]

end QSeriesBridge
