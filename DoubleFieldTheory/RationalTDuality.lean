/-!
# D = 1 T-duality algebra over the rationals

Core Lean 4 only (no Mathlib, no imports). This module redoes over core `Rat`
the `2 x 2` algebra that `DoubleFieldTheory/GeneralizedGeometry.lean`,
`TDualityBuscher.lean` and `ODDIntegerClassification.lean` carry out over `Int`.
Over `Int` the coset condition `g * g' = 1` forces `g = 1` or `g = -1`; over
`Rat` every `g ≠ 0` is allowed, so the statements below are not confined to
the self-dual point. The definitions here are local (`QMat`), because the
existing `Mat2` has integer entries.

Standard references (names only): Buscher, Phys. Lett. B 194 (1987) 59;
Narain, Phys. Lett. B 169 (1986) 41; Hull-Zwiebach, arXiv:0904.4664;
Hohm-Hull-Zwiebach, arXiv:1006.4823.

## Theorems and their literal content

* `isODDQ_iff_scalar` : `M^T eta M = eta` iff `a*c = 0`, `b*d = 0`, `a*d + b*c = 1`.
* `isODDQ_classification` : `M^T eta M = eta` iff there is `t ≠ 0` with
  `M = diag(t, t⁻¹)` or `M = antidiag(t, t⁻¹)`.
* `isODDQ_mul` : the solution set of `M^T eta M = eta` is closed under product.
* `isODDQ_det` : a solution has `a*d - b*c = 1` or `a*d - b*c = -1`.
* `genMetric_eta_genMetric` : for `g ≠ 0`, `H(g) eta H(g) = eta`, `H(g) = diag(g, g⁻¹)`.
* `diag_coset_iff` : `diag(g, g') eta diag(g, g') = eta` iff `g * g' = 1`.
* `diag_coset_iff_genMetric` : the same condition holds iff `g ≠ 0` and `g' = g⁻¹`.
* `tDuality_genMetric` : for every `g` (so for `g ≠ 0`), `sigma1^T H(g) sigma1 = H(g⁻¹)`.
* `tDuality_diag` : `sigma1^T diag(g, g') sigma1 = diag(g', g)` for all `g, g'`.
* `tDual_involutive` : `(g⁻¹)⁻¹ = g` for every rational `g`.
* `tDuality_genMetric_involutive` : for every `g`, conjugating `H(g)` twice by
  `sigma1` returns `H(g)`.
* `tDual_fixed_iff` : for `g ≠ 0`, `g = g⁻¹` iff `g = 1` or `g = -1`.
* `tDual_fixed_pos_unique` : for `g > 0`, `g = g⁻¹` iff `g = 1`.
* `genMetric_fixed_iff` : for `g ≠ 0`, `sigma1^T H(g) sigma1 = H(g)` iff `g = 1 ∨ g = -1`.
* `massSq_duality` : for all `n, w, g` (so for `g ≠ 0`),
  `n*n*g⁻¹ + w*w*g = w*w*(g⁻¹)⁻¹ + n*n*g⁻¹`, i.e. `M2 n w g = M2 w n g⁻¹`.
* `massSq_eq_quadratic_form` : `M2 n w g` equals the quadratic form of `H(g⁻¹)`
  on the vector `(n, w)`.
* `radius_bound` : for `R > 0` and any `a` (so for `a > 0`), `(R + a/R)^2 ≥ 4*a`.
* `radius_bound_eq_iff` : for `R > 0` and any `a`, `(R + a/R)^2 = 4*a` iff `R*R = a`.

Where a hypothesis `g ≠ 0` or `a > 0` turned out not to be used by the proof, it
is omitted (core `Rat` has `0⁻¹ = 0`); the statement is then strictly stronger
than the one with the hypothesis.
* Negative controls:
  `two_not_fixed` : `g = 2` is positive, different from `1`, and `2 ≠ 2⁻¹`;
  `pos_not_fixed_of_ne_one` : every `g > 0` with `g ≠ 1` has `g ≠ g⁻¹`;
  `scalar_diag_coset_iff` : `diag(g, g)` satisfies the coset condition iff `g*g = 1`;
  `scalar_diag_two_not_coset` : `diag(2, 2)` does not satisfy it;
  `massSq_not_swap_invariant` : `M2 1 0 2 ≠ M2 0 1 2` (swapping `n, w`
  without inverting `g` is not a symmetry);
  `shear_not_ODDQ` : the unipotent matrix `[[1, b], [0, 1]]` solves the group
  condition iff `b = 0`.

## What is NOT proved

Nothing here concerns a sigma model, a path integral, a worldsheet CFT, the
dilaton shift, or `D > 1`. `g` is a rational number standing for `R^2/alpha'`;
no square root, no real number and no radius `R` with `R^2 = g` is constructed
(item `radius_bound` takes `R` rational). The statements are identities and
equivalences of rational `2 x 2` matrix algebra.
-/

namespace DoubleFieldTheory.RationalTDuality

/-! ## 1. Rational `2 x 2` matrices -/

/-- A `2 x 2` matrix `[[a, b], [c, d]]` with entries in core `Rat`. -/
structure QMat where
  a : Rat
  b : Rat
  c : Rat
  d : Rat

/-- Two matrices are equal iff their four entries agree. -/
theorem QMat.ext_iff' (M N : QMat) :
    M = N ↔ M.a = N.a ∧ M.b = N.b ∧ M.c = N.c ∧ M.d = N.d := by
  cases M; cases N
  constructor
  · intro h; cases h; exact ⟨rfl, rfl, rfl, rfl⟩
  · rintro ⟨h1, h2, h3, h4⟩
    cases h1; cases h2; cases h3; cases h4; rfl

/-- Matrix product. -/
def mul (M N : QMat) : QMat :=
  { a := M.a * N.a + M.b * N.c, b := M.a * N.b + M.b * N.d,
    c := M.c * N.a + M.d * N.c, d := M.c * N.b + M.d * N.d }

/-- Transpose. -/
def transpose (M : QMat) : QMat := { a := M.a, b := M.c, c := M.b, d := M.d }

/-- The split-signature metric `eta = [[0, 1], [1, 0]]` of `O(1,1)`. -/
def eta : QMat := { a := 0, b := 1, c := 1, d := 0 }

/-- The exchange matrix `sigma1 = [[0, 1], [1, 0]]` (same entries as `eta`),
used as the group element implementing the T-duality inversion. -/
def sigma1 : QMat := { a := 0, b := 1, c := 1, d := 0 }

/-- Diagonal matrix `diag(x, y)`. -/
def diag (x y : Rat) : QMat := { a := x, b := 0, c := 0, d := y }

/-- Anti-diagonal matrix `[[0, x], [y, 0]]`. -/
def antidiag (x y : Rat) : QMat := { a := 0, b := x, c := y, d := 0 }

/-- Group condition of `O(1,1;Q)`: `M^T eta M = eta`. -/
def IsODDQ (M : QMat) : Prop := mul (transpose M) (mul eta M) = eta

/-- Congruence action `S^T H S`. -/
def congr (S H : QMat) : QMat := mul (transpose S) (mul H S)

/-- Generalized metric at `D = 1` with vanishing B-field: `H(g) = diag(g, g⁻¹)`. -/
def genMetric (g : Rat) : QMat := diag g g⁻¹

/-- Coset condition on a symmetric matrix: `H eta H = eta`. -/
def IsCoset (H : QMat) : Prop := mul H (mul eta H) = eta

/-! ## 2. Classification of `O(1,1;Q)` -/

/-- **Literal statement.** `M^T eta M = eta` holds iff the entries satisfy
`a*c = 0`, `b*d = 0` and `a*d + b*c = 1`.

**Reading.** The matrix equation has three independent scalar components.

**Not proved.** Nothing beyond this entrywise reformulation. -/
theorem isODDQ_iff_scalar (M : QMat) :
    IsODDQ M ↔ M.a * M.c = 0 ∧ M.b * M.d = 0 ∧ M.a * M.d + M.b * M.c = 1 := by
  cases M with
  | mk a b c d =>
    simp only [IsODDQ, mul, transpose, eta, QMat.ext_iff']
    constructor
    · rintro ⟨h1, h2, _, h4⟩
      refine ⟨?_, ?_, ?_⟩ <;> grind
    · rintro ⟨h1, h2, h3⟩
      refine ⟨?_, ?_, ?_, ?_⟩ <;> grind

/-- **Literal statement.** A rational `2 x 2` matrix satisfies `M^T eta M = eta`
iff there is a rational `t ≠ 0` with `M = diag(t, t⁻¹)` or `M = antidiag(t, t⁻¹)`.

**Reading.** `O(1,1;Q)` consists of the rational boosts `diag(t, 1/t)` and their
products with the exchange `sigma1`; over `Int` only `t = 1, -1` survive, which
is the four-element group of `ODDIntegerClassification.isODD_classification`.

**Not proved.** No statement about `O(D,D)` for `D > 1`, nor about real or
integral points beyond what the existential over `Rat` says. -/
theorem isODDQ_classification (M : QMat) :
    IsODDQ M ↔ ∃ t : Rat, t ≠ 0 ∧ (M = diag t t⁻¹ ∨ M = antidiag t t⁻¹) := by
  rw [isODDQ_iff_scalar]
  cases M with
  | mk a b c d =>
    simp only [diag, antidiag, QMat.ext_iff']
    constructor
    · rintro ⟨h1, h2, h3⟩
      rcases Rat.mul_eq_zero.mp h1 with ha | hc
      · -- a = 0, hence b * c = 1 and d = 0
        subst ha
        have hbc : b * c = 1 := by grind
        have hb : b ≠ 0 := by intro hb; subst hb; grind
        have hd : d = 0 := by
          rcases Rat.mul_eq_zero.mp h2 with h | h
          · exact absurd h hb
          · exact h
        refine ⟨b, hb, Or.inr ⟨rfl, rfl, ?_, hd⟩⟩
        grind
      · -- c = 0, hence a * d = 1 and b = 0
        subst hc
        have had : a * d = 1 := by grind
        have ha : a ≠ 0 := by intro ha; subst ha; grind
        have hd : d ≠ 0 := by intro hd; subst hd; grind
        have hb : b = 0 := by
          rcases Rat.mul_eq_zero.mp h2 with h | h
          · exact h
          · exact absurd h hd
        refine ⟨a, ha, Or.inl ⟨rfl, hb, rfl, ?_⟩⟩
        grind
    · rintro ⟨t, ht, h | h⟩
      · obtain ⟨rfl, rfl, rfl, rfl⟩ := h
        refine ⟨?_, ?_, ?_⟩ <;> grind
      · obtain ⟨rfl, rfl, rfl, rfl⟩ := h
        refine ⟨?_, ?_, ?_⟩ <;> grind

/-- **Literal statement.** If `M` and `N` both satisfy `X^T eta X = eta`, so does
the product `mul M N`.

**Reading.** The solution set is closed under composition (group closure).

**Not proved.** Inverses and associativity are not stated here. -/
theorem isODDQ_mul {M N : QMat} (hM : IsODDQ M) (hN : IsODDQ N) : IsODDQ (mul M N) := by
  rw [isODDQ_iff_scalar] at hM hN ⊢
  cases M; cases N
  simp only [mul] at hM hN ⊢
  obtain ⟨h1, h2, h3⟩ := hM
  obtain ⟨k1, k2, k3⟩ := hN
  refine ⟨?_, ?_, ?_⟩ <;> grind

/-- **Literal statement.** If `M^T eta M = eta` then `a*d - b*c = 1` or
`a*d - b*c = -1`.

**Reading.** Elements of `O(1,1;Q)` have determinant `±1`; the boosts have `+1`,
the exchange-type elements `-1`.

**Not proved.** The converse is false and is not claimed. -/
theorem isODDQ_det {M : QMat} (hM : IsODDQ M) :
    M.a * M.d - M.b * M.c = 1 ∨ M.a * M.d - M.b * M.c = -1 := by
  rw [isODDQ_iff_scalar] at hM
  obtain ⟨h1, h2, h3⟩ := hM
  rcases Rat.mul_eq_zero.mp h1 with ha | hc
  · right; rw [ha] at h3 ⊢; grind
  · left; rw [hc] at h3 ⊢; grind

/-- **Literal statement.** `sigma1^T eta sigma1 = eta`.

**Reading.** The T-duality exchange is an element of `O(1,1;Q)`.

**Not proved.** That it is a symmetry of any physical theory. -/
theorem sigma1_isODDQ : IsODDQ sigma1 := by
  rw [isODDQ_iff_scalar]; simp only [sigma1]; refine ⟨?_, ?_, ?_⟩ <;> grind

/-! ## 3. Generalized metric and the coset condition -/

/-- **Literal statement.** For rationals `g, g'`,
`diag(g, g') eta diag(g, g') = eta` iff `g * g' = 1`.

**Reading.** A diagonal generalized metric lies in the `O(1,1)` coset exactly when
its two entries are mutually inverse; unlike over `Int`, this has a solution for
every `g ≠ 0`.

**Not proved.** Positivity/symmetry requirements of a physical generalized
metric are not part of `IsCoset`. -/
theorem diag_coset_iff (g g' : Rat) : IsCoset (diag g g') ↔ g * g' = 1 := by
  simp only [IsCoset, mul, diag, eta, QMat.ext_iff']
  constructor
  · rintro ⟨_, h2, _, _⟩; grind
  · intro h; refine ⟨?_, ?_, ?_, ?_⟩ <;> grind

/-- **Literal statement.** For every rational `g ≠ 0`, `H(g) eta H(g) = eta`
where `H(g) = diag(g, g⁻¹)`.

**Reading.** The radius modulus `g = R^2/alpha'` may be any nonzero rational and
the generalized metric still satisfies the coset condition.

**Not proved.** Irrational `g`; any dynamics. -/
theorem genMetric_eta_genMetric (g : Rat) (hg : g ≠ 0) : IsCoset (genMetric g) := by
  rw [genMetric, diag_coset_iff]; exact Rat.mul_inv_cancel g hg

/-- **Literal statement.** `diag(g, g')` satisfies the coset condition iff
`g ≠ 0` and `g' = g⁻¹`.

**Reading.** The diagonal coset points are exactly the matrices `H(g)`, `g ≠ 0`.

**Not proved.** Non-diagonal coset points are not classified here. -/
theorem diag_coset_iff_genMetric (g g' : Rat) :
    IsCoset (diag g g') ↔ g ≠ 0 ∧ g' = g⁻¹ := by
  rw [diag_coset_iff]
  constructor
  · intro h
    have hg : g ≠ 0 := by intro hg; subst hg; grind
    exact ⟨hg, by grind⟩
  · rintro ⟨hg, rfl⟩; exact Rat.mul_inv_cancel g hg

/-! ## 4. T-duality on backgrounds -/

/-- **Literal statement.** For all rationals `g, g'`,
`sigma1^T diag(g, g') sigma1 = diag(g', g)`.

**Reading.** Conjugation by the exchange swaps the two diagonal entries.

**Not proved.** Nothing about off-diagonal (B-field) components. -/
theorem tDuality_diag (g g' : Rat) : congr sigma1 (diag g g') = diag g' g := by
  simp only [congr, mul, transpose, sigma1, diag, QMat.ext_iff']
  refine ⟨?_, ?_, ?_, ?_⟩ <;> grind

/-- **Literal statement.** For every rational `g` (in particular every `g ≠ 0`),
`sigma1^T H(g) sigma1 = H(g⁻¹)`.

**Reading.** The `O(1,1)` exchange maps the background with modulus `g` to the
one with modulus `1/g` (Buscher rule `R -> alpha'/R` written for `g = R^2/alpha'`).

**Not proved.** The dilaton shift and the sigma-model derivation of the rule.
The hypothesis `g ≠ 0` is not needed for the identity itself (core `Rat` sets
`0⁻¹ = 0`, so it also holds at the degenerate value `g = 0`, where `H(0)` is not
a coset point); it is therefore omitted, which makes the statement stronger. -/
theorem tDuality_genMetric (g : Rat) :
    congr sigma1 (genMetric g) = genMetric g⁻¹ := by
  rw [genMetric, tDuality_diag, genMetric]
  have : (g⁻¹)⁻¹ = g := by grind
  rw [this]

/-- **Literal statement.** `(g⁻¹)⁻¹ = g` for every rational `g`.

**Reading.** The map `g -> 1/g` on moduli is an involution.

**Not proved.** Nothing more. -/
theorem tDual_involutive (g : Rat) : (g⁻¹)⁻¹ = g := by grind

/-- **Literal statement.** For every rational `g` (in particular every `g ≠ 0`),
applying the congruence by `sigma1` twice to `H(g)` returns `H(g)`.

**Reading.** T-duality is an involution on the diagonal backgrounds.

**Not proved.** Involutivity on a larger space of backgrounds. -/
theorem tDuality_genMetric_involutive (g : Rat) :
    congr sigma1 (congr sigma1 (genMetric g)) = genMetric g := by
  rw [tDuality_genMetric g, tDuality_genMetric g⁻¹, tDual_involutive]

/-- **Literal statement.** For rational `g ≠ 0`: `g = g⁻¹` iff `g = 1` or `g = -1`.

**Reading.** The only moduli fixed by `g -> 1/g` are `±1`.

**Not proved.** Enhanced gauge symmetry at the fixed point. -/
theorem tDual_fixed_iff (g : Rat) (hg : g ≠ 0) : g = g⁻¹ ↔ g = 1 ∨ g = -1 := by
  constructor
  · intro h
    have h1 : g * g = 1 := by grind
    grind
  · rintro (rfl | rfl) <;> grind

/-- **Literal statement.** For rational `g > 0`: `g = g⁻¹` iff `g = 1`.

**Reading.** `g = 1` (the self-dual radius `R^2 = alpha'`) is the unique positive
fixed point of T-duality.

**Not proved.** Any statement about the spectrum or symmetry at that point. -/
theorem tDual_fixed_pos_unique (g : Rat) (hg : 0 < g) : g = g⁻¹ ↔ g = 1 := by
  have hg0 : g ≠ 0 := by grind
  rw [tDual_fixed_iff g hg0]
  constructor
  · rintro (h | h)
    · exact h
    · grind
  · intro h; exact Or.inl h

/-- **Literal statement.** For `g ≠ 0`: `sigma1^T H(g) sigma1 = H(g)` iff
`g = 1` or `g = -1`.

**Reading.** The matrix-level fixed points of T-duality among the `H(g)` are
exactly `g = ±1`.

**Not proved.** As above. -/
theorem genMetric_fixed_iff (g : Rat) (hg : g ≠ 0) :
    congr sigma1 (genMetric g) = genMetric g ↔ g = 1 ∨ g = -1 := by
  rw [← tDual_fixed_iff g hg, genMetric, tDuality_diag]
  simp only [diag, QMat.ext_iff']
  constructor
  · intro h; grind
  · intro h; grind

/-! ## 5. Momentum / winding spectrum -/

/-- Momentum/winding contribution to the mass squared (in units of `1/alpha'`):
`M2 n w g = n*n*g⁻¹ + w*w*g`, with `g = R^2/alpha'`. -/
def massSq (n w g : Rat) : Rat := n * n * g⁻¹ + w * w * g

/-- **Literal statement.** For all rationals `n, w, g` (in particular `g ≠ 0`),
`n*n*g⁻¹ + w*w*g = w*w*(g⁻¹)⁻¹ + n*n*g⁻¹`, i.e. `massSq n w g = massSq w n g⁻¹`.
The hypothesis `g ≠ 0` is not needed (core `Rat` has `0⁻¹ = 0`) and is omitted.

**Reading.** Exchanging momentum and winding numbers together with `g -> 1/g`
leaves the zero-mode mass formula unchanged.

**Not proved.** Oscillator contributions, level matching, and equality of the
full spectra or partition functions. `n, w` are arbitrary rationals here; no
integrality is used. -/
theorem massSq_duality (n w g : Rat) :
    massSq n w g = massSq w n g⁻¹ := by
  simp only [massSq]
  have : (g⁻¹)⁻¹ = g := by grind
  rw [this]; grind

/-- **Literal statement.** `massSq n w g = n*(g⁻¹*n) + w*(g*w)`, the value of the
quadratic form of `diag(g⁻¹, g) = H(g⁻¹)` on the vector `(n, w)`.

**Reading.** The zero-mode mass is the generalized-metric norm of the charge
vector; together with `tDuality_genMetric` this is the matrix form of
`massSq_duality`.

**Not proved.** As for `massSq_duality`. -/
theorem massSq_eq_quadratic_form (n w g : Rat) :
    massSq n w g
      = n * ((genMetric g⁻¹).a * n + (genMetric g⁻¹).b * w)
        + w * ((genMetric g⁻¹).c * n + (genMetric g⁻¹).d * w) := by
  simp only [massSq, genMetric, diag]
  have : (g⁻¹)⁻¹ = g := by grind
  rw [this]; grind

/-! ## 6. Radius bound without square roots -/

/-- Squares of rationals are nonnegative (helper; core has no such lemma name
that is stable across versions). -/
theorem mul_self_nonneg' (x : Rat) : 0 ≤ x * x := by
  rcases Rat.le_total (a := 0) (b := x) with h | h
  · exact Rat.mul_nonneg h h
  · have h' : 0 ≤ -x := by grind
    have := Rat.mul_nonneg h' h'
    grind

/-- **Literal statement.** For rationals `R > 0` and any rational `a` (in
particular `a > 0`; the sign of `a` is not used), `(R + a/R)^2 ≥ 4*a`.

**Reading.** With `a = alpha'`, the T-duality-invariant combination `R + alpha'/R`
is bounded below by `2*sqrt(alpha')`, stated here in squared form so that no
square root is needed.

**Not proved.** That any physical length is bounded below; this is the AM-GM
inequality for the two numbers `R` and `a/R`. -/
theorem radius_bound (R a : Rat) (hR : 0 < R) :
    (R + a / R) ^ 2 ≥ 4 * a := by
  have key : (R + a / R) ^ 2 - 4 * a = (R - a / R) * (R - a / R) := by grind
  have := mul_self_nonneg' (R - a / R)
  grind

/-- **Literal statement.** For rationals `R > 0` and any rational `a` (in
particular `a > 0`; the sign of `a` is not used), `(R + a/R)^2 = 4*a` iff `R*R = a`.

**Reading.** The bound of `radius_bound` is saturated exactly at the self-dual
radius `R^2 = alpha'`.

**Not proved.** Existence of such a rational `R` for given `a` (it exists only
when `a` is a rational square). -/
theorem radius_bound_eq_iff (R a : Rat) (hR : 0 < R) :
    (R + a / R) ^ 2 = 4 * a ↔ R * R = a := by
  have key : (R + a / R) ^ 2 - 4 * a = (R - a / R) * (R - a / R) := by grind
  have hRa : R * (a / R) = a := by grind
  constructor
  · intro h
    have h0 : (R - a / R) * (R - a / R) = 0 := by grind
    have h1 : R - a / R = 0 := by
      rcases Rat.mul_eq_zero.mp h0 with h | h <;> exact h
    have h2 : R = a / R := by grind
    rw [← h2] at hRa
    exact hRa
  · intro h
    have h2 : a / R = R := by grind
    rw [h2]; grind

/-! ## 7. Negative controls -/

/-- **Literal statement.** The rational `2` is positive, is not `1`, and
`2 ≠ 2⁻¹`.

**Reading.** A generic positive modulus is moved by T-duality; the fixed-point
statement is not vacuous.

**Not proved.** Nothing more. -/
theorem two_not_fixed : (0 : Rat) < 2 ∧ (2 : Rat) ≠ 1 ∧ (2 : Rat) ≠ (2 : Rat)⁻¹ := by
  refine ⟨by decide, by decide, ?_⟩
  intro h
  have := (tDual_fixed_pos_unique 2 (by decide)).mp h
  exact absurd this (by decide)

/-- **Literal statement.** Every rational `g > 0` with `g ≠ 1` satisfies `g ≠ g⁻¹`.

**Reading.** No positive modulus other than `1` is self-dual.

**Not proved.** Nothing more. -/
theorem pos_not_fixed_of_ne_one (g : Rat) (hg : 0 < g) (h1 : g ≠ 1) : g ≠ g⁻¹ :=
  fun h => h1 ((tDual_fixed_pos_unique g hg).mp h)

/-- **Literal statement.** `diag(g, g) eta diag(g, g) = eta` iff `g * g = 1`.

**Reading.** The wrong ansatz "both entries equal to `g`" (instead of `g` and
`1/g`) violates the coset condition unless `g = ±1`.

**Not proved.** Nothing more. -/
theorem scalar_diag_coset_iff (g : Rat) : IsCoset (diag g g) ↔ g * g = 1 :=
  diag_coset_iff g g

/-- **Literal statement.** `diag(2, 2)` does not satisfy `H eta H = eta`.

**Reading.** Concrete instance of the failure of the wrong ansatz. -/
theorem scalar_diag_two_not_coset : ¬ IsCoset (diag 2 2) := by
  rw [scalar_diag_coset_iff]; grind

/-- **Literal statement.** `massSq 1 0 2 ≠ massSq 0 1 2`.

**Reading.** Swapping momentum and winding WITHOUT inverting `g` is not a
symmetry of the mass formula. -/
theorem massSq_not_swap_invariant : massSq 1 0 2 ≠ massSq 0 1 2 := by
  simp only [massSq]; grind

/-- **Literal statement.** The matrix `[[1, b], [0, 1]]` satisfies
`M^T eta M = eta` iff `b = 0`.

**Reading.** An upper-triangular unipotent shear is not an `O(1,1)` element; at
`D = 1` there is no room for an antisymmetric B-field. The integer statement
`ODDIntegerClassification.btwist_isODD_iff` says the same of the transposed
(lower-triangular) matrix. -/
theorem shear_not_ODDQ (b : Rat) : IsODDQ { a := 1, b := b, c := 0, d := 1 } ↔ b = 0 := by
  rw [isODDQ_iff_scalar]
  constructor
  · rintro ⟨_, h, _⟩; grind
  · rintro rfl; refine ⟨?_, ?_, ?_⟩ <;> grind

end DoubleFieldTheory.RationalTDuality

#print axioms DoubleFieldTheory.RationalTDuality.isODDQ_classification
#print axioms DoubleFieldTheory.RationalTDuality.isODDQ_mul
#print axioms DoubleFieldTheory.RationalTDuality.isODDQ_det
#print axioms DoubleFieldTheory.RationalTDuality.genMetric_eta_genMetric
#print axioms DoubleFieldTheory.RationalTDuality.diag_coset_iff
#print axioms DoubleFieldTheory.RationalTDuality.diag_coset_iff_genMetric
#print axioms DoubleFieldTheory.RationalTDuality.tDuality_genMetric
#print axioms DoubleFieldTheory.RationalTDuality.tDuality_genMetric_involutive
#print axioms DoubleFieldTheory.RationalTDuality.tDual_fixed_iff
#print axioms DoubleFieldTheory.RationalTDuality.tDual_fixed_pos_unique
#print axioms DoubleFieldTheory.RationalTDuality.genMetric_fixed_iff
#print axioms DoubleFieldTheory.RationalTDuality.massSq_duality
#print axioms DoubleFieldTheory.RationalTDuality.massSq_eq_quadratic_form
#print axioms DoubleFieldTheory.RationalTDuality.radius_bound
#print axioms DoubleFieldTheory.RationalTDuality.radius_bound_eq_iff
#print axioms DoubleFieldTheory.RationalTDuality.two_not_fixed
#print axioms DoubleFieldTheory.RationalTDuality.pos_not_fixed_of_ne_one
#print axioms DoubleFieldTheory.RationalTDuality.scalar_diag_two_not_coset
#print axioms DoubleFieldTheory.RationalTDuality.massSq_not_swap_invariant
#print axioms DoubleFieldTheory.RationalTDuality.shear_not_ODDQ
