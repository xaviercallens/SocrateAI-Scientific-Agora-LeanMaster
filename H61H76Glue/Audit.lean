import H61H76Glue.Controls

/-! Axiom report for every theorem of the module (owner's rule: only propext, Classical.choice, Quot.sound).
Outside the library: `lake env lean H61H76Glue/Audit.lean`. -/

-- statements C1–C7, G1, G2a, G2, Q0–Q2
#print axioms H61H76Glue.condenser_anti_invariant
#print axioms H61H76Glue.condenser_denominator_unit
#print axioms H61H76Glue.condenser_cayley
#print axioms H61H76Glue.condenser_iff
#print axioms H61H76Glue.dressed_normalised
#print axioms H61H76Glue.condenser_field
#print axioms H61H76Glue.condenser_h61_series
#print axioms H61H76Glue.gauge_normalised_tower
#print axioms H61H76Glue.mobius_inverse
#print axioms H61H76Glue.mobius_gauge
#print axioms H61H76Glue.loeschian_sq_mod16
#print axioms H61H76Glue.quartic_no_eight_mod_sixteen
#print axioms H61H76Glue.quartic_not_137
-- imported statements (proofs are the upstream theorems of RamanujanNeuroSymbolic v4.2, f07b163)
#print axioms H61H76Glue.imported_sumOfLoeschSq_def
#print axioms H61H76Glue.imported_sumOfLoeschSq_mono
#print axioms H61H76Glue.imported_not_seven_mod_sixteen
#print axioms H61H76Glue.imported_not_eight_137
#print axioms H61H76Glue.imported_h61_rogersRamanujan
#print axioms H61H76Glue.imported_coeff_two_four
#print axioms H61H76Glue.imported_coeff_tower
-- controls
#print axioms H61H76Glue.Controls.affine_law
#print axioms H61H76Glue.Controls.affine_condenser
#print axioms H61H76Glue.Controls.quadUnit_not_law
#print axioms H61H76Glue.Controls.quadUnit_not_anti_invariant
#print axioms H61H76Glue.Controls.mobius_gauge_h61_series
#print axioms H61H76Glue.Controls.eight_terms_reach_eight
#print axioms H61H76Glue.Controls.no_eight_mod_sixteen_fails_at_eight
#print axioms H61H76Glue.Controls.nine_terms_reach_137
#print axioms H61H76Glue.Controls.eight_terms_reach_2192
#print axioms H61H76Glue.Controls.residues_all_occur
#print axioms H61H76Glue.Controls.sum_residue_invariant
#print axioms H61H76Glue.Controls.quartic_no_eight_mod_sixteen_by_residues
