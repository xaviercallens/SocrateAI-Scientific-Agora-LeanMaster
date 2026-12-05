# Extraits : Saha–Sen–Shanmugapriya (arXiv 2605.30417) et Sen (arXiv 2606.17149)

Agent Lecteur, plan de travail `docs/RAPPORT_CLAUDE_CODE_2026-12.md`, §1.2, §2 point 8a, §3. Rédigé le 2026-12-05.
Statut : extraits de littérature (Tier L pour les citations verbatim) et lectures d'agent (Tier C, signalées comme
telles). Ce document ne conclut rien sur la physique, n'ajuste rien et ne décide pas si le point 8 est débloqué.

## 0. Sources épinglées

| Fichier | arXiv | Version | Date de la version | Pages | sha256 (PDF) | sha256 (.txt) |
|---|---|---|---|---|---|---|
| `2605_30417.pdf` / `.txt` | 2605.30417 | v1 | Thu, 28 May 2026 18:00:02 UTC (22 KB) | 25 | `a1d4e5f77ac859681f81d9018bfcf7848daea493ad7eaed218547d535d433557` | `8e9e39ba58e385ae252f4969beb153105b23d6e0c06e94c4100a806bc7a920e0` |
| `2606_17149.pdf` / `.txt` | 2606.17149 | v1 | Mon, 15 Jun 2026 18:00:03 UTC (22 KB) | 24 | `1d88929371bb342f9299318f73b84d23edd35ac2cf598c93a68640ee1a117c81` | `cd040c409a65935ca86295c2c17ce0a31756079ab6c4dd315a5287b92247491c` |

- Historique des versions lu sur les pages `https://arxiv.org/abs/2605.30417` et `https://arxiv.org/abs/2606.17149`
  le 2026-12-05 : une seule version (v1) pour chacun ; PDF téléchargés depuis `https://arxiv.org/pdf/<id>v1`.
- Auteurs (méta `citation_author`) : « Saha, Muktajyoti », « Sen, Ashoke », « Shanmugapriya, P. » ; « Sen, Ashoke ».
- `.txt` produits par `pdftotext -layout`. Les numéros de ligne cités sont ceux de ces `.txt`. Les numéros de page
  sont ceux de la pagination imprimée, qui coïncide avec l'index des sauts de page des `.txt` (la page de titre
  est la page 1). Le PDF fait foi.
- Abréviations : **SSS** = 2605.30417 ; **Sen26** = 2606.17149 ; **Sen07** = arXiv 0708.1270 (`0708_1270.txt`,
  déjà épinglé) ; **DMZ** = arXiv 1208.4074 (`1208_4074.txt`, déjà épinglé) ; **ch40** =
  `papers/book/chapters/ch40_dyons.tex`.
- Avertissement de mise en page : presque toutes les équations affichées sont empilées en 2D par `pdftotext`
  (fractions coupées sur deux lignes, racine carrée perdue, `Q2` pour Q²). Chaque formule ci-dessous est donnée
  d'abord en verbatim `.txt`, puis en **lecture Tier C**, contrôlée contre l'image de la page rendue
  (`pdftoppm -r 110`) ; la lecture n'est pas une citation.

## (a) La formule du terme en log du rapport des charges

### (a.1) Résumé des résultats, éq. (1.1), p. 3

`2605_30417.txt`, ll. 94–105 (p. 3), verbatim :

```text
  94     We now summarize the main results. Let us denote by λQ and λP the scales of the electric
  95  and magnetic charges carried by the black hole. Then we find that both the macroscopic and
  96  the microscopic analysis give the following logarithmic correction to the black hole entropy:
  97                                                         r+2    λQ
  98                           N = 4 theories :          −       ln    ,
  99                                                          2     λP
 100                                                                               λQ
 101                            N = 8 theory :           −8 ln λP − 4 ln              ,           (1.1)
 102                                                                               λP
 103  where, for the N = 4 theories, r denotes the total number of matter multiplets in the theory.
 104  For the N = 8 theory, the spectrum and interaction are completely fixed by supersymmetry
 105  in the low energy limit.
```

Lecture (Tier C, contrôlée sur l'image de la p. 3) :

- N = 4 : `−((r + 2)/2) · ln(λ_Q/λ_P)`
- N = 8 : `−8 ln λ_P − 4 ln(λ_Q/λ_P)`

où λ_Q, λ_P sont « the scales of the electric and magnetic charges » (l. 94–95), et r « the total number of matter
multiplets » pour N = 4 (l. 103).

### (a.2) Résultat final de la section 4, éq. (4.2)–(4.3), p. 18

`2605_30417.txt`, ll. 754–767 (p. 18), verbatim :

```text
 754  the integration range of the zero modes of Bµν will be of order unity. This in turn means that
 755  the integration range of the zero modes of bµν is of order gs−1 and the integration over the two
 756  zero modes produces a factor of gs−2 ∼ λQ /λP . This gives an extra logarithmic correction to
 757  the entropy of the form
 758                                                λQ
 759                                             ln    .                                       (4.2)
 760                                                λP
 761  Adding this to (3.29) and (3.38) we get the final results for the logarithmic terms in N = 4
 762  and N = 8 theories:
 763                                               r + 2 λQ
 764                SBP S (P, Q) = Sclassical −         ln    ,       for N = 4 theories,
 765                                                 2     λP
 766                                                              λQ
 767                SBP S (P, Q) = Sclassical − 8 ln λP − 4 ln       ,      for N = 8 theory .            (4.3)
```

Lecture (Tier C, contrôlée sur l'image de la p. 18) :

- (4.2) : `ln(λ_Q/λ_P)` (contribution des deux modes zéro de la 2-forme de Kalb–Ramond)
- (4.3), N = 4 : `S_BPS(P, Q) = S_classical − ((r + 2)/2) ln(λ_Q/λ_P)`
- (4.3), N = 8 : `S_BPS(P, Q) = S_classical − 8 ln λ_P − 4 ln(λ_Q/λ_P)`

Puis, p. 19 :

`2605_30417.txt`, ll. 779–779 (p. 19), verbatim :

```text
 779  This agrees with the microscopic results given in (2.4), (2.5) and (2.6).
```

### (a.3) Paramétrisation et valeurs microscopiques, éq. (2.3)–(2.6), pp. 5–6

`2605_30417.txt`, ll. 169–207 (pp. 5–6), verbatim :

```text
 169     Logarithmic corrections to the entropy have been computed from path integral over massless
 170  fields in the near horizon AdS2 × S 2 geometry [15–17] as well as the full geometry [3, 4]. The
 171  computation was done in the limit when Q and P are both large. In this limit the size of the
 172  black hole scales as the charge and a logarithm of the size a of the black hole can be translated
 173  to a logarithm of the charge. Computations based on the near horizon AdS2 × S 2 geometry
 174  and the full geometry agree, and the result for the logarithmic correction is:
 175  
 176                                 N = 4 theories :             0,
 177                                  N = 8 theory :              −8 ln a .                       (2.3)
 178  
 179  Both the leading contribution (2.1) and the logarithmic correction (2.3) agree with the results
 180  of microscopic counting [5, 6, 8–11, 14–16, 18].
 181     In this paper we shall consider a situation where the electric charges are much larger than
 182  the magnetic charges even though both charges are large. Let us denote by λQ and λP the
 183  scales of the electric and the magnetic charges. In this case we expect that there should also be
 184  corrections to the entropy proportional to ln(λQ /λP ). Let us parametrize the net logarithmic
 185  corrections to the entropy in these two theories as
 186                                                              λQ
 187                          N = 4 theories :            cH ln      ,
 188                                                              λP
 189                                                                          λQ
 190                           N = 8 theory :             −8 ln λP + cII ln      ,                (2.4)
 191                                                                          λP
 192  so as to be consistent with (2.3) when both λP and λQ are of order a. Our goal will be to
 193  compute the coefficients cH and cII .
 194  
 195                                                  5
 196      The microscopic results for these ratios are known. In the N = 4 theories, the result
 197  is [5, 6, 10, 11, 14]2
 198                                                  r+2
 199                                          cH = −         .                                  (2.5)
 200                                                    2
 201  On the other hand in N = 8 theory, the full U-duality group forces the entropy to be a function
 202     p
 203  of Q2 P 2 − (Q.P )2 , i.e. of the combination λQ λP . Hence it follows from (2.4) that
 204  
 205                                                        cII = −4 .                                           (2.6)
 206  
 207  This also agrees with the result of microscopic counting [18].
```

Lecture (Tier C, contrôlée sur les images des pp. 5–6) :

- (2.3) : N = 4 : `0` ; N = 8 : `−8 ln a` (limite où Q et P sont grands du même ordre).
- (2.4) : N = 4 : `c_H ln(λ_Q/λ_P)` ; N = 8 : `−8 ln λ_P + c_II ln(λ_Q/λ_P)`.
- (2.5) : `c_H = −(r + 2)/2` (résultat microscopique, réf. [5, 6, 10, 11, 14]).
- (2.6) : `c_II = −4`.

La note 2 (p. 6) qui accompagne (2.5) :

`2605_30417.txt`, ll. 234–238 (p. 6), verbatim :

```text
 234     2
 235       This can be seen, e.g. from equation (3.1.25), (3.1.40) and (3.1.49) of [14] after accounting for the fact
 236  that r in this paper is r − 6 of [14]. For the heterotic string compactifications there is also a term linear in
 237  λQ , but this can be attributed to string tree level four derivative correction to the effective action. See e.g.
 238  eqs.(3.1.50)-(3.1.53) of [14] for a review.
```

### (a.4) Étapes intermédiaires (pour suivre l'écart « de 1 » corrigé en section 4)

Résultat avant passage de l'axion à la 2-forme, N = 4, éq. (3.29), p. 15 :

`2605_30417.txt`, ll. 597–608 (p. 15), verbatim :

```text
 597       Substituting (3.26) and (3.28) into (3.11) we get
 598  
 599            SBP S (P, Q) = βMBP S (P, Q) − ν.Q + ln Zclassical
 600                                      5         5              3 λP   r + 6 λQ
 601                         + 3 ln L − ln λP + ln λQ − 3 ln L + ln     −      ln
 602                                      2         2              2 λQ     2     λP
 603                                        r + 4 λQ
 604                         = Sclassical −      ln    ,                                         (3.29)
 605                                          2     λP
 606  where Sclassical is the classical entropy given by the terms in the first line. The coefficient of
 607  the ln(λQ /λP ) term differs from the microscopic prediction (2.4), (2.5) by 1. We shall resolve
 608  this discrepancy in section 4.
```

Lecture (Tier C) : `S_BPS = S_classical − ((r + 4)/2) ln(λ_Q/λ_P)`, puis (4.2) ajoute `+ ln(λ_Q/λ_P)`, d'où (4.3).

N = 8, éq. (3.38), p. 17 :

`2605_30417.txt`, ll. 695–705 (p. 17), verbatim :

```text
 695          Substituting (3.33) and (3.37) into (3.11)
 696  
 697                 SBP S (P, Q) = βMBP S (P, Q) − ν.Q + ln Zclassical (β, P, ν/β, ω = 2πi/β)
 698                                           21          5                  3 λP           λQ
 699                              + 3 ln L −      ln λP + ln λQ − 3 ln L + ln         − 6 ln
 700                                            2          2                  2 λQ           λP
 701                                                            λQ
 702                              = Sclassical − 8 ln λP − 5 ln    .                                        (3.38)
 703                                                            λP
 704  Again we see that the coefficient of the ln(λQ /λP ) term differs from the microscopic prediction
 705  (2.4), (2.6) by 1. We shall resolve this discrepancy in section 4.
```

Lecture (Tier C) : `S_classical − 8 ln λ_P − 5 ln(λ_Q/λ_P)`, puis +1 par (4.2), d'où −4.

Le déterminant du changement d'ensemble, N = 4, éq. (3.27)–(3.28), p. 14 :

`2605_30417.txt`, ll. 585–593 (p. 14), verbatim :

```text
 585  Since Qi = ∂ ln Zn /∂νi scales as λQ , we must have, at the saddle point
 586  
 587                                                νi ∼ λP .                                    (3.27)
 588  
 589  Hence, taking into account the fact that νi is an r + 6 dimensional vector, we get
 590  
 591                                       ∂ 2 ln Zn
 592                                                
 593                                  det              ∼ (λQ /λP )(r+6) .                        (3.28)
```

Lecture (Tier C) : `det(∂² ln Z_n/∂ν_i∂ν_j) ∼ (λ_Q/λ_P)^(r+6)`, ν étant un vecteur de dimension r + 6.

### (a.5) N = 2 (hors périmètre, signalé pour être complet)

SSS donnent aussi un résultat N = 2 hétérotique, (1.2) p. 3 (l. 106–111) et (5.7) p. 20 (l. 835–839) :
`(1/6)(23 − n_V + n_H) ln λ_P + ((3 − n_V)/2) ln(λ_Q/λ_P)` (lecture Tier C de la l. 108–111), avec « no known
microscopic counting results » (l. 114). Le rapport (§1.2) ne mentionne pas ce cas.

## (b) Conventions de SSS

### (b.1) Théories, cadre de dualité, secteur des charges, pp. 4–5

`2605_30417.txt`, ll. 144–156 (pp. 4–5), verbatim :

```text
 144  We shall analyze supersymmetric black holes, carrying four unbroken supersymmetries, in
 145  heterotic string theory on T 6 × R3,1 [5, 6], the 3+1 dimensional CHL type models [7] with
 146  N = 4 supersymmetry and type II string theory on T 6 × R3,1 [8, 9]. The CHL type models
 147  that we consider include all models analyzed in [10–14]. In these models we start from type
 148  II or heterotic string theory on T 6 and take a quotient by a transformation that acts on only
 149  the left-moving world-sheet fields, together with a shift along one of the circles. This projects
 150  out all the RR sector massless fields in the type II theory and preserves all supersymmetries
 151  arising from the right-moving sector of the world-sheet. We shall refer to type II on T 6 × R3,1
 152  as the N = 8 theory and the heterotic string theory on T 6 × R3,1 , as well as all the CHL type
 153  models, collectively as N = 4 theories. The black holes in the N = 8 theory could carry both
 154  
 155                                                    4
 156  NSNS and RR sector charges, but we shall restrict the charge vector to lie in the NSNS sector.
```

À retenir (citations ci-dessus) : les théories N = 4 de SSS sont l'hétérotique sur T⁶ et les modèles de type CHL ;
pour les modèles CHL construits à partir du type II, le quotient « projects out all the RR sector massless fields »
(l. 149–150) ; en N = 8 la charge est restreinte au secteur NSNS (l. 156).

### (b.2) Normalisation Q², P², Q·P et matrice L, éq. (2.1)–(2.2), p. 5

`2605_30417.txt`, ll. 157–168 (p. 5), verbatim :

```text
 157  In this case, in all of these theories, the leading Bekenstein Hawking entropy for all of these
 158  black holes have the form
 159                                              p
 160                                    SBH = π    Q2 P 2 − (Q.P )2 ,                             (2.1)
 161  
 162  where Q and P are vectors of electric and magnetic charges carried by the black hole, and
 163  
 164                        Q2 = QT LQ,       P 2 = P T LP,            Q.P = QT LP ,              (2.2)
 165  
 166  where L is a matrix with 6 eigenvalues −1, 6 eigenvalues +1 for the N = 8 theory and r
 167  eigenvalues +1 for the N = 4 theories. The value of r depends on the particular model we are
 168  considering. For T 6 compactification of heterotic string theory we have r = 22.
```

Lecture (Tier C, contrôlée sur l'image de la p. 5) : `S_BH = π √(Q²P² − (Q.P)²)` ; `Q² = Qᵀ L Q`, `P² = Pᵀ L P`,
`Q.P = Qᵀ L P` ; pour N = 4, L a 6 valeurs propres −1 et r valeurs propres +1 ; r = 22 pour l'hétérotique sur T⁶.
Pas de facteur ½ : SSS travaillent avec Q², P², Q·P, pas avec leurs moitiés. Q (électrique) et P (magnétique) sont
« vectors of electric and magnetic charges » ; le texte ne précise pas ici s'il s'agit des vecteurs entiers ou des
vecteurs dépendant des modules.

### (b.3) Le régime « électrique domine magnétique », la dilatation et les échelles, pp. 5–7

`2605_30417.txt`, ll. 181–183 (p. 5), verbatim :

```text
 181     In this paper we shall consider a situation where the electric charges are much larger than
 182  the magnetic charges even though both charges are large. Let us denote by λQ and λP the
 183  scales of the electric and the magnetic charges. In this case we expect that there should also be
```

`2605_30417.txt`, ll. 214–231 (p. 6), verbatim :

```text
 214         For later use, it will be useful to review some features of the near horizon geometry of the
 215  black hole. From (2.3) it follows that in the Einstein frame, the size of the black hole is of
 216  order
 217                                                                        p
 218                                   aE ∼ {Q2 P 2 − (Q.P )2 }1/4 ∼         λQ λP .                             (2.7)
 219  
 220  On the other hand the near horizon value of the four dimensional dilaton ϕ is given by (see
 221  e.g. [14])                                        p
 222                                          Q2 P 2 − (Q.P )2
 223                                          −2ϕ                λQ
 224                                      e         =          ∼     .                                           (2.8)
 225                                                P2           λP
 226  Hence the size of the horizon, measured in the string metric, takes the form
 227  
 228                                                    aS ∼ eϕ aE ∼ λP .                                        (2.9)
 229  
 230     Since we work in the limit λQ >> λP , we see from (2.8) that the string coupling eϕ at the
 231  horizon is small in this limit. Hence we can use perturbative string theory for our analysis.
```

`2605_30417.txt`, ll. 242–247 (p. 7), verbatim :

```text
 242  aS ∼ λP . Hence aS also represents the ratio of the IR and UV cut-off. In our analysis we shall
 243  express the arguments of the logarithmic terms in terms of aS ∼ λP and the near horizon value
 244  of the string coupling                                     s
 245                                                                 λP
 246                                                gs = eϕ ∼           .                                      (2.10)
 247                                                                 λQ
```

Lecture (Tier C, contrôlée sur l'image de la p. 6) :
`a_E ∼ {Q²P² − (Q.P)²}^(1/4) ∼ √(λ_Q λ_P)` (2.7) ; `e^(−2φ) = √(Q²P² − (Q.P)²)/P² ∼ λ_Q/λ_P` (2.8) ;
`a_S ∼ e^φ a_E ∼ λ_P` (2.9) ; `g_s = e^φ ∼ √(λ_P/λ_Q)` (2.10).
Remarque de lecture : la l. 215 dit « From (2.3) it follows » pour (2.7) ; le contenu de (2.7) découle de (2.1).
Coquille possible ; non décidé.

λ_Q et λ_P ne sont définis que comme « scales » des charges (l. 94–95, l. 182) ; aucune définition plus précise
(norme, composante, Q² ou √Q²) n'apparaît dans le texte. Les relations sont écrites avec `∼`, « equality up to
numerical factors » (l. 321), et la formule (3.9) est écrite « ignoring additive constants » (l. 347).

### (b.4) Les quatre conditions listées par le rapport (§1.2)

Liste de l'introduction, p. 4 :

`2605_30417.txt`, ll. 119–140 (p. 4), verbatim :

```text
 119      1. We use the method of [1–4] to compute the index of the black holes under consideration.
 120         This gives the result in the grand canonical ensemble. While extracting the microcanon-
 121        ical entropy from this by Fourier transformation, we encounter additional logarithms of
 122        the ratios of electric and magnetic charges that need to be accounted for.
 123  
 124      2. String theory contains a Kalb-Ramond 2-form field which is often dualized to a scalar
 125        field while writing the low energy effective action. However the result of path integral
 126        over the scalar and the 2-form field differ by contribution from the zero modes of the two
 127        form field. These generate logarithms of the ratios of electric and magnetic charges that
 128        need to be accounted for.
 129  
 130      3. Since for small string coupling the string scale and the Planck scale differ by a large
 131        number, it makes a difference whether in computing the logarithmic corrections due to
 132        the non-zero modes of the fields we take the ultra-violet cut-off to be string scale or the
 133        Planck scale. In a weakly coupled string theory the natural ultra-violet cut-off is the
 134        string scale. We use this for computing the contribution from the non-zero modes.
 135  
 136      4. The choice of UV cut-off is also related to the integration measure that we need to use
 137        while carrying out path integral over the zero modes of various fields. This is turn can
 138        be determined from the BV master action of string field theory. We use this measure for
 139        carrying out the path integral over the fields and show that this is also compatible with
 140        using the string scale as the UV cut-off.
```

1. **Coupure UV à l'échelle des cordes** : point 3 ci-dessus (l. 130–134) ; mise en œuvre p. 11 :

`2605_30417.txt`, ll. 443–449 (p. 11), verbatim :

```text
 443     We are however not quite done with the analysis of the non-zero mode contributions. Since
 444  our goal is to keep track of logarithms of λP and λQ separately, we need to determine whether
 445  a in (3.14) is λQ or λP or some sort of weighted geometric mean of these quantities. To fix
 446  this we need to know which metric we should use to compute the size a of the black hole that
 447  appears in the non-zero mode contribution to the partition function. Since in weakly coupled
 448  string theory the string scale provides the UV cut-off, it is natural to assume that a should
 449  be the size of the black hole measured in the string scale, i.e. we should set a = λP . This
```

et p. 12 :

`2605_30417.txt`, ll. 476–480 (p. 12), verbatim :

```text
 476  fields. The integration measure is again a flat integration measure for fields normalized this
 477  way. This procedure effectively sets the string scale as the UV cut-off since the eigenvalues of
 478  the kinetic operator are determined by the size of the black hole measured in string units.
 479     We have verified in appendix A that this integration measure is compatible with the inte-
 480  gration measure in string field theory that follows from the BV formalism.
```

2. **Mesure dépendant du dilaton** (mesure ultra-locale) : (3.15)–(3.16), pp. 11–12, l. 450–478, en particulier
   l. 463–467 (« any function of the dilaton, e.g. e−2ϕ … is removed by absorbing (det G)1/4 and the appropriate
   functions of ϕ, e.g. e−ϕ , into a redefinition of the tensor fields ») ; compatibilité avec le formalisme BV de la
   théorie des champs de cordes : annexe A, pp. 20–21, l. 847–902.
3. **2-forme de Kalb–Ramond au lieu de l'axion dual** : section 4, p. 17 :

`2605_30417.txt`, ll. 714–722 (p. 17), verbatim :

```text
 714          While the logic is sound, there is one caveat. In our analysis we have dualized the Kalb-
 715  Ramond 2-form field into the axion field forming the real part of the complex modulus τ ,
 716  whose imaginary part is the inverse of the square of the string coupling. However the path
 717  integral in string field theory, which should be the valid description at weak coupling, is over
 718  the Kalb-Ramond field instead of the axion. So we need to go back to the description in terms
 719  of the 2-form field Bµν . It was shown in [30] that the difference in the value of the heat kernel
 720  under a duality transformation comes entirely from the zero modes. Therefore we need to
 721  remove the contribution from the zero modes of the axion field from the results in section 3
 722  and include the effect of integration over the zero modes of the 2-form field. The axion field,
```

4. **Ensemble microcanonique** : point 1 de la liste (l. 119–122) ; formules (3.5)–(3.9), pp. 8–9, l. 309–352 ;
   le terme `−½ ln det(∂² ln Z_n/∂ν_i∂ν_j)` de (3.9)/(3.11) en est la trace.

### (b.5) Ce que compte S_BPS, et à quels modules

`2605_30417.txt`, ll. 72–74 (p. 2), verbatim :

```text
  72      1
  73      Throughout this paper we shall define entropy as the logarithm of the appropriate helicity supertrace index
  74  to be defined later.
```

`2605_30417.txt`, ll. 278–280 (p. 7), verbatim :

```text
 278     4
 279       With this choice of normalization, Bn counts the number of BPS supermultiplets with sign, the sign being
 280  + (−) if the maximum helicity of the states in the supermultiplet is integer (integer + half).
```

`2605_30417.txt`, ll. 356–362 (p. 9), verbatim :

```text
 356     In the full geometry, the scalar moduli, including the string coupling, vary and as a result
 357  the scaling analysis that determines the dependence on λQ /λP , becomes difficult. To avoid
 358  this problem we shall set the asymptotic moduli to be their attractor values so that the moduli
 359  remain frozen at their attractor values everywhere in the solution and we can apply the scaling
 360  analysis. In fact in this case the solution just becomes a Euclidean Kerr-Newman black hole
 361  with appropriate imaginary angular momentum so that we satisfy the βω = 2πi condition.5
 362  Explicit form of this solution can be found in [3]. For the same reason, we shall set β to be
```

Lecture (Tier C) : S_BPS est le logarithme d'un indice d'hélicité (B_n, éq. (3.1), p. 7, l. 258–262), qui compte des
supermultiplets avec signe ; le calcul macroscopique fixe les modules asymptotiques à leurs valeurs d'attracteur.

### (b.6) Références du côté microscopique

L'éq. (2.5) cite [5, 6, 10, 11, 14] (l. 197) : [5] Dijkgraaf–Verlinde–Verlinde (hep-th/9607026, l. 923–925) ;
[6] Lopes Cardoso–de Wit–Käppeli–Mohaupt (hep-th/0412287, l. 927–929) ; [10] Jatkar–Sen (hep-th/0510147,
l. 942–943) ; [11] David–Sen (hep-th/0605210, l. 945–947) ; [14] Sen, revue (0708.1270, l. 958–960).
David–Jatkar–Sen ([12], [13], l. 950–956) n'apparaissent qu'à la l. 147, pour la liste des modèles CHL. Le rapport
(§1.2) écrit « Dijkgraaf–Verlinde–Verlinde et David–Jatkar–Sen » : pour (2.5), c'est Jatkar–Sen et David–Sen qui
sont cités, pas David–Jatkar–Sen. Petite correction de citation, sans conséquence sur la formule.

## (c) Ce que dit Sen 2606.17149 sur la différence de cadre

### (c.1) La phrase demandée, p. 11

`2606_17149.txt`, ll. 417–433 (p. 11), verbatim :

```text
 417      We note in passing that if we had considered black holes carrying pure NSNS charges then
 418  in (2.10) λS would be given by the scale λP of the magnetic charges and gs will be fixed at
 419  p
 420    λP /λQ where λQ is the scale of the electric charges [18]. Hence from (2.10) the logarithmic
 421  correction to the entropy of such black holes will be given by,
 422                                                     λ
 423                                  
 424                                   −8 ln λP + 4 ln λQP for N = 8 theory ,
 425                           ′
 426                        ∆SBP S = −4 ln λP + 2 ln λP for N = 6 theory ,                       (3.6)
 427                                                    λQ
 428                                    0 for N = 4 theories .
 429  There are no results for N = 2 theory since nN S = 0 for these theories. Also note that for the
 430  N = 4 theory the result differs from that in [18], but this is not surprising since we are in a
 431  different duality frame and large λQ /λP here does not correspond to large λQ /λP in [18]. In
 432  fact the results for N = 8 and N = 4 theories can be shown to be consistent with the known
 433  microscopic results for the index in these theories.
```

Lecture (Tier C, contrôlée sur l'image de la p. 11 ; le `.txt` brouille (3.6), « 4 ln λQP ») :

- N = 8 : `−8 ln λ_P + 4 ln(λ_P/λ_Q)` ;
- N = 6 : `−4 ln λ_P + 2 ln(λ_P/λ_Q)` ;
- N = 4 : `0`.

Citation clé (l. 429–433) : « Also note that for the N = 4 theory the result differs from that in [18], but this is
not surprising since we are in a different duality frame and large λQ /λP here does not correspond to large λQ /λP
in [18]. In fact the results for N = 8 and N = 4 theories can be shown to be consistent with the known microscopic
results for the index in these theories. » [18] est SSS (l. 887–888).

### (c.2) Quel est le « cadre » de Sen26

Les théories N = 4 de Sen26 sont des théories de type II sur K3 × T² (p. 3) :

`2606_17149.txt`, ll. 92–95 (p. 3), verbatim :

```text
  92       3. Type IIA and IIB string theories with asymptotic geometry K3 × T 2 × R3,1 , or some
  93         of its orbifolds where the orbifold group acts as translation along a circle of T 2 and a
  94         transformation on K3 that preserves all the supersymmetries of the original theory. These
  95         theories have N = 4 supersymmetry and are the type II duals of the CHL models [4].
```

et leurs trous noirs portent des charges RR, alors que SSS traitent des charges NSNS (p. 4) :

`2606_17149.txt`, ll. 133–139 (p. 4), verbatim :

```text
 133      During our analysis we shall make heavy use of the results of [18] on the results of gravi-
 134  tational path integral evaluation of SBP S . Ref. [18] analyzed SBP S for states that carry only
 135  NSNS electric and magnetic charges while here we are analyzing states that carry only RR
 136  charges. Hence the set up is different. Nevertheless the results of [18] are general enough to
 137  be adapted to the analysis of the current paper. For this reason we devote section 2 reviewing
 138  the main results of [18], but write it in a language that can be readily used in the analysis of
 139  the current paper.
```

Le partage électrique / magnétique dépend du cadre (p. 6) :

`2606_17149.txt`, ll. 196–202 (p. 6), verbatim :

```text
 196  We shall begin by collecting some useful results, all of which can be found in [18]. All length
 197  and mass scales in this discussion will be specified in string units unless mentioned otherwise.
 198          We consider black holes preserving four supersymmetries in four dimensional N = 8, 6, 4
 199  and 2 supersymmetric theories. Once we have chosen a duality frame to describe the theory,
 200  we can divide the total set of charges q into two sets: the electric charges denoted by Q and
 201  the magnetic charges denoted by P . For the RR sector gauge fields this division is somewhat
 202  arbitrary, and the final result will not depend on this choice. We adjust the asymptotic values
```

`2606_17149.txt`, ll. 227–232 (p. 6), verbatim :

```text
 227      2
 228       In the analysis of [18], λS was set by the overall scale λP of the NSNS sector magnetic charges and the
 229  string coupling gs was set by the square root of the ratio of the NSNS sector magnetic and electric charges. The
 230  black holes we shall consider will be different and hence these properties will no longer be valid. Nevertheless
 231  we can use the results of [18] written in terms of λS and gs , with the understanding the λS is the size of the
 232  black hole measured in the string scale and gs is the near horizon value of the string coupling.
```

### (c.3) Le mécanisme, dans les formules de Sen26

`2606_17149.txt`, ll. 244–251 (p. 7), verbatim :

```text
 244                                                 ∂ 2 ln Zn
 245                                           det             = gs−2nN S ,                                    (2.2)
 246                                                 ∂νi ∂νj
 247  
 248  where nN S is the number of U (1) gauge fields arising in the NSNS sector of the theory. As
 249  discussed in [18], the asymmetry between the NSNS and the RR sector arises due to the fact
 250  that the kinetic terms of the NSNS sector gauge fields carry a factor of e−2ϕ ∼ gs−2 but the
 251  kinetic terms of the RR sector gauge fields do not carry any such factor [20]. Formally, this
```

`2606_17149.txt`, ll. 311–313 (p. 8), verbatim :

```text
 311          Adding all the contributions, we get the following expression for the logarithmic correction
 312  to the index
 313                             ∆SBP S = (αN Z + 7 − n) ln λS + (nN S − 4) ln gs .                        (2.10)
```

`2606_17149.txt`, ll. 373–389 (p. 10), verbatim :

```text
 373  Now for N = 8 theory corresponding to type II on T 6 , we have altogether 12 NS sector gauge
 374  fields from the components of the metric and the Kalb-Ramond field along the six circles. For
 375  the N = 6 theory this number is eight, since all four NS sector gauge fields associated with the
 376  T 2 direction and half of the eight NS sector gauge fields associated with the T 4 direction survive
 377  the orbifold projection. For type II string theory on K3×T 2 , this number is four, originating
 378  from the components of the metric and the Kalb-Ramond field along the two circles. Finally,
 379  for type IIA and IIB on Calabi-Yau three folds, the number of NS sector gauge fields is zero
 380  since there are no circle directions. Thus we have
 381                                           12 for N = 8 theory ,
 382                                         
 383                                         
 384                                           8 for N = 6 theory ,
 385                                         
 386                                  nN S =                                                 (3.3)
 387                                          4 for N = 4 theories ,
 388                                         
 389                                           0 for N = 2 theories .
```

Lecture (Tier C) : `det(∂² ln Z_n/∂ν_i∂ν_j) = g_s^(−2 n_NS)` (2.2) ;
`ΔS_BPS = (α_NZ + 7 − n) ln λ_S + (n_NS − 4) ln g_s` (2.10) ; `n_NS = 4` pour les théories N = 4 de type II sur
K3 × T² (3.3).

Contrôle arithmétique de transcription (Tier C, arithmétique sur leurs propres formules, sans contenu physique
nouveau) : avec `α_NZ = n − 7` pour N = 4 (Sen26 (2.5), l. 271), le premier terme de (2.10) s'annule ; avec
`g_s ∼ √(λ_P/λ_Q)` (SSS (2.10)), le second vaut `−((n_NS − 4)/2) ln(λ_Q/λ_P)`.
- `n_NS = r + 6` (tous les champs de jauge sont NSNS dans le cadre hétérotique de SSS, cf. SSS l. 589 « νi is an
  r + 6 dimensional vector ») donne `−((r + 2)/2) ln(λ_Q/λ_P)`, soit SSS (4.3) ; pour r = 22, −12.
- `n_NS = 4` (type II sur K3 × T², Sen26 (3.3)) donne `0`, soit Sen26 (3.6).
- N = 8 : `α_NZ = n − 15`, `n_NS = 12` donne `−8 ln λ_P + 4 ln(λ_P/λ_Q)`, identique à SSS (4.3).

Lecture : dans ces deux articles, le coefficient de `ln(λ_Q/λ_P)` en N = 4 dépend du nombre de champs de jauge NSNS
dans le cadre choisi pour séparer électrique et magnétique. Ce document ne dit pas lequel s'applique à nos
comptages.

## (d) Comparaison avec le chapitre 40 et avec `DualScaleDyons`

### (d.1) Conventions du chapitre 40

`papers/book/chapters/ch40_dyons.tex`, l. 30–39 (verbatim) :

```latex
Compactifying type II string theory on $\KT$ gives a four-dimensional theory with $N=4$
supersymmetry \source{Asp §7, ll.~2741--2745}. A state is labelled by an electric charge
vector $N$ and a magnetic charge vector $M$, both living in the even self-dual lattice
$\Pi^{22,6}$; a state is \emph{dyonic}\index{dyon} when both are non-zero
\source{DMZ §2.2, ll.~638--645}. The duality group does not see $N$ and $M$ separately: the
three T-duality invariants\index{T-duality!invariants} are
\begin{equation}\label{eq:dyons:invariants}
  (m,n,\ell)\;=\;\Bigl(\tfrac{M^2}{2},\ \tfrac{N^2}{2},\ N\cdot M\Bigr),
\end{equation}
all integers because $\Pi^{22,6}$ is integral \source{DMZ §2.3, ll.~744--748}. The counting
```

ch40 ne nomme aucun cadre hétérotique, ne donne pas r, ne parle ni de dilaton ni de régime de charges. Le décompte
porte sur `ψ_m`, puis sur la partie finie `ψ_m^F` (« immortal », l. 186–188), à `m = 1, 2, 3` (théorème `thm:dyons:m1`, l. 262–265 ;
éq. (m23) l. 312–315), aux ordres `q³` (m = 1) et `q²` (m = 2, 3) (l. 488). Tous les « Frame » du chapitre
(l. 334–338, 494–513) sont des *Frame shapes* de M₂₄, pas des cadres de dualité.

La source des conventions de ch40 est DMZ §2.2–2.3 (`1208_4074.txt` ; pour DMZ, « page PDF » = index du saut de page, la pagination imprimée de DMZ est différente) :

`1208_4074.txt`, ll. 639–644 (page PDF 15), verbatim :

```text
 639  transforming in the (2, 28) representation of SL(2, Z) × O(22, 6, Z). The vectors N and M can
 640  be regarded as the quantized electric and magnetic charge vectors of the state respectively. They
 641  both belong to an even, integral, self-dual lattice Π22,6 . We will assume in what follows that
 642  Γ = (N, M ) in (2.3) is primitive in that it cannot be written as an integer multiple of (N0 , M0 )
 643  for N0 and M0 belonging to Π22,6 . A state is called purely electric if only N is non-zero, purely
 644  magnetic if only M is non- zero, and dyonic if both M and N are non-zero.
```

`1208_4074.txt`, ll. 693–694 (page PDF 16), verbatim :

```text
 693  The matrix L has a 22-dimensional eigensubspace with eigenvalue −1 and a 6- dimensional
 694  eigensubspace with eigenvalue +1. Given Q and P , one can define the ‘right-moving’ and
```

`1208_4074.txt`, ll. 749–762 (page PDF 17), verbatim :

```text
 749       Given this classification, it is useful to choose a representative set of charges that can sample
 750  all possible values of the three T -duality invariants. For this purpose, we choose a point in the
 751  moduli space where the torus T 2 is a product of two circles S 1 × S̃ 1 and choose the following
 752  charges in a Type-IIB frame.
 753  
 754      • For electric charges, we take n units of momentum along the circle S 1 , and K̃ Kaluza-
 755        Klein monopoles associated with the circle S̃ 1 .
 756      • For magnetic charges, we take Q1 units of D1-brane charge wrapping S 1 , Q5 D5-brane
 757        wrapping K3 × S 1 and l units of momentum along the S̃ 1 circle.
 758  
 759  We can thus write                                                             
 760                                                 N               0, n; 0, K̃
 761                                      Γ =                =                             .                    (2.15)
 762                                                 M               Q1 , ñ; Q5 , 0
```

`1208_4074.txt`, ll. 777–780 (page PDF 18), verbatim :

```text
 777  to obtain
 778                        M 2 /2 = Q1 Q5 ,    N 2 /2 = nK̃ ,    N · M = ñK̃ .                (2.17)
 779  We can simply the notation further by choosing K̃ = Q5 = 1, Q1 = m, ñ = l to obtain
 780                             M 2 /2 = m,    N 2 /2 = n,      N ·M = l.                      (2.18)
```

### (d.2) Conventions de `DualScaleDyons` (module le plus proche : `DualScaleDyons/AttractorCharges.lean`)

Le docstring fixe des conventions (l. 3–5, 9–13, 21–27, 43–47) : charges `(p, q)` dans `U ⊕ U ⊂ H²(K3, ℤ)`,
d'après Moore (`hep-th_9807087.txt`) ; identification `(q²/2, p·q, p²/2) = (n, ℓ, m)` pour lire `ψ₁^F` ; signe
`d = (−1)^{ℓ+1} c` ancré sur Sen07 l. 6788 (`d(Q, P) = 50064` pour `Q² = P² = 2`, `Q·P = 0`, hétérotique sur T⁶).
Le cadre de Moore est le type IIB, charges de D3-branes enroulées sur des 3-cycles (`hep-th_9807087.txt`
l. 373–387) ; Moore (3.3)–(3.5) :

`hep-th_9807087.txt`, ll. 1097–1113 (page PDF 25), verbatim :

```text
1097  2. II/K3 × T 2 . In a similar way we have:
1098  
1099                        γ̂ = (p, q) ∈ H 3 (K3 × T 2 ; ZZ) ∼
1100                                                          = II 19,3 ⊕ II 19,3           (3.3)
1101  
1102    using the isomorphism (2.29). More generally one can take γ̂ = (p, q) ∈ Λ = IIe22,6 ⊕
1103      22,6
1104    IIm    . The solution of the attractor equations will be described below. In order to
1105    write the discriminant it is useful to introduce the matrix
1106                                              2             
1107                                          1     p     −p · q
1108                                  Qp,q ≡                                                (3.4)
1109                                          2 −p · q      q2
1110  
1111    in terms of which one finds [56][7]:
1112  
1113                             D(γ) = −4 det Qp,q = (p · q)2 − p2 q 2 .                   (3.5)
```

Lecture (Tier C) : `γ̂ = (p, q) ∈ H³(K3 × T²; ℤ) ≅ II^{19,3} ⊕ II^{19,3}` ; `Q_{p,q} = ½[[p², −p·q], [−p·q, q²]]` ;
`D(γ) = −4 det Q_{p,q} = (p·q)² − p²q²`.

Les autres fichiers de `DualScaleDyons` ont été parcourus (grep sans troncature sur « electric | magnetic | charge |
frame | heterotic | type II | CHL ») : `DMVV.lean` l. 5–6 reprend DMZ (1.1) (« counts quarter-BPS dyons of type II
string theory on K3 × T² ») sans partage électrique/magnétique ; `TwistedDyons.lean` traite les dyons tordus par M₂₄
(Cheng, `1005_5415.txt`), pas les orbifolds CHL, et ne fixe ni r ni partage électrique/magnétique ;
`WhichK3.lean`, `TrappingObstruction.lean`, `DefiniteAndIndefinite.lean` renvoient aux charges de
`AttractorCharges.lean` ; `SelfDualT2.lean` l. 14 utilise des charges de Narain `(w₁, w₂, n₁, n₂)` sur T², sans lien
avec le partage dyonique. Les occurrences de « Frame » (`ForgerE4.lean`, `TwinedHilbert.lean`) sont des Frame shapes
de M₂₄, pas des cadres de dualité.

### (d.3) Écarts et points indécidables à partir des textes

Chaque point est un constat sur les textes ; aucun n'est tranché ici.

1. **Cadre de dualité (indécidable avec ch40 seul).** SSS : hétérotique sur T⁶ / CHL, charges NSNS, dilaton
   hétérotique petit (SSS l. 144–156, 220–231). Sen26 : type II sur K3 × T², charges RR (ou NSNS pures dans ce
   cadre, (3.6)) (Sen26 l. 92–95, 133–139, 417–433). ch40 : « type II string theory on K3×T² » (ch40 l. 5, 30),
   charges choisies par DMZ dans un cadre IIB **mixte** : électriques = impulsion n le long de S¹ et monopôles KK
   K̃ (NSNS) ; magnétiques = D1 (Q1), D5 (Q5) (RR) et impulsion ñ le long de S̃¹ (DMZ l. 751–762). Aucun des trois
   textes ne traite directement le cadre de ch40.
2. **Chaîne vers le cadre hétérotique (lecture Tier C, non validée).** Sen07 relie la « première description »
   (IIB sur M × S̃¹ × S¹, l. 1753–1761) à la « seconde » (hétérotique, l. 1762–1772), où « the elementary string
   states in this description carry electric charge vector Q ~ and the various solitons carry magnetic charge
   vector P~ » (l. 1798–1799) ; l'impulsion n est électrique, Q1 magnétique, (5.1.1)–(5.1.2), l. 3712–3733 ; et
   `τ = a + iS` est la structure complexe de T² dans la première description et l'axion-dilaton dans la seconde
   (l. 1788–1792). DMZ (2.17)–(2.18) (l. 777–780) place aussi n dans N et Q1 dans M. Lecture : le partage (N, M)
   de ch40/DMZ semble suivre le partage hétérotique (Q, P) de Sen07, donc celui de SSS. Cela demande une
   vérification humaine du chaînage, que ch40 ne contient pas.
3. **Couverture de K3 × T² par SSS.** Les modèles N = 4 de type II de SSS sont des quotients qui projettent tout le
   secteur RR (SSS l. 147–151). Lecture (Tier C) : le type II sur K3 × T² non orbifoldé n'entre donc dans SSS que
   via son dual hétérotique sur T⁶ (r = 22, SSS l. 168) ; SSS n'énoncent pas cette dualité, qui est citée ici
   d'après Sen07 l. 1762–1767 (dualité corde-corde en six dimensions, « heterotic string theory on T 4 × Sb1 × S 1
   for M = K3 »). ch40 ne nomme pas ce dual et ne donne pas r.
4. **Signe de L.** SSS : 6 valeurs propres −1 et r valeurs propres +1 (SSS l. 166–167). Sen07 : « 6 eigenvalues +1
   and (r − 6) eigenvalues −1 » (Sen07 l. 1547) :

`0708_1270.txt`, ll. 1545–1547 (page PDF 36), verbatim :

```text
1545                                        MLM T = L,        MT = M ,                                  (3.1.1)
1546  
1547  where L is a matrix with 6 eigenvalues +1 and (r − 6) eigenvalues −1. For r ≥ 12, a convenient
```
 DMZ : 22 valeurs propres −1, 6 valeurs propres +1 (DMZ l. 693–694).
   SSS a donc le signe opposé à Sen07 et à DMZ. S_BH (2.1) est invariant sous L → −L ; (2.8) `e^(−2φ) = √(…)/P²`
   ne l'est pas. Coquille ou convention ? Indécidable à partir du texte.
5. **Définition de r.** SSS : r = nombre de multiplets de matière (l. 103), « r in this paper is r − 6 of [14] »
   (note 2, l. 235–236). Sen07 : r = nombre de champs de jauge (l. 1540–1541), `r = 2k + 8` (3.1.25), l. 1782.
6. **Normalisation ½.** ch40/DMZ : `(m, n, ℓ) = (M²/2, N²/2, N·M)`, entiers. SSS : Q², P², Q·P sans ½.
   Lecture (Tier C) : si `Q ≡ N`, `P ≡ M`, alors `Q² = 2n`, `P² = 2m`, `Q·P = ℓ`,
   `Q²P² − (Q·P)² = 4mn − ℓ²`, et `π√(4mn − ℓ²) = S_BH` de (2.1). Non vérifié au-delà de cette substitution.
7. **Quel « rapport des charges ».** λ_Q, λ_P sont des « scales » non définies précisément (b.3). Lecture (Tier C) :
   avec Q ∼ λ_Q composante par composante, `Q² ∼ λ_Q²`, donc `λ_Q/λ_P ∼ √(n/m)` et `ln(λ_Q/λ_P) = ½ ln(n/m) + O(1)`.
   Le coefficient à comparer change d'un facteur 2 selon qu'on porte `ln(n/m)` ou `ln √(n/m)` en abscisse. Le
   pré-enregistrement 8c (rapport §2, point 8c) écrit seulement « log(rapport des charges) ».
8. **Charge D1 : deux conventions dans nos sources épinglées.** Sen07 (5.1.2) : `P² = 2(Q1 − β)` (l. 3733) ;
   (5.3.5) : `P² = 2(Q1 − 1)` avec la composante `Q1 − Q5` (l. 5236–5243). DMZ (2.17) : `M²/2 = Q1 Q5` (l. 778).

`0708_1270.txt`, ll. 3723–3733 (page PDF 80), verbatim :

```text
3723  charge vectors20                                                      
3724                                             0                      Q1 − β
3725                                          −n/N                   −J 
3726                                       Q=
3727                                          0 ,
3728                                                              P =
3729                                                                   1 .
3730                                                                                                                  (5.1.1)
3731                                            −1                        0
3732  This gives
3733                                Q2 = 2n/N,           P 2 = 2(Q1 − β),          Q·P =J.                             (5.1.2)
```

`0708_1270.txt`, ll. 5228–5243 (page PDF 111), verbatim :

```text
5228                                                                       
5229                                   b0                          b
5230                                                               0
5231                                 0                          0          
5232                                                                       
5233                                 0                          0          
5234                                                                       
5235                          Q=    0 ,
5236                                              P =  Q1 − Q5 = Q1 − 1  ,
5237                                                                                                (5.3.4)
5238                                 −n                        −J          
5239                                                                       
5240                                 0                       Q5 = 1        
5241                                   −1                          0
5242  with
5243                              Q2 = 2n,       P 2 = 2(Q1 − 1),      Q·P =J.                           (5.3.5)
```

   À Q5 = 1, `P²/2 = Q1 − 1` contre `M²/2 = Q1`. Indécidable ici : il faudrait savoir si les deux Q1 désignent la
   même charge.
9. **Quelle charge est « électrique » dans le module Lean.** `AttractorCharges.lean` identifie `p²/2 = m`
   (magnétique) et `q²/2 = n` (électrique) dans le cadre IIB de Moore (D3-branes), sans carte de dualité épinglée
   vers DMZ ou vers SSS. Son seul ancrage numérique (Sen07 l. 6788, `Q² = P² = 2`, `Q·P = 0`) est symétrique sous
   Q ↔ P et ne peut donc pas fixer l'attribution.
10. **Régime.** SSS exigent « electric charges are much larger than the magnetic charges even though both charges
    are large » (l. 181–182) ; `a_S ∼ λ_P` est le rapport des coupures IR/UV (l. 242–243). ch40 calcule à `m ≤ 3`
    (m = 1 : `M²/2 = 1`, la plus petite charge magnétique) et à des ordres `q ≤ 3`. Le texte de SSS ne dit pas si
    (4.3) vaut à λ_P d'ordre 1.
11. **Quantité comptée.** SSS : logarithme de l'indice d'hélicité B_n, supermultiplets comptés avec signe (notes 1
    et 4), modules asymptotiques aux valeurs d'attracteur (l. 356–361). ch40 : coefficients de Fourier de `ψ_m`,
    puis de `ψ_m^F` (immortels ; DMZ (1.6), l. 426–443, qui évoque un « attractor contour », l. 432) ; Lean :
    `d = (−1)^{ℓ+1} c`. Que « indice aux modules d'attracteur » = « coefficient de `ψ_m^F` » n'est pas établi par les
    textes lus ici. ch40 énonce aussi ses identités pour `Δ ψ_m^F` (ex. `Δψ_1^F = 3E_4A − 648𝓗`, l. 264), alors
    que les dégénérescences sont des coefficients de `ψ_m^F` lui-même (division par `Δ = η²⁴` à faire).
12. **Terme linéaire en λ_Q et correction à quatre dérivées.** SSS note 2 (l. 236–238) : « For the heterotic string
    compactifications there is also a term linear in λQ , but this can be attributed to string tree level four
    derivative correction to the effective action. » Sen07 (3.1.53) :

`0708_1270.txt`, ll. 2142–2146 (page PDF 48), verbatim :

```text
2142  and                                         r
2143                                             (P 2 + 8b
2144                                                     α)(Q2 P 2 − (Q · P )2)
2145                              SBH = E = π                                   .                 (3.1.53)
2146                                                          P2
```

    Lecture (Tier C) : `S_BH = π √((P² + 8α̂)(Q²P² − (Q·P)²)/P²)`. Le résidu `log d − π√|D|` du
    pré-enregistrement 8c contiendrait donc, en plus d'un éventuel terme logarithmique, la différence entre ce
    S_BH et `π√|D|`. Sa taille relative à P² = 2 (m = 1, en lecture du point 6) dépend de α̂ (Sen07 (3.1.42),
    l. 2036–2040), dont la valeur n'a pas été lue ici. Indécidable ici ; à traiter avant tout ajustement.
13. **Les quatre conditions de SSS n'ont pas d'équivalent dans ch40.** Coupure à l'échelle des cordes, mesure
    dépendant du dilaton, 2-forme de Kalb–Ramond, ensemble microcanonique : ce sont des conditions du calcul
    **macroscopique**. ch40 ne fait que du comptage microscopique. Elles conditionnent la valeur cible
    `−(r + 2)/2`, pas nos comptages. Le seul recoupement direct est l'ensemble : ch40 lit des coefficients à charges
    fixées (microcanonique).
14. **Termes non contrôlés.** SSS ne fixent que les coefficients des logarithmes : « ∼ denotes equality up to
    numerical factors » (l. 321), « ignoring additive constants » (l. 347). Une constante additive inconnue reste
    dans toute comparaison.

## (e) Ce que ce document ne prouve pas

- Il ne prouve pas que les conventions de charges de ch40 sont dans le cadre de dualité de SSS, ni qu'elles n'y sont
  pas. Le point (d.3) 2 est une lecture Tier C d'une chaîne de dualités, à valider par un humain.
- Il ne prouve aucune formule : les résultats de SSS et Sen26 sont cités (Tier L) ; les lectures de formules
  brouillées par `pdftotext` sont Tier C, contrôlées seulement à l'œil sur les images des pages.
- Le contrôle arithmétique de (c.3) vérifie la cohérence interne des formules citées ; il ne vérifie pas le calcul
  de chemin intégral de SSS ou de Sen26.
- Il ne dit rien de l'accord ou du désaccord entre nos comptages (immortels m = 1, 2, 3) et un terme
  `ln(λ_Q/λ_P)` : aucun calcul, aucun ajustement n'a été fait.
- Il ne décide pas si le point 8 du rapport est débloqué. La règle d'arrêt du rapport (« si les conventions de
  charges ne sont pas dans le même cadre de dualité que l'article, verdict non comparable ») reste à appliquer par
  l'humain.
- Il ne promeut aucune affirmation de tier, ne crée aucun énoncé Lean et ne touche à aucun fichier `.lean`.

## Ce qu'il faudrait pour décider du point 8 (liste, sans décision)

1. Une validation humaine (ou T0) du chaînage ch40/DMZ (IIB mixte) → Sen07 seconde description (hétérotique) → SSS,
   avec la carte explicite des charges ; idéalement la même chose pour `AttractorCharges.lean` (cadre de Moore).
2. Une décision écrite sur le signe de L dans SSS (point 4) et sur le sens de r (point 5), avec la valeur de r pour
   notre théorie (r = 22 si c'est le dual hétérotique sur T⁶ non orbifoldé).
3. Une définition opérationnelle de λ_Q/λ_P en termes de (m, n, ℓ) (point 7), pré-enregistrée, avec le facteur 2.
4. Une décision sur la quantité comptée : indice signé, `|d|`, ou coefficient de `ψ_m^F` ; et sur l'égalité « indice
   aux modules d'attracteur = coefficient immortel » (point 11), avec la source.
5. Une règle pour le terme linéaire en λ_Q et la correction `8α̂/P²` (point 12), et pour la constante additive
   (point 14), avant tout ajustement de `log d − π√|D|`.
6. Un critère d'asymptoticité : à m = 1 la charge magnétique est minimale, alors que SSS supposent λ_P grand
   (point 10). Soit on étend les comptages à m grand (au-delà de m = 3), soit on obtient des auteurs que la formule
   vaut à λ_P d'ordre 1.
7. Une réconciliation des conventions de Q1 entre Sen07 et DMZ (point 8).
8. Éventuellement, la question aux auteurs prévue au point 12 du rapport, sur le cadre de dualité, formulée à partir
   des points 1–4 ci-dessus.
