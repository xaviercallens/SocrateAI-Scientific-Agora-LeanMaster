import RogersRamanujan

/-!
# Pont vers `AxiomMath/RogersRamanujan` (commit `dd2ad2f`)

Ce fichier ne recopie aucun code de la bibliothèque : il l'importe comme dépendance Lake
et n'utilise que ses déclarations publiques.

1. Vérification que `jacobi_triple_product` et `hasSum_qPochhammerInf_self_powerSeries`
   se résolvent (citées, non réénoncées).
2. `p24_infinite_product` : les six premiers coefficients de `((X; X)_∞)⁻¹ ^ 24` dans `ℤ⟦X⟧`
   sont `1, 24, 324, 3200, 25650, 176256`.

Topologie : `(X; X)_∞` exige une topologie sur `ℤ⟦X⟧`. On utilise exactement celle de la
bibliothèque (`open scoped PowerSeries.DiscreteTopology`, topologie produit avec `ℤ` discret),
la même que dans `hasSum_qPochhammerInf_self_powerSeries`.
-/

open PowerSeries
open scoped QTheory PowerSeries.DiscreteTopology

namespace QSeriesBridgeV436

/-! ## 1. Les énoncés de la bibliothèque se résolvent -/

#check @jacobi_triple_product
#check @hasSum_qPochhammerInf_self_powerSeries

/-- Garde : le `(X; X)_∞` de ce fichier est bien le terme de la bibliothèque
(même instance topologique), puisque le théorème pentagonal de la bibliothèque s'y applique
tel quel. -/
example := (hasSum_qPochhammerInf_self_powerSeries : HasSum _ ((X : ℤ⟦X⟧); X)_∞)

/-! ## 2. Congruences modulo `X ^ 6` -/

/-- Troncature de degré 5 de `(X; X)_∞` (Euler : `1 - q - q² + q⁵ + q⁷ + …`). -/
noncomputable abbrev F0 : ℤ⟦X⟧ := 1 - X - X ^ 2 + X ^ 5

/-- Le candidat de degré 5 pour `((X; X)_∞)⁻²⁴`. -/
noncomputable abbrev Q24 : ℤ⟦X⟧ :=
  1 + 24 * X + 324 * X ^ 2 + 3200 * X ^ 3 + 25650 * X ^ 4 + 176256 * X ^ 5

theorem trans6 {a b c : ℤ⟦X⟧} (h1 : (X : ℤ⟦X⟧) ^ 6 ∣ a - b) (h2 : (X : ℤ⟦X⟧) ^ 6 ∣ b - c) :
    (X : ℤ⟦X⟧) ^ 6 ∣ a - c := by
  have := dvd_add h1 h2
  rwa [sub_add_sub_cancel] at this

theorem mul_congr6 {a a' b b' : ℤ⟦X⟧} (ha : (X : ℤ⟦X⟧) ^ 6 ∣ a - a')
    (hb : (X : ℤ⟦X⟧) ^ 6 ∣ b - b') : (X : ℤ⟦X⟧) ^ 6 ∣ a * b - a' * b' := by
  have : a * b - a' * b' = (a - a') * b + a' * (b - b') := by ring
  rw [this]
  exact dvd_add (dvd_mul_of_dvd_left ha _) (dvd_mul_of_dvd_right hb _)

/-- Les produits partiels `(X; X)_n`, `n ≥ 6`, coïncident avec `(X; X)_6` modulo `X ^ 6`. -/
theorem X_pow_six_dvd_qPochhammer_sub (n : ℕ) (hn : 6 ≤ n) :
    (X : ℤ⟦X⟧) ^ 6 ∣ ((X : ℤ⟦X⟧); X)_n - ((X : ℤ⟦X⟧); X)_6 := by
  induction n, hn using Nat.le_induction with
  | base => simp
  | succ n hn ih =>
    rw [qPochhammer_succ']
    have hx : (X : ℤ⟦X⟧) * X ^ n = X ^ 6 * X ^ (n + 1 - 6) := by
      rw [← pow_succ', ← pow_add]
      congr 1
      omega
    have : ((X : ℤ⟦X⟧); X)_n * (1 - X * X ^ n) - ((X : ℤ⟦X⟧); X)_6 =
        (((X : ℤ⟦X⟧); X)_n - ((X : ℤ⟦X⟧); X)_6) -
          X ^ 6 * (((X : ℤ⟦X⟧); X)_n * X ^ (n + 1 - 6)) := by
      rw [hx]; ring
    rw [this]
    exact dvd_sub ih (dvd_mul_right _ _)

/-- `(X; X)_∞ ≡ (X; X)_6 (mod X ^ 6)`, via la convergence des produits partiels
(`tendsto_qPochhammer_qPochhammerInf` de la bibliothèque). -/
theorem X_pow_six_dvd_qPochhammerInf_sub :
    (X : ℤ⟦X⟧) ^ 6 ∣ ((X : ℤ⟦X⟧); X)_∞ - ((X : ℤ⟦X⟧); X)_6 := by
  have ht := tendsto_qPochhammer_qPochhammerInf (a := (X : ℤ⟦X⟧)) (q := X)
    PowerSeries.DiscreteTopology.isTopologicallyNilpotent_X
  rw [PowerSeries.DiscreteTopology.tendsto_iff_coeff_eventually_const] at ht
  rw [PowerSeries.X_pow_dvd_iff]
  intro m hm
  obtain ⟨N, hN⟩ := Filter.eventually_atTop.mp (ht m)
  have hdiv := PowerSeries.X_pow_dvd_iff.mp
    (X_pow_six_dvd_qPochhammer_sub (max N 6) (le_max_right _ _)) m hm
  rw [map_sub, ← hN (max N 6) (le_max_left _ _), ← map_sub]
  exact hdiv

/-- `(X; X)_6 ≡ 1 - X - X² + X⁵ (mod X ^ 6)`, avec cofacteur explicite. -/
theorem X_pow_six_dvd_qPochhammer_six_sub :
    (X : ℤ⟦X⟧) ^ 6 ∣ ((X : ℤ⟦X⟧); X)_6 - F0 := by
  refine ⟨X ^ 15 - X ^ 14 - X ^ 13 + X ^ 10 + 2 * X ^ 8 - X ^ 6 - X ^ 5 - X ^ 4 - X ^ 3
    + 2 * X, ?_⟩
  simp only [qPochhammer, Finset.prod_range_succ, Finset.prod_range_zero, F0]
  ring

/-- Calcul fini : si `e ≡ 1 - X - X² + X⁵ (mod X ^ 6)` alors `e ^ 24 * Q24 ≡ 1 (mod X ^ 6)`.
Chaîne de carrés `e² → e⁴ → e⁸ → e¹⁶`, puis `e²⁴ = e¹⁶ e⁸`; cofacteurs calculés hors Lean
et vérifiés ici par `ring`. -/
theorem pow24_mul_Q24 (e : ℤ⟦X⟧) (he : (X : ℤ⟦X⟧) ^ 6 ∣ e - F0) :
    (X : ℤ⟦X⟧) ^ 6 ∣ e ^ 24 * Q24 - 1 := by
  have h2 : (X : ℤ⟦X⟧) ^ 6 ∣ e ^ 2 - (1 - 2 * X - X ^ 2 + 2 * X ^ 3 + X ^ 4 + 2 * X ^ 5) := by
    refine trans6 (b := F0 * F0) (by rw [sq]; exact mul_congr6 he he) ⟨X ^ 4 - 2 * X - 2, ?_⟩
    simp only [F0]; ring
  have h4 : (X : ℤ⟦X⟧) ^ 6 ∣ e ^ 4 -
      (1 - 4 * X + 2 * X ^ 2 + 8 * X ^ 3 - 5 * X ^ 4 - 4 * X ^ 5) := by
    refine trans6 (by rw [show e ^ 4 = e ^ 2 * e ^ 2 by ring]; exact mul_congr6 h2 h2)
      ⟨4 * X ^ 4 + 4 * X ^ 3 + 9 * X ^ 2 - 6, by ring⟩
  have h8 : (X : ℤ⟦X⟧) ^ 6 ∣ e ^ 8 - (1 - 8 * X + 20 * X ^ 2 - 70 * X ^ 4 + 64 * X ^ 5) := by
    refine trans6 (by rw [show e ^ 8 = e ^ 4 * e ^ 4 by ring]; exact mul_congr6 h4 h4)
      ⟨16 * X ^ 4 + 40 * X ^ 3 - 39 * X ^ 2 - 96 * X + 76, by ring⟩
  have h16 : (X : ℤ⟦X⟧) ^ 6 ∣ e ^ 16 -
      (1 - 16 * X + 104 * X ^ 2 - 320 * X ^ 3 + 260 * X ^ 4 + 1248 * X ^ 5) := by
    refine trans6 (by rw [show e ^ 16 = e ^ 8 * e ^ 8 by ring]; exact mul_congr6 h8 h8)
      ⟨4096 * X ^ 4 - 8960 * X ^ 3 + 4900 * X ^ 2 + 2560 * X - 3824, by ring⟩
  have h24 : (X : ℤ⟦X⟧) ^ 6 ∣ e ^ 24 -
      (1 - 24 * X + 252 * X ^ 2 - 1472 * X ^ 3 + 4830 * X ^ 4 - 6048 * X ^ 5) := by
    refine trans6 (by rw [show e ^ 24 = e ^ 16 * e ^ 8 by ring]; exact mul_congr6 h16 h8)
      ⟨79872 * X ^ 4 - 70720 * X ^ 3 - 38680 * X ^ 2 + 54016 * X - 13088, by ring⟩
  refine trans6 (mul_congr6 h24 (b := Q24) (b' := Q24) (by simp))
    ⟨-1065996288 * X ^ 4 + 696185280 * X ^ 3 - 154912932 * X ^ 2 + 20156160 * X - 1056976, ?_⟩
  simp only [Q24]; ring

/-- Partie purement algébrique : pour toute unité `E ≡ 1 - X - X² + X⁵ (mod X ^ 6)`,
les six premiers coefficients de `bInv E ^ 24` sont ceux annoncés. -/
theorem coeff_bInv_pow24_of_congr (E : ℤ⟦X⟧) (hu : IsUnit E)
    (hE : (X : ℤ⟦X⟧) ^ 6 ∣ E - F0) :
    ∀ n, n ≤ 5 → PowerSeries.coeff n (bInv E ^ 24) =
      [1, 24, 324, 3200, 25650, 176256].getD n 0 := by
  intro n hn
  obtain ⟨R, hR⟩ := pow24_mul_Q24 E hE
  have hB : bInv E ^ 24 * E ^ 24 = 1 := by
    rw [← mul_pow, hu.bInv_mul_cancel, one_pow]
  have key : bInv E ^ 24 = Q24 - X ^ 6 * (R * bInv E ^ 24) := by
    linear_combination (-bInv E ^ 24) * hR + Q24 * hB
  rw [key, map_sub, PowerSeries.coeff_X_pow_mul']
  simp only [show ¬ 6 ≤ n by omega, ite_false, sub_zero]
  interval_cases n <;> simp [Q24, PowerSeries.coeff_X_pow, PowerSeries.coeff_X, PowerSeries.coeff_one]

/-! ## 3. Le théorème pont -/

/-- Les six premiers coefficients de `((q; q)_∞)⁻²⁴` (la fonction génératrice
`∑ p₂₄(n) qⁿ`), où `(q; q)_∞` est le produit infini de la bibliothèque dans `ℤ⟦X⟧`. -/
theorem p24_infinite_product : ∀ n, n ≤ 5 →
    PowerSeries.coeff n ((bInv (PowerSeries.X; PowerSeries.X)_∞ : ℤ⟦X⟧) ^ 24) =
      [1, 24, 324, 3200, 25650, 176256].getD n 0 :=
  coeff_bInv_pow24_of_congr _ isUnit_qPochhammerInf
    (trans6 X_pow_six_dvd_qPochhammerInf_sub X_pow_six_dvd_qPochhammer_six_sub)

end QSeriesBridgeV436

/-! ## 4. Audit des axiomes -/

#print axioms QSeriesBridgeV436.trans6
#print axioms QSeriesBridgeV436.mul_congr6
#print axioms QSeriesBridgeV436.X_pow_six_dvd_qPochhammer_sub
#print axioms QSeriesBridgeV436.X_pow_six_dvd_qPochhammerInf_sub
#print axioms QSeriesBridgeV436.X_pow_six_dvd_qPochhammer_six_sub
#print axioms QSeriesBridgeV436.pow24_mul_Q24
#print axioms QSeriesBridgeV436.coeff_bInv_pow24_of_congr
#print axioms QSeriesBridgeV436.p24_infinite_product
#print axioms jacobi_triple_product
#print axioms hasSum_qPochhammerInf_self_powerSeries
