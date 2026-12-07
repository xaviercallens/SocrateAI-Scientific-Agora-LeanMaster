# D1: independent check (2026-12-06)

A separate agent checked D1, and was not allowed to read `experiments/`, `PREREG_WP6*` or `WP6_*`. It read the v3 text and recomputed from scratch. I (the coordinator) re-ran the script and got exit 0 and the same output (`OUTPUT.txt`).

**Verdict: "M¹ = 0" is wrong** (high confidence).
- **Tier L (v3 text):**
  - The text defines M^α = ∫₀^D b Q^α dr, with b a scalar profile chosen "in the second polarization" (l. 5935–5936, l. 5942–5943).
  - It writes the quadratic source with both terms, (M¹V² − M²V¹) (l. 5944).
  - The text never says M¹ = 0.
  - The v2 prereg step confused the polarization of the background b with the index of Q.
- **Tier C (`m1check.py`, exact SymPy):**
  - Christoffel symbols of diag(1, e^{2z¹}): Γ¹₂₂ = −e^{2z¹}, Γ²₁₂ = 1, curvature K = −1.
  - With H⁰ = (0, b), the first-order term is (−b dZ², b dZ¹), which matches (−M², M¹). The control H⁰ = (b, 0) gives (0, b dZ²).
  - In a truncated Fock model with equal widths, ⟨(M¹)²⟩ > 0.
- **Consequence (Tier C, for v3):** with equal widths for n > 0 (l. 2064–2066), ⟨AA⟩ = 2(⟨MM⟩⟨VV⟩ − |⟨MV⟩|²).
  - The N² coefficient is proportional to the variation along δτ = F_ϵτ_S′:
    2[⟨MM⟩(⟨VδV⟩ + ⟨δV V⟩) − ⟨MV⟩⟨δV M⟩ − ⟨MδV⟩⟨VM⟩].
  - The v2 quantity ⟨(M²)²⟩·𝔅(τ_S, g) misses a factor 2 and the cross terms. The cross terms include a commutator part when V has momentum coefficients (l. 5948).
- **Open:**
  - Whether ⟨MV⟩ vanishes (only b₀ = b₁ = 0 is given).
  - Whether the cross term is subleading in λ = Jπ/D.
  - Equal widths at n = 0.
  - The factor 2/v², and the claim "zero near the other end", were not checked.

Generated-by: Claude (Opus 5.5) subagent, independent of the WP6 run | Verified-by: coordinator re-ran the script (same output) | Reviewed-by: Xavier (pending)
