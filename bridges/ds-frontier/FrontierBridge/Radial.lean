/-
Copyright (c) 2026 SocrateAI Scientific Agora. All rights reserved.
Bridge referencing definitions from gbdl/ds-frontier (commit 17e778f1a80e3e3f0ec495c77283360f00e2feb4):
  MIT License — Copyright (c) 2026 G. Bruno De Luca.
-/

import FrontierBridge.Window
import FrontierBridge.Lattice
import OM5.Homogeneous

/-!
# Exact radial reduction and de Sitter window equivalence for OM5.Homogeneous.referenceEnergy (B3, B4)

Connects `OM5.Homogeneous.referenceEnergy` along the radial slice `ρ = t^2` (`(X, Y) ↦ t^5 (X, Y)`,
`(U, V, F, W, Z) ↦ t^2 (U, V, F, W, Z)`) directly to `SocrateAI.FrontierDS.dS_window_isLocalMin`
at `m = 6` (`upperEdge 6 = 49/192`, eq. 4.23 of arXiv:2612.30255).
-/

namespace SocrateAI.FrontierDS.Bridge
open OM5.Homogeneous

/-- Chemin radial ; ρ = t². -/
noncomputable def radial (L : Lengths) (t : ℝ) : Lengths :=
  ⟨t ^ 5 * L.X, t ^ 5 * L.Y, t ^ 2 * L.U, t ^ 2 * L.V, t ^ 2 * L.F, t ^ 2 * L.W, t ^ 2 * L.Z⟩

/-- Coefficients de l'éq. (4.20), sans le facteur de Weyl. -/
noncomputable def coefA (L : Lengths) : ℝ :=
  (twistScale L - chargeScale L) ^ 2 / 4 + wallEnergy L 0

noncomputable def coefB (L : Lengths) : ℝ :=
  innerCasimir L zeroShears - (fluxOne L ^ 2 + fluxTwo L ^ 2) / 4

noncomputable def coefC (L : Lengths) : ℝ :=
  fluxThree L 0 ^ 2 / 4

/-- B3 — réduction radiale exacte de leur potentiel (éq. 4.19). -/
theorem referenceEnergy_radial {L : Lengths} (hL : L.Positive) {t : ℝ} (ht : 0 < t) (refVol : ℝ) :
    referenceEnergy refVol (radial L t) zeroShears 0
      = weyl refVol L * (coefA L / t ^ 36 - coefB L / t ^ 42 + coefC L / t ^ 48) := by
  obtain ⟨hx, hy, hu, hv, hf, hw, hz⟩ := hL
  have hcas : innerCasimir (radial L t) zeroShears = innerCasimir L zeroShears / t ^ 22 := by
    unfold innerCasimir radial zeroShears
    dsimp only
    rw [latticeSum_scale (sq_pos_of_pos ht)]
    have hpow : (t ^ 2) ^ 11 = t ^ 22 := by ring
    rw [hpow]
    ring
  unfold referenceEnergy treeEnergy coefA coefB coefC
  rw [hcas]
  unfold weyl volume radial zeroShears twistScale chargeScale wallEnergy fluxOne fluxTwo fluxThree
  dsimp only
  field_simp [ht.ne', hx.ne', hy.ne', hu.ne', hv.ne', hf.ne', hw.ne', hz.ne']
  ring

/-- B4 — leur potentiel, restreint au chemin radial, a un creux positif ssi la fenêtre est satisfaite. -/
theorem radial_window_iff {L : Lengths} (hL : L.Positive) {refVol : ℝ} (hr : 0 < refVol)
    (hA : 0 < coefA L) (hB : 0 < coefB L) (hC : 0 < coefC L) :
    (∃ t : ℝ, 0 < t ∧ IsLocalMin (fun t => referenceEnergy refVol (radial L t) zeroShears 0) t
        ∧ 0 < referenceEnergy refVol (radial L t) zeroShears 0)
    ↔ (1 / 4 < coefA L * coefC L / coefB L ^ 2 ∧ coefA L * coefC L / coefB L ^ 2 < 49 / 192) := by
  rw [← SocrateAI.FrontierDS.upperEdge_six,
      ← SocrateAI.FrontierDS.dS_window_isLocalMin 6 (by norm_num) hA hB hC]
  have hw_pos : 0 < weyl refVol L := weyl_pos hr hL
  let f : ℝ → ℝ := fun t => referenceEnergy refVol (radial L t) zeroShears 0
  let V : ℝ → ℝ := SocrateAI.FrontierDS.V3 6 (coefA L) (coefB L) (coefC L)
  let φ : ℝ → ℝ := fun t => (t ^ 6)⁻¹
  let ψ : ℝ → ℝ := fun x => x ^ (-(1 / 6 : ℝ))
  have hf_eq : ∀ {t : ℝ}, 0 < t → f t = weyl refVol L * V (φ t) := by
    intro t ht
    dsimp only [f, V, φ, SocrateAI.FrontierDS.V3]
    rw [referenceEnergy_radial hL ht refVol]
    congr 1
    field_simp [ht.ne']
  have hψ_pos : ∀ {x : ℝ}, 0 < x → 0 < ψ x := fun {x} hx => Real.rpow_pos_of_pos hx _
  have hφ_pos : ∀ {t : ℝ}, 0 < t → 0 < φ t := fun {t} ht => inv_pos.mpr (pow_pos ht 6)
  have hφψ : ∀ {x : ℝ}, 0 < x → φ (ψ x) = x := by
    intro x hx
    dsimp only [φ, ψ]
    rw [← Real.rpow_natCast (x ^ (-(1 / 6 : ℝ))) 6, ← Real.rpow_mul hx.le]
    norm_num
    rw [Real.rpow_neg_one, inv_inv]
  have hψφ : ∀ {t : ℝ}, 0 < t → ψ (φ t) = t := by
    intro t ht
    dsimp only [φ, ψ]
    rw [← Real.rpow_natCast t 6, ← Real.rpow_neg ht.le, ← Real.rpow_mul ht.le]
    norm_num
  have hφ_cont : ∀ {t : ℝ}, 0 < t → ContinuousAt φ t := fun {t} ht =>
    (continuousAt_id.pow 6).inv₀ (pow_ne_zero 6 ht.ne')
  have hψ_cont : ∀ {x : ℝ}, 0 < x → ContinuousAt ψ x := fun {x} hx =>
    continuousAt_id.rpow continuousAt_const (Or.inl hx.ne')
  constructor
  · rintro ⟨t, ht, hmin, hpos⟩
    refine ⟨φ t, hφ_pos ht, ?_, ?_⟩
    · -- IsLocalMin V (φ t)
      have hψt : ψ (φ t) = t := hψφ ht
      have htend : Filter.Tendsto ψ (nhds (φ t)) (nhds t) := by
        simpa only [hψt] using (hψ_cont (hφ_pos ht)).tendsto
      have hnear_f : ∀ᶠ y in nhds (φ t), f t ≤ f (ψ y) := htend.eventually hmin
      have hnear_pos : ∀ᶠ y in nhds (φ t), 0 < y := Ioi_mem_nhds (hφ_pos ht)
      filter_upwards [hnear_f, hnear_pos] with y hfy hy
      have h1 : f t = weyl refVol L * V (φ t) := hf_eq ht
      have h2 : f (ψ y) = weyl refVol L * V y := by rw [hf_eq (hψ_pos hy), hφψ hy]
      rw [h1, h2] at hfy
      exact (mul_le_mul_iff_right₀ hw_pos).mp hfy
    · -- 0 < V (φ t)
      have h1 : f t = weyl refVol L * V (φ t) := hf_eq ht
      change 0 < f t at hpos
      rw [h1] at hpos
      nlinarith
  · rintro ⟨x, hx, hmin, hpos⟩
    refine ⟨ψ x, hψ_pos hx, ?_, ?_⟩
    · -- IsLocalMin f (ψ x)
      have hφx : φ (ψ x) = x := hφψ hx
      have htend : Filter.Tendsto φ (nhds (ψ x)) (nhds x) := by
        simpa only [hφx] using (hφ_cont (hψ_pos hx)).tendsto
      have hnear_V : ∀ᶠ u in nhds (ψ x), V x ≤ V (φ u) := htend.eventually hmin
      have hnear_pos : ∀ᶠ u in nhds (ψ x), 0 < u := Ioi_mem_nhds (hψ_pos hx)
      change ∀ᶠ u in nhds (ψ x), f (ψ x) ≤ f u
      filter_upwards [hnear_V, hnear_pos] with u hVu hu
      rw [hf_eq (hψ_pos hx), hφx, hf_eq hu]
      exact mul_le_mul_of_nonneg_left hVu hw_pos.le
    · -- 0 < f (ψ x)
      change 0 < f (ψ x)
      rw [hf_eq (hψ_pos hx), hφψ hx]
      exact mul_pos hw_pos hpos

end SocrateAI.FrontierDS.Bridge
