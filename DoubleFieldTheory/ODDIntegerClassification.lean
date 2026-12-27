import DoubleFieldTheory.GeneralizedGeometry
import DoubleFieldTheory.TDualityBuscher

/-!
# Classification of `O(1,1;ℤ)` and the general diagonal generalized metric

Core Lean 4, no Mathlib. Every statement below is quantified over all integers;
nothing is settled by evaluating one numerical instance.

What is proved (literally):

* `isODD_iff`            : `Mᵀ η M = η` over `ℤ` iff `a*c = 0 ∧ b*d = 0 ∧ a*d + b*c = 1`.
* `isODD_classification` : the integer solutions are exactly `±1` and `±σ₁` (four matrices).
* `isODD_mul`, `isODD_det`: closure under product, and `det = ±1`.
* `btwist_isODD_iff`     : the "B-twist" `[[1,0],[b,1]]` is in `O(1,1;ℤ)` **only for `b = 0`**.
  This is the expected physics (an antisymmetric `B` has no component in `D = 1`), and it is a
  negative control on `GeneralizedGeometry.btwist_preserves_eta`, which checks the two
  off-diagonal entries only.
* `genMetric_eta_genMetric`, `genMetric_coset_iff`: `H η H = (g·g') η` for every diagonal
  `H = diag(g, g')`; hence the coset condition `H η H = η` holds iff `g·g' = 1`.
* `t_duality_congruence_general`: `σ₁ᵀ diag(g, g') σ₁ = diag(g', g)` for all `g, g'`
  (the `R ↔ 1/R` exchange, not only its self-dual fixed point).

What is *not* proved here: anything about `O(D,D)` for `D > 1`, about real or rational
radii, or about string theory as physics. Sources for the definitions: Hull–Zwiebach,
arXiv:0904.4664; Hohm–Hull–Zwiebach, arXiv:1006.4823; Buscher, Phys. Lett. B 194 (1987) 59.
-/

namespace DoubleFieldTheory.ODDIntegerClassification

open DoubleFieldTheory.GeneralizedGeometry
open DoubleFieldTheory.TDualityBuscher

instance (M : Mat2) : Decidable (IsODD M) := by
  unfold IsODD; exact inferInstance

/-- Integer units: `x * y = 1` forces `x = y = 1` or `x = y = -1`. -/
theorem int_mul_eq_one {x y : Int} (h : x * y = 1) :
    (x = 1 ∧ y = 1) ∨ (x = -1 ∧ y = -1) := by
  have hn : x.natAbs * y.natAbs = 1 := by
    rw [← Int.natAbs_mul, h]; rfl
  have hx : x.natAbs = 1 := Nat.eq_one_of_mul_eq_one_right hn
  have hy : y.natAbs = 1 := Nat.eq_one_of_mul_eq_one_left hn
  have hx' : x = 1 ∨ x = -1 := by omega
  have hy' : y = 1 ∨ y = -1 := by omega
  rcases hx' with rfl | rfl <;> rcases hy' with rfl | rfl <;> simp_all

/-- The `O(1,1)` condition unfolded into three scalar equations. -/
theorem isODD_iff (M : Mat2) :
    IsODD M ↔ M.a * M.c = 0 ∧ M.b * M.d = 0 ∧ M.a * M.d + M.b * M.c = 1 := by
  cases M with
  | mk a b c d =>
    simp only [IsODD, MatMul, MatTranspose, ODD_Eta, Mat2.mk.injEq]
    have e1 : c * a = a * c := Int.mul_comm c a
    have e2 : d * b = b * d := Int.mul_comm d b
    have e3 : c * b = b * c := Int.mul_comm c b
    have e4 : d * a = a * d := Int.mul_comm d a
    constructor
    · rintro ⟨h1, h2, _, h4⟩
      simp only [Int.zero_mul, Int.one_mul, Int.zero_add, Int.add_zero] at h1 h2 h4
      rw [e1] at h1; rw [e2] at h4; rw [e3] at h2
      exact ⟨by omega, by omega, by omega⟩
    · rintro ⟨h1, h2, h3⟩
      simp only [Int.zero_mul, Int.one_mul, Int.zero_add, Int.add_zero]
      rw [e1, e2, e3, e4]
      exact ⟨by omega, by omega, by omega, by omega⟩

/-- Minus the identity matrix, as an element of the group. -/
def NegIdentity2 : Mat2 := { a := -1, b := 0, c := 0, d := -1 }

/-- `-σ₁`. -/
def NegInversionGen : Mat2 := { a := 0, b := -1, c := -1, d := 0 }

/-- **Classification of `O(1,1;ℤ)`.** The group has exactly four elements. -/
theorem isODD_classification (M : Mat2) :
    IsODD M ↔ M = Identity2 ∨ M = NegIdentity2 ∨ M = InversionGen ∨ M = NegInversionGen := by
  constructor
  · intro h
    obtain ⟨h1, h2, h3⟩ := (isODD_iff M).mp h
    cases M with
    | mk a b c d =>
      simp only at h1 h2 h3
      simp only [Identity2, NegIdentity2, InversionGen, NegInversionGen, Mat2.mk.injEq]
      rcases Int.mul_eq_zero.mp h1 with ha | hc
      · subst ha
        have hbc : b * c = 1 := by simpa using h3
        rcases int_mul_eq_one hbc with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
        · have : d = 0 := by simpa using h2
          simp [this]
        · have : d = 0 := by simpa using h2
          simp [this]
      · subst hc
        have had : a * d = 1 := by simpa using h3
        rcases int_mul_eq_one had with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
        · have : b = 0 := by simpa using h2
          simp [this]
        · have : b = 0 := by simpa using h2
          simp [this]
  · rintro (rfl | rfl | rfl | rfl) <;> decide

/-- `O(1,1;ℤ)` is closed under matrix product. -/
theorem isODD_mul {M N : Mat2} (hM : IsODD M) (hN : IsODD N) : IsODD (MatMul M N) := by
  rcases (isODD_classification M).mp hM with rfl | rfl | rfl | rfl <;>
  rcases (isODD_classification N).mp hN with rfl | rfl | rfl | rfl <;> decide

/-- Every element of `O(1,1;ℤ)` has determinant `±1`. -/
theorem isODD_det {M : Mat2} (hM : IsODD M) : Det2 M = 1 ∨ Det2 M = -1 := by
  rcases (isODD_classification M).mp hM with rfl | rfl | rfl | rfl <;> decide

/-- Every element of `O(1,1;ℤ)` is an involution. -/
theorem isODD_involutive {M : Mat2} (hM : IsODD M) : MatMul M M = Identity2 := by
  rcases (isODD_classification M).mp hM with rfl | rfl | rfl | rfl <;> decide

/-- **Negative control.** In `D = 1` the matrix `[[1,0],[b,1]]` preserves `η` only for
`b = 0`: the diagonal entry of `Mᵀ η M` is `2b`. -/
theorem btwist_isODD_iff (b : Int) : IsODD (BTwist b) ↔ b = 0 := by
  rw [isODD_iff]
  simp only [BTwist]
  constructor
  · rintro ⟨h1, _, _⟩; omega
  · rintro rfl; decide

/-- `H η H = (g·g') η` for every diagonal generalized metric, entrywise. -/
theorem genMetric_eta_genMetric (g g' : Int) :
    MatMul (GenMetric g g') (MatMul ODD_Eta (GenMetric g g'))
      = { a := 0, b := g * g', c := g * g', d := 0 } := by
  simp [MatMul, ODD_Eta, GenMetric, Int.mul_comm]

/-- The coset condition `H η H = η` holds iff `g' ` is the inverse of `g`. -/
theorem genMetric_coset_iff (g g' : Int) :
    MatMul (GenMetric g g') (MatMul ODD_Eta (GenMetric g g')) = ODD_Eta ↔ g * g' = 1 := by
  rw [genMetric_eta_genMetric]
  simp [ODD_Eta]

/-- Over `ℤ` the coset condition leaves only `g = g' = ±1`; of these only `g = 1` is a
positive metric. This is why the integer model sees nothing but the self-dual point. -/
theorem genMetric_coset_int (g g' : Int)
    (h : MatMul (GenMetric g g') (MatMul ODD_Eta (GenMetric g g')) = ODD_Eta) :
    (g = 1 ∧ g' = 1) ∨ (g = -1 ∧ g' = -1) :=
  int_mul_eq_one ((genMetric_coset_iff g g').mp h)

/-- **T-duality for every diagonal background**: `σ₁ᵀ diag(g, g') σ₁ = diag(g', g)`. -/
theorem t_duality_congruence_general (g g' : Int) :
    MatMul (MatTranspose InversionGen) (MatMul (GenMetric g g') InversionGen)
      = GenMetric g' g := by
  simp [MatMul, MatTranspose, InversionGen, GenMetric]

/-- T-duality maps coset elements to coset elements. -/
theorem t_duality_preserves_coset (g g' : Int) (h : g * g' = 1) : g' * g = 1 := by
  rw [Int.mul_comm]; exact h

#print axioms isODD_classification
#print axioms isODD_mul
#print axioms btwist_isODD_iff
#print axioms genMetric_coset_iff
#print axioms t_duality_congruence_general

end DoubleFieldTheory.ODDIntegerClassification
