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

| statement | theorem | tier |
|---|---|---|
| C1 `CondenserAntiInvariant` | `condenser_anti_invariant` | A |
| C2 `CondenserDenominatorUnit` | `condenser_denominator_unit` | A |
| C3 `CondenserCayley` | `condenser_cayley` | A |
| C4 `CondenserIff` | `condenser_iff` | A |
| C5 `DressedNormalised` | `dressed_normalised` | A |
| C6 `CondenserField` | `condenser_field` | A |
| C7 `CondenserH61Series` | `condenser_h61_series` | A (uses upstream `H61_rogersRamanujan`) |
| G1 `GaugeNormalisedTower` | `gauge_normalised_tower` | A (uses upstream `coeff_tower`) |
| G2a `MobiusInverse` | `mobius_inverse` | A |
| G2 `MobiusGauge` | `mobius_gauge` | A (uses upstream `coeff_tower`) |
| Q0 `LoeschianSqMod16` | `loeschian_sq_mod16` | A |
| Q1 `QuarticNoEightModSixteen` | `quartic_no_eight_mod_sixteen`; second route `Controls.quartic_no_eight_mod_sixteen_by_residues` | A (first route uses upstream `not_seven_of_mod_sixteen`) |
| Q2 `QuarticNot137` | `quartic_not_137` | A (uses upstream `not_eight_137`) |

Allowed axioms: `propext`, `Classical.choice` and `Quot.sound`. No `sorry`, no `axiom`, no `native_decide`.

## Ce que ce module ne prouve pas

- **Nothing physical.** "Condenser" names the dressed involution `ũ` and claims nothing about condensation.
- **No E8 statement.** The 4-design identity `Σ_{v ∈ roots(E₈)} (v·u)⁴ = 36·|u|⁴` is only cited in the doc (Tier L, not
  yet pinned).
- **No "glue vectors force E8/Λ24".** That reading is Tier X: it is in the doc and is neither stated nor implied here.
- **Not the closed forms of the gauge coefficients.** The order's formula `a₅ = y₅ - ¾·y₁²·y₃` and the closed form of
  `a₃` in the `y_k` are not stated. G2 gives only the relations among the `a_k`.
- **Not the converse of Q1 or Q2.** For example, that every `n ≢ 8 (mod 16)` is some `I₄` with `k ≤ 7`; these are the
  open parts of H76.
- **Not the upstream theorems themselves.** They are imported, and this module rechecks only that they still have
  the restated statements.

## Provenance

Written by Claude (Opus 5.5) as producer, 2026-12-27; the statement wording and the proofs come from the same agent.
Producer = verifier: no second party has checked the proofs. The gates, with their real outputs, are in the pull
request description.
