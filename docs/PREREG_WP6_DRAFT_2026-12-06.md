# WP6 — Réplication numérique de l'annexe C.4 de Chandrasekaran sous doublement de N : pré-enregistrement (brouillon)

> **Note datée du 2026-12-06 : étape 0 faite, rien d'autre.** Xavier a choisi « Audit étape 0 seulement ». Résultat dans
> `docs/WP6_STEP0_AUDIT_2026-12-06.md` : a₂,N,L est « reconstructible sous choix arbitraires », mais les critères (A) et (B)
> ci-dessous n'ont pas d'ÉCHEC atteignable (pas de seuil pour J, l. 5985 ; pas de vitesse pour o_L(N²), l. 2075). Deux
> points restent non décidés pour la règle du §3.1 : l'effet de la fonction d'onde de coin et celui du second terme de τ sur
> l'exposant. Les deux dérivations Tier C de ce brouillon (Fϵ(r) et c_y ℏ s) sont vérifiées par SymPy (audit, §4). Le texte
> ci-dessous n'est pas modifié ; il reste NON GELÉ.

**Statut : BROUILLON, NON GELÉ, AUCUNE EXÉCUTION.** Aucun code n'est écrit, aucun calcul n'a été lancé, aucun tag n'existe.
La règle du plan de travail (`docs/RAPPORT_CLAUDE_CODE_2026-12.md`, §0, l. 11, et `CLAUDE.md`) est : « Pré-enregistrement
sous tag git avant toute expérience numérique ». Le tag proposé au §5 n'est créé qu'après approbation de ce texte par Xavier,
sur le commit qui portera la version gelée. Toute valeur numérique de ce document marquée « proposition » est un choix de
l'agent, pas une décision.

Demande d'origine : `docs/RAPPORT_CLAUDE_CODE_2026-12.md`, §2, point 9 (l. 68) : « WP6 du mémo : réplication numérique de
l'annexe C.4 de Chandrasekaran sous doublement de N. »

**Le mémo « Chandrasekaran × SocrateAI », qui définit WP1 à WP7, n'est dans aucun dépôt.** Ce document ne connaît donc de WP6
que la ligne ci-dessus. En particulier, il ignore : quelle quantité le mémo voulait répliquer, quel N il avait en tête, et s'il
fixait déjà un critère. Tout ce qui suit est construit à partir du rapport et de l'article épinglé ; là où le mémo pourrait dire
autre chose, Xavier tranche au gel.

Tiers utilisés (rapport §0) : A noyau Lean, As sans rejeu, L littérature épinglée (fichier + lignes), C raisonnement d'agent,
X calcul flottant.

## 1. Sources épinglées et localisation de l'annexe C.4

Prépublication de Venkatesa Chandrasekaran, arXiv 2611.34924, *An algebraic quantization of gravity from the null cone*,
non relue par des pairs (`papers/foundations/MANIFEST.md`, l. 69–71).

| version | date | sha256 du PDF | annexe C.4 |
|---|---|---|---|
| v1 | 25 nov. 2026 | `d17caccbee57cfbee6fc2eeed2e5a53467c9401be979fd2952aa2bf92d5443af` | **absente** : l'annexe C s'arrête à C.3 (table des matières l. 78–80 ; C.3 commence l. 4578, D.1 l. 4655) |
| v2 | 30 nov. 2026 | `ff2372d9715a2dbca6931dde451536e5244974763c16e317ea05d122bbd6606b` | `2611_34924v2.txt` l. 5339–5477, pp. 79–81 (table des matières l. 99) |
| v3 | 3 déc. 2026 | `653b134dbe2207d98186a35152bac7cb935c419105a494d6e42f234817466371` | `2611_34924v3.txt` l. 5849–5985, pp. 86–88 (table des matières l. 97) |

Titre identique en v2 et v3 : « C.4 Focusing bound and two loop divergence for radiative overlaps at fixed area ».

**Différences v2 → v3 dans C.4** (diff ligne à ligne des deux extraits ; Tier C pour la lecture) : mise en page et deux
changements de mots seulement.

- « the packet b » (v2 l. 5340) devient « the wave packet b » (v3 l. 5850) ; idem « For a smooth packet » (v2 l. 5420) /
  « For a smooth wave packet » (v3 l. 5931).
- Phrase sur les constantes de (C.26) :
  v2 l. 5420 : « The constants can depend on the source, state, ϵ, GN and ℏ, and are uniform in N, L. »
  v3 l. 5931 : « The constants are uniform in N, L for fixed source, state, ϵ, GN and ℏ. »
- Aucune équation de C.4 ne change de numéro ni de forme entre v2 et v3 (C.24a–C.27).

**Version de référence proposée : v3** (la plus récente épinglée), avec les numéros de ligne v2 donnés à côté. Le MANIFEST
(l. 70) note que la v2 est la version courante au moment où le mémo a été écrit (2 déc.). Comme C.4 est identique au fond,
le choix ne change pas le protocole ; il est à confirmer au gel.

**Piège de numérotation.** « (C.4) » désigne aussi une *équation* de l'annexe C.1, βI,V(SI+V(F)) = RV(F) (v2 l. 5034, v3
l. 5544), citée au §4.5 (v2 l. 2180, v3 l. 2179). WP6 vise la *section* C.4, pas cette équation.

**Piège de notation.** La lettre N désigne aussi le lapse N(v, y) en (3.55) (v3 l. 1440) et (A.1) (v3 l. 4688). Le N de WP6
est la coupure radiale de Fourier : « we expand the canonical data (A.45b) in Fourier modes cos(πnr/D) on 0 ≤ r ≤ D =
(1 − ϵ)/2 and real spherical harmonics Yℓm(y) on S, with 0 ≤ n ≤ N, 0 ≤ ℓ ≤ L and |m| ≤ ℓ » (v3 l. 2044–2045 ; v2
l. 2045–2046). L est une seconde coupure, angulaire.

**Changement entre v1 et v2/v3 hors de C.4** (consigné, non interprété). La v1 contient une divergence en log N au troisième
ordre en GN, (4.34) (`2611_34924v1.txt` l. 2207–2212), et le texte « Summing before expanding converts the log N divergence
in (4.34) into the finite term » (l. 2228). La v1 n'a pas de divergence en N². La divergence à deux boucles en N², (4.19c), et
l'annexe C.4 qui l'établit apparaissent en v2. Une divergence en log N au troisième ordre subsiste en v2/v3 sous la forme
(4.40) (v2 l. 2492, v3 l. 2488), dans un autre contexte (§4.6 « UV finiteness from gravitational focusing in the full Hilbert space », v3 l. 2314 : élément de matrice du commutateur avec l’opérateur d’aire).

**Commentaire de Mogni, arXiv 2611.40520.** Selon la consigne de cette session, ce commentaire conteste le résultat principal
de l'article. **Il n'est pas épinglé** dans `papers/foundations/`. La recherche de « 40520 » et « Mogni » ne donne qu'une
citation sans rapport, `palti_swampland_1903_06239.txt` l. 11711 (Fisher et Mogni, conjecture de gravité faible). **Non lu,
pertinence pour C.4 inconnue.** Règle du rapport (§0, l. 12) : à épingler avant toute citation dans un livrable. Ce
pré-enregistrement ne conclut rien sur ce commentaire, et la réplication ne tranche pas la dispute (§6).

Transcription des formules ci-dessous : le `.txt` est brouillé (intégrales et fractions cassées). Les équations ont été
recopiées en lisant les pages 32 et 86–88 du PDF v3 épinglé (sha256 `653b…466371`), avec les numéros de ligne du `.txt`.
Cette transcription est une lecture d'agent (Tier C) d'un texte Tier L ; elle doit être relue contre le PDF au gel.

## 2. Ce que calcule l'annexe C.4

### 2.1 Nature de l'annexe

**C.4 est une annexe de démonstration analytique. Elle ne contient aucun calcul numérique, aucun tableau, aucune figure et
aucune valeur de N.** Toutes ses conclusions sont des bornes ou des comportements asymptotiques dont les constantes ne sont
jamais fixées (C0, C1, Cϵ, c, C, cb,τ,L, et les O_L(·), o_L(·)). Conséquence directe : **il n'y a pas de « valeur de
l'article » à reproduire.** Une « réplication sous doublement de N » ne peut porter que sur une *loi d'échelle* en N.

Recherche complète (sans troncature) de `numeric|simulat|\btable\b|\bplot` dans les trois `.txt` : v1 aucune occurrence ;
v2 l. 6603 (« The numerical factor is independent of the coefficients vj », annexe F) et l. 6911 (titre d'une référence) ;
v3 l. 7290 et l. 7592 (les mêmes), plus l. 4655 (§7.5, S-matrice : « we can solve the null constraints of Appendix B
numerically on a grid », suivi de « We leave this calculation to future work », l. 4661). Aucune n'est dans C.4.

**Seule figure de l'article qui trace une quantité contre une coupure** : Figure 21 (v3 l. 2417–2435, v2 l. 2418–2436, §4.6).
Elle compare (a) en gravité le rapport de lapse N(ϵ, y)/N(v, y) = e^{−Ξy(v)} et (b) les croissances g²b⁴Λ⁹_UV (champ
scalaire) et e²b⁴Λ⁵_UV (QED) de (F.24) : « We normalize each curve at the reference momentum cutoff and both axes are
logarithmic » (v3 l. 2434–2435). Lecture d'agent (Tier C) : courbes de lois de puissance normalisées, schématiques ; elle ne
montre ni le terme à deux boucles a2,N,L ni la coupure radiale N, et elle est hors de C.4. Il est seulement *possible* que le
mémo ait eu en tête autre chose que (4.19c) en écrivant « réplication numérique » ; le mémo étant absent, on ne peut pas le
savoir.

### 2.2 Les deux résultats de C.4 et leur usage dans le texte principal

**(R1) Borne de focalisation, (C.26)** — v3 l. 5927 (v2 l. 5417), p. 87 :

> ‖[Q(Πb,τ,N,L) − Π̂b,N,L] χ‖² ≤ C0 (C1/N)^N. (C.26)

suivie de « The constants are uniform in N, L for fixed source, state, ϵ, GN and ℏ » (v3 l. 5931 ; formulation v2 citée au
§1). Utilisée au §4.4 : « In (C.26) we bound the squared norm of the state this difference prepares by C0(C1/N)^N uniformly
in L » (v3 l. 2048–2049), pour obtenir la limite (4.18) (v3 l. 2051).

Ingrédients explicites de la preuve (v3 p. 87) : D = (1 − ϵ)/2, cy = 16πGN/(ϵ²ϱS²), Ξ = Ξy(1) (l. 5879) ; borne (C.25)
Ξ ≥ (ϵ⁴/8) ∫₀^D (|∂rQ|²_g(Q) + cy²|P|²_g(Q)⁻¹) dr (l. 5886) ; commutateur iℏB_L² avec B_L² = (L + 1)²/(4π) (l. 5898) ;
∫_{ℝ²} (1 + e^{2Q̄¹}|u|²)⁻² d²u = π e^{−2Q̄¹} (l. 5903) ; « The product of inverse frequencies in both polarizations
supplies (N!)⁻² » (l. 5916–5917).

**(R2) Divergence à deux boucles, (4.19) et (C.27).** Énoncé au texte principal, v3 l. 2071–2075 (v2 l. 2072–2076), p. 32 :

> R_{N,L} = a1,N,L / s + a2,N,L / s² + ··· , (4.19a)
> lim_{N→∞} a1,N,L = a1,L > 0, (4.19b)
> a2,N,L = −cb,τ,L N² + o_L(N²), cb,τ,L > 0. (4.19c)

avec s = A/(4GNℏ), variance (Δqn)² = 1/(2sn) pour les modes n > 0, s(Δq0)² fixé pour n = 0 (v3 l. 2064–2066), et R_{N,L} la
norme au carré divisée par sa valeur continue Σj |bj|²(Δpj)² (l. 2063–2064). L'ordre des limites est fixé par le texte :
« We expand the overlap in GN at finite N and then let N → ∞ » (l. 2068–2069). Le même N² gouverne (4.20) pour deux états
distincts (v3 l. 2106).

Le terme dominant est calculé dans C.4, v3 l. 5954–5961 (v2 l. 5443–5453), p. 88 :

> d_y^{(2)}(r) = ¼ ∫₀^{1−ϵ} min(r, x)(1 − x) Σ_α |∂x z^{α(1)}(1 − x)|² dx,
> ⟨d_y^{(2)}(r)⟩ = (k_y/s) Fϵ(r) Σ_{n=1}^{N} n + O_L(N/s),
> Fϵ(r) = ∫₀^{1−ϵ} min(r, x)/(1 − x) dx, k_y = (ϵ² B_L² / 16D) [ω1² + (cy ℏ s)²]. (C.27)

Le reste de l'argument est une suite de bornes, sans constantes :

- « These contractions cost at most O_L(N) after summing » (contractions quartiques non dominantes, v3 l. 5970–5971).
- « The squared cubic contribution therefore grows at most as O_L(N(1 + log N)² + (1 + log N)³). Only (C.27) contributes to
  the quadratic power of the cutoff. » (v3 l. 5976–5977 ; v2 l. 5468–5469).
- Signe : avec u = ψ(1 + cos λr)/λ, λ = Jπ/D, « the remaining term equals −(λ/2) ∫(Fϵ/v)v²ψ² dr + O(1), which is strictly
  negative for sufficiently large fixed J. The interference thus has the sign in (4.19c). » (v3 l. 5978–5985).

**Construction de la source** (v3 l. 5935–5940, p. 87), nécessaire à toute réplication de (R2) : source constante en angle ;
b = ∂r(∂r² + ω1²)ζ dans la seconde polarisation, « with ζ smooth and supported in (D/2, 3D/4) and ωn = πn/D », d'où b0 = b1 = 0 ;
τS(d) = (1 − d)² u′(d) « for smooth u supported in (δ/4, δ/2), 0 < δ < D/4 » ; « A second smooth term rises from zero to
one for |d − (1 − ϵ)| < δ/2 and equals one thereafter. These profiles are held fixed throughout both limits. »

### 2.3 Ce qui est absent du texte

- Valeurs de N, de L : **absentes du texte** (seulement N → ∞, L fixé puis N, L → ∞ dans (4.18)).
- Valeurs de C0, C1, Cϵ, c, cb,τ,L, a1,L : **absentes du texte** (existence seulement).
- Valeurs ou formes explicites de ζ, u, ψ, δ, J (« large but fixed »), ϵ, GN, ℏ, A, ϱS, de la largeur de la fonction
  d'onde de coin et des largeurs angulaires (« We choose the widths of the angular density modes so that ⟨‖h‖²_{H⁴(S)}⟩ < ∞ »,
  v3 l. 5920) : **absentes du texte**.
- Forme explicite des sources quadratique, cubique et quartique au-delà de ce qui est cité au §2.2 : renvois à (A.43)–(A.48)
  et (C.20) ; la reconstruction complète de a2,N,L à partir du texte n'a **pas** été tentée dans ce brouillon (voir §3.1, étape 0).
- Toute valeur numérique, tout code, toute donnée pour C.4 ou (4.19) : **absents du texte** (la Figure 21 trace des lois de
  puissance normalisées hors C.4, voir §2.1).

## 3. Protocole de réplication proposé (proposition à valider par Xavier)

Comme l'article ne donne ni N ni valeurs, « réplication » signifie ici : **reconstruire, à partir du seul texte épinglé, une
évaluation numérique tronquée des quantités de C.4 et vérifier qu'elle suit les lois en N affirmées par l'article quand on
double N.** Le résultat portera sur *notre* reconstruction avec *nos* choix de paramètres, pas sur un calcul de l'auteur.

### 3.1 Étapes

**Étape 0 — audit de reconstructibilité (lecture, sans calcul).** Un agent lecteur dresse la liste de tous les objets
nécessaires pour écrire a2,N,L à N fini (sources de (A.43)–(A.48), noyau de Weyl (C.20), contractions de (C.27) et des
termes cubiques et quartiques), avec pour chacun : défini dans le texte (fichier + ligne) / choix libre / absent. Livrable :
une table versionnée avec ce pré-enregistrement. Si un objet nécessaire est absent et que son choix peut changer l'exposant
en N, le niveau P2 ci-dessous reçoit d'office le verdict « non concluant (sous-spécifié) », sans calcul.

**Niveau P1 — arithmétique et intégrales fermées de (C.27) (Tier A visé pour l'arithmétique, X pour les intégrales).**

- Σ_{n=1}^{N} n = N(N + 1)/2 et le rapport sous doublement Σ_{n≤2N} n / Σ_{n≤N} n = 2(2N + 1)/(N + 1), en rationnels exacts
  (`fractions.Fraction`), et, si Xavier le souhaite, comme théorème Lean (énoncé à geler à part).
- Fϵ(r) : forme close proposée par l'agent (dérivation à la main, **Tier C, non vérifiée**) pour 0 ≤ r ≤ 1 − ϵ :
  Fϵ(r) = −r − (1 − r) ln(1 − r) − r ln ϵ. À vérifier symboliquement (SymPy) puis contre `mpmath.quad` à la précision fixée.
- Ce niveau est un contrôle de l'outillage, pas une réplication : il ne fait que recompter la somme que l'article écrit.

**Niveau P2 — coefficient à deux boucles a2,N,L dans un modèle tronqué reconstruit (Tier X).** Seulement si l'étape 0 le
permet. Modes de Fourier radiaux 0 ≤ n ≤ N, harmoniques ℓ ≤ L, état gaussien de variances (Δqn)² = 1/(2sn), source et
profils du §2.2 avec les choix du §3.2 ; contractions de Wick explicites à l'ordre 1/s², séparées en trois parties
enregistrées séparément : (i) contraction dominante (C.27), (ii) autres contractions quartiques, (iii) source cubique.
Grandeur comparée : a2,N,L, et l'exposant local p̂(N) = log₂(a2,2N,L / a2,N,L).

**Niveau P3 — borne (C.26) (Tier X), proposé « non exécuté » en v1.** Tester (C.26) demande la norme de
[Q(Πb,τ,N,L) − Π̂b,N,L]χ, avec quantification de Weyl d'une source non polynomiale (τ(dy(v)), Ξy). Ce n'est pas faisable
exactement, et la borne n'a pas de constantes : un calcul ne pourrait tester que la forme fonctionnelle (ajustement de
log‖·‖² contre N log N), après une réduction du modèle qui serait elle-même un choix de l'agent. **Recommandation : hors
périmètre de `prereg-wp6-v1`**, à reprendre dans un pré-enregistrement séparé si Xavier le demande.

### 3.2 Paramètres (proposition à valider par Xavier)

| paramètre | valeur proposée | raison |
|---|---|---|
| version de référence | v3 (v2 identique au fond pour C.4) | §1 |
| L | L = 2 (principal), L = 0 (secondaire) ; **fixé pendant tout le doublement** | (4.19c) est o_L(N²) à L fixé ; L intervient par B_L² |
| grille en N | N ∈ {32, 64, 128, 256, 512, 1024}, triplet principal (N, 2N, 4N) = (256, 512, 1024) | l'article ne donne pas de N (§2.3) ; voir la règle de régime asymptotique au §4.4 |
| ϵ | 1/4 | choix libre, 0 < ϵ < 1 ; D = 3/8 |
| δ | D/8 | contrainte 0 < δ < D/4 (v3 l. 5938) |
| ζ, u, ψ | fonctions plateau C^∞ standard (exp(−1/(1 − t²)) recentrée), supports exactement ceux du texte | le texte n'impose que régularité et support |
| J | J ∈ {8, 16} | « large but fixed » (l. 5978) ; deux valeurs pour voir si le signe dépend de J |
| s | traitement symbolique de l'ordre 1/s² (coefficient extrait exactement), pas de valeur de s | (4.19a) est un développement en 1/s |
| GN, ℏ, A, ϱS | unités ℏ = 1 ; A et ϱS : valeurs à fixer au gel (proposition : ϱS = 1, A = 4π, à condition que l'étape 0 confirme la relation entre A et ϱS dans le texte) | le texte ne fixe rien. Calcul d'agent (Tier C, à vérifier) : avec cy = 16πGN/(ϵ²ϱS²) (l. 5879) et s = A/(4GNℏ) (l. 2065), cy ℏ s = 4πA/(ϵ²ϱS²), donc GN s'élimine de k_y et a2,N,L dépend de A et ϱS |

### 3.3 Arithmétique et logiciel

- Python 3.10 (`~/venv`, Python 3.10.12, mpmath 1.3.0 relevés le 2026-12-06 ; versions à figer dans le commit d'exécution).
- Rationnels exacts (`fractions.Fraction`) pour toutes les sommes sur les modes à coefficients rationnels (niveau P1 et
  parties rationnelles de P2).
- `mpmath` à `mp.dps = 50` pour les intégrales (Fϵ, coefficients des profils, intégrales de recouvrement sin/cos) ;
  **contrôle de précision** : chaque valeur de a2,N,L recalculée à `mp.dps = 100` ; écart relatif > 10⁻²⁰ ⇒ la valeur à ce N
  est rejetée.
- Flottants double précision (NumPy) autorisés seulement comme recoupement à N ≤ 256, jamais comme valeur rapportée.
- **CPU seulement, pas de GPU** (règle de cette session ; en particulier ne pas toucher à la T4), pas de ressource GCP
  payante. Machine locale, 8 cœurs (`nproc` le 2026-12-06).

### 3.4 Coût estimé (Tier C, estimation d'ordre de grandeur, non mesurée)

- P1 : négligeable (secondes).
- P2 : les contractions cubiques font intervenir des sommes doubles sur (m, k) et une somme sur les modes dérivés, soit
  jusqu'à O(N³) termes, chacun avec une intégrale de recouvrement précalculable. À N = 1024 cela fait de l'ordre de 10⁹ termes
  en mpmath, ce qui est trop lent sans précalcul et vectorisation ; en précalculant les intégrales de recouvrement en forme
  close (produits de sinus et cosinus sur des polynômes), le coût dominant devient O(N²) à O(N³) multiplications en
  précision étendue. **Plafond proposé : 24 heures CPU au total** ; si l'estimation faite après l'étape 0 dépasse ce plafond
  à N = 1024, le triplet principal descend à (128, 256, 512), décision consignée avant toute exécution.

### 3.5 Contrôles (un positif, un négatif, règle du rapport §0)

- **Contrôle positif** : remplacer la contraction par un poids planté exactement égal à n (resp. n²) ; le pipeline doit
  rendre N(N + 1)/2 exactement en rationnels et p̂ → 2 (resp. 3) aux tolérances du §4.
- **Contrôle négatif** : supprimer seulement la contraction (C.27) qui multiplie τS′ dans la source quartique, en gardant
  la source quadratique (mettre u ≡ 0 tuerait aussi la source quadratique, donc a2 ≡ 0 et p̂ = log₂(0/0) indéfini). Le texte
  dit que le terme en N² vient de cette contraction (v3 l. 5965–5967 et 5977) ; attendu : |a2,N,L|/N² → 0 le long de la
  grille (décroissance monotone sur les trois derniers doublements), et non une valeur de p̂. Second contrôle négatif :
  poids planté 1/n (croissance en log N), p̂ doit tendre vers 0.
- Si un contrôle échoue, aucun résultat P2 n'est rapporté ; verdict « non concluant (outillage) ».

## 4. Issues pré-enregistrées (proposition à valider par Xavier)

Notations : p̂k = log₂(a2,2N_k,L / a2,N_k,L) pour les doublements successifs de la grille ; Δp̂ = |p̂ dernier − p̂ avant-dernier|.

### 4.1 Critères candidats

**(A) Exposant.** Succès si, sur les deux derniers doublements du triplet principal, |p̂ − 2| ≤ 0,10 et Δp̂ ≤ 0,05. Échec si
|p̂ − 2| ≥ 0,30 avec Δp̂ ≤ 0,05 (exposant stable et différent de 2). Entre les deux : non concluant.

**(B) Signe.** Succès si a2,N,L < 0 pour tous les N du triplet principal et les deux valeurs de J. Échec si a2,N,L > 0 pour
tous les N du triplet principal à J = 16. Signes mélangés : non concluant (le texte n'affirme le signe que pour J assez
grand).

**(C) Dominance de (C.27).** Succès si |1 − a2^{(i)}/a2| ≤ 0,10 à 4N et décroît le long de la grille, où a2^{(i)} est la
seule contraction (C.27) ; échec si ce rapport s'éloigne de 1 de plus de 0,30 et ne décroît pas. Teste la phrase « Only
(C.27) contributes to the quadratic power of the cutoff » (v3 l. 5977).

**(D) Rapport exact.** a2,2N,L / a2,N,L comparé à 2(2N + 1)/(N + 1) à 5 % près. **Non recommandé** : il suppose que le
terme sous-dominant est exactement celui de Σn, ce que l'article n'affirme pas (il écrit seulement o_L(N²)) ; un échec de (D)
ne contredirait donc pas l'article.

### 4.2 Recommandation

**Recommandé : (A) et (B) conjointement comme critère principal, (C) comme diagnostic secondaire, (D) écarté.**

- (A) + (B) testent exactement ce qu'affirme (4.19c), a2,N,L = −c N² + o_L(N²) avec c > 0, et rien de plus.
- (C) teste une étape interne de la preuve ; un échec de (C) avec succès de (A) + (B) serait un résultat intéressant mais ne
  contredirait pas l'énoncé (4.19c) ; il est rapporté, pas utilisé pour le verdict principal.
- Les seuils 0,10 / 0,30 sont des propositions : à N = 1024, la borne sous-dominante N(1 + log N)² n'est pas négligeable
  devant N² si sa constante est d'ordre 1 (estimation de l'agent, Tier C). C'est pourquoi le critère exige aussi la
  stabilité Δp̂, et pourquoi la zone intermédiaire mène à « non concluant » plutôt qu'à « échec ».

### 4.3 Verdicts possibles

- **SUCCÈS (réplication interne)** : (A) et (B) satisfaits, contrôles passés.
- **ÉCHEC** : (A) ou (B) en échec selon les définitions ci-dessus, contrôles passés, précision validée.
- **NON CONCLUANT**, avec motif obligatoire parmi :
  (a) *sous-spécifié* : l'étape 0 montre qu'un objet nécessaire est absent du texte et que son choix peut changer l'exposant ;
  (b) *non asymptotique* : §4.4 ;
  (c) *budget* : plafond CPU atteint avant le triplet principal ;
  (d) *précision* : écart entre `dps = 50` et `dps = 100` au-delà du seuil du §3.3 ;
  (e) *outillage* : un contrôle du §3.5 échoue ;
  (f) *zone intermédiaire* de (A) ou signes mélangés en (B).
- **NON COMPARABLE** : si l'étape 0 montre que la quantité calculable n'est pas a2,N,L au sens de (4.19) (autre
  normalisation, autre ordre des limites que « GN d'abord, puis N → ∞ », v3 l. 2068–2069).

### 4.4 Règle de régime asymptotique (sur le modèle de la règle d'arrêt du point 8 du rapport)

Si, sur la grille exécutée, p̂ n'est pas monotone sur les trois derniers doublements, ou si Δp̂ > 0,05 au dernier doublement,
la plage atteinte n'est pas déclarée asymptotique : verdict « non concluant (non asymptotique) », sans extrapolation et sans
ajustement d'un terme sous-dominant choisi après coup.

## 5. Règle d'arrêt, ce qui sera commité, tag

**Règle d'arrêt.**

1. Exécuter dans l'ordre : contrôles (§3.5), P1, puis P2 par N croissant.
2. S'arrêter dès que : le triplet principal plus le doublement précédent sont calculés ; ou le plafond CPU est atteint ; ou
   deux échecs de précision consécutifs se produisent ; ou un contrôle échoue.
3. Aucun changement de critère, de seuil, de grille ou de paramètre après le premier calcul P2. Tout changement passe par un
   nouveau pré-enregistrement (`prereg-wp6-v2`), et les résultats sous v1 restent rapportés.
4. Aucun calcul exploratoire en P2 avant le tag, y compris « pour voir ».

**Ce qui sera commité (au moment de l'exécution, pas maintenant).** Répertoire proposé `experiments/wp6_c4/` :

- `config.json` : tous les choix du §3.2, la version de référence et le sha256 du PDF ;
- le code, avec son sha256 consigné dans le fichier de résultats, et le SHA du commit portant le tag ;
- `seed` : aucune partie aléatoire n'est prévue ; `seed = 0` fixé tout de même pour d'éventuels vecteurs de test ;
- `results.json` : pour chaque N, a2,N,L et ses parties (i), (ii), (iii) en chaînes mpmath aux deux précisions, p̂, temps CPU,
  résultats des contrôles ;
- `ENV.txt` : versions de Python, mpmath, SymPy, NumPy, `nproc`, date ;
- la table d'audit de l'étape 0 ;
- un rapport de verdict qui cite ce document gelé et le tag.

**Tag proposé : `prereg-wp6-v1`** (annoté), posé sur le commit qui fait passer ce document au statut GELÉ après approbation
de Xavier. **Non créé.** Aucun push, aucune PR dans le cadre de ce brouillon.

## 6. Ce que cette expérience ne prouve pas

- **Rien sur la gravité quantique.** Même un SUCCÈS établit seulement qu'une évaluation tronquée, construite par nous à
  partir du texte, suit la loi en N² de (4.19c). C'est la cohérence interne d'une estimation asymptotique (Tier X), pas une
  vérification de la construction de l'article (Hilbert space, état ω, entropie, coefficient logarithmique).
- **Rien sur la borne (C.26)** en v1 (niveau P3 non exécuté).
- **Rien sur le commentaire de Mogni** (arXiv 2611.40520, non épinglé, non lu) : la réplication ne tranche pas la dispute
  sur le résultat principal, et un succès ne doit pas être présenté comme une réponse à ce commentaire.
- **Pas une démonstration.** Un calcul à N ≤ 1024 ne prouve pas une limite N → ∞. Seul le niveau P1 (somme Σn) peut viser le
  Tier A, et il ne contient rien de physique.
- **Pas de réplication de l'auteur** : l'article ne publie ni code ni valeurs ; nos choix (§3.2) peuvent différer de ceux qu'il
  avait en tête.
- **Un ÉCHEC ne réfute pas l'article** à lui seul : il peut venir de notre reconstruction (étape 0) ; il serait rapporté
  comme « notre reconstruction ne reproduit pas (4.19c) », puis soumis à Xavier avant toute restitution (WP7).

Tiers des affirmations de ce document :

| affirmation | tier |
|---|---|
| contenu et numéros de ligne de C.4, (4.19), (C.26), (C.27) dans les `.txt` épinglés | L |
| transcription propre des équations depuis le PDF v3 | C (lecture d'agent, à relire) |
| C.4 absente en v1 ; v2 et v3 identiques au fond | C (diff et recherche d'agent sur Tier L) |
| C.4 ne contient aucune valeur numérique | C (recherche d'agent sur Tier L) |
| forme close de Fϵ(r) | C (dérivation non vérifiée) |
| estimations de coût et de régime asymptotique | C |
| résultats futurs de P1 (somme Σn) | A visé |
| résultats futurs de P2 | X |
| tout lien avec la physique de l'article ou avec le commentaire de Mogni | aucun établi |

---
Generated-by: Claude (Opus 5.5, claude-opus-5-5), 2026-12-06 | Verified-by: aucun vérificateur indépendant ; lignes relues par
l'agent producteur sur les `.txt` v1/v2/v3 et les pp. 32, 86–88 du PDF v3 | Reviewed-by: Xavier (en attente)
