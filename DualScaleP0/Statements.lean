import Mathlib

/-!
# DualScaleP0 — frozen statements (P0 of the owner's work plan, December 2026)

Frozen by Xavier Callens on 2026-12-05 ("Geler tel quel"), from `docs/STATEMENTS_P0_PROPOSAL_2026-12-05.md` (LeanMaster
PR #10). Each statement is a `Prop`-valued definition, so `tools/statement_lock.py` locks its full text. Proofs live in
`DualScaleP0/Proofs.lean`, controls in `DualScaleP0/Controls.lean`. An agent may add proofs and controls, never change this
file without a new owner freeze.

Sources (pinned in `papers/foundations/`, see MANIFEST): Chandrasekaran, arXiv 2611.34924 v1 (5.68)–(5.69), v2 §7.2
("Uniqueness of the physical extension", the target of WP4 by the owner's decision of 2026-12-05); the owner's report
`docs/RAPPORT_CLAUDE_CODE_2026-12.md` §2 ter (D2 (a)) and §2 quater (FK), statements copied verbatim.
-/

namespace DualScaleP0

/-- WP1 (a). The arithmetic of Chandrasekaran's eq. (5.69) of v1 ((5.74) of v2): q = 257/302 gives 106/45. -/
def WP1Chain : Prop :=
  ((257 : ℚ) / 302) / (2 * (1 - 257 / 302)) - 1 / 2 = 106 / 45

/-- WP1 (b). For q ≠ 1, the relation holds exactly at q = 257/302. -/
def WP1QUnique : Prop :=
  ∀ q : ℚ, q ≠ 1 → (q / (2 * (1 - q)) - 1 / 2 = 106 / 45 ↔ q = 257 / 302)

/-- WP4. Uniqueness by density: two continuous linear functionals that agree on a set whose span is dense are equal.
The one named hypothesis is the density (`Dense (span S)`), which is the open question of v2 §7.2. -/
def WP4UniqueByDensity.{u} : Prop :=
  ∀ (A : Type u) [NormedAddCommGroup A] [NormedSpace ℂ A] (S : Set A),
    Dense (Submodule.span ℂ S : Set A) →
    ∀ ω₁ ω₂ : A →L[ℂ] ℂ, (∀ s ∈ S, ω₁ s = ω₂ s) → ω₁ = ω₂

/-- D2 (a). `forced_transition_at_geometric_mean`, verbatim from the report §2 ter. -/
def ForcedTransitionAtGeometricMean : Prop :=
  ∀ {a L : ℝ}, 0 < a → 0 < L →
    ∀ (φ : ℝ → Bool),
    (∀ x y, 0 < x → x ≤ y → φ x ≤ φ y) →
    (∀ ℓ, 0 < ℓ → ℓ ≠ Real.sqrt (a * L) → φ (a * L / ℓ) = !φ ℓ) →
    (∀ ℓ, 0 < ℓ → ℓ < Real.sqrt (a * L) → φ ℓ = false) ∧
    (∀ ℓ, Real.sqrt (a * L) < ℓ → φ ℓ = true)

/-- FK self-dual point, verbatim from the report §2 quater (the hypothesis `0 < q` is kept as frozen, though unused). -/
def FKSelfdualPoint : Prop :=
  ∀ {q p : ℝ}, 0 < q → 0 < p → p < 1 →
    p / (1 - p) = q / (p / (1 - p)) →
    p = Real.sqrt q / (1 + Real.sqrt q)

end DualScaleP0
