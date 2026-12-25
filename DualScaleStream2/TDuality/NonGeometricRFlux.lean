import DualScaleStream2.TDuality.NonGeometricQFlux
import DualScaleStream2.DFT.SectionCondition

/-!
# Post-G5 Rung R9 (C6): Complete 4-Step `O(3,3;ℤ)` Shelton–Taylor–Wecht Chain (`H → f → Q → R`) & Quadratic DFT Bianchi Identity

Extends `DualScaleStream2.TDuality.NonGeometricQFlux` (`H_{012} → f^1_{02} → Q_2^{01}`) with the
third algebraic Double Field Theory (DFT) T-duality `D₂ = factorized (2 : Fin 3) ∈ O(3,3;ℤ)`
along the base circle `z` (exchanging the coordinate `z` with its dual winding coordinate `z̃`
via the full `O(3,3;ℤ)` duality `D₂ D₁ D₀ = η`), together with the 20-component totally
antisymmetric `O(3,3)` generalized flux 3-tensor `F_{ABC}` (`H, f, Q, R`) and its exact
`O(3,3)`-equivariant quadratic DFT Bianchi / Courant–Roytenberg Jacobi tensor
`B_{ABCD}(F) = ∑_{M,N} η^{MN} (F_{MAB} F_{NCD} + F_{MBC} F_{NAD} + F_{MCA} F_{NBD})`.

## Honest Scope Boundary (Algebraic DFT vs. Supergravity Buscher Isometry)
- **What IS proved here (Tier A algebra, 0 `sorry`, standard axioms only):**
  1. `factorizedZ_isODD`, `factorizedXYZ_eq_eta`, `factorizedXYZ_isODD`, `factorizedXYZ_mul_self`:
     `D₂ ∈ O(3,3;ℤ)` and the 3-step composition `D₂ D₁ D₀` equals the exact `O(3,3;ℤ)` invariant
     metric `η = [[0, I], [I, 0]]`, mapping `momentumFrame 3` to `windingFrame 3`.
  2. `rfluxMetric_det`, `rfluxMetric_inv`, `dft_D2_conjugates_tfold_to_rflux`,
     `dft_eta_conjugates_hflux_to_rflux`: exact `6×6` algebraic DFT generalized-metric conjugation
     sending `(g_Tfold(b), B_Tfold(b))` under `D₂` (and `(G_torus, B_flux(b))` under `η`) to
     `(g_Rflux(b), B_Tfold(b))` with `Rz ↦ Rz⁻¹` and `det g_Rflux = Rx² Ry² / (Rz² (Rx² Ry² + b²)²)`.
  3. `rflux_monodromy_from_hflux`: `η · thetaShift(Θ_N) · η = betaShift(Θ_N)` remains non-geometric.
  4. **Complete 4-step `O(3,3)` Generalized Flux 3-Tensor Chain (`H → f → Q → R`):**
     `basisWedge3_antisym`, `fluxTransform_D1_h_to_f`, `fluxTransform_D0_f_to_q`,
     `fluxTransform_D2_q_to_r`, `fluxTransform_eta_h_to_r`.
  5. **Exact `O(3,3)`-Equivariant Quadratic DFT Bianchi / Courant–Roytenberg Jacobi Theorem:**
     `bianchiTensor_equivariant`, `bianchi_preserved_by_ODD`, and
     `shelton_taylor_wecht_chain_satisfies_bianchi` (all four fluxes `H_{012}, f^1_{02}, Q_2^{01}, R^{012}`
     satisfy `bianchiTensor F = 0` for all `N ∈ ℝ`).
  6. **Three Compiled Negative Controls:**
     - `ctl_mixed_H_R_violates_bianchi`: turning on `H_{012} = 1` and `R^{012} = 1` simultaneously
       yields `bianchiTensor (H + R) (inr 1) (inr 2) (inl 1) (inl 2) = 1 ≠ 0` (exact Shelton–Taylor–Wecht
       / Roytenberg obstruction);
     - `ctl_rflux_monodromy_nongeometric`: `N ≠ 0 → ¬ IsGeometric (η · thetaShift(Θ_N) · η)`;
     - `ctl_wrong_sign_rflux_fails_dft`: flipping `b ↦ -b` in `B_Tfold` breaks the `6×6` `η`-conjugation.
- **What is NOT proved here:** because `b = N z` depends on `z`, the `z`-circle is not a classical
  supergravity Killing isometry; the third arrow `D₂ : Q_2^{01} → R^{012}` is proved purely as an
  exact algebraic Double Field Theory (`O(3,3;ℤ)` generalized-metric & 3-tensor) transformation
  switching to the dual winding coordinate `z̃`, without claiming worldsheet CFT realization or
  10D/11D supergravity backreaction.
-/

namespace DualScaleStream2.TDuality.NonGeometricRFlux

open Matrix DualScaleStream2.TDuality DualScaleStream2.DFT
open DualScaleStream2.TDuality.NilmanifoldHFlux DualScaleStream2.TDuality.NonGeometricQFlux

/-- Third factorized `O(3,3;ℤ)` T-duality `D₂` along the base `z` (`2 : Fin 3`) direction. -/
def factorizedZ : Matrix (Charge 3) (Charge 3) ℤ :=
  factorized (2 : Fin 3)

/-- Composite full 3-torus T-duality `D₀₁₂ = D₂ · D₀ · D₁` along all three circles `(x, y, z)`. -/
def factorizedXYZ : Matrix (Charge 3) (Charge 3) ℤ :=
  factorizedZ * factorizedXY

/-- Real embedding of `D₂ ∈ O(3,3;ℤ)` acting on the `6×6` DFT generalized metric and flux tensors. -/
noncomputable def factorizedZR : Matrix (Charge 3) (Charge 3) ℝ :=
  factorizedZ.map (Int.cast : ℤ → ℝ)

/-- Real embedding of the `O(3,3;ℤ)` invariant metric `η = [[0, I], [I, 0]]`. -/
noncomputable def etaR : Matrix (Charge 3) (Charge 3) ℝ :=
  (eta 3).map (Int.cast : ℤ → ℝ)

/-- Locally non-geometric `R`-flux metric `g_Rflux(b)` obtained by dualizing all three circles
    `(x, y, z)` in algebraic DFT: `diag(Ry²/(Rx²Ry²+b²), Rx²/(Rx²Ry²+b²), Rz⁻²)`. -/
noncomputable def rfluxMetric (Rx Ry Rz b : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![Ry ^ 2 / (Rx ^ 2 * Ry ^ 2 + b ^ 2), 0, 0;
     0, Rx ^ 2 / (Rx ^ 2 * Ry ^ 2 + b ^ 2), 0;
     0, 0, 1 / Rz ^ 2]

/-- Closed-form inverse of `rfluxMetric Rx Ry Rz b`. -/
noncomputable def rfluxMetricInv (Rx Ry Rz b : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![Rx ^ 2 + b ^ 2 / Ry ^ 2, 0, 0;
     0, Ry ^ 2 + b ^ 2 / Rx ^ 2, 0;
     0, 0, Rz ^ 2]

/-- Real `O(3,3)` 3-index generalized flux tensor `F_{ABC}` on `Charge 3 = Fin 3 ⊕ Fin 3`
    (encoding the 20 independent components `(H_{ijk}, f^i_{jk}, Q_i^{jk}, R^{ijk})`). -/
abbrev FluxTensor := Charge 3 → Charge 3 → Charge 3 → ℝ

/-- Total antisymmetry of a 3-index generalized flux tensor `F_{ABC}`. -/
def IsAntisym3 (F : FluxTensor) : Prop :=
  (∀ a b c, F b a c = -F a b c) ∧ (∀ a b c, F a c b = -F a b c)

/-- Elementary totally antisymmetric basis 3-tensor `N · (e₁ ∧ e₂ ∧ e₃)` on `Charge 3`. -/
def basisWedge3 (e₁ e₂ e₃ : Charge 3) (N : ℝ) : FluxTensor :=
  fun a b c =>
    N * ((if a = e₁ ∧ b = e₂ ∧ c = e₃ then 1 else 0)
       + (if a = e₂ ∧ b = e₃ ∧ c = e₁ then 1 else 0)
       + (if a = e₃ ∧ b = e₁ ∧ c = e₂ then 1 else 0)
       - (if a = e₁ ∧ b = e₃ ∧ c = e₂ then 1 else 0)
       - (if a = e₃ ∧ b = e₂ ∧ c = e₁ then 1 else 0)
       - (if a = e₂ ∧ b = e₁ ∧ c = e₃ then 1 else 0))

/-- Canonical `H`-flux 3-tensor `H_{012} = N` (3 lower momentum indices `inr 0, inr 1, inr 2`). -/
def hFluxTensor (N : ℝ) : FluxTensor :=
  basisWedge3 (Sum.inr 0) (Sum.inr 1) (Sum.inr 2) N

/-- Canonical geometric `f`-flux 3-tensor `f^1_{02} = N` (index 1 dualized to `inl 1`). -/
def fFluxTensor (N : ℝ) : FluxTensor :=
  basisWedge3 (Sum.inr 0) (Sum.inl 1) (Sum.inr 2) N

/-- Canonical T-fold `Q`-flux 3-tensor `Q_2^{01} = N` (indices 0, 1 dualized to `inl 0, inl 1`). -/
def qFluxTensor (N : ℝ) : FluxTensor :=
  basisWedge3 (Sum.inl 0) (Sum.inl 1) (Sum.inr 2) N

/-- Canonical locally non-geometric `R`-flux 3-tensor `R^{012} = N` (all 3 indices `inl 0, 1, 2`). -/
def rFluxTensor (N : ℝ) : FluxTensor :=
  basisWedge3 (Sum.inl 0) (Sum.inl 1) (Sum.inl 2) N

/-- Linear `O(3,3)` pushforward `(g · F)_{abc} = ∑_{p,q,r} g_{ap} g_{bq} g_{cr} F_{pqr}`. -/
def fluxTransform (g : Matrix (Charge 3) (Charge 3) ℝ) (F : FluxTensor) : FluxTensor :=
  fun a b c => ∑ p : Charge 3, ∑ q : Charge 3, ∑ r : Charge 3, g a p * g b q * g c r * F p q r

/-- Quadratic DFT Bianchi / Courant–Roytenberg Jacobi 4-tensor
    `B_{abcd}(F) = ∑_{m,n} η_{mn} (F_{mab} F_{ncd} + F_{mbc} F_{nad} + F_{mca} F_{nbd})`. -/
noncomputable def bianchiTensor (F : FluxTensor) (a b c d : Charge 3) : ℝ :=
  ∑ m : Charge 3, ∑ n : Charge 3,
    etaR m n * (F m a b * F n c d + F m b c * F n a d + F m c a * F n b d)

/-! ### Private Algebraic Helpers -/

section PrivateHelpers

private lemma cast_isODD_real {g : Matrix (Charge 3) (Charge 3) ℤ} (hg : IsODD g) :
    (g.map (Int.cast : ℤ → ℝ))ᵀ * etaR * (g.map (Int.cast : ℤ → ℝ)) = etaR := by
  have h1 : (gᵀ * eta 3 * g).map (Int.cast : ℤ → ℝ) = (eta 3).map (Int.cast : ℤ → ℝ) :=
    congrArg (Matrix.map · (Int.cast : ℤ → ℝ)) hg
  have hmap : ∀ A B : Matrix (Charge 3) (Charge 3) ℤ,
      (A * B).map (Int.cast : ℤ → ℝ) =
        A.map (Int.cast : ℤ → ℝ) * B.map (Int.cast : ℤ → ℝ) := by
    intro A B
    ext i j
    simp [Matrix.mul_apply]
  have hT : (gᵀ).map (Int.cast : ℤ → ℝ) = (g.map (Int.cast : ℤ → ℝ))ᵀ := by
    ext i j; rfl
  rw [hmap, hmap, hT] at h1
  exact h1

private def swapCoord (k : Fin 3) : Charge 3 → Charge 3
  | Sum.inl i => if i = k then Sum.inr i else Sum.inl i
  | Sum.inr i => if i = k then Sum.inl i else Sum.inr i

private def swapAll : Charge 3 → Charge 3
  | Sum.inl i => Sum.inr i
  | Sum.inr i => Sum.inl i

private lemma swapCoord_invol (k : Fin 3) (x : Charge 3) :
    swapCoord k (swapCoord k x) = x := by
  cases x with
  | inl i => by_cases h : i = k <;> simp [swapCoord, h]
  | inr i => by_cases h : i = k <;> simp [swapCoord, h]

private lemma swapAll_invol (x : Charge 3) : swapAll (swapAll x) = x := by
  cases x <;> rfl

private lemma factorized_real_entry (k : Fin 3) (a p : Charge 3) :
    (factorized k).map (Int.cast : ℤ → ℝ) a p = if p = swapCoord k a then 1 else 0 := by
  cases a with
  | inl i =>
    cases p with
    | inl j =>
      fin_cases k <;> fin_cases i <;> fin_cases j <;>
        simp [factorized, proj, Matrix.single, swapCoord]
    | inr j =>
      fin_cases k <;> fin_cases i <;> fin_cases j <;>
        simp [factorized, proj, Matrix.single, swapCoord]
  | inr i =>
    cases p with
    | inl j =>
      fin_cases k <;> fin_cases i <;> fin_cases j <;>
        simp [factorized, proj, Matrix.single, swapCoord]
    | inr j =>
      fin_cases k <;> fin_cases i <;> fin_cases j <;>
        simp [factorized, proj, Matrix.single, swapCoord]

private lemma etaR_entry (a p : Charge 3) :
    etaR a p = if p = swapAll a then 1 else 0 := by
  cases a with
  | inl i =>
    cases p with
    | inl j => simp [etaR, eta, swapAll]
    | inr j => by_cases h : i = j <;> simp [etaR, eta, swapAll, h, eq_comm]
  | inr i =>
    cases p with
    | inl j => by_cases h : i = j <;> simp [etaR, eta, swapAll, h, eq_comm]
    | inr j => simp [etaR, eta, swapAll]

private lemma fluxTransform_of_invol {g : Matrix (Charge 3) (Charge 3) ℝ}
    {σ : Charge 3 → Charge 3} (hσ : ∀ x, σ (σ x) = x)
    (hg : ∀ a p, g a p = if p = σ a then 1 else 0)
    (e₁ e₂ e₃ : Charge 3) (N : ℝ) :
    fluxTransform g (basisWedge3 e₁ e₂ e₃ N) = basisWedge3 (σ e₁) (σ e₂) (σ e₃) N := by
  funext a b c
  unfold fluxTransform
  simp_rw [hg]
  have hsum :
      (∑ p : Charge 3, ∑ q : Charge 3, ∑ r : Charge 3,
        (if p = σ a then (1 : ℝ) else 0) * (if q = σ b then (1 : ℝ) else 0) *
          (if r = σ c then (1 : ℝ) else 0) * basisWedge3 e₁ e₂ e₃ N p q r) =
      basisWedge3 e₁ e₂ e₃ N (σ a) (σ b) (σ c) := by
    simp [Finset.sum_ite_eq']
  rw [hsum]
  have heq : ∀ x y : Charge 3, (σ x = y) ↔ (x = σ y) := by
    intro x y
    constructor
    · intro h; rw [← h, hσ]
    · intro h; rw [h, hσ]
  unfold basisWedge3
  simp only [heq]

private lemma bianchi_term_equivariant {g : Matrix (Charge 3) (Charge 3) ℝ}
    (hg : gᵀ * etaR * g = etaR) (F : FluxTensor) (a b c d : Charge 3) :
    (∑ m : Charge 3, ∑ n : Charge 3,
        etaR m n * (fluxTransform g F m a b * fluxTransform g F n c d)) =
      ∑ p : Charge 3, ∑ q : Charge 3, ∑ r : Charge 3, ∑ s : Charge 3,
        g a p * g b q * g c r * g d s *
          (∑ u : Charge 3, ∑ v : Charge 3, etaR u v * (F u p q * F v r s)) := by
  have hcontr : ∀ u v : Charge 3,
      (∑ m : Charge 3, ∑ n : Charge 3, etaR m n * (g m u * g n v)) = etaR u v := by
    intro u v
    have hent := congrFun (congrFun hg u) v
    simp only [Matrix.mul_apply, Matrix.transpose_apply] at hent
    calc
      (∑ m : Charge 3, ∑ n : Charge 3, etaR m n * (g m u * g n v))
          = ∑ n : Charge 3, (∑ m : Charge 3, g m u * etaR m n) * g n v := by
            rw [Finset.sum_comm]
            refine Finset.sum_congr rfl fun n _ => ?_
            rw [Finset.sum_mul]
            refine Finset.sum_congr rfl fun m _ => ?_
            ring
      _ = etaR u v := hent
  -- Expand LHS cleanly into nested sum over (m,n,u,p,q,v,r,s) and pull (p,q,r,s,u,v) outside
  unfold fluxTransform
  have hL :
      (∑ m : Charge 3, ∑ n : Charge 3, etaR m n *
        ((∑ u, ∑ p, ∑ q, g m u * g a p * g b q * F u p q) *
         (∑ v, ∑ r, ∑ s, g n v * g c r * g d s * F v r s))) =
      ∑ p : Charge 3, ∑ q : Charge 3, ∑ r : Charge 3, ∑ s : Charge 3,
        ∑ u : Charge 3, ∑ v : Charge 3,
          (∑ m : Charge 3, ∑ n : Charge 3, etaR m n * (g m u * g n v)) *
            (g a p * g b q * g c r * g d s * (F u p q * F v r s)) := by
    simp_rw [Finset.sum_mul, Finset.mul_sum]
    -- Reorder finite sums: (m,n,u,p,q,v,r,s) -> (p,q,r,s,u,v,m,n)
    calc
      (∑ m, ∑ n, ∑ u, ∑ p, ∑ q, ∑ v, ∑ r, ∑ s,
          etaR m n * (g m u * g a p * g b q * F u p q * (g n v * g c r * g d s * F v r s)))
          = ∑ m, ∑ n, ∑ u, ∑ p, ∑ q, ∑ v, ∑ r, ∑ s,
              (etaR m n * (g m u * g n v)) *
                (g a p * g b q * g c r * g d s * (F u p q * F v r s)) := by
            refine Finset.sum_congr rfl fun m _ =>
              Finset.sum_congr rfl fun n _ =>
              Finset.sum_congr rfl fun u _ =>
              Finset.sum_congr rfl fun p _ =>
              Finset.sum_congr rfl fun q _ =>
              Finset.sum_congr rfl fun v _ =>
              Finset.sum_congr rfl fun r _ =>
              Finset.sum_congr rfl fun s _ => by ring
      _ = ∑ p, ∑ q, ∑ r, ∑ s, ∑ u, ∑ v, ∑ m, ∑ n,
              (etaR m n * (g m u * g n v)) *
                (g a p * g b q * g c r * g d s * (F u p q * F v r s)) := by
            -- Pull p, q, r, s, u, v out past m, n systematically via Finset.sum_comm
            conv_lhs =>
              arg 2; ext m; arg 2; ext n
              rw [Finset.sum_comm] -- swap u, p -> p, u
              arg 2; ext p; rw [Finset.sum_comm] -- swap u, q -> q, u
              arg 2; ext q; arg 2; ext u; rw [Finset.sum_comm] -- swap v, r -> r, v
              arg 2; ext r; rw [Finset.sum_comm] -- swap v, s -> s, v
            conv_lhs =>
              arg 2; ext m; arg 2; ext n; arg 2; ext p; arg 2; ext q
              rw [Finset.sum_comm] -- swap u, r -> r, u
              arg 2; ext r; rw [Finset.sum_comm] -- swap u, s -> s, u
            -- Now order inside (m,n) is (p,q,r,s,u,v); move n past (p,q,r,s,u,v), then m past (p,q,r,s,u,v)
            conv_lhs =>
              arg 2; ext m
              rw [Finset.sum_comm]; arg 2; ext p
              rw [Finset.sum_comm]; arg 2; ext q
              rw [Finset.sum_comm]; arg 2; ext r
              rw [Finset.sum_comm]; arg 2; ext s
              rw [Finset.sum_comm]; arg 2; ext u
              rw [Finset.sum_comm]
            rw [Finset.sum_comm]; conv_lhs => arg 2; ext p; rw [Finset.sum_comm]
            conv_lhs => arg 2; ext p; arg 2; ext q; rw [Finset.sum_comm]
            conv_lhs => arg 2; ext p; arg 2; ext q; arg 2; ext r; rw [Finset.sum_comm]
            conv_lhs => arg 2; ext p; arg 2; ext q; arg 2; ext r; arg 2; ext s; rw [Finset.sum_comm]
            conv_lhs => arg 2; ext p; arg 2; ext q; arg 2; ext r; arg 2; ext s; arg 2; ext u; rw [Finset.sum_comm]
  rw [hL]
  simp_rw [hcontr]
  refine Finset.sum_congr rfl fun p _ =>
    Finset.sum_congr rfl fun q _ =>
    Finset.sum_congr rfl fun r _ =>
    Finset.sum_congr rfl fun s _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun u _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun v _ => by ring

end PrivateHelpers

/-! ### 1. Group Algebra of `D₂` and Full 3-Torus Inversion `D₂ D₁ D₀ = η` -/

/-- `D₂` lies in `O(3,3;ℤ)`. -/
theorem factorizedZ_isODD : IsODD factorizedZ :=
  factorized_isODD (2 : Fin 3)

/-- Composing all three factorized T-dualities `D₂ · D₀ · D₁` equals the exact `O(3,3;ℤ)`
    invariant metric `η = [[0, I], [I, 0]]`. -/
theorem factorizedXYZ_eq_eta : factorizedXYZ = eta 3 := by
  unfold factorizedXYZ factorizedZ factorizedXY factorizedX factorizedY factorized eta
  simp only [fromBlocks_multiply]
  rw [fromBlocks_inj]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [proj, Matrix.single, Matrix.mul_apply, Fin.sum_univ_three])

/-- Full 3-torus duality `D₀₁₂` lies in `O(3,3;ℤ)`. -/
theorem factorizedXYZ_isODD : IsODD factorizedXYZ := by
  rw [factorizedXYZ_eq_eta]
  unfold IsODD eta
  simp [fromBlocks_transpose, fromBlocks_multiply]

/-- Full 3-torus duality `D₀₁₂` is an involution (`D₀₁₂² = 1`). -/
theorem factorizedXYZ_mul_self : factorizedXYZ * factorizedXYZ = 1 := by
  rw [factorizedXYZ_eq_eta]
  unfold eta
  simp [fromBlocks_multiply]

/-! ### 2. `R`-Flux Generalized Metric & Monodromy under Algebraic DFT Dualization -/

/-- Closed-form determinant of `rfluxMetric Rx Ry Rz b`:
    `det g_Rflux = Rx² Ry² / (Rz² (Rx² Ry² + b²)²)`. -/
theorem rfluxMetric_det (Rx Ry Rz b : ℝ) :
    (rfluxMetric Rx Ry Rz b).det =
      Rx ^ 2 * Ry ^ 2 / (Rz ^ 2 * (Rx ^ 2 * Ry ^ 2 + b ^ 2) ^ 2) := by
  have h1 : (rfluxMetric Rx Ry Rz b).det =
      (Ry ^ 2 / (Rx ^ 2 * Ry ^ 2 + b ^ 2)) *
        (Rx ^ 2 / (Rx ^ 2 * Ry ^ 2 + b ^ 2)) * (1 / Rz ^ 2) := by
    simp [Matrix.det_fin_three, rfluxMetric]
  rw [h1, div_mul_div_comm, div_mul_div_comm]
  congr 1 <;> ring

/-- Closed-form inverse of `rfluxMetric Rx Ry Rz b` for non-zero radii. -/
theorem rfluxMetric_inv {Rx Ry Rz b : ℝ} (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    (rfluxMetric Rx Ry Rz b)⁻¹ = rfluxMetricInv Rx Ry Rz b := by
  have hden : Rx ^ 2 * Ry ^ 2 + b ^ 2 ≠ 0 := by positivity
  apply Matrix.inv_eq_right_inv
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rfluxMetric, rfluxMetricInv, Matrix.mul_apply, Fin.sum_univ_three] <;>
    field_simp [hRx, hRy, hRz, hden]

/-- Algebraic DFT third-step conjugation (`Q → R`): `D₂` conjugates the T-fold generalized metric
    `H(g_Tfold(b), B_Tfold(b))` identically onto `H(g_Rflux(b), B_Tfold(b))`. -/
theorem dft_D2_conjugates_tfold_to_rflux {Rx Ry Rz b : ℝ}
    (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    factorizedZRᵀ * genMetric (tfoldMetric Rx Ry Rz b) (tfoldBField Rx Ry b) * factorizedZR =
      genMetric (rfluxMetric Rx Ry Rz b) (tfoldBField Rx Ry b) := by
  unfold factorizedZR factorizedZ factorized genMetric
  rw [tfoldMetric_inv hRx hRy hRz, rfluxMetric_inv hRx hRy hRz]
  simp only [fromBlocks_map, fromBlocks_transpose, fromBlocks_multiply]
  rw [fromBlocks_inj]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [proj, Matrix.single, tfoldMetric, tfoldMetricInv, tfoldBField,
        rfluxMetric, rfluxMetricInv, Matrix.mul_apply, Fin.sum_univ_three])

/-- Direct full 3-torus DFT conjugation (`H → R`): `η` conjugates the `H`-flux generalized metric
    `H(G_torus, B_flux(b))` directly onto `H(g_Rflux(b), B_Tfold(b))`. -/
theorem dft_eta_conjugates_hflux_to_rflux {Rx Ry Rz b : ℝ}
    (hRx : Rx ≠ 0) (hRy : Ry ≠ 0) (hRz : Rz ≠ 0) :
    etaRᵀ * genMetric (torusMetric Rx Ry Rz) (bFluxField b) * etaR =
      genMetric (rfluxMetric Rx Ry Rz b) (tfoldBField Rx Ry b) := by
  have heta : etaR = factorizedZR * factorizedXYR := by
    have h1 : (eta 3).map (Int.cast : ℤ → ℝ) = (factorizedZ * factorizedXY).map (Int.cast : ℤ → ℝ) :=
      congrArg (Matrix.map · (Int.cast : ℤ → ℝ)) factorizedXYZ_eq_eta.symm
    have hmul : (factorizedZ * factorizedXY).map (Int.cast : ℤ → ℝ) =
        factorizedZR * factorizedXYR := by
      ext i j; simp [factorizedZR, factorizedXYR, Matrix.mul_apply]
    exact h1.trans hmul
  rw [heta, Matrix.transpose_mul]
  calc
    (factorizedXYRᵀ * factorizedZRᵀ) * genMetric (torusMetric Rx Ry Rz) (bFluxField b) *
        (factorizedZR * factorizedXYR)
        = factorizedZRᵀ * (factorizedXYRᵀ * genMetric (torusMetric Rx Ry Rz) (bFluxField b) *
            factorizedXYR) * factorizedZR := by
          have hcomm : factorizedZR * factorizedXYR = factorizedXYR * factorizedZR := by
            have hZ : factorizedZ * factorizedXY = factorizedXY * factorizedZ := by
              unfold factorizedZ factorizedXY factorizedX factorizedY
              calc
                factorized (2 : Fin 3) * (factorized (0 : Fin 3) * factorized (1 : Fin 3))
                    = (factorized (2 : Fin 3) * factorized (0 : Fin 3)) * factorized (1 : Fin 3) := by
                      rw [Matrix.mul_assoc]
                _ = (factorized (0 : Fin 3) * factorized (2 : Fin 3)) * factorized (1 : Fin 3) := by
                      rw [factorized_comm (2 : Fin 3) (0 : Fin 3)]
                _ = factorized (0 : Fin 3) * (factorized (2 : Fin 3) * factorized (1 : Fin 3)) := by
                      rw [Matrix.mul_assoc]
                _ = factorized (0 : Fin 3) * (factorized (1 : Fin 3) * factorized (2 : Fin 3)) := by
                      rw [factorized_comm (2 : Fin 3) (1 : Fin 3)]
                _ = (factorized (0 : Fin 3) * factorized (1 : Fin 3)) * factorized (2 : Fin 3) := by
                      rw [Matrix.mul_assoc]
            have hmap : ∀ A B : Matrix (Charge 3) (Charge 3) ℤ,
                (A * B).map (Int.cast : ℤ → ℝ) =
                  A.map (Int.cast : ℤ → ℝ) * B.map (Int.cast : ℤ → ℝ) := by
              intro A B; ext i j; simp [Matrix.mul_apply]
            have := congrArg (Matrix.map · (Int.cast : ℤ → ℝ)) hZ
            simpa [hmap, factorizedZR, factorizedXYR] using this
          have hcommT : factorizedXYRᵀ * factorizedZRᵀ = factorizedZRᵀ * factorizedXYRᵀ := by
            rw [← Matrix.transpose_mul, ← Matrix.transpose_mul, hcomm]
          rw [hcommT, hcomm]
          simp only [Matrix.mul_assoc]
    _ = factorizedZRᵀ * genMetric (tfoldMetric Rx Ry Rz b) (tfoldBField Rx Ry b) * factorizedZR := by
          rw [buscher_D01_conjugates_hflux_to_tfold hRx hRy hRz]
    _ = genMetric (rfluxMetric Rx Ry Rz b) (tfoldBField Rx Ry b) :=
          dft_D2_conjugates_tfold_to_rflux hRx hRy hRz

/-- Under full 3-torus duality `D₀₁₂ = η`, the `H`-flux gauge monodromy `thetaShift(Θ_N)`
    conjugates to the non-geometric `β`-transformation `betaShift(Θ_N)`. -/
theorem rflux_monodromy_from_hflux (N : ℤ) :
    factorizedXYZ * thetaShift (fluxMonodromyTheta N) * factorizedXYZ =
      betaShift (fluxMonodromyTheta N) := by
  rw [factorizedXYZ_eq_eta]
  unfold eta thetaShift betaShift
  simp only [fromBlocks_multiply]
  rw [fromBlocks_inj]
  refine ⟨by simp, by simp, by simp, by simp⟩

/-! ### 3. Complete 4-Step Shelton–Taylor–Wecht `O(3,3)` 3-Tensor Chain (`H → f → Q → R`) -/

/-- For distinct basis elements `e₁, e₂, e₃`, `basisWedge3 e₁ e₂ e₃ N` is totally antisymmetric. -/
theorem basisWedge3_antisym {e₁ e₂ e₃ : Charge 3}
    (h12 : e₁ ≠ e₂) (h13 : e₁ ≠ e₃) (h23 : e₂ ≠ e₃) (N : ℝ) :
    IsAntisym3 (basisWedge3 e₁ e₂ e₃ N) := by
  have _ := h12; have _ := h13; have _ := h23
  constructor
  · intro a b c
    unfold basisWedge3
    have i1 : (if b = e₁ ∧ a = e₂ ∧ c = e₃ then (1 : ℝ) else 0) =
        (if a = e₂ ∧ b = e₁ ∧ c = e₃ then 1 else 0) := if_congr (by tauto) rfl rfl
    have i2 : (if b = e₂ ∧ a = e₃ ∧ c = e₁ then (1 : ℝ) else 0) =
        (if a = e₃ ∧ b = e₂ ∧ c = e₁ then 1 else 0) := if_congr (by tauto) rfl rfl
    have i3 : (if b = e₃ ∧ a = e₁ ∧ c = e₂ then (1 : ℝ) else 0) =
        (if a = e₁ ∧ b = e₃ ∧ c = e₂ then 1 else 0) := if_congr (by tauto) rfl rfl
    have i4 : (if b = e₁ ∧ a = e₃ ∧ c = e₂ then (1 : ℝ) else 0) =
        (if a = e₃ ∧ b = e₁ ∧ c = e₂ then 1 else 0) := if_congr (by tauto) rfl rfl
    have i5 : (if b = e₃ ∧ a = e₂ ∧ c = e₁ then (1 : ℝ) else 0) =
        (if a = e₂ ∧ b = e₃ ∧ c = e₁ then 1 else 0) := if_congr (by tauto) rfl rfl
    have i6 : (if b = e₂ ∧ a = e₁ ∧ c = e₃ then (1 : ℝ) else 0) =
        (if a = e₁ ∧ b = e₂ ∧ c = e₃ then 1 else 0) := if_congr (by tauto) rfl rfl
    rw [i1, i2, i3, i4, i5, i6]
    ring
  · intro a b c
    unfold basisWedge3
    have i1 : (if a = e₁ ∧ c = e₂ ∧ b = e₃ then (1 : ℝ) else 0) =
        (if a = e₁ ∧ b = e₃ ∧ c = e₂ then 1 else 0) := if_congr (by tauto) rfl rfl
    have i2 : (if a = e₂ ∧ c = e₃ ∧ b = e₁ then (1 : ℝ) else 0) =
        (if a = e₂ ∧ b = e₁ ∧ c = e₃ then 1 else 0) := if_congr (by tauto) rfl rfl
    have i3 : (if a = e₃ ∧ c = e₁ ∧ b = e₂ then (1 : ℝ) else 0) =
        (if a = e₃ ∧ b = e₂ ∧ c = e₁ then 1 else 0) := if_congr (by tauto) rfl rfl
    have i4 : (if a = e₁ ∧ c = e₃ ∧ b = e₂ then (1 : ℝ) else 0) =
        (if a = e₁ ∧ b = e₂ ∧ c = e₃ then 1 else 0) := if_congr (by tauto) rfl rfl
    have i5 : (if a = e₃ ∧ c = e₂ ∧ b = e₁ then (1 : ℝ) else 0) =
        (if a = e₃ ∧ b = e₁ ∧ c = e₂ then 1 else 0) := if_congr (by tauto) rfl rfl
    have i6 : (if a = e₂ ∧ c = e₁ ∧ b = e₃ then (1 : ℝ) else 0) =
        (if a = e₂ ∧ b = e₃ ∧ c = e₁ then 1 else 0) := if_congr (by tauto) rfl rfl
    rw [i1, i2, i3, i4, i5, i6]
    ring

/-- Step 1 (`H_{012} → f^1_{02}`): `D₁` transforms `hFluxTensor N` identically into `fFluxTensor N`. -/
theorem fluxTransform_D1_h_to_f (N : ℝ) :
    fluxTransform factorizedYR (hFluxTensor N) = fFluxTensor N := by
  unfold hFluxTensor fFluxTensor
  have h := fluxTransform_of_invol (swapCoord_invol 1) (factorized_real_entry 1)
    (Sum.inr 0) (Sum.inr 1) (Sum.inr 2) N
  simpa [factorizedYR, factorizedY, swapCoord] using h

/-- Step 2 (`f^1_{02} → Q_2^{01}`): `D₀` transforms `fFluxTensor N` identically into `qFluxTensor N`. -/
theorem fluxTransform_D0_f_to_q (N : ℝ) :
    fluxTransform factorizedXR (fFluxTensor N) = qFluxTensor N := by
  unfold fFluxTensor qFluxTensor
  have h := fluxTransform_of_invol (swapCoord_invol 0) (factorized_real_entry 0)
    (Sum.inr 0) (Sum.inl 1) (Sum.inr 2) N
  simpa [factorizedXR, factorizedX, swapCoord] using h

/-- Step 3 (`Q_2^{01} → R^{012}`): `D₂` transforms `qFluxTensor N` identically into `rFluxTensor N`. -/
theorem fluxTransform_D2_q_to_r (N : ℝ) :
    fluxTransform factorizedZR (qFluxTensor N) = rFluxTensor N := by
  unfold qFluxTensor rFluxTensor
  have h := fluxTransform_of_invol (swapCoord_invol 2) (factorized_real_entry 2)
    (Sum.inl 0) (Sum.inl 1) (Sum.inr 2) N
  simpa [factorizedZR, factorizedZ, swapCoord] using h

/-- Direct composition (`H_{012} → R^{012}`): `η` transforms `hFluxTensor N` directly into `rFluxTensor N`. -/
theorem fluxTransform_eta_h_to_r (N : ℝ) :
    fluxTransform etaR (hFluxTensor N) = rFluxTensor N := by
  unfold hFluxTensor rFluxTensor
  have h := fluxTransform_of_invol swapAll_invol etaR_entry
    (Sum.inr 0) (Sum.inr 1) (Sum.inr 2) N
  simpa [swapAll] using h

/-! ### 4. Exact `O(3,3)`-Equivariant Quadratic DFT Bianchi / Courant–Roytenberg Jacobi Theorem -/

/-- **Crown Jewel 1 (`O(3,3)` Equivariance of the DFT Bianchi Tensor):** For every real `O(3,3)`
    element satisfying `gᵀ * etaR * g = etaR`, the quadratic Bianchi tensor transforms covariantly
    as a rank-4 `O(3,3)` tensor. -/
theorem bianchiTensor_equivariant {g : Matrix (Charge 3) (Charge 3) ℝ}
    (hg : gᵀ * etaR * g = etaR) (F : FluxTensor) (a b c d : Charge 3) :
    bianchiTensor (fluxTransform g F) a b c d =
      ∑ p : Charge 3, ∑ q : Charge 3, ∑ r : Charge 3, ∑ s : Charge 3,
        g a p * g b q * g c r * g d s * bianchiTensor F p q r s := by
  unfold bianchiTensor
  have hsplit :
      (∑ m : Charge 3, ∑ n : Charge 3,
          etaR m n * (fluxTransform g F m a b * fluxTransform g F n c d +
            fluxTransform g F m b c * fluxTransform g F n a d +
            fluxTransform g F m c a * fluxTransform g F n b d)) =
      (∑ m, ∑ n, etaR m n * (fluxTransform g F m a b * fluxTransform g F n c d)) +
      (∑ m, ∑ n, etaR m n * (fluxTransform g F m b c * fluxTransform g F n a d)) +
      (∑ m, ∑ n, etaR m n * (fluxTransform g F m c a * fluxTransform g F n b d)) := by
    simp_rw [mul_add, Finset.sum_add_distrib]
  rw [hsplit]
  rw [bianchi_term_equivariant hg F a b c d,
      bianchi_term_equivariant hg F b c a d,
      bianchi_term_equivariant hg F c a b d]
  -- Align index order of terms 2 and 3 to (p, q, r, s) corresponding to (a, b, c, d)
  have h2 :
      (∑ q : Charge 3, ∑ r : Charge 3, ∑ p : Charge 3, ∑ s : Charge 3,
          g b q * g c r * g a p * g d s *
            (∑ u, ∑ v, etaR u v * (F u q r * F v p s))) =
      ∑ p : Charge 3, ∑ q : Charge 3, ∑ r : Charge 3, ∑ s : Charge 3,
        g a p * g b q * g c r * g d s *
          (∑ u, ∑ v, etaR u v * (F u q r * F v p s)) := by
    conv_lhs => arg 2; ext q; rw [Finset.sum_comm]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun p _ =>
      Finset.sum_congr rfl fun q _ =>
      Finset.sum_congr rfl fun r _ =>
      Finset.sum_congr rfl fun s _ => by ring
  have h3 :
      (∑ r : Charge 3, ∑ p : Charge 3, ∑ q : Charge 3, ∑ s : Charge 3,
          g c r * g a p * g b q * g d s *
            (∑ u, ∑ v, etaR u v * (F u r p * F v q s))) =
      ∑ p : Charge 3, ∑ q : Charge 3, ∑ r : Charge 3, ∑ s : Charge 3,
        g a p * g b q * g c r * g d s *
          (∑ u, ∑ v, etaR u v * (F u r p * F v q s)) := by
    rw [Finset.sum_comm]
    conv_lhs => arg 2; ext p; rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun p _ =>
      Finset.sum_congr rfl fun q _ =>
      Finset.sum_congr rfl fun r _ =>
      Finset.sum_congr rfl fun s _ => by ring
  rw [h2, h3]
  simp_rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun p _ =>
    Finset.sum_congr rfl fun q _ =>
    Finset.sum_congr rfl fun r _ =>
    Finset.sum_congr rfl fun s _ => ?_
  simp_rw [mul_add, Finset.sum_add_distrib]
  ring

/-- `O(3,3)` invariance of the DFT Bianchi identity: if `B(F) = 0` identically, then
    `B(g · F) = 0` identically for every `g ∈ O(3,3;ℝ)`. -/
theorem bianchi_preserved_by_ODD {g : Matrix (Charge 3) (Charge 3) ℝ}
    (hg : gᵀ * etaR * g = etaR) {F : FluxTensor}
    (hB : ∀ p q r s, bianchiTensor F p q r s = 0) :
    ∀ a b c d, bianchiTensor (fluxTransform g F) a b c d = 0 := by
  intro a b c d
  rw [bianchiTensor_equivariant hg F a b c d]
  simp [hB]

/-- **Crown Jewel 2:** Every step of the 4-step Shelton–Taylor–Wecht chain
    `(H_{012}, f^1_{02}, Q_2^{01}, R^{012})` satisfies the exact quadratic DFT Bianchi /
    Courant–Roytenberg Jacobi identity for every flux quantum `N ∈ ℝ`. -/
theorem shelton_taylor_wecht_chain_satisfies_bianchi (N : ℝ) :
    (∀ a b c d, bianchiTensor (hFluxTensor N) a b c d = 0) ∧
    (∀ a b c d, bianchiTensor (fFluxTensor N) a b c d = 0) ∧
    (∀ a b c d, bianchiTensor (qFluxTensor N) a b c d = 0) ∧
    (∀ a b c d, bianchiTensor (rFluxTensor N) a b c d = 0) := by
  have hH : ∀ a b c d, bianchiTensor (hFluxTensor N) a b c d = 0 := by
    intro a b c d
    unfold bianchiTensor
    refine Finset.sum_eq_zero fun m _ => Finset.sum_eq_zero fun n _ => ?_
    cases m with
    | inl i =>
      simp [hFluxTensor, basisWedge3]
    | inr i =>
      cases n with
      | inl j =>
        simp [hFluxTensor, basisWedge3]
      | inr j =>
        simp [etaR, eta]
  have hY : factorizedYRᵀ * etaR * factorizedYR = etaR :=
    cast_isODD_real factorizedY_isODD
  have hX : factorizedXRᵀ * etaR * factorizedXR = etaR :=
    cast_isODD_real factorizedX_isODD
  have hZ : factorizedZRᵀ * etaR * factorizedZR = etaR :=
    cast_isODD_real factorizedZ_isODD
  have hF : ∀ a b c d, bianchiTensor (fFluxTensor N) a b c d = 0 := by
    rw [← fluxTransform_D1_h_to_f N]
    exact bianchi_preserved_by_ODD hY hH
  have hQ : ∀ a b c d, bianchiTensor (qFluxTensor N) a b c d = 0 := by
    rw [← fluxTransform_D0_f_to_q N]
    exact bianchi_preserved_by_ODD hX hF
  have hR : ∀ a b c d, bianchiTensor (rFluxTensor N) a b c d = 0 := by
    rw [← fluxTransform_D2_q_to_r N]
    exact bianchi_preserved_by_ODD hZ hQ
  exact ⟨hH, hF, hQ, hR⟩

/-! ### 5. Mandatory Compiled Negative Controls -/

/-- Negative control 1 (Non-vacuity of the DFT Bianchi Identity): turning on both `H_{012} = 1`
    and `R^{012} = 1` simultaneously violates the quadratic Bianchi / Courant–Roytenberg Jacobi
    identity with exact non-zero component `+1`. -/
theorem ctl_mixed_H_R_violates_bianchi :
    bianchiTensor (fun a b c => hFluxTensor 1 a b c + rFluxTensor 1 a b c)
      (Sum.inr 1) (Sum.inr 2) (Sum.inl 1) (Sum.inl 2) = 1 := by
  simp [bianchiTensor, etaR, eta, hFluxTensor, rFluxTensor, basisWedge3]

/-- Negative control 2: for any non-zero flux `N ≠ 0`, the `R`-flux dual-circle monodromy
    `D₀₁₂ · thetaShift(Θ_N) · D₀₁₂` lies strictly outside the geometric subgroup `GL(3,ℤ) ⋉ Λ²ℤ³`. -/
theorem ctl_rflux_monodromy_nongeometric {N : ℤ} (hN : N ≠ 0) :
    ¬ IsGeometric (factorizedXYZ * thetaShift (fluxMonodromyTheta N) * factorizedXYZ) := by
  rw [rflux_monodromy_from_hflux]
  exact ctl_qflux_monodromy_nongeometric hN

/-- Negative control 3: flipping the sign of `B_Tfold` (`b ↦ -b`) breaks the `6×6` `η`-conjugation
    of the `H`-flux generalized metric onto the `R`-flux background at `Rx = Ry = Rz = b = 1`. -/
theorem ctl_wrong_sign_rflux_fails_dft :
    etaRᵀ * genMetric (torusMetric 1 1 1) (bFluxField 1) * etaR ≠
      genMetric (rfluxMetric 1 1 1 1) (tfoldBField 1 1 (-1)) := by
  rw [dft_eta_conjugates_hflux_to_rflux one_ne_zero one_ne_zero one_ne_zero]
  intro h
  have h01 := congrFun (congrFun h (Sum.inl 0)) (Sum.inr 1)
  rw [genMetric, genMetric, rfluxMetric_inv one_ne_zero one_ne_zero one_ne_zero] at h01
  simp [tfoldBField, rfluxMetricInv] at h01
  norm_num at h01

end DualScaleStream2.TDuality.NonGeometricRFlux
