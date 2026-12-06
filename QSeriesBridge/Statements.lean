import Mathlib
import DualScaleDyons.DMVV

/-!
# QSeriesBridge — frozen statements (P1 #7 of the owner's work plan, December 2026)

Frozen by Xavier Callens on 2026-12-06 ("Geler + contrôle sur l'exposant"), from
`docs/STATEMENTS_QSERIES_BRIDGE_PROPOSAL_2026-12-06.md` (form A, LeanMaster PR #16). Each statement is a `Prop`-valued
definition, so `tools/statement_lock.py` locks its full text. Proofs live in `QSeriesBridge/Proofs.lean`, controls in
`QSeriesBridge/Controls.lean`. An agent may add proofs and controls, never change this file without a new owner freeze.

Purpose: the integers `DualScaleDyons.p24 n` (a list fold, `DualScaleDyons/DMVV.lean`) become coefficients of a power-series
product, as theorems rather than lists of integers. Tier A for the arithmetic only. Nothing here is about black holes,
`1/Φ₁₀`, or the Göttsche/Euler-number interpretation (Tier L).
-/

open PowerSeries

namespace QSeriesBridge

/-- Q1: the coefficients of the truncated product `∏_{r=1}^{5} (1 − X^r)^{−24}` are `p₂₄(0), …, p₂₄(5)`. -/
def P24ProductValues : Prop :=
  ∀ n, n ≤ 5 → coeff n (∏ r ∈ Finset.Icc 1 5, ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ 24) =
    ((DualScaleDyons.p24 n : ℤ) : ℚ)

/-- Q2: truncation has no effect — coefficient `n` does not depend on the factors `r > n`. -/
def P24ProductStable : Prop :=
  ∀ n M, n ≤ M → coeff n (∏ r ∈ Finset.Icc 1 M, ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ 24) =
    coeff n (∏ r ∈ Finset.Icc 1 n, ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ 24)

/-- Q3 (negative control, frozen with the statements): 3201 is not the coefficient of `X³`. -/
def P24NegativeControl : Prop :=
  coeff 3 (∏ r ∈ Finset.Icc 1 5, ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ 24) ≠ 3201

end QSeriesBridge
