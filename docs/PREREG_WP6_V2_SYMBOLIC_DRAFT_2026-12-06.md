# WP6 v2 — Extraction symbolique du coefficient de N² de Chandrasekaran (annexe C.4), en fonction de J : pré-enregistrement (brouillon)

**GELÉ le 2026-12-06 par Xavier (« ok PR18 »).** Toutes les valeurs marquées « proposition à valider par Xavier » sont adoptées telles quelles. Cela vaut pour les choix R0, R1, R2, R3 et R∞, pour la grille K = J/40 ∈ {8, 16, 32, 64}, pour les seuils (stabilisation à 10 %, K* ≤ 8, précision portée jusqu'à 120 chiffres) et pour le plafond de 16 heures CPU. L'option `python-flint` n'a pas été approuvée explicitement : l'exécution se fait avec `mpmath` et SymPy seuls. Le gel porte sur le commit tagué `prereg-wp6-v2`. Toute modification ultérieure demande un nouveau pré-enregistrement. Le nom du fichier garde « DRAFT » pour la traçabilité.

*Statut initial :* **Statut : BROUILLON, NON GELÉ, AUCUNE EXÉCUTION.** Aucun calcul de c n'a été fait. Aucun tag n'existe ; le tag proposé
(§6) n'est créé qu'après approbation de Xavier, sur le commit qui portera la version gelée. Toute valeur marquée
« proposition à valider par Xavier » est un choix de l'agent.

- Décision d'origine : Xavier a choisi « Reformuler en extraction symbolique » le 2026-12-06 (option 2 du §3 de l'audit).
- **Ce document remplace les §3 et §4 du brouillon v1** (`docs/PREREG_WP6_DRAFT_2026-12-06.md`). Ces sections n'avaient pas
  d'ÉCHEC atteignable (audit `docs/WP6_STEP0_AUDIT_2026-12-06.md`, §0). Les §1–§2 du v1 (sources, localisation de C.4) et
  l'audit restent la référence pour les citations.
- Le mémo « Chandrasekaran × SocrateAI » n'est toujours dans aucun dépôt.
- Sources : `papers/foundations/2611_34924v3.txt` (« l. » = lignes v3 ; correspondances v2 dans l'audit, §1.4), PDF v3
  sha256 `653b…466371`.
- Tiers : A noyau Lean, L littérature épinglée, C raisonnement d'agent, X calcul flottant, ici avec encadrements par
  intervalles.

## 1. Ce qui est extrait, et ce qui ne l'est pas

**Quantité extraite : c^{(C.27)}(J).** C'est le coefficient de N² dans la *seule* contraction de type (C.27) de a₂,N,L. Il
est défini par : (partie (C.27) de a₂,N,L) = −c^{(C.27)}(J) N² + O(N). Il est calculé pour un jeu de choix figés (§2) et en
fonction de J.

**Ce n'est pas, sans prémisse, le c_{b,τ,L} de (4.19c).** Les deux ne sont égaux que si « Only (C.27) contributes to the
quadratic power of the cutoff » (l. 5977). Cette phrase n'est pas testée ici, parce que la tester demande le travail du
second ordre (§3.3).

Structure utilisée, lecture Tier C de l. 5943–5944 et 5965–5967 :

- La source quadratique est (8πG_N)⁻¹ ∫_S (M¹V² − M²V¹) dA_S, avec M^α = ∫₀^D b Q^α dr et
  V^α[τ_S] = ∫ τ_S(r) ∂_r z^{α(1)}(1 − r) dr.
- Avec b dans la seule seconde polarisation, M¹ = 0. La somme à une boucle vaut donc, à des facteurs positifs près,
  ⟨(M²)²⟩ · 𝔅(τ_S, τ_S). Ici 𝔅(τ_a, τ_b) est la covariance symétrisée (ordre de Weyl, l. 1985, 5896) de V¹[τ_a] et V¹[τ_b]
  sur la gaussienne centrée.
- La contraction (C.27) remplace τ_S par τ_S + k_y Fϵ τ_S′ Σn/s (l. 5967).
- D'où **signe(c^{(C.27)}(J)) = −signe 𝔅(τ_S, Fϵ τ_S′)**, à condition que k_y > 0 et ⟨(M²)²⟩ > 0, deux conditions contrôlées
  au §3.

### 1.1 Table des prémisses

| # | étape de l'article utilisée | ligne(s) | statut dans v2 |
|---|---|---|---|
| P1 | structure de la source quadratique, M¹V² − M²V¹, et « 2(−M², M¹)/v² near S … zero near the other end » | 5941–5944 | **repris (Tier L)** ; re-dérivation optionnelle (S1.5) |
| P2 | (C.27) : ⟨d⁽²⁾⟩ = (k_y/s)Fϵ Σn + O_L(N/s), avec k_y > 0 | 5954–5964 | **re-dérivé** (S1.2, contrôle pré-enregistré) |
| P3 | identité de variation τ_S ↦ τ_S + k_y Fϵ τ_S′ Σn/s | 5965–5967 | **re-dérivé** (S1.4 : développement de τ(d_y) dans (4.17d) avec d = r sur la solution sans cisaillement, l. 5941) |
| P4 | « Only (C.27) contributes to the quadratic power of the cutoff » | 5977 | **repris (Tier L), non testé** |
| P5 | a₁,L > 0 | 2073 | **contrôle de signe** : 𝔅(τ_S, τ_S)·⟨(M²)²⟩ doit être certifié > 0 |
| P6 | coefficient de Q^α(0) ∝ ∫τ_S dr/(1 − r)² = ∫u′ = 0 | 5946–5947 | **vu avant gel** (calcul à la main, §7) : ne compte pas comme test |
| P7 | coefficient d'impulsion du mode un ∝ ω₁∫u(r)(1 − r) sin(ω₁r) dr | 5947–5948 | **vu avant gel** (§7) : ne compte pas comme test |
| P8 | ordre de Weyl de toute la source | 1985, 5896 | repris (Tier L) |
| P9 | application linéaire (Q, P) ↦ z, de (A.44) et (A.45b) | 5087–5108 | **re-dérivée et vérifiée avant gel** (contrôle d'outil, §7) |
| P10 | l'insertion linéaire s'annule, donc R_{N,L} commence à 1/s | 2068 | repris (Tier L) |
| P11 | argument de signe : « −(λ/2)∫(Fϵ/v)v²ψ² dr + O(1) … strictly negative for sufficiently large fixed J » | 5978–5985 | **c'est ce qui est testé**, par un calcul indépendant de 𝔅 |

## 2. Choix figés (tous : proposition à valider par Xavier)

« Dans la famille » veut dire : le choix satisfait les contraintes que le texte impose. Un choix hors famille peut servir à
calculer, mais un ÉCHEC obtenu seulement avec de tels choix est un « ÉCHEC sur l'instance figée ». Ce n'est pas une
contradiction de l'article (§4).

| entrée | choix proposé (jeu principal R0) | raison | dans la famille ? | le signe devrait-il en dépendre ? |
|---|---|---|---|---|
| ϵ | 1/4 (D = 3/8) | valeur modérée ; ln ϵ simple | oui (0 < ϵ < 1, l. 5078) | non selon l'article (« fixed source, state, ϵ », l. 5931) ; testé par R1 |
| δ | D/5 | plus proche de la borne D/4 (l. 5938), ce qui réduit le J nécessaire (§2.1) | oui | non (l. 5938) ; R2 utilise D/8 |
| ψ | ψ(r) = ((r − δ/4)(δ/2 − r))^k sur (δ/4, δ/2), 0 ailleurs, k = 8 | polynôme : intégrales exactes en forme close, J symbolique (§7) | **non** : C^{k−1}, pas C^∞ (l. 5978 « smooth ») | non ; l'argument n'utilise qu'un nombre fini de dérivées (Tier C). Jeu R∞ dans la famille (§2.2) |
| u | u = ψ(1 + cos λr)/λ, λ = Jπ/D | imposé par l. 5978 | comme ψ | — |
| J | entier ; grille §2.1 ; **J symbolique dans les coefficients de mode** | mesuré au §7 : les coefficients α_m(J), β_m(J) se calculent avec J symbolique | oui | l'article : signe garanti seulement pour J « sufficiently large » (l. 5985) |
| ζ | ζ(r) = ((r − D/2)(3D/4 − r))^6 sur (D/2, 3D/4) | n'entre que par ⟨(M²)²⟩ > 0 (Tier C) ; b₀ = b₁ = 0 automatiques | **non** : C⁵ | non : facteur positif (Tier C). Contrôle : b_n ≠ 0 pour un n ≥ 2 |
| b, 1ʳᵉ polarisation | 0 | le texte ne nomme que la seconde (l. 5935–5936) | oui (lecture naturelle) | — |
| second terme de τ (près de d = 1 − ϵ) | lissage polynomial de degré 17 : 0 pour d ≤ 1 − ϵ − δ/2, 1 pour d ≥ 1 − ϵ + δ/2 | n'entre ni dans la source quadratique ni dans le terme (C.27), puisque la variation de la polarisation transportée est « zero near the other end » (l. 5943) | non (C⁸) | non, sous P1 (Tier C). Contrôle : sa contribution à 𝔅 doit être exactement 0 |
| largeur du mode n = 0 | s(Δq₀)² = 1/2 | sans effet : le mode constant ne contribue pas à V¹[τ_S] (§7, Tier C) | oui (valeur libre, l. 2066) | non. Contrôle : α₀[τ_S] = β₀[τ_S] = 0 exactement |
| normalisation de la base radiale | **non choisie : fixée par cohérence avec (C.27).** Candidate : base orthonormée √(2/D) cos(ω_n r), √(1/D) pour n = 0, auto-duale | k_y (l. 5961) contient un 1/D qui pointe vers cette normalisation (calcul à la main avant gel, §7) | à établir | **oui en principe** : une renormalisation globale déplace le poids entre parties position et impulsion. D'où l'étape S1.2 |
| harmoniques angulaires | orthonormées sur S (∫ϵ₀ = 4π, l. 1084) | B_L² = (L + 1)²/(4π) (l. 5898) | oui | non : facteur (L + 1)⁴ prédit (Tier C), contrôlé |
| L | 0 (principal) ; 2 (contrôle du facteur) | le signe ne dépend pas de L si la factorisation tient | oui | non |
| fonction d'onde de coin | **coin rigide** : h ≡ 0, ξ_k ≡ 0, donc ϱ_S² = A/(4π) | le seul cas où c_y est un nombre | **non** : le texte garde une fonction d'onde de coin finie « throughout » (l. 2067) | non décidé (audit, §2.3). **Mandataire déclaré** : balayage de κ (ligne suivante) |
| A, ϱ_S, unités | ℏ = 1, A = 4π, ϱ_S = 1 ; G_N symbolique dans les facteurs positifs | G_N s'élimine de κ = c_y ℏ s = 4πA/(ϵ²ϱ_S²) (vérifié, audit §4) | oui au centre de l'état | via κ seulement |
| κ = c_y ℏ s | κ₀ = 16π²/ϵ² (coin rigide) ; **balayage κ ∈ [κ₀/4, 4κ₀]** comme mandataire du coin et de la normalisation | 𝔅 = 𝔅_Q + κ² 𝔅_P (Tier C), donc le balayage ne coûte rien de plus | mandataire, **étiqueté comme tel** | à mesurer |

### 2.1 Grille en J (corrige une sous-estimation)

- Le support de u, (δ/4, δ/2), a une longueur δ/4. La longueur d'onde de cos λr est 2D/J. Le support contient donc
  K = Jδ/(8D) oscillations. Avec δ = D/5, K = J/40 ; avec δ = D/8, K = J/64.
- « Large but fixed J » (l. 5978) s'entend relativement à l'échelle de ψ. On grille donc en K :
  **K ∈ {1/4, 1/2, 1, 2, 4, 8, 16, 32, 64}**, soit J = 40K ∈ {10, 20, 40, 80, 160, 320, 640, 1280, 2560} pour R0.
- Grille haute G_haut : K ∈ {8, 16, 32, 64}.
- J reste symbolique dans les coefficients de mode, mais pas dans la somme sur les modes m. Aucune forme close n'est attendue
  pour cette somme (fréquences m, m ± J ; Tier C). D'où la grille.

### 2.2 Jeux de robustesse

| jeu | différences avec R0 | rôle |
|---|---|---|
| R1 | ϵ = 1/8 | indépendance en ϵ |
| R2 | δ = D/8 (J = 64K) ; ψ asymétrique (r − δ/4)^8 (δ/2 − r)^12 | indépendance en δ et en forme de ψ |
| R3 | κ ∈ [κ₀/4, 4κ₀] (mandataire du coin et de la normalisation) | gratuit une fois 𝔅_Q et 𝔅_P connus |
| R4 | L = 2 | contrôle du facteur (L + 1)⁴ = 81 |
| R∞ | ψ(r) = exp(−1/(1 − t²)), t = 2(r − 3δ/8)/(δ/4), C^∞ ; ζ idem ; K ∈ {8, 16, 32} seulement | **seul jeu dans la famille** pour ψ et ζ ; quadrature mpmath **non certifiée** (Tier X à erreur estimée) |

## 3. Procédure d'extraction

### 3.1 Étapes du niveau S1 (pré-enregistré)

Outil : SymPy 1.14.0 en arithmétique exacte pour toutes les formules ; `mpmath.iv` (intervalles, 60 chiffres, montée à 120)
pour les sommes sur m et les fonctions non élémentaires. CPU seulement, un cœur, `nice -n 19`.

- **S1.1 — Application linéaire.** Pour une donnée (Q, P) sur l'hypoténuse, la solution de (A.44) linéarisée est donnée par
  d'Alembert : f = wZ résout f_TT = f_xx avec T = w = 1 − r − l et x = r − l. Sur l'axe l = 0, avec v = 1 − r :
  z⁽¹⁾(v) = (ϵ/(2v))[Q(0) + Q(1 − v)] + (1/v) ∫_{1−v}^{a} [Q(ρ) − (ϵ c_y/2) P(ρ)] dρ, avec a = 1 − ϵ.
  Formule vérifiée avant gel (§7 : résidus 0). Elle sera ré-exécutée comme contrôle d'outil.
- **S1.2 — ⟨d⁽²⁾⟩ et normalisation.** Variance exacte, mode par mode, de ∂_x z^{α(1)} sur l'axe ; coefficient de n ;
  intégration contre ¼ min(r, x)(1 − x). Exigence : égalité exacte avec (k_y/s)Fϵ(r)Σn de (C.27), dans la base orthonormée
  candidate.
  - Si elle échoue, on essaie la base cos non normalisée. Celle qui reproduit k_y est retenue (la normalisation devient
    « fixée par cohérence avec (C.27) »).
  - Si aucune ne reproduit k_y, verdict secondaire DÉSACCORD STRUCTUREL (§4). Le calcul continue avec le coefficient dérivé,
    s'il est positif.
- **S1.3 — Fonctionnelle V¹.**
  - Pour τ_S = (1 − r)²u′, la forme réduite (Tier C, dérivée avant gel, non vérifiée) est
    V¹ = ∫{u′[(ϵ/2)Q + (ϵ/2)(1 − r)Q′ − (1 − r)G] + uG} dr, avec G = Q − (ϵc_y/2)P.
  - Exigence : égalité exacte avec ∫τ_S ∂_r[z⁽¹⁾(1 − r)] dr calculé depuis S1.1.
  - Coefficients de mode α_m(J) (position) et β_m(J) (impulsion) en forme close, J et m symboliques, cas génériques m ≠ J,
    m > 0. Cas résonants m = J et m = 0 : formules séparées, obtenues comme limites symboliques.
- **S1.4 — Variation.**
  - g = Fϵ τ_S′ (n'est pas de la forme (1 − r)²u′). Les facteurs 1/(1 − r)ʲ et ln(1 − r) sont développés en série de Taylor
    sur (δ/4, δ/2) ⊂ [0, 3/80] (R0), avec reste explicite. L'ordre est choisi pour un reste < 10⁻⁴⁰ (ordre ≈ 30, Tier C).
  - ln ϵ reste exact.
  - Coefficients α_m[g], β_m[g] comme en S1.3.
  - Dérivation de P3 : développement de τ(d_y) au premier ordre en d⁽²⁾ dans (4.17d), avec d = r sur la solution sans
    cisaillement (l. 5941).
- **S1.5 (optionnelle, sur décision de Xavier au gel).** Re-dérivation de P1 : transport (C.24a) au premier ordre avec les
  symboles de Christoffel de (4.15c) en z = 0 (Γ¹₂₂ = −1, Γ²₁₂ = 1). Exigence : 2(−M², M¹)/v² près de S et 0 près de
  l'autre bout. Sinon P1 reste Tier L.
- **S1.6 — Sommes certifiées.**
  - 𝔅_Q = Σ_m α_m[τ_S]α_m[g]/(2sm) et 𝔅_P = Σ_m β_m[τ_S]β_m[g](sm/2)(ϵ/2)² (+ mode 0, nul par S1.3).
  - Évaluation en intervalles. Sommes partielles jusqu'à M = J + T. La queue est bornée rigoureusement par intégrations par
    parties : |α_m| ≤ C_k/|m − J|^k avec C_k explicite, majorants des dérivées de ψ calculés exactement.
  - T est choisi pour que la borne de queue soit < 10⁻³⁰ |𝔅|. Estimation : T ≈ 10³ pour k = 8 (Tier C).
  - **Annulations près de la résonance** : pour |m − J| ≤ 8, on utilise la formule limite symbolique ou 200 chiffres.
  - Si un encadrement de 𝔅 contient 0, on monte de 60 à 120 chiffres, une seule fois.
- **S1.7 — Assemblage.**
  - signe c^{(C.27)}(J) = −signe(𝔅_Q + κ²𝔅_P), une fois certifiés : k_y > 0, ⟨(M²)²⟩ > 0, et le contrôle P5,
    𝔅(τ_S, τ_S) > 0.
  - Sur κ ∈ [κ₀/4, 4κ₀], le signe d'une fonction 𝔅_Q + κ²𝔅_P se décide exactement à partir des deux encadrements.

**Contrôles (un positif, un négatif au moins) :**
- *Positif* : sommes plantées de valeur connue, Σ 1/m⁴ = π⁴/90 et Σ cos(mθ)/m² (polynôme de Bernoulli), par la même
  machinerie de queue.
- *Positif* : P5, 𝔅(τ_S, τ_S) > 0.
- *Négatif* : g ≡ 0 (contraction (C.27) supprimée). On attend c^{(C.27)} = 0 exactement, ce qui vérifie que la machinerie
  ne fabrique pas de terme en N² sans la contraction.
- *Négatif* : contribution du second terme de τ exactement 0.
- *Structure* : α₀ = β₀ = 0 ; facteur (L + 1)⁴.

Si un contrôle échoue : « non concluant (outillage) ».

### 3.2 Estimation de l'ampleur du travail (livrable clé)

**Niveau S1 (ce pré-enregistrement)** — appuyé sur les mesures du §7 là où c'est indiqué.

| étape | taille | base de l'estimation | effort agent (Tier C) | risque |
|---|---|---|---|---|
| S1.1 | 1 formule, vérifiée | **mesuré** : 3 résidus nuls | < 1 h | faible |
| S1.2 | quelques dizaines de termes par mode | dérivation à la main avant gel | 2–4 h | faible à moyen (normalisation) |
| S1.3 | α_m(J) : 148/220/364 termes, β_m(J) : 48/72/120 pour k = 2/4/8 ; 6 fréquences ; croissance ≈ linéaire en k ; 22 s à k = 8 | **mesuré** (cas génériques seulement ; m = J et m = 0 non mesurés) | 3–5 h | faible |
| S1.4 | polynômes de degré ≈ 2k + 30, soit de l'ordre de 10³ termes par coefficient | **non mesuré** (extrapolation de S1.3) | 3–6 h | moyen (série, reste) |
| S1.5 (option) | système de transport linéaire sur le triangle | **non mesuré** | 4–10 h | moyen |
| S1.6 | R0 : Σ_J (J + T) ≈ 5 000 + 9 000 ≈ 1,4·10⁴ valeurs de m ; × 4 coefficients × 10²–10³ termes | **non mesuré** (débit de `mpmath.iv` supposé ≈ 2·10⁴ op/s) | 4–8 h de dérivation des bornes | moyen (bornes de queue, résonance) |
| S1.7 + contrôles + rapport | — | — | 4–6 h | **moyen : comptabilité des signes** |

- **Effort total S1 : environ 20 à 40 heures d'agent.** Non mesuré au-delà des lignes marquées « mesuré ».
- **CPU estimé : 1 à 2 h par jeu certifié** (R0, R1, R2 ; R3 et R4 sont gratuits), plus environ 2 h pour R∞. Total environ
  6 à 10 h CPU.
- **Plafond proposé : 16 h CPU**, un cœur, `nice -n 19`, à lancer quand la machine est libre (une autre session l'utilise).
- Option à décider par Xavier : installer `python-flint` (bibliothèque Arb, intervalles en C, absente de `~/venv` le
  2026-12-06). Cela réduirait le CPU d'un ordre de grandeur environ (Tier C).

**Niveau S2 (non proposé ici) : test de P4, « Only (C.27) … ».**
- Il faut l'inverse de (A.44) au second ordre. Mesure avant gel, sur une seule paire de modes (n, m) = (2, 3), données de
  position seulement : la source de Duhamel a 34 termes, puis 88 après l'intégrale en ξ, avec des facteurs 1/T. **Un seul
  terme intégré en T fait déjà apparaître Ci et Si** (§7). Le second ordre n'est donc pas élémentaire.
- Il faudrait ensuite le transport au second ordre, la source cubique et toutes les classes de contractions de Wick de
  ‖cubique‖² et ⟨quadratique, quartique⟩ (6 champs, donc 15 appariements chacune). Pour chaque classe, il faut
  l'asymptotique par mode en 2 à 3 indices, avec des fonctions Ci et Si.
- **Estimation non mesurée, ordre de grandeur seulement : 10 fois S1 ou plus (150 à 400 h d'agent), risque élevé.** À traiter,
  si Xavier le veut, dans un paquet séparé.

## 4. Issues pré-enregistrées (proposition à valider par Xavier)

Notation : « certifié > 0 » veut dire que l'encadrement par intervalles exclut 0, queue comprise. Les verdicts portent sur
des **points de grille**, pas sur « tout J ≥ J* ».

**SUCCÈS (instance).** Toutes les conditions suivantes :
- dans R0, c^{(C.27)}(J) certifié > 0 en **chaque point de grille** K ≥ K*, avec K* ≤ 8, la valeur de K* étant rapportée ;
- c^{(C.27)} certifié > 0 en chaque K ∈ G_haut dans R1 et R2 ;
- c^{(C.27)} certifié > 0 pour tout κ ∈ [κ₀/4, 4κ₀] (R3) en chaque K ∈ G_haut ;
- R∞ de même signe aux trois points calculés ;
- tous les contrôles passés.

**ÉCHEC — sur l'instance figée.** Dans R0, c^{(C.27)}(J) certifié < 0 en chaque K ∈ G_haut, et c^{(C.27)}(J)/J stabilisé
(variations relatives successives ≤ 10 % sur G_haut). Cela contredit la pente annoncée « −(λ/2)∫(Fϵ/v)v²ψ² dr + O(1) »
(l. 5984), qui implique c/J → limite > 0, **pour cette instance hors famille**.

**ÉCHEC — dans la famille.** La condition précédente, et en plus R∞ donne c^{(C.27)} < 0 aux trois points calculés. Ce serait
une contradiction apparente avec l'argument de signe de l. 5978–5985, sous les prémisses P1, P3, P8 et P10. Pas sous P4 :
l'argument de l'article porte sur ce terme-là. Elle serait soumise à Xavier avant toute restitution (WP7).

**DÉSACCORD STRUCTUREL (verdict secondaire, peut échouer).** S1.2 ne reproduit k_y Fϵ(r) dans aucune des deux
normalisations ; ou S1.3 contredit la forme réduite d'une façon qui change P6 ou P7 ; ou S1.5, si elle est faite, contredit P1.
Il est rapporté à part. Il ne décide pas du signe tant que le coefficient dérivé reste positif.

**NON CONCLUANT**, avec motif obligatoire :
- (a) un encadrement contient 0 en un point de G_haut après montée à 120 chiffres ;
- (b) signes mélangés sur G_haut sans stabilisation ;
- (c) **dépendance aux choix** : R0 et R1, R2 ou R3 diffèrent de signe sur G_haut (c'est en soi un résultat, rapporté comme
  tel) ;
- (d) plafond CPU atteint avant G_haut ;
- (e) outillage : un contrôle échoue, en particulier P5 (somme à une boucle non certifiée > 0) ou le facteur (L + 1)⁴.

Raison des seuils (Tier C) : K* ≤ 8 demande qu'au plus huit oscillations par support suffisent. 10 % de variation relative
distingue une pente stabilisée d'un régime transitoire sur quatre doublements. Ces deux nombres sont des propositions.

## 5. Règle d'arrêt

1. Ordre : contrôles d'outil (S1.1, sommes plantées), puis S1.2, S1.3, S1.4 et S1.6 sur R0 par K croissant, puis R1, R2,
   R3, R4, puis R∞.
2. Arrêt dès que : un contrôle échoue ; ou le plafond CPU est atteint (le verdict est alors pris sur les K terminés, avec le
   motif (d) si G_haut est incomplet) ; ou toute la grille est faite.
3. Rien ne change après la première évaluation de 𝔅(τ_S, g) en un point quelconque : ni choix, ni grille, ni seuil. Tout
   changement passe par `prereg-wp6-v3`, et les résultats v2 restent rapportés.
4. Aucune évaluation de 𝔅(τ_S, g), même partielle, avant le tag.

## 6. Ce qui sera commité, tag

Au moment de l'exécution, dans un répertoire proposé `experiments/wp6_v2/` :
- les scripts de dérivation et d'évaluation, avec leurs sha256 ;
- les expressions exactes (`srepr` SymPy, avec sha256) ;
- `config.json` (tous les choix du §2) ;
- `results.json` : pour chaque jeu et chaque K, les encadrements de 𝔅_Q, 𝔅_P et 𝔅(τ_S, τ_S), le signe certifié, les bornes
  de queue, la précision et le temps CPU ;
- `ENV.txt` (versions, `nproc`, date) ;
- le verdict.

Aucune graine : rien n'est aléatoire. On note tout de même `seed = 0` pour les vecteurs de test.

**Tag proposé : `prereg-wp6-v2`** (annoté), sur le commit qui fait passer ce document à GELÉ. **Non créé.** Pas de push, pas
de PR dans le cadre de ce brouillon.

## 7. Travail fait avant gel (divulgué ; aucun ne compte comme test)

Scripts et sorties : `docs/wp6_v2_sizing/` (Python 3.10.12, SymPy 1.14.0, `nice -n 19`, `-I`).

| script | sha256 | résultat |
|---|---|---|
| `linear_map_check.py` | `c4978aa0…35fe7e` | la formule de d'Alembert résout (A.44) linéarisée (résidu 0) et reproduit Q (résidu 0) et c_yP (résidu 0 pour ω ≠ 0 ; la branche ω = 0 de SymPy se réduit aussi à 0) sur l'hypoténuse |
| `term_count.py` | `db551a46…c6cc83` | taille des coefficients α_m(J), β_m(J) (§3.2), avec δ = D/8 et ϵ = 1/4 ; aucune somme sur m, aucun 𝔅 |
| `second_order_sizing.py` | `3de7708c…b694ac` | une paire de modes au second ordre : 34 puis 88 termes ; Ci et Si apparaissent |

Sorties complètes : `docs/wp6_v2_sizing/OUTPUTS.txt`.

Calculs à la main, Tier C, non vérifiés :
- forme réduite de V¹[τ_S] (§3.1, S1.3) ;
- coefficient de Q(0) nul (P6) et coefficient d'impulsion du mode un (P7) : **vus avant gel**, ils ne comptent pas comme tests ;
- disparition du mode constant ;
- normalisation orthonormée cohérente avec k_y (S1.2).

## 8. Ce que cette expérience ne prouve pas

- **Rien sur la gravité quantique**, ni sur l'espace de Hilbert, l'état ω, l'entropie ou le coefficient logarithmique de
  l'article.
- **Rien sur c_{b,τ,L} lui-même** tant que P4 n'est pas testée. On extrait c^{(C.27)}.
- **Rien pour tout J** : seulement aux points de grille, avec des encadrements Tier X.
- **Rien sur les fonctions lisses en général** : R0 à R2 sont hors famille (C^{k−1}, coin rigide). R∞ est dans la famille
  pour ψ et ζ mais non certifié. Le coin reste traité par un mandataire (κ), étiqueté comme tel.
- **Rien sur le commentaire de Mogni** (arXiv 2611.40520), non épinglé et non lu.
- Un SUCCÈS confirmerait le signe annoncé pour une instance. Il ne valide pas la construction. Un ÉCHEC sur l'instance figée
  ne réfute pas l'article.

Tiers :

| affirmation | tier |
|---|---|
| citations et lignes | L |
| structure 𝔅, signe c = −signe 𝔅, factorisation en L, forme réduite de V¹, rôle de κ | C |
| application linéaire S1.1 | C vérifiée par SymPy (vérification symbolique exacte, sans Lean) |
| mesures de taille du §7 | mesures d'outil, pas des résultats |
| futurs encadrements de 𝔅 et signe de c^{(C.27)} | X (encadrements par intervalles) |
| identification c^{(C.27)} = c_{b,τ,L} | L (prémisse P4), non testée |

---
Generated-by: Claude (Opus 5.5, claude-opus-5-5), 2026-12-06 | Verified-by: contrôles SymPy du §7 (même agent) ; aucun
vérificateur indépendant | Reviewed-by: Xavier (en attente)
