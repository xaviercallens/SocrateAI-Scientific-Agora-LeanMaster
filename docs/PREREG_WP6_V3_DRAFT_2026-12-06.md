# WP6 v3 — Extraction symbolique du coefficient de N² de la contraction (C.27), avec les termes croisés ⟨MV⟩ (correction D1) et une règle de queue réalisable (D7) : pré-enregistrement (brouillon)

**Note de gel (2026-12-06, 15:23 UTC) : GELÉ par Xavier** (« Geler maintenant + scellé v2 K≥16 »). Le tag
`prereg-wp6-v3` est posé sur le commit de fusion de cette PR (#19). À partir de ce gel, le texte ne change plus ; tout écart
du run v3 va dans `experiments/wp6_v3/DEVIATIONS.md`.

**Scellé des résultats v2 à K ≥ 16 (décision de Xavier).** Personne (le coordinateur ou un agent) ne lit les résultats v2
à K ≥ 16 en R0, ni aucun résultat R1/R2, avant ce tag. Les fichiers du run v2 au moment du gel :
- `experiments/wp6_v2/results/R0_grid.json` (branche `wp6/run-v2-2026-12-06`, non commité à ce stade), dernière écriture
  15:06:05 UTC, sha256 `d408ebf2f981394c46ad347a8d6b9559145d03ab3de82f597da77c7eeeb1b1f0`. Le hash a été calculé sans ouvrir le fichier.
  Le contenu lu le plus récemment par quelqu'un date de 14:20 UTC (agent rédacteur, K ≤ 8, voir §7.1). Les entrées K ≥ 16
  écrites ensuite n'ont été lues par personne.
- Aucun fichier `R1_grid.json` ni `R2_grid.json` n'existait au moment du gel.
- Le journal `grid.log` a été consulté avant le gel, uniquement sous forme de lignes de progression (« J=… M=… worst
  tail/|B| = … »). Ce sont des rapports de queue en valeur absolue : ils ne donnent ni valeur ni signe de 𝔅. La dernière
  ligne vue était à J = 640, vers 14:37 UTC.

Statut antérieur, conservé pour l'historique : PRÊT POUR LE GEL (en attente de la lecture de Xavier).

~~**Statut : PRÊT POUR LE GEL (en attente de la lecture de Xavier).** Non gelé.~~ Aucune évaluation des termes nouveaux de v3
(𝔪, 𝔠_Q, 𝔠_P, 𝔇, 𝒮 corrigé) n'a été faite, par personne, sur l'instance figée (§7). Aucun tag n'existe. Le tag proposé
`prereg-wp6-v3` (§6) n'est posé que par Xavier, sur le commit qui portera la version gelée. Les choix de l'agent rédacteur
ont été adoptés par Xavier le 2026-12-06 (section suivante et §9).

- **Décision d'origine (Xavier, 2026-12-06)** : laisser finir la grille v2, puis rédiger v3 en intégrant les écarts D1 et D7
  du run v2. Xavier gèle lui-même.
- **Ce document ne modifie pas v2.** Le protocole `prereg-wp6-v2` (commit `ce25793`, fichier
  `docs/PREREG_WP6_V2_SYMBOLIC_DRAFT_2026-12-06.md`, sha256 `c12c9901…54051b`) reste celui du run v2. Le run v2 rapporte le
  signe de 𝔅(τ_S, g), sans étiquette SUCCÈS/ÉCHEC (D1). v3 est un protocole distinct qui réutilise une partie des sorties v2
  (§3.6).
- Écarts repris du run v2 (branche `wp6/run-v2-2026-12-06`, `experiments/wp6_v2/DEVIATIONS.md`) :
  - **D1**, confirmé par une vérification indépendante (`experiments/wp6_v2/d1_independent_check/`). L'étape v2 « b dans la
    seule seconde polarisation ⇒ M¹ = 0 » est fausse : M¹ = ∫bQ¹ dr est un opérateur non nul.
  - **D7** : la règle de queue v2, queue < 10⁻³⁰ |𝔅|, est hors d'atteinte dans le plafond CPU, parce que α_m[g] contient un
    terme en Q(0) indépendant de m.
- Sources : `papers/foundations/2611_34924v3.txt` (« l. » = lignes v3), PDF v3 sha256 `653b…466371`. Lignes clés :
  - largeurs : l. 2045–2067, en particulier l. 2064–2066 ;
  - (4.19c) : l. 2075 ;
  - annexe C.4 : l. 5849–5985, dont la source quadratique (l. 5941–5948), (C.27) (l. 5954–5967), P4 (l. 5977) et
    l'argument de signe (l. 5978–5985).
- Tiers : A noyau Lean, L littérature épinglée, C raisonnement d'agent, X calcul avec encadrements par intervalles.

## Décisions de Xavier (2026-12-06)

Transmises par le coordinateur le 2026-12-06. Elles sont appliquées dans tout le document.

1. **S3.0 est fait avant le gel.** C'est fait, et le résultat est **ACCORD** (§3.0, `docs/wp6_v3_s30_blind/`). La règle
   d'arrêt pour discordance de formule ne s'applique plus qu'au cas où le run lui-même trouve une incohérence (§3.0, §5).
2. **Le SUCCÈS repose sur K ≥ 16 seulement.** Tous les tests de verdict (SUCCÈS, ÉCHEC, INDÉTERMINÉ) utilisent
   **G_haut′ = {16, 32, 64}**, pour R0, R1 et R2. Les points K ≤ 8 sont calculés et rapportés sous l'étiquette « vu avant
   le protocole (v2) ». Ils ne comptent jamais pour un verdict. Le seuil K* de v2 est supprimé.
3. **CPU.**
   - v2 termine R0–R2 ; son R∞ n'est pas exécuté (D8 dans `DEVIATIONS.md` v2, commit `6a50e59` de la branche de run).
   - v3 a son propre budget de 16 h CPU.
   - v3 démarre après la fin du runner v2.
4. **Les neuf autres questions du §9** : les défauts recommandés par le rédacteur sont adoptés (marqués « adopté (défaut
   recommandé) » au §9).

## 1. Ce qui est extrait, et ce qui ne l'est pas

**Quantité extraite : c^{(C.27)}(J)**, comme en v2. C'est le coefficient de N² dans la seule contraction de type (C.27) de
a₂,N,L : (partie (C.27) de a₂,N,L) = −c^{(C.27)}(J) N² + O(N). Il est extrait pour les choix figés du §2, en fonction de J.
Ce n'est pas c_{b,τ,L} sans la prémisse P4 (l. 5977), qui n'est toujours pas testée.

### 1.1 Cible corrigée (Tier C ; re-dérivée à l'aveugle en S3.0 avant le gel : ACCORD, §3.0)

**Source quadratique** (l. 5944), avec M^α = ∫₀^D b Q^α dr et V^α[τ] = ∫ τ(r) ∂_r z^{α(1)}(1 − r) dr :
A = (8πG_N)⁻¹ ∫_S (M¹V² − M²V¹) dA_S.

**Somme à une boucle.** Les largeurs sont égales dans les deux polarisations pour n > 0 (l. 2064–2066), les polarisations
sont indépendantes, et ⟨A⟩ = 0. On a alors (Tier C, confirmé par `d1_independent_check/m1check.py` dans un modèle de Fock
tronqué) :

  𝒮[τ] := ⟨(M¹V² − M²V¹)²⟩ = 2(⟨MM⟩⟨VV⟩ − |⟨MV⟩|²),

où ⟨MV⟩ est la fonction à deux points *ordonnée*. Le facteur angulaire et (8πG_N)⁻² sont communs à tous les termes (§1.3).

**Variation (C.27).** La contraction (C.27) remplace τ_S par τ_S + (k_y Σn/s) g, avec g = F_ϵ τ_S′ (l. 5965–5967). Elle agit
dans V¹ et V², pas dans M. La variation de la somme à une boucle le long de δτ = g est donc :

  δ𝒮 = 2[⟨MM⟩(⟨V δV⟩ + ⟨δV V⟩) − ⟨MV⟩⟨δV M⟩ − ⟨M δV⟩⟨VM⟩].

**Mise en coordonnées (conventions v2 inchangées).**
- Base radiale orthonormée retenue par S1.2 (v2) : φ̂₀ = √(1/D), φ̂_n = √(2/D) cos(ω_n r) pour n ≥ 1.
- Largeurs : (Δq_n)² = 1/(2sn), (Δp_n)² = ℏ²sn/2. κ = c_y ℏ s.
- Coefficients orthonormés (chapeau) :
  - V[τ] = Σ_m [α̂_m[τ] q_m + (ϵc_y/2) β̂_m[τ] p_m], avec la convention de signe de `wp6_model.py` : le coefficient de p_m
    est (ϵc_y/2)β_m ;
  - M = Σ_n b̂_n q_n, sans aucun coefficient d'impulsion (M = ∫bQ).
- Les α_m, β_m de v2 sont en base cos non normalisée. Le facteur 2/D est appliqué à l'assemblage
  (`s1_6_driver.assemble`) : α̂α̂ = (2/D)αα, β̂β̂ = (2/D)ββ. Les b̂_n du stage 5 v2 sont déjà orthonormés.

Quantités (toutes réelles ; le facteur s est sorti comme en D2) :

| symbole | définition | sens | statut |
|---|---|---|---|
| 𝔅(a, b; κ) | 𝔅_Q + κ²𝔅_P, avec 𝔅_Q = Σ_m α̂_m[a]α̂_m[b]/(2m) et 𝔅_P = (ϵ/2)² Σ_m β̂_m[a]β̂_m[b] m/2 | s · ½⟨{V[a], V[b]}⟩ | **calculé en v2** pour (a, b) = (τ_S, g) et (τ_S, τ_S), **identique** à la quantité stockée par v2 |
| 𝔪 | Σ_{n≥2} b̂_n²/(2n) | s⟨MM⟩ | **nouveau** (b̂₀ = b̂₁ = 0 exactement, v2 stage 5) |
| 𝔠_Q[τ] | Σ_{n≥1} b̂_n α̂_n[τ]/(2n) | s · Re⟨M V[τ]⟩ | **nouveau** |
| 𝔠_P[τ] | (ϵ/4) Σ_{n≥1} b̂_n β̂_n[τ] | s · Im⟨M V[τ]⟩ = κ 𝔠_P[τ] (partie commutateur, ½⟨[M, V]⟩) | **nouveau** |

Avec ces notations (Tier C ; facteurs vérifiés par le producteur dans un modèle de Fock à coefficients aléatoires, §7.3, et
retrouvés par la dérivation aveugle S3.0, §3.0) :

  s²𝒮[τ_S]/2 = 𝔪 𝔅(τ_S, τ_S; κ) − 𝔠_Q[τ_S]² − κ² 𝔠_P[τ_S]²,

  s²δ𝒮/4 = **𝔇(κ) := 𝔪 𝔅(τ_S, g; κ) − 𝔠_Q[τ_S] 𝔠_Q[g] − κ² 𝔠_P[τ_S] 𝔠_P[g].**

Comme 𝔅, 𝔇 est affine en κ². Son signe sur [κ₀/4, 4κ₀] se décide donc aux deux bornes.

### 1.2 Critère de signe (fixé avant tout calcul)

La partie (C.27) de a₂,N,L vaut Π · (Σ_{n≤N} n) · δ𝒮, où Π > 0 est un produit de facteurs positifs indépendants de J et de κ
(Tier C) :
- k_y, dont la positivité a été vérifiée en S1.2 (v2) ;
- le facteur angulaire, commun à tous les termes (§1.3) ;
- (8πG_N)⁻² ;
- le facteur 2 de la variation transportée (§1.4) ;
- l'inverse de la normalisation Σ_j |b_j|²(Δp_j)² de R_{N,L} (l. 2061–2062) ;
- les puissances de s.

Avec Σ_{n≤N} n = N²/2 + O(N), il vient :

  **c^{(C.27)}(J) = −(2Π/s²) · 𝔇(κ), donc signe c^{(C.27)}(J) = −signe 𝔇(κ).**

- **« c^{(C.27)}(J) > 0 » (le signe de (4.19c)) ⟺ 𝔇(κ) certifié < 0.** « Certifié » est défini en R7 (§3.4).
- c^{(C.27)}/J ∝ −𝔇/J avec une constante positive indépendante de J. Le critère de stabilisation porte donc sur 𝔇/J.
- Le contrôle de positivité (ex-P5) devient : s²𝒮/2 certifié > 0 (§3.5, C2).
- Si signe 𝔇 ≠ signe(𝔪𝔅(τ_S, g)) en un point, c'est rapporté (« inversion par le terme croisé »). **Le verdict suit 𝔇.**

### 1.3 Réutilisé de v2, et nouveau

| élément | origine | statut en v3 |
|---|---|---|
| application linéaire S1.1, forme réduite de V (S1.3), α₀[τ_S] = β₀[τ_S] = 0 | v2, stages 1 et 3 (contrôles passés) | réutilisé, Tier C vérifié par SymPy |
| normalisation et k_y > 0 (S1.2) | v2, stage 2 | réutilisé |
| dérivation de P3 et coefficients α[g], β[g] avec reste de Taylor < 10⁻⁴⁰ (S1.4) | v2, stage 4 | réutilisé |
| 𝔅(τ_S, g; κ) et 𝔅(τ_S, τ_S; κ), c'est-à-dire la partie ⟨VδV⟩ + ⟨δV V⟩ = (2/s)𝔅(τ_S, g) | v2, stage 6 (encadrements stockés) | réutilisé comme **entrée**, sous les conditions du §3.6 |
| b̂_n, n ≤ 3, exacts | v2, stage 5 | réutilisé ; généralisé à tout n (nouveau code) |
| 𝔪 = s⟨MM⟩, avec M = ∫bQ | — | **nouveau** |
| 𝔠_Q[τ_S], 𝔠_Q[g] : partie symétrique de ⟨MV⟩, ⟨MδV⟩ | — | **nouveau** |
| 𝔠_P[τ_S], 𝔠_P[g] : partie commutateur, qui vient des coefficients d'impulsion de V (l. 5948) | — | **nouveau** |
| facteur angulaire : identique pour ⟨MM⟩⟨VV⟩ et |⟨MV⟩|² | Tier C : chaque fonction à deux points, commutateur compris, porte le même noyau K_L(y, y′) = Σ_{ℓm} Y_{ℓm}(y)Y_{ℓm}(y′) | contrôlé (C8) |

### 1.4 Points ouverts de D1, traités comme choix pré-déclarés

1. **⟨MV⟩ s'annule-t-il ? Calculé, pas supposé.**
   - 𝔠_Q[τ_S] et 𝔠_Q[g] apparient b, à support dans (D/2, 3D/4), avec V. Le noyau est
     G(r, r′) = Σ_{n≥1} φ̂_n(r)φ̂_n(r′)/(2n) = −(1/2D)[ln|2 sin(π(r − r′)/2D)| + ln|2 sin(π(r + r′)/2D)|]. Il est non local,
     donc aucune raison de support ne les annule (Tier C). Ils sont calculés.
   - **Prédiction structurelle (Tier C, non évaluée) : 𝔠_P[τ_S] = 0 et 𝔠_P[g] = 0 exactement.**
     - La partie impulsion de V[τ_S] est locale : densité ∝ ((1 − r)u)′ sur (δ/4, δ/2).
     - La partie impulsion de V[g] est une densité locale sur supp g, plus une constante ∫g/(1 − r)² sur (δ/2, a). La
       constante ne rencontre que le mode n = 0, et b̂₀ = ∫b φ̂₀ = 0.
     - 𝔠_P porte Σ_n b̂_n β̂_n sans poids 1/n. Par Parseval, c'est donc ∫ b × (densité) = 0, les supports étant disjoints,
       images miroir comprises.
     - Si la prédiction tient, la partie commutateur de ⟨MV⟩ et de ⟨MδV⟩ est nulle, et le terme croisé ne dépend pas de κ.
   - Les quatre sommes sont **calculées** quoi qu'il en soit, et 𝔇 est assemblé avec leurs encadrements, jamais avec un zéro
     posé à la main. 𝔠_P est une **sortie calculée, jamais supposée**.
   - La dérivation aveugle S3.0 note que Im⟨MV⟩ est **génériquement non nul** (partie [Q, P] = iℏ ; ses essais à coefficients
     aléatoires donnent des valeurs de −0,32 à +1,01). Ce n'est pas en conflit avec la prédiction ci-dessus : celle-ci porte
     sur *cette* instance (supports disjoints, ∫b = 0), pas sur des coefficients génériques.
   - Si un encadrement de 𝔠_P[τ_S] ou de 𝔠_P[g] exclut 0, cela **réfute la prédiction Tier C** du rédacteur. C'est rapporté
     comme tel, avec un diagnostic, **sans changer la logique des verdicts** : 𝔇 est assemblé avec la valeur calculée.
     Seul le contrôle exact C5(iii), sur ∫b = 0 et les supports, est un contrôle de passage.
   - **O1 (point ouvert de S3.0).** Le texte (l. 5978–5985) ne certifie que la partie ⟨MM⟩Re⟨VδV⟩ : elle est −O(λ). Le texte
     ne dit pas si la variation de |⟨MV⟩|² peut la renverser. L'estimation O(λ⁻²) de l'agent aveugle (DERIVATION.md, O1) et
     celle du rédacteur (S3.6) sont du Tier C non vérifié. **v3 calcule ce terme.**
2. **Largeurs du mode n = 0.**
   - Le texte fixe l'égalité des largeurs pour n > 0 seulement. Pour n = 0, il tient s(Δq₀)² fixe, avec la même fonction
     d'onde de coin (l. 2065–2067).
   - **Choix pré-déclaré : s(Δq₀)² = 1/2 dans chaque polarisation, comme en v2. Le secteur n = 0 est supposé factorisé du
     secteur n > 0** (lecture Tier C de l. 2065–2067).
   - **Prédiction exacte (Tier C)** : tout terme n = 0 de 𝒮 et de 𝔇 porte un facteur nul.
     - Ceux de ⟨MM⟩, ⟨MV⟩ et ⟨MδV⟩ portent b̂₀ = 0.
     - Ceux de ⟨VV⟩ et ⟨VδV⟩ portent α₀[τ_S] = 0 ou β₀[τ_S] = 0, vérifiés exactement en v2 (stage 3).
     - 𝒮 et 𝔇 ne dépendent donc pas des largeurs n = 0, même si elles diffèrent d'une polarisation à l'autre.
   - Contrôle de sensibilité (C6) : s(Δq₀)² ∈ {1/8, 1/2, 2}, avec des largeurs n = 0 différentes dans les deux polarisations.
     Les encadrements doivent être identiques bit à bit.
3. **Facteur 2/v² et « zero near the other end ».**
   - *Constante 2* : dans (C.24c), le poids v² de l'intégrale annule exactement le 1/v² de 2(−M², M¹)/v². Il reste la
     constante positive 2, qui donne (8πG_N)⁻¹ = 2/(16πG_N) (Tier C).
   - Le signe global de A est sans effet : A et δA y entrent au même ordre, et 𝔇 est bilinéaire en (A, δA) avec le même
     signe.
   - Ces deux facteurs n'affectent donc pas le signe (ils sont dans Π).
   - *Profil en v* : ce n'est **pas** un facteur global. Si la variation transportée valait f(v)(−M², M¹) avec v²f(v)/2 non
     constant sur le support de τ_S (v ∈ (1 − δ/2, 1 − δ/4)), τ_S serait remplacé par τ_S·v²f/2. Cela détruit en général la
     forme (1 − r)²u′ et P6.
   - Le profil 2/v² « near S » et le zéro « near the other end » restent donc la **prémisse P1 (Tier L)**. Le diagnostic
     D1 v2 et la vérification indépendante ont confirmé le motif d'indices (−M², M¹) au premier ordre (symboles de
     Christoffel), pas le profil radial. Une re-dérivation par transport (ex-S1.5) est une **décision de Xavier** (§9, n° 5).

### 1.5 Table des prémisses (mise à jour)

| # | étape de l'article | lignes | statut en v3 |
|---|---|---|---|
| P1 | 2(−M², M¹)/v² près de S, zéro près de l'autre bout | 5941–5944 | indices : confirmés (D1, Tier C). Profil et zéro lointain : **Tier L**, sauf si Xavier adopte S3.9 |
| P1′ | source = M¹V² − M²V¹ avec **M¹ ≠ 0**, signe relatif − | 5942–5944 | **corrigé** (D1) ; formule 𝒮 re-dérivée à l'aveugle en S3.0 : ACCORD. Le signe relatif − compte (il fixe −\|⟨MV⟩\|²) ; il est repris de l. 5944 et soutenu par le contrôle de transport ponctuel de S3.0 |
| P2 | (C.27), k_y > 0 | 5954–5964 | re-dérivé en v2 (S1.2), réutilisé |
| P3 | τ_S ↦ τ_S + k_y F_ϵ τ_S′ Σn/s | 5965–5967 | re-dérivé en v2 (S1.4, Tier C) ; **re-dérivé à l'aveugle en S3.0 : ACCORD**. L'orientation + vient de d_y = r + d⁽²⁾ avec d⁽²⁾ ≥ 0 ; F_ϵ > 0 ; g n'a pas de signe défini et n'en a pas besoin. Cela comble la lacune n° 7 de PROGRESS v2 au niveau Tier C |
| P3′ | « Pairing with the quadratic source therefore yields the variation of the one loop sum » (l'ordre de Weyl commute avec la contraction) | 5966–5967, 5896 | **Tier L, non testé** |
| P4 | « Only (C.27) contributes to the quadratic power » | 5977 | Tier L, non testé |
| P5′ | a₁,L > 0 | 2073 | contrôle : s²𝒮/2 certifié > 0 (C2) |
| P6 | coefficient de Q(0) nul pour τ_S | 5946–5947 | vérifié exactement en v2 (stage 3) |
| P8 | ordre de Weyl de toute la source | 1985, 5896 | Tier L |
| P9 | application linéaire (Q, P) ↦ z | 5087–5108 | vérifiée en v2 (stage 1) |
| P10 | insertion linéaire nulle | 2068 | Tier L |
| P11 | argument de signe l. 5978–5985 | 5978–5985 | **c'est ce qui est testé**, avec le terme croisé que l'article ne mentionne pas |
| P12 | factorisation du secteur n = 0 / coin | 2065–2067 | Tier C (lecture), §1.4.2 |
| P13 | état minimal et sans corrélation : Δp_n = ℏ/(2Δq_n) et ⟨{q_n, p_n}⟩ = 0 | 2042, 2065–2066 | **prémisse** (explicitée par S3.0). (C.27) ne fixe que la largeur en impulsion (contrôle `k_y_match`) ; ⟨{q, p}⟩ = 0 découle de la pureté et de l'incertitude minimale (Robertson–Schrödinger), pas de (C.27). Un terme croisé q–p serait O(N/s), invisible dans (C.27). Utilisé aussi par v2 (D2) |
| P14 | ordre de Weyl : c'est lui qui rend ⟨d⁽²⁾⟩ ≠ 0, donc le terme en N² non nul | 1985, 5896 | Tier L (explicité par S3.0, O5). En ordre normal, l'auto-contraction s'annulerait et il n'y aurait pas de terme en N² |
| P15 | fond angulaire uniforme : ϱ_S constant sur S, de sorte que k_y sort de l'intégrale angulaire | — | prémisse (S3.0, prémisse A) ; satisfaite par le coin rigide de R0–R2 (ϱ_S² = A/4π) |
| P16 | la partie cubique de d_y (venant de e^{2z¹}) est écartée par parité et par l. 2067–2068 | 1995–2008, 2067–2068 | **lecture, pas un calcul** (S3.0, O6) |
| P17 | 𝒲, élément d'aire dA_S compris, est pris à sa valeur de fond | (A.48a) | prémisse (S3.0, O7) ; dA_S fluctue par h |

## 2. Choix figés

**Tous les choix de v2 §2 sont repris à l'identique** : ϵ, δ, ψ, u, J, ζ, b (seconde polarisation), second terme de τ,
s(Δq₀)² = 1/2, base orthonormée, harmoniques, L, coin rigide, unités, κ₀ = 16π²/ϵ² et balayage κ ∈ [κ₀/4, 4κ₀], jeux
R0–R4 et R∞. **La grille est reprise sans changement** :
- K ∈ {1/4, 1/2, 1, 2, 4, 8, 16, 32, 64}, J = 40K en R0 ;
- G_haut de v2 = {8, 16, 32, 64} (points calculés ; l'ensemble de verdict de v3 est G_haut′, ci-dessous) ;
- R1 (ϵ = 1/8) et R2 (δ = D/8, ψ asymétrique, J = 64K) sur G_haut ;
- R3 = balayage κ en chaque point ;
- R4 : L = 2, structurel ;
- R∞ : bosse C^∞, K ∈ {8, 16, 32}, non certifié.

Raison de ne rien changer aux points calculés : D1 et D7 ne touchent ni l'instance ni la grille.

**Ensemble de verdict (décision de Xavier, 2026-12-06) : G_haut′ = {16, 32, 64}.** Il sert pour R0, R1 et R2, et pour tous
les tests de verdict du §4.
- R0 est calculé à tous les K. R1 et R2 sont calculés sur {8, 16, 32, 64}, comme le G_haut de v2.
- Les points K ≤ 8 sont rapportés avec l'étiquette **« vu avant le protocole (v2) »**. Ils ne comptent pour aucun verdict.
- Raison : les signes de 𝔅 en K ≤ 8 de R0 ont été vus avant la rédaction (§7.1). Le seuil K* ≤ 8 de v2 est supprimé. À titre
  descriptif seulement, on rapporte le plus petit K de R0 à partir duquel 𝔇 est certifié < 0.

Ajouts propres à v3 (adoptés le 2026-12-06) :

| entrée | choix | raison |
|---|---|---|
| b de la 1ʳᵉ polarisation | 0 (inchangé) ; **M¹ = ∫bQ¹ est quand même non nul** (D1) | lecture correcte de l. 5942–5944 |
| largeurs n = 0 | s(Δq₀)² = 1/2 dans chaque polarisation ; sensibilité C6 | §1.4.2 |
| précision | 60 chiffres de base, 200 pour \|m − J\| ≤ 8 et m ≤ 8 (D5), montée unique à 120 si un encadrement contient 0 | comme le run v2 |
| règle de queue | **R7** (§3.4), qui remplace S1.6 « < 10⁻³⁰ \|𝔅\| » | D7 |

## 3. Procédure

Outils : SymPy 1.14.0 (exact), `mpmath.iv` (intervalles), Python 3.10 de `~/venv`. **Pas de `python-flint`.** CPU
seulement, un cœur, `nice -n 19`. Code dans `experiments/wp6_v3/`. Il importe le code v2 sans le modifier (§3.6).

### 3.0 S3.0 — Re-dérivation indépendante (producteur ≠ vérificateur) : FAIT AVANT LE GEL, résultat ACCORD

- **Fait le 2026-12-06, avant le gel** (décision de Xavier n° 1). Fichiers copiés sans modification dans
  `docs/wp6_v3_s30_blind/`, avec un README (sha256 de chaque fichier, règle de périmètre, remarques CPU).
- **Vérificateur** : un agent distinct du rédacteur de v3 et de l'agent D1. Il n'a lu que le texte source v3. Aucun fichier
  WP6 : ni `experiments/`, ni `docs/PREREG_WP6*`, ni `docs/WP6_*`, ni `docs/wp6_v3_sizing/`, ni ce brouillon.
- **Ce qu'il a obtenu** (Tier C, avec contrôles SymPy et NumPy ; DERIVATION.md §2–§3) :
  - c = −k_y𝒲 · δ_g𝒢, où 𝒢 = ⟨MM⟩⟨VV⟩ − |⟨MV⟩|², 𝒲 > 0, et δ_g est la dérivée le long de τ_S ↦ τ_S + t F_ϵ τ_S′,
    t > 0. Il donne aussi la forme générale à polarisations inégales.
  - Forme explicite : c = −2k_y𝒲[⟨MM⟩Re⟨VδV⟩ − Re⟨MV⟩Re⟨MδV⟩ − Im⟨MV⟩Im⟨MδV⟩].
  - Correspondance de signe : c > 0 ⟺ ⟨MM⟩Re⟨VδV⟩ − Re⟨MV⟩Re⟨MδV⟩ − Im⟨MV⟩Im⟨MδV⟩ < 0 ⟺ δ_g𝒢 < 0.
  - Orientation : le + vient de d_y = r + d⁽²⁾ avec d⁽²⁾ ≥ 0 ; F_ϵ > 0 ; g n'a pas de signe défini et n'en a pas besoin.
  - Contrôle du terme principal aux grands J, sur sa propre instance (ϵ = 0,1, δ = 0,1, pas l'instance figée) : le rapport
    total/prédiction de l. 5984 vaut 1,001 à J = 1280. Les petits J sont loin de l'asymptotique : 3,5 à J = 10, 17 à J = 20.
- **Comparaison avec §1.1–1.2** (faite par le coordinateur, refaite par le rédacteur) :
  - Correspondance des notations : 𝔪 = s⟨MM⟩, 𝔅(τ_S, g; κ) = s·Re⟨VδV⟩, 𝔠_Q[τ] = s·Re⟨MV[τ]⟩, κ𝔠_P[τ] = s·Im⟨MV[τ]⟩,
    avec les mêmes conventions Re = ½⟨{·,·}⟩ et Im = (1/2i)⟨[·,·]⟩.
  - Il vient 𝔇 = s² × [⟨MM⟩Re⟨VδV⟩ − Re⟨MV⟩Re⟨MδV⟩ − Im⟨MV⟩Im⟨MδV⟩] = s²δ_g𝒢/2. Avec 𝒮 = 2𝒢, c'est s²δ𝒮/4 = 𝔇.
  - Donc c > 0 ⟺ 𝔇 < 0, dans les deux dérivations.
  - Les facteurs positifs diffèrent seulement par leur regroupement (𝒲 contre Π) ; aucun ne dépend de J ni de κ.
  - **Verdict S3.0 : ACCORD** sur la formule, la correspondance de signe et l'orientation de g. Aucune divergence trouvée.
- **Prémisses explicitées par S3.0 et ajoutées au §1.5** : P13 (état minimal sans corrélation q–p), P14 (ordre de Weyl), P15
  (ϱ_S uniforme), P16 (partie cubique de d_y écartée par lecture), P17 (𝒲 à sa valeur de fond).
- **Point ouvert O1** de S3.0 : voir §1.4.1.
- **Règle d'arrêt restante.** Si le run lui-même trouve une incohérence avec la formule, l'exécution s'arrête avant tout
  verdict, avec l'étiquette DÉSACCORD DE FORMULE (§4) et un rapport à Xavier. Exemples : C1, C3 ou le modèle de Fock C5(ii)
  contredit l'assemblage de 𝔇 ; ou une identité exacte de la §1.1 échoue sur les coefficients calculés. Un changement de
  formule demande `prereg-wp6-v4`.

### 3.1 Étapes de calcul

- **S3.1 — b̂_n pour tout n.**
  - Forme close exacte de b̂_n = ∫ b φ̂_n, n symbolique, pour le ζ de R0 (et pour R1, dont D change).
  - b s'annule à l'ordre 3 aux deux bords de supp ζ (mesuré, §7). D'où |b̂_n| ≤ C_b/n⁴, avec C_b lu sur la forme close.
  - Contrôle : la forme close redonne les b̂₀…b̂₃ exacts du stage 5 v2.
- **S3.2 — 𝔪** = Σ_{n≥2} b̂_n²/(2n), en somme de modes : queue ≤ C_b²/(2·7·T⁷). Une valeur par jeu ; 𝔪 ne dépend pas de J.
  - Pas de forme en espace des positions : le noyau G est log-singulier sur la diagonale.
- **S3.3 — 𝔠_Q[τ_S], 𝔠_P[τ_S], 𝔠_Q[g], 𝔠_P[g]** en chaque point de grille.
  - Sommes de modes sur n ≤ M, avec les coefficients α̂, β̂ de v2 (mêmes évaluateurs, mêmes 200 chiffres près de la résonance
    et pour n ≤ 8).
  - Queues rigoureuses selon R7.
- **S3.4 — 𝔅(τ_S, g; κ) et 𝔅(τ_S, τ_S; κ).**
  - Repris des encadrements v2 quand ils existent et satisfont R7.4 (§3.6).
  - Sinon, calculés avec la machinerie v2 et la règle R7.
- **S3.5 — Assemblage.**
  - Encadrements de 𝔇(κ) et de s²𝒮/2 à κ ∈ {κ₀/4, κ₀, 4κ₀}, par arithmétique d'intervalles.
  - Signe sur [κ₀/4, 4κ₀], décidé par les bornes (affinité en κ²).
- **S3.6 — Sorties secondaires**, descriptives, **sans verdict** :
  - la décomposition (𝔪𝔅, 𝔠_Q𝔠_Q, κ²𝔠_P𝔠_P) ;
  - le rapport ρ(K, κ) = (𝔠_Q[τ_S]𝔠_Q[g] + κ²𝔠_P[τ_S]𝔠_P[g]) / (𝔪𝔅(τ_S, g; κ)) ;
  - |⟨MV⟩| en unités de √(⟨MM⟩⟨VV⟩).
  - Attente Tier C, non vérifiée, qui ne compte pas : le terme croisé est O(λ⁻²) contre O(λ) pour 𝔪𝔅, donc |ρ| décroît avec
    J. La raison : la partie non oscillante de u est ψ/λ, et G est lisse sur les supports. L'agent aveugle S3.0 fait la même
    estimation (O1), elle aussi non vérifiée.
- **S3.7 — R∞.** Entièrement calculé en v3 : le R∞ de v2 n'est pas exécuté (D8 v2).
  - Mêmes quantités par quadrature mpmath non certifiée (Tier X à erreur estimée), y compris b̂_n pour la bosse ζ.
  - L'erreur estimée doit être < |valeur| pour que le signe compte.
- **S3.8 — R4.** Structurel : facteur 81 = (L + 1)⁴ commun aux deux familles de termes (C8).
- **S3.9 (optionnelle, sur décision de Xavier).** Transport (C.24a) au premier ordre sur la solution sans cisaillement.
  - Exigence : variation transportée = 2(−M², M¹)/v² sur le support de τ_S, et 0 sur celui du second terme de τ.
  - Sinon, P1 reste Tier L. Une contradiction donne DÉSACCORD STRUCTUREL (§4).

### 3.2 Pourquoi R7 remplace la règle de queue de v2 (D7)

- La règle v2 (S1.6) demandait une queue < 10⁻³⁰ |𝔅|. Elle supposait que tout coefficient décroît comme C_k/|m − J|^k.
- α_m[g] contient le terme (ϵ/2) φ_m(0) ∫ g/(1 − r)² dr, qui ne dépend pas de m (la pièce Q(0) de S1.1, non nulle pour g).
  La borne de queue en valeurs absolues de 𝔅_Q(τ_S, g) ne décroît alors qu'en T⁻⁷ environ.
- Mesuré en v2 : au bout de 45 CPU-min par point (M ≈ 8·10⁴), rapport queue/|𝔅| de 6·10⁻²⁸ à 10⁻³¹ selon K et κ. La règle
  n'est pas atteinte, alors que **chaque encadrement exclut 0 avec une marge de 27 ordres de grandeur**.
- Un seuil absolu de 10⁻³⁰ n'a pas de lien avec ce qu'on décide, à savoir le signe et la stabilisation de 𝔇/J à 10 %. R7 lie
  la précision demandée à la décision.

### 3.3 Traitement de la famille non décroissante (Q(0)) et des sommes pondérées par b

- **Méthode principale : sommes de modes avec bornes de queue rigoureuses en valeurs absolues** (machinerie v2,
  `wp6lib.tail_sum_bound`, exposants lus sur les formes closes comme en D4).
  - La famille c₀φ_m(0) est bornée par son module exact.
  - Avec R7, c'est réalisable. Historique v2 : rapport queue/|𝔅| ≈ 2·10⁻¹³ dès M ≈ 2000, ≈ 70 CPU-s.
- **Méthode en espace des positions** (outil de contrôle obligatoire, et accélérateur facultatif) :
  - Famille c₀ : Σ_m α̂_m[τ_S] φ̂_m(0)/(2m) = V_Q[τ_S](K₀), avec K₀(r) = G(r, 0) = −(1/D) ln|2 sin(πr/2D)|.
  - 𝔠_Q[τ_S] = ⟨b, G ρ_{τ_S}⟩ et 𝔠_Q[g] = ⟨b, G ρ̃_g⟩. Dans 𝔠_Q[g], la partie constante de la densité de V[g] sur
    (δ/2, a) ne rencontre que n = 0 et disparaît. ρ̃_g est donc à support dans [0, δ/2], plus le terme ponctuel Q(0). Ce
    point est Tier C et vérifié par C7.
  - Sur les supports séparés, G est analytique. ln|2 sin x| est développé autour du centre du support, avec une borne de reste
    géométrique de type Cauchy ≤ 10⁻⁴⁰. Rapports demi-largeur / distance à la singularité mesurés (§7) : 1/3 pour supp τ_S
    (R0), 0,2 pour supp b. Les intégrales restantes sont des polynômes × {1, cos λr, sin λr} en forme close, comme en S1.4.
- **Repli** : sommation d'Abel (sommation par parties sur les familles oscillantes en m, borne explicite
  |Σ_{m>M} f(m) e^{imθ}| ≤ f(M + 1)/|sin(θ/2)| pour f positive décroissante), si le reste de Taylor ne peut être certifié.
  Son usage est rapporté.

### 3.4 Règle R7 (remplace S1.6 pour v3 ; numérique, fixée avant données)

- **R7.1 — Encadrement.** Chaque quantité X est encadrée par X ∈ [x̂ − E_X, x̂ + E_X]. Cela concerne 𝔪, 𝔠_Q[τ_S], 𝔠_Q[g],
  𝔠_P[τ_S], 𝔠_P[g], et 𝔅_Q, 𝔅_P pour (τ_S, g) et (τ_S, τ_S). E_X est la somme de :
  - le rayon d'intervalle de la somme partielle ;
  - la borne de queue rigoureuse ;
  - les restes de Taylor (S1.4, et §3.3 si la méthode en positions est utilisée).
- **R7.2 — Propagation.** 𝔇(κ) et s²𝒮/2 sont encadrés par arithmétique d'intervalles à partir des X. On note E_𝔇 le rayon,
  𝔇̂ le centre, et μ = E_𝔇/|𝔇̂| la marge relative.
- **R7.3 — Signe certifié** en un point (jeu, K) : l'encadrement de 𝔇 exclut 0 à κ = κ₀/4 **et** à κ = 4κ₀ (μ < 1 aux deux
  bornes), avec le même signe. μ est rapporté à κ₀/4, κ₀ et 4κ₀.
- **R7.4 — Précision quantitative**, exigée aux points de G_haut′ = {16, 32, 64} pour le test de stabilisation et pour ρ :
  μ ≤ 10⁻⁶ à κ₀ et aux deux bornes.
  - Raison : la stabilisation teste des variations relatives de 10 %. 10⁻⁶ laisse 5 ordres de grandeur de marge.
- **R7.5 — Calendrier.**
  - M = J + T, avec T₀ = 2000, puis multiplication par 1,6 jusqu'à ce que R7.3 (et R7.4 sur G_haut′) soit satisfaite.
  - Allocation : 45 CPU-min par point, inchangée.
  - Si l'encadrement contient encore 0 : une montée unique à 120 chiffres.
  - La méthode en positions peut remplacer la somme de modes pour la famille c₀ et pour 𝔠_Q si R7.4 n'est pas atteinte dans
    l'allocation. L'usage est rapporté.
- **R7.6 — Statut de l'ancienne règle.** La règle v2 « < 10⁻³⁰ |𝔅| » est **retirée pour v3**. Ses résultats (« non atteinte,
  rapport X ») restent rapportés dans le run v2. Ils ne sont pas réinterprétés.

### 3.5 Contrôles (au moins un positif et un négatif ; tout échec ⇒ INDÉTERMINÉ (e), outillage)

- **C1 — Positif, ⟨MV⟩ forcé à 0, régression v2.**
  - Le pipeline v3 est exécuté avec 𝔠_Q ≡ 𝔠_P ≡ 0 imposés dans l'assemblage. Il doit rendre exactement 𝔇 = 𝔪 · 𝔅(τ_S, g; κ),
    c'est-à-dire δ𝒮 = 2⟨MM⟩ · (⟨VδV⟩ + ⟨δV V⟩) = (4/s²) 𝔪 𝔅. Autrement dit : la quantité v2, multipliée par 2⟨MM⟩, puis par
    2 pour ⟨VδV⟩ + ⟨δV V⟩ = (2/s)𝔅.
  - L'encadrement de 𝔅 recalculé par v3 (calendrier R7) doit **intersecter** l'encadrement stocké par v2, à K = 1/4 et à
    K = 8, pour (τ_S, g) et (τ_S, τ_S).
- **C2 — Positif, Robertson–Schrödinger.** s²𝒮/2 = 𝔪𝔅(τ_S, τ_S; κ) − 𝔠_Q[τ_S]² − κ²𝔠_P[τ_S]² doit être certifié > 0 en
  chaque point, aux deux bornes de κ. Remplace P5.
  - **Presque tautologique** : c'est Cauchy–Schwarz sur l'état. Ne détecte qu'une erreur d'outillage.
- **C3 — Positif, signe connu.** On fournit à l'assemblage les coefficients de τ_S à la place de ceux de g. La variation le
  long de δτ = τ_S (dilatation) vaut 2𝒮. On attend donc 𝔇 = s²𝒮/2, avec le même encadrement que C2, donc > 0.
  - Teste le chemin d'assemblage, pas la génération des coefficients de g.
- **C4 — Négatif, linéarité.** g → −g doit donner exactement −𝔇 (négation d'intervalle) ; g ≡ 0 doit donner exactement 0
  (contrôle v2 reconduit).
  - Vrai par linéarité ; ne détecte qu'une erreur de comptabilité des signes.
- **C5 — Commutateur et structure des modes.**
  - (i) Exact : les coefficients d'impulsion de M sont identiquement nuls.
  - (ii) Le modèle de Fock à coefficients aléatoires du §7 est ré-exécuté comme contrôle d'outil : s·Im⟨MV⟩ = κ𝔠_P,
    s²δ𝒮/4 = 𝔇, à 10⁻⁸ près.
  - (iii) Contrôle exact (de passage) : ∫b dr = 0, et les densités d'impulsion de V[τ_S] et V[g] hors de la constante sont à
    support dans [0, δ/2] ∪ [2D − δ/2, 2D], disjoint de supp b.
  - (iv) Prédictions 𝔠_P[τ_S] = 0 et 𝔠_P[g] = 0 (§1.4.1) : **rapportées, pas un contrôle de passage.** Un encadrement qui
    exclut 0 réfute la prédiction Tier C, est rapporté avec un diagnostic, et ne change pas la logique des verdicts.
- **C6 — Insensibilité au mode n = 0.** s(Δq₀)² ∈ {1/8, 1/2, 2}, et largeurs n = 0 inégales entre polarisations : les
  encadrements de 𝔇 et de 𝒮 doivent être identiques bit à bit. Fait à K = 1/4 et K = 8.
- **C7 — Noyau (D7).**
  - Identité plantée Σ_{m≥1} cos(mθ)/m = −ln|2 sin(θ/2)| à θ ∈ {1, 2/3}, par la machinerie Taylor + reste, comparée à une
    somme de modes avec queue.
  - À K = 1/4 et K = 8 : famille c₀, 𝔠_Q[τ_S] et 𝔠_Q[g], chacun par les deux méthodes. Les encadrements doivent
    s'intersecter.
- **C8 — Angulaire.** Sommes harmoniques explicites, L = 0 et L = 2. Le rapport doit valoir 81 à la fois pour ⟨MM⟩⟨VV⟩ et
  pour |⟨MV⟩|² (commutateur compris).
- **C9 — Reconduit de v2.** b̂₀ = b̂₁ = 0 exactement, b̂₂ ≠ 0 certifié, d'où 𝔪 > 0 certifié.

### 3.6 Réutilisation des sorties v2 (entrées de v3)

- **Code** (importé, non modifié) : `wp6lib.py`, `wp6_model.py`, `s1_6_driver.py`, et le calcul de b̂_n de
  `stage5_controls.py`.
  - Justification : il a passé les contrôles pré-enregistrés v2 des stages 1 à 5.
    - Application linéaire : résidus 0.
    - Sommes plantées : encadrements corrects.
    - k_y reproduit exactement.
    - Forme réduite = forme directe.
    - Reste de Taylor < 10⁻⁴⁰.
    - g ≡ 0 → 0.
  - Le code nouveau (S3.1–S3.5, méthode en positions) est séparé et testé par C1–C9.
- **Données** : les encadrements v2 de 𝔅_Q et 𝔅_P, pour (τ_S, g) et (τ_S, τ_S), aux points R0, R1 et R2 terminés.
  - Justification :
    - même définition, vérifiée par la lecture de `s1_6_driver.assemble` (§1.1) ;
    - encadrements rigoureux, queue comprise, calculés sous un protocole gelé dont v3 ne change ni l'instance ni la grille ;
    - leur rayon relatif (≤ 6·10⁻²⁸ |𝔅|) contribue à E_𝔇 au plus 6·10⁻²⁸ |𝔪𝔅|. C'est négligeable devant R7.4 (qui porte
      sur μ de 𝔇) sauf si 𝔇 s'annule par compensation jusqu'à ≈ 10⁻²¹ |𝔪𝔅| ; dans ce cas 𝔅 est recalculé.
  - Conditions :
    - C1 passe ;
    - le commit et le sha256 de chaque `results/R*_grid.json` utilisé sont enregistrés ;
    - un point v2 que D6 ou un incident a touché n'est pas réutilisé.
  - Les points absents de v2 sont calculés en v3 : points non terminés, et R∞, que v2 n'exécute pas (D8).
- **Option non retenue** (décision n° 2, défaut adopté : réutiliser) : tout recalculer sous R7, sans réutiliser les données v2. Coût estimé : 2 à 4 CPU-min par point
  au lieu de 45, non mesuré.

### 3.7 Ampleur et CPU (Tier C, non mesuré sauf mention)

| poste | estimation | base |
|---|---|---|
| S3.0 (agent indépendant) | **fait** ; 0 CPU d'instance ; ≈ 14,5 CPU-min pour le Fock s2 (BLAS multithreadé, hors allocation de 5 min) | `docs/wp6_v3_s30_blind/README.md` |
| S3.1–S3.2 (b̂_n, 𝔪) | secondes par jeu | forme close polynomiale ; b̂₀…b̂₃ déjà faits en 47 s (stage 5 v2, **mesuré**) |
| S3.3 (4 sommes croisées par point) | 1–3 CPU-min par point (M ≈ 2000–5000, ≈ 32 ms par mode pour les 4 coefficients, **mesuré** en D7 v2) | 17 points certifiés, soit ≈ 0,5–1 h |
| S3.4 (𝔅 manquants) | 2–4 CPU-min par point sous R7 (historique v2 : M = 2640 en 89 s, **mesuré**) | selon ce que v2 aura terminé |
| contrôles C1–C9 | ≈ 0,5 h | C1 recalcule 𝔅 en 2 points |
| R∞ | ≈ 2 h (estimation v2 reprise ; jamais exécuté, et non exécuté en v2 par D8) | quadrature non certifiée |
| **total** | **≈ 2–5 CPU-h ; plafond 16 h** | |

- **Plafond : 16 h CPU propres à v3** (décision de Xavier), un cœur, `nice -n 19`, `mpmath` + SymPy seuls, pas de
  `python-flint`. Le registre est `experiments/wp6_v3/CPU_LEDGER.md`. Le CPU de S3.0 (≈ 14,5 CPU-min pour s2, plus quelques
  secondes) est noté à part et n'est pas compté dans ce plafond.
- **Démarrage** : après la fin du runner v2 détaché (R0–R2 ; R∞ v2 non exécuté, D8). Un seul cœur ; une autre session
  utilise la machine.

## 4. Issues pré-enregistrées (adoptées le 2026-12-06)

« Certifié » au sens de R7.3. Les verdicts portent sur des points de grille. Préalable commun à SUCCÈS et ÉCHEC : S3.0
concordant et tous les contrôles C1–C9 passés.

**Ensemble de verdict : G_haut′ = {16, 32, 64}** (décision de Xavier). Les points K ≤ 8 sont rapportés « vu avant le
protocole (v2) » et n'entrent dans aucune condition ci-dessous.

**SUCCÈS (instance).** Toutes les conditions suivantes :
- R0, R1 et R2 : 𝔇 certifié < 0 sur tout [κ₀/4, 4κ₀] (donc c^{(C.27)} > 0) en **chaque K ∈ G_haut′ = {16, 32, 64}** ;
- R∞ : 𝔇 < 0 en ses trois points (K ∈ {8, 16, 32}), avec une erreur estimée < |𝔇| (non certifié, Tier X à erreur
  estimée).

**ÉCHEC — sur l'instance figée.** Dans R0 :
- 𝔇(κ₀) certifié > 0 (c^{(C.27)} < 0) en chaque K ∈ G_haut′ = {16, 32, 64}, avec μ ≤ 10⁻⁶ (R7.4) ;
- et 𝔇/J stabilisé : les deux variations relatives successives (16 → 32 et 32 → 64) sont ≤ 10 %.

Cela contredit la pente annoncée à l. 5984 pour cette instance hors famille. Si en plus 𝔪𝔅(τ_S, g) < 0 en ces points,
l'échec est étiqueté **« inversion par le terme croisé »** : l'argument de l'article omet ⟨MV⟩ et c'est ce terme qui
renverse le signe.

**ÉCHEC — dans la famille.** La condition précédente, et en plus R∞ donne 𝔇 > 0 aux trois points (erreur estimée < |𝔇|).
C'est une contradiction apparente avec l. 5978–5985, sous P1, P1′, P3, P3′, P8, P10 et P12, pas sous P4. Elle est soumise à
Xavier avant toute restitution (WP7).

**DÉSACCORD DE FORMULE.** S3.0 a été fait avant le gel, avec le résultat ACCORD. Cette étiquette ne s'applique donc plus
qu'au cas où le run lui-même trouve une incohérence avec la formule (§3.0, règle d'arrêt restante). Dans ce cas : arrêt
avant tout verdict, rapport à Xavier, et `prereg-wp6-v4` requis.

**DÉSACCORD STRUCTUREL (verdict secondaire).** S3.9, si elle est faite, contredit P1. Rapporté à part. Ne décide pas du signe.

**INDÉTERMINÉ**, motif obligatoire (tous les tests portent sur G_haut′ = {16, 32, 64}) :
- (a) un encadrement de 𝔇 contient 0 en un point de G_haut′, après l'allocation et la montée à 120 chiffres ; ou bien R7.4
  n'est pas atteinte en un point de G_haut′ alors qu'elle est nécessaire au test d'ÉCHEC ;
- (b) signes mélangés sur G_haut′, ou signe constant > 0 sans stabilisation : ni SUCCÈS ni ÉCHEC ;
- (c) **dépendance aux choix** : le signe de 𝔇 en R0 diffère de celui de R1, de R2 ou d'une borne de κ sur G_haut′. C'est
  en soi un résultat, rapporté comme tel ;
- (d) plafond CPU atteint avant que G_haut′ soit complet ;
- (e) outillage : un contrôle de passage C1–C9 échoue. Un 𝔠_P certifié non nul n'en est pas un (C5(iv)) ;
- (f) R∞ manquant : R0, R1 et R2 remplissent les conditions du SUCCÈS, mais R∞ n'est pas calculé (plafond) ou son erreur
  estimée est ≥ |𝔇| en un de ses trois points. Le résultat R0–R2 est rapporté tel quel, comme « hors famille seulement » ;
- (g) non couvert : tout cas qu'aucune autre étiquette ne couvre.

**Préséance (adoptée le 2026-12-06, défaut recommandé).** Chaque issue reçoit exactement une étiquette : la première de la liste
suivante dont les conditions sont remplies.
1. DÉSACCORD DE FORMULE ;
2. INDÉTERMINÉ (e), outillage ;
3. INDÉTERMINÉ (d), plafond CPU atteint avant que R0, R1 et R2 soient complets sur G_haut′ ;
4. INDÉTERMINÉ (c), dépendance aux choix (R0 contre R1 ou R2, ou une borne de κ, sur G_haut′). Elle prime sur l'ÉCHEC, qui
   n'est testé qu'à κ₀ ;
5. ÉCHEC dans la famille ;
6. ÉCHEC sur l'instance figée ;
7. SUCCÈS ;
8. INDÉTERMINÉ (f), R∞ manquant ;
9. INDÉTERMINÉ (a), puis (b) ;
10. INDÉTERMINÉ (g), non couvert.

DÉSACCORD STRUCTUREL est un verdict secondaire. Il s'ajoute à l'étiquette retenue sans la remplacer.

Raison de l'asymétrie entre SUCCÈS et ÉCHEC, reprise de v2 et de l'audit §0 : l'article n'affirme le signe que « for
sufficiently large fixed J ». Un 𝔇 > 0 non stabilisé peut être pré-asymptotique. Le seuil de 10 % est repris de v2 ; K* est
remplacé par G_haut′ (décision de Xavier). Le contrôle aveugle de S3.0 sur sa propre instance montre que les petits J sont
loin de l'asymptotique (rapport 3,5 à J = 10, 17 à J = 20). C'est un argument de plus pour ne juger que sur K ≥ 16, mais il ne
dit rien de l'instance figée.

## 5. Règle d'arrêt

1. Ordre :
   1. S3.0 : fait avant le gel, ACCORD ;
   2. contrôles d'outil C5 (i, ii), C7 (identité plantée) et C8 ;
   3. S3.1–S3.2 et C9 pour chaque jeu ;
   4. R0 par K croissant (S3.3–S3.5, C2 en chaque point ; C1, C3, C4, C6 et C7 complet à K = 1/4 et K = 8) ;
   5. R1 et R2 sur {8, 16, 32, 64} (R3 inclus en chaque point ; K = 8 rapporté « vu avant le protocole (v2) ») ;
   6. R4 ;
   7. R∞.
2. Arrêt dès que : le run trouve une incohérence avec la formule (§3.0) ; un contrôle de passage échoue ; le plafond CPU est
   atteint (verdict sur les K terminés, motif (d) si G_haut′ est incomplet) ; ou toute la grille est faite.
3. **Aucune évaluation de 𝔪, 𝔠_Q, 𝔠_P, 𝔇 ou 𝒮 corrigé sur l'instance figée avant le tag `prereg-wp6-v3`.** S3.0 et les
   modèles de Fock à coefficients aléatoires ne sont pas des évaluations de l'instance.
4. Après la première évaluation d'une de ces quantités, rien ne change : ni choix, ni grille, ni seuil, ni règle R7. Tout
   changement passe par `prereg-wp6-v4`, et les résultats v3 restent rapportés.
5. Toute évaluation hors ordre est divulguée dans `experiments/wp6_v3/DEVIATIONS.md` *avant* l'étape qu'elle touche, comme
   D6 en v2.

## 6. Ce qui sera commité, tag

Dans `experiments/wp6_v3/` (proposé) :
- les scripts, avec leurs sha256 ;
- les formes closes de b̂_n (`srepr`, sha256) ;
- `config.json` : les choix du §2 et la règle R7 ;
- la liste des sorties v2 réutilisées, avec commit et sha256 ;
- `results/<jeu>_grid.json` : par point, les encadrements de 𝔪, des 𝔠, de 𝔅, de 𝔇 et de s²𝒮/2 à trois valeurs de κ, μ, M,
  la méthode utilisée pour chaque famille, la précision et le CPU ;
- `CPU_LEDGER.md`, `ENV.txt`, `DEVIATIONS.md`, le rapport S3.0 et le verdict.

Aucune graine (`seed = 0` noté ; le modèle de Fock du contrôle C5 utilise `default_rng(0)`).

**Tag proposé : `prereg-wp6-v3`** (annoté), sur le commit qui fait passer ce document à GELÉ. **Non créé**, et posé par
Xavier seulement. Ce brouillon est poussé sur la branche `wp6/prereg-v3-draft-2026-12-06`, en PR *draft*. Pas de merge.

## 7. Travail fait avant rédaction, et ce qui était visible (divulgation)

### 7.1 Résultats v2 vus par le rédacteur

Le rédacteur de v3 a vu les résultats partiels v2 suivants avant d'écrire ce document. Lecture de
`~/LeanMaster-wt-wp6run/experiments/wp6_v2/results/R0_grid.json` vers 14:20 UTC le 2026-12-06, et de la fin de
`grid.log`.

| point | source vue | ce qui était visible |
|---|---|---|
| R0, K = 1/4 (J = 10) | `R0_grid.json` | 𝔅(τ_S, g)(κ₀) ≈ −9,254·10⁻⁶³ ; 𝔅_Q(τ_S, g) ≈ −1,03·10⁻⁶⁷ et 𝔅_P(τ_S, g) ≈ −1,45·10⁻⁶⁹ (unités du fichier), tous deux < 0 ; signe − sur [κ₀/4, 4κ₀] ; 𝔅(τ_S, τ_S) > 0 ; queue/\|𝔅\| ≤ 6,0·10⁻²⁸ |
| R0, K = 1/2 (J = 20) | `R0_grid.json` | 𝔅(κ₀)/J ≈ −1,365·10⁻⁶³ ; 𝔅_Q, 𝔅_P < 0 ; signe − sur la plage ; 𝔅_tt > 0 ; rapport ≤ 1,7·10⁻²⁸ |
| R0, K = 1 (J = 40) | `R0_grid.json` | 𝔅(κ₀)/J ≈ −3,242·10⁻⁶⁵ ; même structure de signes ; rapport ≤ 1,9·10⁻²⁸ |
| R0, K = 2 (J = 80) | `R0_grid.json` | 𝔅(κ₀)/J ≈ −1,433·10⁻⁶⁴ ; même structure ; rapport ≤ 3,2·10⁻²⁹ |
| R0, K = 4 (J = 160) | `R0_grid.json` | 𝔅(κ₀)/J ≈ −6,108·10⁻⁶⁵ ; même structure ; rapport ≤ 8,4·10⁻³⁰ |
| R0, K = 8 (J = 320) | **`grid.log` seulement** | 𝔅(κ₀) ≈ −1,6127·10⁻⁶², signe − sur la plage, contrôle P5 v2 passé ; rapport 1,2·10⁻³⁰ ; règle v2 non atteinte |
| R0, K = 16 (J = 640) | `grid.log`, deux lignes de progression | rapports queue/\|𝔅\| à M = 2640 et 3840 seulement ; **ni valeur ni signe affichés** |
| J = 640, T = 200 (D6 v2) | `DEVIATIONS.md` v2 | encadrement partiel de SP_tg négatif |
| b̂₀ = b̂₁ = 0 ; b̂₂ ≈ 2,0303·10⁻¹⁴ | `PROGRESS.md` v2 | valeurs (b̂₃ calculé par v2, pas lu par le rédacteur) |

Remarques :
- La valeur de K = 8 n'était pas encore dans `R0_grid.json` au moment de la lecture. Le fichier a été réécrit à 14:21:05 UTC.
  À 14:30:32 UTC, son sha256 était `49ffdcbe4ffcb0984349e6eb0b21df11d79f877ca6618254f994e9f7755fb054`. Le rédacteur ne l'a
  pas rouvert ensuite.
- Le runner v2 était encore actif (point K = 16 en cours, puis R1 et R2).
- **Conséquence pour la lecture de v3.** Avec 𝔪 > 0 (garanti par C9), le terme principal 𝔪𝔅(τ_S, g) de 𝔇 est déjà connu
  négatif en K ≤ 8 de R0. C'est pourquoi Xavier a décidé que les verdicts ne portent que sur G_haut′ = {16, 32, 64}.
- **Ce qui sera visible au moment du gel, et qui ne l'était pas à la rédaction.** Le runner v2 continue sur R0 à
  K = 16, 32, 64, puis sur R1 et R2. v3 démarre après lui. **Le terme principal 𝔪𝔅 ne sera donc plus aveugle sur
  G_haut′ quand v3 tournera** : le signe de 𝔅(τ_S, g) y sera connu par v2.
  - Seuls le terme croisé (𝔠_Q, 𝔠_P), 𝔪, 𝔇 et R∞ resteront non évalués.
  - **Exigence du gel** : la note de gel enregistre ce qui est visible à ce moment. Elle donne la liste des points v2
    terminés et le sha256 de chaque `results/R*_grid.json`, et dit si quelqu'un les a lus.
  - Le présent tableau ne couvre que ce que le rédacteur a vu.
- Les valeurs de 𝔅(κ₀)/J vues sur K ≤ 8 ne sont pas monotones : elles vont d'environ −1,4·10⁻⁶³ (K = 1/2) à
  −3,2·10⁻⁶⁵ (K = 1) ; K = 8 donne ≈ −5,0·10⁻⁶⁵. Aucune stabilisation n'y est lisible. Ce
  n'est pas un critère : la stabilisation ne porte que sur G_haut′ = {16, 32, 64}.

### 7.2 Ce que personne n'a évalué

**Les termes nouveaux de v3 n'ont été évalués par personne sur l'instance figée** : 𝔪 (somme), 𝔠_Q[τ_S], 𝔠_Q[g],
𝔠_P[τ_S], 𝔠_P[g], 𝔇, et 𝒮 corrigé.
- Les ingrédients existent dans le run v2 : b̂_n pour n ≤ 3, et α, β pour τ_S et g. Mais aucun produit croisé b̂·α̂ ou b̂·β̂
  n'a été formé.
- Le contrôle D1 indépendant (`m1check.py`), la vérification du §7.3 et le script s2 de S3.0 utilisent des **coefficients
  aléatoires de jouet**, pas ceux de l'instance. Le script s3 de S3.0 évalue seulement le terme ⟨h, |∂|δh⟩, sur une autre
  instance (ϵ = 0,1, δ = 0,1), sans aucun terme croisé.
- Les prédictions 𝔠_P = 0 et l'insensibilité au mode n = 0 sont des raisonnements Tier C, non calculés.

### 7.3 Vérifications du rédacteur (ne comptent pas comme tests, ne remplacent pas S3.0)

Script `docs/wp6_v3_sizing/sizing.py` (sha256 `093650edde20e9b70b4ef817cc3be26bdd17792475083efbc3706873652b1120`), sortie `docs/wp6_v3_sizing/OUTPUTS.txt`. Lancé avec
`nice -n 19 ~/venv/bin/python -I` : 35 CPU-s, un cœur.
1. **Modèle de Fock à 2 modes, coefficients aléatoires** (`default_rng(0)`), s = 3, κ = 2,4. Résultats : s⟨MM⟩ = 𝔪,
   s·Re⟨MV⟩ = 𝔠_Q, s·Im⟨MV⟩ = κ𝔠_P, s⟨VV⟩ = 𝔅(τ, τ; κ), s·Re⟨VδV⟩ = 𝔅(τ, g; κ), s²δ𝒮/4 = 𝔇 et s²𝒮/2 ≥ 0.
   - Écarts ≤ 10⁻¹³. La variation a été calculée par différence finie centrée.
   - Cela vérifie les facteurs (ϵ/4, 1/(2n), κ) des définitions du §1.1 dans les conventions v2.
2. b = ∂_r(∂_r² + ω₁²)ζ (ζ de R0) s'annule à l'ordre 3 en D/2 et en 3D/4, d'où |b̂_n| = O(n⁻⁴).
3. Identité plantée Σ cos(mθ)/m = −ln|2 sin(θ/2)| vérifiée à 20 chiffres pour θ = 1 et 2/3. Rapports demi-largeur /
   distance à la singularité de ln|2 sin x| : 1/3 (supp τ_S, R0) et 0,2 (supp b).

## 8. Ce que ce protocole ne montre pas

- **Rien sur la gravité quantique**, ni sur l'état ω, l'entropie ou le coefficient logarithmique de l'article.
- **Rien sur c_{b,τ,L}** tant que P4 n'est pas testée. Les autres contractions quartiques et la source cubique sont hors
  champ.
- **Rien sur P3′** : on suppose, avec l'article, que « Weyl-ordonner puis contracter » donne la variation de la somme à une
  boucle.
- **Rien sur le profil 2/v² ni sur le zéro « near the other end »** sans S3.9 (P1, Tier L).
- **Rien pour tout J** : seulement aux points de grille, avec des encadrements Tier X.
- **Rien sur les fonctions lisses en général** :
  - R0–R2 sont hors famille (ψ et ζ de classe finie, coin rigide) ;
  - R∞ est dans la famille pour ψ et ζ, mais non certifié ;
  - le coin est traité par le mandataire κ ;
  - le secteur n = 0 est supposé factorisé (P12).
- **Pas d'indépendance vis-à-vis des données v2 pour le terme principal** (§7.1). Sur K ≤ 8 il a été vu à la rédaction, et sur
  G_haut′ il le sera par v2 avant que v3 tourne. Seuls le terme croisé, 𝔪, 𝔇 et R∞ sont vierges au moment du gel.
- **Rien sur P13–P17** (état minimal sans corrélation, ordre de Weyl, ϱ_S uniforme, partie cubique de d_y, 𝒲 de fond) : ce
  sont des prémisses, explicitées par S3.0.
- **Rien sur le commentaire de Mogni** (arXiv 2611.40520), non épinglé et non lu.
- Un SUCCÈS confirmerait le signe annoncé pour une instance, terme croisé compris. Il ne valide pas la construction. Un ÉCHEC
  sur l'instance figée ne réfute pas l'article.

Tiers :

| affirmation | tier |
|---|---|
| citations et lignes | L |
| formule 𝒮 = 2(⟨MM⟩⟨VV⟩ − \|⟨MV⟩\|²), variation, correspondance de signe, orientation de g | C, re-dérivées à l'aveugle (S3.0 : ACCORD ; deux dérivations d'agent, aucune Tier A) |
| prédictions 𝔠_P = 0 et insensibilité n = 0, facteur angulaire commun | C (rédacteur seul ; non calculées) |
| facteurs de conventions du §1.1 | C, vérifiés dans un modèle de Fock à coefficients aléatoires (§7.3), même agent |
| encadrements futurs de 𝔇 et signe de c^{(C.27)} | X (intervalles) ; R∞ : X à erreur estimée |
| identification c^{(C.27)} = c_{b,τ,L} | L (P4), non testée |

## 9. Décisions demandées à Xavier — réglées le 2026-12-06

1. **S3.0 avant ou après le gel ?** **Décidé : avant.** Fait, résultat ACCORD (§3.0).
2. **Réutiliser les encadrements v2 de 𝔅 comme entrées** (§3.6), ou tout recalculer sous R7 ? **Adopté (défaut
   recommandé) : réutiliser**, sous les conditions du §3.6 et avec le contrôle C1.
3. **Seuils de R7** : signe certifié = encadrement excluant 0 aux deux bornes de κ ; μ ≤ 10⁻⁶ ; T₀ = 2000, ×1,6 ; 45 CPU-min
   par point. **Adopté (défaut recommandé)**, avec μ ≤ 10⁻⁶ exigé sur G_haut′.
4. **Budget CPU.** **Décidé** : 16 h propres à v3 ; démarrage après la fin du runner v2 ; R∞ v2 non exécuté (D8).
5. **S3.9** (re-dérivation du transport) et test de sensibilité au profil. **Adopté (défaut recommandé)** : S3.9 n'est pas
   incluse et P1 reste Tier L ; pas de test de sensibilité au profil (il casserait P6).
6. **Données vues sur K ≤ 8.** **Décidé** : le SUCCÈS ne repose que sur K ≥ 16. Tous les tests de verdict utilisent
   G_haut′ = {16, 32, 64} ; K ≤ 8 est rapporté « vu avant le protocole (v2) ».
7. **R∞** : termes croisés par quadrature non certifiée, et R∞ comme condition du SUCCÈS. **Adopté (défaut recommandé)**.
   R∞ est calculé entièrement en v3.
8. **Sorties secondaires** (ρ, |⟨MV⟩|). **Adopté (défaut recommandé)** : purement descriptives, sans critère.
9. **Prémisse P12** (factorisation du secteur n = 0 et du coin). **Adopté (défaut recommandé)** : acceptée comme lecture
   Tier C.
10. **Étiquette « inversion par le terme croisé »**. **Adopté (défaut recommandé)** : soumise à Xavier, comme tout ÉCHEC,
    avant toute restitution (WP7).
11. **Préséance des verdicts** (§4), avec les catégories (f) et (g). **Adopté (défaut recommandé)**.
12. **Nom et emplacement** : le nom de fichier garde « DRAFT » ; tag `prereg-wp6-v3` ; répertoire `experiments/wp6_v3/`.
    **Adopté (défaut recommandé)**.

Reste ouvert pour le gel : enregistrer, dans la note de gel, les points v2 terminés et visibles à ce moment (§7.1).

---
Generated-by: Claude (Opus 5.5) | Verified-by: agent S3.0 aveugle (formule, correspondance de signe et orientation seulement ; `docs/wp6_v3_s30_blind/`) | Reviewed-by: Xavier (décisions du 2026-12-06 ; en attente du gel)
