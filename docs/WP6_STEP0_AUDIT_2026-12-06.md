# WP6 — Audit de l'étape 0 : a₂,N,L est-il reconstructible à partir du texte épinglé ?

**Statut : audit de lecture, 6 décembre 2026. Aucune expérience numérique.** Seuls des contrôles symboliques exacts (SymPy)
ont été faits, pour le §4. Choix de Xavier transmis par le coordinateur : « Audit étape 0 seulement ». Ce document est
l'étape 0 du brouillon `docs/PREREG_WP6_DRAFT_2026-12-06.md` (§3.1), qui reste NON GELÉ. Aucun tag, aucun push.

Sources : `papers/foundations/2611_34924v3.txt` (numéros de ligne « l. » ci-dessous, sauf mention), `2611_34924v2.txt` pour
les correspondances, et le PDF v3 (sha256 `653b…466371`) pour les formules brouillées dans le `.txt`. L'annexe C.4 est
identique au fond en v2 et v3 (brouillon, §1) ; les principales ancres v2 sont données au §1.4. La lecture des passages et
leur classement sont un travail d'agent (Tier C) sur un texte Tier L.

## 0. Verdict

**Ce qui doit être lu en premier : tel que rédigé dans le brouillon, le test WP6 ne peut pas échouer.**

- **Signe.** Le signe négatif de a₂ n'est affirmé que « for sufficiently large fixed J » (l. 5985), sans seuil. Un a₂ > 0 à
  J = 8 ou 16 reste compatible avec l'article. Le critère (B) du brouillon n'a donc pas d'ÉCHEC atteignable.
- **Exposant.** (4.19c) dit « −cb,τ,L N² + o_L(N²) » (l. 2075) sans vitesse, et les bornes sous-dominantes n'ont pas de
  constantes (l. 5970–5977). Aucune grille finie ne certifie le régime asymptotique. Le critère (A) n'a donc pas non plus
  d'ÉCHEC atteignable.
- **Coefficient.** Par l. 5965–5967, le coefficient de N² est k_y fois la variation d'une somme à une boucle. Il dépend des
  choix libres listés au §1. Il n'existe aucune valeur de l'article à comparer.

**Verdict : « reconstructible sous choix arbitraires ».** La quantité a₂,N,L est définie par le texte une fois choisis les
éléments de la liste ci-dessous. Ce sont presque tous des familles sur lesquelles l'affirmation (4.19c) porte. Ce verdict
concerne la *définition* de a₂,N,L. Il ne veut pas dire que WP6 peut trancher l'affirmation de l'article : voir le paragraphe
précédent et la recommandation du §3.

Choix arbitraires nécessaires (tous « contraint mais pas fixé » ou « absent » au §1) :

1. ϵ ∈ (0, 1) ;
2. L, fixé pendant le doublement ;
3. ζ lisse de support (D/2, 3D/4) ;
4. u, ψ lisses de support (δ/4, δ/2), et δ ∈ (0, D/4) ;
5. J (« large but fixed », sans seuil) ;
6. la forme du second terme de τ près de d = 1 − ϵ ;
7. la largeur du mode constant (valeur de s(Δq₀)²) ;
8. la fonction d'onde de coin (largeurs des modes de h et des ξ_k, b_k, e_k, Y₀, R) ;
9. la normalisation de la base cos(πnr/D) et de sa duale ;
10. la composante de b dans la première polarisation (non dite ; zéro est le choix naturel) ;
11. A, ou de façon équivalente l'unité de longueur ;
12. les unités de G_N et ℏ (G_N s'élimine de k_y, §4).

**Application de la règle du §3.1 du brouillon.** La règle dit : « Si un objet nécessaire est absent et que son choix peut
changer l'exposant en N, le niveau P2 reçoit d'office le verdict « non concluant (sous-spécifié) » ».

- Seuil de J : absent. Mais J agit sur le *signe* garanti de c. L'exposant 2 ne tombe que si c(J) = 0 exactement, ce que le
  texte ne montre pas et qui n'est pas générique (lecture Tier C). La règle ne se déclenche pas sur J au sens strict, mais le
  critère (B) devient sans ÉCHEC possible.
- Fonction d'onde de coin et forme du second terme de τ : leur effet sur l'*exposant* est **non décidé** (§2.3). Si l'un des
  deux le change, la règle se déclenche et le verdict passe à « sous-spécifié → WP6 non concluant ».
- Aucun autre objet absent n'agit sur l'exposant d'après le texte.

## 1. Table des entrées nécessaires pour a₂,N,L

Légende : **F** = fixé par le texte ; **F-impl** = fixé implicitement (défini par le texte, non explicité ; dérivation à faire
par nous, Tier C) ; **C** = contraint mais pas fixé ; **Abs** = absent du texte ; **NR** = non requis pour a₂ (sert seulement
à la borne (C.26)).

### 1.1 Coupures, géométrie, constantes

| entrée | statut | texte (v3) |
|---|---|---|
| N, coupure radiale | F (définition) ; valeur Abs | « Fourier modes cos(πnr/D) on 0 ≤ r ≤ D = (1 − ϵ)/2 … with 0 ≤ n ≤ N » (l. 2044–2045) |
| L, coupure angulaire | F (définition) ; valeur Abs ; L fixé pendant N → ∞ | « 0 ≤ ℓ ≤ L and \|m\| ≤ ℓ » (l. 2045) ; « one loop pair sum is finite at fixed L » (l. 2068) ; o_L(N²) (l. 2075) |
| ordre des limites | F | « We expand the overlap in GN at finite N and then let N → ∞ » (l. 2068–2069) |
| ϵ | C : 0 < ϵ < 1 | « outer cuts at vj = ϵ, 0 < ϵ < 1 » (l. 5078) ; au §5, « fixed ϵ ≪ 1 » (l. 3599), hors C.4 |
| D, a, ω_n | F, fonctions de ϵ | D = (1 − ϵ)/2 (l. 2044, 5879) ; a = 1 − ϵ (l. 5078) ; ωn = πn/D (l. 5936) |
| base radiale | F à normalisation près | cos(πnr/D) (l. 2044) ; « dual mode bases » (l. 1844) ; **normalisation de la base et de sa duale : Abs**. Elle fixe le sens de (Δqn)² = 1/(2sn), à un facteur global près |
| base angulaire | F | « real spherical harmonics Yℓm(y) » (l. 2045) ; normalisation orthonormée sur S lue à partir de B_L² = (L + 1)²/(4π) (l. 5898) — inférence Tier C, voir §4 |
| ϵ₀, aire | F | « With ∫S ϵ0 = 4π » (l. 1084) ; « dA = ϱS² ϵ0 » (l. 2340) |
| s | F | « s = A/(4GNℏ) » (l. 2065) |
| A, G_N, ℏ | Abs (valeurs) | aucune valeur ; développement en 1/s à A fixé |
| ϱ_S | C : opérateur ; valeur de fond fixée par le centre de l'état | (A.48a) (l. 5160) avec h centré en 0 et ∫ϵ₀ = 4π donne ϱS² = A/(4π) au centre (Tier C ; même relation que « A = 4πb² … ϱS(y) = b », l. 2796). Fluctue à O(1) avec la fonction d'onde de coin (§1.2) |
| c_y | F en fonction de ϵ, G_N, ϱ_S | « cy = 16πGN/(ϵ²ϱS²) » (l. 5879) |
| k_y | F en fonction de ϵ, L, ω₁, c_y ℏ s | (C.27), l. 5961 ; c_y ℏ s = 4πA/(ϵ²ϱS²) (vérifié, §4) |
| B_L² | F | « BL² = (L + 1)²/(4π) » (l. 5898) |

### 1.2 État

| entrée | statut | texte (v3) |
|---|---|---|
| forme gaussienne, centres | F : gaussienne centrée | (4.9) (l. 1862) ; « the same centered Gaussian wavefunction \|ΩA⟩ » (l. 2042) |
| largeurs n > 0 | F | « (Δqn)² = 1/(2sn) for the Fourier modes n > 0 of either polarization » (l. 2065–2066) ; « the same Gaussian width for all ℓ, m » (l. 2045–2046) |
| largeur n = 0 | C : s(Δq₀)² fixé quand G_N varie ; valeur Abs | « we hold s(Δq0)² fixed as we vary GN » (l. 2066–2067) |
| fonction d'onde de coin (h, ξ_k) | C : gaussienne, « the same corner wavefunction throughout » (l. 2067) ; largeurs Abs | « The corner factors are Gaussian in the modes of h … and in … ξk » (l. 1854–1855) ; « We choose the widths of the angular density modes so that ⟨‖h‖²_{H⁴(S)}⟩ < ∞ » (l. 5920) |
| paramètres de carte de coin b_k, e_k, Y₀, R | C | « orthogonal in H³(S) and the bk > 0 to decrease polynomially … Σk bk²‖ek‖² < R² » (l. 5169–5170) ; valeurs Abs |

Note (Tier C) : la fonction d'onde de coin ne varie pas avec G_N (l. 2067). ϱ_S fluctue donc à O(1) quand s → ∞ et entre dans
c_y, donc dans k_y et dans la reconstruction de z à partir de P. Elle change très probablement la *valeur* de c. Son effet sur
l'*exposant* est non décidé.

### 1.3 Champs, source, observable

| entrée | statut | texte (v3) |
|---|---|---|
| métrique conforme, coordonnées z¹, z² | F | (4.15a), (4.15c) gαβ = diag(1, exp(2z¹)) (l. 1993–1999) |
| action et équation du triangle | F | (A.43) (l. 5087), (A.44) (l. 5093) |
| données canoniques (Q, P) | F | (A.45b) (l. 5108) ; symétrie r ↦ a − r (l. 5147) |
| inversion (Q, P) ↦ z (profil) | F-impl | existence et régularité argumentées (l. 5123–5145) ; **développement perturbatif explicite jusqu'à l'ordre requis (cubique) : Abs**. C'est l'essentiel du travail de reconstruction |
| (A.46)–(A.47) | NR | bornes utilisées pour (C.25)–(C.26) |
| (A.48) | F (forme) ; paramètres C | voir §1.2 |
| transport de la polarisation H_b | F | (C.24a) (l. 5856) ; Hb(v, y) = Hr(1 − v, 0, y) (l. 5866) |
| Π_b | F | (4.17b) (l. 2020) ; (C.24c) (l. 5871) |
| d_y(v), Ξ_y | F | (4.17c) (l. 2028) ; (3.26c) (l. 1065) ; opérateur (4.16) (l. 2005) |
| Π_{b,τ} | F étant donné τ | (4.17d) (l. 2036) |
| ordre des opérateurs | F | « use Weyl ordering wherever the smeared products are defined » (l. 1985) ; « We Weyl order the entire source, including its affine support, before evaluating the norm on the Gaussian » (l. 5896). Lecture Tier C : l. 5896 gouverne la source de C.4. À l'ordre de (C.27), produit de deux champs, (4.16) et l'ordre de Weyl coïncident. Cet ordre est porteur : (C.27) est une auto-contraction ⟨d⁽²⁾⟩, qu'un ordre normal annulerait |
| profil b | C | « take the source constant in angle and choose b = ∂r(∂r² + ω1²)ζ in the second polarization, with ζ smooth and supported in (D/2, 3D/4) » (l. 5935–5936) |
| b, première polarisation | Abs | non dit (zéro est la lecture naturelle, Tier C) |
| τ près de S | C | « τS(d) = (1 − d)²u′(d) for smooth u supported in (δ/4, δ/2), 0 < δ < D/4 » (l. 5938) ; exigence générale (l. 2031–2032) |
| τ près de d = 1 − ϵ | C ; forme Abs ; effet sur a₂ non décidé | « A second smooth term rises from zero to one for \|d − (1 − ϵ)\| < δ/2 and equals one thereafter » (l. 5938–5939) |
| u pour le signe, ψ, λ, J | C ; **seuil de J : Abs** | « u = ψ(1 + cos λr)/λ with ψ ≥ 0 smooth of the stated support and λ = Jπ/D large but fixed » (l. 5978–5979) ; « strictly negative for sufficiently large fixed J » (l. 5985) |
| R_{N,L} | F | norme au carré divisée par Σj \|bj\|²(Δpj)² (l. 2063–2065) |
| a₁,N,L, a₂,N,L | F (définition) | (4.19a) (l. 2071) |
| source quadratique | F | « (8πGN)⁻¹ ∫S (M¹V² − M²V¹) dAS, where V^α = ∫ τS(r) ∂r z^{α(1)}(1 − r) dr », M^α = ∫₀^D b Q^α dr (l. 5943–5944) |
| d⁽²⁾ et sa contraction | F | (C.27) et la ligne qui le précède (l. 5954–5961) ; « Indeed the leading derivative is ϵ[Q′ + cyP]/[2(1 − x)] » (l. 5964) |
| sources cubique et quartique complètes | F-impl ; **expressions explicites Abs** | décrites seulement par leurs bornes (l. 5968–5977) |
| « positive multiples » de l'argument de signe | Abs | « positive multiples of ⟨hS, \|∂r\|hS⟩ » (l. 5979–5980) |
| constantes de O_L(N/s), O_L(N), O(1), o_L(N²) | Abs | l. 5961, 5971, 5977, 5984, 2075 |
| noyau de Weyl (C.20) | NR | sert à la preuve de (C.26) (l. 5899) |

### 1.4 Correspondances v2 (mêmes passages)

l. 2065 → v2 l. 2066 ; l. 2067 → v2 l. 2068 ; l. 1985 → v2 l. 1986 ; l. 5078 → v2 l. 4557 ; l. 5147 → v2 l. 4622 ;
l. 5169 → v2 l. 4643 ; l. 5879 → v2 l. 5369 ; l. 5896 → v2 l. 5386 ; l. 5920 → v2 l. 5410 ; l. 5936 → v2 l. 5425 ;
l. 5938 → v2 l. 5427 ; l. 5944 → v2 l. 5433 ; l. 5964 → v2 l. 5456 ; l. 5965 → v2 l. 5457 ; l. 5977 → v2 l. 5469 ;
l. 5985 → v2 l. 5477.

## 2. L'affirmation de l'article peut-elle être testée sans choisir les entrées libres ?

### 2.1 Non pour la valeur, oui pour la forme, mais sans issue d'échec

- (4.19c) affirme l'existence de cb,τ,L > 0 « for the wave packet b and function τ of Appendix C.4 » (l. 2067–2068). Ce sont
  des familles : toute instance admissible (ζ, u, ψ, δ, ϵ, L dans leurs contraintes) est un cas légitime de l'affirmation.
  Choisir une instance ne trahit donc pas l'article, **sauf pour J**, dont le seuil manque.
- Le coefficient lui-même dépend des choix. Lecture Tier C de l. 5965–5967 : « Pairing with the quadratic source therefore
  yields the variation of the one loop sum under τS ↦ τS + ky Fϵ τS′ Σ_{n=1}^N n/s ». Le terme en N² vaut donc
  k_y × (variation de la somme à une boucle dans la direction Fϵ τS′) × N(N + 1)/2. Le premier facteur dépend de ϵ, L et ϱ_S
  (donc de la fonction d'onde de coin). Le second dépend de u, ψ, J, ζ.
- Le texte ne fixe aucun régime ni limite qui rendrait le coefficient universel. La seule limite fixée est l'ordre « G_N
  d'abord, puis N → ∞ » (l. 2068–2069), à L fixé.

### 2.2 Ce qui serait testable sans ajustement

Le texte isole le terme en N² comme le coefficient d'une somme explicite, Σn, qui multiplie une quantité indépendante de N
(l. 5961, 5966–5967). Une reconstruction exacte pourrait donc *extraire* ce coefficient symboliquement, au lieu de l'estimer
par un ajustement sous doublement de N. Pour des choix donnés, elle dirait si c = 0, c > 0 ou c < 0. Ce n'est pas le test
« sous doublement de N » de la demande. C'est une reformulation, à décider par Xavier (§3).

### 2.3 Points non décidés

1. **Effet de la fonction d'onde de coin sur l'exposant** : non décidé. Sur la valeur de c : très probable (§1.2).
2. **Effet de la forme du second terme de τ** (près de d = 1 − ϵ) : non décidé. Le texte dit que la polarisation transportée
   s'annule près des deux bouts sur la solution sans cisaillement (l. 5936–5937), ce qui suggère un effet nul à l'ordre
   linéaire, sans le montrer aux ordres suivants.
3. **Taille de la dérivation F-impl** (inversion perturbative de (A.44) à l'ordre cubique, développement de τ(d̂_y) ordonné à
   la Weyl, contractions de Wick à l'ordre 1/s² avec les modes de coin à O(1)) : non estimée. Elle n'est pas dans le texte et
   produirait un résultat Tier C, puis X au calcul.
4. **Ordre des opérateurs** : tranché par l. 5896 dans notre lecture. Au-delà de l'ordre de (C.27), la compatibilité de cette
   règle avec la forme (4.16) n'a pas été vérifiée (Tier C).

## 3. Recommandation à Xavier (Tier C)

Les critères (A) et (B) du brouillon n'ont pas d'ÉCHEC atteignable (§0). Un calcul WP6 « sous doublement de N » ne pourrait
donc rendre que « compatible » ou « non concluant », quel que soit le résultat. Le brouillon n'est pas modifié ici (§4 du
brouillon inchangé). Options, à trancher par Xavier :

1. **Clore WP6** sous la forme « non falsifiable numériquement en l'état du texte (pas de seuil pour J, pas de vitesse pour
   o_L(N²)) », avec ce document comme livrable.
2. **Reformuler WP6** en extraction exacte du coefficient de Σn (§2.2), pour des choix gelés, y compris plusieurs J.
   Nouveau pré-enregistrement. La dérivation F-impl (§2.3, point 3) en est le coût principal.
3. **Demander à l'auteur** (dans le cadre de WP7) un seuil pour J, ou une forme explicite de la somme à une boucle.

Recommandation : 1, en gardant 2 comme option si Xavier veut un résultat positif sur une instance. Raison : sans seuil pour J
ni vitesse pour o_L(N²), aucun calcul à N fini ne peut contredire (4.19c). Le coût de 2 est dominé par une dérivation que le
texte ne fournit pas.

## 4. Contrôles symboliques des deux dérivations Tier C du brouillon

Script : `docs/WP6_STEP0_SYMPY_CHECKS_2026-12-06.py` (sha256 `bd692080ca61f929fe820f10f775a4b9e0988f6c4abc5d0883dd8f0c30facdef`),
exécuté depuis ce chemin avec `nice -n 19 ~/venv/bin/python -I`, Python 3.10.12, SymPy 1.14.0. Calcul symbolique exact,
aucune évaluation flottante. Toutes les sorties attendues à 0 valent 0.

1. **Fϵ(r) = −r − (1 − r) ln(1 − r) − r ln ϵ, pour 0 ≤ r ≤ 1 − ϵ : vérifié.** La définition (C.27) est Fϵ(r) =
   ∫₀^{1−ϵ} min(r, x)/(1 − x) dx, coupée en x = r.
   - L'intégration directe par SymPy laisse une différence contenant log(r − 1). Sur la branche principale, log(r − 1) =
     log(1 − r) + iπ pour 0 < r < 1. Après cette substitution, la différence vaut 0.
   - Contrôle indépendant de la branche : la forme close vaut 0 en r = 0, et sa dérivée en r est égale à la dérivée (règle de
     Leibniz, calculée par SymPy sur les intégrales non évaluées) de l'intégrale de définition, ln(1 − r) − ln ϵ. Les deux
     différences valent 0. Les deux fonctions coïncident donc sur [0, 1 − ϵ].
2. **c_y ℏ s = 4πA/(ϵ²ϱS²) : vérifié exactement**, avec c_y = 16πG_N/(ϵ²ϱS²) (l. 5879) et s = A/(4G_Nℏ) (l. 2065). G_N et ℏ
   s'éliminent. Au centre de l'état (h = 0, ϱS² = A/(4π)), on obtient 16π²/ϵ². Cette valeur n'est pas générale : ϱ_S fluctue
   avec la fonction d'onde de coin. Le choix du brouillon (A = 4π, ϱS = 1) est cohérent avec h = 0.
3. Contrôles annexes, tous à 0 :
   - Σ_{ℓ=0}^{L} (2ℓ + 1)/(4π) = (L + 1)²/(4π), ce qui reproduit B_L² **en supposant** le théorème d'addition
     Σm Yℓm(y)² = (2ℓ + 1)/(4π), non vérifié ici ;
   - Σ_{n=1}^{N} n = N(N + 1)/2 ;
   - ∫_{ℝ²} (1 + e^{2Q}|u|²)⁻² d²u = π e^{−2Q}, en coordonnées polaires (l. 5903).

Ces contrôles portent sur des identités. Ils ne disent rien de la reconstruction de a₂ ni de la physique de l'article.

## 5. Ce que cet audit ne prouve pas

- Rien sur la gravité quantique ni sur la validité de (4.19c) ou de (C.26).
- Rien sur le commentaire de Mogni (arXiv 2611.40520), toujours non épinglé et non lu.
- Le classement « fixé / contraint / absent » est une lecture d'agent (Tier C). Il peut manquer une définition placée
  ailleurs dans l'article (115 pages en v3) ; les recherches ont porté sur §3.2, §4.3–4.4, A.4 et C.4.
- Le mémo « Chandrasekaran × SocrateAI » n'est toujours dans aucun dépôt : on ignore s'il visait la même quantité.

---
Generated-by: Claude (Opus 5.5, claude-opus-5-5), 2026-12-06 | Verified-by: contrôles SymPy du §4 (exacts, même agent) ; aucun
vérificateur indépendant pour la lecture | Reviewed-by: Xavier (en attente)
