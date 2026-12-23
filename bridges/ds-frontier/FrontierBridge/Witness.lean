/-
Copyright (c) 2026 SocrateAI Scientific Agora. All rights reserved.
Bridge referencing definitions from gbdl/ds-frontier (commit 17e778f1a80e3e3f0ec495c77283360f00e2feb4):
  MIT License — Copyright (c) 2026 G. Bruno De Luca.
-/

import FrontierBridge.Radial
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Witness point inside the de Sitter stabilization window (B5)

Proves that `OM5.Homogeneous.witnessLengths` satisfies the exact Stage 2 de Sitter window
`1/4 < coefA * coefC / coefB^2 < 49/192` conditionally on the Arb + Rust certified bounds
`[1.72053e-24, 1.72056e-24]` on `OM5.Casimir.latticeSum` at `witnessLengths` (`dw = 0`, `K = 40`
box sum plus §5.3 explicit shell tail).
-/

namespace SocrateAI.FrontierDS.Bridge
open OM5.Homogeneous

private lemma witness_charge_bounds :
    (248.0502134423 : ℝ) < charge ∧ charge < (248.0502134425 : ℝ) := by
  have hpi_lo : (3.14159265358979 : ℝ) < Real.pi := by linarith only [Real.pi_gt_d20]
  have hpi_hi : Real.pi < (3.14159265358980 : ℝ) := by linarith only [Real.pi_lt_d20]
  unfold charge
  constructor
  · have h1 : (248.0502134423 : ℝ) < (2 * 3.14159265358979) ^ 3 := by norm_num
    have h2 : (2 * 3.14159265358979 : ℝ) ^ 3 < (2 * Real.pi) ^ 3 :=
      pow_lt_pow_left₀ (by linarith only [hpi_lo]) (by norm_num) (by norm_num)
    linarith only [h1, h2]
  · have h1 : (2 * Real.pi) ^ 3 < (2 * 3.14159265358980 : ℝ) ^ 3 :=
      pow_lt_pow_left₀ (by linarith only [hpi_hi]) (by linarith only [hpi_lo]) (by norm_num)
    have h2 : (2 * 3.14159265358980 : ℝ) ^ 3 < 248.0502134425 := by norm_num
    linarith only [h1, h2]

private lemma witness_coefA_bounds :
    (8.67581e-18 : ℝ) < coefA witnessLengths ∧ coefA witnessLengths < (8.67583e-18 : ℝ) := by
  obtain ⟨hq_lo, hq_hi⟩ := witness_charge_bounds
  have htw_lo : (3.57344788101e-7 : ℝ) < twistScale witnessLengths := by
    unfold twistScale witnessLengths; norm_num
  have htw_hi : twistScale witnessLengths < (3.57344788103e-7 : ℝ) := by
    unfold twistScale witnessLengths; norm_num
  have hden : (0 : ℝ) < 185.290139 * 122.606849 * 1243.45366 * 196.476972 := by norm_num
  have hch_lo : (3.57537247483e-7 : ℝ) < chargeScale witnessLengths := by
    unfold chargeScale witnessLengths
    have h1 : (3.57537247483e-7 : ℝ) <
        8 * 248.0502134423 / (185.290139 * 122.606849 * 1243.45366 * 196.476972) := by norm_num
    have h2 := div_lt_div_of_pos_right (show 8 * (248.0502134423 : ℝ) < 8 * charge by linarith only [hq_lo]) hden
    linarith only [h1, h2]
  have hch_hi : chargeScale witnessLengths < (3.57537247485e-7 : ℝ) := by
    unfold chargeScale witnessLengths
    have h1 := div_lt_div_of_pos_right (show 8 * charge < 8 * (248.0502134425 : ℝ) by linarith only [hq_hi]) hden
    have h2 : 8 * 248.0502134425 / (185.290139 * 122.606849 * 1243.45366 * 196.476972) <
        (3.57537247485e-7 : ℝ) := by norm_num
    linarith only [h1, h2]
  have hwall_eq : wallEnergy witnessLengths 0 =
      charge * (2 / 196.476972 * (1 / (3 * (1681871 * 185.290139) ^ 2))) := by
    unfold wallEnergy witnessLengths; ring
  have hfac : (0 : ℝ) < 2 / 196.476972 * (1 / (3 * (1681871 * 185.290139) ^ 2)) := by norm_num
  have hwall_lo : (8.666559e-18 : ℝ) < wallEnergy witnessLengths 0 := by
    rw [hwall_eq]
    have h1 : (8.666559e-18 : ℝ) <
        248.0502134423 * (2 / 196.476972 * (1 / (3 * (1681871 * 185.290139) ^ 2))) := by norm_num
    have h2 := mul_lt_mul_of_pos_right hq_lo hfac
    linarith only [h1, h2]
  have hwall_hi : wallEnergy witnessLengths 0 < (8.666560e-18 : ℝ) := by
    rw [hwall_eq]
    have h1 := mul_lt_mul_of_pos_right hq_hi hfac
    have h2 : 248.0502134425 * (2 / 196.476972 * (1 / (3 * (1681871 * 185.290139) ^ 2))) <
        (8.666560e-18 : ℝ) := by norm_num
    linarith only [h1, h2]
  unfold coefA
  constructor
  · have hdiff : (1.92459e-10 : ℝ) < chargeScale witnessLengths - twistScale witnessLengths := by
      linarith only [hch_lo, htw_hi]
    have hsq : (1.92459e-10 : ℝ) ^ 2 / 4 <
        (twistScale witnessLengths - chargeScale witnessLengths) ^ 2 / 4 := by
      nlinarith only [hdiff]
    have hnum : (8.67581e-18 : ℝ) < (1.92459e-10 : ℝ) ^ 2 / 4 + 8.666559e-18 := by norm_num
    linarith only [hsq, hwall_lo, hnum]
  · have hd0 : (0 : ℝ) < chargeScale witnessLengths - twistScale witnessLengths := by
      linarith only [hch_lo, htw_hi]
    have hd1 : chargeScale witnessLengths - twistScale witnessLengths < (1.92460e-10 : ℝ) := by
      linarith only [hch_hi, htw_lo]
    have hsq : (twistScale witnessLengths - chargeScale witnessLengths) ^ 2 / 4 <
        (1.92460e-10 : ℝ) ^ 2 / 4 := by
      nlinarith only [hd0, hd1]
    have hnum : (1.92460e-10 : ℝ) ^ 2 / 4 + 8.666560e-18 < (8.67583e-18 : ℝ) := by norm_num
    linarith only [hsq, hwall_hi, hnum]

private lemma witness_coefB_bounds
    (hlo : (1.72053e-24 : ℝ) ≤ OM5.Casimir.latticeSum witnessLengths.U witnessLengths.V
        witnessLengths.F witnessLengths.W witnessLengths.Z 0)
    (hhi : OM5.Casimir.latticeSum witnessLengths.U witnessLengths.V
        witnessLengths.F witnessLengths.W witnessLengths.Z 0 ≤ (1.72056e-24 : ℝ)) :
    (1.71444e-17 : ℝ) < coefB witnessLengths ∧ coefB witnessLengths < (1.71450e-17 : ℝ) := by
  obtain ⟨hq_lo, hq_hi⟩ := witness_charge_bounds
  have hden1 : (0 : ℝ) < 1681871 * 122.606849 * 93.222734 * 196.476972 := by norm_num
  have hf1_lo : (4.3783e-11 : ℝ) < fluxOne witnessLengths := by
    unfold fluxOne witnessLengths
    have h1 : (4.3783e-11 : ℝ) <
        248.0502134423 * (2 / 3) / (1681871 * 122.606849 * 93.222734 * 196.476972) := by norm_num
    have h2 := div_lt_div_of_pos_right (show (248.0502134423 : ℝ) * (2 / 3) < charge * (2 / 3) by linarith only [hq_lo]) hden1
    linarith only [h1, h2]
  have hf1_hi : fluxOne witnessLengths < (4.3784e-11 : ℝ) := by
    unfold fluxOne witnessLengths
    have h1 := div_lt_div_of_pos_right (show charge * (2 / 3) < (248.0502134425 : ℝ) * (2 / 3) by linarith only [hq_hi]) hden1
    have h2 : 248.0502134425 * (2 / 3) / (1681871 * 122.606849 * 93.222734 * 196.476972) <
        (4.3784e-11 : ℝ) := by norm_num
    linarith only [h1, h2]
  have hden2 : (0 : ℝ) < 8275.79 * 185.290139 * 93.222734 * 196.476972 := by norm_num
  have hf2_lo : (5.887800e-9 : ℝ) < fluxTwo witnessLengths := by
    unfold fluxTwo witnessLengths
    have h1 : (5.887800e-9 : ℝ) <
        248.0502134423 * (2 / 3) / (8275.79 * 185.290139 * 93.222734 * 196.476972) := by norm_num
    have h2 := div_lt_div_of_pos_right (show (248.0502134423 : ℝ) * (2 / 3) < charge * (2 / 3) by linarith only [hq_lo]) hden2
    linarith only [h1, h2]
  have hf2_hi : fluxTwo witnessLengths < (5.887801e-9 : ℝ) := by
    unfold fluxTwo witnessLengths
    have h1 := div_lt_div_of_pos_right (show charge * (2 / 3) < (248.0502134425 : ℝ) * (2 / 3) by linarith only [hq_hi]) hden2
    have h2 : 248.0502134425 * (2 / 3) / (8275.79 * 185.290139 * 93.222734 * 196.476972) <
        (5.887801e-9 : ℝ) := by norm_num
    linarith only [h1, h2]
  have hcas_lo : (2.581152e-17 : ℝ) < innerCasimir witnessLengths zeroShears := by
    unfold innerCasimir zeroShears; dsimp only
    have hnum : (2.581152e-17 : ℝ) < 60480 * 248.0502134423 * 1.72053e-24 := by norm_num
    nlinarith only [hq_lo, hlo, hnum]
  have hcas_hi : innerCasimir witnessLengths zeroShears < (2.581198e-17 : ℝ) := by
    unfold innerCasimir zeroShears; dsimp only
    have hnum : (60480 * 248.0502134425 * 1.72056e-24 : ℝ) < 2.581198e-17 := by norm_num
    nlinarith only [hq_hi, hhi, hlo, hnum]
  unfold coefB
  constructor
  · have hf1_sq : fluxOne witnessLengths ^ 2 < (4.3784e-11 : ℝ) ^ 2 := by nlinarith only [hf1_lo, hf1_hi]
    have hf2_sq : fluxTwo witnessLengths ^ 2 < (5.887801e-9 : ℝ) ^ 2 := by nlinarith only [hf2_lo, hf2_hi]
    have hnum : (1.71444e-17 : ℝ) <
        2.581152e-17 - ((4.3784e-11 : ℝ) ^ 2 + (5.887801e-9 : ℝ) ^ 2) / 4 := by norm_num
    linarith only [hcas_lo, hf1_sq, hf2_sq, hnum]
  · have hf1_sq : (4.3783e-11 : ℝ) ^ 2 < fluxOne witnessLengths ^ 2 := by nlinarith only [hf1_lo]
    have hf2_sq : (5.887800e-9 : ℝ) ^ 2 < fluxTwo witnessLengths ^ 2 := by nlinarith only [hf2_lo]
    have hnum : 2.581198e-17 - ((4.3783e-11 : ℝ) ^ 2 + (5.887800e-9 : ℝ) ^ 2) / 4 <
        (1.71450e-17 : ℝ) := by norm_num
    linarith only [hcas_hi, hf1_sq, hf2_sq, hnum]

private lemma witness_coefC_bounds :
    (8.50634e-18 : ℝ) < coefC witnessLengths ∧ coefC witnessLengths < (8.50636e-18 : ℝ) := by
  obtain ⟨hq_lo, hq_hi⟩ := witness_charge_bounds
  have hden : (0 : ℝ) < 1681871 * 8275.79 * 1243.45366 * 196.476972 := by norm_num
  have hf3_eq : fluxThree witnessLengths 0 =
      charge * 79966 / (1681871 * 8275.79 * 1243.45366 * 196.476972) := by
    unfold fluxThree witnessLengths; ring
  have hf3_lo : (5.833128e-9 : ℝ) < fluxThree witnessLengths 0 := by
    rw [hf3_eq]
    have h1 : (5.833128e-9 : ℝ) <
        248.0502134423 * 79966 / (1681871 * 8275.79 * 1243.45366 * 196.476972) := by norm_num
    have h2 := div_lt_div_of_pos_right (show (248.0502134423 : ℝ) * 79966 < charge * 79966 by linarith only [hq_lo]) hden
    linarith only [h1, h2]
  have hf3_hi : fluxThree witnessLengths 0 < (5.833129e-9 : ℝ) := by
    rw [hf3_eq]
    have h1 := div_lt_div_of_pos_right (show charge * 79966 < (248.0502134425 : ℝ) * 79966 by linarith only [hq_hi]) hden
    have h2 : 248.0502134425 * 79966 / (1681871 * 8275.79 * 1243.45366 * 196.476972) <
        (5.833129e-9 : ℝ) := by norm_num
    linarith only [h1, h2]
  unfold coefC
  constructor
  · have hnum : (8.50634e-18 : ℝ) < (5.833128e-9 : ℝ) ^ 2 / 4 := by norm_num
    nlinarith only [hf3_lo, hnum]
  · have hnum : (5.833129e-9 : ℝ) ^ 2 / 4 < (8.50636e-18 : ℝ) := by norm_num
    nlinarith only [hf3_lo, hf3_hi, hnum]

/-- B5 — le témoin de l'article est dans la fenêtre, sous bornes certifiées de la somme
    issues de la certification Arb + Rust (§5.3, K = 40 + borne de queue par couronnes),
    arrondies vers l'extérieur : `LO = 1.72053e-24`, `HI = 1.72056e-24`. -/
theorem witness_in_window
    (hlo : (1.72053e-24 : ℝ) ≤ OM5.Casimir.latticeSum witnessLengths.U witnessLengths.V
        witnessLengths.F witnessLengths.W witnessLengths.Z 0)
    (hhi : OM5.Casimir.latticeSum witnessLengths.U witnessLengths.V
        witnessLengths.F witnessLengths.W witnessLengths.Z 0 ≤ (1.72056e-24 : ℝ)) :
    1 / 4 < coefA witnessLengths * coefC witnessLengths / coefB witnessLengths ^ 2
      ∧ coefA witnessLengths * coefC witnessLengths / coefB witnessLengths ^ 2 < 49 / 192 := by
  obtain ⟨hA_lo, hA_hi⟩ := witness_coefA_bounds
  obtain ⟨hB_lo, hB_hi⟩ := witness_coefB_bounds hlo hhi
  obtain ⟨hC_lo, hC_hi⟩ := witness_coefC_bounds
  have hB2_pos : 0 < coefB witnessLengths ^ 2 := sq_pos_of_pos (by linarith only [hB_lo])
  constructor
  · rw [lt_div_iff₀ hB2_pos]
    have hAC_lo : (8.67581e-18 : ℝ) * 8.50634e-18 < coefA witnessLengths * coefC witnessLengths := by
      nlinarith only [hA_lo, hC_lo]
    have hB2_hi : coefB witnessLengths ^ 2 < (1.71450e-17 : ℝ) ^ 2 := by nlinarith only [hB_lo, hB_hi]
    have hnum : (1 / 4 : ℝ) * (1.71450e-17 : ℝ) ^ 2 < (8.67581e-18 : ℝ) * 8.50634e-18 := by norm_num
    linarith only [hAC_lo, hB2_hi, hnum]
  · rw [div_lt_iff₀ hB2_pos]
    have hAC_hi : coefA witnessLengths * coefC witnessLengths < (8.67583e-18 : ℝ) * 8.50636e-18 := by
      nlinarith only [hA_lo, hA_hi, hC_lo, hC_hi]
    have hB2_lo : (1.71444e-17 : ℝ) ^ 2 < coefB witnessLengths ^ 2 := by nlinarith only [hB_lo]
    have hnum : (8.67583e-18 : ℝ) * 8.50636e-18 < (49 / 192 : ℝ) * (1.71444e-17 : ℝ) ^ 2 := by
      norm_num
    linarith only [hAC_hi, hB2_lo, hnum]

end SocrateAI.FrontierDS.Bridge
