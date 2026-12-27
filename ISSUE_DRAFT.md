# Draft Issue for `gbdl/ds-frontier` (UNSENT — for Xavier Callens to review)

**Target repository:** `https://github.com/gbdl/ds-frontier` (pinned commit `17e778f1a80e3e3f0ec495c77283360f00e2feb4`)
**Suggested title:** Independent Lean 4.35 / `nanoda` replay, `Summable` lemma for `OM5.Casimir.latticeSum`, and minor `SHA256SUMS` note (`.gitignore`)

---

Hello,

We ran an independent reproduction and formal verification check on `gbdl/ds-frontier` at commit `17e778f1a80e3e3f0ec495c77283360f00e2feb4` (Lean `v4.35.0`, Mathlib `56a005855ea17e0b0958f73ec801ae140b0a1679`). Below is a factual summary of what we replayed, one formalization offer regarding `OM5.Casimir.latticeSum`, and one minor manifest discrepancy.

### 1. Independent replay and interval certification

- **`appendix-f` build & axiom audit:** `python3 -I check_root_traces.py` passed (`All 36 normalized entries agree: Tr248/30 = Tr27/3`). `lake build CheckBundle WallLevelChecks OM5.Homogeneous OM5.Winding OM5.Estimates OM5.AdmissibleProfiles` succeeded cleanly. All 13 `#print axioms` reports across `CheckBundle.lean`, `WallInvariantForms.lean`, `WallTraceReduction.lean`, and `GenericWallBackground.lean` depend solely on `[propext, Classical.choice, Quot.sound]`, with zero occurrences of `sorry`, `axiom`, `native_decide`, `implemented_by`, `extern`, or `unsafe`.
- **Independent kernel replay (`nanoda`):** Using `lean4export` (`5a9a355`, Lean `v4.35.0`) and `nanoda_bin` (`v0.4.33`, strict `unpermitted_axiom_hard_error: true`, `permitted_axioms: ["propext", "Classical.choice", "Quot.sound"]`), all 13 audited declarations (48,403 transitive declarations, 6,101,841 NDJSON lines) typechecked with zero errors.
- **Interval certification of `OM5.Casimir.latticeSum`:** Using an IEEE-754 outward directed-rounding Rust kernel on $|n + \tfrac{1}{2}|_\infty \le 40.5$ (cross-checked at $K=10$ against 128-bit `python-flint` Arb balls to $2.8 \times 10^{-13}$ relative width) combined with an Arb Hurwitz-zeta shell tail bound for $k \ge 41$ ($\lambda_{\min}$ of the $5\times 5$ quadratic form bracketed in Arb):
  - At `witnessLengths` ($d_w = 0$):
    `latticeSum ∈ [1.7205307399763167e-24, 1.7205539160358106e-24]` (relative width $1.35 \times 10^{-5}$).
  - At the `split = 4.0` `"Unrounded fit for reuse"` geometry in `section5/spectrum-output.txt` ($d_w = -6.0395279449943786\times 10^{-4}$):
    `latticeSum ∈ [1.7206028288347321e-24, 1.7206259720738511e-24]`, enclosing the resummed `check_spectrum.py --convergence` value (`1.7206028289957462e-24`, offset $+1.61\times 10^{-34}$ above the certified lower bound).
- We make no claim or judgment here regarding the physical EFT assumptions in §§5.2–5.5 and Appendix C, which are explicitly documented as inputs in your `README.md` and `Lean-equations.md`.

### 2. Missing `Summable` proof for `OM5.Casimir.latticeSum` (and offer of a standalone lemma)

In `appendix-f/OM5/Winding.lean`, `OM5.Casimir.latticeSum` is defined as a `tsum` (`∑' j : Index, term U V F W Z dw j`), and `Summable` is not proved anywhere in `appendix-f`. By Lean/Mathlib convention, a non-summable `tsum` evaluates to `0`, which would silently collapse `innerCasimir` to `0` if someone tried to reason unconditionally about `OM5.Homogeneous.referenceEnergy`.

We verified via a Lean metaprogram traversing both types and opaque proof terms (`allowOpaque := true`, `withoutExporting`) that **none of the 13 audited declarations in `CheckBundle` and `WallLevelChecks` depends transitively on `OM5.Casimir.latticeSum`**, so this does not affect any of the Appendix F gauge-bundle theorems.

If useful for `OM5/Winding.lean`, we have a self-contained Lean 4.35 proof (dependent only on `[propext, Classical.choice, Quot.sound]`, replayed by `nanoda`) of:
- `term_summable`: `Summable (OM5.Casimir.term U V F W Z dw)` for all `U, V, F, W, Z > 0` and arbitrary `dw : ℝ`,
- `latticeSum_pos`: `0 < OM5.Casimir.latticeSum U V F W Z dw`, and
- `latticeSum_scale`: `latticeSum (s*U) (s*V) (s*F) (s*W) (s*Z) dw = latticeSum U V F W Z dw / s^11` for `s > 0`,

which we would be happy to share as a small PR or gist if you would like to include it.

### 3. Minor manifest discrepancy: `.gitignore` in root `SHA256SUMS`

Running `sha256sum -c SHA256SUMS` at the repository root on commit `17e778f1a80e3e3f0ec495c77283360f00e2feb4` passes 439 of 440 entries; line 1 lists:
```
0afd996d9e482ca43d035c4440fa849d58adced8990028d430146c3438e33621  .gitignore
```
but `.gitignore` is not tracked at the repository root (`sha256sum: .gitignore: No such file or directory`). Meanwhile `appendix-f/SHA256SUMS` passes 100%.

---

*Disclosure: This verification workflow, the Lean 4 bridge proofs, and the Rust/Arb interval scripts were developed with AI assistance (Antigravity / Gemini, under human supervision by Xavier Callens, SocrateAI Lab), with every mathematical claim kernel-checked by Lean 4.35 and independently replayed by `nanoda`.*
