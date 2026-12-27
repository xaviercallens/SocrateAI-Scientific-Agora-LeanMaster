/-
Copyright (c) 2026 SocrateAI Scientific Agora. All rights reserved.
Bridge referencing definitions from gbdl/ds-frontier (commit 17e778f1a80e3e3f0ec495c77283360f00e2feb4):
  MIT License — Copyright (c) 2026 G. Bruno De Luca.
-/

import OM5.Winding
import Mathlib.Analysis.PSeries
import Mathlib.Analysis.Normed.Ring.InfiniteSum
import Mathlib.Tactic

/-!
# Casimir winding lattice sum: homogeneity, summability, and positivity (B1, B2)

Establishes scaling (`B1`), absolute summability (`B2`: `term_summable`), and strict positivity
(`latticeSum_pos`) for `OM5.Casimir.latticeSum` from `gbdl/ds-frontier/appendix-f/OM5/Winding.lean`.
Without `Summable`, Lean's `tsum` defaults to `0`; `B2` discharges that gap for all positive lengths.
-/

namespace SocrateAI.FrontierDS.Bridge

/-- B1 — homogénéité de la somme de Casimir (vraie même sans sommabilité : `tsum_mul_left`). -/
theorem latticeSum_scale {s : ℝ} (hs : 0 < s) (U V F W Z dw : ℝ) :
    OM5.Casimir.latticeSum (s * U) (s * V) (s * F) (s * W) (s * Z) dw
      = OM5.Casimir.latticeSum U V F W Z dw / s ^ 11 := by
  unfold OM5.Casimir.latticeSum
  have hterm : ∀ j : OM5.Casimir.Index,
      OM5.Casimir.term (s * U) (s * V) (s * F) (s * W) (s * Z) dw j =
        OM5.Casimir.term U V F W Z dw j * (s ^ 11)⁻¹ := by
    rintro ⟨u, v, t, s', z⟩
    unfold OM5.Casimir.term
    have hsq : OM5.Casimir.lengthSq (s * U) (s * V) (s * F) (s * W) (s * Z) dw (u, v, t, s', z) =
        s ^ 2 * OM5.Casimir.lengthSq U V F W Z dw (u, v, t, s', z) := by
      unfold OM5.Casimir.lengthSq
      ring
    rw [hsq, Real.sqrt_mul (sq_nonneg s), Real.sqrt_sq hs.le, mul_pow, mul_inv, mul_comm]
  simp_rw [hterm, div_eq_mul_inv]
  exact tsum_mul_right

private lemma halfShift_ne_zero (n : ℤ) : OM5.Casimir.halfShift n ≠ 0 := by
  unfold OM5.Casimir.halfShift
  intro h
  have h2 : (2 * n + 1 : ℤ) = 0 := by
    have : ((2 * n + 1 : ℤ) : ℝ) = 0 := by push_cast; linarith
    exact_mod_cast this
  omega

private lemma halfShift_abs_pos (n : ℤ) : 0 < |OM5.Casimir.halfShift n| :=
  abs_pos.mpr (halfShift_ne_zero n)

private lemma half_abs_le_halfShift (n : ℤ) (hn : n ≠ 0) :
    |(n : ℝ)| / 2 ≤ |OM5.Casimir.halfShift n| := by
  unfold OM5.Casimir.halfShift
  rcases lt_or_gt_of_ne hn with hlt | hgt
  · have hn1 : (n : ℝ) ≤ -1 := by exact_mod_cast (show n ≤ -1 by omega)
    rw [abs_of_neg (by linarith : (n : ℝ) < 0), abs_of_neg (by linarith : (n : ℝ) + 1 / 2 < 0)]
    linarith
  · have hn1 : (1 : ℝ) ≤ (n : ℝ) := by exact_mod_cast (show 1 ≤ n by omega)
    rw [abs_of_pos (by linarith : (0 : ℝ) < n), abs_of_pos (by linarith : (0 : ℝ) < n + 1 / 2)]
    linarith

private lemma summable_halfShift_inv_rpow :
    Summable (fun n : ℤ => (|OM5.Casimir.halfShift n| ^ (11 / 5 : ℝ))⁻¹) := by
  let g : ℤ → ℝ := fun n => (|OM5.Casimir.halfShift n| ^ (11 / 5 : ℝ))⁻¹
  let h0 : ℤ → ℝ := fun n => if n = 0 then g 0 else 0
  let h1 : ℤ → ℝ := fun n => (2 : ℝ) ^ (11 / 5 : ℝ) * |(n : ℝ)| ^ (-(11 / 5 : ℝ))
  have hs0 : Summable h0 := by
    apply summable_of_ne_finset_zero (s := {0})
    intro n hn
    simp only [Finset.mem_singleton] at hn
    simp [h0, hn]
  have hs1 : Summable h1 :=
    (Real.summable_abs_int_rpow (by norm_num : (1 : ℝ) < 11 / 5)).mul_left ((2 : ℝ) ^ (11 / 5 : ℝ))
  refine Summable.of_nonneg_of_le (fun n => by positivity) (fun n => ?_) (hs0.add hs1)
  by_cases hn : n = 0
  · subst hn
    have h1_nonneg : 0 ≤ h1 0 := by dsimp only [h1]; positivity
    simp only [h0, ite_true]
    linarith
  · have h0_zero : h0 n = 0 := by simp [h0, hn]
    rw [h0_zero, zero_add]
    have hpos_n : 0 < |(n : ℝ)| := abs_pos.mpr (Int.cast_ne_zero.mpr hn)
    have hle : |(n : ℝ)| / 2 ≤ |OM5.Casimir.halfShift n| := half_abs_le_halfShift n hn
    have hpow : (|(n : ℝ)| / 2) ^ (11 / 5 : ℝ) ≤ |OM5.Casimir.halfShift n| ^ (11 / 5 : ℝ) :=
      Real.rpow_le_rpow (by positivity) hle (by norm_num)
    have hdiv : (|(n : ℝ)| / 2) ^ (11 / 5 : ℝ) =
        |(n : ℝ)| ^ (11 / 5 : ℝ) / (2 : ℝ) ^ (11 / 5 : ℝ) :=
      Real.div_rpow (abs_nonneg _) (by norm_num) (11 / 5 : ℝ)
    have hinv : (|OM5.Casimir.halfShift n| ^ (11 / 5 : ℝ))⁻¹ ≤
        ((|(n : ℝ)| / 2) ^ (11 / 5 : ℝ))⁻¹ :=
      inv_anti₀ (by positivity) hpow
    calc g n ≤ ((|(n : ℝ)| / 2) ^ (11 / 5 : ℝ))⁻¹ := hinv
      _ = (2 : ℝ) ^ (11 / 5 : ℝ) * (|(n : ℝ)| ^ (11 / 5 : ℝ))⁻¹ := by
          rw [hdiv, inv_div, div_eq_mul_inv]
      _ = h1 n := by
          dsimp only [h1]
          rw [Real.rpow_neg (abs_nonneg _)]

private lemma shear_quad_lower {F W : ℝ} (hF : 0 < F) (hW : 0 < W) (dw : ℝ) :
    ∃ c > 0, ∀ x y : ℝ, c * (x ^ 2 + y ^ 2) ≤ (F * (x - 5 / 6 * y) + dw * W * y) ^ 2 + (W * y) ^ 2 := by
  set a : ℝ := -5 / 6 + dw * W / F
  set δ : ℝ := min (F ^ 2) (W ^ 2 / (2 * (a ^ 2 + 1)))
  have hδ_pos : 0 < δ := lt_min (sq_pos_of_pos hF) (by positivity)
  have hδF : δ ≤ F ^ 2 := min_le_left _ _
  have hδW : δ ≤ W ^ 2 / (2 * (a ^ 2 + 1)) := min_le_right _ _
  set c : ℝ := min (δ / 2) (W ^ 2 / 2)
  refine ⟨c, lt_min (by positivity) (by positivity), fun x y => ?_⟩
  have hlin : F * (x - 5 / 6 * y) + dw * W * y = F * (x + a * y) := by
    dsimp only [a]; field_simp [hF.ne']; ring
  rw [hlin]
  have h1 : δ * (x + a * y) ^ 2 ≤ (F * (x + a * y)) ^ 2 := by
    have : (F * (x + a * y)) ^ 2 = F ^ 2 * (x + a * y) ^ 2 := by ring
    rw [this]
    exact mul_le_mul_of_nonneg_right hδF (sq_nonneg _)
  have h2 : x ^ 2 ≤ 2 * (x + a * y) ^ 2 + 2 * a ^ 2 * y ^ 2 := by
    nlinarith [sq_nonneg (x + 2 * a * y)]
  have h3 : δ * (2 * (a ^ 2 + 1)) ≤ W ^ 2 :=
    (le_div_iff₀ (by positivity : 0 < 2 * (a ^ 2 + 1))).mp hδW
  have h4 : δ * a ^ 2 ≤ W ^ 2 / 2 := by nlinarith
  have h5 : (δ / 2) * x ^ 2 + (W ^ 2 / 2) * y ^ 2 ≤ δ * (x + a * y) ^ 2 + (W * y) ^ 2 := by
    have hmul : (δ / 2) * x ^ 2 ≤ δ * (x + a * y) ^ 2 + (δ * a ^ 2) * y ^ 2 := by
      nlinarith
    have hWy : (δ * a ^ 2) * y ^ 2 + (W ^ 2 / 2) * y ^ 2 ≤ (W * y) ^ 2 := by
      have : (W * y) ^ 2 = W ^ 2 * y ^ 2 := by ring
      rw [this]
      nlinarith [sq_nonneg y]
    linarith
  have hc1 : c ≤ δ / 2 := min_le_left _ _
  have hc2 : c ≤ W ^ 2 / 2 := min_le_right _ _
  have h6 : c * (x ^ 2 + y ^ 2) ≤ (δ / 2) * x ^ 2 + (W ^ 2 / 2) * y ^ 2 := by
    nlinarith [sq_nonneg x, sq_nonneg y]
  linarith

private lemma inv_sqrt_pow11_bound {lam hu hv ht hs hz L : ℝ}
    (hlam : 0 < lam) (hhu : 0 < hu) (hhv : 0 < hv) (hht : 0 < ht) (hhs : 0 < hs) (hhz : 0 < hz)
    (hL : lam * (hu ^ 2 + hv ^ 2 + ht ^ 2 + hs ^ 2 + hz ^ 2) ≤ L) :
    (Real.sqrt L ^ 11)⁻¹ ≤
      (Real.sqrt lam ^ 11)⁻¹ *
        ((hu ^ (11 / 5 : ℝ))⁻¹ * ((hv ^ (11 / 5 : ℝ))⁻¹ *
          ((ht ^ (11 / 5 : ℝ))⁻¹ * ((hs ^ (11 / 5 : ℝ))⁻¹ * (hz ^ (11 / 5 : ℝ))⁻¹)))) := by
  have h1 : 0 ≤ hu ^ 2 := sq_nonneg hu
  have h2 : 0 ≤ hv ^ 2 := sq_nonneg hv
  have h3 : 0 ≤ ht ^ 2 := sq_nonneg ht
  have h4 : 0 ≤ hs ^ 2 := sq_nonneg hs
  have h5 : 0 ≤ hz ^ 2 := sq_nonneg hz
  set S : ℝ := hu ^ 2 + hv ^ 2 + ht ^ 2 + hs ^ 2 + hz ^ 2
  have hS_pos : 0 < S := by positivity
  have hSnn : 0 ≤ S := hS_pos.le
  have b1 : hu ^ 2 ≤ S := by dsimp only [S]; linarith
  have b2 : hv ^ 2 ≤ S := by dsimp only [S]; linarith
  have b3 : ht ^ 2 ≤ S := by dsimp only [S]; linarith
  have b4 : hs ^ 2 ≤ S := by dsimp only [S]; linarith
  have b5 : hz ^ 2 ≤ S := by dsimp only [S]; linarith
  have hprod : hu ^ 2 * (hv ^ 2 * (ht ^ 2 * (hs ^ 2 * hz ^ 2))) ≤ S ^ 5 := by
    have m45 : hs ^ 2 * hz ^ 2 ≤ S * S := mul_le_mul b4 b5 h5 hSnn
    have m345 : ht ^ 2 * (hs ^ 2 * hz ^ 2) ≤ S * (S * S) :=
      mul_le_mul b3 m45 (mul_nonneg h4 h5) hSnn
    have m2345 : hv ^ 2 * (ht ^ 2 * (hs ^ 2 * hz ^ 2)) ≤ S * (S * (S * S)) :=
      mul_le_mul b2 m345 (mul_nonneg h3 (mul_nonneg h4 h5)) hSnn
    have m12345 : hu ^ 2 * (hv ^ 2 * (ht ^ 2 * (hs ^ 2 * hz ^ 2))) ≤ S * (S * (S * (S * S))) :=
      mul_le_mul b1 m2345 (mul_nonneg h2 (mul_nonneg h3 (mul_nonneg h4 h5))) hSnn
    exact m12345.trans_eq (by ring)
  have h45 : 0 ≤ hs ^ 2 * hz ^ 2 := mul_nonneg h4 h5
  have h345 : 0 ≤ ht ^ 2 * (hs ^ 2 * hz ^ 2) := mul_nonneg h3 h45
  have h2345 : 0 ≤ hv ^ 2 * (ht ^ 2 * (hs ^ 2 * hz ^ 2)) := mul_nonneg h2 h345
  have h12345 : 0 ≤ hu ^ 2 * (hv ^ 2 * (ht ^ 2 * (hs ^ 2 * hz ^ 2))) := mul_nonneg h1 h2345
  have hrpow : hu ^ (11 / 5 : ℝ) * (hv ^ (11 / 5 : ℝ) * (ht ^ (11 / 5 : ℝ) *
      (hs ^ (11 / 5 : ℝ) * hz ^ (11 / 5 : ℝ)))) ≤ Real.sqrt S ^ 11 := by
    have hle := Real.rpow_le_rpow h12345 hprod (by norm_num : (0 : ℝ) ≤ 11 / 10)
    have hsq_pow : ∀ x : ℝ, 0 < x → (x ^ 2) ^ (11 / 10 : ℝ) = x ^ (11 / 5 : ℝ) := by
      intro x hx
      rw [← Real.rpow_natCast x 2, ← Real.rpow_mul hx.le]
      norm_num
    have hS_pow : (S ^ 5) ^ (11 / 10 : ℝ) = Real.sqrt S ^ 11 := by
      rw [Real.sqrt_eq_rpow, ← Real.rpow_natCast S 5, ← Real.rpow_mul hS_pos.le,
          ← Real.rpow_natCast (S ^ (1 / 2 : ℝ)) 11, ← Real.rpow_mul hS_pos.le]
      norm_num
    rw [Real.mul_rpow h1 h2345, Real.mul_rpow h2 h345, Real.mul_rpow h3 h45, Real.mul_rpow h4 h5,
        hsq_pow hu hhu, hsq_pow hv hhv, hsq_pow ht hht, hsq_pow hs hhs, hsq_pow hz hhz,
        hS_pow] at hle
    exact hle
  have hdenom : Real.sqrt lam ^ 11 * (hu ^ (11 / 5 : ℝ) * (hv ^ (11 / 5 : ℝ) *
      (ht ^ (11 / 5 : ℝ) * (hs ^ (11 / 5 : ℝ) * hz ^ (11 / 5 : ℝ))))) ≤ Real.sqrt L ^ 11 := by
    have hsqrt_le : Real.sqrt lam * Real.sqrt S ≤ Real.sqrt L := by
      rw [← Real.sqrt_mul hlam.le]
      exact Real.sqrt_le_sqrt hL
    have step1 := mul_le_mul_of_nonneg_left hrpow (pow_nonneg (Real.sqrt_nonneg lam) 11)
    have step2 := pow_le_pow_left₀ (mul_nonneg (Real.sqrt_nonneg lam) (Real.sqrt_nonneg S)) hsqrt_le 11
    exact step1.trans ((mul_pow _ _ 11).symm.le.trans step2)
  have hpos_lhs : 0 < Real.sqrt lam ^ 11 * (hu ^ (11 / 5 : ℝ) * (hv ^ (11 / 5 : ℝ) *
      (ht ^ (11 / 5 : ℝ) * (hs ^ (11 / 5 : ℝ) * hz ^ (11 / 5 : ℝ))))) := by
    refine mul_pos (pow_pos (Real.sqrt_pos.mpr hlam) 11) ?_
    exact mul_pos (Real.rpow_pos_of_pos hhu _) (mul_pos (Real.rpow_pos_of_pos hhv _)
      (mul_pos (Real.rpow_pos_of_pos hht _) (mul_pos (Real.rpow_pos_of_pos hhs _)
        (Real.rpow_pos_of_pos hhz _))))
  have hinv := inv_anti₀ hpos_lhs hdenom
  have hprod_inv : ∀ a b c d e f : ℝ,
      (a * (b * (c * (d * (e * f)))))⁻¹ = a⁻¹ * (b⁻¹ * (c⁻¹ * (d⁻¹ * (e⁻¹ * f⁻¹)))) := by
    intro a b c d e f
    simp only [mul_inv]
  rw [hprod_inv] at hinv
  exact hinv

/-- B2 — sommabilité (sans elle, `tsum` vaut 0 par convention et `innerCasimir` serait nul). -/
theorem term_summable {U V F W Z : ℝ} (hU : 0 < U) (hV : 0 < V) (hF : 0 < F)
    (hW : 0 < W) (hZ : 0 < Z) (dw : ℝ) :
    Summable (OM5.Casimir.term U V F W Z dw) := by
  obtain ⟨c2, hc2_pos, hc2⟩ := shear_quad_lower hF hW dw
  set lam : ℝ := min (U ^ 2) (min (V ^ 2) (min (Z ^ 2) c2))
  have hlam_pos : 0 < lam :=
    lt_min (sq_pos_of_pos hU) (lt_min (sq_pos_of_pos hV) (lt_min (sq_pos_of_pos hZ) hc2_pos))
  have hlamU : lam ≤ U ^ 2 := min_le_left _ _
  have hlamV : lam ≤ V ^ 2 := (min_le_right _ _).trans (min_le_left _ _)
  have hlamZ : lam ≤ Z ^ 2 := (min_le_right _ _).trans ((min_le_right _ _).trans (min_le_left _ _))
  have hlam2 : lam ≤ c2 := (min_le_right _ _).trans ((min_le_right _ _).trans (min_le_right _ _))
  let f1 : ℤ → ℝ := fun n => (|OM5.Casimir.halfShift n| ^ (11 / 5 : ℝ))⁻¹
  have hf1_sum : Summable f1 := summable_halfShift_inv_rpow
  have hf1_nn : ∀ n : ℤ, 0 ≤ f1 n := fun n => by dsimp only [f1]; positivity
  have hsum2 : Summable (fun p : ℤ × ℤ => f1 p.1 * f1 p.2) :=
    hf1_sum.mul_of_nonneg hf1_sum hf1_nn hf1_nn
  have hnn2 : ∀ p : ℤ × ℤ, 0 ≤ f1 p.1 * f1 p.2 := fun p => mul_nonneg (hf1_nn p.1) (hf1_nn p.2)
  have hsum3 : Summable (fun p : ℤ × ℤ × ℤ => f1 p.1 * (f1 p.2.1 * f1 p.2.2)) :=
    hf1_sum.mul_of_nonneg hsum2 hf1_nn hnn2
  have hnn3 : ∀ p : ℤ × ℤ × ℤ, 0 ≤ f1 p.1 * (f1 p.2.1 * f1 p.2.2) :=
    fun p => mul_nonneg (hf1_nn p.1) (hnn2 p.2)
  have hsum4 : Summable (fun p : ℤ × ℤ × ℤ × ℤ => f1 p.1 * (f1 p.2.1 * (f1 p.2.2.1 * f1 p.2.2.2))) :=
    hf1_sum.mul_of_nonneg hsum3 hf1_nn hnn3
  have hnn4 : ∀ p : ℤ × ℤ × ℤ × ℤ, 0 ≤ f1 p.1 * (f1 p.2.1 * (f1 p.2.2.1 * f1 p.2.2.2)) :=
    fun p => mul_nonneg (hf1_nn p.1) (hnn3 p.2)
  have hsum5 : Summable (fun p : OM5.Casimir.Index =>
      f1 p.1 * (f1 p.2.1 * (f1 p.2.2.1 * (f1 p.2.2.2.1 * f1 p.2.2.2.2)))) :=
    hf1_sum.mul_of_nonneg hsum4 hf1_nn hnn4
  let C : ℝ := (Real.sqrt lam ^ 11)⁻¹
  have hmajor : Summable (fun p : OM5.Casimir.Index =>
      C * (f1 p.1 * (f1 p.2.1 * (f1 p.2.2.1 * (f1 p.2.2.2.1 * f1 p.2.2.2.2))))) :=
    hsum5.mul_left C
  refine Summable.of_nonneg_of_le (OM5.Casimir.term_nonneg U V F W Z dw) (fun j => ?_) hmajor
  rcases j with ⟨u, v, t, s, z⟩
  have hL_ge : lam * (|OM5.Casimir.halfShift u| ^ 2 + |OM5.Casimir.halfShift v| ^ 2 +
      |OM5.Casimir.halfShift t| ^ 2 + |OM5.Casimir.halfShift s| ^ 2 +
      |OM5.Casimir.halfShift z| ^ 2) ≤ OM5.Casimir.lengthSq U V F W Z dw (u, v, t, s, z) := by
    unfold OM5.Casimir.lengthSq
    have hts := hc2 (OM5.Casimir.halfShift t) (OM5.Casimir.halfShift s)
    have hU' : lam * |OM5.Casimir.halfShift u| ^ 2 ≤ (U * OM5.Casimir.halfShift u) ^ 2 := by
      rw [mul_pow, sq_abs]; exact mul_le_mul_of_nonneg_right hlamU (sq_nonneg _)
    have hV' : lam * |OM5.Casimir.halfShift v| ^ 2 ≤ (V * OM5.Casimir.halfShift v) ^ 2 := by
      rw [mul_pow, sq_abs]; exact mul_le_mul_of_nonneg_right hlamV (sq_nonneg _)
    have hZ' : lam * |OM5.Casimir.halfShift z| ^ 2 ≤ (Z * OM5.Casimir.halfShift z) ^ 2 := by
      rw [mul_pow, sq_abs]; exact mul_le_mul_of_nonneg_right hlamZ (sq_nonneg _)
    have h2' : lam * (|OM5.Casimir.halfShift t| ^ 2 + |OM5.Casimir.halfShift s| ^ 2) ≤
        (F * (OM5.Casimir.halfShift t - 5 / 6 * OM5.Casimir.halfShift s) +
          dw * W * OM5.Casimir.halfShift s) ^ 2 + (W * OM5.Casimir.halfShift s) ^ 2 := by
      rw [sq_abs, sq_abs]
      exact (mul_le_mul_of_nonneg_right hlam2 (by positivity)).trans hts
    linarith
  exact inv_sqrt_pow11_bound hlam_pos (halfShift_abs_pos u) (halfShift_abs_pos v)
    (halfShift_abs_pos t) (halfShift_abs_pos s) (halfShift_abs_pos z) hL_ge

/-- B2b — stricte positivité de la somme de Casimir pour des longueurs positives. -/
theorem latticeSum_pos {U V F W Z : ℝ} (hU : 0 < U) (hV : 0 < V) (hF : 0 < F)
    (hW : 0 < W) (hZ : 0 < Z) (dw : ℝ) :
    0 < OM5.Casimir.latticeSum U V F W Z dw := by
  have hsum := term_summable hU hV hF hW hZ dw
  have h0_pos : 0 < OM5.Casimir.term U V F W Z dw (0, 0, 0, 0, 0) := by
    unfold OM5.Casimir.term OM5.Casimir.lengthSq OM5.Casimir.halfShift
    have hLpos : 0 < (U * ((0 : ℤ) + 1 / 2)) ^ 2 + (V * ((0 : ℤ) + 1 / 2)) ^ 2 +
        (F * (((0 : ℤ) + 1 / 2) - 5 / 6 * ((0 : ℤ) + 1 / 2)) + dw * W * ((0 : ℤ) + 1 / 2)) ^ 2 +
        (W * ((0 : ℤ) + 1 / 2)) ^ 2 + (Z * ((0 : ℤ) + 1 / 2)) ^ 2 := by
      have h1 : 0 < (U * ((0 : ℤ) + 1 / 2)) ^ 2 := by push_cast; positivity
      have h2 : 0 ≤ (V * ((0 : ℤ) + 1 / 2)) ^ 2 := sq_nonneg _
      have h3 : 0 ≤ (F * (((0 : ℤ) + 1 / 2) - 5 / 6 * ((0 : ℤ) + 1 / 2)) +
          dw * W * ((0 : ℤ) + 1 / 2)) ^ 2 := sq_nonneg _
      have h4 : 0 ≤ (W * ((0 : ℤ) + 1 / 2)) ^ 2 := sq_nonneg _
      have h5 : 0 ≤ (Z * ((0 : ℤ) + 1 / 2)) ^ 2 := sq_nonneg _
      linarith
    exact inv_pos.mpr (pow_pos (Real.sqrt_pos.mpr hLpos) 11)
  unfold OM5.Casimir.latticeSum
  exact lt_of_lt_of_le h0_pos (hsum.le_tsum (0, 0, 0, 0, 0) (fun j _ => OM5.Casimir.term_nonneg U V F W Z dw j))

end SocrateAI.FrontierDS.Bridge
