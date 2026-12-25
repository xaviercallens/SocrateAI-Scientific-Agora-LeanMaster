import DualScaleStream2.FrontierDS.KineticMixingBridge
import Mathlib.Data.Complex.Basic
import Mathlib.Topology.Order.Compact

/-!
# Cycle C1 (`arXiv:2603.08139v2`): Pure-Universal (`∀`-Only) 2HDM Stability Criterion & Boundary Error Localization

Directly engages with Joseph Tooby-Smith's Lean 4 / `Physlib` formalization of the Two-Higgs-Doublet
Model (2HDM) potential stability (`arXiv:2603.08139v2`, Apr 2026), which refuted Theorem 1 /
Condition C of Maniatis, von Manteuffel, Nachtmann & Nagel (EPJC 48, 2006) and left open (pp. 7, 10)
whether the quantifier complexity of the exact stability condition
  `∃ c ≥ 0, ∀ k ∈ B³, 0 ≤ J₄(k) ∧ (J₂(k) < 0 → J₂(k)² ≤ 4 c J₄(k))`   (Eq. 15)
can be reduced further by eliminating the existential quantifier `∃ c`.

## Main Results Formalized in This Module (Cycle C1)

1. **Full Complex 2HDM → Future-Lightcone Gram Reduction (Eqs. 1–15 of `2603.08139v2`):**
   - Exact transcription of `TwoHiggsDoublet`, `TwoHDMParams`, `potential`, Gram vector `(K₀, K⃗)`,
     surjectivity onto the future lightcone `{K₀ ≥ 0, ‖K⃗‖² ≤ K₀²}`, and equivalence
     `PotentialIsStable P ↔ BallStable (xi0 P) (xiVec P) (eta00 P) (eta0Vec P) (etaMat P)`.

2. **Boundary Localization of the Maniatis et al. Error (`interior_zero_conditionC_implies_ballStable`):**
   - Proves that if `J₄` vanishes at *any* interior point `‖k₀‖² < 1` with `J₂(k₀) = 0`
     (non-aligned doublets `Φ₁ ∦ Φ₂`), then Maniatis et al.'s Condition C *is* both necessary
     and sufficient for boundedness from below. Every counterexample to Condition C must have all
     its marginal zeroes exclusively on the boundary sphere `S²` (`‖k‖² = 1`, proportional doublets).

3. **Resolution of the Open Quantifier-Reduction Question (`potentialIsStable_iff_threeQuantifierStable`):**
   - Eliminates `∃ c` completely without introducing any extra quantifier, reducing exact 2HDM
     stability to a pure three-real-variable universal formula `ThreeQuantifierStable`
     (`∀ k : Fin 3 → ℝ, ...`, identical quantifier prefix to Maniatis et al.'s broken Eq. 18):
     adding to Condition C the exact tangential-curvature condition on `S²` via the projected
     tangent operator `T(k) = P_k E P_k - (1/2)(∇J₄(k)·k) P_k`:
       `Δ₂(T(k)) = 0 → (tr(T(k)) = 0 → P_k ξ = 0) ∧ T(k) (P_k ξ) = tr(T(k)) • (P_k ξ)`.

4. **Independent Replay + New Nonzero-Gradient Counterexample & Controls:**
   - Replays Tooby-Smith's counterexample (`J₂ = k₂, J₄ = (1 - k₁)²`, `∇J₄(e₁) = 0`) and proves
     it satisfies Condition C, violates `ThreeQuantifierStable`, and is unstable.
   - Exhibits a **new** 2HDM counterexample (`l₁ = l₂ = l₃ = 4, l₄ = -2, l₅ = 2, l₆ = l₇ = -2, m₁₂² = i`,
     giving `J₄ = 2(1 - k₁) - k₂²`, `J₂ = k₂`) with **non-zero boundary gradient** (`α = 2 > 0`)
     and **indefinite** quartic matrix `E`, proving Condition C fails even at non-degenerate
     boundary zeroes.
   - Compiles two positive stability controls (`restoredStableIndefinite` with `c = 1/4`,
     `qtanPosStableWitness` with `Δ₂(T) = 1/2 > 0` and `c = 1/2`) and a negative quartic control.
-/

namespace SocrateAI.FrontierDS.TwoHDM

open Matrix

/-! ### 1. Elementary ℝ³ Euclidean Geometry & Tangent-Plane Operator -/

/-- Explicit Euclidean dot product on `Fin 3 → ℝ`. -/
def vec3Dot (u v : Fin 3 → ℝ) : ℝ :=
  u 0 * v 0 + u 1 * v 1 + u 2 * v 2

/-- Explicit Euclidean squared norm on `Fin 3 → ℝ`. -/
def vec3NormSq (u : Fin 3 → ℝ) : ℝ :=
  vec3Dot u u

/-- Explicit cross product on `Fin 3 → ℝ`. -/
def vec3Cross (u v : Fin 3 → ℝ) : Fin 3 → ℝ
  | 0 => u 1 * v 2 - u 2 * v 1
  | 1 => u 2 * v 0 - u 0 * v 2
  | 2 => u 0 * v 1 - u 1 * v 0

/-- Orthogonal projection onto `k⊥` for a unit vector `k : Fin 3 → ℝ`: `P_k v = v - (k·v) k`. -/
def projPerp (k v : Fin 3 → ℝ) : Fin 3 → ℝ :=
  fun i => v i - vec3Dot k v * k i

/-- Projection matrix `P_k = I₃ - k kᵀ` onto `k⊥`. -/
def projMat (k : Fin 3 → ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  Matrix.of fun i j => (if i = j then (1 : ℝ) else 0) - k i * k j

/-! ### 2. Complex 2HDM Doublets, Gram Vector & Potential (Eqs. 1–6 of `arXiv:2603.08139v2`) -/

/-- Pair of complex `SU(2)` Higgs doublets `(Φ₁, Φ₂) ∈ ℂ² × ℂ²`. -/
structure TwoHiggsDoublet where
  Φ1 : Fin 2 → ℂ
  Φ2 : Fin 2 → ℂ

/-- Hermitian inner product `Φ₁† Φ₂ = conj(Φ₁,₀) Φ₂,₀ + conj(Φ₁,₁) Φ₂,₁`. -/
def higgsInner (u v : Fin 2 → ℂ) : ℂ :=
  star (u 0) * v 0 + star (u 1) * v 1

/-- Squared norm `‖Φ‖² = |Φ₀|² + |Φ₁|²`. -/
def higgsNormSq (u : Fin 2 → ℂ) : ℝ :=
  Complex.normSq (u 0) + Complex.normSq (u 1)

/-- Time-like Gram component `K₀ = ‖Φ₁‖² + ‖Φ₂‖²` (Eq. 2). -/
def gramK0 (H : TwoHiggsDoublet) : ℝ :=
  higgsNormSq H.Φ1 + higgsNormSq H.Φ2

/-- Spatial Gram 3-vector `K⃗ = (2 Re(Φ₁† Φ₂), 2 Im(Φ₁† Φ₂), ‖Φ₁‖² - ‖Φ₂‖²)` (Eq. 2). -/
def gramKVec (H : TwoHiggsDoublet) : Fin 3 → ℝ
  | 0 => 2 * (higgsInner H.Φ1 H.Φ2).re
  | 1 => 2 * (higgsInner H.Φ1 H.Φ2).im
  | 2 => higgsNormSq H.Φ1 - higgsNormSq H.Φ2

/-- General 2HDM potential parameters (6 real + 4 complex; Snippet 10 of `arXiv:2603.08139v2`). -/
structure TwoHDMParams where
  m11sq : ℝ
  m22sq : ℝ
  m12sq : ℂ
  l1 : ℝ
  l2 : ℝ
  l3 : ℝ
  l4 : ℝ
  l5 : ℂ
  l6 : ℂ
  l7 : ℂ

/-- Quadratic (mass) term `V₂(Φ₁, Φ₂)` (Eq. 3 / Snippet 11). -/
def massTerm (P : TwoHDMParams) (H : TwoHiggsDoublet) : ℝ :=
  P.m11sq * higgsNormSq H.Φ1 + P.m22sq * higgsNormSq H.Φ2
    - 2 * (P.m12sq * higgsInner H.Φ1 H.Φ2).re

/-- Quartic term `V₄(Φ₁, Φ₂)` (Eq. 3 / Snippet 11). -/
noncomputable def quarticTerm (P : TwoHDMParams) (H : TwoHiggsDoublet) : ℝ :=
  (1 / 2) * P.l1 * (higgsNormSq H.Φ1) ^ 2
    + (1 / 2) * P.l2 * (higgsNormSq H.Φ2) ^ 2
    + P.l3 * higgsNormSq H.Φ1 * higgsNormSq H.Φ2
    + P.l4 * Complex.normSq (higgsInner H.Φ1 H.Φ2)
    + (P.l5 * (higgsInner H.Φ1 H.Φ2) ^ 2).re
    + 2 * (P.l6 * (higgsNormSq H.Φ1 : ℂ) * higgsInner H.Φ1 H.Φ2).re
    + 2 * (P.l7 * (higgsNormSq H.Φ2 : ℂ) * higgsInner H.Φ1 H.Φ2).re

/-- Full 2HDM scalar potential `V = V₂ + V₄` (Eq. 3). -/
noncomputable def potential (P : TwoHDMParams) (H : TwoHiggsDoublet) : ℝ :=
  massTerm P H + quarticTerm P H

/-- Scalar component `ξ₀ = (m₁₁² + m₂₂²)/2` (Eq. 4). -/
noncomputable def xi0 (P : TwoHDMParams) : ℝ :=
  (P.m11sq + P.m22sq) / 2

/-- Spatial vector `ξ⃗ = (-Re m₁₂², Im m₁₂², (m₁₁² - m₂₂²)/2)` (Eq. 4). -/
noncomputable def xiVec (P : TwoHDMParams) : Fin 3 → ℝ
  | 0 => -P.m12sq.re
  | 1 => P.m12sq.im
  | 2 => (P.m11sq - P.m22sq) / 2

/-- Scalar quartic component `η₀₀ = (λ₁ + λ₂ + 2λ₃)/8` (Eq. 5). -/
noncomputable def eta00 (P : TwoHDMParams) : ℝ :=
  (P.l1 + P.l2 + 2 * P.l3) / 8

/-- Mixed quartic 3-vector `η₀ = ((Re λ₆ + Re λ₇)/4, -(Im λ₆ + Im λ₇)/4, (λ₁ - λ₂)/8)` (Eq. 5). -/
noncomputable def eta0Vec (P : TwoHDMParams) : Fin 3 → ℝ
  | 0 => (P.l6.re + P.l7.re) / 4
  | 1 => -(P.l6.im + P.l7.im) / 4
  | 2 => (P.l1 - P.l2) / 8

/-- Symmetric `3 × 3` spatial quartic matrix `η̃` (Eq. 5 / Snippet 13). -/
noncomputable def etaMat (P : TwoHDMParams) : Matrix (Fin 3) (Fin 3) ℝ :=
  Matrix.of fun i j =>
    match i, j with
    | 0, 0 => (P.l4 + P.l5.re) / 4
    | 0, 1 => -P.l5.im / 4
    | 0, 2 => (P.l6.re - P.l7.re) / 4
    | 1, 0 => -P.l5.im / 4
    | 1, 1 => (P.l4 - P.l5.re) / 4
    | 1, 2 => (P.l7.im - P.l6.im) / 4
    | 2, 0 => (P.l6.re - P.l7.re) / 4
    | 2, 1 => (P.l7.im - P.l6.im) / 4
    | 2, 2 => (P.l1 + P.l2 - 2 * P.l3) / 8

/-! ### 3. Reduced Functions `J₂`, `J₄`, Tangential Curvature `Q_tan`, and Stability Predicates -/

/-- Reduced affine mass function `J₂(k) = ξ₀ + ξ⃗·k` (Eq. 11). -/
def J2 (ξ0 : ℝ) (ξ : Fin 3 → ℝ) (k : Fin 3 → ℝ) : ℝ :=
  ξ0 + vec3Dot ξ k

/-- Reduced quadratic quartic function `J₄(k) = η₀₀ + 2 η₀·k + kᵀ E k` (Eq. 12). -/
def J4 (η00 : ℝ) (η0 : Fin 3 → ℝ) (E : Matrix (Fin 3) (Fin 3) ℝ) (k : Fin 3 → ℝ) : ℝ :=
  η00 + 2 * vec3Dot η0 k + vec3Dot k (E *ᵥ k)

/-- Gradient `∇J₄(k) = 2 (η₀ + E k)` (for symmetric `E`). -/
def gradJ4 (η0 : Fin 3 → ℝ) (E : Matrix (Fin 3) (Fin 3) ℝ) (k : Fin 3 → ℝ) : Fin 3 → ℝ :=
  fun i => 2 * (η0 i + (E *ᵥ k) i)

/-- Tangential second-order curvature of `J₄|_{S²}` at `k ∈ S²` along `u ∈ k⊥`:
    `Q_tan(k; u) = uᵀ E u - (1/2) (∇J₄(k)·k) ‖u‖²`. -/
noncomputable def QTan (η0 : Fin 3 → ℝ) (E : Matrix (Fin 3) (Fin 3) ℝ)
    (k u : Fin 3 → ℝ) : ℝ :=
  vec3Dot u (E *ᵥ u) - (1 / 2) * vec3Dot (gradJ4 η0 E k) k * vec3NormSq u

/-- Projected `3 × 3` symmetric tangential curvature operator on `k⊥`:
    `T(k) = P_k E P_k - (1/2)(∇J₄(k)·k) P_k` (has `T(k) k = 0` and `uᵀ T(k) u = Q_tan(k; u)` on `k⊥`). -/
noncomputable def tanOp (η0 : Fin 3 → ℝ) (E : Matrix (Fin 3) (Fin 3) ℝ)
    (k : Fin 3 → ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  let P := projMat k
  let α2 := -(1 / 2) * vec3Dot (gradJ4 η0 E k) k
  P * E * P + α2 • P

/-- Trace of `T(k)` (= `λ₁ + λ₂`, the sum of the two tangential eigenvalues on `k⊥`). -/
noncomputable def tanTrace (η0 : Fin 3 → ℝ) (E : Matrix (Fin 3) (Fin 3) ℝ)
    (k : Fin 3 → ℝ) : ℝ :=
  Matrix.trace (tanOp η0 E k)

/-- Second symmetric invariant `Δ₂(T(k)) = (1/2)((tr T)² - tr(T²))` (= `λ₁ λ₂` on `k⊥`). -/
noncomputable def tanDet2 (η0 : Fin 3 → ℝ) (E : Matrix (Fin 3) (Fin 3) ℝ)
    (k : Fin 3 → ℝ) : ℝ :=
  (1 / 2) * ((tanTrace η0 E k) ^ 2 - Matrix.trace (tanOp η0 E k * tanOp η0 E k))

/-- Boundedness from below of the full complex 2HDM potential (Eq. 7 / Snippet 16). -/
def PotentialIsStable (P : TwoHDMParams) : Prop :=
  ∃ c : ℝ, ∀ H : TwoHiggsDoublet, c ≤ potential P H

/-- Tooby-Smith's Eq. (15) / Snippet 21 `∃∀∀∀` ball stability condition. -/
def BallStable (ξ0 : ℝ) (ξ : Fin 3 → ℝ) (η00 : ℝ) (η0 : Fin 3 → ℝ)
    (E : Matrix (Fin 3) (Fin 3) ℝ) : Prop :=
  ∃ c : ℝ, 0 ≤ c ∧ ∀ k : Fin 3 → ℝ, vec3NormSq k ≤ 1 →
    0 ≤ J4 η00 η0 E k ∧ (J2 ξ0 ξ k < 0 → (J2 ξ0 ξ k) ^ 2 ≤ 4 * c * J4 η00 η0 E k)

/-- Maniatis et al. (2006) Condition C (Eq. 17; necessary but NOT sufficient). -/
def ConditionC (ξ0 : ℝ) (ξ : Fin 3 → ℝ) (η00 : ℝ) (η0 : Fin 3 → ℝ)
    (E : Matrix (Fin 3) (Fin 3) ℝ) : Prop :=
  ∀ k : Fin 3 → ℝ, vec3NormSq k ≤ 1 →
    0 ≤ J4 η00 η0 E k ∧ (J4 η00 η0 E k = 0 → 0 ≤ J2 ξ0 ξ k)

/-- Weak stability of Maniatis et al. (strict `J₂ > 0` wherever `J₄ = 0`). -/
def WeaklyStable (ξ0 : ℝ) (ξ : Fin 3 → ℝ) (η00 : ℝ) (η0 : Fin 3 → ℝ)
    (E : Matrix (Fin 3) (Fin 3) ℝ) : Prop :=
  ∀ k : Fin 3 → ℝ, vec3NormSq k ≤ 1 →
    0 ≤ J4 η00 η0 E k ∧ (J4 η00 η0 E k = 0 → 0 < J2 ξ0 ξ k)

/-- Pure universal stability with explicit tangent vector `u ∈ k⊥` (Condition C + Condition D). -/
def PureForallTangentStable (ξ0 : ℝ) (ξ : Fin 3 → ℝ) (η00 : ℝ) (η0 : Fin 3 → ℝ)
    (E : Matrix (Fin 3) (Fin 3) ℝ) : Prop :=
  ConditionC ξ0 ξ η00 η0 E ∧
  ∀ k u : Fin 3 → ℝ, vec3NormSq k = 1 → J4 η00 η0 E k = 0 → J2 ξ0 ξ k = 0 →
    vec3Dot k u = 0 → QTan η0 E k u = 0 → vec3Dot ξ u = 0

/-- Pure three-real-variable universal stability (`∀ k : Fin 3 → ℝ`, zero `∃ c`, zero `∀ u`),
    matching the exact quantifier prefix of Eq. (18) of `arXiv:2603.08139v2`. -/
def ThreeQuantifierStable (ξ0 : ℝ) (ξ : Fin 3 → ℝ) (η00 : ℝ) (η0 : Fin 3 → ℝ)
    (E : Matrix (Fin 3) (Fin 3) ℝ) : Prop :=
  ∀ k : Fin 3 → ℝ, vec3NormSq k ≤ 1 →
    0 ≤ J4 η00 η0 E k ∧
    (J4 η00 η0 E k = 0 → 0 ≤ J2 ξ0 ξ k) ∧
    (vec3NormSq k = 1 → J4 η00 η0 E k = 0 → J2 ξ0 ξ k = 0 →
      tanDet2 η0 E k = 0 →
        (tanTrace η0 E k = 0 → projPerp k ξ = 0) ∧
        (tanOp η0 E k *ᵥ projPerp k ξ = tanTrace η0 E k • projPerp k ξ))

/-! ### 4. Concrete 2HDM Witnesses & Controls -/

/-- Exact counterexample of Tooby-Smith (`arXiv:2603.08139v2` Snippet 23):
    `V = 2 Im(Φ₁† Φ₂) + ‖Φ₁ - Φ₂‖⁴`, giving `J₂(k) = k₂` and `J₄(k) = (1 - k₁)²` (`α = 0`). -/
def toobySmithCounterexample : TwoHDMParams :=
  { m11sq := 0, m22sq := 0, m12sq := Complex.I
    l1 := 2, l2 := 2, l3 := 2, l4 := 2, l5 := 2, l6 := -2, l7 := -2 }

/-- New counterexample to Condition C with **non-zero boundary gradient** (`α = 2 > 0`) and
    **indefinite** spatial quartic block (`l₄ = -2 < 0`): `J₂(k) = k₂`, `J₄(k) = 2(1 - k₁) - k₂²`. -/
def nonzeroGradCounterexample : TwoHDMParams :=
  { m11sq := 0, m22sq := 0, m12sq := Complex.I
    l1 := 4, l2 := 4, l3 := 4, l4 := -2, l5 := 2, l6 := -2, l7 := -2 }

/-- Positive control 1: same indefinite quartic `J₄(k) = 2(1 - k₁) - k₂²` paired with
    `J₂(k) = -(1 - k₁)` (`ξ·e₂ = 0`, satisfying Condition D), yielding stability with `V ≥ -1/4`. -/
def restoredStableIndefinite : TwoHDMParams :=
  { m11sq := -1, m22sq := -1, m12sq := -1
    l1 := 4, l2 := 4, l3 := 4, l4 := -2, l5 := 2, l6 := -2, l7 := -2 }

/-- Positive control 2: `J₄(k) = 2(1 - k₁) - (1/2) k₂²` (`α = 2`, `Δ₂(T(e₁)) = 1/2 > 0`) paired with
    `J₂(k) = k₂` (`ξ_⊥ ≠ 0`), proving stability (`V ≥ -1/2`) when `Q_tan ≻ 0`. -/
def qtanPosStableWitness : TwoHDMParams :=
  { m11sq := 0, m22sq := 0, m12sq := Complex.I
    l1 := 4, l2 := 4, l3 := 4, l4 := -1, l5 := 1, l6 := -2, l7 := -2 }

/-- Negative control 3: `J₄(k) = 2(1 - k₁) - 2 k₂²` (`l₄ = -4`), which turns negative on `B³`
    and therefore violates stability already at the quartic level. -/
def negativeQuarticCounterexample : TwoHDMParams :=
  { m11sq := 0, m22sq := 0, m12sq := 0
    l1 := 4, l2 := 4, l3 := 4, l4 := -4, l5 := 4, l6 := -2, l7 := -2 }

section Helpers

private lemma vec3Dot_comm (u v : Fin 3 → ℝ) : vec3Dot u v = vec3Dot v u := by
  unfold vec3Dot; ring

private lemma vec3Dot_self (u : Fin 3 → ℝ) : vec3Dot u u = vec3NormSq u := rfl

private lemma vec3Dot_add_left (u v w : Fin 3 → ℝ) :
    vec3Dot (u + v) w = vec3Dot u w + vec3Dot v w := by
  simp only [vec3Dot, Pi.add_apply]; ring

private lemma vec3Dot_add_right (u v w : Fin 3 → ℝ) :
    vec3Dot u (v + w) = vec3Dot u v + vec3Dot u w := by
  simp only [vec3Dot, Pi.add_apply]; ring

private lemma vec3Dot_sub_right (u v w : Fin 3 → ℝ) :
    vec3Dot u (v - w) = vec3Dot u v - vec3Dot u w := by
  simp only [vec3Dot, Pi.sub_apply]; ring

private lemma vec3Dot_smul_left (a : ℝ) (u v : Fin 3 → ℝ) :
    vec3Dot (a • u) v = a * vec3Dot u v := by
  simp only [vec3Dot, Pi.smul_apply, smul_eq_mul]; ring

private lemma vec3Dot_smul_right (a : ℝ) (u v : Fin 3 → ℝ) :
    vec3Dot u (a • v) = a * vec3Dot u v := by
  simp only [vec3Dot, Pi.smul_apply, smul_eq_mul]; ring

private lemma vec3NormSq_nonneg (u : Fin 3 → ℝ) : 0 ≤ vec3NormSq u := by
  unfold vec3NormSq vec3Dot; nlinarith [sq_nonneg (u 0), sq_nonneg (u 1), sq_nonneg (u 2)]

private lemma vec3NormSq_eq_zero_iff (u : Fin 3 → ℝ) : vec3NormSq u = 0 ↔ u = 0 := by
  constructor
  · intro h
    unfold vec3NormSq vec3Dot at h
    ext i; fin_cases i <;> simp <;> nlinarith [sq_nonneg (u 0), sq_nonneg (u 1), sq_nonneg (u 2)]
  · intro h; subst h; simp [vec3NormSq, vec3Dot]

private lemma vec3NormSq_smul (a : ℝ) (u : Fin 3 → ℝ) :
    vec3NormSq (a • u) = a ^ 2 * vec3NormSq u := by
  simp only [vec3NormSq, vec3Dot, Pi.smul_apply, smul_eq_mul]; ring

private lemma vec3NormSq_add (u v : Fin 3 → ℝ) :
    vec3NormSq (u + v) = vec3NormSq u + 2 * vec3Dot u v + vec3NormSq v := by
  simp only [vec3NormSq, vec3Dot, Pi.add_apply]; ring

private lemma vec3Dot_cauchy_sq (u v : Fin 3 → ℝ) :
    (vec3Dot u v) ^ 2 ≤ vec3NormSq u * vec3NormSq v := by
  unfold vec3NormSq vec3Dot
  nlinarith [sq_nonneg (u 0 * v 1 - u 1 * v 0),
    sq_nonneg (u 0 * v 2 - u 2 * v 0), sq_nonneg (u 1 * v 2 - u 2 * v 1)]

private lemma vec3Dot_symm_mulVec {E : Matrix (Fin 3) (Fin 3) ℝ} (hE : Eᵀ = E)
    (u v : Fin 3 → ℝ) : vec3Dot u (E *ᵥ v) = vec3Dot v (E *ᵥ u) := by
  have h01 : E 1 0 = E 0 1 := by have := congr_fun (congr_fun hE 0) 1; simpa using this
  have h02 : E 2 0 = E 0 2 := by have := congr_fun (congr_fun hE 0) 2; simpa using this
  have h12 : E 2 1 = E 1 2 := by have := congr_fun (congr_fun hE 1) 2; simpa using this
  simp only [vec3Dot, Matrix.mulVec, dotProduct, Fin.sum_univ_three, h01, h02, h12]
  ring

private lemma mulVec_add3 (E : Matrix (Fin 3) (Fin 3) ℝ) (u v : Fin 3 → ℝ) :
    E *ᵥ (u + v) = E *ᵥ u + E *ᵥ v := Matrix.mulVec_add E u v

private lemma mulVec_smul3 (E : Matrix (Fin 3) (Fin 3) ℝ) (a : ℝ) (u : Fin 3 → ℝ) :
    E *ᵥ (a • u) = a • (E *ᵥ u) := Matrix.mulVec_smul E a u

private lemma J2_shift (ξ0 : ℝ) (ξ k₀ h : Fin 3 → ℝ) :
    J2 ξ0 ξ (k₀ + h) = J2 ξ0 ξ k₀ + vec3Dot ξ h := by
  simp only [J2, vec3Dot, Pi.add_apply]; ring

private lemma J4_taylor {η00 : ℝ} {η0 : Fin 3 → ℝ} {E : Matrix (Fin 3) (Fin 3) ℝ} (hE : Eᵀ = E)
    (k₀ h : Fin 3 → ℝ) :
    J4 η00 η0 E (k₀ + h) =
      J4 η00 η0 E k₀ + vec3Dot (gradJ4 η0 E k₀) h + vec3Dot h (E *ᵥ h) := by
  have hsym := vec3Dot_symm_mulVec hE k₀ h
  have hlin : vec3Dot (k₀ + h) (E *ᵥ (k₀ + h)) =
      vec3Dot k₀ (E *ᵥ k₀) + 2 * vec3Dot (E *ᵥ k₀) h + vec3Dot h (E *ᵥ h) := by
    rw [mulVec_add3, vec3Dot_add_left, vec3Dot_add_right, vec3Dot_add_right, hsym,
      vec3Dot_comm (E *ᵥ k₀) h]
    ring
  unfold J4 gradJ4
  rw [vec3Dot_add_right, hlin]
  have hgrad : vec3Dot (fun i => 2 * (η0 i + (E *ᵥ k₀) i)) h =
      2 * vec3Dot η0 h + 2 * vec3Dot (E *ᵥ k₀) h := by
    simp only [vec3Dot]; ring
  linarith

private lemma quad_nonneg_force_linear {a b : ℝ} (h : ∀ t : ℝ, 0 ≤ a * t + b * t ^ 2) :
    a = 0 ∧ 0 ≤ b := by
  have ha : a = 0 := by
    by_contra hne
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · let t : ℝ := if b ≤ 0 then 1 else (-a) / (2 * b)
      have hbad : a * t + b * t ^ 2 < 0 := by
        dsimp [t]; split_ifs with hb
        · nlinarith
        · push Not at hb
          have : a * (-a / (2 * b)) + b * (-a / (2 * b)) ^ 2 = -(a ^ 2) / (4 * b) := by
            field_simp; ring
          rw [this]; exact div_neg_of_neg_of_pos (by nlinarith) (by linarith)
      linarith [h t]
    · let t : ℝ := if b ≤ 0 then -1 else -a / (2 * b)
      have hbad : a * t + b * t ^ 2 < 0 := by
        dsimp [t]; split_ifs with hb
        · nlinarith
        · push Not at hb
          have : a * (-a / (2 * b)) + b * (-a / (2 * b)) ^ 2 = -(a ^ 2) / (4 * b) := by
            field_simp; ring
          rw [this]; exact div_neg_of_neg_of_pos (by nlinarith) (by linarith)
      linarith [h t]
  refine ⟨ha, ?_⟩
  have h1 := h 1; rw [ha] at h1; linarith

private lemma local_quad_nonneg_force {a b δ : ℝ} (hδ : 0 < δ)
    (h : ∀ t : ℝ, |t| < δ → 0 ≤ a * t + b * t ^ 2) : a = 0 ∧ 0 ≤ b := by
  have ha : a = 0 := by
    by_contra hne
    have habs : 0 < |a| := abs_pos.mpr hne
    let t0 : ℝ := min (δ / 2) (|a| / (2 * (|b| + 1)))
    have ht0_pos : 0 < t0 := lt_min (by linarith) (div_pos habs (by positivity))
    have ht0_lt : t0 < δ := lt_of_le_of_lt (min_le_left _ _) (by linarith)
    have ht0_le : t0 ≤ |a| / (2 * (|b| + 1)) := min_le_right _ _
    have hbt : |b| * t0 ≤ |a| / 2 := by
      have hpos : (0 : ℝ) < 2 * (|b| + 1) := by positivity
      have h1 := (le_div_iff₀ hpos).mp ht0_le
      nlinarith [abs_nonneg b]
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · have h1 := h t0 (by rw [abs_of_pos ht0_pos]; exact ht0_lt)
      have hab : |a| = -a := abs_of_neg hlt
      have hble : b * t0 ^ 2 ≤ |b| * t0 ^ 2 := by nlinarith [le_abs_self b, sq_nonneg t0]
      nlinarith
    · have h1 := h (-t0) (by rw [abs_neg, abs_of_pos ht0_pos]; exact ht0_lt)
      have hab : |a| = a := abs_of_pos hgt
      have hble : b * (-t0) ^ 2 ≤ |b| * t0 ^ 2 := by nlinarith [le_abs_self b, sq_nonneg t0]
      nlinarith
  refine ⟨ha, ?_⟩
  have h1 := h (δ / 2) (by rw [abs_of_pos (by linarith)]; linarith)
  rw [ha] at h1
  nlinarith [sq_pos_of_pos (by linarith : (0 : ℝ) < δ / 2)]

private lemma exists_unit_perp (k₀ : Fin 3 → ℝ) (_hk₀ : vec3NormSq k₀ = 1) :
    ∃ u₂ : Fin 3 → ℝ, vec3NormSq u₂ = 1 ∧ vec3Dot k₀ u₂ = 0 := by
  by_cases h01 : k₀ 0 ^ 2 + k₀ 1 ^ 2 = 0
  · refine ⟨![1, 0, 0], ?_, ?_⟩
    · simp [vec3NormSq, vec3Dot]
    · have h0 : k₀ 0 = 0 := by nlinarith [sq_nonneg (k₀ 0), sq_nonneg (k₀ 1)]
      simp [vec3Dot, h0]
  · have hpos : 0 < k₀ 0 ^ 2 + k₀ 1 ^ 2 := lt_of_le_of_ne (by positivity) (Ne.symm h01)
    let r := Real.sqrt (k₀ 0 ^ 2 + k₀ 1 ^ 2)
    have hr_pos : 0 < r := Real.sqrt_pos.mpr hpos
    have hr_sq : r ^ 2 = k₀ 0 ^ 2 + k₀ 1 ^ 2 := Real.sq_sqrt hpos.le
    refine ⟨![-k₀ 1 / r, k₀ 0 / r, 0], ?_, ?_⟩
    · simp only [vec3NormSq, vec3Dot, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      field_simp; linarith
    · simp only [vec3Dot, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
      ring

private lemma cross_orthonormal {k₀ u₂ : Fin 3 → ℝ}
    (hk₀ : vec3NormSq k₀ = 1) (hu₂ : vec3NormSq u₂ = 1) (hk₂ : vec3Dot k₀ u₂ = 0) :
    vec3NormSq (vec3Cross k₀ u₂) = 1 ∧
    vec3Dot k₀ (vec3Cross k₀ u₂) = 0 ∧
    vec3Dot u₂ (vec3Cross k₀ u₂) = 0 := by
  simp only [vec3NormSq, vec3Dot, vec3Cross] at hk₀ hu₂ hk₂ ⊢
  refine ⟨?_, by ring, by ring⟩
  nlinarith

private lemma orthonormal_expand {e₁ e₂ e₃ : Fin 3 → ℝ}
    (h1 : vec3NormSq e₁ = 1) (h2 : vec3NormSq e₂ = 1) (h3 : vec3NormSq e₃ = 1)
    (h12 : vec3Dot e₁ e₂ = 0) (h13 : vec3Dot e₁ e₃ = 0) (h23 : vec3Dot e₂ e₃ = 0)
    (v : Fin 3 → ℝ) :
    v = vec3Dot e₁ v • e₁ + vec3Dot e₂ v • e₂ + vec3Dot e₃ v • e₃ := by
  let Q : Matrix (Fin 3) (Fin 3) ℝ := Matrix.of ![e₁, e₂, e₃]
  have hQQt : Q * Qᵀ = 1 := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp only [Q, Matrix.mul_apply, Matrix.transpose_apply, Matrix.of_apply, Matrix.one_apply,
        Fin.sum_univ_three, Matrix.cons_val, Fin.isValue, Fin.zero_eta, Fin.mk_one,
        Fin.reduceFinMk, Fin.reduceEq, ite_true, ite_false] <;>
      simp only [vec3NormSq, vec3Dot] at h1 h2 h3 h12 h13 h23 <;> linarith
  have hQtQ : Qᵀ * Q = 1 := mul_eq_one_comm.mp hQQt
  ext i
  have hrow : ∀ j, (Qᵀ * Q) i j = (1 : Matrix (Fin 3) (Fin 3) ℝ) i j := fun j =>
    congr_fun (congr_fun hQtQ i) j
  have hi0 := hrow 0; have hi1 := hrow 1; have hi2 := hrow 2
  simp only [Q, Matrix.mul_apply, Matrix.transpose_apply, Matrix.of_apply, Matrix.one_apply,
    Fin.sum_univ_three, Matrix.cons_val, Fin.isValue] at hi0 hi1 hi2
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, vec3Dot]
  fin_cases i <;>
    simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, Fin.isValue, ite_true, ite_false,
      Fin.reduceEq] at hi0 hi1 hi2 ⊢ <;>
    linear_combination -(v 0) * hi0 - (v 1) * hi1 - (v 2) * hi2

private lemma orthonormal_normSq {e₁ e₂ e₃ : Fin 3 → ℝ}
    (h1 : vec3NormSq e₁ = 1) (h2 : vec3NormSq e₂ = 1) (h3 : vec3NormSq e₃ = 1)
    (h12 : vec3Dot e₁ e₂ = 0) (h13 : vec3Dot e₁ e₃ = 0) (h23 : vec3Dot e₂ e₃ = 0)
    (v : Fin 3 → ℝ) :
    vec3NormSq v = (vec3Dot e₁ v) ^ 2 + (vec3Dot e₂ v) ^ 2 + (vec3Dot e₃ v) ^ 2 := by
  have hexp := orthonormal_expand h1 h2 h3 h12 h13 h23 v
  set c1 := vec3Dot e₁ v
  set c2 := vec3Dot e₂ v
  set c3 := vec3Dot e₃ v
  conv_lhs => rw [hexp]
  simp only [vec3NormSq, vec3Dot, Pi.add_apply, Pi.smul_apply, smul_eq_mul] at h1 h2 h3 h12 h13 h23 ⊢
  linear_combination c1 ^ 2 * h1 + c2 ^ 2 * h2 + c3 ^ 2 * h3
    + 2 * c1 * c2 * h12 + 2 * c1 * c3 * h13 + 2 * c2 * c3 * h23

private lemma continuous_vec3Dot_right (a : Fin 3 → ℝ) : Continuous (fun k => vec3Dot a k) := by
  unfold vec3Dot
  exact (((continuous_const.mul (continuous_apply 0)).add
    (continuous_const.mul (continuous_apply 1))).add
    (continuous_const.mul (continuous_apply 2)))

private lemma continuous_vec3NormSq : Continuous vec3NormSq := by
  unfold vec3NormSq vec3Dot
  exact (((continuous_apply 0).mul (continuous_apply 0)).add
    ((continuous_apply 1).mul (continuous_apply 1))).add
    ((continuous_apply 2).mul (continuous_apply 2))

private lemma continuous_J2 (ξ0 : ℝ) (ξ : Fin 3 → ℝ) : Continuous (J2 ξ0 ξ) := by
  unfold J2; exact continuous_const.add (continuous_vec3Dot_right ξ)

private lemma continuous_quad3 (E : Matrix (Fin 3) (Fin 3) ℝ) :
    Continuous (fun k : Fin 3 → ℝ => vec3Dot k (E *ᵥ k)) := by
  have hmul : ∀ i : Fin 3, Continuous (fun k : Fin 3 → ℝ => (E *ᵥ k) i) := fun i => by
    simp only [Matrix.mulVec, dotProduct, Fin.sum_univ_three]
    exact (((continuous_const.mul (continuous_apply 0)).add
      (continuous_const.mul (continuous_apply 1))).add
      (continuous_const.mul (continuous_apply 2)))
  unfold vec3Dot
  exact (((continuous_apply 0).mul (hmul 0)).add ((continuous_apply 1).mul (hmul 1))).add
    ((continuous_apply 2).mul (hmul 2))

private lemma continuous_J4 (η00 : ℝ) (η0 : Fin 3 → ℝ) (E : Matrix (Fin 3) (Fin 3) ℝ) :
    Continuous (J4 η00 η0 E) := by
  unfold J4
  exact (continuous_const.add (continuous_const.mul (continuous_vec3Dot_right η0))).add
    (continuous_quad3 E)

private lemma continuous_QTan (η0 : Fin 3 → ℝ) (E : Matrix (Fin 3) (Fin 3) ℝ) (k₀ : Fin 3 → ℝ) :
    Continuous (QTan η0 E k₀) := by
  unfold QTan
  exact (continuous_quad3 E).sub (continuous_const.mul continuous_vec3NormSq)

private lemma isCompact_B3 : IsCompact {k : Fin 3 → ℝ | vec3NormSq k ≤ 1} := by
  have hcube : IsCompact (Set.pi Set.univ fun _ : Fin 3 => Set.Icc (-1 : ℝ) 1) :=
    isCompact_univ_pi fun _ => isCompact_Icc
  have hclosed : IsClosed {k : Fin 3 → ℝ | vec3NormSq k ≤ 1} :=
    isClosed_le continuous_vec3NormSq continuous_const
  refine hcube.of_isClosed_subset hclosed ?_
  intro k hk i _
  have hk' : k 0 * k 0 + k 1 * k 1 + k 2 * k 2 ≤ 1 := hk
  fin_cases i <;>
    simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, Set.mem_Icc] <;>
    constructor <;> nlinarith [sq_nonneg (k 0), sq_nonneg (k 1), sq_nonneg (k 2)]

private lemma isCompact_S2 : IsCompact {k : Fin 3 → ℝ | vec3NormSq k = 1} := by
  have hclosed : IsClosed {k : Fin 3 → ℝ | vec3NormSq k = 1} :=
    isClosed_eq continuous_vec3NormSq continuous_const
  exact isCompact_B3.of_isClosed_subset hclosed fun _ hk => le_of_eq hk

private lemma isCompact_S2_perp (k₀ : Fin 3 → ℝ) :
    IsCompact {u : Fin 3 → ℝ | vec3Dot k₀ u = 0 ∧ vec3NormSq u = 1} := by
  have hclosed : IsClosed {u : Fin 3 → ℝ | vec3Dot k₀ u = 0 ∧ vec3NormSq u = 1} :=
    (isClosed_eq (continuous_vec3Dot_right k₀) continuous_const).inter
      (isClosed_eq continuous_vec3NormSq continuous_const)
  exact isCompact_S2.of_isClosed_subset hclosed fun _ hu => hu.2

private lemma ballStable_of_local {ξ0 η00 : ℝ} {ξ η0 : Fin 3 → ℝ}
    {E : Matrix (Fin 3) (Fin 3) ℝ}
    (hnonneg : ∀ k : Fin 3 → ℝ, vec3NormSq k ≤ 1 → 0 ≤ J4 η00 η0 E k)
    (hloc : ∀ k₀ : Fin 3 → ℝ, vec3NormSq k₀ ≤ 1 →
      ∃ U : Set (Fin 3 → ℝ), IsOpen U ∧ k₀ ∈ U ∧
        ∃ c₀ : ℝ, 0 ≤ c₀ ∧ ∀ k ∈ U, vec3NormSq k ≤ 1 →
          J2 ξ0 ξ k < 0 → (J2 ξ0 ξ k) ^ 2 ≤ 4 * c₀ * J4 η00 η0 E k) :
    BallStable ξ0 ξ η00 η0 E := by
  choose U hU_open hU_mem c₀ hc₀_nonneg hc₀_bound using fun k₀ : {k // vec3NormSq k ≤ 1} =>
    hloc k₀.1 k₀.2
  have hcov : {k : Fin 3 → ℝ | vec3NormSq k ≤ 1} ⊆ ⋃ i : {k // vec3NormSq k ≤ 1}, U i := by
    intro k hk; exact Set.mem_iUnion.mpr ⟨⟨k, hk⟩, hU_mem ⟨k, hk⟩⟩
  obtain ⟨t, ht⟩ := isCompact_B3.elim_finite_subcover U hU_open hcov
  refine ⟨∑ i ∈ t, c₀ i, Finset.sum_nonneg fun i _ => hc₀_nonneg i, ?_⟩
  intro k hk
  refine ⟨hnonneg k hk, ?_⟩
  intro hJ2neg
  have hmem := ht hk
  simp only [Set.mem_iUnion] at hmem
  obtain ⟨i, hi_t, hk_Ui⟩ := hmem
  have hle_sum : c₀ i ≤ ∑ j ∈ t, c₀ j :=
    Finset.single_le_sum (fun j _ => hc₀_nonneg j) hi_t
  have h4 := hnonneg k hk
  have hb := hc₀_bound i k hk_Ui hk hJ2neg
  nlinarith

/-- Rational stereographic curve on `S²` through `k₀` with initial velocity `2 u`. -/
private noncomputable def stereoCurve (k₀ u : Fin 3 → ℝ) (τ : ℝ) : Fin 3 → ℝ :=
  ((1 - τ ^ 2) / (1 + τ ^ 2)) • k₀ + ((2 * τ) / (1 + τ ^ 2)) • u

private lemma stereoCurve_normSq {k₀ u : Fin 3 → ℝ}
    (hk₀ : vec3NormSq k₀ = 1) (hu : vec3NormSq u = 1) (hku : vec3Dot k₀ u = 0) (τ : ℝ) :
    vec3NormSq (stereoCurve k₀ u τ) = 1 := by
  have hd : 1 + τ ^ 2 ≠ 0 := by positivity
  unfold stereoCurve
  rw [vec3NormSq_add, vec3NormSq_smul, vec3NormSq_smul, vec3Dot_smul_left, vec3Dot_smul_right,
    hk₀, hu, hku]
  field_simp; ring

private lemma stereoCurve_J4_scaled {η00 : ℝ} {η0 : Fin 3 → ℝ}
    {E : Matrix (Fin 3) (Fin 3) ℝ} (hE : Eᵀ = E)
    {k₀ u : Fin 3 → ℝ} (hu : vec3NormSq u = 1) (hJ40 : J4 η00 η0 E k₀ = 0) (τ : ℝ) :
    (1 + τ ^ 2) ^ 2 * J4 η00 η0 E (stereoCurve k₀ u τ) =
      2 * τ * (1 + τ ^ 2) * vec3Dot (gradJ4 η0 E k₀) u
      + 4 * τ ^ 2 * QTan η0 E k₀ u
      - 8 * τ ^ 3 * vec3Dot k₀ (E *ᵥ u)
      + 4 * τ ^ 4 * (vec3Dot k₀ (E *ᵥ k₀) - (1 / 2) * vec3Dot (gradJ4 η0 E k₀) k₀) := by
  have hd : 1 + τ ^ 2 ≠ 0 := by positivity
  have hdiff : stereoCurve k₀ u τ = k₀ + (((-2 * τ ^ 2) / (1 + τ ^ 2)) • k₀ + ((2 * τ) / (1 + τ ^ 2)) • u) := by
    ext i; simp only [stereoCurve, Pi.add_apply, Pi.smul_apply, smul_eq_mul]; field_simp; ring
  rw [hdiff, J4_taylor hE, hJ40, zero_add]
  have hdot1 : vec3Dot (gradJ4 η0 E k₀)
      (((-2 * τ ^ 2) / (1 + τ ^ 2)) • k₀ + ((2 * τ) / (1 + τ ^ 2)) • u) =
      ((-2 * τ ^ 2) / (1 + τ ^ 2)) * vec3Dot (gradJ4 η0 E k₀) k₀
      + ((2 * τ) / (1 + τ ^ 2)) * vec3Dot (gradJ4 η0 E k₀) u := by
    rw [vec3Dot_add_right, vec3Dot_smul_right, vec3Dot_smul_right]
  have hsym := vec3Dot_symm_mulVec hE u k₀
  have hdot2 : vec3Dot (((-2 * τ ^ 2) / (1 + τ ^ 2)) • k₀ + ((2 * τ) / (1 + τ ^ 2)) • u)
      (E *ᵥ (((-2 * τ ^ 2) / (1 + τ ^ 2)) • k₀ + ((2 * τ) / (1 + τ ^ 2)) • u)) =
      ((-2 * τ ^ 2) / (1 + τ ^ 2)) ^ 2 * vec3Dot k₀ (E *ᵥ k₀)
      + 2 * ((-2 * τ ^ 2) / (1 + τ ^ 2)) * ((2 * τ) / (1 + τ ^ 2)) * vec3Dot k₀ (E *ᵥ u)
      + ((2 * τ) / (1 + τ ^ 2)) ^ 2 * vec3Dot u (E *ᵥ u) := by
    rw [mulVec_add3, mulVec_smul3, mulVec_smul3, vec3Dot_add_left, vec3Dot_add_right,
      vec3Dot_add_right, vec3Dot_smul_left, vec3Dot_smul_right, vec3Dot_smul_left,
      vec3Dot_smul_right, vec3Dot_smul_left, vec3Dot_smul_right, vec3Dot_smul_left,
      vec3Dot_smul_right, hsym]
    ring
  rw [hdot1, hdot2]
  unfold QTan; rw [hu]
  field_simp; ring

private lemma boundary_facts {η00 : ℝ} {η0 : Fin 3 → ℝ}
    {E : Matrix (Fin 3) (Fin 3) ℝ} (hE : Eᵀ = E)
    (hnonneg : ∀ k : Fin 3 → ℝ, vec3NormSq k ≤ 1 → 0 ≤ J4 η00 η0 E k)
    {k₀ : Fin 3 → ℝ} (hk₀ : vec3NormSq k₀ = 1) (hJ40 : J4 η00 η0 E k₀ = 0) :
    (∀ u : Fin 3 → ℝ, vec3Dot k₀ u = 0 → vec3Dot (gradJ4 η0 E k₀) u = 0) ∧
    0 ≤ -vec3Dot (gradJ4 η0 E k₀) k₀ ∧
    (∀ u : Fin 3 → ℝ, vec3Dot k₀ u = 0 → 0 ≤ QTan η0 E k₀ u) ∧
    (∀ u : Fin 3 → ℝ, vec3Dot k₀ u = 0 → QTan η0 E k₀ u = 0 → vec3Dot k₀ (E *ᵥ u) = 0) := by
  have hunit_facts : ∀ u : Fin 3 → ℝ, vec3NormSq u = 1 → vec3Dot k₀ u = 0 →
      vec3Dot (gradJ4 η0 E k₀) u = 0 ∧
      0 ≤ QTan η0 E k₀ u ∧
      (QTan η0 E k₀ u = 0 → vec3Dot k₀ (E *ᵥ u) = 0) := by
    intro u hu hku
    have hp : ∀ τ : ℝ, 0 ≤ 2 * τ * (1 + τ ^ 2) * vec3Dot (gradJ4 η0 E k₀) u
        + 4 * τ ^ 2 * QTan η0 E k₀ u - 8 * τ ^ 3 * vec3Dot k₀ (E *ᵥ u)
        + 4 * τ ^ 4 * (vec3Dot k₀ (E *ᵥ k₀) - (1 / 2) * vec3Dot (gradJ4 η0 E k₀) k₀) := by
      intro τ
      rw [← stereoCurve_J4_scaled hE hu hJ40 τ]
      exact mul_nonneg (sq_nonneg _) (hnonneg _ (le_of_eq (stereoCurve_normSq hk₀ hu hku τ)))
    set g := vec3Dot (gradJ4 η0 E k₀) u
    set q := QTan η0 E k₀ u
    set b := vec3Dot k₀ (E *ᵥ u)
    set c4 := vec3Dot k₀ (E *ᵥ k₀) - (1 / 2) * vec3Dot (gradJ4 η0 E k₀) k₀
    have hg0 : g = 0 := by
      by_contra hgne
      have habs : 0 < |g| := abs_pos.mpr hgne
      let M := 4 * |q| + 8 * |b| + 4 * |c4| + 2 * |g| + 1
      have hM : 0 < M := by positivity
      let τ : ℝ := min (1 / 2) (|g| / M)
      have hτ_pos : 0 < τ := lt_min (by norm_num) (div_pos habs hM)
      have hτ_le1 : τ ≤ 1 := le_trans (min_le_left _ _) (by norm_num)
      have hτ_leM : M * τ ≤ |g| := by
        have := (le_div_iff₀ hM).mp (min_le_right (1 / 2) (|g| / M)); linarith
      have hrem : ∀ s : ℝ, |s| = τ →
          |4 * s ^ 2 * q - 8 * s ^ 3 * b + 4 * s ^ 4 * c4 + 2 * s ^ 3 * g| ≤ |g| * τ := by
        intro s hs
        have hs2 : s ^ 2 = τ ^ 2 := by rw [← sq_abs, hs]
        have hs3 : |s ^ 3| = τ ^ 3 := by rw [abs_pow, hs]
        have hs4 : s ^ 4 = τ ^ 4 := by
          have : s ^ 4 = (s ^ 2) ^ 2 := by ring
          rw [this, hs2]; ring
        have hτ3 : τ ^ 3 ≤ τ ^ 2 := by nlinarith only [hτ_pos, hτ_le1, sq_nonneg τ]
        have hτ4 : τ ^ 4 ≤ τ ^ 2 := by nlinarith only [hτ_pos, hτ_le1, hτ3, sq_nonneg τ]
        have h1 : |4 * s ^ 2 * q| ≤ 4 * |q| * τ ^ 2 := by
          rw [abs_mul, abs_mul, abs_of_nonneg (by norm_num), abs_of_nonneg (sq_nonneg s), hs2]
          ring_nf; rfl
        have h2 : |8 * s ^ 3 * b| ≤ 8 * |b| * τ ^ 2 := by
          rw [abs_mul, abs_mul, abs_of_nonneg (by norm_num), hs3]
          nlinarith only [abs_nonneg b, hτ3]
        have h3 : |4 * s ^ 4 * c4| ≤ 4 * |c4| * τ ^ 2 := by
          rw [abs_mul, abs_mul, abs_of_nonneg (by norm_num),
            abs_of_nonneg (by positivity : 0 ≤ s ^ 4), hs4]
          nlinarith only [abs_nonneg c4, hτ4]
        have h4 : |2 * s ^ 3 * g| ≤ 2 * |g| * τ ^ 2 := by
          rw [abs_mul, abs_mul, abs_of_nonneg (by norm_num), hs3]
          nlinarith only [abs_nonneg g, hτ3]
        have htri : |4 * s ^ 2 * q - 8 * s ^ 3 * b + 4 * s ^ 4 * c4 + 2 * s ^ 3 * g| ≤
            |4 * s ^ 2 * q| + |8 * s ^ 3 * b| + |4 * s ^ 4 * c4| + |2 * s ^ 3 * g| := by
          have t1 := abs_add_le (4 * s ^ 2 * q - 8 * s ^ 3 * b + 4 * s ^ 4 * c4) (2 * s ^ 3 * g)
          have t2 := abs_add_le (4 * s ^ 2 * q - 8 * s ^ 3 * b) (4 * s ^ 4 * c4)
          have t3 := abs_sub (4 * s ^ 2 * q) (8 * s ^ 3 * b)
          linarith
        dsimp [M] at hτ_leM
        nlinarith only [htri, h1, h2, h3, h4, hτ_leM, hτ_pos]
      rcases lt_or_gt_of_ne hgne with hlt | hgt
      · have hval := hp τ
        have hr := (abs_le.mp (hrem τ (abs_of_pos hτ_pos))).2
        have hab : |g| = -g := abs_of_neg hlt
        nlinarith
      · have hval := hp (-τ)
        have hr := (abs_le.mp (hrem (-τ) (by rw [abs_neg, abs_of_pos hτ_pos]))).2
        have hab : |g| = g := abs_of_pos hgt
        nlinarith
    have hp2 : ∀ τ : ℝ, τ ≠ 0 → 0 ≤ 4 * q - 8 * τ * b + 4 * τ ^ 2 * c4 := by
      intro τ hτ
      have h1 := hp τ
      rw [hg0] at h1
      have hfac : 2 * τ * (1 + τ ^ 2) * 0 + 4 * τ ^ 2 * q - 8 * τ ^ 3 * b + 4 * τ ^ 4 * c4 =
          τ ^ 2 * (4 * q - 8 * τ * b + 4 * τ ^ 2 * c4) := by ring
      rw [hfac] at h1
      exact nonneg_of_mul_nonneg_right h1 (sq_pos_of_ne_zero hτ)
    have hq_nonneg : 0 ≤ q := by
      by_contra hqneg; push Not at hqneg
      let M := 8 * |b| + 4 * |c4| + 1
      have hM : 0 < M := by positivity
      let τ : ℝ := min 1 ((-2 * q) / M)
      have hτ_pos : 0 < τ := lt_min (by norm_num) (div_pos (by linarith) hM)
      have hτ_le1 : τ ≤ 1 := min_le_left _ _
      have hτ_leM : M * τ ≤ -2 * q := by
        have := (le_div_iff₀ hM).mp (min_le_right 1 ((-2 * q) / M)); linarith
      have h1 := hp2 τ hτ_pos.ne'
      have hb1 : -8 * τ * b ≤ 8 * |b| * τ := by
        have := neg_le_abs b; nlinarith only [this, hτ_pos]
      have hτ2_le : τ ^ 2 ≤ τ := by nlinarith only [hτ_pos, hτ_le1]
      have hc1 : 4 * τ ^ 2 * c4 ≤ 4 * |c4| * τ := by
        have := le_abs_self c4; nlinarith only [this, abs_nonneg c4, hτ2_le, sq_nonneg τ]
      dsimp [M] at hτ_leM
      nlinarith only [h1, hb1, hc1, hτ_leM, hτ_pos, hqneg]
    refine ⟨hg0, hq_nonneg, ?_⟩
    intro hq0
    have hp3 : ∀ τ : ℝ, 0 ≤ (-8 * b) * τ + (4 * c4) * τ ^ 2 := by
      intro τ
      by_cases hτ : τ = 0
      · subst hτ; norm_num
      · have h1 := hp2 τ hτ; rw [hq0] at h1; linarith
    have hb0 := (quad_nonneg_force_linear hp3).1
    linarith
  have hscale : ∀ (u : Fin 3 → ℝ), vec3Dot k₀ u = 0 →
      vec3Dot (gradJ4 η0 E k₀) u = 0 ∧ 0 ≤ QTan η0 E k₀ u ∧
      (QTan η0 E k₀ u = 0 → vec3Dot k₀ (E *ᵥ u) = 0) := by
    intro u hku
    by_cases hu0 : vec3NormSq u = 0
    · have hu : u = 0 := (vec3NormSq_eq_zero_iff u).mp hu0
      subst hu
      refine ⟨by simp [vec3Dot], ?_, ?_⟩
      · simp [QTan, vec3Dot, vec3NormSq]
      · intro _; simp [vec3Dot]
    · have hpos : 0 < vec3NormSq u := lt_of_le_of_ne (vec3NormSq_nonneg u) (Ne.symm hu0)
      let r := Real.sqrt (vec3NormSq u)
      have hr_pos : 0 < r := Real.sqrt_pos.mpr hpos
      have hr_sq : r ^ 2 = vec3NormSq u := Real.sq_sqrt hpos.le
      let u1 : Fin 3 → ℝ := (1 / r) • u
      have hu1_norm : vec3NormSq u1 = 1 := by
        dsimp [u1]; rw [vec3NormSq_smul]; field_simp; linarith
      have hu1_perp : vec3Dot k₀ u1 = 0 := by
        dsimp [u1]; rw [vec3Dot_smul_right, hku, mul_zero]
      obtain ⟨hg1, hq1, hb1⟩ := hunit_facts u1 hu1_norm hu1_perp
      have hgeq : vec3Dot (gradJ4 η0 E k₀) u1 = (1 / r) * vec3Dot (gradJ4 η0 E k₀) u := by
        dsimp [u1]; rw [vec3Dot_smul_right]
      have hqeq : QTan η0 E k₀ u1 = (1 / r) ^ 2 * QTan η0 E k₀ u := by
        dsimp [u1, QTan]; rw [mulVec_smul3, vec3Dot_smul_left, vec3Dot_smul_right, vec3NormSq_smul]
        ring
      have hbeq : vec3Dot k₀ (E *ᵥ u1) = (1 / r) * vec3Dot k₀ (E *ᵥ u) := by
        dsimp [u1]; rw [mulVec_smul3, vec3Dot_smul_right]
      refine ⟨?_, ?_, ?_⟩
      · rw [hgeq] at hg1; exact (mul_eq_zero.mp hg1).resolve_left (by positivity)
      · rw [hqeq] at hq1; exact nonneg_of_mul_nonneg_right hq1 (by positivity)
      · intro hqu0
        have hq10 : QTan η0 E k₀ u1 = 0 := by rw [hqeq, hqu0, mul_zero]
        have := hb1 hq10; rw [hbeq] at this
        exact (mul_eq_zero.mp this).resolve_left (by positivity)
  have halpha : 0 ≤ -vec3Dot (gradJ4 η0 E k₀) k₀ := by
    have hinw : ∀ r : ℝ, 0 < r → r ≤ 2 →
        0 ≤ (-vec3Dot (gradJ4 η0 E k₀) k₀) * r + vec3Dot k₀ (E *ᵥ k₀) * r ^ 2 := by
      intro r hr0 hr2
      have hball : vec3NormSq (k₀ + (-r) • k₀) ≤ 1 := by
        rw [vec3NormSq_add, vec3Dot_smul_right, vec3NormSq_smul, vec3Dot_self, hk₀]; nlinarith
      have h4 := hnonneg (k₀ + (-r) • k₀) hball
      rw [J4_taylor hE, hJ40, zero_add, vec3Dot_smul_right, mulVec_smul3, vec3Dot_smul_left,
        vec3Dot_smul_right] at h4
      linarith
    by_contra hneg; push Not at hneg
    set a := -vec3Dot (gradJ4 η0 E k₀) k₀
    set c := vec3Dot k₀ (E *ᵥ k₀)
    let r : ℝ := min 1 ((-a) / (2 * (|c| + 1)))
    have hr_pos : 0 < r := lt_min (by norm_num) (div_pos (by linarith) (by positivity))
    have hr_le2 : r ≤ 2 := le_trans (min_le_left _ _) (by norm_num)
    have h1 := hinw r hr_pos hr_le2
    have hr_le : (|c| + 1) * r ≤ -a / 2 := by
      have := (le_div_iff₀ (by positivity : (0 : ℝ) < 2 * (|c| + 1))).mp
        (min_le_right 1 ((-a) / (2 * (|c| + 1))))
      linarith
    have hc_le : c * r ^ 2 ≤ |c| * r ^ 2 := by nlinarith [le_abs_self c, sq_nonneg r]
    nlinarith [sq_nonneg r]
  exact ⟨fun u hu => (hscale u hu).1, halpha, fun u hu => (hscale u hu).2.1,
    fun u hu hq => (hscale u hu).2.2 hq⟩

/-- Elementary 2D PSD quadratic-form domination. -/
private lemma psd_2d_domination {A B C s₁ s₂ : ℝ}
    (hpsd : ∀ x y : ℝ, 0 ≤ A * x ^ 2 + 2 * B * x * y + C * y ^ 2)
    (hker : ∀ x y : ℝ, A * x ^ 2 + 2 * B * x * y + C * y ^ 2 = 0 → s₁ * x + s₂ * y = 0) :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ x y : ℝ,
      (s₁ * x + s₂ * y) ^ 2 ≤ K * (A * x ^ 2 + 2 * B * x * y + C * y ^ 2) := by
  have hA : 0 ≤ A := by have := hpsd 1 0; linarith
  have hC : 0 ≤ C := by have := hpsd 0 1; linarith
  have hdet : B ^ 2 ≤ A * C := by
    by_cases hC0 : C = 0
    · have hB0 : B = 0 := by
        have hlin : ∀ t : ℝ, 0 ≤ (2 * B) * t + A * t ^ 2 := fun t => by
          have := hpsd t 1; rw [hC0] at this; linarith
        linarith [(quad_nonneg_force_linear hlin).1]
      rw [hB0, hC0]; norm_num
    · have hCpos : 0 < C := lt_of_le_of_ne hC (Ne.symm hC0)
      have := hpsd C (-B)
      nlinarith
  by_cases hposdet : 0 < A * C - B ^ 2
  · have hApC : 0 < A + C := by nlinarith
    let δ : ℝ := (A * C - B ^ 2) / (A + C)
    have hδ_pos : 0 < δ := div_pos hposdet hApC
    refine ⟨(s₁ ^ 2 + s₂ ^ 2) / δ, by positivity, ?_⟩
    intro x y
    have hlow : δ * (x ^ 2 + y ^ 2) ≤ A * x ^ 2 + 2 * B * x * y + C * y ^ 2 := by
      have hmul : (A + C) * (A * x ^ 2 + 2 * B * x * y + C * y ^ 2) -
          (A * C - B ^ 2) * (x ^ 2 + y ^ 2) = (A * x + B * y) ^ 2 + (B * x + C * y) ^ 2 := by ring
      have hnn : 0 ≤ (A * x + B * y) ^ 2 + (B * x + C * y) ^ 2 := by positivity
      have hdiv : (A * C - B ^ 2) * (x ^ 2 + y ^ 2) ≤
          (A + C) * (A * x ^ 2 + 2 * B * x * y + C * y ^ 2) := by linarith
      dsimp [δ]
      rw [div_mul_eq_mul_div, div_le_iff₀ hApC]; linarith
    have hcs : (s₁ * x + s₂ * y) ^ 2 ≤ (s₁ ^ 2 + s₂ ^ 2) * (x ^ 2 + y ^ 2) := by
      nlinarith [sq_nonneg (s₁ * y - s₂ * x)]
    have hstep : (s₁ ^ 2 + s₂ ^ 2) / δ * (δ * (x ^ 2 + y ^ 2)) =
        (s₁ ^ 2 + s₂ ^ 2) * (x ^ 2 + y ^ 2) := by field_simp
    have hmon : (s₁ ^ 2 + s₂ ^ 2) / δ * (δ * (x ^ 2 + y ^ 2)) ≤
        (s₁ ^ 2 + s₂ ^ 2) / δ * (A * x ^ 2 + 2 * B * x * y + C * y ^ 2) :=
      mul_le_mul_of_nonneg_left hlow (by positivity)
    linarith
  · have hdet_eq : A * C = B ^ 2 := by linarith
    by_cases hCpos : 0 < C
    · have hnull : s₁ * C + s₂ * (-B) = 0 := by apply hker C (-B); nlinarith
      refine ⟨s₂ ^ 2 / C, by positivity, ?_⟩
      intro x y
      have hid : C * (s₁ * x + s₂ * y) = s₂ * (B * x + C * y) := by linear_combination x * hnull
      have hq : C * (A * x ^ 2 + 2 * B * x * y + C * y ^ 2) = (B * x + C * y) ^ 2 := by
        linear_combination x ^ 2 * hdet_eq
      have hC2 : C ^ 2 * (s₁ * x + s₂ * y) ^ 2 = s₂ ^ 2 * C * (A * x ^ 2 + 2 * B * x * y + C * y ^ 2) := by
        calc C ^ 2 * (s₁ * x + s₂ * y) ^ 2 = (C * (s₁ * x + s₂ * y)) ^ 2 := by ring
          _ = (s₂ * (B * x + C * y)) ^ 2 := by rw [hid]
          _ = s₂ ^ 2 * (B * x + C * y) ^ 2 := by ring
          _ = s₂ ^ 2 * (C * (A * x ^ 2 + 2 * B * x * y + C * y ^ 2)) := by rw [hq]
          _ = s₂ ^ 2 * C * (A * x ^ 2 + 2 * B * x * y + C * y ^ 2) := by ring
      have heq : (s₁ * x + s₂ * y) ^ 2 = s₂ ^ 2 / C * (A * x ^ 2 + 2 * B * x * y + C * y ^ 2) := by
        have hCne : C ≠ 0 := hCpos.ne'
        field_simp; nlinarith
      linarith
    · have hC0 : C = 0 := by linarith
      have hB0 : B = 0 := by nlinarith
      have hs2 : s₂ = 0 := by
        have := hker 0 1 (by rw [hC0, hB0]; ring); linarith
      by_cases hApos : 0 < A
      · refine ⟨s₁ ^ 2 / A, by positivity, ?_⟩
        intro x y; rw [hC0, hB0, hs2]
        have : (s₁ * x + 0 * y) ^ 2 = s₁ ^ 2 / A * (A * x ^ 2 + 2 * 0 * x * y + 0 * y ^ 2) := by
          field_simp; ring
        linarith
      · have hA0 : A = 0 := by linarith
        have hs1 : s₁ = 0 := by
          have := hker 1 0 (by rw [hA0, hB0, hC0]; ring); linarith
        refine ⟨0, le_refl 0, ?_⟩
        intro x y; rw [hA0, hB0, hC0, hs1, hs2]; norm_num

/-- Elementary 3D PSD symmetric-matrix domination (zero spectral-theory imports). -/
private lemma psd_3d_domination {E : Matrix (Fin 3) (Fin 3) ℝ} (hE : Eᵀ = E)
    {ξ : Fin 3 → ℝ}
    (hpsd : ∀ h : Fin 3 → ℝ, 0 ≤ vec3Dot h (E *ᵥ h))
    (hker : ∀ h : Fin 3 → ℝ, vec3Dot h (E *ᵥ h) = 0 → vec3Dot ξ h = 0) :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ h : Fin 3 → ℝ, (vec3Dot ξ h) ^ 2 ≤ K * vec3Dot h (E *ᵥ h) := by
  have hker_mulVec : ∀ k : Fin 3 → ℝ, vec3Dot k (E *ᵥ k) = 0 → ∀ v, vec3Dot v (E *ᵥ k) = 0 := by
    intro k hk v
    have hq : ∀ t : ℝ, 0 ≤ (2 * vec3Dot v (E *ᵥ k)) * t + vec3Dot v (E *ᵥ v) * t ^ 2 := by
      intro t
      have h1 := hpsd (k + t • v)
      rw [mulVec_add3, mulVec_smul3, vec3Dot_add_left, vec3Dot_add_right, vec3Dot_add_right,
        vec3Dot_smul_left, vec3Dot_smul_right, vec3Dot_smul_left, vec3Dot_smul_right,
        hk, vec3Dot_symm_mulVec hE k v] at h1
      linarith
    linarith [(quad_nonneg_force_linear hq).1]
  by_cases hpd : ∀ u : Fin 3 → ℝ, vec3NormSq u = 1 → 0 < vec3Dot u (E *ᵥ u)
  · have hne : ({u : Fin 3 → ℝ | vec3NormSq u = 1}).Nonempty :=
      ⟨![1, 0, 0], by simp [vec3NormSq, vec3Dot]⟩
    obtain ⟨u₀, hu₀, hmin⟩ := isCompact_S2.exists_isMinOn hne (continuous_quad3 E).continuousOn
    set μ := vec3Dot u₀ (E *ᵥ u₀)
    have hμ : 0 < μ := hpd u₀ hu₀
    refine ⟨vec3NormSq ξ / μ, div_nonneg (vec3NormSq_nonneg ξ) hμ.le, ?_⟩
    intro h
    by_cases hh0 : vec3NormSq h = 0
    · have hh : h = 0 := (vec3NormSq_eq_zero_iff h).mp hh0
      subst hh; simp [vec3Dot]
    · have hpos : 0 < vec3NormSq h := lt_of_le_of_ne (vec3NormSq_nonneg h) (Ne.symm hh0)
      let r := Real.sqrt (vec3NormSq h)
      have hr_pos : 0 < r := Real.sqrt_pos.mpr hpos
      have hr_sq : r ^ 2 = vec3NormSq h := Real.sq_sqrt hpos.le
      let u : Fin 3 → ℝ := (1 / r) • h
      have hu : vec3NormSq u = 1 := by dsimp [u]; rw [vec3NormSq_smul]; field_simp; linarith
      have hμ_le : μ ≤ vec3Dot u (E *ᵥ u) := hmin hu
      have hquad : μ * vec3NormSq h ≤ vec3Dot h (E *ᵥ h) := by
        have hEq : vec3Dot u (E *ᵥ u) = vec3Dot h (E *ᵥ h) / vec3NormSq h := by
          dsimp [u]; rw [mulVec_smul3, vec3Dot_smul_left, vec3Dot_smul_right]
          have : (1 / r) * ((1 / r) * vec3Dot h (E *ᵥ h)) = vec3Dot h (E *ᵥ h) / r ^ 2 := by ring
          rw [this, hr_sq]
        rw [hEq] at hμ_le
        exact (le_div_iff₀ hpos).mp hμ_le
      have hcs := vec3Dot_cauchy_sq ξ h
      have hstep : vec3NormSq ξ / μ * (μ * vec3NormSq h) = vec3NormSq ξ * vec3NormSq h := by
        field_simp
      have hmon := mul_le_mul_of_nonneg_left hquad (div_nonneg (vec3NormSq_nonneg ξ) hμ.le)
      linarith
  · push Not at hpd
    obtain ⟨k₁, hk₁_norm, hk₁_le⟩ := hpd
    have hk₁_zero : vec3Dot k₁ (E *ᵥ k₁) = 0 := le_antisymm hk₁_le (hpsd k₁)
    obtain ⟨u₂, hu₂, hk₁₂⟩ := exists_unit_perp k₁ hk₁_norm
    obtain ⟨hu₃, hk₁₃, h₂₃⟩ := cross_orthonormal hk₁_norm hu₂ hk₁₂
    set u₃ := vec3Cross k₁ u₂
    have hEk₁ : ∀ v, vec3Dot v (E *ᵥ k₁) = 0 := hker_mulVec k₁ hk₁_zero
    have hξk₁ : vec3Dot ξ k₁ = 0 := hker k₁ hk₁_zero
    set A := vec3Dot u₂ (E *ᵥ u₂)
    set B := vec3Dot u₂ (E *ᵥ u₃)
    set C := vec3Dot u₃ (E *ᵥ u₃)
    set s₁ := vec3Dot ξ u₂
    set s₂ := vec3Dot ξ u₃
    have hform : ∀ h : Fin 3 → ℝ,
        vec3Dot h (E *ᵥ h) =
          A * (vec3Dot u₂ h) ^ 2 + 2 * B * (vec3Dot u₂ h) * (vec3Dot u₃ h) + C * (vec3Dot u₃ h) ^ 2 ∧
        vec3Dot ξ h = s₁ * vec3Dot u₂ h + s₂ * vec3Dot u₃ h := by
      intro h
      have hexp := orthonormal_expand hk₁_norm hu₂ hu₃ hk₁₂ hk₁₃ h₂₃ h
      have hsym₂₃ := vec3Dot_symm_mulVec hE u₃ u₂
      have hsym₁₂ := vec3Dot_symm_mulVec hE k₁ u₂
      have hsym₁₃ := vec3Dot_symm_mulVec hE k₁ u₃
      have h12 : vec3Dot k₁ (E *ᵥ u₂) = 0 := by rw [hsym₁₂]; exact hEk₁ u₂
      have h13 : vec3Dot k₁ (E *ᵥ u₃) = 0 := by rw [hsym₁₃]; exact hEk₁ u₃
      have h21 : vec3Dot u₂ (E *ᵥ k₁) = 0 := hEk₁ u₂
      have h31 : vec3Dot u₃ (E *ᵥ k₁) = 0 := hEk₁ u₃
      constructor
      · conv_lhs => rw [hexp]
        simp only [mulVec_add3, mulVec_smul3, vec3Dot_add_left, vec3Dot_add_right,
          vec3Dot_smul_left, vec3Dot_smul_right, hk₁_zero, h12, h13, h21, h31, hsym₂₃]
        dsimp [A, B, C]; ring
      · conv_lhs => rw [hexp]
        simp only [vec3Dot_add_right, vec3Dot_smul_right, hξk₁]
        dsimp [s₁, s₂]; ring
    have h2d_psd : ∀ x y : ℝ, 0 ≤ A * x ^ 2 + 2 * B * x * y + C * y ^ 2 := by
      intro x y
      let h := x • u₂ + y • u₃
      have hx : vec3Dot u₂ h = x := by
        dsimp [h]; rw [vec3Dot_add_right, vec3Dot_smul_right, vec3Dot_smul_right,
          vec3Dot_self, hu₂, h₂₃]; ring
      have hy : vec3Dot u₃ h = y := by
        dsimp [h]; rw [vec3Dot_add_right, vec3Dot_smul_right, vec3Dot_smul_right,
          vec3Dot_comm u₃ u₂, h₂₃, vec3Dot_self, hu₃]; ring
      have := hpsd h; rw [(hform h).1, hx, hy] at this; exact this
    have h2d_ker : ∀ x y : ℝ, A * x ^ 2 + 2 * B * x * y + C * y ^ 2 = 0 → s₁ * x + s₂ * y = 0 := by
      intro x y hxy
      let h := x • u₂ + y • u₃
      have hx : vec3Dot u₂ h = x := by
        dsimp [h]; rw [vec3Dot_add_right, vec3Dot_smul_right, vec3Dot_smul_right,
          vec3Dot_self, hu₂, h₂₃]; ring
      have hy : vec3Dot u₃ h = y := by
        dsimp [h]; rw [vec3Dot_add_right, vec3Dot_smul_right, vec3Dot_smul_right,
          vec3Dot_comm u₃ u₂, h₂₃, vec3Dot_self, hu₃]; ring
      have h0 : vec3Dot h (E *ᵥ h) = 0 := by rw [(hform h).1, hx, hy]; exact hxy
      have := hker h h0; rw [(hform h).2, hx, hy] at this; exact this
    obtain ⟨K, hK, hdom⟩ := psd_2d_domination h2d_psd h2d_ker
    refine ⟨K, hK, fun h => ?_⟩
    rw [(hform h).1, (hform h).2]
    exact hdom (vec3Dot u₂ h) (vec3Dot u₃ h)

private lemma projMat_mulVec (k v : Fin 3 → ℝ) : projMat k *ᵥ v = projPerp k v := by
  ext i
  simp only [projMat, projPerp, Matrix.mulVec, dotProduct, Matrix.of_apply, vec3Dot,
    Fin.sum_univ_three]
  fin_cases i <;> simp <;> ring

private lemma projPerp_self {k : Fin 3 → ℝ} (hk : vec3NormSq k = 1) : projPerp k k = 0 := by
  ext i; unfold projPerp; rw [vec3Dot_self, hk]; simp

private lemma projPerp_perp {k u : Fin 3 → ℝ} (hku : vec3Dot k u = 0) : projPerp k u = u := by
  ext i; unfold projPerp; rw [hku]; simp

private lemma projPerp_dot_self {k v : Fin 3 → ℝ} (hk : vec3NormSq k = 1) :
    vec3Dot k (projPerp k v) = 0 := by
  simp only [projPerp, vec3Dot, vec3NormSq] at hk ⊢
  linear_combination -(k 0 * v 0 + k 1 * v 1 + k 2 * v 2) * hk

private lemma tanOp_mulVec {η0 : Fin 3 → ℝ} {E : Matrix (Fin 3) (Fin 3) ℝ} (k v : Fin 3 → ℝ) :
    tanOp η0 E k *ᵥ v =
      projPerp k (E *ᵥ projPerp k v) + (-(1 / 2) * vec3Dot (gradJ4 η0 E k) k) • projPerp k v := by
  unfold tanOp
  rw [Matrix.add_mulVec, Matrix.mul_assoc, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec,
    Matrix.smul_mulVec, projMat_mulVec, projMat_mulVec]

private lemma tanOp_quad_perp {η0 : Fin 3 → ℝ} {E : Matrix (Fin 3) (Fin 3) ℝ}
    {k u : Fin 3 → ℝ} (hku : vec3Dot k u = 0) :
    vec3Dot u (tanOp η0 E k *ᵥ u) = QTan η0 E k u := by
  rw [tanOp_mulVec, projPerp_perp hku, vec3Dot_add_right, vec3Dot_smul_right]
  have hp : vec3Dot u (projPerp k (E *ᵥ u)) = vec3Dot u (E *ᵥ u) := by
    simp only [projPerp, vec3Dot] at hku ⊢
    linear_combination -(k 0 * (E *ᵥ u) 0 + k 1 * (E *ᵥ u) 1 + k 2 * (E *ᵥ u) 2) * hku
  rw [hp]; unfold QTan vec3NormSq; ring

private lemma tanOp_basis_invariants {η0 : Fin 3 → ℝ} {E : Matrix (Fin 3) (Fin 3) ℝ} (hE : Eᵀ = E)
    {k e₂ e₃ : Fin 3 → ℝ}
    (hk : vec3NormSq k = 1) (h2 : vec3NormSq e₂ = 1) (h3 : vec3NormSq e₃ = 1)
    (hk2 : vec3Dot k e₂ = 0) (hk3 : vec3Dot k e₃ = 0) (h23 : vec3Dot e₂ e₃ = 0) :
    let T := tanOp η0 E k
    let a := QTan η0 E k e₂
    let b := vec3Dot e₂ (E *ᵥ e₃)
    let d := QTan η0 E k e₃
    tanTrace η0 E k = a + d ∧
    tanDet2 η0 E k = a * d - b ^ 2 ∧
    T *ᵥ e₂ = a • e₂ + b • e₃ ∧
    T *ᵥ e₃ = b • e₂ + d • e₃ := by
  intro T a b d
  have hTk : T *ᵥ k = 0 := by
    dsimp [T]; rw [tanOp_mulVec, projPerp_self hk, Matrix.mulVec_zero, smul_zero, add_zero]
    ext i; simp [projPerp, vec3Dot]
  have hTe2_dot_k : vec3Dot k (T *ᵥ e₂) = 0 := by
    dsimp [T]; rw [tanOp_mulVec, vec3Dot_add_right, vec3Dot_smul_right,
      projPerp_dot_self hk, projPerp_perp hk2, hk2]; ring
  have hTe3_dot_k : vec3Dot k (T *ᵥ e₃) = 0 := by
    dsimp [T]; rw [tanOp_mulVec, vec3Dot_add_right, vec3Dot_smul_right,
      projPerp_dot_self hk, projPerp_perp hk3, hk3]; ring
  have hTe2_dot_2 : vec3Dot e₂ (T *ᵥ e₂) = a := tanOp_quad_perp hk2
  have hTe3_dot_3 : vec3Dot e₃ (T *ᵥ e₃) = d := tanOp_quad_perp hk3
  have hTe2_dot_3 : vec3Dot e₃ (T *ᵥ e₂) = b := by
    dsimp [T, b]; rw [tanOp_mulVec, projPerp_perp hk2, vec3Dot_add_right, vec3Dot_smul_right,
      vec3Dot_comm e₃ e₂, h23, mul_zero, add_zero]
    have hp : vec3Dot e₃ (projPerp k (E *ᵥ e₂)) = vec3Dot e₃ (E *ᵥ e₂) := by
      simp only [projPerp, vec3Dot] at hk3 ⊢
      linear_combination -(k 0 * (E *ᵥ e₂) 0 + k 1 * (E *ᵥ e₂) 1 + k 2 * (E *ᵥ e₂) 2) * hk3
    rw [hp, vec3Dot_symm_mulVec hE e₃ e₂]
  have hTe3_dot_2 : vec3Dot e₂ (T *ᵥ e₃) = b := by
    dsimp [T, b]; rw [tanOp_mulVec, projPerp_perp hk3, vec3Dot_add_right, vec3Dot_smul_right,
      h23, mul_zero, add_zero]
    have hp : vec3Dot e₂ (projPerp k (E *ᵥ e₃)) = vec3Dot e₂ (E *ᵥ e₃) := by
      simp only [projPerp, vec3Dot] at hk2 ⊢
      linear_combination -(k 0 * (E *ᵥ e₃) 0 + k 1 * (E *ᵥ e₃) 1 + k 2 * (E *ᵥ e₃) 2) * hk2
    rw [hp]
  have hTe2 : T *ᵥ e₂ = a • e₂ + b • e₃ := by
    have := orthonormal_expand hk h2 h3 hk2 hk3 h23 (T *ᵥ e₂)
    rw [hTe2_dot_k, hTe2_dot_2, hTe2_dot_3, zero_smul, zero_add] at this
    exact this
  have hTe3 : T *ᵥ e₃ = b • e₂ + d • e₃ := by
    have := orthonormal_expand hk h2 h3 hk2 hk3 h23 (T *ᵥ e₃)
    rw [hTe3_dot_k, hTe3_dot_2, hTe3_dot_3, zero_smul, zero_add] at this
    exact this
  let Q : Matrix (Fin 3) (Fin 3) ℝ := Matrix.of ![k, e₂, e₃]
  have hQQt : Q * Qᵀ = 1 := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp only [Q, Matrix.mul_apply, Matrix.transpose_apply, Matrix.of_apply, Matrix.one_apply,
        Fin.sum_univ_three, Matrix.cons_val, Fin.isValue, Fin.zero_eta, Fin.mk_one,
        Fin.reduceFinMk, Fin.reduceEq, ite_true, ite_false] <;>
      simp only [vec3NormSq, vec3Dot] at hk h2 h3 hk2 hk3 h23 <;> linarith
  have hQtQ : Qᵀ * Q = 1 := mul_eq_one_comm.mp hQQt
  have htr_sim : ∀ M : Matrix (Fin 3) (Fin 3) ℝ, Matrix.trace M = Matrix.trace (Q * M * Qᵀ) := by
    intro M
    calc Matrix.trace M = Matrix.trace (1 * M) := by rw [Matrix.one_mul]
      _ = Matrix.trace ((Qᵀ * Q) * M) := by rw [hQtQ]
      _ = Matrix.trace (Qᵀ * (Q * M)) := by rw [Matrix.mul_assoc]
      _ = Matrix.trace ((Q * M) * Qᵀ) := Matrix.trace_mul_comm _ _
  have hQ_T_Qt : Q * T * Qᵀ = !![0, 0, 0; 0, a, b; 0, b, d] := by
    have hmul_row : ∀ (v w : Fin 3 → ℝ),
        (∑ r : Fin 3, v r * (T *ᵥ w) r) = vec3Dot v (T *ᵥ w) := fun v w => by
      simp only [Fin.sum_univ_three, vec3Dot]
    have hent : ∀ i j : Fin 3, (Q * T * Qᵀ) i j = vec3Dot (Q i) (T *ᵥ (Q j)) := fun i j => by
      rw [Matrix.mul_assoc, Matrix.mul_apply]
      have hcol : ∀ r, (T * Qᵀ) r j = (T *ᵥ (Q j)) r := fun r => by
        simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.mulVec, dotProduct]
      simp_rw [hcol, hmul_row]
    have hz : ∀ v : Fin 3 → ℝ, vec3Dot v 0 = 0 := fun v => by simp [vec3Dot]
    have hQ0 : Q 0 = k := rfl
    have hQ1 : Q 1 = e₂ := rfl
    have hQ2 : Q 2 = e₃ := rfl
    ext i j
    fin_cases i <;> fin_cases j <;> rw [hent] <;>
      simp [hQ0, hQ1, hQ2, hTk, hz, hTe2_dot_k, hTe3_dot_k, hTe2_dot_2, hTe2_dot_3,
        hTe3_dot_2, hTe3_dot_3]
  have htrT : tanTrace η0 E k = a + d := by
    unfold tanTrace; change Matrix.trace T = a + d
    rw [htr_sim T, hQ_T_Qt]
    simp [Matrix.trace, Matrix.diag, Fin.sum_univ_three]
  have htrT2 : Matrix.trace (T * T) = a ^ 2 + 2 * b ^ 2 + d ^ 2 := by
    have hsim2 : Q * (T * T) * Qᵀ = (Q * T * Qᵀ) * (Q * T * Qᵀ) := by
      calc Q * (T * T) * Qᵀ = Q * (T * (1 * T)) * Qᵀ := by rw [Matrix.one_mul]
        _ = Q * (T * ((Qᵀ * Q) * T)) * Qᵀ := by rw [hQtQ]
        _ = (Q * T * Qᵀ) * (Q * T * Qᵀ) := by simp only [Matrix.mul_assoc]
    rw [htr_sim (T * T), hsim2, hQ_T_Qt]
    simp [Matrix.trace, Matrix.diag, Matrix.mul_apply, Fin.sum_univ_three]
    ring
  have hdet2 : tanDet2 η0 E k = a * d - b ^ 2 := by
    unfold tanDet2; rw [htrT]; change (1 / 2) * ((a + d) ^ 2 - Matrix.trace (T * T)) = a * d - b ^ 2
    rw [htrT2]; ring
  exact ⟨htrT, hdet2, hTe2, hTe3⟩

/-- Extracted helper: degenerate tangential curvature subcase at boundary zero `k₀ ∈ S²`. -/
private lemma local_bound_boundary_deg {ξ0 η00 : ℝ} {ξ η0 : Fin 3 → ℝ}
    {E : Matrix (Fin 3) (Fin 3) ℝ} (hEsymm : Eᵀ = E)
    (hC : ConditionC ξ0 ξ η00 η0 E)
    (hD : ∀ k u : Fin 3 → ℝ, vec3NormSq k = 1 → J4 η00 η0 E k = 0 → J2 ξ0 ξ k = 0 →
      vec3Dot k u = 0 → QTan η0 E k u = 0 → vec3Dot ξ u = 0)
    {k₀ u₂ : Fin 3 → ℝ} (hbd : vec3NormSq k₀ = 1)
    (h40 : J4 η00 η0 E k₀ = 0) (h20 : J2 ξ0 ξ k₀ = 0)
    (hk₂ : vec3Dot k₀ u₂ = 0) (hu₂ : vec3NormSq u₂ = 1) (hQ₂ : QTan η0 E k₀ u₂ = 0) :
    ∃ c_glob : ℝ, 0 ≤ c_glob ∧ ∀ k : Fin 3 → ℝ, vec3NormSq k ≤ 1 →
      J2 ξ0 ξ k < 0 → (J2 ξ0 ξ k) ^ 2 ≤ 4 * c_glob * J4 η00 η0 E k := by
  obtain ⟨hbf1, halpha, hbf3, hbf4⟩ :=
    boundary_facts hEsymm (fun k hk => (hC k hk).1) hbd h40
  set α := -vec3Dot (gradJ4 η0 E k₀) k₀
  let u₃ := vec3Cross k₀ u₂
  obtain ⟨hu₃, hk₃, h₂₃⟩ := cross_orthonormal hbd hu₂ hk₂
  have hg₂ : vec3Dot (gradJ4 η0 E k₀) u₂ = 0 := hbf1 u₂ hk₂
  have hg₃ : vec3Dot (gradJ4 η0 E k₀) u₃ = 0 := hbf1 u₃ hk₃
  have hEk₂ : vec3Dot k₀ (E *ᵥ u₂) = 0 := hbf4 u₂ hk₂ hQ₂
  have hE₂₃ : vec3Dot u₂ (E *ᵥ u₃) = 0 := by
    have hq : ∀ t : ℝ, 0 ≤ (2 * vec3Dot u₂ (E *ᵥ u₃)) * t + QTan η0 E k₀ u₃ * t ^ 2 := by
      intro t
      have hperp : vec3Dot k₀ (u₂ + t • u₃) = 0 := by
        rw [vec3Dot_add_right, vec3Dot_smul_right, hk₂, hk₃]; ring
      have hnn := hbf3 (u₂ + t • u₃) hperp
      unfold QTan at hnn hQ₂ ⊢
      rw [mulVec_add3, mulVec_smul3, vec3Dot_add_left, vec3Dot_add_right,
        vec3Dot_add_right, vec3Dot_smul_left, vec3Dot_smul_right, vec3Dot_smul_left,
        vec3Dot_smul_right, vec3NormSq_add, vec3Dot_smul_right, vec3NormSq_smul,
        h₂₃, vec3Dot_symm_mulVec hEsymm u₃ u₂] at hnn
      linarith
    linarith [(quad_nonneg_force_linear hq).1]
  have hξ₂ : vec3Dot ξ u₂ = 0 := hD k₀ u₂ hbd h40 h20 hk₂ hQ₂
  set A := vec3Dot k₀ (E *ᵥ k₀) + α / 2
  set B := -vec3Dot k₀ (E *ᵥ u₃)
  set C := vec3Dot u₃ (E *ᵥ u₃) + α / 2
  set s₁ := -vec3Dot ξ k₀
  set s₃ := vec3Dot ξ u₃
  have hJ4_id : ∀ k : Fin 3 → ℝ,
      J4 η00 η0 E k = (α / 2) * (1 - vec3NormSq k) +
        (A * (1 - vec3Dot k₀ k) ^ 2 + 2 * B * (1 - vec3Dot k₀ k) * vec3Dot u₃ k +
          C * (vec3Dot u₃ k) ^ 2) := by
    intro k
    set c₂ := vec3Dot u₂ k
    set r := 1 - vec3Dot k₀ k
    set c₃ := vec3Dot u₃ k
    have hhexp : k = k₀ + ((-r) • k₀ + c₂ • u₂ + c₃ • u₃) := by
      have hexp := orthonormal_expand hbd hu₂ hu₃ hk₂ hk₃ h₂₃ k
      ext i; have hi := congr_fun hexp i
      simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, r, c₂, c₃] at hi ⊢; linarith
    have hnorm := orthonormal_normSq hbd hu₂ hu₃ hk₂ hk₃ h₂₃ k
    have hs : 1 - vec3NormSq k = 2 * r - r ^ 2 - c₂ ^ 2 - c₃ ^ 2 := by
      rw [hnorm]; dsimp [r, c₂, c₃]; ring
    have hE22 : vec3Dot u₂ (E *ᵥ u₂) = -(α / 2) := by
      unfold QTan at hQ₂; rw [hu₂] at hQ₂; dsimp [α]; linarith
    have hsym₁₂ := vec3Dot_symm_mulVec hEsymm u₂ k₀
    have hsym₁₃ := vec3Dot_symm_mulVec hEsymm u₃ k₀
    have hsym₂₃ := vec3Dot_symm_mulVec hEsymm u₃ u₂
    conv_lhs => rw [hhexp]
    rw [J4_taylor hEsymm, h40, zero_add]
    simp only [mulVec_add3, mulVec_smul3, vec3Dot_add_left, vec3Dot_add_right,
      vec3Dot_smul_left, vec3Dot_smul_right, hg₂, hg₃, hE22, hE₂₃, hEk₂, hsym₁₂, hsym₁₃, hsym₂₃]
    rw [hs]; dsimp [α, A, B, C, r, c₃]; ring
  have hJ2_id : ∀ k : Fin 3 → ℝ,
      J2 ξ0 ξ k = s₁ * (1 - vec3Dot k₀ k) + s₃ * vec3Dot u₃ k := fun k => by
    have hhexp : k = k₀ + ((-(1 - vec3Dot k₀ k)) • k₀ + vec3Dot u₂ k • u₂ + vec3Dot u₃ k • u₃) := by
      have hexp := orthonormal_expand hbd hu₂ hu₃ hk₂ hk₃ h₂₃ k
      ext i; have hi := congr_fun hexp i
      simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul] at hi ⊢; linarith
    conv_lhs => rw [hhexp]
    rw [J2_shift, h20, zero_add, vec3Dot_add_right, vec3Dot_add_right,
      vec3Dot_smul_right, vec3Dot_smul_right, vec3Dot_smul_right, hξ₂]
    dsimp [s₁, s₃]; ring
  have hM_psd : ∀ x y : ℝ, 0 ≤ A * x ^ 2 + 2 * B * x * y + C * y ^ 2 := by
    have hpos_x : ∀ x y : ℝ, 0 < x → 0 ≤ A * x ^ 2 + 2 * B * x * y + C * y ^ 2 := by
      intro x y hx
      let t : ℝ := x / (x ^ 2 + y ^ 2)
      have ht_pos : 0 < t := div_pos hx (by positivity)
      have hrad : 0 ≤ 2 * (t * x) - (t * x) ^ 2 - (t * y) ^ 2 := by
        have h1 : 2 * (t * x) - (t * x) ^ 2 - (t * y) ^ 2 = x ^ 2 / (x ^ 2 + y ^ 2) := by
          dsimp [t]; field_simp; ring
        rw [h1]; positivity
      let c₂ := Real.sqrt (2 * (t * x) - (t * x) ^ 2 - (t * y) ^ 2)
      let k := (1 - t * x) • k₀ + c₂ • u₂ + (t * y) • u₃
      have hk_dots : vec3Dot k₀ k = 1 - t * x ∧ vec3Dot u₂ k = c₂ ∧ vec3Dot u₃ k = t * y := by
        refine ⟨?_, ?_, ?_⟩
        · dsimp [k]; rw [vec3Dot_add_right, vec3Dot_add_right, vec3Dot_smul_right,
            vec3Dot_smul_right, vec3Dot_smul_right, vec3Dot_self, hbd, hk₂, hk₃]; ring
        · dsimp [k]; rw [vec3Dot_add_right, vec3Dot_add_right, vec3Dot_smul_right,
            vec3Dot_smul_right, vec3Dot_smul_right, vec3Dot_comm u₂ k₀, hk₂,
            vec3Dot_self, hu₂, h₂₃]; ring
        · dsimp [k]; rw [vec3Dot_add_right, vec3Dot_add_right, vec3Dot_smul_right,
            vec3Dot_smul_right, vec3Dot_smul_right, vec3Dot_comm u₃ k₀, hk₃,
            vec3Dot_comm u₃ u₂, h₂₃, vec3Dot_self, hu₃]; ring
      have hk_norm : vec3NormSq k = 1 := by
        rw [orthonormal_normSq hbd hu₂ hu₃ hk₂ hk₃ h₂₃ k, hk_dots.1, hk_dots.2.1, hk_dots.2.2]
        have hc₂ : c₂ ^ 2 = 2 * (t * x) - (t * x) ^ 2 - (t * y) ^ 2 := Real.sq_sqrt hrad
        linarith
      have hnn := (hC k (le_of_eq hk_norm)).1
      rw [hJ4_id k, hk_norm, sub_self, mul_zero, zero_add, hk_dots.1, hk_dots.2.2] at hnn
      have hfac : A * (1 - (1 - t * x)) ^ 2 + 2 * B * (1 - (1 - t * x)) * (t * y) +
          C * (t * y) ^ 2 = t ^ 2 * (A * x ^ 2 + 2 * B * x * y + C * y ^ 2) := by ring
      rw [hfac] at hnn
      exact nonneg_of_mul_nonneg_right hnn (sq_pos_of_pos ht_pos)
    intro x y
    rcases lt_trichotomy x 0 with hx | hx | hx
    · have := hpos_x (-x) (-y) (by linarith); linarith
    · subst hx
      have hC_nn : 0 ≤ C := by
        have := hbf3 u₃ hk₃; unfold QTan at this; rw [hu₃] at this; dsimp [C, α]; linarith
      nlinarith [sq_nonneg y]
    · exact hpos_x x y hx
  have hA_nn : 0 ≤ A := by have := hM_psd 1 0; linarith
  have hC_nn : 0 ≤ C := by have := hM_psd 0 1; linarith
  have hα_nn : 0 ≤ α := halpha
  have hdet_nn : B ^ 2 ≤ A * C := by
    by_cases hC0 : C = 0
    · have hB0 : B = 0 := by
        have hlin : ∀ t : ℝ, 0 ≤ (2 * B) * t + A * t ^ 2 := fun t => by
          have := hM_psd t 1; rw [hC0] at this; linarith
        linarith [(quad_nonneg_force_linear hlin).1]
      rw [hB0, hC0]; norm_num
    · have hCpos : 0 < C := lt_of_le_of_ne hC_nn (Ne.symm hC0)
      have := hM_psd C (-B); nlinarith only [this, hCpos]
  by_cases hposdet : 0 < A * C - B ^ 2
  · have hker_triv : ∀ x y : ℝ, A * x ^ 2 + 2 * B * x * y + C * y ^ 2 = 0 → s₁ * x + s₃ * y = 0 := by
      intro x y h0
      have hCpos : 0 < C := by nlinarith only [hposdet, hA_nn, hC_nn, sq_nonneg B]
      have hx0 : x = 0 := by
        have h1 : (A * C - B ^ 2) * x ^ 2 + (B * x + C * y) ^ 2 =
            C * (A * x ^ 2 + 2 * B * x * y + C * y ^ 2) := by ring
        rw [h0, mul_zero] at h1
        by_contra hne
        have hpos := mul_pos hposdet (sq_pos_of_ne_zero hne)
        linarith only [h1, hpos, sq_nonneg (B * x + C * y)]
      have hy0 : y = 0 := by
        rw [hx0] at h0
        by_contra hne
        have hpos := mul_pos hCpos (sq_pos_of_ne_zero hne)
        linarith only [h0, hpos]
      rw [hx0, hy0]; ring
    obtain ⟨K, hK, hdom⟩ := psd_2d_domination hM_psd hker_triv
    refine ⟨K / 4, by positivity, fun k hk _ => ?_⟩
    rw [hJ2_id k, hJ4_id k]
    have hdom_k := hdom (1 - vec3Dot k₀ k) (vec3Dot u₃ k)
    have hnn_a : 0 ≤ (α / 2) * (1 - vec3NormSq k) := by nlinarith only [hα_nn, hk]
    nlinarith only [hdom_k, hnn_a, hK]
  · have hdet_eq : A * C = B ^ 2 := by linarith only [hdet_nn, hposdet]
    by_cases hCpos : 0 < C
    · let t : ℝ := C / (C ^ 2 + B ^ 2)
      have ht_pos : 0 < t := div_pos hCpos (by positivity)
      have hrad : 0 ≤ 2 * (t * C) - (t * C) ^ 2 - (t * (-B)) ^ 2 := by
        have h1 : 2 * (t * C) - (t * C) ^ 2 - (t * (-B)) ^ 2 = C ^ 2 / (C ^ 2 + B ^ 2) := by
          dsimp [t]; field_simp; ring
        rw [h1]; positivity
      let c₂ := Real.sqrt (2 * (t * C) - (t * C) ^ 2 - (t * (-B)) ^ 2)
      let ktest := (1 - t * C) • k₀ + c₂ • u₂ + (t * (-B)) • u₃
      have hkt_dots : vec3Dot k₀ ktest = 1 - t * C ∧ vec3Dot u₂ ktest = c₂ ∧
          vec3Dot u₃ ktest = t * (-B) := by
        refine ⟨?_, ?_, ?_⟩
        · dsimp [ktest]; rw [vec3Dot_add_right, vec3Dot_add_right, vec3Dot_smul_right,
            vec3Dot_smul_right, vec3Dot_smul_right, vec3Dot_self, hbd, hk₂, hk₃]; ring
        · dsimp [ktest]; rw [vec3Dot_add_right, vec3Dot_add_right, vec3Dot_smul_right,
            vec3Dot_smul_right, vec3Dot_smul_right, vec3Dot_comm u₂ k₀, hk₂,
            vec3Dot_self, hu₂, h₂₃]; ring
        · dsimp [ktest]; rw [vec3Dot_add_right, vec3Dot_add_right, vec3Dot_smul_right,
            vec3Dot_smul_right, vec3Dot_smul_right, vec3Dot_comm u₃ k₀, hk₃,
            vec3Dot_comm u₃ u₂, h₂₃, vec3Dot_self, hu₃]; ring
      have hkt_norm : vec3NormSq ktest = 1 := by
        rw [orthonormal_normSq hbd hu₂ hu₃ hk₂ hk₃ h₂₃ ktest, hkt_dots.1, hkt_dots.2.1, hkt_dots.2.2]
        have hc₂ : c₂ ^ 2 = 2 * (t * C) - (t * C) ^ 2 - (t * (-B)) ^ 2 := Real.sq_sqrt hrad
        linarith only [hc₂]
      have hkt_J4 : J4 η00 η0 E ktest = 0 := by
        rw [hJ4_id ktest, hkt_norm, sub_self, mul_zero, zero_add, hkt_dots.1, hkt_dots.2.2]
        linear_combination (t ^ 2 * C) * hdet_eq
      have hkt_J2 : 0 ≤ J2 ξ0 ξ ktest := (hC ktest (le_of_eq hkt_norm)).2 hkt_J4
      rw [hJ2_id ktest, hkt_dots.1, hkt_dots.2.2] at hkt_J2
      have hP : 0 ≤ s₁ * C - s₃ * B := by
        have hfac : s₁ * (1 - (1 - t * C)) + s₃ * (t * (-B)) = t * (s₁ * C - s₃ * B) := by ring
        rw [hfac] at hkt_J2
        exact nonneg_of_mul_nonneg_right hkt_J2 ht_pos
      refine ⟨s₃ ^ 2 / (4 * C), by positivity, fun k hk hJ2neg => ?_⟩
      set r := 1 - vec3Dot k₀ k
      set y := vec3Dot u₃ k
      have hr_nn : 0 ≤ r := by
        have hcs := vec3Dot_cauchy_sq k₀ k; rw [hbd] at hcs; dsimp [r]
        nlinarith only [hcs, hk, sq_nonneg (vec3Dot k₀ k - 1)]
      have hCJ2 : C * J2 ξ0 ξ k = (s₁ * C - s₃ * B) * r + s₃ * (B * r + C * y) := by
        rw [hJ2_id k]; dsimp [r, y]; ring
      have hM_eq : C * (A * r ^ 2 + 2 * B * r * y + C * y ^ 2) = (B * r + C * y) ^ 2 := by
        linear_combination r ^ 2 * hdet_eq
      have hneg_part : 0 < -(C * J2 ξ0 ξ k) ∧ -(C * J2 ξ0 ξ k) ≤ -(s₃ * (B * r + C * y)) := by
        constructor
        · nlinarith only [hCpos, hJ2neg]
        · nlinarith only [hCJ2, hP, hr_nn]
      have hsq_le : C ^ 2 * (J2 ξ0 ξ k) ^ 2 ≤ s₃ ^ 2 * (B * r + C * y) ^ 2 := by
        have hpow := pow_le_pow_left₀ hneg_part.1.le hneg_part.2 2
        nlinarith only [hpow]
      have hM_le_J4 : A * r ^ 2 + 2 * B * r * y + C * y ^ 2 ≤ J4 η00 η0 E k := by
        rw [hJ4_id k]; dsimp [r, y]; nlinarith only [hα_nn, hk]
      have hfin : C ^ 2 * (J2 ξ0 ξ k) ^ 2 ≤ s₃ ^ 2 * C * J4 η00 η0 E k := by
        have hCs3 : 0 ≤ s₃ ^ 2 * C := mul_nonneg (sq_nonneg s₃) hCpos.le
        have hstep : s₃ ^ 2 * (C * (A * r ^ 2 + 2 * B * r * y + C * y ^ 2)) ≤
            s₃ ^ 2 * C * J4 η00 η0 E k := by nlinarith only [hM_le_J4, hCs3]
        rw [hM_eq] at hstep
        linarith only [hsq_le, hstep]
      have h4c : 4 * (s₃ ^ 2 / (4 * C)) * J4 η00 η0 E k = (s₃ ^ 2 * J4 η00 η0 E k) / C := by
        field_simp
      rw [h4c, le_div_iff₀ hCpos]
      nlinarith only [hfin, hCpos]
    · have hC0 : C = 0 := by linarith only [hC_nn, hCpos]
      have hB0 : B = 0 := sq_eq_zero_iff.mp (by rw [hC0, mul_zero] at hdet_eq; linarith only [hdet_eq])
      have hQ₃ : QTan η0 E k₀ u₃ = 0 := by
        unfold QTan; rw [hu₃]; dsimp [C, α] at hC0; linarith only [hC0]
      have hξ₃ : s₃ = 0 := hD k₀ u₃ hbd h40 h20 hk₃ hQ₃
      by_cases hApos : 0 < A
      · refine ⟨s₁ ^ 2 / (4 * A), by positivity, fun k hk _ => ?_⟩
        rw [hJ2_id k, hJ4_id k, hC0, hB0, hξ₃]
        have h4c : 4 * (s₁ ^ 2 / (4 * A)) = s₁ ^ 2 / A := by field_simp
        rw [h4c]
        have hnn : 0 ≤ (α / 2) * (1 - vec3NormSq k) := by nlinarith only [hα_nn, hk]
        have hmul : (s₁ ^ 2 / A) * (A * (1 - vec3Dot k₀ k) ^ 2) =
            (s₁ * (1 - vec3Dot k₀ k)) ^ 2 := by field_simp
        have hmon : (s₁ ^ 2 / A) * (A * (1 - vec3Dot k₀ k) ^ 2) ≤
            (s₁ ^ 2 / A) * ((α / 2) * (1 - vec3NormSq k) +
              (A * (1 - vec3Dot k₀ k) ^ 2 + 2 * 0 * (1 - vec3Dot k₀ k) * vec3Dot u₃ k +
                0 * vec3Dot u₃ k ^ 2)) :=
          mul_le_mul_of_nonneg_left (by linarith only [hnn]) (by positivity)
        linarith only [hmul, hmon]
      · have hA0 : A = 0 := by linarith only [hA_nn, hApos]
        have hm_norm : vec3NormSq (-k₀) = 1 := by
          have : -k₀ = (-1 : ℝ) • k₀ := by ext i; simp
          rw [this, vec3NormSq_smul, hbd]; norm_num
        have hm_dot : vec3Dot k₀ (-k₀) = -1 := by
          have : -k₀ = (-1 : ℝ) • k₀ := by ext i; simp
          rw [this, vec3Dot_smul_right, vec3Dot_self, hbd]; norm_num
        have hm_J4 : J4 η00 η0 E (-k₀) = 0 := by
          rw [hJ4_id (-k₀), hm_norm, hA0, hB0, hC0]; ring
        have hm_J2 := (hC (-k₀) (le_of_eq hm_norm)).2 hm_J4
        rw [hJ2_id (-k₀), hm_dot, hξ₃] at hm_J2
        have hs₁_nn : 0 ≤ s₁ := by linarith only [hm_J2]
        refine ⟨0, le_refl 0, fun k hk hJ2neg => ?_⟩
        rw [hJ2_id k, hξ₃] at hJ2neg
        have hr_nn : 0 ≤ 1 - vec3Dot k₀ k := by
          have hcs := vec3Dot_cauchy_sq k₀ k; rw [hbd] at hcs
          nlinarith only [hcs, hk, sq_nonneg (vec3Dot k₀ k - 1)]
        exfalso; nlinarith only [hJ2neg, hs₁_nn, hr_nn]

/-- Extracted helper: non-degenerate `Q_tan ≻ 0` with `α = 0` at boundary zero `k₀ ∈ S²`. -/
private lemma local_bound_boundary_alpha0 {ξ0 η00 : ℝ} {ξ η0 : Fin 3 → ℝ}
    {E : Matrix (Fin 3) (Fin 3) ℝ} (hEsymm : Eᵀ = E)
    (hC : ConditionC ξ0 ξ η00 η0 E)
    {k₀ : Fin 3 → ℝ} (hbd : vec3NormSq k₀ = 1)
    (h40 : J4 η00 η0 E k₀ = 0) (h20 : J2 ξ0 ξ k₀ = 0)
    (hα0 : -vec3Dot (gradJ4 η0 E k₀) k₀ = 0)
    {μ : ℝ} (hμ_pos : 0 < μ)
    (hQ_ge : ∀ u : Fin 3 → ℝ, vec3Dot k₀ u = 0 → μ * vec3NormSq u ≤ QTan η0 E k₀ u) :
    ∃ c_glob : ℝ, 0 ≤ c_glob ∧ ∀ k : Fin 3 → ℝ, vec3NormSq k ≤ 1 →
      J2 ξ0 ξ k < 0 → (J2 ξ0 ξ k) ^ 2 ≤ 4 * c_glob * J4 η00 η0 E k := by
  obtain ⟨hbf1, _, _, _⟩ := boundary_facts hEsymm (fun k hk => (hC k hk).1) hbd h40
  have hgrad0 : gradJ4 η0 E k₀ = 0 := by
    obtain ⟨u₂, hu₂, hk₂⟩ := exists_unit_perp k₀ hbd
    let u₃ := vec3Cross k₀ u₂
    obtain ⟨hu₃, hk₃, h₂₃⟩ := cross_orthonormal hbd hu₂ hk₂
    have hexp := orthonormal_expand hbd hu₂ hu₃ hk₂ hk₃ h₂₃ (gradJ4 η0 E k₀)
    have hg1 : vec3Dot k₀ (gradJ4 η0 E k₀) = 0 := by rw [vec3Dot_comm]; linarith
    have hg2 : vec3Dot u₂ (gradJ4 η0 E k₀) = 0 := by rw [vec3Dot_comm]; exact hbf1 u₂ hk₂
    have hg3 : vec3Dot u₃ (gradJ4 η0 E k₀) = 0 := by rw [vec3Dot_comm]; exact hbf1 u₃ hk₃
    rw [hg1, hg2, hg3, zero_smul, zero_smul, zero_smul, add_zero, add_zero] at hexp
    exact hexp
  have hJ4_hom : ∀ h : Fin 3 → ℝ, J4 η00 η0 E (k₀ + h) = vec3Dot h (E *ᵥ h) := fun h => by
    rw [J4_taylor hEsymm, h40, hgrad0]; simp [vec3Dot]
  have hE_psd : ∀ h : Fin 3 → ℝ, 0 ≤ vec3Dot h (E *ᵥ h) := by
    have hinw : ∀ h : Fin 3 → ℝ, vec3Dot k₀ h < 0 → 0 ≤ vec3Dot h (E *ᵥ h) := by
      intro h hneg
      let t : ℝ := (-2 * vec3Dot k₀ h) / (vec3NormSq h + 1)
      have ht_pos : 0 < t := div_pos (by linarith) (by have := vec3NormSq_nonneg h; positivity)
      have hball : vec3NormSq (k₀ + t • h) ≤ 1 := by
        rw [vec3NormSq_add, vec3Dot_smul_right, vec3NormSq_smul, hbd]
        have hden : vec3NormSq h + 1 ≠ 0 := by have := vec3NormSq_nonneg h; positivity
        have h1 : t * (vec3NormSq h + 1) = -2 * vec3Dot k₀ h := by dsimp [t]; field_simp
        have h2 : t * (t * (vec3NormSq h + 1)) = t * (-2 * vec3Dot k₀ h) := congr_arg (t * ·) h1
        nlinarith only [h2, sq_nonneg t]
      have hnn := (hC _ hball).1
      rw [hJ4_hom, mulVec_smul3, vec3Dot_smul_left, vec3Dot_smul_right] at hnn
      exact nonneg_of_mul_nonneg_right (nonneg_of_mul_nonneg_right hnn ht_pos) ht_pos
    intro h
    rcases lt_trichotomy (vec3Dot k₀ h) 0 with hlt | heq | hgt
    · exact hinw h hlt
    · have := hQ_ge h heq; unfold QTan at this
      rw [show vec3Dot (gradJ4 η0 E k₀) k₀ = 0 by linarith] at this
      nlinarith [vec3NormSq_nonneg h]
    · have := hinw (-h) (by
        have : -h = (-1 : ℝ) • h := by ext i; simp
        rw [this, vec3Dot_smul_right]; linarith)
      have hneg_eq : vec3Dot (-h) (E *ᵥ (-h)) = vec3Dot h (E *ᵥ h) := by
        have : -h = (-1 : ℝ) • h := by ext i; simp
        rw [this, mulVec_smul3, vec3Dot_smul_left, vec3Dot_smul_right]; ring
      linarith
  by_cases hEpd : ∀ h : Fin 3 → ℝ, h ≠ 0 → 0 < vec3Dot h (E *ᵥ h)
  · have hker0 : ∀ h : Fin 3 → ℝ, vec3Dot h (E *ᵥ h) = 0 → vec3Dot ξ h = 0 := by
      intro h hh
      have : h = 0 := by by_contra hne; exact (hEpd h hne).ne' hh
      subst this; simp [vec3Dot]
    obtain ⟨K, hK, hdom⟩ := psd_3d_domination hEsymm hE_psd hker0
    refine ⟨K / 4, by positivity, fun k _ _ => ?_⟩
    have hd : k = k₀ + (k - k₀) := by ext i; simp
    rw [hd, J2_shift, h20, zero_add, hJ4_hom]
    linarith [hdom (k - k₀)]
  · push Not at hEpd
    obtain ⟨h_raw, hne_raw, hle_raw⟩ := hEpd
    have hraw0 : vec3Dot h_raw (E *ᵥ h_raw) = 0 := le_antisymm hle_raw (hE_psd h_raw)
    have hkh_ne : vec3Dot k₀ h_raw ≠ 0 := by
      intro hperp
      have hq := hQ_ge h_raw hperp
      unfold QTan at hq
      rw [show vec3Dot (gradJ4 η0 E k₀) k₀ = 0 by linarith, hraw0] at hq
      have hpos : 0 < vec3NormSq h_raw :=
        lt_of_le_of_ne (vec3NormSq_nonneg _)
          (fun h0 => hne_raw ((vec3NormSq_eq_zero_iff _).mp h0.symm))
      nlinarith
    let h₀ : Fin 3 → ℝ := if vec3Dot k₀ h_raw < 0 then h_raw else -h_raw
    have hkh0_neg : vec3Dot k₀ h₀ < 0 := by
      dsimp [h₀]; split_ifs with hlt
      · exact hlt
      · push Not at hlt
        have hgt : 0 < vec3Dot k₀ h_raw := lt_of_le_of_ne hlt (Ne.symm hkh_ne)
        have : -h_raw = (-1 : ℝ) • h_raw := by ext i; simp
        rw [this, vec3Dot_smul_right]; linarith
    have hh0_zero : vec3Dot h₀ (E *ᵥ h₀) = 0 := by
      dsimp [h₀]; split_ifs
      · exact hraw0
      · have : -h_raw = (-1 : ℝ) • h_raw := by ext i; simp
        rw [this, mulVec_smul3, vec3Dot_smul_left, vec3Dot_smul_right, hraw0]; ring
    have hEh0_zero : ∀ v, vec3Dot v (E *ᵥ h₀) = 0 := by
      intro v
      have hq : ∀ t : ℝ, 0 ≤ (2 * vec3Dot v (E *ᵥ h₀)) * t + vec3Dot v (E *ᵥ v) * t ^ 2 := by
        intro t
        have h1 := hE_psd (h₀ + t • v)
        rw [mulVec_add3, mulVec_smul3, vec3Dot_add_left, vec3Dot_add_right,
          vec3Dot_add_right, vec3Dot_smul_left, vec3Dot_smul_right, vec3Dot_smul_left,
          vec3Dot_smul_right, hh0_zero, vec3Dot_symm_mulVec hEsymm h₀ v] at h1
        linarith
      linarith [(quad_nonneg_force_linear hq).1]
    have hξh0_nn : 0 ≤ vec3Dot ξ h₀ := by
      let t : ℝ := (-2 * vec3Dot k₀ h₀) / (vec3NormSq h₀ + 1)
      have ht_pos : 0 < t := div_pos (by linarith) (by have := vec3NormSq_nonneg h₀; positivity)
      have hball : vec3NormSq (k₀ + t • h₀) ≤ 1 := by
        rw [vec3NormSq_add, vec3Dot_smul_right, vec3NormSq_smul, hbd]
        have hden : vec3NormSq h₀ + 1 ≠ 0 := by have := vec3NormSq_nonneg h₀; positivity
        have h1 : t * (vec3NormSq h₀ + 1) = -2 * vec3Dot k₀ h₀ := by dsimp [t]; field_simp
        have h2 : t * (t * (vec3NormSq h₀ + 1)) = t * (-2 * vec3Dot k₀ h₀) := congr_arg (t * ·) h1
        nlinarith only [h2, sq_nonneg t]
      have h4t : J4 η00 η0 E (k₀ + t • h₀) = 0 := by
        rw [hJ4_hom, mulVec_smul3, vec3Dot_smul_left, vec3Dot_smul_right, hh0_zero]; ring
      have h2t := (hC _ hball).2 h4t
      rw [J2_shift, h20, zero_add, vec3Dot_smul_right] at h2t
      exact nonneg_of_mul_nonneg_right h2t ht_pos
    refine ⟨vec3NormSq ξ / (4 * μ),
      div_nonneg (vec3NormSq_nonneg ξ) (by positivity), fun k hk hJ2neg => ?_⟩
    let h := k - k₀
    have hkh_le : vec3Dot k₀ h ≤ 0 := by
      dsimp [h]; rw [vec3Dot_sub_right, vec3Dot_self, hbd]
      have := vec3Dot_cauchy_sq k₀ k; rw [hbd] at this; nlinarith
    let τ := vec3Dot k₀ h / vec3Dot k₀ h₀
    have hτ_nn : 0 ≤ τ := div_nonneg_of_nonpos hkh_le hkh0_neg.le
    let u := h - τ • h₀
    have hku : vec3Dot k₀ u = 0 := by
      dsimp [u, τ]; rw [vec3Dot_sub_right, vec3Dot_smul_right]
      have : vec3Dot k₀ h₀ ≠ 0 := hkh0_neg.ne; field_simp; ring
    have hk_eq : k = k₀ + (τ • h₀ + u) := by ext i; dsimp [u, h]; simp
    have hJ4_k : J4 η00 η0 E k = vec3Dot u (E *ᵥ u) := by
      rw [hk_eq, hJ4_hom, mulVec_add3, mulVec_smul3, vec3Dot_add_left,
        vec3Dot_add_right, vec3Dot_add_right, vec3Dot_smul_left, vec3Dot_smul_right,
        vec3Dot_smul_left, vec3Dot_smul_right, hh0_zero, hEh0_zero u,
        vec3Dot_symm_mulVec hEsymm h₀ u, hEh0_zero u]
      ring
    have hJ4_ge : μ * vec3NormSq u ≤ J4 η00 η0 E k := by
      rw [hJ4_k]
      have := hQ_ge u hku; unfold QTan at this
      rw [show vec3Dot (gradJ4 η0 E k₀) k₀ = 0 by linarith] at this; linarith
    have hJ2_k : J2 ξ0 ξ k = τ * vec3Dot ξ h₀ + vec3Dot ξ u := by
      rw [hk_eq, J2_shift, h20, zero_add, vec3Dot_add_right, vec3Dot_smul_right]
    have hJ2_le : 0 < -J2 ξ0 ξ k ∧ -J2 ξ0 ξ k ≤ -vec3Dot ξ u := by
      constructor <;> nlinarith
    have hsq : (J2 ξ0 ξ k) ^ 2 ≤ (vec3Dot ξ u) ^ 2 := by
      have := pow_le_pow_left₀ hJ2_le.1.le hJ2_le.2 2; nlinarith
    have hcs := vec3Dot_cauchy_sq ξ u
    have h4c : 4 * (vec3NormSq ξ / (4 * μ)) = vec3NormSq ξ / μ := by field_simp
    rw [h4c]
    have hmon := mul_le_mul_of_nonneg_left hJ4_ge
      (div_nonneg (vec3NormSq_nonneg ξ) hμ_pos.le)
    have hsimp : vec3NormSq ξ / μ * (μ * vec3NormSq u) = vec3NormSq ξ * vec3NormSq u := by
      field_simp
    linarith

/-- Extracted helper: non-degenerate `Q_tan ≻ 0` with `α > 0` at boundary zero `k₀ ∈ S²`. -/
private lemma local_bound_boundary_alpha_pos {ξ0 η00 : ℝ} {ξ η0 : Fin 3 → ℝ}
    {E : Matrix (Fin 3) (Fin 3) ℝ} (hEsymm : Eᵀ = E)
    (hC : ConditionC ξ0 ξ η00 η0 E)
    {k₀ : Fin 3 → ℝ} (hbd : vec3NormSq k₀ = 1)
    (h40 : J4 η00 η0 E k₀ = 0) (h20 : J2 ξ0 ξ k₀ = 0)
    (hα_pos : 0 < -vec3Dot (gradJ4 η0 E k₀) k₀)
    {μ : ℝ} (hμ_pos : 0 < μ)
    (hQ_ge : ∀ u : Fin 3 → ℝ, vec3Dot k₀ u = 0 → μ * vec3NormSq u ≤ QTan η0 E k₀ u) :
    ∃ U : Set (Fin 3 → ℝ), IsOpen U ∧ k₀ ∈ U ∧
      ∃ c₀ : ℝ, 0 ≤ c₀ ∧ ∀ k ∈ U, vec3NormSq k ≤ 1 →
        J2 ξ0 ξ k < 0 → (J2 ξ0 ξ k) ^ 2 ≤ 4 * c₀ * J4 η00 η0 E k := by
  obtain ⟨hbf1, _, _, _⟩ := boundary_facts hEsymm (fun k hk => (hC k hk).1) hbd h40
  set α := -vec3Dot (gradJ4 η0 E k₀) k₀
  let θ : ℝ := min (1 / 2) (μ / (2 * α))
  have hθ_pos : 0 < θ := lt_min (by norm_num) (div_pos hμ_pos (by linarith))
  have hθ_le1 : θ ≤ 1 / 2 := min_le_left _ _
  have hθ_le2 : θ * α ≤ μ / 2 := by
    have := (le_div_iff₀ (by linarith : 0 < 2 * α)).mp (min_le_right (1 / 2) (μ / (2 * α)))
    linarith
  set Ek0_ns := vec3NormSq (E *ᵥ k₀)
  set Cerr := 4 * Ek0_ns / μ + |vec3Dot k₀ (E *ᵥ k₀)| + α + 1
  have hCerr_pos : 0 < Cerr := by have := vec3NormSq_nonneg (E *ᵥ k₀); positivity
  let rmax : ℝ := θ * α / (2 * Cerr)
  have hrmax_pos : 0 < rmax := div_pos (mul_pos hθ_pos hα_pos) (by positivity)
  let U : Set (Fin 3 → ℝ) := {k | 1 - vec3Dot k₀ k < rmax}
  have hU_open : IsOpen U :=
    isOpen_lt (continuous_const.sub (continuous_vec3Dot_right k₀)) continuous_const
  have hU_mem : k₀ ∈ U := by
    change 1 - vec3Dot k₀ k₀ < rmax; rw [vec3Dot_self, hbd]; linarith
  let c_low := min (μ / 2) (θ * α / 4)
  have hclow_pos : 0 < c_low := lt_min (by linarith) (by positivity)
  let K_num := 2 * (vec3Dot ξ k₀) ^ 2 + 2 * vec3NormSq ξ
  refine ⟨U, hU_open, hU_mem, K_num / (4 * c_low),
    div_nonneg (by have := vec3NormSq_nonneg ξ; positivity) (by positivity), ?_⟩
  intro k hkU hk _
  let r := 1 - vec3Dot k₀ k
  let u := projPerp k₀ k
  have hku : vec3Dot k₀ u = 0 := projPerp_dot_self hbd
  have hk_decomp : k = k₀ + ((-r) • k₀ + u) := by
    ext i; dsimp [r, u, projPerp]; ring
  have hs_id : 1 - vec3NormSq k = 2 * r - r ^ 2 - vec3NormSq u := by
    have hns : vec3NormSq k = (1 - r) ^ 2 + vec3NormSq u := by
      have hk2 : k = (1 - r) • k₀ + u := by ext i; dsimp [r, u, projPerp]; ring
      conv_lhs => rw [hk2]
      rw [vec3NormSq_add, vec3NormSq_smul, vec3Dot_smul_left, hbd, hku]; ring
    linarith
  have hs_nn : 0 ≤ 1 - vec3NormSq k := by linarith
  have hr_nn : 0 ≤ r := by
    have := vec3Dot_cauchy_sq k₀ k; rw [hbd] at this; dsimp [r]; nlinarith
  have hr_le2 : r ≤ 2 := by
    have := vec3Dot_cauchy_sq k₀ k; rw [hbd] at this; dsimp [r]; nlinarith
  have hr_lt : r < rmax := hkU
  have hJ4_exp : J4 η00 η0 E k =
      (α / 2) * (1 - vec3NormSq k) + QTan η0 E k₀ u
      - 2 * r * vec3Dot u (E *ᵥ k₀)
      + (vec3Dot k₀ (E *ᵥ k₀) + α / 2) * r ^ 2 := by
    conv_lhs => rw [hk_decomp]
    rw [J4_taylor hEsymm, h40, zero_add, vec3Dot_add_right, vec3Dot_smul_right,
      hbf1 u hku, add_zero, mulVec_add3, mulVec_smul3, vec3Dot_add_left,
      vec3Dot_add_right, vec3Dot_add_right, vec3Dot_smul_left, vec3Dot_smul_right,
      vec3Dot_smul_left, vec3Dot_smul_right, vec3Dot_symm_mulVec hEsymm k₀ u]
    unfold QTan; rw [hs_id]; dsimp [α]; ring
  have hcross : 2 * r * vec3Dot u (E *ᵥ k₀) ≤ (μ / 4) * vec3NormSq u + (4 * Ek0_ns / μ) * r ^ 2 := by
    have hcs := vec3Dot_cauchy_sq u (E *ᵥ k₀)
    have h1 : (2 * r * vec3Dot u (E *ᵥ k₀)) ^ 2 ≤ 4 * r ^ 2 * (vec3NormSq u * Ek0_ns) := by
      nlinarith [sq_nonneg r]
    have h2 : ((μ / 4) * vec3NormSq u + (4 * Ek0_ns / μ) * r ^ 2) ^ 2 -
        4 * r ^ 2 * (vec3NormSq u * Ek0_ns) =
        ((μ / 4) * vec3NormSq u - (4 * Ek0_ns / μ) * r ^ 2) ^ 2 := by field_simp; ring
    have h3 : 0 ≤ (μ / 4) * vec3NormSq u + (4 * Ek0_ns / μ) * r ^ 2 := by
      have := vec3NormSq_nonneg u; have := vec3NormSq_nonneg (E *ᵥ k₀); positivity
    nlinarith [sq_nonneg ((μ / 4) * vec3NormSq u - (4 * Ek0_ns / μ) * r ^ 2)]
  have hQ_u := hQ_ge u hku
  have hsplit : (α / 2) * (1 - vec3NormSq k) + μ * vec3NormSq u =
      (1 - θ) * (α / 2) * (1 - vec3NormSq k) + θ * α * r
      - (θ * α / 2) * r ^ 2 + (μ - θ * α / 2) * vec3NormSq u := by
    rw [hs_id]; ring
  have hαp : 0 < α := hα_pos
  have hCerr_bound : (4 * Ek0_ns / μ + θ * α / 2 - (vec3Dot k₀ (E *ᵥ k₀) + α / 2)) * r ^ 2 ≤
      Cerr * r ^ 2 := by
    have hcoeff : 4 * Ek0_ns / μ + θ * α / 2 - (vec3Dot k₀ (E *ᵥ k₀) + α / 2) ≤ Cerr := by
      have hneg := neg_le_abs (vec3Dot k₀ (E *ᵥ k₀))
      dsimp [Cerr]; nlinarith only [hneg, hθ_le1, hαp]
    nlinarith only [hcoeff, sq_nonneg r]
  have hJ4_low : c_low * (r ^ 2 + vec3NormSq u) ≤ J4 η00 η0 E k := by
    have h1 : (μ / 2) * vec3NormSq u + r * (θ * α - Cerr * r) ≤ J4 η00 η0 E k := by
      have hnn1 : 0 ≤ (1 - θ) * (α / 2) * (1 - vec3NormSq k) :=
        mul_nonneg (mul_nonneg (by linarith only [hθ_le1]) (by linarith only [hαp])) hs_nn
      have hnn2 : (μ / 2) * vec3NormSq u ≤ (μ - θ * α / 2 - μ / 4) * vec3NormSq u := by
        nlinarith only [hθ_le2, vec3NormSq_nonneg u]
      linarith only [hJ4_exp, hcross, hQ_u, hsplit, hCerr_bound, hnn1, hnn2]
    have hr_term : (θ * α / 4) * r ^ 2 ≤ r * (θ * α - Cerr * r) := by
      have hC_r : Cerr * r ≤ θ * α / 2 := by
        have := (lt_div_iff₀ (by positivity : (0 : ℝ) < 2 * Cerr)).mp hr_lt
        linarith only [this]
      have hθα : 0 < θ * α := mul_pos hθ_pos hαp
      have hstep1 : (θ * α / 2) * r ≤ r * (θ * α - Cerr * r) := by nlinarith only [hC_r, hr_nn]
      have hr2 : r ^ 2 ≤ 2 * r := by nlinarith only [hr_nn, hr_le2]
      have hstep2 : (θ * α / 4) * r ^ 2 ≤ (θ * α / 2) * r := by nlinarith only [hθα, hr2]
      linarith only [hstep1, hstep2]
    have hcl1 : c_low ≤ μ / 2 := min_le_left _ _
    have hcl2 : c_low ≤ θ * α / 4 := min_le_right _ _
    nlinarith only [h1, hr_term, hcl1, hcl2, sq_nonneg r, vec3NormSq_nonneg u]
  have hJ2_up : (J2 ξ0 ξ k) ^ 2 ≤ K_num * (r ^ 2 + vec3NormSq u) := by
    have hJ2e : J2 ξ0 ξ k = -r * vec3Dot ξ k₀ + vec3Dot ξ u := by
      conv_lhs => rw [hk_decomp]
      rw [J2_shift, h20, zero_add, vec3Dot_add_right, vec3Dot_smul_right]
    rw [hJ2e]
    have hcs := vec3Dot_cauchy_sq ξ u
    dsimp [K_num]
    nlinarith only [hcs, sq_nonneg (-r * vec3Dot ξ k₀ - vec3Dot ξ u),
      sq_nonneg (vec3Dot ξ k₀), vec3NormSq_nonneg u, vec3NormSq_nonneg ξ]
  have h4c : 4 * (K_num / (4 * c_low)) = K_num / c_low := by field_simp
  rw [h4c]
  have hKn_nn : 0 ≤ K_num := by dsimp [K_num]; have := vec3NormSq_nonneg ξ; positivity
  have hmon := mul_le_mul_of_nonneg_left hJ4_low (div_nonneg hKn_nn hclow_pos.le)
  have hsimp : K_num / c_low * (c_low * (r ^ 2 + vec3NormSq u)) =
      K_num * (r ^ 2 + vec3NormSq u) := by field_simp
  linarith only [hJ2_up, hmon, hsimp]

end Helpers

/-! ### 5. Locked Theorem Statements (18 Theorems: 13 Core + 5 Controls) -/

/-- T1: The spatial quartic matrix `etaMat P` is symmetric (Snippet 14). -/
theorem etaMat_symm (P : TwoHDMParams) : (etaMat P)ᵀ = etaMat P := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [etaMat]

/-- T2: Future-lightcone inequalities `0 ≤ K₀` and `‖K⃗‖² ≤ K₀²` (Snippets 6–7). -/
theorem gramVector_in_lightcone (H : TwoHiggsDoublet) :
    0 ≤ gramK0 H ∧ vec3NormSq (gramKVec H) ≤ (gramK0 H) ^ 2 := by
  refine ⟨?_, ?_⟩
  · unfold gramK0 higgsNormSq
    exact add_nonneg (add_nonneg (Complex.normSq_nonneg _) (Complex.normSq_nonneg _))
      (add_nonneg (Complex.normSq_nonneg _) (Complex.normSq_nonneg _))
  · unfold vec3NormSq vec3Dot gramKVec gramK0 higgsNormSq higgsInner
    simp only [Complex.add_re, Complex.add_im, Complex.mul_re, Complex.mul_im,
      Complex.star_def, Complex.conj_re, Complex.conj_im, Complex.normSq_apply]
    have hlag : 0 ≤ ((H.Φ1 0).re * (H.Φ2 1).re - (H.Φ1 0).im * (H.Φ2 1).im -
        ((H.Φ1 1).re * (H.Φ2 0).re - (H.Φ1 1).im * (H.Φ2 0).im)) ^ 2 +
      ((H.Φ1 0).re * (H.Φ2 1).im + (H.Φ1 0).im * (H.Φ2 1).re -
        ((H.Φ1 1).re * (H.Φ2 0).im + (H.Φ1 1).im * (H.Φ2 0).re)) ^ 2 := by positivity
    nlinarith

/-- T3: Surjectivity of `(K₀, K⃗)` onto the future lightcone (Snippet 8). -/
theorem gramVector_surjective (K0 : ℝ) (K : Fin 3 → ℝ)
    (h0 : 0 ≤ K0) (hcone : vec3NormSq K ≤ K0 ^ 2) :
    ∃ H : TwoHiggsDoublet, gramK0 H = K0 ∧ gramKVec H = K := by
  unfold vec3NormSq vec3Dot at hcone
  have hK2_le : K 2 ^ 2 ≤ K0 ^ 2 := by nlinarith [sq_nonneg (K 0), sq_nonneg (K 1)]
  have ha_nonneg : 0 ≤ (K0 + K 2) / 2 := by nlinarith
  have hb_nonneg : 0 ≤ (K0 - K 2) / 2 := by nlinarith
  by_cases ha0 : (K0 + K 2) / 2 = 0
  · have hK2_eq : K 2 = -K0 := by linarith
    have hK0_zero : K 0 = 0 := by nlinarith [sq_nonneg (K 0), sq_nonneg (K 1)]
    have hK1_zero : K 1 = 0 := by nlinarith [sq_nonneg (K 0), sq_nonneg (K 1)]
    let r2 := Real.sqrt K0
    have hr2 : r2 ^ 2 = K0 := Real.sq_sqrt h0
    refine ⟨⟨![0, 0], ![⟨r2, 0⟩, 0]⟩, ?_, ?_⟩
    · simp only [gramK0, higgsNormSq, Matrix.cons_val_zero, Matrix.cons_val_one,
        Complex.normSq_apply, Complex.zero_re, Complex.zero_im, mul_zero, add_zero]
      have : r2 * r2 = K0 := by rw [← sq]; exact hr2
      linarith
    · ext i; fin_cases i <;>
        simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, gramKVec, higgsInner, higgsNormSq,
          Matrix.cons_val_zero, Matrix.cons_val_one, Complex.star_def,
          Complex.mul_re, Complex.mul_im, Complex.conj_re,
          Complex.conj_im, Complex.normSq_apply, Complex.zero_re, Complex.zero_im, neg_zero,
          zero_mul, mul_zero, sub_zero, add_zero, hK0_zero, hK1_zero, hK2_eq]
      all_goals try norm_num
      have : r2 * r2 = K0 := by rw [← sq]; exact hr2
      linarith
  · have ha_pos : 0 < (K0 + K 2) / 2 := lt_of_le_of_ne ha_nonneg (Ne.symm ha0)
    let a := (K0 + K 2) / 2
    let b := (K0 - K 2) / 2
    let r1 := Real.sqrt a
    have hr1_pos : 0 < r1 := Real.sqrt_pos.mpr ha_pos
    have hr1_sq : r1 ^ 2 = a := Real.sq_sqrt ha_nonneg
    let z : ℂ := ⟨K 0 / (2 * r1), K 1 / (2 * r1)⟩
    have hz_norm : Complex.normSq z = (K 0 ^ 2 + K 1 ^ 2) / (4 * a) := by
      rw [Complex.normSq_apply]
      dsimp [z]
      have hr1_ne : r1 ≠ 0 := hr1_pos.ne'
      rw [← hr1_sq]; field_simp; ring
    have hd_nonneg : 0 ≤ b - Complex.normSq z := by
      have ha4 : 0 < 4 * a := by dsimp [a]; linarith
      rw [hz_norm, sub_nonneg, div_le_iff₀ ha4]
      dsimp [a, b]; nlinarith
    let r2 := Real.sqrt (b - Complex.normSq z)
    have hr2_sq : r2 ^ 2 = b - Complex.normSq z := Real.sq_sqrt hd_nonneg
    refine ⟨⟨![⟨r1, 0⟩, 0], ![z, ⟨r2, 0⟩]⟩, ?_, ?_⟩
    · simp only [gramK0, higgsNormSq, Matrix.cons_val_zero, Matrix.cons_val_one,
        Complex.normSq_apply, Complex.zero_re, Complex.zero_im, mul_zero, add_zero]
      have : r1 * r1 = a := by rw [← sq]; exact hr1_sq
      have h2 : r2 * r2 = b - Complex.normSq z := by rw [← sq]; exact hr2_sq
      have hz2 : z.re * z.re + z.im * z.im = Complex.normSq z := by rw [Complex.normSq_apply]
      dsimp [a, b] at this h2 ⊢; linarith
    · ext i; fin_cases i
      · simp only [Fin.zero_eta, gramKVec, higgsInner, Matrix.cons_val_zero, Matrix.cons_val_one,
          Complex.star_def, Complex.add_re, Complex.mul_re, Complex.conj_re,
          Complex.conj_im, Complex.zero_re, Complex.zero_im, neg_zero, zero_mul, mul_zero,
          sub_zero, add_zero, z]
        have : r1 ≠ 0 := hr1_pos.ne'; field_simp
      · simp only [Fin.mk_one, gramKVec, higgsInner, Matrix.cons_val_zero, Matrix.cons_val_one,
          Complex.star_def, Complex.add_im, Complex.mul_im, Complex.conj_re,
          Complex.conj_im, Complex.zero_re, Complex.zero_im, neg_zero, zero_mul, mul_zero,
          add_zero, z]
        have : r1 ≠ 0 := hr1_pos.ne'; field_simp
      · simp only [Fin.reduceFinMk, gramKVec, higgsNormSq, Matrix.cons_val_zero,
          Matrix.cons_val_one, Complex.normSq_apply, Complex.zero_re,
          Complex.zero_im, mul_zero, add_zero]
        have : r1 * r1 = a := by rw [← sq]; exact hr1_sq
        have h2 : r2 * r2 = b - Complex.normSq z := by rw [← sq]; exact hr2_sq
        have hz2 : z.re * z.re + z.im * z.im = Complex.normSq z := by rw [Complex.normSq_apply]
        dsimp [a, b] at this h2 ⊢; linarith

/-- T4: Exact Gram-vector representation of the full 2HDM potential (Eq. 6 / Snippet 15). -/
theorem potential_eq_gram (P : TwoHDMParams) (H : TwoHiggsDoublet) :
    potential P H =
      xi0 P * gramK0 H + vec3Dot (xiVec P) (gramKVec H)
      + eta00 P * (gramK0 H) ^ 2
      + 2 * gramK0 H * vec3Dot (eta0Vec P) (gramKVec H)
      + vec3Dot (gramKVec H) (etaMat P *ᵥ gramKVec H) := by
  unfold potential massTerm quarticTerm xi0 xiVec eta00 eta0Vec etaMat gramK0 gramKVec
    vec3Dot Matrix.mulVec dotProduct
  simp only [Fin.sum_univ_three, Matrix.of_apply, Complex.mul_re, Complex.mul_im,
    Complex.ofReal_re, Complex.ofReal_im, Complex.normSq_apply, sq]
  ring

/-- T5: Exact equivalence between full 2HDM stability and Tooby-Smith's Eq. (15) `BallStable`
    (Snippet 21). -/
theorem potentialIsStable_iff_ballStable (P : TwoHDMParams) :
    PotentialIsStable P ↔ BallStable (xi0 P) (xiVec P) (eta00 P) (eta0Vec P) (etaMat P) := by
  constructor
  · rintro ⟨c₀, hc₀⟩
    have hcone_bound : ∀ K0 : ℝ, 0 < K0 → ∀ k : Fin 3 → ℝ, vec3NormSq k ≤ 1 →
        c₀ ≤ K0 * J2 (xi0 P) (xiVec P) k + K0 ^ 2 * J4 (eta00 P) (eta0Vec P) (etaMat P) k := by
      intro K0 hK0 k hk
      have hKcone : vec3NormSq (K0 • k) ≤ K0 ^ 2 := by
        rw [vec3NormSq_smul]; nlinarith [sq_nonneg K0]
      obtain ⟨H, hH0, hHK⟩ := gramVector_surjective K0 (K0 • k) hK0.le hKcone
      have hV := hc₀ H
      rw [potential_eq_gram, hH0, hHK] at hV
      have heq : xi0 P * K0 + vec3Dot (xiVec P) (K0 • k) + eta00 P * K0 ^ 2 +
          2 * K0 * vec3Dot (eta0Vec P) (K0 • k) + vec3Dot (K0 • k) (etaMat P *ᵥ (K0 • k)) =
          K0 * J2 (xi0 P) (xiVec P) k + K0 ^ 2 * J4 (eta00 P) (eta0Vec P) (etaMat P) k := by
        unfold J2 J4
        rw [vec3Dot_smul_right, vec3Dot_smul_right, mulVec_smul3, vec3Dot_smul_left,
          vec3Dot_smul_right]
        ring
      linarith
    refine ⟨max (-c₀) 0, le_max_right _ _, ?_⟩
    intro k hk
    have h4 : 0 ≤ J4 (eta00 P) (eta0Vec P) (etaMat P) k := by
      by_contra hneg; push Not at hneg
      set a := J2 (xi0 P) (xiVec P) k
      set b := J4 (eta00 P) (eta0Vec P) (etaMat P) k
      let K0 : ℝ := max 1 ((|a| + |c₀| + 1) / (-b))
      have hK0_pos : 0 < K0 := lt_of_lt_of_le (by norm_num) (le_max_left _ _)
      have hK0_ge1 : 1 ≤ K0 := le_max_left _ _
      have hK0_ge : |a| + |c₀| + 1 ≤ (-b) * K0 := by
        have h1 : (|a| + |c₀| + 1) / (-b) ≤ K0 := le_max_right 1 _
        have h2 := (div_le_iff₀ (by linarith : 0 < -b)).mp h1
        linarith
      have h1 := hcone_bound K0 hK0_pos k hk
      change c₀ ≤ K0 * a + K0 ^ 2 * b at h1
      have ha_le : a * K0 ≤ |a| * K0 := by nlinarith only [le_abs_self a, hK0_pos]
      have hc_le : -c₀ ≤ |c₀| := neg_le_abs c₀
      have hK0_ge2 : (|a| + |c₀| + 1) * K0 ≤ (-b) * K0 ^ 2 := by nlinarith only [hK0_ge, hK0_pos]
      have hcc : |c₀| ≤ |c₀| * K0 := by nlinarith only [abs_nonneg c₀, hK0_ge1]
      nlinarith only [h1, hK0_ge2, ha_le, hc_le, hcc, hK0_ge1]
    refine ⟨h4, ?_⟩
    intro h2neg
    by_cases h40 : J4 (eta00 P) (eta0Vec P) (etaMat P) k = 0
    · let K0 : ℝ := (|c₀| + 1) / (-J2 (xi0 P) (xiVec P) k)
      have hK0_pos : 0 < K0 := div_pos (by positivity) (by linarith)
      have h1 := hcone_bound K0 hK0_pos k hk
      rw [h40, mul_zero, add_zero] at h1
      have hmul : K0 * J2 (xi0 P) (xiVec P) k = -(|c₀| + 1) := by
        dsimp [K0]; have hne : J2 (xi0 P) (xiVec P) k ≠ 0 := by linarith
        field_simp
      have := neg_le_abs c₀
      linarith
    · have h4pos : 0 < J4 (eta00 P) (eta0Vec P) (etaMat P) k := lt_of_le_of_ne h4 (Ne.symm h40)
      let K0 : ℝ := -J2 (xi0 P) (xiVec P) k / (2 * J4 (eta00 P) (eta0Vec P) (etaMat P) k)
      have hK0_pos : 0 < K0 := div_pos (by linarith) (by linarith)
      have h1 := hcone_bound K0 hK0_pos k hk
      have hval : K0 * J2 (xi0 P) (xiVec P) k + K0 ^ 2 * J4 (eta00 P) (eta0Vec P) (etaMat P) k =
          -(J2 (xi0 P) (xiVec P) k) ^ 2 / (4 * J4 (eta00 P) (eta0Vec P) (etaMat P) k) := by
        dsimp [K0]; field_simp; ring
      rw [hval] at h1
      have hdiv_le : (J2 (xi0 P) (xiVec P) k) ^ 2 / (4 * J4 (eta00 P) (eta0Vec P) (etaMat P) k) ≤ -c₀ := by
        have hneg_div : -(J2 (xi0 P) (xiVec P) k) ^ 2 / (4 * J4 (eta00 P) (eta0Vec P) (etaMat P) k) =
            -((J2 (xi0 P) (xiVec P) k) ^ 2 / (4 * J4 (eta00 P) (eta0Vec P) (etaMat P) k)) := by ring
        linarith
      have hbound : (J2 (xi0 P) (xiVec P) k) ^ 2 ≤ (-c₀) * (4 * J4 (eta00 P) (eta0Vec P) (etaMat P) k) := by
        exact (div_le_iff₀ (by linarith : (0 : ℝ) < 4 * J4 (eta00 P) (eta0Vec P) (etaMat P) k)).mp hdiv_le
      have hmax : -c₀ ≤ max (-c₀) 0 := le_max_left _ _
      nlinarith
  · rintro ⟨c, hc, hball⟩
    refine ⟨-c, ?_⟩
    intro H
    rw [potential_eq_gram]
    obtain ⟨hK0, hKcone⟩ := gramVector_in_lightcone H
    by_cases hK0_zero : gramK0 H = 0
    · have hKv0 : gramKVec H = 0 := by
        rw [hK0_zero] at hKcone
        exact (vec3NormSq_eq_zero_iff _).mp (le_antisymm (by linarith) (vec3NormSq_nonneg _))
      rw [hK0_zero, hKv0, Matrix.mulVec_zero]
      have hz0 : vec3Dot (xiVec P) 0 = 0 := by simp [vec3Dot]
      have hz1 : vec3Dot (eta0Vec P) 0 = 0 := by simp [vec3Dot]
      have hz2 : vec3Dot 0 0 = 0 := by simp [vec3Dot]
      rw [hz0, hz1, hz2]; norm_num; linarith
    · have hK0_pos : 0 < gramK0 H := lt_of_le_of_ne hK0 (Ne.symm hK0_zero)
      let k : Fin 3 → ℝ := (1 / gramK0 H) • gramKVec H
      have hk_ball : vec3NormSq k ≤ 1 := by
        dsimp [k]; rw [vec3NormSq_smul]
        have : (1 / gramK0 H) ^ 2 * vec3NormSq (gramKVec H) =
            vec3NormSq (gramKVec H) / (gramK0 H) ^ 2 := by ring
        rw [this, div_le_one (sq_pos_of_pos hK0_pos)]
        exact hKcone
      have hK_eq : gramKVec H = gramK0 H • k := by
        ext i; dsimp [k]
        have : gramK0 H ≠ 0 := hK0_pos.ne'; field_simp
      have hV_eq : xi0 P * gramK0 H + vec3Dot (xiVec P) (gramKVec H) + eta00 P * (gramK0 H) ^ 2 +
          2 * gramK0 H * vec3Dot (eta0Vec P) (gramKVec H) +
          vec3Dot (gramKVec H) (etaMat P *ᵥ gramKVec H) =
          gramK0 H * J2 (xi0 P) (xiVec P) k + (gramK0 H) ^ 2 * J4 (eta00 P) (eta0Vec P) (etaMat P) k := by
        conv_lhs => rw [hK_eq]
        unfold J2 J4
        simp only [vec3Dot_smul_right, vec3Dot_smul_left, mulVec_smul3]
        ring
      rw [hV_eq]
      obtain ⟨h4, h2⟩ := hball k hk_ball
      by_cases hJ2 : J2 (xi0 P) (xiVec P) k < 0
      · have hsq := h2 hJ2
        by_cases hc0 : c = 0
        · rw [hc0] at hsq; nlinarith
        · have hc_pos : 0 < c := lt_of_le_of_ne hc (Ne.symm hc0)
          have hcomp : 4 * c * (gramK0 H * J2 (xi0 P) (xiVec P) k +
              (gramK0 H) ^ 2 * J4 (eta00 P) (eta0Vec P) (etaMat P) k + c) =
              (2 * c + gramK0 H * J2 (xi0 P) (xiVec P) k) ^ 2 +
              (gramK0 H) ^ 2 * (4 * c * J4 (eta00 P) (eta0Vec P) (etaMat P) k -
                (J2 (xi0 P) (xiVec P) k) ^ 2) := by ring
          have hnn : 0 ≤ 4 * c * (gramK0 H * J2 (xi0 P) (xiVec P) k +
              (gramK0 H) ^ 2 * J4 (eta00 P) (eta0Vec P) (etaMat P) k + c) := by
            rw [hcomp]; nlinarith [sq_nonneg (2 * c + gramK0 H * J2 (xi0 P) (xiVec P) k),
              sq_nonneg (gramK0 H)]
          nlinarith
      · push Not at hJ2; nlinarith

/-- T6: Weak stability (`J₄ = 0 → J₂ > 0` on `B³`) is unconditionally sufficient for `BallStable`. -/
theorem weaklyStable_implies_ballStable {ξ0 η00 : ℝ} {ξ η0 : Fin 3 → ℝ}
    {E : Matrix (Fin 3) (Fin 3) ℝ}
    (hw : WeaklyStable ξ0 ξ η00 η0 E) :
    BallStable ξ0 ξ η00 η0 E := by
  refine ballStable_of_local (fun k hk => (hw k hk).1) ?_
  intro k₀ hk₀
  obtain ⟨h4, h2⟩ := hw k₀ hk₀
  by_cases h40 : J4 η00 η0 E k₀ = 0
  · have h2pos : 0 < J2 ξ0 ξ k₀ := h2 h40
    refine ⟨{k | 0 < J2 ξ0 ξ k}, isOpen_lt continuous_const (continuous_J2 ξ0 ξ), h2pos,
      0, le_refl 0, fun k hkU _ hneg => by exfalso; exact not_lt.mpr (le_of_lt hkU) hneg⟩
  · have h4pos : 0 < J4 η00 η0 E k₀ := lt_of_le_of_ne h4 (Ne.symm h40)
    let U : Set (Fin 3 → ℝ) :=
      {k | J4 η00 η0 E k₀ / 2 < J4 η00 η0 E k} ∩ {k | |J2 ξ0 ξ k| < |J2 ξ0 ξ k₀| + 1}
    have hU_open : IsOpen U :=
      (isOpen_lt continuous_const (continuous_J4 η00 η0 E)).inter
        (isOpen_lt (continuous_abs.comp (continuous_J2 ξ0 ξ)) continuous_const)
    have hU_mem : k₀ ∈ U := ⟨show J4 η00 η0 E k₀ / 2 < J4 η00 η0 E k₀ by linarith,
      show |J2 ξ0 ξ k₀| < |J2 ξ0 ξ k₀| + 1 by linarith⟩
    refine ⟨U, hU_open, hU_mem, (|J2 ξ0 ξ k₀| + 1) ^ 2 / (2 * J4 η00 η0 E k₀), by positivity, ?_⟩
    intro k hkU _ _
    have h4k : J4 η00 η0 E k₀ / 2 < J4 η00 η0 E k := hkU.1
    have h2k : |J2 ξ0 ξ k| < |J2 ξ0 ξ k₀| + 1 := hkU.2
    have hsq : (J2 ξ0 ξ k) ^ 2 ≤ (|J2 ξ0 ξ k₀| + 1) ^ 2 := by
      rw [← sq_abs]; nlinarith [abs_nonneg (J2 ξ0 ξ k)]
    have hmul : 4 * ((|J2 ξ0 ξ k₀| + 1) ^ 2 / (2 * J4 η00 η0 E k₀)) * (J4 η00 η0 E k₀ / 2) =
        (|J2 ξ0 ξ k₀| + 1) ^ 2 := by field_simp; ring
    have hmon : 4 * ((|J2 ξ0 ξ k₀| + 1) ^ 2 / (2 * J4 η00 η0 E k₀)) * (J4 η00 η0 E k₀ / 2) ≤
        4 * ((|J2 ξ0 ξ k₀| + 1) ^ 2 / (2 * J4 η00 η0 E k₀)) * J4 η00 η0 E k :=
      mul_le_mul_of_nonneg_left h4k.le (by positivity)
    linarith

/-- T7 (Boundary Localization of the Maniatis et al. Error): If `J₄` vanishes at *any* interior
    point `‖k₀‖² < 1` with `J₂(k₀) = 0`, then Condition C alone implies `BallStable`. -/
theorem interior_zero_conditionC_implies_ballStable {ξ0 η00 : ℝ} {ξ η0 : Fin 3 → ℝ}
    {E : Matrix (Fin 3) (Fin 3) ℝ} (hEsymm : Eᵀ = E)
    (hC : ConditionC ξ0 ξ η00 η0 E)
    (k₀ : Fin 3 → ℝ) (hint : vec3NormSq k₀ < 1)
    (h4 : J4 η00 η0 E k₀ = 0) (h2 : J2 ξ0 ξ k₀ = 0) :
    BallStable ξ0 ξ η00 η0 E := by
  have hmargin : 0 < 1 - vec3NormSq k₀ := by linarith
  have hsmall_ball : ∀ h : Fin 3 → ℝ, ∃ δ > 0, ∀ t : ℝ, |t| < δ → vec3NormSq (k₀ + t • h) ≤ 1 := by
    intro h
    let M := 2 * |vec3Dot k₀ h| + vec3NormSq h + 1
    have hM : 0 < M := by have := vec3NormSq_nonneg h; positivity
    refine ⟨min 1 ((1 - vec3NormSq k₀) / M), lt_min (by norm_num) (div_pos hmargin hM), ?_⟩
    intro t ht
    have ht1 : |t| < 1 := lt_of_lt_of_le ht (min_le_left _ _)
    have htM : M * |t| < 1 - vec3NormSq k₀ := by
      have := (lt_div_iff₀ hM).mp (lt_of_lt_of_le ht (min_le_right 1 ((1 - vec3NormSq k₀) / M)))
      linarith
    rw [vec3NormSq_add, vec3Dot_smul_right, vec3NormSq_smul]
    have h1 : 2 * (t * vec3Dot k₀ h) ≤ 2 * |vec3Dot k₀ h| * |t| := by
      have : t * vec3Dot k₀ h ≤ |t| * |vec3Dot k₀ h| := by
        rw [← abs_mul]; exact le_abs_self _
      linarith
    have h2' : t ^ 2 * vec3NormSq h ≤ vec3NormSq h * |t| := by
      have : t ^ 2 ≤ |t| := by rw [← sq_abs]; nlinarith [abs_nonneg t]
      nlinarith [vec3NormSq_nonneg h]
    nlinarith [abs_nonneg t]
  have hgrad_psd : ∀ h : Fin 3 → ℝ,
      vec3Dot (gradJ4 η0 E k₀) h = 0 ∧ 0 ≤ vec3Dot h (E *ᵥ h) := by
    intro h
    obtain ⟨δ, hδ, hball⟩ := hsmall_ball h
    apply local_quad_nonneg_force hδ
    intro t ht
    have hnn := (hC (k₀ + t • h) (hball t ht)).1
    rw [J4_taylor hEsymm, h4, zero_add, vec3Dot_smul_right, mulVec_smul3,
      vec3Dot_smul_left, vec3Dot_smul_right] at hnn
    linarith
  have hker : ∀ h : Fin 3 → ℝ, vec3Dot h (E *ᵥ h) = 0 → vec3Dot ξ h = 0 := by
    intro h hh0
    obtain ⟨δ, hδ, hball⟩ := hsmall_ball h
    have ht : |δ / 2| < δ := by rw [abs_of_pos (by linarith)]; linarith
    have htp : J4 η00 η0 E (k₀ + (δ / 2) • h) = 0 := by
      rw [J4_taylor hEsymm, h4, zero_add, vec3Dot_smul_right, (hgrad_psd h).1,
        mulVec_smul3, vec3Dot_smul_left, vec3Dot_smul_right, hh0]; ring
    have htm : J4 η00 η0 E (k₀ + (-(δ / 2)) • h) = 0 := by
      rw [J4_taylor hEsymm, h4, zero_add, vec3Dot_smul_right, (hgrad_psd h).1,
        mulVec_smul3, vec3Dot_smul_left, vec3Dot_smul_right, hh0]; ring
    have hp := (hC _ (hball (δ / 2) ht)).2 htp
    have hm := (hC _ (hball (-(δ / 2)) (by rw [abs_neg]; exact ht))).2 htm
    rw [J2_shift, h2, zero_add, vec3Dot_smul_right] at hp hm
    nlinarith
  obtain ⟨K, hK, hdom⟩ := psd_3d_domination hEsymm (fun h => (hgrad_psd h).2) hker
  refine ⟨K / 4, by positivity, ?_⟩
  intro k hk
  refine ⟨(hC k hk).1, ?_⟩
  intro _
  have hdiff : k = k₀ + (k - k₀) := by ext i; simp
  rw [hdiff, J2_shift, h2, zero_add, J4_taylor hEsymm, h4, zero_add, (hgrad_psd (k - k₀)).1,
    zero_add]
  have := hdom (k - k₀)
  linarith

/-- T8 (Exact Degenerate-Tangent Identity on `B³`): At a boundary zero `k₀ ∈ S²` with orthonormal
    tangent basis `{u₂, u₃}` where `Q_tan(k₀; u₂) = 0`, `∇J₄(k₀) = -α k₀`, `u₂ᵀ E u₃ = 0`, and
    `k₀ᵀ E u₂ = 0`, `J₄(k)` decomposes identically as
    `(α/2)(1 - ‖k‖²) + (k₀ᵀ E k₀ + α/2) r² - 2 (k₀ᵀ E u₃) r c₃ + (u₃ᵀ E u₃ + α/2) c₃²`. -/
theorem boundary_deg_qtan_identity {η00 : ℝ} {η0 : Fin 3 → ℝ}
    {E : Matrix (Fin 3) (Fin 3) ℝ} (hEsymm : Eᵀ = E)
    {k₀ u₂ u₃ : Fin 3 → ℝ}
    (hk₀ : vec3NormSq k₀ = 1) (hu₂ : vec3NormSq u₂ = 1) (hu₃ : vec3NormSq u₃ = 1)
    (hk₂ : vec3Dot k₀ u₂ = 0) (hk₃ : vec3Dot k₀ u₃ = 0) (h₂₃ : vec3Dot u₂ u₃ = 0)
    (hJ40 : J4 η00 η0 E k₀ = 0)
    (hg₂ : vec3Dot (gradJ4 η0 E k₀) u₂ = 0) (hg₃ : vec3Dot (gradJ4 η0 E k₀) u₃ = 0)
    (hQ₂ : QTan η0 E k₀ u₂ = 0)
    (hE₂₃ : vec3Dot u₂ (E *ᵥ u₃) = 0) (hEk₂ : vec3Dot k₀ (E *ᵥ u₂) = 0)
    (k : Fin 3 → ℝ) :
    let α := -vec3Dot (gradJ4 η0 E k₀) k₀
    let r := 1 - vec3Dot k₀ k
    let c₃ := vec3Dot u₃ k
    J4 η00 η0 E k =
      (α / 2) * (1 - vec3NormSq k)
      + (vec3Dot k₀ (E *ᵥ k₀) + α / 2) * r ^ 2
      - 2 * vec3Dot k₀ (E *ᵥ u₃) * r * c₃
      + (vec3Dot u₃ (E *ᵥ u₃) + α / 2) * c₃ ^ 2 := by
  intro α r c₃
  set c₂ := vec3Dot u₂ k
  have hhexp : k = k₀ + ((-r) • k₀ + c₂ • u₂ + c₃ • u₃) := by
    have hexp := orthonormal_expand hk₀ hu₂ hu₃ hk₂ hk₃ h₂₃ k
    ext i
    have hi := congr_fun hexp i
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, r, c₂, c₃] at hi ⊢
    linarith
  have hnorm := orthonormal_normSq hk₀ hu₂ hu₃ hk₂ hk₃ h₂₃ k
  have hs : 1 - vec3NormSq k = 2 * r - r ^ 2 - c₂ ^ 2 - c₃ ^ 2 := by
    rw [hnorm]; dsimp [r, c₂, c₃]; ring
  have hE22 : vec3Dot u₂ (E *ᵥ u₂) = -(α / 2) := by
    unfold QTan at hQ₂; rw [hu₂] at hQ₂; dsimp [α]; linarith
  have hsym₁₂ := vec3Dot_symm_mulVec hEsymm u₂ k₀
  have hsym₁₃ := vec3Dot_symm_mulVec hEsymm u₃ k₀
  have hsym₂₃ := vec3Dot_symm_mulVec hEsymm u₃ u₂
  conv_lhs => rw [hhexp]
  rw [J4_taylor hEsymm, hJ40, zero_add]
  simp only [mulVec_add3, mulVec_smul3, vec3Dot_add_left, vec3Dot_add_right,
    vec3Dot_smul_left, vec3Dot_smul_right, hg₂, hg₃, hE22, hE₂₃, hEk₂, hsym₁₂, hsym₁₃, hsym₂₃]
  rw [hs]; dsimp [α]; ring

/-- T9 (Main Theorem, Part 1): Exact equivalence between `BallStable` (`∃ c ≥ 0, ∀ k ∈ B³`) and
    the pure-universal tangent-cone condition `PureForallTangentStable` (zero `∃ c`). -/
theorem ballStable_iff_pureForallTangentStable {ξ0 η00 : ℝ} {ξ η0 : Fin 3 → ℝ}
    {E : Matrix (Fin 3) (Fin 3) ℝ} (hEsymm : Eᵀ = E) :
    BallStable ξ0 ξ η00 η0 E ↔ PureForallTangentStable ξ0 ξ η00 η0 E := by
  constructor
  · rintro ⟨c, hc, hball⟩
    refine ⟨fun k hk => ⟨(hball k hk).1, fun h40 => ?_⟩, ?_⟩
    · by_contra hneg; push Not at hneg
      have hsq := (hball k hk).2 hneg; rw [h40, mul_zero] at hsq; nlinarith
    · intro k₀ u hk₀ hJ40 hJ20 hku hQ0
      by_contra hξne
      have hu_ne : vec3NormSq u ≠ 0 := by
        intro h0; have hu0 := (vec3NormSq_eq_zero_iff u).mp h0; subst hu0
        exact hξne (by simp [vec3Dot])
      have hu_pos : 0 < vec3NormSq u := lt_of_le_of_ne (vec3NormSq_nonneg u) (Ne.symm hu_ne)
      let r := Real.sqrt (vec3NormSq u)
      have hr_pos : 0 < r := Real.sqrt_pos.mpr hu_pos
      have hr_sq : r ^ 2 = vec3NormSq u := Real.sq_sqrt hu_pos.le
      let sgn : ℝ := if vec3Dot ξ u < 0 then 1 else -1
      let u1 : Fin 3 → ℝ := (sgn / r) • u
      have hsgn2 : sgn ^ 2 = 1 := by dsimp [sgn]; split_ifs <;> norm_num
      have hu1_norm : vec3NormSq u1 = 1 := by
        dsimp [u1]; rw [vec3NormSq_smul, div_pow, hsgn2]; field_simp; linarith
      have hu1_perp : vec3Dot k₀ u1 = 0 := by
        dsimp [u1]; rw [vec3Dot_smul_right, hku, mul_zero]
      have hu1_Q : QTan η0 E k₀ u1 = 0 := by
        dsimp [u1, QTan]; rw [mulVec_smul3, vec3Dot_smul_left, vec3Dot_smul_right,
          vec3NormSq_smul]; unfold QTan at hQ0
        have : (sgn / r) ^ 2 * (vec3Dot u (E *ᵥ u) - 1 / 2 * vec3Dot (gradJ4 η0 E k₀) k₀ * vec3NormSq u) = 0 := by
          rw [hQ0, mul_zero]
        linarith
      have hξu1_neg : vec3Dot ξ u1 < 0 := by
        dsimp [u1, sgn]; rw [vec3Dot_smul_right]
        split_ifs with hlt
        · exact mul_neg_of_pos_of_neg (div_pos (by norm_num) hr_pos) hlt
        · push Not at hlt
          have hgt : 0 < vec3Dot ξ u := lt_of_le_of_ne hlt (Ne.symm hξne)
          exact mul_neg_of_neg_of_pos (div_neg_of_neg_of_pos (by norm_num) hr_pos) hgt
      obtain ⟨hbf1, _, _, hbf4⟩ := boundary_facts hEsymm (fun k hk => (hball k hk).1) hk₀ hJ40
      have hg1 : vec3Dot (gradJ4 η0 E k₀) u1 = 0 := hbf1 u1 hu1_perp
      have hb1 : vec3Dot k₀ (E *ᵥ u1) = 0 := hbf4 u1 hu1_perp hu1_Q
      set s := vec3Dot ξ u1
      set p := vec3Dot ξ k₀
      set C4 := vec3Dot k₀ (E *ᵥ k₀) - (1 / 2) * vec3Dot (gradJ4 η0 E k₀) k₀
      let τ : ℝ := min ((-s) / (2 * (|p| + 1))) (|s| / (2 * Real.sqrt (16 * c * (|C4| + 1) + 1)))
      have hτ_pos : 0 < τ := lt_min (div_pos (by linarith) (by positivity))
        (div_pos (abs_pos.mpr hξu1_neg.ne) (by positivity))
      have hγ_norm : vec3NormSq (stereoCurve k₀ u1 τ) = 1 :=
        stereoCurve_normSq hk₀ hu1_norm hu1_perp τ
      have hJ2_γ : J2 ξ0 ξ (stereoCurve k₀ u1 τ) = (2 * τ / (1 + τ ^ 2)) * (s - τ * p) := by
        have hdiff : stereoCurve k₀ u1 τ =
            k₀ + (((-2 * τ ^ 2) / (1 + τ ^ 2)) • k₀ + ((2 * τ) / (1 + τ ^ 2)) • u1) := by
          ext i; simp only [stereoCurve, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
          have : 1 + τ ^ 2 ≠ 0 := by positivity
          field_simp; ring
        rw [hdiff, J2_shift, hJ20, zero_add, vec3Dot_add_right, vec3Dot_smul_right,
          vec3Dot_smul_right]
        have : 1 + τ ^ 2 ≠ 0 := by positivity
        dsimp [s, p]; field_simp; ring
      have hJ4_γ : J4 η00 η0 E (stereoCurve k₀ u1 τ) = 4 * τ ^ 4 * C4 / (1 + τ ^ 2) ^ 2 := by
        have hsc := stereoCurve_J4_scaled hEsymm hu1_norm hJ40 τ
        rw [hg1, hu1_Q, hb1] at hsc
        have hd : (1 + τ ^ 2) ^ 2 ≠ 0 := by positivity
        dsimp [C4]; rw [eq_div_iff hd]; linarith
      have hsp_lt : s - τ * p ≤ s / 2 := by
        have h1 : τ ≤ (-s) / (2 * (|p| + 1)) := min_le_left _ _
        have h2 : (|p| + 1) * τ ≤ (-s) / 2 := by
          have := (le_div_iff₀ (by positivity : (0 : ℝ) < 2 * (|p| + 1))).mp h1; linarith
        have h3 : -(τ * p) ≤ |p| * τ := by have := neg_le_abs p; nlinarith
        linarith
      have hJ2_neg : J2 ξ0 ξ (stereoCurve k₀ u1 τ) < 0 := by
        rw [hJ2_γ]; exact mul_neg_of_pos_of_neg (by positivity) (by linarith)
      have hbound := (hball _ (le_of_eq hγ_norm)).2 hJ2_neg
      rw [hJ2_γ, hJ4_γ] at hbound
      have hd_pos : 0 < (1 + τ ^ 2) ^ 2 := by positivity
      have hd_ne : 1 + τ ^ 2 ≠ 0 := by positivity
      have hscaled : 4 * τ ^ 2 * (s - τ * p) ^ 2 ≤ 16 * c * τ ^ 4 * C4 := by
        have hL2 : ((2 * τ / (1 + τ ^ 2)) * (s - τ * p)) ^ 2 =
            (4 * τ ^ 2 * (s - τ * p) ^ 2) / (1 + τ ^ 2) ^ 2 := by field_simp; ring
        have hR : 4 * c * (4 * τ ^ 4 * C4 / (1 + τ ^ 2) ^ 2) =
            (16 * c * τ ^ 4 * C4) / (1 + τ ^ 2) ^ 2 := by field_simp; ring
        rw [hL2, hR] at hbound
        exact (div_le_div_iff_of_pos_right hd_pos).mp hbound
      have hdiv : (s - τ * p) ^ 2 ≤ 4 * c * C4 * τ ^ 2 := by
        have h4t : 0 < 4 * τ ^ 2 := by positivity
        nlinarith only [hscaled, h4t]
      have hleft : s ^ 2 / 4 ≤ (s - τ * p) ^ 2 := by nlinarith only [hsp_lt, hξu1_neg]
      have hτ2_le : τ ^ 2 ≤ s ^ 2 / (4 * (16 * c * (|C4| + 1) + 1)) := by
        have h1 : τ ≤ |s| / (2 * Real.sqrt (16 * c * (|C4| + 1) + 1)) := min_le_right _ _
        have hsq1 : τ ^ 2 ≤ (|s| / (2 * Real.sqrt (16 * c * (|C4| + 1) + 1))) ^ 2 :=
          pow_le_pow_left₀ hτ_pos.le h1 2
        have hsr : (Real.sqrt (16 * c * (|C4| + 1) + 1)) ^ 2 = 16 * c * (|C4| + 1) + 1 :=
          Real.sq_sqrt (by positivity)
        have hsimp : (|s| / (2 * Real.sqrt (16 * c * (|C4| + 1) + 1))) ^ 2 =
            s ^ 2 / (4 * (16 * c * (|C4| + 1) + 1)) := by
          rw [div_pow, sq_abs, mul_pow, hsr]; ring
        linarith only [hsq1, hsimp]
      have hright : 4 * c * C4 * τ ^ 2 < s ^ 2 / 4 := by
        have hC_le : 4 * c * C4 ≤ 4 * c * (|C4| + 1) := by
          have := le_abs_self C4; nlinarith only [this, hc]
        have h1 : 4 * c * C4 * τ ^ 2 ≤ 4 * c * (|C4| + 1) * (s ^ 2 / (4 * (16 * c * (|C4| + 1) + 1))) := by
          have hstep1 : 4 * c * C4 * τ ^ 2 ≤ 4 * c * (|C4| + 1) * τ ^ 2 := by
            nlinarith only [hC_le, sq_nonneg τ]
          have hstep2 := mul_le_mul_of_nonneg_left hτ2_le (by positivity : 0 ≤ 4 * c * (|C4| + 1))
          linarith only [hstep1, hstep2]
        have hden : 0 < 4 * (16 * c * (|C4| + 1) + 1) := by positivity
        have hstrict : 4 * c * (|C4| + 1) * (s ^ 2 / (4 * (16 * c * (|C4| + 1) + 1))) < s ^ 2 / 4 := by
          rw [mul_div_assoc', div_lt_div_iff₀ hden (by norm_num : (0 : ℝ) < 4)]
          have hs2 : 0 < s ^ 2 := sq_pos_of_ne_zero hξu1_neg.ne
          have hA : 0 ≤ c * (|C4| + 1) := mul_nonneg hc (by positivity)
          nlinarith only [hs2, hA]
        linarith only [h1, hstrict]
      linarith only [hdiv, hleft, hright]
  · rintro ⟨hC, hD⟩
    refine ballStable_of_local (fun k hk => (hC k hk).1) ?_
    intro k₀ hk₀
    by_cases h40 : J4 η00 η0 E k₀ = 0
    · have h2nn : 0 ≤ J2 ξ0 ξ k₀ := (hC k₀ hk₀).2 h40
      by_cases h20 : J2 ξ0 ξ k₀ = 0
      · by_cases hbd : vec3NormSq k₀ = 1
        · obtain ⟨_, halpha, hbf3, _⟩ :=
            boundary_facts hEsymm (fun k hk => (hC k hk).1) hbd h40
          by_cases hqdeg : ∃ u₂ : Fin 3 → ℝ, vec3Dot k₀ u₂ = 0 ∧ vec3NormSq u₂ = 1 ∧ QTan η0 E k₀ u₂ = 0
          · obtain ⟨u₂, hk₂, hu₂, hQ₂⟩ := hqdeg
            obtain ⟨cg, hcg, hgb⟩ :=
              local_bound_boundary_deg hEsymm hC hD hbd h40 h20 hk₂ hu₂ hQ₂
            exact ⟨Set.univ, isOpen_univ, trivial, cg, hcg, fun k _ hk hneg => hgb k hk hneg⟩
          · push Not at hqdeg
            have hqpos : ∀ u : Fin 3 → ℝ, vec3Dot k₀ u = 0 → vec3NormSq u = 1 → 0 < QTan η0 E k₀ u :=
              fun u hku hu => lt_of_le_of_ne (hbf3 u hku) (Ne.symm (hqdeg u hku hu))
            obtain ⟨u₀_ex, hu₀_norm, hu₀_perp⟩ := exists_unit_perp k₀ hbd
            have hne_p : ({u : Fin 3 → ℝ | vec3Dot k₀ u = 0 ∧ vec3NormSq u = 1}).Nonempty :=
              ⟨u₀_ex, hu₀_perp, hu₀_norm⟩
            obtain ⟨u_min, hu_min, hmin_q⟩ :=
              (isCompact_S2_perp k₀).exists_isMinOn hne_p (continuous_QTan η0 E k₀).continuousOn
            set μ := QTan η0 E k₀ u_min
            have hμ_pos : 0 < μ := hqpos u_min hu_min.1 hu_min.2
            have hQ_ge : ∀ u : Fin 3 → ℝ, vec3Dot k₀ u = 0 → μ * vec3NormSq u ≤ QTan η0 E k₀ u := by
              intro u hku
              by_cases hu0 : vec3NormSq u = 0
              · have hu := (vec3NormSq_eq_zero_iff u).mp hu0; subst hu
                simp [QTan, vec3NormSq, vec3Dot]
              · have hpos : 0 < vec3NormSq u := lt_of_le_of_ne (vec3NormSq_nonneg u) (Ne.symm hu0)
                let r := Real.sqrt (vec3NormSq u)
                have hr_pos : 0 < r := Real.sqrt_pos.mpr hpos
                have hr_sq : r ^ 2 = vec3NormSq u := Real.sq_sqrt hpos.le
                let u1 := (1 / r) • u
                have hu1 : vec3Dot k₀ u1 = 0 ∧ vec3NormSq u1 = 1 :=
                  ⟨by dsimp [u1]; rw [vec3Dot_smul_right, hku, mul_zero],
                   by dsimp [u1]; rw [vec3NormSq_smul]; field_simp; linarith⟩
                have hle : μ ≤ QTan η0 E k₀ u1 := hmin_q hu1
                have hsc : QTan η0 E k₀ u1 = QTan η0 E k₀ u / vec3NormSq u := by
                  dsimp [u1, QTan]; rw [mulVec_smul3, vec3Dot_smul_left, vec3Dot_smul_right,
                    vec3NormSq_smul]
                  have : (1 / r) * ((1 / r) * vec3Dot u (E *ᵥ u)) -
                      1 / 2 * vec3Dot (gradJ4 η0 E k₀) k₀ * ((1 / r) ^ 2 * vec3NormSq u) =
                      (vec3Dot u (E *ᵥ u) - 1 / 2 * vec3Dot (gradJ4 η0 E k₀) k₀ * vec3NormSq u) / r ^ 2 := by
                    ring
                  rw [this, hr_sq]
                rw [hsc] at hle
                exact (le_div_iff₀ hpos).mp hle
            by_cases hα0 : -vec3Dot (gradJ4 η0 E k₀) k₀ = 0
            · obtain ⟨cg, hcg, hgb⟩ :=
                local_bound_boundary_alpha0 hEsymm hC hbd h40 h20 hα0 hμ_pos hQ_ge
              exact ⟨Set.univ, isOpen_univ, trivial, cg, hcg, fun k _ hk hneg => hgb k hk hneg⟩
            · have hα_pos : 0 < -vec3Dot (gradJ4 η0 E k₀) k₀ := lt_of_le_of_ne halpha (Ne.symm hα0)
              exact local_bound_boundary_alpha_pos hEsymm hC hbd h40 h20 hα_pos hμ_pos hQ_ge
        · have hint : vec3NormSq k₀ < 1 := lt_of_le_of_ne hk₀ hbd
          obtain ⟨cg, hcg, hgb⟩ :=
            interior_zero_conditionC_implies_ballStable hEsymm hC k₀ hint h40 h20
          exact ⟨Set.univ, isOpen_univ, trivial, cg, hcg, fun k _ hk hneg => (hgb k hk).2 hneg⟩
      · have h2pos : 0 < J2 ξ0 ξ k₀ := lt_of_le_of_ne h2nn (Ne.symm h20)
        exact ⟨{k | 0 < J2 ξ0 ξ k}, isOpen_lt continuous_const (continuous_J2 ξ0 ξ), h2pos,
          0, le_refl 0, fun k hkU _ hneg => by exfalso; exact not_lt.mpr (le_of_lt hkU) hneg⟩
    · have h4pos : 0 < J4 η00 η0 E k₀ := lt_of_le_of_ne (hC k₀ hk₀).1 (Ne.symm h40)
      let U : Set (Fin 3 → ℝ) :=
        {k | J4 η00 η0 E k₀ / 2 < J4 η00 η0 E k} ∩ {k | |J2 ξ0 ξ k| < |J2 ξ0 ξ k₀| + 1}
      have hU_open : IsOpen U :=
        (isOpen_lt continuous_const (continuous_J4 η00 η0 E)).inter
          (isOpen_lt (continuous_abs.comp (continuous_J2 ξ0 ξ)) continuous_const)
      refine ⟨U, hU_open,
        ⟨show J4 η00 η0 E k₀ / 2 < J4 η00 η0 E k₀ by linarith,
         show |J2 ξ0 ξ k₀| < |J2 ξ0 ξ k₀| + 1 by linarith⟩,
        (|J2 ξ0 ξ k₀| + 1) ^ 2 / (2 * J4 η00 η0 E k₀), by positivity, ?_⟩
      intro k hkU _ _
      have hk1 : J4 η00 η0 E k₀ / 2 < J4 η00 η0 E k := hkU.1
      have hk2 : |J2 ξ0 ξ k| < |J2 ξ0 ξ k₀| + 1 := hkU.2
      have hsq : (J2 ξ0 ξ k) ^ 2 ≤ (|J2 ξ0 ξ k₀| + 1) ^ 2 := by
        rw [← sq_abs]; nlinarith only [abs_nonneg (J2 ξ0 ξ k), hk2]
      have hmul : 4 * ((|J2 ξ0 ξ k₀| + 1) ^ 2 / (2 * J4 η00 η0 E k₀)) * (J4 η00 η0 E k₀ / 2) =
          (|J2 ξ0 ξ k₀| + 1) ^ 2 := by field_simp; ring
      have hmon : 4 * ((|J2 ξ0 ξ k₀| + 1) ^ 2 / (2 * J4 η00 η0 E k₀)) * (J4 η00 η0 E k₀ / 2) ≤
          4 * ((|J2 ξ0 ξ k₀| + 1) ^ 2 / (2 * J4 η00 η0 E k₀)) * J4 η00 η0 E k :=
        mul_le_mul_of_nonneg_left hk1.le (by positivity)
      linarith only [hsq, hmul, hmon]

/-- T10 (Main Theorem, Part 2): Exact elimination of the tangent quantifier `∀ u`, proving
    `PureForallTangentStable ↔ ThreeQuantifierStable` (`∀ k : Fin 3 → ℝ` only). -/
theorem pureForallTangentStable_iff_threeQuantifierStable {ξ0 η00 : ℝ} {ξ η0 : Fin 3 → ℝ}
    {E : Matrix (Fin 3) (Fin 3) ℝ} (hEsymm : Eᵀ = E) :
    PureForallTangentStable ξ0 ξ η00 η0 E ↔ ThreeQuantifierStable ξ0 ξ η00 η0 E := by
  have hpoint : ∀ k : Fin 3 → ℝ,
      (∀ y : Fin 3 → ℝ, vec3NormSq y ≤ 1 → 0 ≤ J4 η00 η0 E y) →
      vec3NormSq k = 1 → J4 η00 η0 E k = 0 →
      ((∀ u : Fin 3 → ℝ, vec3Dot k u = 0 → QTan η0 E k u = 0 → vec3Dot ξ u = 0) ↔
       (tanDet2 η0 E k = 0 →
         (tanTrace η0 E k = 0 → projPerp k ξ = 0) ∧
         (tanOp η0 E k *ᵥ projPerp k ξ = tanTrace η0 E k • projPerp k ξ))) := by
    intro k hnonneg hk hJ40
    obtain ⟨_, _, hbf3, _⟩ := boundary_facts hEsymm hnonneg hk hJ40
    obtain ⟨e₂, he₂, hke₂⟩ := exists_unit_perp k hk
    obtain ⟨he₃, hke₃, h₂₃⟩ := cross_orthonormal hk he₂ hke₂
    set e₃ := vec3Cross k e₂
    obtain ⟨htr, hdet, hTe₂, hTe₃⟩ := tanOp_basis_invariants hEsymm hk he₂ he₃ hke₂ hke₃ h₂₃
    set a := QTan η0 E k e₂
    set b := vec3Dot e₂ (E *ᵥ e₃)
    set d := QTan η0 E k e₃
    set s₂ := vec3Dot ξ e₂
    set s₃ := vec3Dot ξ e₃
    have hq_form : ∀ c₂ c₃ : ℝ,
        QTan η0 E k (c₂ • e₂ + c₃ • e₃) = a * c₂ ^ 2 + 2 * b * c₂ * c₃ + d * c₃ ^ 2 := by
      intro c₂ c₃
      have hperp : vec3Dot k (c₂ • e₂ + c₃ • e₃) = 0 := by
        rw [vec3Dot_add_right, vec3Dot_smul_right, vec3Dot_smul_right, hke₂, hke₃]; ring
      rw [← tanOp_quad_perp hperp, mulVec_add3, mulVec_smul3, mulVec_smul3, hTe₂, hTe₃]
      simp only [vec3Dot_add_left, vec3Dot_add_right, vec3Dot_smul_left, vec3Dot_smul_right,
        vec3Dot_self, he₂, he₃, h₂₃, vec3Dot_comm e₃ e₂]
      ring
    have hpsd2 : ∀ c₂ c₃ : ℝ, 0 ≤ a * c₂ ^ 2 + 2 * b * c₂ * c₃ + d * c₃ ^ 2 := by
      intro c₂ c₃
      rw [← hq_form]
      exact hbf3 _ (by rw [vec3Dot_add_right, vec3Dot_smul_right, vec3Dot_smul_right, hke₂, hke₃]; ring)
    have ha_nn : 0 ≤ a := by have := hpsd2 1 0; linarith only [this]
    have hd_nn : 0 ≤ d := by have := hpsd2 0 1; linarith only [this]
    have hdet_nn : 0 ≤ a * d - b ^ 2 := by
      by_cases hd0 : d = 0
      · have hb0 : b = 0 := by
          have hlin : ∀ t : ℝ, 0 ≤ (2 * b) * t + a * t ^ 2 := fun t => by
            have := hpsd2 t 1; rw [hd0] at this; linarith
          linarith [(quad_nonneg_force_linear hlin).1]
        rw [hd0, hb0]; norm_num
      · have hdpos : 0 < d := lt_of_le_of_ne hd_nn (Ne.symm hd0)
        have := hpsd2 d (-b); nlinarith only [this, hdpos]
    have hproj_exp : projPerp k ξ = s₂ • e₂ + s₃ • e₃ := by
      have hexp := orthonormal_expand hk he₂ he₃ hke₂ hke₃ h₂₃ (projPerp k ξ)
      have h1 : vec3Dot k (projPerp k ξ) = 0 := projPerp_dot_self hk
      have h2' : vec3Dot e₂ (projPerp k ξ) = s₂ := by
        dsimp [s₂]; simp only [projPerp, vec3Dot] at hke₂ ⊢
        linear_combination -(k 0 * ξ 0 + k 1 * ξ 1 + k 2 * ξ 2) * hke₂
      have h3' : vec3Dot e₃ (projPerp k ξ) = s₃ := by
        dsimp [s₃]; simp only [projPerp, vec3Dot] at hke₃ ⊢
        linear_combination -(k 0 * ξ 0 + k 1 * ξ 1 + k 2 * ξ 2) * hke₃
      rw [h1, h2', h3', zero_smul, zero_add] at hexp
      exact hexp
    have hTproj : tanOp η0 E k *ᵥ projPerp k ξ = (a * s₂ + b * s₃) • e₂ + (b * s₂ + d * s₃) • e₃ := by
      rw [hproj_exp, mulVec_add3, mulVec_smul3, mulVec_smul3, hTe₂, hTe₃]
      ext i; simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring
    have htrproj : tanTrace η0 E k • projPerp k ξ = ((a + d) * s₂) • e₂ + ((a + d) * s₃) • e₃ := by
      rw [htr, hproj_exp]; ext i; simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring
    have hlin_ind : ∀ x₂ x₃ y₂ y₃ : ℝ,
        x₂ • e₂ + x₃ • e₃ = y₂ • e₂ + y₃ • e₃ ↔ x₂ = y₂ ∧ x₃ = y₃ := by
      intro x₂ x₃ y₂ y₃
      constructor
      · intro heq
        have hd2 := congr_arg (vec3Dot e₂) heq
        have hd3 := congr_arg (vec3Dot e₃) heq
        simp only [vec3Dot_add_right, vec3Dot_smul_right, vec3Dot_self, he₂, he₃, h₂₃,
          vec3Dot_comm e₃ e₂] at hd2 hd3
        exact ⟨by linarith only [hd2], by linarith only [hd3]⟩
      · rintro ⟨rfl, rfl⟩; rfl
    constructor
    · intro hLHS hdet0
      rw [hdet] at hdet0
      have had : a * d = b ^ 2 := by linarith only [hdet0]
      rw [hTproj, htrproj, htr, hproj_exp, hlin_ind]
      constructor
      · intro htr0
        have ha0 : a = 0 := by linarith only [ha_nn, hd_nn, htr0]
        have hd0 : d = 0 := by linarith only [ha_nn, hd_nn, htr0]
        have hb0 : b = 0 := sq_eq_zero_iff.mp (by rw [ha0, zero_mul] at had; linarith only [had])
        have hs20 : s₂ = 0 := hLHS e₂ hke₂ (by dsimp [a] at ha0; exact ha0)
        have hs30 : s₃ = 0 := hLHS e₃ hke₃ (by dsimp [d] at hd0; exact hd0)
        rw [hs20, hs30]; simp
      · by_cases ha0 : a = 0
        · have hb0 : b = 0 := sq_eq_zero_iff.mp (by rw [ha0, zero_mul] at had; linarith only [had])
          have hs20 : s₂ = 0 := hLHS e₂ hke₂ (by dsimp [a] at ha0; exact ha0)
          rw [ha0, hb0, hs20]; constructor <;> ring
        · have hapos : 0 < a := lt_of_le_of_ne ha_nn (Ne.symm ha0)
          have hker_vec : s₂ * b - s₃ * a = 0 := by
            have hu_perp : vec3Dot k (b • e₂ + (-a) • e₃) = 0 := by
              rw [vec3Dot_add_right, vec3Dot_smul_right, vec3Dot_smul_right, hke₂, hke₃]; ring
            have hu_q : QTan η0 E k (b • e₂ + (-a) • e₃) = 0 := by
              rw [hq_form]; linear_combination a * had
            have h0 := hLHS _ hu_perp hu_q
            rw [vec3Dot_add_right, vec3Dot_smul_right, vec3Dot_smul_right] at h0
            dsimp [s₂, s₃]; linarith only [h0]
          constructor
          · have : a * (b * s₃ - d * s₂) = 0 := by
              calc a * (b * s₃ - d * s₂) = b * (s₃ * a) - (a * d) * s₂ := by ring
                _ = b * (s₂ * b) - b ^ 2 * s₂ := by rw [show s₃ * a = s₂ * b by linarith only [hker_vec], had]
                _ = 0 := by ring
            have hbd_eq : b * s₃ = d * s₂ := by
              have := (mul_eq_zero.mp this).resolve_left hapos.ne'; linarith only [this]
            linarith only [hbd_eq]
          · linarith only [hker_vec]
    · intro hRHS u hku hQu0
      have hu_exp : u = vec3Dot e₂ u • e₂ + vec3Dot e₃ u • e₃ := by
        have := orthonormal_expand hk he₂ he₃ hke₂ hke₃ h₂₃ u
        rw [hku, zero_smul, zero_add] at this; exact this
      set c₂ := vec3Dot e₂ u
      set c₃ := vec3Dot e₃ u
      rw [hu_exp, hq_form] at hQu0
      rw [hu_exp, vec3Dot_add_right, vec3Dot_smul_right, vec3Dot_smul_right]
      suffices hsc : s₂ * c₂ + s₃ * c₃ = 0 by dsimp [s₂, s₃] at hsc; linarith only [hsc]
      by_cases hdet0 : a * d - b ^ 2 = 0
      · have hR := hRHS (by rw [hdet]; exact hdet0)
        rw [hTproj, htrproj, htr, hproj_exp, hlin_ind] at hR
        by_cases htr0 : a + d = 0
        · have hzero := hR.1 htr0
          have h00 : s₂ • e₂ + s₃ • e₃ = (0 : ℝ) • e₂ + (0 : ℝ) • e₃ := by rw [hzero]; simp
          obtain ⟨hs20, hs30⟩ := (hlin_ind s₂ s₃ 0 0).mp h00
          rw [hs20, hs30]; ring
        · obtain ⟨heq1, heq2⟩ := hR.2
          by_cases ha0 : a = 0
          · have hdpos : 0 < d := lt_of_le_of_ne hd_nn (fun h => htr0 (by linarith only [ha0, h]))
            have hb0 : b = 0 := sq_eq_zero_iff.mp (by rw [ha0, zero_mul] at hdet0; linarith only [hdet0])
            have hc30 : c₃ = 0 := by
              rw [ha0, hb0] at hQu0
              by_contra hne
              have hpos := mul_pos hdpos (sq_pos_of_ne_zero hne)
              linarith only [hQu0, hpos]
            have hs20 : s₂ = 0 := by rw [ha0, hb0] at heq1; nlinarith only [heq1, hdpos]
            rw [hc30, hs20]; ring
          · have hapos : 0 < a := lt_of_le_of_ne ha_nn (Ne.symm ha0)
            have hlin_c : a * c₂ + b * c₃ = 0 := by
              have hsq : (a * c₂ + b * c₃) ^ 2 = a * (a * c₂ ^ 2 + 2 * b * c₂ * c₃ + d * c₃ ^ 2) -
                  (a * d - b ^ 2) * c₃ ^ 2 := by ring
              rw [hQu0, hdet0] at hsq
              exact sq_eq_zero_iff.mp (by linarith only [hsq])
            have hs_rel : b * s₂ = a * s₃ := by linarith only [heq2]
            have : a * (s₂ * c₂ + s₃ * c₃) = 0 := by
              calc a * (s₂ * c₂ + s₃ * c₃) = s₂ * (a * c₂) + (a * s₃) * c₃ := by ring
                _ = s₂ * (-(b * c₃)) + (b * s₂) * c₃ := by rw [show a * c₂ = -(b * c₃) by linarith only [hlin_c], ← hs_rel]
                _ = 0 := by ring
            exact (mul_eq_zero.mp this).resolve_left hapos.ne'
      · have hposdet : 0 < a * d - b ^ 2 := lt_of_le_of_ne hdet_nn (Ne.symm hdet0)
        have hapos : 0 < a := by nlinarith only [hposdet, ha_nn, hd_nn, sq_nonneg b]
        have hc30 : c₃ = 0 := by
          have hsq : (a * d - b ^ 2) * c₃ ^ 2 + (a * c₂ + b * c₃) ^ 2 =
              a * (a * c₂ ^ 2 + 2 * b * c₂ * c₃ + d * c₃ ^ 2) := by ring
          rw [hQu0] at hsq
          by_contra hne
          have hpos := mul_pos hposdet (sq_pos_of_ne_zero hne)
          linarith only [hsq, hpos, sq_nonneg (a * c₂ + b * c₃)]
        have hc20 : c₂ = 0 := by
          rw [hc30] at hQu0
          by_contra hne
          have hpos := mul_pos hapos (sq_pos_of_ne_zero hne)
          linarith only [hQu0, hpos]
        rw [hc20, hc30]; ring
  constructor
  · rintro ⟨hC, hD⟩ k hk
    refine ⟨(hC k hk).1, (hC k hk).2, fun hbd hJ40 hJ20 => ?_⟩
    exact (hpoint k (fun y hy => (hC y hy).1) hbd hJ40).mp (hD k · hbd hJ40 hJ20)
  · intro h3
    have hnonneg : ∀ y : Fin 3 → ℝ, vec3NormSq y ≤ 1 → 0 ≤ J4 η00 η0 E y := fun y hy => (h3 y hy).1
    refine ⟨fun k hk => ⟨(h3 k hk).1, (h3 k hk).2.1⟩, ?_⟩
    intro k u hbd hJ40 hJ20
    exact (hpoint k hnonneg hbd hJ40).mpr ((h3 k (le_of_eq hbd)).2.2 hbd hJ40 hJ20) u

/-- T11 (Crown Jewel — Resolution of Open Question in `arXiv:2603.08139v2` pp. 7 & 10):
    Exact equivalence between full complex 2HDM potential stability and the pure three-real-variable
    universal criterion `ThreeQuantifierStable` (zero existential quantifier `∃ c`, zero `∀ u`). -/
theorem potentialIsStable_iff_threeQuantifierStable (P : TwoHDMParams) :
    PotentialIsStable P ↔
      ThreeQuantifierStable (xi0 P) (xiVec P) (eta00 P) (eta0Vec P) (etaMat P) := by
  rw [potentialIsStable_iff_ballStable,
    ballStable_iff_pureForallTangentStable (etaMat_symm P),
    pureForallTangentStable_iff_threeQuantifierStable (etaMat_symm P)]

/-- T12: Exact reduced forms of Tooby-Smith's counterexample: `J₂(k) = k₁` (index 1, i.e. `k₂`),
    `J₄(k) = (1 - k₀)²` (index 0, i.e. `k₁`). -/
theorem toobySmithCounterexample_J2_J4 (k : Fin 3 → ℝ) :
    J2 (xi0 toobySmithCounterexample) (xiVec toobySmithCounterexample) k = k 1 ∧
    J4 (eta00 toobySmithCounterexample) (eta0Vec toobySmithCounterexample)
      (etaMat toobySmithCounterexample) k = (1 - k 0) ^ 2 := by
  constructor
  · simp [J2, xi0, xiVec, toobySmithCounterexample, vec3Dot]
  · simp [J4, eta00, eta0Vec, etaMat, toobySmithCounterexample, vec3Dot, Matrix.mulVec,
      dotProduct, Fin.sum_univ_three]
    ring

/-- T13: Exact reduced forms of our new nonzero-gradient indefinite-quartic counterexample:
    `J₂(k) = k₁`, `J₄(k) = 2 (1 - k₀) - k₁²`, with `-∇J₄(e₁)·e₁ = 2 > 0`. -/
theorem nonzeroGradCounterexample_J2_J4 (k : Fin 3 → ℝ) :
    J2 (xi0 nonzeroGradCounterexample) (xiVec nonzeroGradCounterexample) k = k 1 ∧
    J4 (eta00 nonzeroGradCounterexample) (eta0Vec nonzeroGradCounterexample)
      (etaMat nonzeroGradCounterexample) k = 2 * (1 - k 0) - (k 1) ^ 2 ∧
    -vec3Dot (gradJ4 (eta0Vec nonzeroGradCounterexample) (etaMat nonzeroGradCounterexample)
      ![1, 0, 0]) ![1, 0, 0] = 2 := by
  refine ⟨?_, ?_, ?_⟩
  · simp [J2, xi0, xiVec, nonzeroGradCounterexample, vec3Dot]
  · simp [J4, eta00, eta0Vec, etaMat, nonzeroGradCounterexample, vec3Dot, Matrix.mulVec,
      dotProduct, Fin.sum_univ_three]
    ring
  · simp [gradJ4, eta0Vec, etaMat, nonzeroGradCounterexample, vec3Dot, Matrix.mulVec,
      dotProduct, Fin.sum_univ_three]
    norm_num

/-- N1 (Negative Control 1 — Tooby-Smith replay): `toobySmithCounterexample` satisfies
    Maniatis et al.'s Condition C, violates `ThreeQuantifierStable`, and is NOT stable. -/
theorem ctl_toobySmith_conditionC_holds_but_unstable :
    ConditionC (xi0 toobySmithCounterexample) (xiVec toobySmithCounterexample)
      (eta00 toobySmithCounterexample) (eta0Vec toobySmithCounterexample)
      (etaMat toobySmithCounterexample) ∧
    ¬ ThreeQuantifierStable (xi0 toobySmithCounterexample) (xiVec toobySmithCounterexample)
      (eta00 toobySmithCounterexample) (eta0Vec toobySmithCounterexample)
      (etaMat toobySmithCounterexample) ∧
    ¬ PotentialIsStable toobySmithCounterexample := by
  have hC : ConditionC (xi0 toobySmithCounterexample) (xiVec toobySmithCounterexample)
      (eta00 toobySmithCounterexample) (eta0Vec toobySmithCounterexample)
      (etaMat toobySmithCounterexample) := by
    intro k hk
    obtain ⟨h2, h4⟩ := toobySmithCounterexample_J2_J4 k
    rw [h2, h4]
    refine ⟨sq_nonneg _, fun h0 => ?_⟩
    have hk0 : k 0 = 1 := by nlinarith
    unfold vec3NormSq vec3Dot at hk
    nlinarith [sq_nonneg (k 1), sq_nonneg (k 2)]
  have hnot3 : ¬ ThreeQuantifierStable (xi0 toobySmithCounterexample) (xiVec toobySmithCounterexample)
      (eta00 toobySmithCounterexample) (eta0Vec toobySmithCounterexample)
      (etaMat toobySmithCounterexample) := by
    intro h3
    let e1 : Fin 3 → ℝ := ![1, 0, 0]
    have he1 : vec3NormSq e1 = 1 := by simp [e1, vec3NormSq, vec3Dot]
    obtain ⟨h2, h4⟩ := toobySmithCounterexample_J2_J4 e1
    have h40 : J4 (eta00 toobySmithCounterexample) (eta0Vec toobySmithCounterexample)
        (etaMat toobySmithCounterexample) e1 = 0 := by rw [h4]; norm_num [e1]
    have h20 : J2 (xi0 toobySmithCounterexample) (xiVec toobySmithCounterexample) e1 = 0 := by
      rw [h2]; norm_num [e1]
    have htr : tanTrace (eta0Vec toobySmithCounterexample) (etaMat toobySmithCounterexample) e1 = 0 := by
      simp [tanTrace, tanOp, projMat, gradJ4, eta0Vec, etaMat, toobySmithCounterexample,
        e1, vec3Dot, Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three]; norm_num
    have hdet : tanDet2 (eta0Vec toobySmithCounterexample) (etaMat toobySmithCounterexample) e1 = 0 := by
      simp [tanDet2, tanTrace, tanOp, projMat, gradJ4, eta0Vec, etaMat, toobySmithCounterexample,
        e1, vec3Dot, Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three]; norm_num
    have hp0 := ((h3 e1 (le_of_eq he1)).2.2 he1 h40 h20 hdet).1 htr
    have hval1 := congr_fun hp0 1
    simp [projPerp, xiVec, toobySmithCounterexample, e1, vec3Dot] at hval1
  exact ⟨hC, hnot3, fun hst => hnot3 ((potentialIsStable_iff_threeQuantifierStable _).mp hst)⟩

/-- N2 (Negative Control 2 — New `α = 2 > 0` counterexample): `nonzeroGradCounterexample`
    satisfies Condition C with non-zero boundary gradient `α = 2`, violates `ThreeQuantifierStable`,
    and is NOT stable. -/
theorem ctl_nonzeroGrad_conditionC_holds_but_unstable :
    ConditionC (xi0 nonzeroGradCounterexample) (xiVec nonzeroGradCounterexample)
      (eta00 nonzeroGradCounterexample) (eta0Vec nonzeroGradCounterexample)
      (etaMat nonzeroGradCounterexample) ∧
    ¬ ThreeQuantifierStable (xi0 nonzeroGradCounterexample) (xiVec nonzeroGradCounterexample)
      (eta00 nonzeroGradCounterexample) (eta0Vec nonzeroGradCounterexample)
      (etaMat nonzeroGradCounterexample) ∧
    ¬ PotentialIsStable nonzeroGradCounterexample := by
  have hC : ConditionC (xi0 nonzeroGradCounterexample) (xiVec nonzeroGradCounterexample)
      (eta00 nonzeroGradCounterexample) (eta0Vec nonzeroGradCounterexample)
      (etaMat nonzeroGradCounterexample) := by
    intro k hk
    obtain ⟨h2, h4, _⟩ := nonzeroGradCounterexample_J2_J4 k
    rw [h2, h4]
    unfold vec3NormSq vec3Dot at hk
    have hdecomp : 2 * (1 - k 0) - k 1 ^ 2 = (1 - (k 0 ^ 2 + k 1 ^ 2 + k 2 ^ 2)) +
        (1 - k 0) ^ 2 + k 2 ^ 2 := by ring
    refine ⟨by nlinarith [sq_nonneg (1 - k 0), sq_nonneg (k 2)], fun h0 => ?_⟩
    have hk0 : k 0 = 1 := by nlinarith [sq_nonneg (1 - k 0), sq_nonneg (k 2)]
    nlinarith [sq_nonneg (k 1), sq_nonneg (k 2)]
  have hnot3 : ¬ ThreeQuantifierStable (xi0 nonzeroGradCounterexample) (xiVec nonzeroGradCounterexample)
      (eta00 nonzeroGradCounterexample) (eta0Vec nonzeroGradCounterexample)
      (etaMat nonzeroGradCounterexample) := by
    intro h3
    let e1 : Fin 3 → ℝ := ![1, 0, 0]
    have he1 : vec3NormSq e1 = 1 := by simp [e1, vec3NormSq, vec3Dot]
    obtain ⟨h2, h4, _⟩ := nonzeroGradCounterexample_J2_J4 e1
    have h40 : J4 (eta00 nonzeroGradCounterexample) (eta0Vec nonzeroGradCounterexample)
        (etaMat nonzeroGradCounterexample) e1 = 0 := by rw [h4]; norm_num [e1]
    have h20 : J2 (xi0 nonzeroGradCounterexample) (xiVec nonzeroGradCounterexample) e1 = 0 := by
      rw [h2]; norm_num [e1]
    have hdet : tanDet2 (eta0Vec nonzeroGradCounterexample) (etaMat nonzeroGradCounterexample) e1 = 0 := by
      simp [tanDet2, tanTrace, tanOp, projMat, gradJ4, eta0Vec, etaMat, nonzeroGradCounterexample,
        e1, vec3Dot, Matrix.trace, Matrix.diag, Matrix.mul_apply, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three]
      norm_num
    have heig := ((h3 e1 (le_of_eq he1)).2.2 he1 h40 h20 hdet).2
    have hval1 := congr_fun heig 1
    simp [tanOp, tanTrace, projMat, projPerp, gradJ4, xiVec, eta0Vec, etaMat,
      nonzeroGradCounterexample, e1, vec3Dot, Matrix.trace, Matrix.diag, Matrix.mul_apply,
      Matrix.mulVec, dotProduct, Fin.sum_univ_three] at hval1
    norm_num at hval1
  exact ⟨hC, hnot3, fun hst => hnot3 ((potentialIsStable_iff_threeQuantifierStable _).mp hst)⟩

/-- N3 (Positive Control 1): `restoredStableIndefinite` (same indefinite quartic `2(1-k₁)-k₂²`
    with `J₂ = -(1 - k₁)` satisfying Condition D) satisfies `ThreeQuantifierStable` and is stable. -/
theorem ctl_restoredStableIndefinite_isStable :
    ThreeQuantifierStable (xi0 restoredStableIndefinite) (xiVec restoredStableIndefinite)
      (eta00 restoredStableIndefinite) (eta0Vec restoredStableIndefinite)
      (etaMat restoredStableIndefinite) ∧
    PotentialIsStable restoredStableIndefinite := by
  have hball : BallStable (xi0 restoredStableIndefinite) (xiVec restoredStableIndefinite)
      (eta00 restoredStableIndefinite) (eta0Vec restoredStableIndefinite)
      (etaMat restoredStableIndefinite) := by
    refine ⟨1 / 4, by norm_num, fun k hk => ?_⟩
    have hJ2 : J2 (xi0 restoredStableIndefinite) (xiVec restoredStableIndefinite) k = -(1 - k 0) := by
      simp [J2, xi0, xiVec, restoredStableIndefinite, vec3Dot]; ring
    have hJ4 : J4 (eta00 restoredStableIndefinite) (eta0Vec restoredStableIndefinite)
        (etaMat restoredStableIndefinite) k = 2 * (1 - k 0) - k 1 ^ 2 := by
      simp [J4, eta00, eta0Vec, etaMat, restoredStableIndefinite, vec3Dot, Matrix.mulVec,
        dotProduct, Fin.sum_univ_three]; ring
    rw [hJ2, hJ4]
    unfold vec3NormSq vec3Dot at hk
    have hdecomp : 2 * (1 - k 0) - k 1 ^ 2 = (1 - (k 0 ^ 2 + k 1 ^ 2 + k 2 ^ 2)) +
        (1 - k 0) ^ 2 + k 2 ^ 2 := by ring
    exact ⟨by nlinarith [sq_nonneg (1 - k 0), sq_nonneg (k 2)],
      fun _ => by nlinarith [sq_nonneg (1 - k 0), sq_nonneg (k 2)]⟩
  have hpot : PotentialIsStable restoredStableIndefinite :=
    (potentialIsStable_iff_ballStable _).mpr hball
  exact ⟨(potentialIsStable_iff_threeQuantifierStable _).mp hpot, hpot⟩

/-- N4 (Positive Control 2): `qtanPosStableWitness` (`J₄ = 2(1-k₁)-(1/2)k₂²`, `J₂ = k₂`,
    where `ξ_⊥ ≠ 0` yet `Δ₂(T(e₁)) = 1/2 > 0`) satisfies `ThreeQuantifierStable` and is stable. -/
theorem ctl_qtanPosStableWitness_isStable :
    ThreeQuantifierStable (xi0 qtanPosStableWitness) (xiVec qtanPosStableWitness)
      (eta00 qtanPosStableWitness) (eta0Vec qtanPosStableWitness)
      (etaMat qtanPosStableWitness) ∧
    PotentialIsStable qtanPosStableWitness := by
  have hball : BallStable (xi0 qtanPosStableWitness) (xiVec qtanPosStableWitness)
      (eta00 qtanPosStableWitness) (eta0Vec qtanPosStableWitness)
      (etaMat qtanPosStableWitness) := by
    refine ⟨1 / 2, by norm_num, fun k hk => ?_⟩
    have hJ2 : J2 (xi0 qtanPosStableWitness) (xiVec qtanPosStableWitness) k = k 1 := by
      simp [J2, xi0, xiVec, qtanPosStableWitness, vec3Dot]
    have hJ4 : J4 (eta00 qtanPosStableWitness) (eta0Vec qtanPosStableWitness)
        (etaMat qtanPosStableWitness) k = 2 * (1 - k 0) - (1 / 2) * k 1 ^ 2 := by
      simp [J4, eta00, eta0Vec, etaMat, qtanPosStableWitness, vec3Dot, Matrix.mulVec,
        dotProduct, Fin.sum_univ_three]; ring
    rw [hJ2, hJ4]
    unfold vec3NormSq vec3Dot at hk
    have hdecomp : 2 * (1 - k 0) - (1 / 2) * k 1 ^ 2 = (1 - (k 0 ^ 2 + k 1 ^ 2 + k 2 ^ 2)) +
        (1 - k 0) ^ 2 + (1 / 2) * k 1 ^ 2 + k 2 ^ 2 := by ring
    exact ⟨by nlinarith [sq_nonneg (1 - k 0), sq_nonneg (k 1), sq_nonneg (k 2)],
      fun _ => by nlinarith [sq_nonneg (1 - k 0), sq_nonneg (k 1), sq_nonneg (k 2)]⟩
  have hpot : PotentialIsStable qtanPosStableWitness :=
    (potentialIsStable_iff_ballStable _).mpr hball
  exact ⟨(potentialIsStable_iff_threeQuantifierStable _).mp hpot, hpot⟩

/-- N5 (Negative Control 3): `negativeQuarticCounterexample` (`J₄ = 2(1-k₁)-2k₂²`) fails
    quartic non-negativity on `B³` and is NOT stable. -/
theorem ctl_negativeQuartic_unstable :
    ¬ ThreeQuantifierStable (xi0 negativeQuarticCounterexample) (xiVec negativeQuarticCounterexample)
      (eta00 negativeQuarticCounterexample) (eta0Vec negativeQuarticCounterexample)
      (etaMat negativeQuarticCounterexample) ∧
    ¬ PotentialIsStable negativeQuarticCounterexample := by
  have hnot3 : ¬ ThreeQuantifierStable (xi0 negativeQuarticCounterexample)
      (xiVec negativeQuarticCounterexample) (eta00 negativeQuarticCounterexample)
      (eta0Vec negativeQuarticCounterexample) (etaMat negativeQuarticCounterexample) := by
    intro h3
    let k : Fin 3 → ℝ := ![1 / 2, 3 / 4, 0]
    have hk : vec3NormSq k ≤ 1 := by
      simp [k, vec3NormSq, vec3Dot]; norm_num
    have hnn := (h3 k hk).1
    have hJ4 : J4 (eta00 negativeQuarticCounterexample) (eta0Vec negativeQuarticCounterexample)
        (etaMat negativeQuarticCounterexample) k = -(1 / 8) := by
      simp [J4, eta00, eta0Vec, etaMat, negativeQuarticCounterexample, k, vec3Dot,
        Matrix.mulVec, dotProduct, Fin.sum_univ_three]; norm_num
    linarith
  exact ⟨hnot3, fun hst => hnot3 ((potentialIsStable_iff_threeQuantifierStable _).mp hst)⟩

end SocrateAI.FrontierDS.TwoHDM
