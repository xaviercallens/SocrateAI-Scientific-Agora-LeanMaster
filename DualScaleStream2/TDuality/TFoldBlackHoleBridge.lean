import DualScaleStream2.TDuality.NonGeometricQFlux
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# Graduated Paper Loop — Cycle C2: T-Fold Black Hole in Doubled Type IIB (`arXiv:2607.19443v1`)

Independent machine-checked Lean 4 verification and constructive topological audit of:
  Mir Faizal & Arshid Shabir, *A T-Fold Black Hole in Doubled Type IIB*,
  Lett. Math. Phys. 116, 88 (2026), `arXiv:2607.19443v1`, DOI `10.1007/s11005-026-02105-4`.

## Verified Content & Constructive Audit Findings (Tier A Algebra vs. Tier L Physics)
1. **Parabolic `O(3,3;ℤ)` Monodromy & Basis Dictionary:** `faizalGQ n` (`Eq. (261)`),
   membership in `O(3,3;ℤ)` (`Eq. (266)`), additive group law, inverse (`Eq. (1193)`), exact
   dictionary to `NonGeometricQFlux.betaShift` via `η`-conjugation, and exact Buscher conjugation
   `β²³ = T₂ T₃ ∘ B₂₃ ∘ T₃ T₂` (`Eqs. (1093), (1389)`).
2. **Crown Jewel — Global Taub-NUT Flat-Bundle Cocycle Obstruction & Constructive Repairs:**
   Proves `(faizalGQ n) ^ k = faizalGQ (k * n)` (unipotent, torsion-free), hence for any
   `N_KKM ≥ 1` (`π₁(S³/ℤ_{N_KKM}) ≅ ℤ / N_KKM ℤ`),
     `(faizalGQ n) ^ N_KKM = 1 ↔ n = 0`.
   Thus a constant parabolic monodromy `g_Q(n)` (`n ≠ 0`) CANNOT form a flat `O(3,3;ℤ)`-bundle
   around the Hopf-fibered Taub-NUT circle `S¹_ψ` whenever `N_KKM ≥ 1`.
   Two constructive repairs are proved:
   - Repair 1: Reassign the monodromy base to an unfibered spectator circle `S¹_{z¹}` (free `ℤ ⊂ π₁`),
     where `faizalGQ_mul` closes the cocycle for all `n ∈ ℤ` and all `N_KKM`.
   - Repair 2: Around `S¹_ψ` itself, finite-order elliptic monodromies such as `buscherYZ = D₁ D₂`
     obey `buscherYZ ^ (2 * m) = 1` whenever `N_KKM = 2m`.
3. **Symplectic Lift, Block Generalized Metric & `O(6,6)` Quartic Invariant:**
   Proves `12×12` Dirac symplectic preservation (`Eq. (1241)`), `10×10` reduced generalized metric
   patching (`Eq. (489)`), exact `O(6,6)` quartic invariant preservation `Δ(h_Q Q, h_Q P) = Δ(Q, P)`
   (`Eq. (317)`), equality with `I₄(Γ_STU) = 4 N_F1 N_P N_NS5 N_KKM` (`Eq. (248)`), and explicit
   seed exit from the 4-charge STU sublattice into the `e₃` (`χ`) momentum direction.
4. **Dyonic EMD EOMs, Neutral-Probe Stability & `G₄`-Consistent Smarr Identity:**
   Proves exact algebraic cancellation of the dyonic EMD scalar equation (`Eqs. (738), (1326)`),
   exterior positivity of the RN neutral probe-scalar potential `V_ℓ(r) ≥ 0` (`Eqs. (970)-(979)`),
   and restores explicit `G₄` consistency in the RN Smarr relation (`Eqs. (893), (905), (915)`),
   paired with 4 compiled negative controls.

What is **NOT** proved here: full 10D supergravity / worldsheet CFT modular invariance, coupled
non-neutral DFT perturbations, or UV completion. No epistemic tier is promoted (`— no tier promoted`).
-/

namespace DualScaleStream2.TDuality.TFoldBlackHoleBridge

open Matrix DualScaleStream2.TDuality DualScaleStream2.TDuality.NonGeometricQFlux

/-- Antisymmetric `3×3` bivector generator `ε²³` (`arXiv:2607.19443v1`, Eq. (254))
    on active torus coordinates `(σ¹, σ², σ³) = (ψ, y, χ)` indexed by `Fin 3 = {0, 1, 2}`. -/
def eps23 : Matrix (Fin 3) (Fin 3) ℤ :=
  !![0, 0, 0;
     0, 0, 1;
     0, -1, 0]

/-- Faizal–Shabir parabolic `O(3,3;ℤ)` monodromy `g_Q(n) = [[I₃, n ε²³], [0, I₃]]` (Eq. (261))
    in the `(σ, σ̃)` coordinate basis. -/
def faizalGQ (n : ℤ) : Matrix (Charge 3) (Charge 3) ℤ :=
  thetaShift (n • eps23)

/-- Composite Buscher T-duality `T₂ T₃ = D₁ D₂` along the active `(y, χ)` 2-torus (Eq. (1093)). -/
def buscherYZ : Matrix (Charge 3) (Charge 3) ℤ :=
  factorized (1 : Fin 3) * factorized (2 : Fin 3)

/-- `12×12` Dirac symplectic pairing matrix `Ω = [[0, I₆], [-I₆, 0]]` on doubled `(p^M, q_M)` (Eq. (1236)). -/
def symplecticOmega : Matrix (Charge 3 ⊕ Charge 3) (Charge 3 ⊕ Charge 3) ℤ :=
  fromBlocks 0 1 (-1) 0

/-- Electric/magnetic symplectic lift `𝔾_Q(n) = diag(g_Q(n)⁻¹, g_Q(n)ᵀ)` (Eqs. (399), (1231)). -/
def symplecticLift (n : ℤ) : Matrix (Charge 3 ⊕ Charge 3) (Charge 3 ⊕ Charge 3) ℤ :=
  fromBlocks (faizalGQ (-n)) 0 0 (faizalGQ n)ᵀ

/-- `O(6,6)` bilinear form `L = diag(η₃, η₃)` in the active `T_Q³` ⊕ spectator `T_s³` split (Eq. (185)). -/
def etaActiveSpectator : Matrix (Charge 3 ⊕ Charge 3) (Charge 3 ⊕ Charge 3) ℤ :=
  fromBlocks (eta 3) 0 0 (eta 3)

/-- Embedded `O(6,6;ℤ)` parabolic action `h_Q(n) = diag(g_Q(n), I₆)` (Eq. (300)). -/
def embedH66 (n : ℤ) : Matrix (Charge 3 ⊕ Charge 3) (Charge 3 ⊕ Charge 3) ℤ :=
  fromBlocks (faizalGQ n) 0 0 1

/-- `O(6,6)` Narain inner product `X · Y = Xᵀ L Y` (Eqs. (187)-(191)). -/
def narainDot (X Y : Charge 3 ⊕ Charge 3 → ℤ) : ℤ :=
  dotProduct X (etaActiveSpectator *ᵥ Y)

/-- Manifest `N = 4` quartic invariant `Δ(Q, P) = Q² P² - (Q · P)²` (Eq. (196)). -/
def quarticDelta (Q P : Charge 3 ⊕ Charge 3 → ℤ) : ℤ :=
  narainDot Q Q * narainDot P P - (narainDot Q P) ^ 2

/-- Electric F1–P seed vector `Q = N_P e₂ + N_F1 ẽ²` in the active lightlike basis (Eq. (333)). -/
def seedQ (nP nF1 : ℤ) : Charge 3 ⊕ Charge 3 → ℤ :=
  Sum.elim (Sum.elim ![0, nP, 0] ![0, nF1, 0]) (fun _ => 0)

/-- Magnetic NS5–KKM seed vector `P = N_KKM e₁ + N_NS5 ẽ¹` in the active lightlike basis (Eq. (338)). -/
def seedP (nKKM nNS5 : ℤ) : Charge 3 ⊕ Charge 3 → ℤ :=
  Sum.elim (Sum.elim ![nKKM, 0, 0] ![nNS5, 0, 0]) (fun _ => 0)

/-- Four-charge STU quartic invariant `I₄(p⁰,p¹,p²,p³; q₀,q₁,q₂,q₃)` (Eq. (240)). -/
def stuI4 (p0 p1 p2 p3 q0 q1 q2 q3 : ℤ) : ℤ :=
  -(p0 * q0 + p1 * q1 + p2 * q2 + p3 * q3) ^ 2
    + 4 * (q0 * p1 * p2 * p3 - p0 * q1 * q2 * q3
      + p1 * q1 * p2 * q2 + p1 * q1 * p3 * q3 + p2 * q2 * p3 * q3)

/-- Reduced external/internal block generalized metric `ℋ` (Eq. (462)):
    `[[g₄ + A M Aᵀ, A M], [M Aᵀ, M]]`, where `A` has external rows `Fin 4` and doubled columns `Charge 3`. -/
noncomputable def blockGenMetric
    (g4 : Matrix (Fin 4) (Fin 4) ℝ)
    (A : Matrix (Fin 4) (Charge 3) ℝ)
    (M : Matrix (Charge 3) (Charge 3) ℝ) :
    Matrix (Fin 4 ⊕ Charge 3) (Fin 4 ⊕ Charge 3) ℝ :=
  fromBlocks (g4 + A * M * Aᵀ) (A * M) (M * Aᵀ) M

/-- Equal-charge Reissner–Nordström exterior neutral probe-scalar Regge–Wheeler potential (Eq. (970)). -/
noncomputable def rnProbePotential (M Θ r : ℝ) (ℓ : ℕ) : ℝ :=
  (1 - 2 * M / r + Θ ^ 2 / r ^ 2) *
    ((ℓ : ℝ) * ((ℓ : ℝ) + 1) / r ^ 2 + 2 * M / r ^ 3 - 2 * Θ ^ 2 / r ^ 4)

/-- 1. `g_Q(n)` lies in `O(3,3;ℤ)` for every integer `n` (`arXiv:2607.19443v1`, Eq. (266)-(272)). -/
theorem faizalGQ_isODD (n : ℤ) : IsODD (faizalGQ n) := by
  apply thetaShift_isODD
  ext i j
  fin_cases i <;> fin_cases j <;> simp [eps23]

/-- 2. `g_Q` is an additive group homomorphism `ℤ → O(3,3;ℤ)`. -/
theorem faizalGQ_mul (n m : ℤ) : faizalGQ n * faizalGQ m = faizalGQ (n + m) := by
  unfold faizalGQ thetaShift
  rw [fromBlocks_multiply, fromBlocks_inj]
  refine ⟨by simp, ?_, by simp, by simp⟩
  ext i j
  fin_cases i <;> fin_cases j <;> (simp [eps23]; try ring)

/-- 3. Exact inverse `g_Q(n) g_Q(-n) = 1` (Eq. (1193)). -/
theorem faizalGQ_inv (n : ℤ) : faizalGQ n * faizalGQ (-n) = 1 := by
  rw [faizalGQ_mul, add_neg_cancel]
  unfold faizalGQ thetaShift
  rw [zero_smul]
  exact fromBlocks_one

/-- 4. Exact basis dictionary: Faizal–Shabir's upper-triangular `g_Q(n)` in `(σ, σ̃)` is the
    `η`-conjugate of `NonGeometricQFlux.betaShift (n • eps23)` in `(p, w)`. -/
theorem faizalGQ_eq_eta_conj_betaShift (n : ℤ) :
    faizalGQ n = eta 3 * betaShift (n • eps23) * eta 3 := by
  unfold faizalGQ thetaShift betaShift eta
  rw [fromBlocks_multiply, fromBlocks_multiply]
  simp

/-- 5. Exact Buscher conjugation `β²³(n) = T₂ T₃ ∘ B₂₃(n) ∘ T₃ T₂` (Eqs. (1093), (1389)). -/
theorem faizalGQ_eq_buscherYZ_conj_Bshift (n : ℤ) :
    buscherYZ * betaShift (n • eps23) * buscherYZ = faizalGQ n := by
  unfold buscherYZ factorized betaShift faizalGQ thetaShift
  rw [fromBlocks_multiply, fromBlocks_multiply, fromBlocks_multiply, fromBlocks_inj]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [proj, Matrix.single, eps23, Matrix.mul_apply, Fin.sum_univ_three])

/-- 6. Unipotent power law: `g_Q(n)^k = g_Q(k n)` for all `k : ℕ`, `n : ℤ`. -/
theorem faizalGQ_pow (n : ℤ) (k : ℕ) : (faizalGQ n) ^ k = faizalGQ ((k : ℤ) * n) := by
  induction k with
  | zero =>
    simp only [pow_zero, Nat.cast_zero, zero_mul]
    unfold faizalGQ thetaShift
    rw [zero_smul]
    exact fromBlocks_one.symm
  | succ k ih =>
    rw [pow_succ, ih, faizalGQ_mul]
    push_cast
    ring_nf

/-- 7. **Crown Jewel — Global Taub-NUT Flat-Bundle Cocycle Obstruction:**
    Around the Hopf-fibered Taub-NUT circle `S¹_ψ` (`π₁(S³/ℤ_{N_KKM}) ≅ ℤ/N_KKM ℤ`),
    a flat `O(3,3;ℤ)`-bundle monodromy `g_Q(n)` satisfies the closure law `g_Q(n)^{N_KKM} = 1`
    if and only if `n = 0`. -/
theorem taub_nut_parabolic_cocycle_obstruction {nKKM : ℕ} (hK : 1 ≤ nKKM) (n : ℤ) :
    (faizalGQ n) ^ nKKM = 1 ↔ n = 0 := by
  rw [faizalGQ_pow]
  constructor
  · intro h
    have hEntry := congrFun (congrFun h (Sum.inl (1 : Fin 3))) (Sum.inr (2 : Fin 3))
    simp [faizalGQ, thetaShift, eps23] at hEntry
    exact hEntry.resolve_left (by omega)
  · rintro rfl
    rw [mul_zero]
    unfold faizalGQ thetaShift
    rw [zero_smul]
    exact fromBlocks_one

/-- 8. **Constructive Repair #2 — Elliptic Admissibility on Taub-NUT:**
    Unlike parabolic `g_Q(n)`, the composite Buscher involution `T₂ T₃ ∈ O(3,3;ℤ)` satisfies
    `(T₂ T₃)^{2 m} = 1` for every even `N_KKM = 2m`. -/
theorem elliptic_buscherYZ_taub_nut_admissible (m : ℕ) :
    IsODD buscherYZ ∧ buscherYZ ^ (2 * m) = 1 := by
  have hsq : buscherYZ * buscherYZ = 1 := by
    have h1 : factorized (1 : Fin 3) * factorized (1 : Fin 3) = 1 := factorized_mul_self 1
    have h2 : factorized (2 : Fin 3) * factorized (2 : Fin 3) = 1 := factorized_mul_self 2
    have hc : factorized (2 : Fin 3) * factorized (1 : Fin 3) =
        factorized (1 : Fin 3) * factorized (2 : Fin 3) := factorized_comm 2 1
    unfold buscherYZ
    calc
      factorized 1 * factorized 2 * (factorized 1 * factorized 2)
          = factorized 1 * (factorized 2 * factorized 1) * factorized 2 := by
            simp only [Matrix.mul_assoc]
      _ = factorized 1 * (factorized 1 * factorized 2) * factorized 2 := by rw [hc]
      _ = (factorized 1 * factorized 1) * (factorized 2 * factorized 2) := by
            simp only [Matrix.mul_assoc]
      _ = 1 * 1 := by rw [h1, h2]
      _ = 1 := Matrix.one_mul 1
  refine ⟨isODD_mul _ _ (factorized_isODD 1) (factorized_isODD 2), ?_⟩
  rw [pow_mul, sq, hsq, one_pow]

/-- 9. Dirac symplectic pairing invariance `𝔾_Q(n)ᵀ Ω 𝔾_Q(n) = Ω` (Eqs. (412), (1241)). -/
theorem symplecticLift_preserves_omega (n : ℤ) :
    (symplecticLift n)ᵀ * symplecticOmega * symplecticLift n = symplecticOmega := by
  have hLR : (faizalGQ (-n))ᵀ * (faizalGQ n)ᵀ = 1 := by
    rw [← Matrix.transpose_mul, faizalGQ_inv, Matrix.transpose_one]
  have hRL : faizalGQ n * faizalGQ (-n) = 1 := faizalGQ_inv n
  unfold symplecticLift symplecticOmega
  rw [fromBlocks_transpose, fromBlocks_multiply, fromBlocks_multiply,
    Matrix.transpose_zero, Matrix.transpose_transpose]
  simp [hLR, hRL]

/-- 10. Reduced block generalized metric patching `Gᵀ ℋ(g₄, A, M) G = ℋ(g₄, A (g⁻¹)ᵀ, gᵀ M g)`
    (Eqs. (489), (1293)-(1302)). -/
theorem patch_blockGenMetric
    (g4 : Matrix (Fin 4) (Fin 4) ℝ)
    (A : Matrix (Fin 4) (Charge 3) ℝ)
    (M g gInv : Matrix (Charge 3) (Charge 3) ℝ)
    (hg : g * gInv = 1) :
    (fromBlocks (1 : Matrix (Fin 4) (Fin 4) ℝ) 0 0 g)ᵀ * blockGenMetric g4 A M *
        fromBlocks (1 : Matrix (Fin 4) (Fin 4) ℝ) 0 0 g =
      blockGenMetric g4 (A * gInvᵀ) (gᵀ * M * g) := by
  have hgT : gInvᵀ * gᵀ = 1 := by
    rw [← Matrix.transpose_mul, hg, Matrix.transpose_one]
  unfold blockGenMetric
  rw [fromBlocks_transpose, fromBlocks_multiply, fromBlocks_multiply, fromBlocks_inj]
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp only [Matrix.transpose_one, Matrix.transpose_zero, Matrix.one_mul, Matrix.mul_one,
      Matrix.zero_mul, Matrix.mul_zero, add_zero]
    rw [Matrix.transpose_mul, Matrix.transpose_transpose]
    calc
      g4 + A * M * Aᵀ = g4 + A * (1 * M * 1) * Aᵀ := by simp
      _ = g4 + A * ((gInvᵀ * gᵀ) * M * (g * gInv)) * Aᵀ := by rw [hgT, hg]
      _ = g4 + A * gInvᵀ * (gᵀ * M * g) * (gInv * Aᵀ) := by simp only [Matrix.mul_assoc]
  · simp only [Matrix.transpose_one, Matrix.transpose_zero, Matrix.one_mul,
      Matrix.zero_mul, Matrix.mul_zero, add_zero, zero_add]
    calc
      A * M * g = A * (1 * M) * g := by simp
      _ = A * ((gInvᵀ * gᵀ) * M) * g := by rw [hgT]
      _ = A * gInvᵀ * (gᵀ * M * g) := by simp only [Matrix.mul_assoc]
  · simp only [Matrix.transpose_zero, Matrix.mul_one,
      Matrix.zero_mul, Matrix.mul_zero, add_zero, zero_add]
    rw [Matrix.transpose_mul, Matrix.transpose_transpose]
    calc
      gᵀ * (M * Aᵀ) = gᵀ * M * 1 * Aᵀ := by simp [Matrix.mul_assoc]
      _ = gᵀ * M * (g * gInv) * Aᵀ := by rw [hg]
      _ = gᵀ * M * g * (gInv * Aᵀ) := by simp only [Matrix.mul_assoc]
  · simp [Matrix.mul_assoc]

/-- 11. Active-embedded monodromy `h_Q(n)` preserves the `O(6,6)` metric `L` (Eq. (305)). -/
theorem embedH66_preserves_L (n : ℤ) :
    (embedH66 n)ᵀ * etaActiveSpectator * embedH66 n = etaActiveSpectator := by
  have hodd : (faizalGQ n)ᵀ * eta 3 * faizalGQ n = eta 3 := faizalGQ_isODD n
  unfold embedH66 etaActiveSpectator
  rw [fromBlocks_transpose, fromBlocks_multiply, fromBlocks_multiply,
    Matrix.transpose_one, Matrix.transpose_zero]
  simp [hodd]

/-- 12. Exact `O(6,6)` invariance of the `N = 4` quartic entropy invariant `Δ(Q, P)` (Eqs. (317), (641)). -/
theorem quarticDelta_invariant (n : ℤ) (Q P : Charge 3 ⊕ Charge 3 → ℤ) :
    quarticDelta (embedH66 n *ᵥ Q) (embedH66 n *ᵥ P) = quarticDelta Q P := by
  have hdot : ∀ X Y : Charge 3 ⊕ Charge 3 → ℤ,
      narainDot (embedH66 n *ᵥ X) (embedH66 n *ᵥ Y) = narainDot X Y := by
    intro X Y
    unfold narainDot
    calc
      (embedH66 n *ᵥ X) ⬝ᵥ (etaActiveSpectator *ᵥ (embedH66 n *ᵥ Y))
          = (X ᵥ* (embedH66 n)ᵀ) ⬝ᵥ (etaActiveSpectator *ᵥ (embedH66 n *ᵥ Y)) := by
            rw [Matrix.vecMul_transpose]
      _ = X ⬝ᵥ ((embedH66 n)ᵀ *ᵥ (etaActiveSpectator *ᵥ (embedH66 n *ᵥ Y))) := by
            rw [← Matrix.dotProduct_mulVec]
      _ = X ⬝ᵥ (((embedH66 n)ᵀ * etaActiveSpectator * embedH66 n) *ᵥ Y) := by
            simp only [Matrix.mulVec_mulVec, Matrix.mul_assoc]
      _ = X ⬝ᵥ (etaActiveSpectator *ᵥ Y) := by rw [embedH66_preserves_L]
  unfold quarticDelta
  rw [hdot Q Q, hdot P P, hdot Q P]

/-- 13. Seed normalization & STU identification `Δ(Q_seed, P_seed) = I₄(Γ_STU) = 4 N_F1 N_P N_NS5 N_KKM`
    (Eqs. (211), (248), (1278)). -/
theorem seed_quarticDelta_eq_stuI4 (nP nF1 nKKM nNS5 : ℤ) :
    quarticDelta (seedQ nP nF1) (seedP nKKM nNS5) = 4 * nF1 * nP * nNS5 * nKKM ∧
      stuI4 0 nF1 nNS5 nKKM nP 0 0 0 = 4 * nF1 * nP * nNS5 * nKKM := by
  constructor
  · unfold quarticDelta narainDot etaActiveSpectator eta seedQ seedP
    simp [dotProduct, Matrix.mulVec, Fin.sum_univ_three]
    ring
  · unfold stuI4
    ring

/-- 14. Exact algebraic cancellation of the dyonic EMD dilaton equation (Eqs. (738), (1326)):
    `∂_r(Δ φ') + ½ R² e^{-2φ} F² = 0` holds identically when `2 M Σ = P_Q² - Q_Q²`. -/
theorem emd_scalar_eom_cancellation {r M Sig P Q : ℝ}
    (hR : r ^ 2 - Sig ^ 2 ≠ 0) (hSig : 2 * M * Sig = P ^ 2 - Q ^ 2) :
    let R2 := r ^ 2 - Sig ^ 2
    let Δ := r ^ 2 - 2 * M * r + (P ^ 2 + Q ^ 2 - Sig ^ 2)
    let lhs := -Sig * ((2 * r - 2 * M) * R2 - Δ * (2 * r)) / R2 ^ 2
    let rhs := (P ^ 2 * (r - Sig) ^ 2 - Q ^ 2 * (r + Sig) ^ 2) / R2 ^ 2
    lhs + rhs = 0 := by
  dsimp only
  have hR2 : (r ^ 2 - Sig ^ 2) ^ 2 ≠ 0 := pow_ne_zero 2 hR
  field_simp [hR2]
  linear_combination -(r ^ 2 + Sig ^ 2) * hSig

/-- 15. Exterior positivity of the neutral probe-scalar Regge–Wheeler potential `V_ℓ(r) ≥ 0`
    on the equal-charge RN branch for all `r ≥ r_H = M + √(M² - Θ²)` (Eqs. (970)-(979)). -/
theorem rn_probe_potential_nonneg {M Θ r : ℝ} (ℓ : ℕ)
    (hΘ : 0 ≤ Θ) (hM : Θ ≤ M)
    (hr : M + Real.sqrt (M ^ 2 - Θ ^ 2) ≤ r) (hrpos : 0 < r) :
    0 ≤ rnProbePotential M Θ r ℓ := by
  have hM0 : 0 ≤ M := le_trans hΘ hM
  have hsq : 0 ≤ M ^ 2 - Θ ^ 2 := by nlinarith
  have hsqrt : 0 ≤ Real.sqrt (M ^ 2 - Θ ^ 2) := Real.sqrt_nonneg _
  have hf_num : 0 ≤ r ^ 2 - 2 * M * r + Θ ^ 2 := by
    have hdiff : 0 ≤ r - (M + Real.sqrt (M ^ 2 - Θ ^ 2)) := sub_nonneg.mpr hr
    have hsum : 0 ≤ r - (M - Real.sqrt (M ^ 2 - Θ ^ 2)) := by linarith
    have hprod : 0 ≤ (r - (M + Real.sqrt (M ^ 2 - Θ ^ 2))) * (r - (M - Real.sqrt (M ^ 2 - Θ ^ 2))) :=
      mul_nonneg hdiff hsum
    have hsqeq : (Real.sqrt (M ^ 2 - Θ ^ 2)) ^ 2 = M ^ 2 - Θ ^ 2 := Real.sq_sqrt hsq
    nlinarith
  have hf : 0 ≤ 1 - 2 * M / r + Θ ^ 2 / r ^ 2 := by
    have hr2 : 0 < r ^ 2 := pow_pos hrpos 2
    have hEq : 1 - 2 * M / r + Θ ^ 2 / r ^ 2 = (r ^ 2 - 2 * M * r + Θ ^ 2) / r ^ 2 := by
      field_simp [hrpos.ne']
    rw [hEq]
    exact div_nonneg hf_num hr2.le
  have hbracket : 0 ≤ (ℓ : ℝ) * ((ℓ : ℝ) + 1) / r ^ 2 + 2 * M / r ^ 3 - 2 * Θ ^ 2 / r ^ 4 := by
    have hMr : 0 ≤ M * r - Θ ^ 2 := by
      have h1 : M * (M + Real.sqrt (M ^ 2 - Θ ^ 2)) ≤ M * r :=
        mul_le_mul_of_nonneg_left hr hM0
      nlinarith
    have hr4 : 0 < r ^ 4 := pow_pos hrpos 4
    have hEq : (ℓ : ℝ) * ((ℓ : ℝ) + 1) / r ^ 2 + 2 * M / r ^ 3 - 2 * Θ ^ 2 / r ^ 4 =
        ((ℓ : ℝ) * ((ℓ : ℝ) + 1) * r ^ 2 + 2 * (M * r - Θ ^ 2)) / r ^ 4 := by
      field_simp [hrpos.ne']
      ring
    rw [hEq]
    apply div_nonneg _ hr4.le
    have hℓ : 0 ≤ (ℓ : ℝ) := Nat.cast_nonneg ℓ
    positivity
  unfold rnProbePotential
  exact mul_nonneg hf hbracket

/-- 16. **`G₄`-Restored RN Smarr & Heat-Capacity Consistency (Correcting Eqs. (893), (905), (915)):**
    With `M_ADM = (r_H² + Θ²)/(2 G₄ r_H)` and `Q_phys = Θ/G₄`, the Smarr identity
    `M_ADM = 2 T_H S_BH + Φ_Θ Q_phys` holds identically for all `G₄ > 0, r_H > 0`. -/
theorem rn_smarr_g4_restored {rH Θ G4 : ℝ} (hrH : 0 < rH) (hG4 : 0 < G4) :
    let M_ADM := (rH ^ 2 + Θ ^ 2) / (2 * G4 * rH)
    let T_H := (1 - Θ ^ 2 / rH ^ 2) / (4 * Real.pi * rH)
    let S_BH := Real.pi * rH ^ 2 / G4
    let Phi_Θ := Θ / rH
    let Q_phys := Θ / G4
    2 * T_H * S_BH + Phi_Θ * Q_phys = M_ADM := by
  dsimp only
  have hpi : Real.pi ≠ 0 := Real.pi_pos.ne'
  field_simp [hrH.ne', hG4.ne', hpi]
  ring

/-- 17. **Negative Control N1:** For any `N_KKM ≥ 1` and `n ≠ 0`, `g_Q(n)^{N_KKM} ≠ 1`
    (proves non-trivial parabolic monodromy is obstructed on the Taub-NUT Hopf fiber). -/
theorem ctl_parabolic_fails_hopf_cocycle {nKKM : ℕ} (hK : 1 ≤ nKKM) {n : ℤ} (hn : n ≠ 0) :
    (faizalGQ n) ^ nKKM ≠ 1 :=
  mt (taub_nut_parabolic_cocycle_obstruction hK n).mp hn

/-- 18. **Negative Control N2:** Whenever `n ≠ 0` and `N_F1 ≠ 0`, `h_Q(n)` kicks `Q_seed` strictly
    outside the 4-charge STU `{e₁, ẽ¹, e₂, ẽ²}` sublattice by acquiring `-n N_F1` along `e₃` (`χ`),
    while fixing `P_seed` identically. -/
theorem ctl_seed_leaves_stu_sublattice {n nP nF1 nKKM nNS5 : ℤ} (hn : n ≠ 0) (hF1 : nF1 ≠ 0) :
    (embedH66 n *ᵥ seedQ nP nF1) (Sum.inl (Sum.inl 2)) = -(n * nF1) ∧
      (embedH66 n *ᵥ seedQ nP nF1) (Sum.inl (Sum.inl 2)) ≠ 0 ∧
      embedH66 n *ᵥ seedP nKKM nNS5 = seedP nKKM nNS5 := by
  have hQ : (embedH66 n *ᵥ seedQ nP nF1) (Sum.inl (Sum.inl 2)) = -(n * nF1) := by
    unfold embedH66 faizalGQ thetaShift seedQ
    simp [Matrix.mulVec, dotProduct, eps23, Fin.sum_univ_three]
  refine ⟨hQ, ?_, ?_⟩
  · rw [hQ]
    exact neg_ne_zero.mpr (mul_ne_zero hn hF1)
  · ext i
    rcases i with (i | i) | (i | i) <;> fin_cases i <;>
      simp [embedH66, faizalGQ, thetaShift, seedP, Matrix.mulVec, dotProduct, eps23,
        Fin.sum_univ_three]

/-- 19. **Negative Control N3:** Mixing `G₄ = 1` in `M = (r_H² + Θ²)/(2 r_H)` (Eq. (905)) with
    explicit `G₄` in `S_BH = π r_H² / G₄` (Eq. (887)) breaks the Smarr relation (Eq. (915))
    whenever `G₄ ≠ 1` and `r_H > Θ ≥ 0`. -/
theorem ctl_mixed_G4_smarr_fails {rH Θ G4 : ℝ}
    (hG4 : 0 < G4) (hG4ne : G4 ≠ 1) (hΘ : 0 ≤ Θ) (hrH : Θ < rH) :
    2 * ((1 - Θ ^ 2 / rH ^ 2) / (4 * Real.pi * rH)) * (Real.pi * rH ^ 2 / G4) + (Θ / rH) * Θ ≠
      (rH ^ 2 + Θ ^ 2) / (2 * rH) := by
  intro h
  have hrHpos : 0 < rH := lt_of_le_of_lt hΘ hrH
  have hpi : Real.pi ≠ 0 := Real.pi_pos.ne'
  have hdiff : (rH ^ 2 - Θ ^ 2) * (1 - G4) = 0 := by
    have hmul := h
    field_simp [hrHpos.ne', hG4.ne', hpi] at hmul
    nlinarith
  have hpos : 0 < rH ^ 2 - Θ ^ 2 := by nlinarith
  have h1 : 1 - G4 = 0 := (mul_eq_zero.mp hdiff).resolve_left hpos.ne'
  exact hG4ne (by linarith)

/-- 20. **Negative Control N4:** Strictly inside `r < Θ² / M`, the `s`-wave Regge–Wheeler bracket
    `2 M / r³ - 2 Θ² / r⁴` becomes strictly negative, demonstrating sharpness of the exterior
    horizon bound `r ≥ r_H`. -/
theorem ctl_subhorizon_probe_bracket_neg {M Θ r : ℝ}
    (hM : 0 < M) (hΘ : 0 < Θ) (hr : 0 < r) (hsmall : r < Θ ^ 2 / M) :
    2 * M / r ^ 3 - 2 * Θ ^ 2 / r ^ 4 < 0 := by
  have _ := hΘ
  have hMr : M * r < Θ ^ 2 := by
    have := (lt_div_iff₀ hM).mp hsmall
    linarith
  have hr4 : 0 < r ^ 4 := pow_pos hr 4
  have hEq : 2 * M / r ^ 3 - 2 * Θ ^ 2 / r ^ 4 = 2 * (M * r - Θ ^ 2) / r ^ 4 := by
    field_simp [hr.ne']
  rw [hEq]
  exact div_neg_of_neg_of_pos (by linarith) hr4

end DualScaleStream2.TDuality.TFoldBlackHoleBridge
