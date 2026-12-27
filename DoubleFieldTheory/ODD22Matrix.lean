import DoubleFieldTheory.OddMetricInvariance

/-!
# O(2,2;Z) as a group of explicit 4x4 integer matrices

Module `DoubleFieldTheory.ODD22Matrix`. Core Lean only (no Mathlib), no `sorry`.

A 4x4 integer matrix is stored as four 2x2 integer blocks `M = [[A, B], [C, D]]`
(`M4` built from `M2`), and `eta = [[0, 1], [1, 0]]` in blocks. The group condition is
`IsODD22 M : M^T * eta * M = eta`, an equality of 16 integer entries.

Standard references for the mathematics being modelled (name only; nothing in those
papers is re-derived here beyond the matrix algebra stated below):
Narain, Phys. Lett. B 169 (1986) 41; Buscher, Phys. Lett. B 194 (1987) 59;
Hull-Zwiebach, arXiv:0904.4664; Hohm-Hull-Zwiebach, arXiv:1006.4823.

## Theorems and their literal content

Algebra of 4x4 integer matrices (all matrices, no group hypothesis):
* `M4.mul_assoc` : `X * Y * Z = X * (Y * Z)`.
* `M4.one_mul`, `M4.mul_one` : `1 * X = X`, `X * 1 = X`.
* `M4.transpose_mul` : `(X * Y)^T = Y^T * X^T`.
* `M4.transpose_transpose` : `(X^T)^T = X`.
* `eta_mul_eta` : `eta * eta = 1`;  `eta_transpose` : `eta^T = eta`.

Group structure of `IsODD22`:
* `isODD22_one` : `IsODD22 1`.
* `isODD22_eta` : `IsODD22 eta`.
* `isODD22_mul` : `IsODD22 M -> IsODD22 N -> IsODD22 (M * N)`.
* `inv_mul_cancel` : `IsODD22 M -> inv M * M = 1`, where `inv M = eta * M^T * eta`.

Generators (membership for every parameter value):
* `isODD22_bShift` : `IsODD22 (bShift b)` for every `b : Int`.
* `bShift_mul` : `bShift b1 * bShift b2 = bShift (b1 + b2)`.
* `bShift_zero` : `bShift 0 = 1`;  `bShift_inv` : `inv (bShift b) = bShift (-b)`.
* `isODD22_glEmbed_of_det_one` : `A.det = 1 -> IsODD22 (glEmbed A)`,
  with `glEmbed A = diag(A, (adj A)^T)`.
* `isODD22_glEmbedNeg_of_det_neg_one` : `A.det = -1 -> IsODD22 (glEmbedNeg A)`,
  with `glEmbedNeg A = diag(A, -(adj A)^T)`.
* `isODD22_glEmbed_iff` : `IsODD22 (glEmbed A) <-> A.det = 1`.
* `isODD22_glEmbedNeg_iff` : `IsODD22 (glEmbedNeg A) <-> A.det = -1`.
* `isODD22_tDual1`, `isODD22_tDual2` : the two factorized T-duality matrices are in the group.
* `tDual1_mul_tDual1`, `tDual2_mul_tDual2` : each squares to `1`.
* `tDual1_mul_tDual2` : `tDual1 * tDual2 = eta` (the full inversion);
  `tDual_comm` : `tDual1 * tDual2 = tDual2 * tDual1`.

Negative controls:
* `isODD22_symShift_iff` : the symmetric shift `[[1,0],[[[0,b],[b,0]],1]]` satisfies
  `IsODD22` if and only if `b = 0`.
* `isODD22_lowerShift_iff` : a general lower shift `[[1,0],[C,1]]` satisfies `IsODD22`
  if and only if `C` is antisymmetric (`C.a = 0`, `C.d = 0`, `C.b + C.c = 0`).
* `not_isODD22_glEmbed_det_two` : a concrete `A` with `det A = 2` whose adjugate embedding
  is not in the group (the determinant hypothesis cannot be dropped).

Link with the vector model of `OddMetricInvariance`:
* `act_one`, `act_mul` : `act` is a left action of matrix multiplication on `GenVec2`.
* `eta2_act_invariant` : `IsODD22 M -> eta2 (act M u) (act M v) = eta2 u v` for all `u v`.
* `isODD22_iff_eta2_invariant` : `IsODD22 M` if and only if `act M` preserves `eta2` on all
  pairs of vectors.
* `act_bShift`, `act_tDual1`, `act_tDual2` : the matrix generators act exactly as the
  functions `bShear`, `factorizedT1`, `factorizedT2` of `OddMetricInvariance`.

## What is NOT proved

* Nothing about `D > 2`, nothing about `O(D,D;R)`; only `D = 2` over `Int`.
* No statement that the listed generators generate the whole group.
* Only the LEFT inverse is proved (`inv M * M = 1`). The right-inverse identity
  `M * inv M = 1`, and the equivalent facts `IsODD22 (inv M)` and `IsODD22 M^T`, are true
  but are NOT proved here: over `Int` they need "a left inverse of a square matrix is a
  right inverse" (determinant theory for 4x4 matrices), which is not available without
  Mathlib; a direct attempt with `grind` on the 16 entries failed. They are proved only for
  the B-shift family (`bShift_inv` together with `bShift_mul`).
* No generalized metric, no Buscher rules, no spectrum, no partition function: this file is
  integer matrix algebra only. The words "B-shift" and "T-duality" name matrices; that these
  matrices are the ones acting on string backgrounds is the standard physical reading
  (see the references above), not a theorem of this file.
-/

namespace DoubleFieldTheory.ODD22Matrix

open DoubleFieldTheory.OddMetricInvariance

/-! ## 2x2 integer blocks -/

/-- A 2x2 integer matrix `[[a, b], [c, d]]` (row-major). -/
structure M2 where
  a : Int
  b : Int
  c : Int
  d : Int
  deriving DecidableEq, Repr

namespace M2

/-- 2x2 zero matrix. -/
def zero : M2 := ⟨0, 0, 0, 0⟩

/-- 2x2 identity matrix. -/
def one : M2 := ⟨1, 0, 0, 1⟩

/-- Entrywise sum. -/
def add (X Y : M2) : M2 := ⟨X.a + Y.a, X.b + Y.b, X.c + Y.c, X.d + Y.d⟩

/-- Entrywise negation. -/
def neg (X : M2) : M2 := ⟨-X.a, -X.b, -X.c, -X.d⟩

/-- Row-by-column matrix product. -/
def mul (X Y : M2) : M2 :=
  ⟨X.a * Y.a + X.b * Y.c, X.a * Y.b + X.b * Y.d,
   X.c * Y.a + X.d * Y.c, X.c * Y.b + X.d * Y.d⟩

/-- Transpose `[[a, c], [b, d]]`. -/
def transpose (X : M2) : M2 := ⟨X.a, X.c, X.b, X.d⟩

/-- Determinant `a d - b c`. -/
def det (X : M2) : Int := X.a * X.d - X.b * X.c

/-- Adjugate `[[d, -b], [-c, a]]`; it satisfies `adj X * X = det X * 1` (see `adj_mul`). -/
def adj (X : M2) : M2 := ⟨X.d, -X.b, -X.c, X.a⟩

/-- Literal content: `adj X * X` is the diagonal matrix with both diagonal entries `det X`,
for every 2x2 integer matrix. This is what lets the `GL(2,Z)` embedding avoid division. -/
theorem adj_mul (X : M2) : mul (adj X) X = ⟨det X, 0, 0, det X⟩ := by
  cases X
  simp only [mul, adj, det, M2.mk.injEq]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> grind

end M2

/-! ## 4x4 integer matrices in block form -/

/-- A 4x4 integer matrix in 2x2 blocks `[[A, B], [C, D]]`. Row/column order is
`(x1, x2, p1, p2)`: `A` maps `x` to `x`, `B` maps `p` to `x`, `C` maps `x` to `p`,
`D` maps `p` to `p`. -/
structure M4 where
  A : M2
  B : M2
  C : M2
  D : M2
  deriving DecidableEq, Repr

namespace M4

/-- 4x4 identity. -/
def one : M4 := ⟨M2.one, M2.zero, M2.zero, M2.one⟩

/-- Block matrix product. -/
def mul (X Y : M4) : M4 :=
  ⟨M2.add (M2.mul X.A Y.A) (M2.mul X.B Y.C), M2.add (M2.mul X.A Y.B) (M2.mul X.B Y.D),
   M2.add (M2.mul X.C Y.A) (M2.mul X.D Y.C), M2.add (M2.mul X.C Y.B) (M2.mul X.D Y.D)⟩

/-- Block transpose `[[A^T, C^T], [B^T, D^T]]`. -/
def transpose (X : M4) : M4 :=
  ⟨M2.transpose X.A, M2.transpose X.C, M2.transpose X.B, M2.transpose X.D⟩

instance : Mul M4 := ⟨mul⟩
instance : OfNat M4 1 := ⟨one⟩

theorem mul_def (X Y : M4) : X * Y = mul X Y := rfl
theorem one_def : (1 : M4) = one := rfl

/-- Literal content: the 4x4 integer matrix product is associative, for all `X Y Z`. -/
theorem mul_assoc (X Y Z : M4) : X * Y * Z = X * (Y * Z) := by
  obtain ⟨⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩⟩ := X
  obtain ⟨⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩⟩ := Y
  obtain ⟨⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩⟩ := Z
  simp only [mul_def, mul, M2.mul, M2.add, M4.mk.injEq, M2.mk.injEq]
  refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;> grind

/-- Literal content: `1 * X = X` for every 4x4 integer matrix. -/
theorem one_mul (X : M4) : 1 * X = X := by
  obtain ⟨⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩⟩ := X
  simp only [mul_def, one_def, one, mul, M2.mul, M2.add, M2.one, M2.zero, M4.mk.injEq,
    M2.mk.injEq]
  refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;> grind

/-- Literal content: `X * 1 = X` for every 4x4 integer matrix. -/
theorem mul_one (X : M4) : X * 1 = X := by
  obtain ⟨⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩⟩ := X
  simp only [mul_def, one_def, one, mul, M2.mul, M2.add, M2.one, M2.zero, M4.mk.injEq,
    M2.mk.injEq]
  refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;> grind

/-- Literal content: `(X * Y)^T = Y^T * X^T` for all 4x4 integer matrices. -/
theorem transpose_mul (X Y : M4) : transpose (X * Y) = transpose Y * transpose X := by
  obtain ⟨⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩⟩ := X
  obtain ⟨⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩⟩ := Y
  simp only [mul_def, mul, transpose, M2.mul, M2.add, M2.transpose, M4.mk.injEq, M2.mk.injEq]
  refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;> grind

/-- Literal content: transposing twice returns the matrix. -/
theorem transpose_transpose (X : M4) : transpose (transpose X) = X := rfl

end M4

/-! ## The invariant metric and the group condition -/

/-- The split-signature metric `eta = [[0, 1], [1, 0]]` in 2x2 blocks. -/
def eta : M4 := ⟨M2.zero, M2.one, M2.one, M2.zero⟩

/-- Group condition `M^T * eta * M = eta`: an equality of 4x4 integer matrices. -/
def IsODD22 (M : M4) : Prop := M4.transpose M * eta * M = eta

instance (M : M4) : Decidable (IsODD22 M) :=
  inferInstanceAs (Decidable (M4.transpose M * eta * M = eta))

/-- Literal content: `eta * eta = 1`. -/
theorem eta_mul_eta : eta * eta = 1 := by decide

/-- Literal content: `eta^T = eta`. -/
theorem eta_transpose : M4.transpose eta = eta := rfl

/-- Literal content: the identity matrix satisfies `M^T eta M = eta`. -/
theorem isODD22_one : IsODD22 1 := by decide

/-- Literal content: `eta` itself satisfies `M^T eta M = eta`.
Physical reading: `eta`, seen as a group element, exchanges the `x` block with the `p` block
(the "full inversion" exchanging the two kinds of charges on both circles). Only the matrix
identity is proved. -/
theorem isODD22_eta : IsODD22 eta := by decide

/-- Literal content: if `M^T eta M = eta` and `N^T eta N = eta` then
`(M N)^T eta (M N) = eta`, for all 4x4 integer matrices `M N`.
The proof uses only associativity and `(M N)^T = N^T M^T`, not the entries.
Physical reading: duality transformations compose. Not proved: anything beyond closure. -/
theorem isODD22_mul {M N : M4} (hM : IsODD22 M) (hN : IsODD22 N) : IsODD22 (M * N) := by
  unfold IsODD22 at *
  calc M4.transpose (M * N) * eta * (M * N)
      = M4.transpose N * (M4.transpose M * eta * M) * N := by
        rw [M4.transpose_mul]; simp only [M4.mul_assoc]
    _ = eta := by rw [hM, hN]

/-- The explicit candidate inverse `eta * M^T * eta` (no division, no determinant). -/
def inv (M : M4) : M4 := eta * M4.transpose M * eta

/-- Literal content: if `M^T eta M = eta` then `(eta M^T eta) * M = 1`.
So every element of the set `IsODD22` has an explicit integer left inverse.
Not proved: that it is also a right inverse (see the module docstring). -/
theorem inv_mul_cancel {M : M4} (hM : IsODD22 M) : inv M * M = 1 := by
  unfold IsODD22 at hM
  calc inv M * M = eta * (M4.transpose M * eta * M) := by
        unfold inv; simp only [M4.mul_assoc]
    _ = 1 := by rw [hM, eta_mul_eta]

/-! ## Generators -/

/-- B-shift matrix `[[1, 0], [B, 1]]` with antisymmetric lower block `B = [[0, b], [-b, 0]]`.
On `(x1, x2, p1, p2)` it sends `p1 ↦ p1 + b x2`, `p2 ↦ p2 - b x1` (see `act_bShift`). -/
def bShift (b : Int) : M4 := ⟨M2.one, M2.zero, ⟨0, b, -b, 0⟩, M2.one⟩

/-- Literal content: for every integer `b`, the matrix `bShift b` satisfies `M^T eta M = eta`.
Physical reading: an integer shift of the antisymmetric two-form on the two-torus is a
duality transformation. Not proved: any statement about the sigma model or its spectrum. -/
theorem isODD22_bShift (b : Int) : IsODD22 (bShift b) := by
  simp only [IsODD22, bShift, eta, M4.mul_def, M4.mul, M4.transpose, M2.mul, M2.add,
    M2.transpose, M2.one, M2.zero, M4.mk.injEq, M2.mk.injEq]
  refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;> grind

/-- Literal content: `bShift b1 * bShift b2 = bShift (b1 + b2)` for all integers `b1 b2`.
So `b ↦ bShift b` is a homomorphism from `(Int, +)` into the matrices. -/
theorem bShift_mul (b1 b2 : Int) : bShift b1 * bShift b2 = bShift (b1 + b2) := by
  simp only [bShift, M4.mul_def, M4.mul, M2.mul, M2.add, M2.one, M2.zero, M4.mk.injEq,
    M2.mk.injEq]
  refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;> grind

/-- Literal content: `bShift 0 = 1`. -/
theorem bShift_zero : bShift 0 = 1 := by decide

/-- Literal content: the explicit inverse `eta M^T eta` of `bShift b` is `bShift (-b)`. -/
theorem bShift_inv (b : Int) : inv (bShift b) = bShift (-b) := by
  simp only [inv, bShift, eta, M4.mul_def, M4.mul, M4.transpose, M2.mul, M2.add,
    M2.transpose, M2.one, M2.zero, M4.mk.injEq, M2.mk.injEq]
  refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;> grind

/-- `GL(2,Z)` embedding for determinant `+1`: `diag(A, (adj A)^T)`. When `det A = 1`,
`adj A` is the inverse of `A`, so this is `diag(A, (A^-1)^T)` without any division. -/
def glEmbed (A : M2) : M4 := ⟨A, M2.zero, M2.zero, M2.transpose (M2.adj A)⟩

/-- `GL(2,Z)` embedding for determinant `-1`: `diag(A, -(adj A)^T)`. When `det A = -1`,
`-adj A` is the inverse of `A`. -/
def glEmbedNeg (A : M2) : M4 := ⟨A, M2.zero, M2.zero, M2.neg (M2.transpose (M2.adj A))⟩

/-- Literal content: for every 2x2 integer matrix `A`, `glEmbed A` satisfies
`M^T eta M = eta` if and only if `det A = 1`. -/
theorem isODD22_glEmbed_iff (A : M2) : IsODD22 (glEmbed A) ↔ A.det = 1 := by
  obtain ⟨a, b, c, d⟩ := A
  simp only [IsODD22, glEmbed, eta, M4.mul_def, M4.mul, M4.transpose, M2.mul, M2.add,
    M2.transpose, M2.adj, M2.det, M2.one, M2.zero, M4.mk.injEq, M2.mk.injEq]
  constructor
  · intro h; grind
  · intro h
    refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;> grind

/-- Literal content: for every 2x2 integer matrix `A`, `glEmbedNeg A` satisfies
`M^T eta M = eta` if and only if `det A = -1`. -/
theorem isODD22_glEmbedNeg_iff (A : M2) : IsODD22 (glEmbedNeg A) ↔ A.det = -1 := by
  obtain ⟨a, b, c, d⟩ := A
  simp only [IsODD22, glEmbedNeg, eta, M4.mul_def, M4.mul, M4.transpose, M2.mul, M2.add,
    M2.neg, M2.transpose, M2.adj, M2.det, M2.one, M2.zero, M4.mk.injEq, M2.mk.injEq]
  constructor
  · intro h; grind
  · intro h
    refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;> grind

/-- Literal content: for every 2x2 integer matrix `A` with `det A = 1`,
`diag(A, (adj A)^T)` satisfies `M^T eta M = eta`.
Physical reading: an orientation-preserving change of basis of the torus lattice is a
duality transformation. Not proved: that these exhaust any subgroup. -/
theorem isODD22_glEmbed_of_det_one (A : M2) (h : A.det = 1) : IsODD22 (glEmbed A) :=
  (isODD22_glEmbed_iff A).mpr h

/-- Literal content: for every 2x2 integer matrix `A` with `det A = -1`,
`diag(A, -(adj A)^T)` satisfies `M^T eta M = eta`.
Physical reading: an orientation-reversing change of lattice basis is also allowed. -/
theorem isODD22_glEmbedNeg_of_det_neg_one (A : M2) (h : A.det = -1) :
    IsODD22 (glEmbedNeg A) :=
  (isODD22_glEmbedNeg_iff A).mpr h

/-- Factorized T-duality along circle 1: exchanges `x1` with `p1`, fixes `x2` and `p2`. -/
def tDual1 : M4 := ⟨⟨0, 0, 0, 1⟩, ⟨1, 0, 0, 0⟩, ⟨1, 0, 0, 0⟩, ⟨0, 0, 0, 1⟩⟩

/-- Factorized T-duality along circle 2: exchanges `x2` with `p2`, fixes `x1` and `p1`. -/
def tDual2 : M4 := ⟨⟨1, 0, 0, 0⟩, ⟨0, 0, 0, 1⟩, ⟨0, 0, 0, 1⟩, ⟨1, 0, 0, 0⟩⟩

/-- Literal content: the constant matrix `tDual1` satisfies `M^T eta M = eta` (a closed
statement checked by evaluation; there is no parameter to quantify over).
Physical reading: T-duality on one circle (Buscher, Phys. Lett. B 194 (1987) 59) acts on
the doubled charges as this element. Not proved: the Buscher rules themselves. -/
theorem isODD22_tDual1 : IsODD22 tDual1 := by decide

/-- Literal content: the constant matrix `tDual2` satisfies `M^T eta M = eta`. -/
theorem isODD22_tDual2 : IsODD22 tDual2 := by decide

/-- Literal content: `tDual1 * tDual1 = 1`. -/
theorem tDual1_mul_tDual1 : tDual1 * tDual1 = 1 := by decide

/-- Literal content: `tDual2 * tDual2 = 1`. -/
theorem tDual2_mul_tDual2 : tDual2 * tDual2 = 1 := by decide

/-- Literal content: `tDual1 * tDual2 = eta`: the product of the two factorized dualities
is the full inversion, which is the matrix `eta` itself. -/
theorem tDual1_mul_tDual2 : tDual1 * tDual2 = eta := by decide

/-- Literal content: the two factorized dualities commute. -/
theorem tDual_comm : tDual1 * tDual2 = tDual2 * tDual1 := by decide

/-! ## Negative controls -/

/-- A general lower shift `[[1, 0], [C, 1]]` with an arbitrary 2x2 integer block `C`. -/
def lowerShift (C : M2) : M4 := ⟨M2.one, M2.zero, C, M2.one⟩

/-- Symmetric (wrong) shift: lower block `[[0, b], [b, 0]]` instead of `[[0, b], [-b, 0]]`. -/
def symShift (b : Int) : M4 := lowerShift ⟨0, b, b, 0⟩

/-- Literal content: `lowerShift C` satisfies `M^T eta M = eta` if and only if
`C.a = 0`, `C.d = 0` and `C.b + C.c = 0`, i.e. if and only if `C` is antisymmetric.
This characterises exactly which lower shifts are in the group. -/
theorem isODD22_lowerShift_iff (C : M2) :
    IsODD22 (lowerShift C) ↔ C.a = 0 ∧ C.d = 0 ∧ C.b + C.c = 0 := by
  obtain ⟨a, b, c, d⟩ := C
  simp only [IsODD22, lowerShift, eta, M4.mul_def, M4.mul, M4.transpose, M2.mul, M2.add,
    M2.transpose, M2.one, M2.zero, M4.mk.injEq, M2.mk.injEq]
  constructor
  · intro h; refine ⟨?_, ?_, ?_⟩ <;> omega
  · intro h
    refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;> omega

/-- Negative control. Literal content: the symmetric shift with parameter `b` satisfies
`M^T eta M = eta` if and only if `b = 0`. So replacing the antisymmetric block of
`bShift` by a symmetric one leaves the group for every nonzero `b`. -/
theorem isODD22_symShift_iff (b : Int) : IsODD22 (symShift b) ↔ b = 0 := by
  unfold symShift
  rw [isODD22_lowerShift_iff]
  constructor
  · intro h; have := h.2.2; grind
  · intro h; subst h; exact ⟨rfl, rfl, rfl⟩

/-- Negative control. Literal content: for `A = [[2, 0], [0, 1]]` (determinant `2`), the
adjugate embedding `diag(A, (adj A)^T)` does not satisfy `M^T eta M = eta`. The determinant
hypothesis of `isODD22_glEmbed_of_det_one` cannot be dropped. -/
theorem not_isODD22_glEmbed_det_two : ¬ IsODD22 (glEmbed ⟨2, 0, 0, 1⟩) := by decide

/-! ## Link with the vector model of `OddMetricInvariance` -/

/-- Action of a 4x4 block matrix on a generalized vector, with the coordinate order
`(x1, x2, p1, p2)` as a column: `x' = A x + B p`, `p' = C x + D p`. -/
def act (M : M4) (u : GenVec2) : GenVec2 :=
  ⟨M.A.a * u.x1 + M.A.b * u.x2 + M.B.a * u.p1 + M.B.b * u.p2,
   M.A.c * u.x1 + M.A.d * u.x2 + M.B.c * u.p1 + M.B.d * u.p2,
   M.C.a * u.x1 + M.C.b * u.x2 + M.D.a * u.p1 + M.D.b * u.p2,
   M.C.c * u.x1 + M.C.d * u.x2 + M.D.c * u.p1 + M.D.d * u.p2⟩

/-- Euclidean dot product on the four coordinates (auxiliary). -/
def dot (u v : GenVec2) : Int := u.x1 * v.x1 + u.x2 * v.x2 + u.p1 * v.p1 + u.p2 * v.p2

/-- Literal content: `act 1 u = u`. -/
theorem act_one (u : GenVec2) : act 1 u = u := by
  cases u
  simp only [act, M4.one_def, M4.one, M2.one, M2.zero, GenVec2.mk.injEq]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> grind

/-- Literal content: `act (M * N) u = act M (act N u)` for all matrices and vectors:
`act` is a left action compatible with the matrix product. -/
theorem act_mul (M N : M4) (u : GenVec2) : act (M * N) u = act M (act N u) := by
  obtain ⟨⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩⟩ := M
  obtain ⟨⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩⟩ := N
  cases u
  simp only [act, M4.mul_def, M4.mul, M2.mul, M2.add, GenVec2.mk.injEq]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> grind

/-- Literal content: `eta2 u v = dot u (act eta v)`: the pairing of `OddMetricInvariance`
is the bilinear form of the matrix `eta` in the coordinate order `(x1, x2, p1, p2)`. -/
theorem eta2_eq_dot (u v : GenVec2) : eta2 u v = dot u (act eta v) := by
  cases u; cases v
  simp only [eta2, dot, act, eta, M2.one, M2.zero]
  grind

/-- Literal content: `dot (act M u) w = dot u (act M^T w)` (the transpose is the adjoint
for the Euclidean dot product), for all matrices and vectors. -/
theorem dot_act (M : M4) (u w : GenVec2) : dot (act M u) w = dot u (act (M4.transpose M) w) := by
  obtain ⟨⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩⟩ := M
  cases u; cases w
  simp only [dot, act, M4.transpose, M2.transpose]
  grind

/-- Literal content: for every matrix `M` (no hypothesis) and all vectors,
`eta2 (act M u) (act M v) = dot u (act (M^T * eta * M) v)`. -/
theorem eta2_act (M : M4) (u v : GenVec2) :
    eta2 (act M u) (act M v) = dot u (act (M4.transpose M * eta * M) v) := by
  rw [eta2_eq_dot, dot_act, ← act_mul, ← act_mul, M4.mul_assoc]

/-- Literal content: if `M^T eta M = eta` then `eta2 (act M u) (act M v) = eta2 u v` for
all generalized vectors `u v : GenVec2`. `M` is an arbitrary element of the set `IsODD22`,
not one of the listed generators.
Physical reading: every element of the matrix group preserves the pairing between the two
kinds of charges (Narain, Phys. Lett. B 169 (1986) 41, as the standard reference).
Not proved: anything about the generalized metric, the spectrum or level matching. -/
theorem eta2_act_invariant {M : M4} (hM : IsODD22 M) (u v : GenVec2) :
    eta2 (act M u) (act M v) = eta2 u v := by
  rw [eta2_act, hM, ← eta2_eq_dot]

/-- Literal content: a 4x4 integer matrix satisfies `M^T eta M = eta` if and only if its
action preserves `eta2` on all pairs of vectors. The matrix condition and the vector-model
condition define the same set. -/
theorem isODD22_iff_eta2_invariant (M : M4) :
    IsODD22 M ↔ ∀ u v : GenVec2, eta2 (act M u) (act M v) = eta2 u v := by
  constructor
  · intro h u v; exact eta2_act_invariant h u v
  · intro h
    have key : ∀ u v : GenVec2,
        dot u (act (M4.transpose M * eta * M) v) = dot u (act eta v) := by
      intro u v; rw [← eta2_act, h, eta2_eq_dot]
    unfold IsODD22
    generalize M4.transpose M * eta * M = K at key
    obtain ⟨⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩, ⟨_, _, _, _⟩⟩ := K
    have e11 := key ⟨1, 0, 0, 0⟩ ⟨1, 0, 0, 0⟩
    have e12 := key ⟨1, 0, 0, 0⟩ ⟨0, 1, 0, 0⟩
    have e13 := key ⟨1, 0, 0, 0⟩ ⟨0, 0, 1, 0⟩
    have e14 := key ⟨1, 0, 0, 0⟩ ⟨0, 0, 0, 1⟩
    have e21 := key ⟨0, 1, 0, 0⟩ ⟨1, 0, 0, 0⟩
    have e22 := key ⟨0, 1, 0, 0⟩ ⟨0, 1, 0, 0⟩
    have e23 := key ⟨0, 1, 0, 0⟩ ⟨0, 0, 1, 0⟩
    have e24 := key ⟨0, 1, 0, 0⟩ ⟨0, 0, 0, 1⟩
    have e31 := key ⟨0, 0, 1, 0⟩ ⟨1, 0, 0, 0⟩
    have e32 := key ⟨0, 0, 1, 0⟩ ⟨0, 1, 0, 0⟩
    have e33 := key ⟨0, 0, 1, 0⟩ ⟨0, 0, 1, 0⟩
    have e34 := key ⟨0, 0, 1, 0⟩ ⟨0, 0, 0, 1⟩
    have e41 := key ⟨0, 0, 0, 1⟩ ⟨1, 0, 0, 0⟩
    have e42 := key ⟨0, 0, 0, 1⟩ ⟨0, 1, 0, 0⟩
    have e43 := key ⟨0, 0, 0, 1⟩ ⟨0, 0, 1, 0⟩
    have e44 := key ⟨0, 0, 0, 1⟩ ⟨0, 0, 0, 1⟩
    simp only [dot, act, eta, M2.one, M2.zero] at e11 e12 e13 e14 e21 e22
    simp only [dot, act, eta, M2.one, M2.zero] at e23 e24 e31 e32 e33 e34
    simp only [dot, act, eta, M2.one, M2.zero] at e41 e42 e43 e44
    simp only [eta, M2.one, M2.zero, M4.mk.injEq, M2.mk.injEq]
    refine ⟨⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;> grind

/-- Literal content: the matrix `bShift b` acts on `GenVec2` exactly as the function
`bShear b` of `OddMetricInvariance`, for every `b` and every vector. -/
theorem act_bShift (b : Int) (u : GenVec2) : act (bShift b) u = bShear b u := by
  cases u
  simp only [act, bShift, bShear, M2.one, M2.zero, GenVec2.mk.injEq]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> grind

/-- Literal content: the matrix `tDual1` acts as `factorizedT1` of `OddMetricInvariance`. -/
theorem act_tDual1 (u : GenVec2) : act tDual1 u = factorizedT1 u := by
  cases u
  simp only [act, tDual1, factorizedT1, GenVec2.mk.injEq]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> grind

/-- Literal content: the matrix `tDual2` acts as `factorizedT2` of `OddMetricInvariance`. -/
theorem act_tDual2 (u : GenVec2) : act tDual2 u = factorizedT2 u := by
  cases u
  simp only [act, tDual2, factorizedT2, GenVec2.mk.injEq]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> grind

#print axioms M4.mul_assoc
#print axioms M4.transpose_mul
#print axioms isODD22_mul
#print axioms isODD22_one
#print axioms isODD22_eta
#print axioms inv_mul_cancel
#print axioms isODD22_bShift
#print axioms bShift_mul
#print axioms isODD22_glEmbed_of_det_one
#print axioms isODD22_glEmbedNeg_of_det_neg_one
#print axioms isODD22_tDual1
#print axioms isODD22_tDual2
#print axioms tDual1_mul_tDual2
#print axioms isODD22_symShift_iff
#print axioms isODD22_lowerShift_iff
#print axioms eta2_act_invariant
#print axioms isODD22_iff_eta2_invariant
#print axioms act_bShift

end DoubleFieldTheory.ODD22Matrix
