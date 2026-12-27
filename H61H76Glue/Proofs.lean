import H61H76Glue.Statements

/-!
# H61H76Glue — proofs

One proof per statement of `Statements.lean`, plus the helper lemmas they need. The upstream theorems are used only
through the restated `Imported…` statements, whose proofs are the upstream theorems themselves.

Provenance of some helpers (RamanujanNeuroSymbolic v4.2, `f07b163`): no file was copied, but these proofs follow
upstream ones, generalised from `S⟦x⟧⟦u⟧` to `R⟦X⟧` for any commutative ring `R`: `substHom` (upstream
`H61Full.substEndo`), `eq_zero_of_X_mul_eq_zero` (`H61Coefficients.eq_zero_of_X_mul_eq_zero`), `subst_inv_eq_of_law`
and `hMap_subst_hMap` (`H61Coefficients.law_involution`), `law_of_involution` (`H61Coefficients.involution_law`); and,
in `Controls.lean`, `affine_law` (`H61Coefficients.affine_branch`).
-/

open PowerSeries

namespace H61H76Glue

/-! ## Imported statements: the proofs are the upstream theorems -/

theorem imported_sumOfLoeschSq_def : ImportedSumOfLoeschSqDef :=
  fun _ _ => Iff.rfl

theorem imported_sumOfLoeschSq_mono : ImportedSumOfLoeschSqMono :=
  fun _ _ _ h hk => DualScale.Elenchus.Autoresearch.H76.IsSumOfLoeschSq.mono h hk

theorem imported_not_seven_mod_sixteen : ImportedNotSevenModSixteen :=
  fun _ hn => DualScale.Elenchus.Autoresearch.H76.not_seven_of_mod_sixteen hn

theorem imported_not_eight_137 : ImportedNotEight137 :=
  DualScale.Elenchus.Autoresearch.H76.not_eight_137

theorem imported_h61_rogersRamanujan : ImportedH61RogersRamanujan :=
  fun _ _ => DualScale.Elenchus.Autoresearch.H61Full.H61_rogersRamanujan

theorem imported_coeff_two_four : ImportedCoeffTwoFour :=
  fun _ _ D h0 law => DualScale.Elenchus.Autoresearch.H61Coefficients.coeff_two_four D h0 law

theorem imported_coeff_tower : ImportedCoeffTower :=
  fun _ _ h2 D h0 law => DualScale.Elenchus.Autoresearch.H61Coefficients.coeff_tower h2 D h0 law

/-! ## H61: the dressed involution -/

section Condenser

variable {R : Type*} [CommRing R]

/-- Substitution `f ↦ f(a)` as a ring endomorphism of `R⟦X⟧` (upstream `H61Full.substEndo`, for any `R`). -/
noncomputable def substHom {a : PowerSeries R} (ha : HasSubst a) : PowerSeries R →+* PowerSeries R where
  toFun f := f.subst a
  map_one' := by
    have h := map_one (substAlgHom (R := R) ha)
    rwa [coe_substAlgHom] at h
  map_mul' := subst_mul ha
  map_zero' := by
    have h := map_zero (substAlgHom (R := R) ha)
    rwa [coe_substAlgHom] at h
  map_add' := subst_add ha

theorem substHom_apply {a : PowerSeries R} (ha : HasSubst a) (f : PowerSeries R) :
    substHom ha f = f.subst a := rfl

theorem substHom_C {a : PowerSeries R} (ha : HasSubst a) (r : R) : substHom ha (C r) = C r := by
  rw [substHom_apply]
  exact subst_C r

theorem substHom_X {a : PowerSeries R} (ha : HasSubst a) : substHom ha X = a := by
  rw [substHom_apply]
  exact subst_X ha

theorem hasSubst_hMap (D : (PowerSeries R)ˣ) : HasSubst (hMap D) :=
  HasSubst.of_constantCoeff_zero' (by simp [hMap])

theorem constantCoeff_dressed (c : R) (D : (PowerSeries R)ˣ) : constantCoeff (dressed c D) = 0 := by
  simp [dressed]

/-- Under the law, `D⁻¹(h(u)) = D(u)`. -/
theorem subst_inv_eq_of_law (D : (PowerSeries R)ˣ) (law : Law D) :
    substHom (hasSubst_hMap D) ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) = (D : PowerSeries R) := by
  have h1 : substHom (hasSubst_hMap D) (D : PowerSeries R) *
      substHom (hasSubst_hMap D) ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) = 1 := by
    rw [← map_mul, Units.mul_inv, map_one]
  have h2 : (D : PowerSeries R) * substHom (hasSubst_hMap D) (D : PowerSeries R) = 1 := law
  linear_combination (D : PowerSeries R) * h1
    - substHom (hasSubst_hMap D) ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) * h2

/-- `ũ(h(u))`, written out. -/
theorem substHom_dressed (c : R) (D : (PowerSeries R)ˣ) :
    substHom (hasSubst_hMap D) (dressed c D) =
      C c * (-X * ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R)) *
        (1 + substHom (hasSubst_hMap D) ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R)) := by
  rw [dressed, map_mul, map_mul, map_add, map_one, substHom_C, substHom_X]
  rfl

theorem dressed_subst_of_law (c : R) (D : (PowerSeries R)ˣ) (law : Law D) :
    substHom (hasSubst_hMap D) (dressed c D) = -dressed c D := by
  rw [substHom_dressed, subst_inv_eq_of_law D law, dressed]
  linear_combination (-(C c * X)) * Units.inv_mul D

theorem constantCoeff_one_sub_dressed (c : R) (D : (PowerSeries R)ˣ) :
    constantCoeff (1 - dressed c D) = 1 := by
  rw [map_sub, map_one, constantCoeff_dressed, sub_zero]

theorem one_sub_dressed_mul_inv (c : R) (D : (PowerSeries R)ˣ) :
    (1 - dressed c D) * invOfUnit (1 - dressed c D) 1 = 1 :=
  mul_invOfUnit _ 1 (by rw [constantCoeff_one_sub_dressed, Units.val_one])

theorem cayley_subst_mul_of_law (c : R) (D : (PowerSeries R)ˣ) (law : Law D) :
    substHom (hasSubst_hMap D) (cayley c D) * cayley c D = 1 := by
  have hu := dressed_subst_of_law c D law
  have hw := one_sub_dressed_mul_inv c D
  have hσw : (1 + dressed c D) * substHom (hasSubst_hMap D) (invOfUnit (1 - dressed c D) 1) = 1 := by
    have h := congrArg (substHom (hasSubst_hMap D)) hw
    rw [map_mul, map_sub, map_one, hu, sub_neg_eq_add] at h
    exact h
  rw [cayley, map_mul, map_add, map_one, hu]
  linear_combination ((1 + dressed c D) * substHom (hasSubst_hMap D) (invOfUnit (1 - dressed c D) 1)) * hw + hσw

/-- In `R⟦X⟧`, `X` is not a zero divisor (upstream `H61Coefficients.eq_zero_of_X_mul_eq_zero`, for any `R`). -/
theorem eq_zero_of_X_mul_eq_zero (f : PowerSeries R) (h : X * f = 0) : f = 0 := by
  ext n
  have hn := congrArg (coeff (n + 1)) h
  rw [coeff_succ_X_mul, map_zero] at hn
  rw [map_zero]
  exact hn

/-- Converse: for a unit `c`, if `ũ` is odd under `h`, then `D` satisfies the law. -/
theorem law_of_dressed_subst (c : R) (hc : IsUnit c) (D : (PowerSeries R)ˣ)
    (h : substHom (hasSubst_hMap D) (dressed c D) = -dressed c D) : Law D := by
  show (D : PowerSeries R) * substHom (hasSubst_hMap D) (D : PowerSeries R) = 1
  rw [substHom_dressed, dressed] at h
  have h1 : substHom (hasSubst_hMap D) (D : PowerSeries R) *
      substHom (hasSubst_hMap D) ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) = 1 := by
    rw [← map_mul, Units.mul_inv, map_one]
  have hDE : (D : PowerSeries R) * ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) = 1 := Units.mul_inv D
  have hz : C c * (X * (1 - ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) *
      substHom (hasSubst_hMap D) ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R))) = 0 := by
    linear_combination h
  have h3 := eq_zero_of_X_mul_eq_zero _ ((hc.map (C : R →+* PowerSeries R)).mul_right_eq_zero.mp hz)
  linear_combination (substHom (hasSubst_hMap D) (D : PowerSeries R) * (D : PowerSeries R)) * h3
    + (substHom (hasSubst_hMap D) (D : PowerSeries R) *
        substHom (hasSubst_hMap D) ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R)) * hDE + h1

theorem coeff_one_dressed (c : R) (D : (PowerSeries R)ˣ) (hc : 2 * c = 1)
    (h0 : constantCoeff (D : PowerSeries R) = 1) : coeff 1 (dressed c D) = 1 := by
  have hinv : constantCoeff ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) = 1 := by
    have h := congrArg constantCoeff (Units.mul_inv D)
    rw [map_mul, h0, one_mul, map_one] at h
    exact h
  rw [dressed, mul_assoc, coeff_C_mul, coeff_succ_X_mul, coeff_zero_eq_constantCoeff_apply, map_add, map_one, hinv]
  linear_combination hc

end Condenser

theorem condenser_anti_invariant : CondenserAntiInvariant :=
  fun _ _ c D law => dressed_subst_of_law c D law

theorem condenser_denominator_unit : CondenserDenominatorUnit :=
  fun _ _ c D => ⟨constantCoeff_one_sub_dressed c D, one_sub_dressed_mul_inv c D⟩

theorem condenser_cayley : CondenserCayley :=
  fun _ _ c D law => cayley_subst_mul_of_law c D law

theorem condenser_iff : CondenserIff :=
  fun _ _ c D hc => ⟨law_of_dressed_subst c hc D, dressed_subst_of_law c D⟩

theorem dressed_normalised : DressedNormalised := by
  intro R _ c D hc h0
  refine ⟨?_, coeff_one_dressed c D hc h0⟩
  rw [coeff_zero_eq_constantCoeff_apply, constantCoeff_dressed]

theorem condenser_field : CondenserField := by
  intro K _ h2 D h0 law
  have hc : (2 : K) * 2⁻¹ = 1 := mul_inv_cancel₀ h2
  exact ⟨coeff_one_dressed _ D hc h0, dressed_subst_of_law _ D law, cayley_subst_mul_of_law _ D law⟩

theorem condenser_h61_series : CondenserH61Series := by
  intro S _
  obtain ⟨D, h0, hG, -, law⟩ := imported_h61_rogersRamanujan S
  exact ⟨D, h0, hG, law, fun c => ⟨dressed_subst_of_law c D law, cayley_subst_mul_of_law c D law⟩⟩

theorem gauge_normalised_tower : GaugeNormalisedTower := by
  intro S _ h2 D h0 law h1
  obtain ⟨t2, t4, t6, t8⟩ := imported_coeff_tower S h2 D h0 law
  rw [h1] at t4 t6 t8
  refine ⟨t2, ?_, ?_, ?_⟩
  · rw [t4]; ring
  · rw [t6]; ring
  · rw [t8]; ring

/-! ## H61: the Möbius gauge -/

section Gauge

variable {R : Type*} [CommRing R]

theorem hMap_eq (D : (PowerSeries R)ˣ) : hMap D = -X * ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) := rfl

theorem one_add_mul_inv (c : R) : (1 + C c * X) * invOfUnit (1 + C c * X) 1 = 1 :=
  mul_invOfUnit _ 1 (by simp)

theorem one_sub_mul_inv (c : R) : (1 - C c * X) * invOfUnit (1 - C c * X) 1 = 1 :=
  mul_invOfUnit _ 1 (by simp)

theorem constantCoeff_mobius (c : R) : constantCoeff (mobius c) = 0 := by simp [mobius]

theorem constantCoeff_mobiusInv (c : R) : constantCoeff (mobiusInv c) = 0 := by simp [mobiusInv]

theorem hasSubst_mobius (c : R) : HasSubst (mobius c) :=
  HasSubst.of_constantCoeff_zero' (constantCoeff_mobius c)

theorem hasSubst_mobiusInv (c : R) : HasSubst (mobiusInv c) :=
  HasSubst.of_constantCoeff_zero' (constantCoeff_mobiusInv c)

/-- `f(a) = f(0) + a · g(a)` with `g = Σ_p f_{p+1} X^p` (Mathlib's `eq_X_mul_shift_add_const`). -/
theorem substHom_eq_shift {a : PowerSeries R} (ha : HasSubst a) (f : PowerSeries R) :
    substHom ha f = C (constantCoeff f) + a * substHom ha (mk fun p => coeff (p + 1) f) := by
  conv_lhs => rw [eq_X_mul_shift_add_const f]
  rw [map_add, map_mul, substHom_C, substHom_X, add_comm]

theorem constantCoeff_substHom {a : PowerSeries R} (ha : HasSubst a) (h0 : constantCoeff a = 0)
    (f : PowerSeries R) : constantCoeff (substHom ha f) = constantCoeff f := by
  rw [substHom_eq_shift ha f, map_add, map_mul, h0, zero_mul, add_zero, constantCoeff_C]

theorem coeff_one_substHom {a : PowerSeries R} (ha : HasSubst a) (e f : PowerSeries R) (hae : a = X * e) :
    coeff 1 (substHom ha f) = coeff 1 f * coeff 0 e := by
  subst hae
  have h0 : constantCoeff (X * e) = 0 := by simp
  have hc := constantCoeff_substHom ha h0 (mk fun p => coeff (p + 1) f)
  have hmk : constantCoeff (mk fun p => coeff (p + 1) f) = coeff 1 f := by
    rw [← coeff_zero_eq_constantCoeff_apply, coeff_mk]
  rw [substHom_eq_shift ha f, map_add, mul_assoc, coeff_succ_X_mul, coeff_zero_eq_constantCoeff_apply, map_mul,
    hc, hmk, coeff_C, coeff_zero_eq_constantCoeff_apply]
  simp [mul_comm]

theorem mobiusInv_subst_mobius (c : R) : (mobiusInv c).subst (mobius c) = X := by
  have hn := congrArg (substHom (hasSubst_mobius c)) (one_sub_mul_inv c)
  rw [map_mul, map_sub, map_one, map_mul, substHom_C, substHom_X] at hn
  have hm := one_add_mul_inv c
  have hmob : mobius c = X * invOfUnit (1 + C c * X) 1 := rfl
  show substHom (hasSubst_mobius c) (mobiusInv c) = X
  rw [mobiusInv, map_mul, substHom_X]
  linear_combination X * hn + (X * substHom (hasSubst_mobius c) (invOfUnit (1 - C c * X) 1)) * hm
    + (substHom (hasSubst_mobius c) (invOfUnit (1 - C c * X) 1)
      + C c * X * substHom (hasSubst_mobius c) (invOfUnit (1 - C c * X) 1)) * hmob

theorem mobius_subst_mobiusInv (c : R) : (mobius c).subst (mobiusInv c) = X := by
  have hn := congrArg (substHom (hasSubst_mobiusInv c)) (one_add_mul_inv c)
  rw [map_mul, map_add, map_one, map_mul, substHom_C, substHom_X] at hn
  have hm := one_sub_mul_inv c
  have hmob : mobiusInv c = X * invOfUnit (1 - C c * X) 1 := rfl
  show substHom (hasSubst_mobiusInv c) (mobius c) = X
  rw [mobius, map_mul, substHom_X]
  linear_combination X * hn + (X * substHom (hasSubst_mobiusInv c) (invOfUnit (1 + C c * X) 1)) * hm
    + (substHom (hasSubst_mobiusInv c) (invOfUnit (1 + C c * X) 1)
      - C c * X * substHom (hasSubst_mobiusInv c) (invOfUnit (1 + C c * X) 1)) * hmob

/-- Under the law, `h(h(u)) = u`. -/
theorem hMap_subst_hMap (D : (PowerSeries R)ˣ) (law : Law D) : (hMap D).subst (hMap D) = X := by
  show substHom (hasSubst_hMap D) (-X * ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R)) = X
  rw [map_mul, map_neg, substHom_X, subst_inv_eq_of_law D law]
  linear_combination (-(D : PowerSeries R)) * hMap_eq D + X * Units.inv_mul D

/-- If `h(h(u)) = u`, then `D` satisfies the law (upstream `involution_law`, for any `R`). -/
theorem law_of_involution (D : (PowerSeries R)ˣ) (hinv : (hMap D).subst (hMap D) = X) : Law D := by
  show (D : PowerSeries R) * substHom (hasSubst_hMap D) (D : PowerSeries R) = 1
  have h1 : substHom (hasSubst_hMap D) (D : PowerSeries R) *
      substHom (hasSubst_hMap D) ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) = 1 := by
    rw [← map_mul, Units.mul_inv, map_one]
  have hDE : (D : PowerSeries R) * ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) = 1 := Units.mul_inv D
  have h4 : substHom (hasSubst_hMap D) (-X * ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R)) = X := hinv
  rw [map_mul, map_neg, substHom_X] at h4
  have hz : X * (((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) *
      substHom (hasSubst_hMap D) ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) - 1) = 0 := by
    linear_combination h4 + substHom (hasSubst_hMap D) ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) * hMap_eq D
  have hE := sub_eq_zero.mp (eq_zero_of_X_mul_eq_zero _ hz)
  linear_combination (-((D : PowerSeries R) * substHom (hasSubst_hMap D) (D : PowerSeries R))) * hE
    + (substHom (hasSubst_hMap D) (D : PowerSeries R) *
        substHom (hasSubst_hMap D) ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R)) * hDE + h1

theorem hasSubst_hMap_subst_mobius (c : R) (D : (PowerSeries R)ˣ) :
    HasSubst ((hMap D).subst (mobius c)) :=
  HasSubst.of_constantCoeff_zero' (by
    rw [← substHom_apply (hasSubst_mobius c), constantCoeff_substHom _ (constantCoeff_mobius c)]
    simp [hMap])

theorem hasSubst_conj (c : R) (D : (PowerSeries R)ˣ) :
    HasSubst ((mobiusInv c).subst ((hMap D).subst (mobius c))) :=
  HasSubst.of_constantCoeff_zero' (by
    rw [← substHom_apply (hasSubst_hMap_subst_mobius c D), constantCoeff_substHom _ ?_]
    · exact constantCoeff_mobiusInv c
    · rw [← substHom_apply (hasSubst_mobius c), constantCoeff_substHom _ (constantCoeff_mobius c)]
      simp [hMap])

/-- The conjugate `ψ ∘ h ∘ φ` is again an involution. -/
theorem conj_involution (c : R) (D : (PowerSeries R)ˣ) (law : Law D) :
    PowerSeries.subst ((mobiusInv c).subst ((hMap D).subst (mobius c)))
      ((mobiusInv c).subst ((hMap D).subst (mobius c)) : PowerSeries R) = X := by
  have hφ := hasSubst_mobius c
  have hψ := hasSubst_mobiusInv c
  have hh := hasSubst_hMap D
  have hg := hasSubst_hMap_subst_mobius c D
  have ht := hasSubst_conj c D
  have e1 : (mobius c).subst ((mobiusInv c).subst ((hMap D).subst (mobius c))) =
      (hMap D).subst (mobius c) := by
    rw [← subst_comp_subst_apply hψ hg, mobius_subst_mobiusInv, subst_X hg]
  have e2 : PowerSeries.subst ((mobiusInv c).subst ((hMap D).subst (mobius c)))
      ((hMap D).subst (mobius c) : PowerSeries R) = mobius c := by
    rw [subst_comp_subst_apply hφ ht, e1, ← subst_comp_subst_apply hh hφ, hMap_subst_hMap D law, subst_X hφ]
  rw [subst_comp_subst_apply hg ht, e2, mobiusInv_subst_mobius]

/-- `ψ(h(φ(z))) = -z · A⁻¹`, for any inverse `A⁻¹` of `A = gaugeSeries c D`. -/
theorem conj_eq_neg_X_mul (c : R) (D : (PowerSeries R)ˣ) (Ainv : PowerSeries R)
    (hA : gaugeSeries c D * Ainv = 1) :
    (mobiusInv c).subst ((hMap D).subst (mobius c)) = -X * Ainv := by
  have hφ := hasSubst_mobius c
  have hg := hasSubst_hMap_subst_mobius c D
  have hPQ : substHom hφ (D : PowerSeries R) * substHom hφ ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) = 1 := by
    rw [← map_mul, Units.mul_inv, map_one]
  have hgdef : (hMap D).subst (mobius c) =
      -(X * invOfUnit (1 + C c * X) 1) * substHom hφ ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R) := by
    show substHom hφ (-X * ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R)) = _
    rw [map_mul, map_neg, substHom_X]
    rfl
  have hW := congrArg (substHom hg) (one_sub_mul_inv c)
  rw [map_mul, map_sub, map_one, map_mul, substHom_C, substHom_X] at hW
  have hm := one_add_mul_inv c
  have hmPQ : ((1 + C c * X) * invOfUnit (1 + C c * X) 1) *
      (substHom hφ (D : PowerSeries R) * substHom hφ ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R)) = 1 := by
    rw [hm, hPQ, mul_one]
  have hA' : ((1 + C c * X) * substHom hφ (D : PowerSeries R) + C c * X) * Ainv = 1 := hA
  show substHom hg (mobiusInv c) = _
  rw [mobiusInv, map_mul, substHom_X]
  linear_combination (-X * Ainv) * hW
    + (substHom hg (invOfUnit (1 - C c * X) 1) - C c * X * Ainv * substHom hg (invOfUnit (1 - C c * X) 1))
      * hgdef
    + (-X * substHom hg (invOfUnit (1 - C c * X) 1) * Ainv) * hmPQ
    - (-(X * invOfUnit (1 + C c * X) 1) * substHom hφ ((D⁻¹ : (PowerSeries R)ˣ) : PowerSeries R)
        * substHom hg (invOfUnit (1 - C c * X) 1)) * hA'

end Gauge

theorem mobius_gauge : MobiusGauge := by
  intro S _ h2 D c h0 law hc
  have hφ := hasSubst_mobius c
  have hP0 : constantCoeff ((D : PowerSeries (PowerSeries S)).subst (mobius c)) = 1 := by
    rw [← substHom_apply hφ, constantCoeff_substHom _ (constantCoeff_mobius c), h0]
  have hA0 : constantCoeff (gaugeSeries c D) = 1 := by
    simp only [gaugeSeries, map_add, map_mul, map_one, constantCoeff_C, constantCoeff_X, mul_zero, add_zero,
      hP0, one_mul]
  have hAu : IsUnit (gaugeSeries c D) := isUnit_iff_constantCoeff.mpr (by rw [hA0]; exact isUnit_one)
  have hconj : (mobiusInv c).subst ((hMap D).subst (mobius c)) = hMap hAu.unit := by
    rw [conj_eq_neg_X_mul c D ((hAu.unit⁻¹ : (PowerSeries (PowerSeries S))ˣ) : PowerSeries (PowerSeries S))
      (by have h := Units.mul_inv hAu.unit
          rwa [hAu.unit_spec] at h)]
    rfl
  have hlaw : Law hAu.unit := law_of_involution _ (by rw [← hconj]; exact conj_involution c D law)
  have hc1 : coeff 1 (hAu.unit : PowerSeries (PowerSeries S)) = 0 := by
    rw [hAu.unit_spec]
    have e1 : coeff 1 ((D : PowerSeries (PowerSeries S)).subst (mobius c)) =
        coeff 1 (D : PowerSeries (PowerSeries S)) := by
      rw [← substHom_apply hφ, coeff_one_substHom hφ (invOfUnit (1 + C c * X) 1) _ rfl,
        coeff_zero_eq_constantCoeff_apply, constantCoeff_invOfUnit, inv_one, Units.val_one, mul_one]
    have e0 : coeff 0 ((D : PowerSeries (PowerSeries S)).subst (mobius c)) = 1 := by
      rw [coeff_zero_eq_constantCoeff_apply, hP0]
    have hsplit : gaugeSeries c D = (D : PowerSeries (PowerSeries S)).subst (mobius c) +
        C c * (X * (D : PowerSeries (PowerSeries S)).subst (mobius c)) + C c * X := by
      unfold gaugeSeries
      ring
    rw [hsplit, map_add, map_add, coeff_C_mul, coeff_C_mul, coeff_succ_X_mul, coeff_one_X, e1, e0]
    linear_combination hc
  have h2' : ∀ r : PowerSeries S, 2 * r = 0 → r = 0 := fun r hr => h2.mul_right_eq_zero.mp hr
  have hA0' : constantCoeff (hAu.unit : PowerSeries (PowerSeries S)) = 1 := by
    rw [hAu.unit_spec]
    exact hA0
  obtain ⟨t2, t4, t6, t8⟩ := gauge_normalised_tower S h2' hAu.unit hA0' hlaw hc1
  exact ⟨hAu.unit, hAu.unit_spec, hconj, hlaw, hc1, t2, t4, t6, t8⟩

theorem mobius_inverse : MobiusInverse :=
  fun _ _ c => ⟨mobiusInv_subst_mobius c, mobius_subst_mobiusInv c⟩

/-! ## H76: the quartic obstruction -/

/-- `a² + ab + b² ≥ 0`. -/
theorem loeschian_nonneg (a b : ℤ) : 0 ≤ a ^ 2 + a * b + b ^ 2 := by
  nlinarith [sq_nonneg (a + b), sq_nonneg a, sq_nonneg b]

/-- The `k` vectors `(a_i, b_i)` give `k` Loeschian numbers whose squares add up to `I₄`. -/
theorem exists_sumOfLoeschSq_quarticI4 {k : ℕ} (a b : Fin k → ℤ) :
    ∃ N : ℕ, (N : ℤ) = quarticI4 a b ∧ DualScale.Elenchus.Autoresearch.H76.IsSumOfLoeschSq k N := by
  set q : Fin k → ℕ := fun i => (a i ^ 2 + a i * b i + b i ^ 2).toNat with hqdef
  have hq : ∀ i, ((q i : ℕ) : ℤ) = a i ^ 2 + a i * b i + b i ^ 2 := fun i =>
    Int.toNat_of_nonneg (loeschian_nonneg (a i) (b i))
  refine ⟨((List.ofFn q).map (· ^ 2)).sum, ?_, ?_⟩
  · simp only [List.map_ofFn, List.sum_ofFn, Function.comp_apply, quarticI4, Nat.cast_sum, Nat.cast_pow, hq]
  · refine (imported_sumOfLoeschSq_def k _).mpr ⟨List.ofFn q, List.length_ofFn, ?_, rfl⟩
    intro x hx
    obtain ⟨i, rfl⟩ := List.mem_ofFn.mp hx
    exact ⟨a i, b i, hq i⟩

theorem quartic_no_eight_mod_sixteen : QuarticNoEightModSixteen := by
  intro k hk a b n hn heq
  obtain ⟨N, hN, hS⟩ := exists_sumOfLoeschSq_quarticI4 a b
  have hN16 : N % 16 = 8 := by omega
  exact imported_not_seven_mod_sixteen N hN16 (imported_sumOfLoeschSq_mono k 7 N hS hk)

theorem quartic_not_137 : QuarticNot137 := by
  intro a b heq
  obtain ⟨N, hN, hS⟩ := exists_sumOfLoeschSq_quarticI4 a b
  have h137 : N = 137 := by omega
  rw [h137] at hS
  exact imported_not_eight_137 hS

/-- The residues of the squares of Loeschian numbers modulo 16 (own proof, no upstream input). -/
theorem loeschian_sq_mod16 : LoeschianSqMod16 := by
  intro a b
  have key : ∀ x y : ZMod 16, (x ^ 2 + x * y + y ^ 2) ^ 2 = 0 ∨ (x ^ 2 + x * y + y ^ 2) ^ 2 = 1 ∨
      (x ^ 2 + x * y + y ^ 2) ^ 2 = 9 := by decide
  have e : ∀ r : ℤ, (((a ^ 2 + a * b + b ^ 2) ^ 2 : ℤ) : ZMod 16) = (r : ZMod 16) →
      (a ^ 2 + a * b + b ^ 2) ^ 2 % 16 = r % 16 := fun r h => by
    have := (ZMod.intCast_eq_intCast_iff' ((a ^ 2 + a * b + b ^ 2) ^ 2) r 16).mp h
    exact_mod_cast this
  have hc : (((a ^ 2 + a * b + b ^ 2) ^ 2 : ℤ) : ZMod 16) =
      ((a : ZMod 16) ^ 2 + (a : ZMod 16) * (b : ZMod 16) + (b : ZMod 16) ^ 2) ^ 2 := by
    push_cast
    ring
  rcases key a b with h | h | h
  · left
    have := e 0 (by rw [hc, h]; simp)
    simpa using this
  · right; left
    have := e 1 (by rw [hc, h]; simp)
    simpa using this
  · right; right
    have := e 9 (by rw [hc, h]; norm_num)
    simpa using this

end H61H76Glue
