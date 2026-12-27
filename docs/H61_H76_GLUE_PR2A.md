# PR 2A of the H61 & H76 programme: glue to RamanujanNeuroSymbolic v4.2

Owner's order of 2026-12-27. Module: `H61H76Glue/` (build with `lake build H61H76Glue`, not a default target).

**Status.** The Lean wording of every statement below was written by the producer (Claude) from the order. The owner
has not yet reviewed or frozen it. Producer = verifier: the proofs were written and compiled by the same agent, and no
second party has checked them.

Tiers, as used in this repository (`docs/RAPPORT_CLAUDE_CODE_2026-12.md` §0):
- **A** means checked by the Lean kernel and replayed by nanoda.
- **As** means checked by the kernel without that replay. The axioms are `propext`, `Classical.choice` and `Quot.sound`
  only, and the tier certifies the Lean statement, not its reading. No nanoda replay was run for this PR, so every
  theorem below is **As**.
- **L** means a literature fact pinned in `papers/foundations/`.
- **X** is normally a floating-point computation. The order also uses **Tier X** for a physics or geometry reading
  that is neither proved nor cited, and the section "Tier X" below follows the order.

## Imported (upstream theorems, used through a lake dependency)

The upstream repository is `xaviercallens/SocrateAI-Scientific-Agora-RamanujanNeuroSymbolic`, release `v4.2`, merge
commit `f07b163d29e8ccc1df0b13db6831464a139a55a2`. Its package is `dualscale`, in the directory `dualscale/lean`.
`lakefile.lean` requires it at that commit. It uses the same toolchain (`v4.34.0-rc2`) and the same Mathlib revision
(`85e3a25`). `lake update dualscale` added exactly one entry to `lake-manifest.json` and changed no other revision.

Each upstream theorem used here is restated in `H61H76Glue/Statements.lean` with its full text, so the statement
lock covers it. Its proof in `Proofs.lean` is the upstream theorem itself.

| restatement | upstream theorem |
|---|---|
| `ImportedSumOfLoeschSqDef` | `H76.IsSumOfLoeschSq` / `H76.IsLoeschian`, unfolded (`Iff.rfl`) |
| `ImportedSumOfLoeschSqMono` | `H76.IsSumOfLoeschSq.mono` |
| `ImportedNotSevenModSixteen` | `H76.not_seven_of_mod_sixteen` |
| `ImportedNotEight137` | `H76.not_eight_137` |
| `ImportedH61RogersRamanujan` | `H61Full.H61_rogersRamanujan` |
| `ImportedCoeffTwoFour` | `H61Coefficients.coeff_two_four` |
| `ImportedCoeffTower` | `H61Coefficients.coeff_tower` |

Namespaces are under `DualScale.Elenchus.Autoresearch`. The upstream repository was not edited.

Upstream definitions are a separate matter:
- `IsSumOfLoeschSq` and `IsLoeschian` are pinned by `ImportedSumOfLoeschSqDef`.
- `Gsum` and `qpochInv`, used in C7, are fixed by the commit pin alone, because the lock does not see their bodies.

No upstream file was copied. Some helpers follow upstream proofs, generalised from `S⟦x⟧⟦u⟧` to `R⟦X⟧` for any
commutative ring:

| helper | upstream proof |
|---|---|
| `substHom` | `H61Full.substEndo` |
| `eq_zero_of_X_mul_eq_zero` | `H61Coefficients.eq_zero_of_X_mul_eq_zero` |
| `subst_inv_eq_of_law`, `hMap_subst_hMap` | `H61Coefficients.law_involution` |
| `law_of_involution` | `H61Coefficients.involution_law` |
| `Controls.affine_law` | `H61Coefficients.affine_branch` |

## Proved here (Tier As)

**H61, the dressed involution ("condenser").** Here `h(u) = -u/D(u)`, `ũ = c·u·(1 + 1/D)` and
`Λ = (1 + ũ)/(1 - ũ)`. The statements hold in every commutative ring `R`, for every scalar `c`. The owner's
`ũ = (u/2)(1 + 1/D)` is the case `c = 1/2`.

| statement | content |
|---|---|
| C1 `CondenserAntiInvariant` | law ⇒ `ũ(h(u)) = -ũ(u)` |
| C2 `CondenserDenominatorUnit` | `1 - ũ` has constant term `1`; `invOfUnit (1 - ũ) 1` is its inverse |
| C3 `CondenserCayley` | law ⇒ `Λ(h(u)) · Λ(u) = 1` |
| C4 `CondenserIff` | for a unit `c`: `ũ(h(u)) = -ũ(u)` ⇔ law |
| C5 `DressedNormalised` | `2c = 1`, `D(0) = 1` ⇒ `ũ = u + O(u²)` |
| C6 `CondenserField` | the order's wording: field with `2 ≠ 0`, `c = 1/2`, `D(0) = 1` |
| C7 `CondenserH61Series` | for every `S`, the zero of the H61 series in `S⟦x⟧⟦u⟧` satisfies C1 and C3, for every `c` |
| G1 `GaugeNormalisedTower` | law, `2` not a zero divisor in `S⟦x⟧`, `a₁ = 0` ⇒ `a₂ = a₄ = 0`, `a₆ = a₃²`, `a₈ = 3a₃a₅` |
| G2a `MobiusInverse` | `φ(z) = z/(1 + cz)` and `ψ(u) = u/(1 - cu)` are inverse under substitution |
| G2 `MobiusGauge` | `2` a unit of `S⟦x⟧`, `c = y₁/2` ⇒ `ψ ∘ h ∘ φ = -z/A(z)` with `A = (1 + cz)·D(φ(z)) + cz`; `A` satisfies the law, and `a₁ = a₂ = a₄ = 0`, `a₆ = a₃²`, `a₈ = 3a₃a₅` |

G2 is the Möbius-gauge result of the order. Its last four relations come from upstream `coeff_tower` applied to `A`.
An independent sympy check (`h61_generic.py`) had already confirmed them. The order's formula
`a₅ = y₅ - ¾·y₁²·y₃` is not stated in Lean.

**H76, the quartic obstruction on `A₂^k`.** Here `I₄ = Σ_{i<k} (a_i² + a_i b_i + b_i²)²`.

| statement | content | proof |
|---|---|---|
| Q0 `LoeschianSqMod16` | `(a² + ab + b²)² mod 16 ∈ {0, 1, 9}` | own, `decide` over `ZMod 16` |
| Q1 `QuarticNoEightModSixteen` | `k ≤ 7` ⇒ `I₄ ≠ n` for every `n ≡ 8 (mod 16)` | through upstream `not_seven_of_mod_sixteen`; proved a second time in `Controls` from Q0 alone |
| Q2 `QuarticNot137` | `k = 8` ⇒ `I₄ ≠ 137` | through upstream `not_eight_137` |

The converse of Q1 is false. For example, `121 ≡ 9 (mod 16)` is not an `I₄` with `k ≤ 7`: this follows from upstream
`not_seven_121` but is not stated here. The open parts of H76 are the ones named in upstream `H76.lean`:
- every `n ≠ 137` is a sum of 8 squares of Loeschian numbers;
- no number outside the three families needs 8.

**Controls** (`Controls.lean`).
- The affine branch satisfies the law in every ring, and C1 and C3 hold on it.
- `1 + u²` violates the law, and its dressed variable with `c = 1/2` is not odd under `h`, so the law cannot be dropped.
- The H61 series over `ℚ` meets every hypothesis of G2.
- With `k = 8`, `I₄ = 8` is reached, and with `k = 9`, `I₄ = 137` is reached. So the bounds in Q1 and Q2 are sharp.
- `I₄ = 2192 = 16 · 137` is reached with `k = 8`.
- All three residues of Q0 occur.

## A literature fact, not formalised (source not pinned, so not yet Tier L)

**The E8 4-design identity.** For every `u ∈ ℝ⁸`, `Σ_{v ∈ roots(E₈)} (v·u)⁴ = 36·|u|⁴`. Here the roots have norm 2,
and the constant is `3·N·r⁴ / (n(n+2)) = 3·240·4 / 80 = 36`. This is the classical statement that the 240 roots of
`E₈` form a spherical 7-design, in particular a 4-design. The attribution to Venkov and to Delsarte–Goethals–Seidel
is from memory and was not checked against a source. It is not formalised: a
symbolic identity over 240 vectors is too heavy for this PR, as the order expected.

No source for it is pinned in `papers/foundations/` yet. Pinning one is an open item, and until then the identity
is not Tier L and must not be cited from this repository as such. The producer checked the constant 36 in exact rational arithmetic
on three random integer vectors. That check is outside the repository and is not a proof.

## Tier X (a reading, neither proved nor cited)

**"Glue vectors force E8/Λ24".** This is the narrative that the quartic obstruction (Q1, Q2) together with the
4-design identity forces the glue of an `A₂^k` configuration towards `E₈` or the Leech lattice `Λ₂₄`. It is a
physics/geometry reading of the arithmetic above. Nothing in `H61H76Glue` states it, and the Tier A theorems do not
imply it. Likewise, "condenser" is a name for the dressed involution and asserts nothing physical.

## Skipped

- The optional script `astrobench/e0_aubry_andre_dressed_duality.py` was not written. The repository holds no
  Aubry–André data, and the model is mentioned only in `docs/RAPPORT_CLAUDE_CODE_2026-12.md`.
- The repository has no loop-preflight or "astrolabium" gate. The gates run were build, `sorry_grep`, `axiom_audit`,
  `statement_lock --check`, `check_axiom_exclusions` and `phrasing_lint`.

## Open items

1. The owner reviews and freezes the statements of `H61H76Glue/Statements.lean`. They are locked in
   `docs/statement_lock.json` (additions only), but the lock is not a freeze.
2. A second party checks the proofs (G5), and a nanoda replay is run if the owner wants Tier A.
3. Pin a source for the E8 design identity in `papers/foundations/`.
4. Optionally, state `a₅ = y₅ - ¾·y₁²·y₃` and the closed form of `a₃` in Lean.
5. Every LeanMaster workspace now clones the RamanujanNeuroSymbolic repository (about 110 MB) when it resolves its
   dependencies. The owner may prefer a smaller pinned package.
