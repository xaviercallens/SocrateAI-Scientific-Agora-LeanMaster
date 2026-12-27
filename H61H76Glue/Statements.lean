import Mathlib.RingTheory.PowerSeries.Substitution
import Mathlib.RingTheory.PowerSeries.Inverse
import DualScale.Elenchus.Autoresearch.H61Coefficients
import DualScale.Elenchus.Autoresearch.H76

/-!
# H61H76Glue — statements (PR 2A of the owner's H61 & H76 programme, order of 2026-12-27)

Lean wording written by the producer (Claude) from the owner's order of 2026-12-27; **not yet reviewed or frozen by
the owner**. Each statement is a `Prop`-valued definition, so `tools/statement_lock.py` locks its full text. Proofs
live in `H61H76Glue/Proofs.lean`, controls in `H61H76Glue/Controls.lean`.

Upstream (imported through the lake dependency `dualscale`, pinned to the release v4.2 of
`SocrateAI-Scientific-Agora-RamanujanNeuroSymbolic`, merge commit `f07b163d29e8ccc1df0b13db6831464a139a55a2`, package
directory `dualscale/lean`): `DualScale.Elenchus.Autoresearch.H61Full`, `.H61Coefficients`, `.H76`. The statements
that this module uses from upstream are restated below (the `Imported…` definitions) with the full text, so the lock
covers them; their proofs in `Proofs.lean` are the upstream theorems themselves.

Three parts.

* **H61, the dressed involution ("condenser").** `h(u) = -u / D(u)`; when `D` satisfies the law
  `D(u) · D(h(u)) = 1`, the dressed variable `ũ(u) = c · u · (1 + 1/D(u))` is odd under `h`, and its Cayley transform
  `Λ = (1 + ũ)/(1 - ũ)` satisfies `Λ(h(u)) · Λ(u) = 1`. The owner's `ũ = (u/2)(1 + 1/D(u))` is `c = 1/2`; the
  statements hold for every scalar `c`, in every commutative ring.
* **H61, the Möbius gauge.** Conjugating `h` by `φ(z) = z/(1 + (y₁/2) z)` gives `-z/A(z)` with `A` again satisfying
  the law and `a₁ = a₂ = a₄ = 0`, `a₆ = a₃²`, `a₈ = 3 a₃ a₅` (with `2` a unit of `S⟦x⟧`).
* **H76, the quartic obstruction on `A₂^k`.** `I₄ = Σ_{i<k} (a_i² + a_i b_i + b_i²)²` (for `A₂` with roots of norm 2,
  `a² + ab + b²` is half the norm of the vector `(a, b)`). For `k ≤ 7`, `I₄` is never `≡ 8 (mod 16)`; for `k = 8`,
  `I₄ ≠ 137`.

Tier As (kernel-checked, no nanoda replay) for the statements as written; nothing here is about lattices beyond the
arithmetic of the quadratic form, and nothing about physics.
-/

open PowerSeries

namespace H61H76Glue

/-! ## H61: definitions -/

/-- `h(u) = -u / D(u)`, the series of H61 that the law turns into an involution (same series as upstream). -/
noncomputable def hMap {R : Type*} [CommRing R] (D : (PowerSeries R)ˣ) : PowerSeries R :=
  -X * ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R)

/-- The law of H61, `D(u) · D(h(u)) = 1` (upstream's law, with any commutative ring `R` in place of `S⟦x⟧`). -/
def Law {R : Type*} [CommRing R] (D : (PowerSeries R)ˣ) : Prop :=
  (D : PowerSeries R) * (D : PowerSeries R).subst (hMap D) = 1

/-- The dressed variable `ũ(u) = c · u · (1 + 1/D(u))`. With `c = 1/2`: `ũ(u) = (u/2)(1 + 1/D(u))`. -/
noncomputable def dressed {R : Type*} [CommRing R] (c : R) (D : (PowerSeries R)ˣ) : PowerSeries R :=
  C c * X * (1 + ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R))

/-- The Cayley transform `Λ = (1 + ũ)/(1 - ũ)`. The constant term of `1 - ũ` is `1`, so Mathlib's `invOfUnit … 1`
inverts it (`CondenserDenominatorUnit`). -/
noncomputable def cayley {R : Type*} [CommRing R] (c : R) (D : (PowerSeries R)ˣ) : PowerSeries R :=
  (1 + dressed c D) * invOfUnit (1 - dressed c D) 1

/-! ## H61: statements -/

/-- **C1, anti-invariance.** If `D` satisfies the law, then `ũ(h(u)) = -ũ(u)`, for every scalar `c`. -/
def CondenserAntiInvariant : Prop :=
  ∀ (R : Type) [CommRing R] (c : R) (D : (PowerSeries R)ˣ), Law D →
    (dressed c D).subst (hMap D) = -dressed c D

/-- **C2, the denominator is invertible.** `1 - ũ` has constant term `1`, and `invOfUnit … 1` is its inverse. -/
def CondenserDenominatorUnit : Prop :=
  ∀ (R : Type) [CommRing R] (c : R) (D : (PowerSeries R)ˣ),
    constantCoeff (1 - dressed c D) = 1 ∧ (1 - dressed c D) * invOfUnit (1 - dressed c D) 1 = 1

/-- **C3, Cayley transform.** If `D` satisfies the law, then `Λ(h(u)) · Λ(u) = 1`, for every scalar `c`. -/
def CondenserCayley : Prop :=
  ∀ (R : Type) [CommRing R] (c : R) (D : (PowerSeries R)ˣ), Law D →
    (cayley c D).subst (hMap D) * cayley c D = 1

/-- **C4, converse.** For a unit `c`, `ũ` is odd under `h` exactly when `D` satisfies the law. -/
def CondenserIff : Prop :=
  ∀ (R : Type) [CommRing R] (c : R) (D : (PowerSeries R)ˣ), IsUnit c →
    ((dressed c D).subst (hMap D) = -dressed c D ↔ Law D)

/-- **C5, normalisation.** With `2c = 1` and `D(0) = 1`, `ũ(u) = u + O(u²)`. -/
def DressedNormalised : Prop :=
  ∀ (R : Type) [CommRing R] (c : R) (D : (PowerSeries R)ˣ), 2 * c = 1 →
    constantCoeff (D : PowerSeries R) = 1 →
    coeff 0 (dressed c D) = 0 ∧ coeff 1 (dressed c D) = 1

/-- **C6, the owner's wording.** Over a field of characteristic `≠ 2`, with `ũ = (u/2)(1 + 1/D(u))` and `D(0) = 1`:
`ũ = u + O(u²)`, `ũ(h(u)) = -ũ(u)` and `Λ(h(u)) · Λ(u) = 1`. -/
def CondenserField : Prop :=
  ∀ (K : Type) [Field K], (2 : K) ≠ 0 → ∀ D : (PowerSeries K)ˣ,
    constantCoeff (D : PowerSeries K) = 1 → Law D →
    coeff 1 (dressed (2⁻¹ : K) D) = 1 ∧
    (dressed (2⁻¹ : K) D).subst (hMap D) = -dressed (2⁻¹ : K) D ∧
    (cayley (2⁻¹ : K) D).subst (hMap D) * cayley (2⁻¹ : K) D = 1

/-- **C7, on the series of H61.** For every commutative ring `S`, the zero `D(u) = 1 + O(u)` in `S⟦x⟧⟦u⟧` of the
bilateral double series of H61 (`p_k = 1/(x;x)_k`, upstream `Gsum qpochInv`) satisfies the law, and its dressed
variable is odd under `h` with `Λ(h(u)) · Λ(u) = 1`, for every `c`. -/
def CondenserH61Series : Prop :=
  ∀ (S : Type) [CommRing S], ∃ D : (PowerSeries (PowerSeries S))ˣ,
    constantCoeff (D : PowerSeries (PowerSeries S)) = 1 ∧
    DualScale.Elenchus.Autoresearch.H61Full.Gsum DualScale.Elenchus.Autoresearch.H61Full.qpochInv D X = 0 ∧
    Law D ∧
    ∀ c : PowerSeries S, (dressed c D).subst (hMap D) = -dressed c D ∧
      (cayley c D).subst (hMap D) * cayley c D = 1

/-- **G1, the tower in the normalised case `d₁ = 0`.** If `D = 1 - Σ a_k u^k` satisfies the law in `S⟦x⟧⟦u⟧`, `2` is
not a zero divisor in `S⟦x⟧`, and `a₁ = 0`, then `a₂ = a₄ = 0`, `a₆ = a₃²` and `a₈ = 3 a₃ a₅` (written with
`d_k = coeff k D = -a_k`). This is the normalised case; `MobiusGauge` (G2) brings every `D` satisfying the law to it. -/
def GaugeNormalisedTower : Prop :=
  ∀ (S : Type) [CommRing S], (∀ r : PowerSeries S, 2 * r = 0 → r = 0) →
  ∀ D : (PowerSeries (PowerSeries S))ˣ, constantCoeff (D : PowerSeries (PowerSeries S)) = 1 → Law D →
    coeff 1 (D : PowerSeries (PowerSeries S)) = 0 →
    coeff 2 (D : PowerSeries (PowerSeries S)) = 0 ∧ coeff 4 (D : PowerSeries (PowerSeries S)) = 0 ∧
    coeff 6 (D : PowerSeries (PowerSeries S)) = -coeff 3 (D : PowerSeries (PowerSeries S)) ^ 2 ∧
    coeff 8 (D : PowerSeries (PowerSeries S)) =
      -(3 * (coeff 3 (D : PowerSeries (PowerSeries S)) * coeff 5 (D : PowerSeries (PowerSeries S))))

/-- `φ(z) = z / (1 + c z)`, the Möbius change of variable of the owner's order (there `c = y₁/2`). -/
noncomputable def mobius {R : Type*} [CommRing R] (c : R) : PowerSeries R :=
  X * invOfUnit (1 + C c * X) 1

/-- `ψ(u) = u / (1 - c u)`, the inverse of `φ` under substitution (`MobiusInverse`). -/
noncomputable def mobiusInv {R : Type*} [CommRing R] (c : R) : PowerSeries R :=
  X * invOfUnit (1 - C c * X) 1

/-- `A(z) = (1 + c z) · D(φ(z)) + c z`. `MobiusGauge` shows that the conjugate `ψ ∘ h ∘ φ` is `-z / A(z)`. -/
noncomputable def gaugeSeries {R : Type*} [CommRing R] (c : R) (D : (PowerSeries R)ˣ) : PowerSeries R :=
  (1 + C c * X) * (D : PowerSeries R).subst (mobius c) + C c * X

/-- **G2a.** `φ` and `ψ` are inverse to each other under substitution, in every commutative ring. -/
def MobiusInverse : Prop :=
  ∀ (R : Type) [CommRing R] (c : R), (mobiusInv c).subst (mobius c) = X ∧ (mobius c).subst (mobiusInv c) = X

/-- **G2, the Möbius gauge.** Let `D = 1 - Σ y_k u^k` satisfy the law in `S⟦x⟧⟦u⟧`, with `2` a unit of `S⟦x⟧`, and
let `c = y₁/2` (that is, `2c + d₁ = 0` with `d₁ = coeff 1 D = -y₁`). Then the conjugate `h̃ = ψ ∘ h ∘ φ` is
`-z / A(z)` for the unit `A = gaugeSeries c D`, `A` satisfies the law, and, writing `A = 1 - Σ a_k z^k`
(`coeff k A = -a_k`): `a₁ = a₂ = a₄ = 0`, `a₆ = a₃²`, `a₈ = 3 a₃ a₅`. The closed form of `a₅` in the `y_k` is not
stated here. -/
def MobiusGauge : Prop :=
  ∀ (S : Type) [CommRing S], IsUnit (2 : PowerSeries S) →
  ∀ (D : (PowerSeries (PowerSeries S))ˣ) (c : PowerSeries S),
    constantCoeff (D : PowerSeries (PowerSeries S)) = 1 → Law D →
    2 * c + coeff 1 (D : PowerSeries (PowerSeries S)) = 0 →
    ∃ A : (PowerSeries (PowerSeries S))ˣ, (A : PowerSeries (PowerSeries S)) = gaugeSeries c D ∧
      (mobiusInv c).subst ((hMap D).subst (mobius c)) = hMap A ∧ Law A ∧
      coeff 1 (A : PowerSeries (PowerSeries S)) = 0 ∧ coeff 2 (A : PowerSeries (PowerSeries S)) = 0 ∧
      coeff 4 (A : PowerSeries (PowerSeries S)) = 0 ∧
      coeff 6 (A : PowerSeries (PowerSeries S)) = -coeff 3 (A : PowerSeries (PowerSeries S)) ^ 2 ∧
      coeff 8 (A : PowerSeries (PowerSeries S)) =
        -(3 * (coeff 3 (A : PowerSeries (PowerSeries S)) * coeff 5 (A : PowerSeries (PowerSeries S))))

/-! ## H76: definitions and statements -/

/-- `I₄ = Σ_{i<k} (a_i² + a_i b_i + b_i²)²` for `k` vectors `(a_i, b_i)` of `A₂`. -/
def quarticI4 {k : ℕ} (a b : Fin k → ℤ) : ℤ :=
  ∑ i, (a i ^ 2 + a i * b i + b i ^ 2) ^ 2

/-- **Q0.** The square of a Loeschian number is `0`, `1` or `9` modulo 16. -/
def LoeschianSqMod16 : Prop :=
  ∀ a b : ℤ, (a ^ 2 + a * b + b ^ 2) ^ 2 % 16 = 0 ∨ (a ^ 2 + a * b + b ^ 2) ^ 2 % 16 = 1 ∨
    (a ^ 2 + a * b + b ^ 2) ^ 2 % 16 = 9

/-- **Q1.** For `k ≤ 7`, `I₄` never equals a number `n ≡ 8 (mod 16)`. -/
def QuarticNoEightModSixteen : Prop :=
  ∀ k : ℕ, k ≤ 7 → ∀ (a b : Fin k → ℤ) (n : ℤ), n % 16 = 8 → quarticI4 a b ≠ n

/-- **Q2.** For `k = 8`, `I₄ ≠ 137`. -/
def QuarticNot137 : Prop :=
  ∀ a b : Fin 8 → ℤ, quarticI4 a b ≠ 137

/-! ## Statements imported from RamanujanNeuroSymbolic v4.2 (`f07b163`), restated in full

Each is proved in `Proofs.lean` by the upstream theorem named in its docstring, so a change upstream that alters the
statement breaks the build, and a change here breaks the lock. -/

/-- Upstream `H76.IsSumOfLoeschSq`, unfolded: `n` is a sum of `k` squares of Loeschian numbers. Proved by `Iff.rfl`,
which pins the upstream definitions `IsSumOfLoeschSq` and `IsLoeschian`. -/
def ImportedSumOfLoeschSqDef : Prop :=
  ∀ k n : ℕ, DualScale.Elenchus.Autoresearch.H76.IsSumOfLoeschSq k n ↔
    ∃ l : List ℕ, l.length = k ∧ (∀ x ∈ l, ∃ a b : ℤ, (x : ℤ) = a ^ 2 + a * b + b ^ 2) ∧
      (l.map (· ^ 2)).sum = n

/-- Upstream `H76.IsSumOfLoeschSq.mono`: a sum of `k` is a sum of `k'` for `k ≤ k'`. -/
def ImportedSumOfLoeschSqMono : Prop :=
  ∀ k k' n : ℕ, DualScale.Elenchus.Autoresearch.H76.IsSumOfLoeschSq k n → k ≤ k' →
    DualScale.Elenchus.Autoresearch.H76.IsSumOfLoeschSq k' n

/-- Upstream `H76.not_seven_of_mod_sixteen`: a number `≡ 8 (mod 16)` is not a sum of 7. -/
def ImportedNotSevenModSixteen : Prop :=
  ∀ n : ℕ, n % 16 = 8 → ¬ DualScale.Elenchus.Autoresearch.H76.IsSumOfLoeschSq 7 n

/-- Upstream `H76.not_eight_137`: 137 is not a sum of 8. -/
def ImportedNotEight137 : Prop :=
  ¬ DualScale.Elenchus.Autoresearch.H76.IsSumOfLoeschSq 8 137

/-- Upstream `H61Full.H61_rogersRamanujan`: the series of H61 has exactly one zero `D = 1 + O(u)` in `S⟦x⟧⟦u⟧`, and
it satisfies the law. -/
def ImportedH61RogersRamanujan : Prop :=
  ∀ (S : Type) [CommRing S], ∃ D : (PowerSeries (PowerSeries S))ˣ,
    constantCoeff (D : PowerSeries (PowerSeries S)) = 1 ∧
    DualScale.Elenchus.Autoresearch.H61Full.Gsum DualScale.Elenchus.Autoresearch.H61Full.qpochInv D X = 0 ∧
    (∀ D' : (PowerSeries (PowerSeries S))ˣ, constantCoeff (D' : PowerSeries (PowerSeries S)) = 1 →
      DualScale.Elenchus.Autoresearch.H61Full.Gsum DualScale.Elenchus.Autoresearch.H61Full.qpochInv D' X = 0 →
      D' = D) ∧
    (D : PowerSeries (PowerSeries S)) * (D : PowerSeries (PowerSeries S)).subst
      (-X * ((D⁻¹ : (PowerSeries (PowerSeries S))ˣ) : PowerSeries (PowerSeries S))) = 1

/-- Upstream `H61Coefficients.coeff_two_four`: under the law, `2 d₂ = 0` and
`2 d₄ + 7 d₂² + 2 d₁ d₃ + 9 d₁² d₂ = 0` (no hypothesis on the ring `S`). -/
def ImportedCoeffTwoFour : Prop :=
  ∀ (S : Type) [CommRing S] (D : (PowerSeries (PowerSeries S))ˣ),
    constantCoeff (D : PowerSeries (PowerSeries S)) = 1 →
    (D : PowerSeries (PowerSeries S)) * (D : PowerSeries (PowerSeries S)).subst
      (-X * ((D⁻¹ : (PowerSeries (PowerSeries S))ˣ) : PowerSeries (PowerSeries S))) = 1 →
    2 * coeff 2 (D : PowerSeries (PowerSeries S)) = 0 ∧
      2 * coeff 4 (D : PowerSeries (PowerSeries S)) + 7 * coeff 2 (D : PowerSeries (PowerSeries S)) ^ 2
        + 2 * coeff 1 (D : PowerSeries (PowerSeries S)) * coeff 3 (D : PowerSeries (PowerSeries S))
        + 9 * coeff 1 (D : PowerSeries (PowerSeries S)) ^ 2 * coeff 2 (D : PowerSeries (PowerSeries S)) = 0

/-- Upstream `H61Coefficients.coeff_tower`: under the law, when `2` is not a zero divisor in `S⟦x⟧`, the closed forms
of `d₂, d₄, d₆, d₈`. -/
def ImportedCoeffTower : Prop :=
  ∀ (S : Type) [CommRing S], (∀ r : PowerSeries S, 2 * r = 0 → r = 0) →
  ∀ D : (PowerSeries (PowerSeries S))ˣ, constantCoeff (D : PowerSeries (PowerSeries S)) = 1 →
    (D : PowerSeries (PowerSeries S)) * (D : PowerSeries (PowerSeries S)).subst
      (-X * ((D⁻¹ : (PowerSeries (PowerSeries S))ˣ) : PowerSeries (PowerSeries S))) = 1 →
    coeff 2 (D : PowerSeries (PowerSeries S)) = 0 ∧
    coeff 4 (D : PowerSeries (PowerSeries S)) =
      -(coeff 1 (D : PowerSeries (PowerSeries S)) * coeff 3 (D : PowerSeries (PowerSeries S))) ∧
    coeff 6 (D : PowerSeries (PowerSeries S)) =
      -(2 * (coeff 1 (D : PowerSeries (PowerSeries S)) * coeff 5 (D : PowerSeries (PowerSeries S))))
        - coeff 3 (D : PowerSeries (PowerSeries S)) ^ 2
        + coeff 1 (D : PowerSeries (PowerSeries S)) ^ 3 * coeff 3 (D : PowerSeries (PowerSeries S)) ∧
    coeff 8 (D : PowerSeries (PowerSeries S)) =
      -(3 * (coeff 3 (D : PowerSeries (PowerSeries S)) * coeff 5 (D : PowerSeries (PowerSeries S))))
        - 3 * (coeff 1 (D : PowerSeries (PowerSeries S)) * coeff 7 (D : PowerSeries (PowerSeries S)))
        + 6 * (coeff 1 (D : PowerSeries (PowerSeries S)) ^ 2 * coeff 3 (D : PowerSeries (PowerSeries S)) ^ 2)
        + 5 * (coeff 1 (D : PowerSeries (PowerSeries S)) ^ 3 * coeff 5 (D : PowerSeries (PowerSeries S)))
        - 3 * (coeff 1 (D : PowerSeries (PowerSeries S)) ^ 5 * coeff 3 (D : PowerSeries (PowerSeries S)))

end H61H76Glue
