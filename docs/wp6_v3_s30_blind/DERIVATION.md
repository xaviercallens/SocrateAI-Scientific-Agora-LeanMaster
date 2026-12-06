# S3.0 blind derivation of the N² coefficient c in (4.19c) and its sign map

**Tier C.** A model wrote this derivation and nobody has checked it. Quotes from the source are Tier L, pinned to
`~/LeanMaster-wt-wp6run/papers/foundations/2611_34924v3.txt` (Chandrasekaran, arXiv 2611.34924 v3) by line
number. No other file was read. Scripts are in this directory. The SymPy and NumPy checks are computer algebra and
floating-point checks, not proofs.

Notation: `⟨·⟩` is the expectation in the centred Gaussian |Ω_A⟩. `Re⟨XY⟩ = ½⟨{X,Y}⟩` and `Im⟨XY⟩ = (1/2i)⟨[X,Y]⟩`.

---

## 0. Textual inputs (Tier L)

| # | Line(s) | Content |
|---|---|---|
| L1 | 1062–1068, 1072 | ∂_uϱ = p e^{−Ξ_y}, Ξ_y(v) = (1/8)∫_ε^v s (∂_s q̄)·(∂_s q̄) ds; "the focusing observable Ξ_y(v) is nonnegative" |
| L2 | 1995–1999 | g_{αβ}δz^αδ′z^β = ½ q̄q̄ δq̄ δ′q̄, (g_{αβ}) = diag(1, exp(2z¹)) (4.15b,c) |
| L3 | 2002–2008 | Ξ̂_y(v) = ¼∫_ε^v s[(∂_s ẑ¹)†∂_s ẑ¹ + (∂_s ẑ²)† e^{2ẑ¹} ∂_s ẑ²] ds, "nonnegative" (4.16) |
| L4 | 2026–2029 | d_y(v) = (p_{ϵ,y}/ϱ_S)[u(1,y) − u(v,y)] = ∫_v^1 e^{Ξ_y(v′)} dv′ (4.17c) |
| L5 | 2031–2032 | "multiplying f^{AB} by a smooth real valued τ(d_y)…" |
| L6 | 2036 | Π_{b,τ} = −(16πG_N)^{-1}∫dA_S∫_ε^1 v² τ(d_y(v)) g_{αβ}(z)∂_v z^α H_b^β dv (4.17d) |
| W1 | 2042–2043 | "the same centered Gaussian wavefunction \|Ω_A⟩" |
| W2 | 2044–2046 | modes cos(πnr/D) on 0 ≤ r ≤ D = (1−ε)/2, harmonics Y_ℓm, ℓ ≤ L; "For each n and polarization we use the same Gaussian width for all ℓ, m" |
| W3 | 2065–2066 | s = A/(4G_Nℏ); "(Δq_n)² = 1/(2sn) for the Fourier modes n > 0 of either polarization" |
| W4 | 2066–2067 | n = 0: "hold s(Δq_0)² fixed … same corner wavefunction throughout" |
| W5 | 5897–5898 | at fixed angle the position/momentum commutator is iℏB_L², B_L² = (L+1)²/(4π) |
| L7 | 2063–2075 | R_{N,L} = squared norm (c = b, τ′ = τ) divided by its continuum value Σ_j\|b_j\|²(Δp_j)²; R = a₁/s + a₂/s² + …; a₂ = −c N² + o_L(N²), c > 0 (4.19a–c) |
| L8 | 2067–2068 | "the linear insertion vanishes and the one loop pair sum is finite at fixed L" |
| L9 | 5896 | "We Weyl order the entire source, including its affine support" |
| L10 | 5935–5940 | b = ∂_r(∂_r²+ω₁²)ζ in the **second** polarization, ζ supported in (D/2, 3D/4), ω_n = πn/D, b₀ = b₁ = 0; transported polarization vanishes near both ends on the shear-free solution; τ_S(d) = (1−d)²u′(d), u supported in (δ/4, δ/2), 0 < δ < D/4; a second term ramps 0→1 near d = 1−ε |
| L11 | 5941–5946 | "On the shear free solution d = 1 − v = r." First variation of the transported polarization = 2(−M², M¹)/v² near S, M^α = ∫_0^D bQ^α dr, zero near the other end; "the quadratic source is (8πG_N)^{-1}∫_S(M¹V² − M²V¹)dA_S, where V^α = ∫τ_S(r)∂_r z^α_(1)(1−r)dr"; Q^α(0) coefficient ∝ ∫τ_S/(1−r)² = ∫u′ = 0 |
| L12 | 5953–5961 | d_y^(2)(r) = ¼∫_0^{1−ε} min(r,x)(1−x) Σ_α\|∂_x z^α_(1)(1−x)\|² dx; ⟨d_y^(2)(r)⟩ = (k_y/s)F_ε(r)Σ_{n=1}^N n + O_L(N/s); F_ε(r) = ∫_0^{1−ε} min(r,x)/(1−x) dx; k_y = ε²B_L²[ω₁² + (c_yℏs)²]/(16D) (C.27) |
| L13 | 5879 | c_y = 16πG_N/(ε²ϱ_S²) |
| L14 | 5964 | "the leading derivative is ε[Q′ + c_yP]/[2(1−x)] by (A.45b), and the two polarizations contribute equally" |
| L15 | 5965–5967 | "In the quartic source this contraction multiplies τ_S′ inside V^α. Pairing with the quadratic source therefore yields the variation of the one loop sum under τ_S ↦ τ_S + k_yF_ετ_S′Σ_{n=1}^N n/s." |
| L16 | 5968–5977 | other quartic and cubic contractions are O_L(N) or O_L(N(1+log N)² + (1+log N)³); "Only (C.27) contributes to the quadratic power of the cutoff." |
| L17 | 5978–5985 | sign step: u = ψ(1+cos λr)/λ, λ = Jπ/D; h_S = τ_S/v; leading contributions are "positive multiples of ⟨h_S,\|∂_r\|h_S⟩"; variation replaces the second h_S by F_εh_S′ − F_εh_S/v; the derivative term is bounded in J; "remaining term equals −(λ/2)∫(F_ε/v)v²ψ²dr + O(1), which is strictly negative … The interference thus has the sign in (4.19c)." |
| L18 | 5105–5109, 5128 | P_α = (ε²ϱ_S²/16πG_N) g_{αβ}(∂_r+∂_l)Z^β on l = a−r (A.45b); ∇_l(w∂_rZ) = ∂_lZ (A.46) |

---

## 1. The orientation of δτ and the sign of g := F_ε τ_S′ (item 3)

**1a. What d_y is.** By L4, d_y(v) = ∫_v^1 e^{Ξ_y(v′)}dv′. Ξ_y is quadratic in the fields (L1, L3), so d_y has no
linear term:

  d_y(v) = (1 − v) + d^(2) + O(fields³), d^(2)(v) = ∫_v^1 Ξ_y^(2)(v′) dv′.

Here Ξ^(2) = ¼∫_ε^{v′} s Σ_α|∂_s z^α_(1)|² ds, from L3 at z = 0 where g = δ (L2). With r = 1 − v and x = 1 − s,
the double integral collapses to the min(r,x) kernel of L12.
- `s1_sympy_checks.py` checks this identity exactly for three test integrands: PASS `kernel_min(·)`.
- So d_y = r + d_y^(2) + …, which reproduces "d = 1 − v = r" (L11) at zeroth order. The text writes the cubic
  order (from e^{2z¹}, L2/L3) nowhere. It produces odd-field terms that vanish against the centred Gaussian
  after pairing, or that multiply the vanishing linear insertion (L8). This last point is my reading.

**1b. Orientation.** The source is multiplied by τ(d_y(v)) at fixed v (L5, L6), and τ = τ_S near S (L10).
Therefore

  τ_S(d_y) = τ_S(r) + τ_S′(r) d^(2)(r) + …,

with a **plus** sign.
- Classically d^(2) ≥ 0 pointwise, because the integrand is a sum of squares (L3: "nonnegative") and
  min(r,x)(1−x) ≥ 0.
- In Weyl ordering (L9), contracting the two fields of d^(2) gives the symmetric expectation, which is (C.27):
  +(k_y/s)F_ε(r)Σn. It is nonzero only because of Weyl ordering; under normal ordering the self-contraction
  would vanish and there would be no N² term.
- Hence δτ_S = +η g with η = k_y Σ_{n=1}^N n / s > 0 and g = F_ε τ_S′, which is L15 exactly.

**1c. Positivity of the prefactors.**
- **F_ε.** F_ε(r) = −r − (1−r)ln(1−r) − r ln ε (closed form, PASS `F_closed_form`). F_ε(0) = 0 and
  F_ε′(r) = ln((1−r)/ε) ≥ 0 on [0, 1−ε], so F_ε > 0 on (0, 1−ε]. That includes supp τ_S ⊂ (δ/4, δ/2). This also
  follows directly from the positive integrand.
- **k_y.** k_y > 0 because ε², B_L², ω₁² + (c_yℏs)² and 1/D are all positive.
  - c_yℏs = 4πA/(ε²ϱ_S²) does not depend on G_N (PASS `cy_hbar_s_G_free`).
- **η.** Σ_{n=1}^N n = N(N+1)/2 > 0 and s > 0.

**1d. Sign of g.** g = F_ε τ_S′ has **no definite sign**.
- τ_S = (1−r)²u′ is a compactly supported bump that changes sign, since ∫τ_S/(1−r)² = ∫u′ = 0 (L11).
- τ_S′ integrates to zero.

So the "orientation" of the variation is not a sign of g. It is fixed by:
- the + in d_y = r + d^(2) at fixed v, which comes from Ξ ≥ 0 and e^Ξ ≥ 1;
- the positivity of F_ε, k_y and Σn/s.

**1e. Consistency check of the width premises against (C.27).**
- Inputs:
  - the leading derivative ε(Q′+c_yP)/(2(1−x)) (L14);
  - (Δq_n)² = 1/(2sn) (W3);
  - the per-angle factor B_L² (W5);
  - normalized cosines √(2/D)cos(ω_n r), with sin² and cos² averaged to ½ against the slowly varying kernel;
  - two equal polarizations (L14).
- Premise P (not stated in the text): Δp_n = ℏ/(2Δq_n) and ⟨{q_n,p_n}⟩ = 0.
- Under these inputs the coefficient of min(r,x)/(1−x) per mode is exactly k_y n/s with the text's k_y
  (PASS `k_y_match`).
- This is consistency evidence for premise P, not a derivation of it.
- What (C.27) actually fixes is the cosine-squared (momentum) coefficient, i.e. (Δp_n)² = ℏ²/(4(Δq_n)²).
  - A q–p cross term ∝ ω_n c_y⟨{q_n,p_n}⟩ would **not** be detected. It multiplies
    sin(ω_n x)cos(ω_n x) = ½ sin(2ω_n x), which against the kernel gives (n/s)·O(1/n) per mode, O(N/s) in total.
    That is absorbed in O_L(N/s).
  - However, |Ω_A⟩ is a pure Gaussian wavefunction (l. 1948 "pure state", l. 2042 "wavefunction"). Saturating the
    Robertson–Schrödinger bound with Δq_n·Δp_n = ℏ/2 then forces ⟨{q_n,p_n}⟩ = 0. Premise P is still a premise.

---

## 2. The N² coefficient c (item 1)

### 2a. Which terms carry N²

- R = ‖Q(Π_{b,τ})Ω‖²/𝒩, with 𝒩 = Σ_j|b_j|²(Δp_j)² the continuum value (L7). 𝒩 does not depend on N and is
  positive.
- Expand Π_{b,τ} = Π^(1) + Π^(2) + Π^(3) + Π^(4) + … by degree in the fluctuations, using Δq ∝ s^{−1/2} and
  c_yP ∝ s^{−1/2}. The pieces are:
  - Π^(1) = 0 (L8).
  - Π^(2) is the quadratic source of L11.
  - Π^(4) contains τ_S′ d^(2) × (quadratic source integrand).
- Then a₁ = s‖Π^(2)Ω‖²/𝒩, and a₂ ⊃ (s²/𝒩)[2Re⟨Π^(2)Ω, Π^(4)Ω⟩ + ‖Π^(3)Ω‖² + …].
- By L16, only the self-contraction of d^(2) inside Π^(4) gives N². By L15 that contraction is
  Π^(2)[τ_S → η g].

Define the real symmetric bilinear form

  B(τ, τ′) := (s/𝒩) Re⟨Π^(2)[τ]Ω, Π^(2)[τ′]Ω⟩, a₁ = B(τ_S, τ_S).

Then R ⊃ (1/s)B(τ_S + ηg, τ_S + ηg) with η = k_yN(N+1)/(2s). Collecting 1/s² gives

  a₂ = k_y N(N+1) B(τ_S, g) + o(N²) ⇒ **c = −k_y B(τ_S, g) = −(k_y/2) (d/dt) a₁[τ_S + t g]|_{t=0}**.

(PASS `a2_leading = k*B(tau,g)` and `c = -(k/2) d a1`.) The factor ½ from Σn ≈ N²/2 cancels the 2 from 2Re.

**Factor-2 convention.** The text's "variation of the one loop sum" (L15, L17) replaces *one* h_S, which
corresponds to B(τ_S, g). The full derivative of a₁ is 2B(τ_S, g).

### 2b. Wick structure of the one-loop form, kept general in polarization

**Linear structure.** At linear order around z = 0:
- the Christoffel symbols of diag(1, e^{2z¹}) multiply a product of two fields, so linearized (A.44) is diagonal
  in α;
- V^α therefore depends only on (Q^α, P^α);
- M^α = ∫bQ^α depends only on Q^α.

**Independence of polarizations.** Fields of different polarization commute. Premise G below makes them
independent in |Ω_A⟩. Each M, V is linear and centred (W1).

**The four Wick terms.** Write V′ = V[τ′] and use primes for fields at angle y′. Then

  Re⟨(M¹V²−M²V¹)(y)·(M¹V′²−M²V′¹)(y′)⟩
  = Re{ ⟨M¹M¹′⟩⟨V²V′²′⟩ + ⟨M²M²′⟩⟨V¹V′¹′⟩ − ⟨M¹V′¹′⟩⟨V²M²′⟩ − ⟨V¹M¹′⟩⟨M²V′²′⟩ }.

**Angular factorization.** Premise W2 (same width for all ℓ, m) gives each two-point function as
(radial) × K_L(y,y′), with K_L = Σ_{ℓ≤L,m}Y_ℓm(y)Y_ℓm(y′) real and K_L(y,y) = B_L² (W5). Define the radial parts:
- m_α := ⟨M^αM^α⟩;
- v_α(τ,τ′) := Re⟨V^α[τ]V^α[τ′]⟩;
- x_α(τ) := ⟨M^αV^α[τ]⟩ ∈ ℂ, with ⟨V^αM^α⟩ = conj(x_α).

Then

  **B(τ,τ′) = 𝒲 · [ m₁ v₂(τ,τ′) + m₂ v₁(τ,τ′) − Re( x₁(τ′) x̄₂(τ) ) − Re( x̄₁(τ) x₂(τ′) ) ]**,

  𝒲 := (s/𝒩)(8πG_N)^{−2} ∫∫ dA_S(y) dA_S(y′) K_L(y,y′)² > 0.

- `s2_fock_wick.py` checks this in a truncated Fock space: 2 modes per polarization, unequal widths, unequal
  random coefficients, momentum components in V and in V′. Both the norm and the bilinear form match to 1e−15.
- **Im⟨MV⟩ is generically nonzero.** The run gives values from −0.32 to +1.01, from the [Q,P] = iℏ part. It enters
  through Re(x₁x̄₂) = R₁R₂ + I₁I₂, so the commutator part contributes. It is **not** assumed to vanish.

**The relative minus between M¹V² and M²V¹** fixes the sign of the cross term. With + instead of −, the
cross term flips: the script shows |Π|² = 32.98 = 2(mv + |x|²), against 0.23 = 2(mv − |x|²).
- The minus is taken from L11.
- It is supported by `transport_antisymmetric` (PASS). Parallel transport with the Christoffel symbols of
  diag(1, e^{2z¹}) of H = (0, b) (b in polarization 2, L10) gives δH = (bQ², −bQ¹), antisymmetric like
  2(−M², M¹)/v². The overall sign is opposite, which is irrelevant.
- Caveat: this is a pointwise check of the connection term, not the full triangle transport (C.24a).

**Prefactors that enter c only squared, and so drop out of the sign:**
- the overall sign of 2(−M², M¹)/v² (and the − in (4.17d) and (C.24c));
- the factor 2, the 1/v², and (8πG_N)^{−1};
- the overall orientation r ↔ v of V. With V^α read as ∫τ_S ∂_r[z(1−r)]dr, the − of (4.17d) and dv = −dr
  reproduce the + in front of (8πG_N)^{−1} in L11, which is consistent.

### 2c. Specialization to equal polarizations (premise E)

**Premise E.** Take the Gaussian centred at z = 0, so g = δ (L2), with equal widths for both polarizations
(W3, "either polarization"). Then m₁ = m₂ = m, v₁ = v₂ = v and x₁ = x₂ = x.
- This holds only at leading order around the centre.
- Polarization 2 carries e^{2z¹} beyond linear order (L2, L3; also l. 5902–5913).
- The source b sits in polarization 2 (L10), but M^α = ∫bQ^α uses the same scalar profile b for both α.

Under premise E:

  B(τ,τ′) = 2𝒲 [ m Re⟨V[τ]V[τ′]⟩ − Re( x(τ′) x̄(τ) ) ], a₁ = 2𝒲 [ ⟨M²⟩⟨V²⟩ − |⟨MV⟩|² ] ≥ 0.

a₁ ≥ 0 by Cauchy–Schwarz, which is a consistency check. In the unequal case, positivity also holds:
m₁v₂ + m₂v₁ ≥ 2√(m₁m₂v₁v₂) ≥ 2|x₁||x₂|.

The **final formula**, with δV := V[g] = ∫ F_ε τ_S′(r) ∂_r z_(1)(1−r) dr, x = ⟨MV⟩ and δx = ⟨M δV⟩:

  **c = −2 k_y 𝒲 [ ⟨MM⟩ Re⟨V δV⟩ − Re⟨MV⟩ Re⟨M δV⟩ − Im⟨MV⟩ Im⟨M δV⟩ ] = −k_y 𝒲 · δ_g 𝒢**,

  𝒢 := ⟨MM⟩⟨VV⟩ − |⟨MV⟩|², δ_g := (d/dt)|_{t=0} along τ_S ↦ τ_S + t F_ε τ_S′.

Im⟨MV⟩ = (1/2i)⟨[M,V]⟩ = (ℏ/2)Σ_n b_n V_{p,n} (W5 with K_L) is the momentum part. It is kept.

In the general (unequal) case:

  c = −(k_y/2) 𝒲 · δ_g Γ, Γ := m₁⟨V²V²⟩ + m₂⟨V¹V¹⟩ − 2Re(x₁ x̄₂) = B(τ_S,τ_S)/𝒲.

δ_g acts on the V's only, since M does not depend on τ. Under premise E, Γ = 2𝒢, which recovers the formula above.

**Manifestly positive factors in c:**
- k_y = ε²B_L²[ω₁² + (c_yℏs)²]/(16D);
- 𝒲 = (s/𝒩)(8πG_N)^{−2}∫∫dA dA′K_L², where 𝒩 = Σ|b_j|²(Δp_j)², dA_S > 0 and K_L² ≥ 0;
- the factor 2 from two equal polarizations.

### 2d. Leading large-J form

This is the content of L17, and my numerical check of it.

Using the leading derivative L14, extended from d^(2) to V (an extension, Tier C):
- V^α ≈ (ε/2)∫ h_S (Q′^α + c_y P^α) dr, with h_S = τ_S/(1−r). This is why the text uses h_S = τ_S/v.
- δV ≈ (ε/2)∫ δh (Q′ + c_yP), with δh = F_ε h_S′ − F_ε h_S/v (PASS `delta_h`).
- With premises W3 and P:

  Re⟨V δV⟩_radial ≈ (ε²/8s) Σ_n n [ ω₁²(h,ŝ_n)(δh,ŝ_n) + (c_yℏs)²(h,ĉ_n)(δh,ĉ_n) ].

  The position part sits on sines and the momentum part on cosines; both are positive multiples of
  ⟨h, |∂_r| δh⟩, as L17 says.

`s3_fft_sign.py` uses ε = 0.1, δ = 0.1 and a smooth ψ ≥ 0 on (δ/4, δ/2), and computes:
- ⟨h, |∂|(F_εh′)⟩: bounded, in fact below 1e−11 for every J tested;
- the full ⟨h, |∂| δh⟩, its ratio to −(λ/2)∫F_ε v ψ² dr, and the half-range sine and cosine sums.

| J | total / pred | cos-sum / pred | sin-sum / pred |
|---|---|---|---|
| 10 | 3.50 | 3.50 | 3.53 |
| 20 | 17.25 | 17.25 | 17.27 |
| 40 | 2.43 | 2.43 | 2.43 |
| 80 | 1.33 | 1.33 | 1.33 |
| 160 | 1.075 | 1.075 | 1.075 |
| 320 | 1.018 | – | – |
| 640 | 1.004 | – | – |
| 1280 | 1.001 | – | – |

The total is negative at every J tested, and total − pred shrinks roughly as 1/λ. So at large fixed J,
⟨M²⟩ Re⟨V δV⟩ = −(positive) · λ + O(1) < 0, which matches the text.

---

## 3. Sign map (item 2), one line

**c > 0 ⇔ a₂'s N² coefficient < 0 ⇔ B(τ_S, F_ετ_S′) < 0 ⇔ δ_g 𝒢 < 0.** Here 𝒢 = ⟨MM⟩⟨VV⟩ − |⟨MV⟩|² is the
one-loop Gram defect, and δ_g is the first-order change under τ_S ↦ τ_S + t F_ε τ_S′ with t > 0. Explicitly:
⟨MM⟩Re⟨V δV⟩ − Re⟨MV⟩Re⟨M δV⟩ − Im⟨MV⟩Im⟨M δV⟩ < 0.

**Sign bookkeeping**, each item with its justification:

| Item | Effect on the sign | Justification |
|---|---|---|
| minus in (4.19c) | a₂ = −cN² | L7 |
| N(N+1)/2 > 0, and the 2 from 2Re | cancel; positive | `a2_leading` |
| k_y > 0 | positive | L12; ε², B_L², ω₁², (c_yℏs)², D > 0 |
| 1/s > 0 | positive | — |
| (8πG_N)^{−2} > 0, dA dA′ K_L² ≥ 0, 1/𝒩 > 0 | positive | — |
| prefactor 2(−M²,M¹)/v², the − in (4.17d), the orientation of r vs v in V | appear squared (they multiply both Π^(2) and the contracted Π^(4)) | — |
| relative minus M¹V² − M²V¹ | **matters**: sets −\|⟨MV⟩\|² rather than + | L11; Christoffel check |
| orientation of δτ: + (d_y = r + d^(2), d^(2) ≥ 0 classically, ⟨d^(2)⟩ = +k_yF_εΣn/s) | variation taken along +F_ετ_S′ | L1, L3, L4, L9, L12; `kernel_min` |
| F_ε > 0 | positive | `F_closed_form`, F′ ≥ 0 |
| g = F_ετ_S′ | indefinite sign; does not need one | 1d |

What the text certifies in L17 is that the ⟨MM⟩Re⟨V δV⟩ piece is −O(λ) < 0 at large fixed J. The sign map
above additionally requires the |⟨MV⟩|² variation not to overturn it (see open item O1).

---

## 4. Premises (what I assumed)

- **P0.** L15 and L16 are taken as given: only the d^(2) self-contraction contributes at N², and all other
  contractions are O_L(N(1+log N)²). These estimates were not re-derived.
- **G. Product Gaussian.** Independent across polarizations, Fourier modes n, and harmonics (ℓ, m). It is real
  and centred (W1, W2).
- **W3.** (Δq_n)² = 1/(2sn) for n > 0. n = 0 follows W4; it does not enter M because b₀ = 0 (L10).
- **P. Minimal and uncorrelated.** Δp_n = ℏ/(2Δq_n) and ⟨{q_n,p_n}⟩ = 0. Not stated in the text. Δp_n is
  supported by the `k_y_match` check; ⟨{q,p}⟩ = 0 then follows from purity plus minimal Δq·Δp
  (Robertson–Schrödinger), not from (C.27). See §1e.
- **E. Equal polarizations at the centre z = 0 (g = δ).** Used for the compact Gram form. The general unequal
  formula is also given.
- **A. Uniform angular background.** ϱ_S, and hence c_y and k_y, are taken uniform in y, so that k_y factors
  out of 𝒲. If ϱ_S(y) varies, k_y(y) and the per-angle radial coefficients sit inside the angular double
  integral. The factorization breaks, but the sign map still holds with that weighting.
- **T. The quadratic source exactly as in L11.** Including the relative minus and the absence of
  δg·∂z·H^(0) terms, which vanish because H^(0) = 0 on supp τ (L10).
- **X. Leading-derivative extension (for §2d only).** The leading-derivative relation L14 is applied to V and
  δV, not just to d^(2). Tier C.

---

## 5. What remains ambiguous or open

- **O1. ⟨MV⟩ is not shown to vanish.** b₀ = b₁ = 0 and the Q^α(0) coefficient of V is zero (L11), but
  ⟨MV⟩ = Σ_{n≥2} b_n[V_{q,n}(Δq_n)² + (iℏ/2)V_{p,n}] is generically nonzero, including its commutator part.
  - My own estimate (Tier C, not a premise): x = O(1/λ) and δx = O(1/λ), so δ|⟨MV⟩|² = O(λ^{−2}) against
    ⟨MM⟩Re⟨V δV⟩ = −O(λ).
  - Basis for the estimate: for each fixed n the axis kernel is smooth on supp τ_S, and
    ∫τ_S K = −∫u(v²K)′ with u = O(1/λ). The same holds for g = F_ετ_S′ after one more integration by parts.
    b_n decays rapidly for n ~ J.
  - Not checked numerically with the true transport kernel. The text's sign argument (L17) does not mention
    this term explicitly; it may be included in "lower order contributions are bounded as J increases".
- **O2.** The text gives only the leading-frequency relation L14. The exact linearized axis ↔ line kernel from
  (A.44)/(C.24) was not computed, so V_{q,n} and V_{p,n} at low n are not known explicitly.
- **O3. Notation of V^α.** "∂_r z^α_(1)(1−r)" is read as ∂_r[z(1−r)] = −(∂_v z)(1−r). This reading reproduces the
  + sign of L11 from (4.17d). Either reading leaves c unchanged, because the sign enters squared.
- **O4. k_y has a doubtful-looking ω₁².** k_y contains ω₁² rather than a mode-dependent factor. It is consistent
  with ω_n²(Δq_n)² = ω₁²n/(2s) (`k_y_match`), so it is not a typo under W3.
- **O5. Weyl ordering vs other orderings.** The N² term exists only because Weyl ordering (L9) makes
  ⟨d^(2)⟩ ≠ 0. With normal ordering relative to |Ω_A⟩, the self-contraction would vanish.
- **O6.** The cubic part of d_y (from e^{2z¹}) and its pairings were dismissed by parity and L8. This is my
  reading, not a computation.
- **O7. Angular weight 𝒲.** It involves dA_S, which itself fluctuates through h (A.48a). It is taken at the
  background value.
- **O8. J-convergence.** Small J (10–40) is far from asymptotic (ratio 3.5, 17, 2.4) because supp ψ has width
  δ/4 = 0.025. The text's "sufficiently large fixed J" is needed; the ratio is 1.001 at J = 1280.

## 6. Scripts and outputs

- **`s1_sympy_checks.py`** (output in `s1_out.txt`). All 12 checks pass: kernel identity ×3, F_ε closed form,
  F_ε(0) = 0, F_ε′ ≥ 0, δh, k_y match, c_yℏs free of G_N, a₂ leading coefficient, c = −(k_y/2)δa₁, and transport
  antisymmetry.
- **`s2_fock_wick.py`.** Truncated Fock space, dim 7 per mode, 4 modes. Maximum deviation 1.3e−15.
  - Equal-polarization example: |Π|² = 0.22662 = 2(mv − |x|²), with |x|² = 8.19 and Im x = 0.95.
  - This example uses random coefficients. It shows that the Gram cancellation can be large in principle. It says
    nothing about its size for the paper's b/τ_S configuration, so it is evidence neither for nor against O1.
  - The output of s2 is not saved to a file; the numbers here are quoted from the run.
  - **Budget note: this script used about 14.5 CPU-min (multithreaded BLAS on 2401×2401 complex matrices). That
    exceeds the ≤ 5 CPU-min allowance.** The other scripts ran single-threaded in under 5 s each.
- **`s3_fft_sign.py`** (output in `s3_out.txt`). The table in §2d.
