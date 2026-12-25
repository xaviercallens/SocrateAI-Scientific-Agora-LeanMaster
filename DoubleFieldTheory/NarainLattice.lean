/-!
# The Narain lattice `II_{d,d}` as integer algebra, for general `d`

Core Lean 4, no Mathlib, no import. A lattice vector is a list of
(momentum `n_i`, winding `w_i`) integer pairs; its length is the number `d` of compact
directions. All statements are quantified over all integers and, unless a statement says
`d = 1` or `d = 2` explicitly, over all lists (all `d`).

The pairing is `⟪v, v'⟫ = Σ_i (n_i w'_i + w_i n'_i)`. On lists of different lengths the
definition truncates to the shorter one; every theorem that needs equal lengths says so.

What is proved (literally):

1. Pairing.
   * `pair_comm`         : `⟪u, v⟫ = ⟪v, u⟫` for all lists.
   * `pair_add_left`, `pair_add_right` : additivity in each argument, when the two summands
     have equal length.
   * `pair_neg_left`, `pair_neg_right`, `pair_neg_neg` : `⟪-u, v⟫ = -⟪u, v⟫`, etc.
   * `pair_zero_right`, `pair_zero_left` : pairing with a zero vector of any length is `0`.
   * `pair_add_left_fails_for_unequal_lengths` : NEGATIVE CONTROL, the equal-length
     hypothesis of `pair_add_left` cannot be removed.
2. Evenness, every `d`.
   * `pair_self`         : `⟪v, v⟫ = 2 * Σ_i n_i w_i`.
   * `even_norm`         : `2 ∣ ⟪v, v⟫`.
3. Level matching and T-duality.
   * `levelN_swapAll`, `levelN_swapAt` : `N = Σ n_i w_i` is unchanged by exchanging
     `n ↔ w` in every slot, resp. in one chosen slot `k`.
   * `norm_swapAll`, `norm_swapAt` : the same for the norm `⟪v, v⟫`.
   * `swapAll_swapAll`, `swapAt_swapAt` : both exchanges are involutions.
   * `pair_swapAll`, `pair_swapAt` : both exchanges preserve the pairing of any two vectors.
   * `swapAll_length`, `swapAt_length` : they preserve `d`.
4. Unimodularity for `d = 1` and `d = 2`, non-degeneracy for every `d`.
   * `gram1_det`, `gram2_det` : the Gram matrix of the standard basis has determinant `-1`
     (`d = 1`, a 2x2 matrix) and `+1` (`d = 2`, a 4x4 matrix).
   * `gram1_entries`, `gram2_entries` : the Gram matrices themselves, entry by entry.
   * `det4_diag`, `det4_swap_rows_01` : sanity checks on the hand-written 4x4 determinant
     (diagonal matrices; sign change under exchange of the first two rows), for all entries.
   * `perfect_pairing_d1`, `perfect_pairing_d2` : for every prescribed integer values on the
     standard basis there is exactly one lattice vector of that length realising them.
   * `nondegenerate`     : for every `d`, if `⟪v, u⟫ = 0` for all `u` of the same length as
     `v`, then `v` is the zero vector of that length.
5. Signature evidence without real numbers.
   * `four_mul_eq_sq_sub_sq` : `4 n w = (n+w)^2 - (n-w)^2`.
   * `two_norm_eq_plus_sub_minus` : `2 ⟪v, v⟫ = Σ (n_i+w_i)^2 - Σ (n_i-w_i)^2`.
   * `int_mul_self_nonneg`, `plusSq_nonneg`, `minusSq_nonneg` : `0 ≤ x*x`, and each of the
     two sums is `≥ 0`.
   * `light_cone_parity` : `(n+w) - (n-w) = 2 w`, i.e. the new coordinates have equal parity
     (the change of variables has index 2, it is not a change of `ℤ`-basis).
6. Negative control.
   * `euclid_not_even`, `euclid_odd_vector` : the Euclidean form `Σ (n_i^2 + w_i^2)` on the
     same vectors is NOT even: for every `d` there is a vector of length `d + 1` of norm `1`.

What is NOT proved here: that `II_{d,d}` is the unique even unimodular lattice of signature
`(d,d)`; unimodularity for `d ≥ 3` (only non-degeneracy over `ℤ` is proved in general, which
is weaker); the signature as a statement about a real quadratic form (item 5 is the integer
identity that underlies it, with `d` non-negative squares of each sign, nothing more); the
action of the full group `O(d,d;ℤ)`; any statement about the string spectrum, the Virasoro
constraints `L_0 - \bar L_0`, modular invariance, or string theory as physics. "Level
matching" below means only the algebraic identity `⟪v,v⟫ = 2N`.

Standard references for the definitions (name only): Narain, Phys. Lett. B 169 (1986) 41;
Buscher, Phys. Lett. B 194 (1987) 59; Hull–Zwiebach, arXiv:0904.4664;
Hohm–Hull–Zwiebach, arXiv:1006.4823.
-/

namespace DoubleFieldTheory.NarainLattice

/-- A lattice vector: a list of (momentum, winding) integer pairs, one per compact direction.
The length of the list is `d`. -/
abbrev Vec := List (Int × Int)

/-! ## Definitions -/

/-- The pairing `⟪v, v'⟫ = Σ_i (n_i w'_i + w_i n'_i)`, truncated to the shorter list. -/
def pair : Vec → Vec → Int
  | [], _ => 0
  | _ :: _, [] => 0
  | (n, w) :: v, (n', w') :: v' => n * w' + w * n' + pair v v'

/-- Slot-wise sum, truncated to the shorter list. -/
def add : Vec → Vec → Vec
  | [], _ => []
  | _ :: _, [] => []
  | (n, w) :: v, (n', w') :: v' => (n + n', w + w') :: add v v'

/-- Slot-wise negation. -/
def neg : Vec → Vec
  | [] => []
  | (n, w) :: v => (-n, -w) :: neg v

/-- The zero vector with `d` slots. -/
def zero : Nat → Vec
  | 0 => []
  | d + 1 => (0, 0) :: zero d

/-- `N = Σ_i n_i w_i`. -/
def levelN : Vec → Int
  | [] => 0
  | (n, w) :: v => n * w + levelN v

/-- Exchange momentum and winding in every slot. -/
def swapAll : Vec → Vec
  | [] => []
  | (n, w) :: v => (w, n) :: swapAll v

/-- Exchange momentum and winding in slot `k` only (no effect if `k ≥ d`). -/
def swapAt : Nat → Vec → Vec
  | _, [] => []
  | 0, (n, w) :: v => (w, n) :: v
  | k + 1, x :: v => x :: swapAt k v

/-- `Σ_i (n_i + w_i)^2`. -/
def plusSq : Vec → Int
  | [] => 0
  | (n, w) :: v => (n + w) * (n + w) + plusSq v

/-- `Σ_i (n_i - w_i)^2`. -/
def minusSq : Vec → Int
  | [] => 0
  | (n, w) :: v => (n - w) * (n - w) + minusSq v

/-- The Euclidean form `Σ_i (n_i^2 + w_i^2)`, used only as a negative control. -/
def euclid : Vec → Int
  | [] => 0
  | (n, w) :: v => n * n + w * w + euclid v

/-! ## 1. The pairing -/

/-- Literal: `⟪u, v⟫ = ⟪v, u⟫` for all lists `u, v` (any lengths).
Reading: the `O(d,d)` form is symmetric. Not proved: nothing beyond this identity. -/
theorem pair_comm : ∀ (u v : Vec), pair u v = pair v u
  | [], [] => rfl
  | [], _ :: _ => rfl
  | _ :: _, [] => rfl
  | (a, b) :: u, (c, d) :: v => by
      have ih := pair_comm u v
      simp only [pair]
      grind

/-- Literal: `add u v` has the length of `u` when `u` and `v` have equal length. -/
theorem add_length : ∀ (u v : Vec), u.length = v.length → (add u v).length = u.length
  | [], _, _ => rfl
  | _ :: _, [], h => by simp at h
  | (a, b) :: u, (c, d) :: v, h => by
      have ih := add_length u v (by simpa using h)
      simp [add, ih]

/-- Literal: `⟪u + v, x⟫ = ⟪u, x⟫ + ⟪v, x⟫` whenever `u` and `v` have the same length
(`x` arbitrary). Reading: the pairing is additive in its first argument on `ℤ^{2d}`.
Not proved: the statement without the length hypothesis, which is false, see
`pair_add_left_fails_for_unequal_lengths`. -/
theorem pair_add_left :
    ∀ (u v x : Vec), u.length = v.length → pair (add u v) x = pair u x + pair v x
  | [], [], _, _ => by simp [add, pair]
  | [], _ :: _, _, h => by simp at h
  | _ :: _, [], _, h => by simp at h
  | (a, b) :: u, (c, d) :: v, [], _ => by simp [add, pair]
  | (a, b) :: u, (c, d) :: v, (e, f) :: x, h => by
      have ih := pair_add_left u v x (by simpa using h)
      simp only [add, pair]
      grind

/-- Literal: `⟪x, u + v⟫ = ⟪x, u⟫ + ⟪x, v⟫` whenever `u` and `v` have the same length. -/
theorem pair_add_right (x u v : Vec) (h : u.length = v.length) :
    pair x (add u v) = pair x u + pair x v := by
  rw [pair_comm x (add u v), pair_add_left u v x h, pair_comm u x, pair_comm v x]

/-- NEGATIVE CONTROL. Literal: it is false that `⟪u + v, x⟫ = ⟪u, x⟫ + ⟪v, x⟫` for all
lists. Witness: `u = []`, `v = [(1,0)]`, `x = [(0,1)]` gives `0` on the left, `1` on the
right. Reading: vectors of different `d` do not live in one lattice; the truncating
definitions are only meaningful at equal length, as `pair_add_left` assumes. -/
theorem pair_add_left_fails_for_unequal_lengths :
    ¬ ∀ (u v x : Vec), pair (add u v) x = pair u x + pair v x := by
  intro h
  have h1 := h [] [(1, 0)] [(0, 1)]
  simp [add, pair] at h1

/-- Literal: `⟪-u, v⟫ = -⟪u, v⟫` for all lists. -/
theorem pair_neg_left : ∀ (u v : Vec), pair (neg u) v = - pair u v
  | [], _ => by simp [neg, pair]
  | _ :: _, [] => by simp [neg, pair]
  | (a, b) :: u, (c, d) :: v => by
      have ih := pair_neg_left u v
      simp only [neg, pair]
      grind

/-- Literal: `⟪u, -v⟫ = -⟪u, v⟫` for all lists. -/
theorem pair_neg_right (u v : Vec) : pair u (neg v) = - pair u v := by
  rw [pair_comm u (neg v), pair_neg_left v u, pair_comm v u]

/-- Literal: `⟪-u, -v⟫ = ⟪u, v⟫` for all lists. Reading: `v ↦ -v` is an isometry. -/
theorem pair_neg_neg (u v : Vec) : pair (neg u) (neg v) = pair u v := by
  rw [pair_neg_left, pair_neg_right]
  omega

/-- Literal: `⟪v, 0_d⟫ = 0` for every list `v` and every `d`. -/
theorem pair_zero_right : ∀ (v : Vec) (d : Nat), pair v (zero d) = 0
  | [], _ => rfl
  | _ :: _, 0 => rfl
  | (a, b) :: v, d + 1 => by
      have ih := pair_zero_right v d
      simp only [zero, pair]
      grind

/-- Literal: `⟪0_d, v⟫ = 0` for every list `v` and every `d`. -/
theorem pair_zero_left (v : Vec) (d : Nat) : pair (zero d) v = 0 := by
  rw [pair_comm, pair_zero_right]

/-- Literal: the zero vector with `d` slots has length `d`. -/
theorem zero_length : ∀ d : Nat, (zero d).length = d
  | 0 => rfl
  | d + 1 => by simp [zero, zero_length d]

/-! ## 2. Evenness for every `d` -/

/-- Literal: `⟪v, v⟫ = 2 * Σ_i n_i w_i` for every list `v`.
Reading: the norm of a momentum/winding vector is twice `N = n·w`.
Not proved: any identification of `N` with oscillator levels. -/
theorem pair_self : ∀ v : Vec, pair v v = 2 * levelN v
  | [] => rfl
  | (n, w) :: v => by
      have ih := pair_self v
      simp only [pair, levelN]
      grind

/-- Literal: `2 ∣ ⟪v, v⟫` for every list `v`, i.e. for every `d`.
Reading: the lattice is even. Compare the negative control `euclid_not_even`. -/
theorem even_norm (v : Vec) : (2 : Int) ∣ pair v v :=
  ⟨levelN v, pair_self v⟩

/-! ## 3. Level matching and T-duality -/

/-- Literal: `swapAll` preserves the length. -/
theorem swapAll_length : ∀ v : Vec, (swapAll v).length = v.length
  | [] => rfl
  | (n, w) :: v => by simp [swapAll, swapAll_length v]

/-- Literal: `swapAt k` preserves the length. -/
theorem swapAt_length : ∀ (k : Nat) (v : Vec), (swapAt k v).length = v.length
  | _, [] => by simp [swapAt]
  | 0, (n, w) :: v => by simp [swapAt]
  | k + 1, x :: v => by simp [swapAt, swapAt_length k v]

/-- Literal: exchanging `n ↔ w` in every slot twice gives back the vector. -/
theorem swapAll_swapAll : ∀ v : Vec, swapAll (swapAll v) = v
  | [] => rfl
  | (n, w) :: v => by simp [swapAll, swapAll_swapAll v]

/-- Literal: exchanging `n ↔ w` in slot `k` twice gives back the vector, for every `k`. -/
theorem swapAt_swapAt : ∀ (k : Nat) (v : Vec), swapAt k (swapAt k v) = v
  | _, [] => by simp [swapAt]
  | 0, (n, w) :: v => by simp [swapAt]
  | k + 1, x :: v => by simp [swapAt, swapAt_swapAt k v]

/-- Literal: `⟪swapAll u, swapAll v⟫ = ⟪u, v⟫` for all lists.
Reading: full momentum/winding exchange (T-duality on every circle) is an isometry of the
pairing. Not proved: that it is a symmetry of any spectrum or partition function. -/
theorem pair_swapAll : ∀ (u v : Vec), pair (swapAll u) (swapAll v) = pair u v
  | [], _ => by simp [swapAll, pair]
  | (a, b) :: u, [] => by simp [swapAll, pair]
  | (a, b) :: u, (c, d) :: v => by
      have ih := pair_swapAll u v
      simp only [swapAll, pair]
      grind

/-- Literal: `⟪swapAt k u, swapAt k v⟫ = ⟪u, v⟫` for all lists and every slot index `k`.
Reading: T-duality on a single chosen circle is an isometry of the pairing. -/
theorem pair_swapAt : ∀ (k : Nat) (u v : Vec), pair (swapAt k u) (swapAt k v) = pair u v
  | _, [], _ => by simp [swapAt, pair]
  | 0, (a, b) :: u, [] => by simp [swapAt, pair]
  | k + 1, x :: u, [] => by simp [swapAt, pair]
  | 0, (a, b) :: u, (c, d) :: v => by
      simp only [swapAt, pair]
      grind
  | k + 1, (a, b) :: u, (c, d) :: v => by
      have ih := pair_swapAt k u v
      simp only [swapAt, pair]
      grind

/-- Literal: `N(swapAll v) = N(v)` with `N = Σ n_i w_i`. -/
theorem levelN_swapAll : ∀ v : Vec, levelN (swapAll v) = levelN v
  | [] => rfl
  | (n, w) :: v => by
      have ih := levelN_swapAll v
      simp only [swapAll, levelN]
      grind

/-- Literal: `N(swapAt k v) = N(v)` for every slot index `k`. -/
theorem levelN_swapAt : ∀ (k : Nat) (v : Vec), levelN (swapAt k v) = levelN v
  | _, [] => by simp [swapAt]
  | 0, (n, w) :: v => by
      simp only [swapAt, levelN]
      grind
  | k + 1, (n, w) :: v => by
      have ih := levelN_swapAt k v
      simp only [swapAt, levelN]
      grind

/-- Literal: the T-dual vector (all slots exchanged) has the same norm.
Reading: `⟪v,v⟫ = 2N` is T-duality invariant. -/
theorem norm_swapAll (v : Vec) : pair (swapAll v) (swapAll v) = pair v v :=
  pair_swapAll v v

/-- Literal: the vector with slot `k` exchanged has the same norm, for every `k`. -/
theorem norm_swapAt (k : Nat) (v : Vec) : pair (swapAt k v) (swapAt k v) = pair v v :=
  pair_swapAt k v v

/-! ## 4. Unimodularity (`d = 1`, `d = 2`) and non-degeneracy (all `d`) -/

/-- Gram matrix of a list of vectors: entry `(i, j)` is `⟪B_i, B_j⟫` (out-of-range indices
read the empty vector, hence give `0`). -/
def gram (B : List Vec) (i j : Nat) : Int :=
  pair (B.getD i []) (B.getD j [])

/-- Determinant of the upper-left 2x2 block of an integer matrix `m i j`. -/
def det2 (m : Nat → Nat → Int) : Int :=
  m 0 0 * m 1 1 - m 0 1 * m 1 0

/-- Determinant of the upper-left 3x3 block (rule of Sarrus). -/
def det3 (m : Nat → Nat → Int) : Int :=
  m 0 0 * (m 1 1 * m 2 2 - m 1 2 * m 2 1)
    - m 0 1 * (m 1 0 * m 2 2 - m 1 2 * m 2 0)
    + m 0 2 * (m 1 0 * m 2 1 - m 1 1 * m 2 0)

/-- Column index of the minor obtained by deleting column `k`. -/
def skipCol (k j : Nat) : Nat := if j < k then j else j + 1

/-- Determinant of the upper-left 4x4 block, by cofactor expansion along row `0`. -/
def det4 (m : Nat → Nat → Int) : Int :=
  m 0 0 * det3 (fun i j => m (i + 1) (skipCol 0 j))
    - m 0 1 * det3 (fun i j => m (i + 1) (skipCol 1 j))
    + m 0 2 * det3 (fun i j => m (i + 1) (skipCol 2 j))
    - m 0 3 * det3 (fun i j => m (i + 1) (skipCol 3 j))

/-- Diagonal 4x4 matrix. -/
def diag4 (a b c d : Int) (i j : Nat) : Int :=
  if i = j then (match i with | 0 => a | 1 => b | 2 => c | _ => d) else 0

/-- Sanity check on `det4`. Literal: `det4 (diag a b c d) = a*b*c*d` for all integers. -/
theorem det4_diag (a b c d : Int) : det4 (diag4 a b c d) = a * b * c * d := by
  simp [det4, det3, skipCol, diag4, Int.mul_assoc]

/-- Exchange rows `0` and `1` of a matrix. -/
def swapRows01 (m : Nat → Nat → Int) (i j : Nat) : Int :=
  match i with
  | 0 => m 1 j
  | 1 => m 0 j
  | _ => m i j

/-- Sanity check on `det4`. Literal: exchanging rows `0` and `1` of an arbitrary integer
matrix flips the sign of `det4`. -/
theorem det4_swap_rows_01 (m : Nat → Nat → Int) : det4 (swapRows01 m) = - det4 m := by
  simp only [det4, det3, skipCol, swapRows01]
  simp
  grind

/-- Standard basis for `d = 1`: `e = (n=1, w=0)`, `f = (n=0, w=1)`. -/
def basis1 : List Vec := [[(1, 0)], [(0, 1)]]

/-- Standard basis for `d = 2`, ordered `e_1, f_1, e_2, f_2`. -/
def basis2 : List Vec :=
  [[(1, 0), (0, 0)], [(0, 1), (0, 0)], [(0, 0), (1, 0)], [(0, 0), (0, 1)]]

/-- Literal: the `d = 1` Gram matrix is `[[0,1],[1,0]]`. -/
theorem gram1_entries :
    gram basis1 0 0 = 0 ∧ gram basis1 0 1 = 1 ∧ gram basis1 1 0 = 1 ∧ gram basis1 1 1 = 0 := by
  simp [gram, basis1, pair]

/-- Literal: the determinant of the `d = 1` Gram matrix of the standard basis is `-1`.
Reading: the hyperbolic plane `II_{1,1}` is unimodular (`|det| = 1`) and indefinite.
Not proved here by itself: perfectness, see `perfect_pairing_d1`. -/
theorem gram1_det : det2 (gram basis1) = -1 := by
  simp [det2, gram, basis1, pair]

/-- Literal: the `d = 2` Gram matrix in the order `e_1, f_1, e_2, f_2` is block diagonal
with two blocks `[[0,1],[1,0]]`; all sixteen entries are listed. -/
theorem gram2_entries :
    (gram basis2 0 0 = 0 ∧ gram basis2 0 1 = 1 ∧ gram basis2 0 2 = 0 ∧ gram basis2 0 3 = 0) ∧
    (gram basis2 1 0 = 1 ∧ gram basis2 1 1 = 0 ∧ gram basis2 1 2 = 0 ∧ gram basis2 1 3 = 0) ∧
    (gram basis2 2 0 = 0 ∧ gram basis2 2 1 = 0 ∧ gram basis2 2 2 = 0 ∧ gram basis2 2 3 = 1) ∧
    (gram basis2 3 0 = 0 ∧ gram basis2 3 1 = 0 ∧ gram basis2 3 2 = 1 ∧ gram basis2 3 3 = 0) := by
  simp [gram, basis2, pair]

/-- Literal: the determinant of the `d = 2` Gram matrix of the standard basis is `+1`.
Reading: `II_{2,2}` is unimodular. Not proved: the analogous statement for `d ≥ 3`. -/
theorem gram2_det : det4 (gram basis2) = 1 := by
  simp [det4, det3, skipCol, gram, basis2, pair]

/-- Literal (`d = 1`): for all integers `a, b` there is a vector `v` of length `1` with
`⟪v, e⟫ = a` and `⟪v, f⟫ = b`, and any vector of length `1` with these two values equals `v`.
Reading: the map `v ↦ ⟪v, ·⟫` from the lattice to its dual is a bijection, i.e. the pairing
is perfect over `ℤ` (self-duality of `II_{1,1}`). -/
theorem perfect_pairing_d1 (a b : Int) :
    ∃ v : Vec, v.length = 1 ∧ pair v [(1, 0)] = a ∧ pair v [(0, 1)] = b ∧
      ∀ v' : Vec, v'.length = 1 → pair v' [(1, 0)] = a → pair v' [(0, 1)] = b → v' = v := by
  refine ⟨[(b, a)], rfl, by simp [pair], by simp [pair], ?_⟩
  intro v' hl h1 h2
  match v', hl with
  | [(n, w)], _ =>
    simp [pair] at h1 h2
    simp [h1, h2]

/-- Literal (`d = 2`): for all integers `a₁, b₁, a₂, b₂` there is a vector `v` of length `2`
whose pairings with `e_1, f_1, e_2, f_2` are `a₁, b₁, a₂, b₂`, and any vector of length `2`
with these four values equals `v`.
Reading: the pairing of `II_{2,2}` is perfect over `ℤ`.
Not proved: perfectness for `d ≥ 3` (see `nondegenerate` for what holds in general). -/
theorem perfect_pairing_d2 (a₁ b₁ a₂ b₂ : Int) :
    ∃ v : Vec, v.length = 2 ∧
      pair v [(1, 0), (0, 0)] = a₁ ∧ pair v [(0, 1), (0, 0)] = b₁ ∧
      pair v [(0, 0), (1, 0)] = a₂ ∧ pair v [(0, 0), (0, 1)] = b₂ ∧
      ∀ v' : Vec, v'.length = 2 →
        pair v' [(1, 0), (0, 0)] = a₁ → pair v' [(0, 1), (0, 0)] = b₁ →
        pair v' [(0, 0), (1, 0)] = a₂ → pair v' [(0, 0), (0, 1)] = b₂ → v' = v := by
  refine ⟨[(b₁, a₁), (b₂, a₂)], rfl, by simp [pair], by simp [pair], by simp [pair],
    by simp [pair], ?_⟩
  intro v' hl h1 h2 h3 h4
  match v', hl with
  | [(n, w), (n', w')], _ =>
    simp [pair] at h1 h2 h3 h4
    simp [h1, h2, h3, h4]

/-- Literal: for every list `v` (every `d`), if `⟪v, u⟫ = 0` for all `u` with the same
length as `v`, then `v` is the zero vector of that length.
Reading: the pairing on `ℤ^{2d}` is non-degenerate for every `d`.
Not proved: unimodularity for general `d`; non-degeneracy over `ℤ` is strictly weaker
(e.g. the form `2 n w` is also non-degenerate but not unimodular). -/
theorem nondegenerate :
    ∀ v : Vec, (∀ u : Vec, u.length = v.length → pair v u = 0) → v = zero v.length
  | [], _ => rfl
  | (n, w) :: v, h => by
      have hw : w = 0 := by
        have h1 := h ((1, 0) :: zero v.length) (by simp [zero_length])
        simp only [pair, pair_zero_right] at h1
        omega
      have hn : n = 0 := by
        have h1 := h ((0, 1) :: zero v.length) (by simp [zero_length])
        simp only [pair, pair_zero_right] at h1
        omega
      have ih := nondegenerate v (fun u hu => by
        have h1 := h ((0, 0) :: u) (by simp [hu])
        simp only [pair] at h1
        omega)
      subst hw hn
      show (0, 0) :: v = (0, 0) :: zero v.length
      rw [← ih]

/-! ## 5. Signature evidence without real numbers -/

/-- Literal: `4 n w = (n + w)^2 - (n - w)^2` for all integers (squares written as products).
Reading: in the coordinates `p = n + w`, `q = n - w` one slot of the form is a difference
of two squares, one plus sign and one minus sign. -/
theorem four_mul_eq_sq_sub_sq (n w : Int) :
    4 * n * w = (n + w) * (n + w) - (n - w) * (n - w) := by
  grind

/-- Literal: `2 ⟪v, v⟫ = Σ_i (n_i + w_i)^2 - Σ_i (n_i - w_i)^2` for every list `v`.
Reading: twice the norm is a sum of `d` squares minus a sum of `d` squares, the integer
shadow of signature `(d, d)`.
Not proved: the signature of a real quadratic form (no real numbers are used), nor that
`d` is the minimal number of squares of each sign. -/
theorem two_norm_eq_plus_sub_minus : ∀ v : Vec, 2 * pair v v = plusSq v - minusSq v
  | [] => rfl
  | (n, w) :: v => by
      have ih := two_norm_eq_plus_sub_minus v
      simp only [pair, plusSq, minusSq]
      grind

/-- Literal: `0 ≤ x * x` for every integer `x`. -/
theorem int_mul_self_nonneg (x : Int) : 0 ≤ x * x := by
  rcases Int.le_total 0 x with h | h
  · exact Int.mul_nonneg h h
  · have h' : 0 ≤ -x := by omega
    have h2 := Int.mul_nonneg h' h'
    have e : -x * -x = x * x := by grind
    omega

/-- Literal: `Σ_i (n_i + w_i)^2 ≥ 0`. -/
theorem plusSq_nonneg : ∀ v : Vec, 0 ≤ plusSq v
  | [] => Int.le_refl 0
  | (n, w) :: v => by
      have ih := plusSq_nonneg v
      have h := int_mul_self_nonneg (n + w)
      simp only [plusSq]
      omega

/-- Literal: `Σ_i (n_i - w_i)^2 ≥ 0`. -/
theorem minusSq_nonneg : ∀ v : Vec, 0 ≤ minusSq v
  | [] => Int.le_refl 0
  | (n, w) :: v => by
      have ih := minusSq_nonneg v
      have h := int_mul_self_nonneg (n - w)
      simp only [minusSq]
      omega

/-- Literal: `(n + w) - (n - w) = 2 w` for all integers.
Reading: `p = n + w` and `q = n - w` always have the same parity, so `(n, w) ↦ (p, q)` maps
`ℤ^2` onto an index-2 sublattice; it diagonalises the form but is not a change of
`ℤ`-basis. This is why item 5 is evidence for the signature and not a diagonalisation of
the lattice over `ℤ`. -/
theorem light_cone_parity (n w : Int) : (n + w) - (n - w) = 2 * w := by
  omega

/-! ## 6. Negative control: the Euclidean form is not even -/

/-- Literal: for every `d`, the vector `(1,0), (0,0), …, (0,0)` with `d + 1` slots has
length `d + 1` and Euclidean norm `Σ (n_i^2 + w_i^2) = 1`. -/
theorem euclid_odd_vector (d : Nat) :
    ((1, 0) :: zero d).length = d + 1 ∧ euclid ((1, 0) :: zero d) = 1 := by
  have hz : ∀ k : Nat, euclid (zero k) = 0 := by
    intro k
    induction k with
    | zero => rfl
    | succ k ih => simp [zero, euclid, ih]
  refine ⟨by simp [zero_length], ?_⟩
  simp [euclid, hz]

/-- NEGATIVE CONTROL. Literal: it is false that `2` divides the Euclidean norm of every
vector; already `(n, w) = (1, 0)` has norm `1`.
Reading: `ℤ^2` with `n^2 + w^2` is an odd lattice; evenness in `even_norm` is a property of
the off-diagonal pairing, not of integer vectors as such. -/
theorem euclid_not_even : ¬ ∀ v : Vec, (2 : Int) ∣ euclid v := by
  intro h
  obtain ⟨k, hk⟩ := h [(1, 0)]
  simp only [euclid] at hk
  omega

end DoubleFieldTheory.NarainLattice

#print axioms DoubleFieldTheory.NarainLattice.pair_comm
#print axioms DoubleFieldTheory.NarainLattice.pair_add_left
#print axioms DoubleFieldTheory.NarainLattice.pair_add_left_fails_for_unequal_lengths
#print axioms DoubleFieldTheory.NarainLattice.even_norm
#print axioms DoubleFieldTheory.NarainLattice.pair_swapAll
#print axioms DoubleFieldTheory.NarainLattice.pair_swapAt
#print axioms DoubleFieldTheory.NarainLattice.swapAt_swapAt
#print axioms DoubleFieldTheory.NarainLattice.levelN_swapAt
#print axioms DoubleFieldTheory.NarainLattice.det4_swap_rows_01
#print axioms DoubleFieldTheory.NarainLattice.gram1_det
#print axioms DoubleFieldTheory.NarainLattice.gram2_det
#print axioms DoubleFieldTheory.NarainLattice.perfect_pairing_d1
#print axioms DoubleFieldTheory.NarainLattice.perfect_pairing_d2
#print axioms DoubleFieldTheory.NarainLattice.nondegenerate
#print axioms DoubleFieldTheory.NarainLattice.two_norm_eq_plus_sub_minus
#print axioms DoubleFieldTheory.NarainLattice.euclid_not_even
