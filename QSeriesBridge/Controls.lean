import QSeriesBridge.Proofs

/-!
# QSeriesBridge — controls (owner's rule: one negative and one positive control per module)

* Negative, on the exponent (owner's decision of 2026-12-06): with `−23` instead of `−24` the coefficient of `X³` is not
  3200; it is `p₂₃(3) = 2852` (closed form `C(k+2,3) + k² + k` at `k = 23`). So Q1 is sensitive to the exponent.
* Positive, independent route at `n = 1`: only the factor `r = 1` contributes, and Mathlib's `invOneSubPow` gives
  `choose 24 23 = 24` directly, without the convolution `PE`.
-/

open PowerSeries

namespace QSeriesBridge.Controls

open QSeriesBridge

/-- Negative control on the exponent: `∏_{r=1}^{5} (1 − X^r)^{−23}` has `X³`-coefficient `≠ 3200`. -/
theorem exponent_negative :
    coeff 3 (∏ r ∈ Finset.Icc 1 5, ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ 23) ≠ 3200 := by
  rw [prod_eq 22, coeff_mk, show PE 22 5 3 = 2852 by decide]
  norm_num

/-- The value it takes instead: `p₂₃(3) = 2852`. -/
theorem exponent_23_value :
    coeff 3 (∏ r ∈ Finset.Icc 1 5, ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ 23) = 2852 := by
  rw [prod_eq 22, coeff_mk, show PE 22 5 3 = 2852 by decide]
  norm_num

/-- Positive control, independent route: the `X¹`-coefficient of `(1 − X)^{−24}` is `choose 24 23 = 24`. -/
theorem coeff_one_route :
    coeff 1 ((invOneSubPow ℚ 24).val) = 24 := by
  rw [invOneSubPow_val_eq_mk_sub_one_add_choose_of_pos _ _ (by norm_num), coeff_mk]
  norm_num [Nat.choose]

end QSeriesBridge.Controls
