# H61H76Glue: PR 2A of the H61 & H76 programme (owner's order of 2026-12-27)

The module glues the H61 and H76 results of `SocrateAI-Scientific-Agora-RamanujanNeuroSymbolic` into LeanMaster. That
repository is used at release `v4.2`, commit `f07b163`, as the lake dependency `dualscale`. Build with
`lake build H61H76Glue` (it is not a default target). The full note is in `docs/H61_H76_GLUE_PR2A.md`.

| file | content | who may change it |
|---|---|---|
| `Statements.lean` | the statements, as `Prop`-valued definitions locked by `tools/statement_lock.py`, including the upstream statements this module uses, restated in full | the owner (freeze pending) |
| `Proofs.lean` | one proof per statement | agents |
| `Controls.lean` | negative and positive controls | agents |
| `Audit.lean` | `#print axioms` on the statements and controls (`lake env lean H61H76Glue/Audit.lean`) | agents |

Tier **As**: every statement below is a Lean theorem checked by the kernel, with the standard axioms. No nanoda
replay was run, so none of them is Tier A in the sense of `docs/RAPPORT_CLAUDE_CODE_2026-12.md` §0.

| statement | theorem | tier |
|---|---|---|
| C1 `CondenserAntiInvariant` | `condenser_anti_invariant` | As |
| C2 `CondenserDenominatorUnit` | `condenser_denominator_unit` | As |
| C3 `CondenserCayley` | `condenser_cayley` | As |
| C4 `CondenserIff` | `condenser_iff` | As |
| C5 `DressedNormalised` | `dressed_normalised` | As |
| C6 `CondenserField` | `condenser_field` | As |
| C7 `CondenserH61Series` | `condenser_h61_series` | As (uses upstream `H61_rogersRamanujan`) |
| G1 `GaugeNormalisedTower` | `gauge_normalised_tower` | As (uses upstream `coeff_tower`) |
| G2a `MobiusInverse` | `mobius_inverse` | As |
| G2 `MobiusGauge` | `mobius_gauge` | As (uses upstream `coeff_tower`) |
| Q0 `LoeschianSqMod16` | `loeschian_sq_mod16` | As |
| Q1 `QuarticNoEightModSixteen` | `quartic_no_eight_mod_sixteen`; second route `Controls.quartic_no_eight_mod_sixteen_by_residues` | As (first route uses upstream `not_seven_of_mod_sixteen`) |
| Q2 `QuarticNot137` | `quartic_not_137` | As (uses upstream `not_eight_137`) |

Allowed axioms: `propext`, `Classical.choice` and `Quot.sound`. No `sorry`, no `axiom`, no `native_decide`.

## Ce que ce module ne prouve pas

- **Nothing physical.** "Condenser" names the dressed involution `ũ` and claims nothing about condensation.
- **No E8 statement.** The 4-design identity `Σ_{v ∈ roots(E₈)} (v·u)⁴ = 36·|u|⁴` is only mentioned in the doc, as a
  literature fact whose source is not pinned. It is not yet Tier L.
- **No "glue vectors force E8/Λ24".** That reading is Tier X: it is in the doc and is neither stated nor implied here.
- **Not the closed forms of the gauge coefficients.** The order's formula `a₅ = y₅ - ¾·y₁²·y₃` and the closed form of
  `a₃` in the `y_k` are not stated. G2 gives only the relations among the `a_k`.
- **Not the open parts of H76.** These are: every `n ≠ 137` is a sum of 8 squares of Loeschian numbers, and no
  number outside the three families `16^j m` (`m ≡ 8 (mod 16)`, `m = 121`, `m = 137`) needs 8. The naive converse of
  Q1 is false: `121 ≡ 9 (mod 16)` is not an `I₄` with `k ≤ 7`. This follows from upstream `not_seven_121` and the
  bridge `exists_sumOfLoeschSq_quarticI4`, and is not stated as a theorem here.
- **Not the upstream theorems themselves.** They are imported, and this module rechecks only that they still have
  the restated statements. The upstream definitions `Gsum` and `qpochInv` that appear in C7 are fixed by the commit
  pin alone: the lock does not see their bodies.

## Provenance

Written by Claude (Opus 5.5) as producer, 2026-12-27; the statement wording and the proofs come from the same agent.
No upstream file was copied. Some helpers follow upstream proofs, generalised from `S⟦x⟧⟦u⟧` to any commutative ring
(listed in the header of `Proofs.lean`). Producer = verifier: no second party has checked the proofs. The gates, with their real outputs, are in the pull
request description.
