# QSeriesBridge — pont q-séries, forme A (P1 #7 du plan de travail, décembre 2026)

Énoncés gelés par Xavier le 2026-12-06 (« Geler + contrôle sur l'exposant »), à partir de
`docs/STATEMENTS_QSERIES_BRIDGE_PROPOSAL_2026-12-06.md` (PR #16). Build : `lake build QSeriesBridge` (ce n'est pas une cible
par défaut).

## Ce que le module prouve (Tier A, arithmétique de séries formelles sur ℚ)

| énoncé (`Statements.lean`) | théorème | contenu |
|---|---|---|
| `P24ProductValues` | `p24_product_values` | pour n ≤ 5, le coefficient de Xⁿ dans ∏_{r=1}^{5} (1 − X^r)^{−24} vaut `DualScaleDyons.p24 n` (1, 24, 324, 3200, 25650, 176256) |
| `P24ProductStable` | `p24_product_stable` | pour tout n ≤ M, le coefficient de Xⁿ ne change pas quand on prolonge le produit de n à M facteurs |
| `P24NegativeControl` | `p24_negative_control` | le coefficient de X³ n'est pas 3201 |

Contrôles (`Controls.lean`) :
- **négatif, sur l'exposant** : avec −23 au lieu de −24, le coefficient de X³ n'est pas 3200 ; il vaut 2852 (`exponent_23_value`) ;
- **positif, par une route indépendante** : avec `invOneSubPow` de Mathlib seul, le coefficient de X¹ dans (1 − X)^{−24} vaut
  24 (`coeff_one_route`).

`#print axioms` sur chaque théorème (`Audit.lean`) : `[propext, Classical.choice, Quot.sound]`.

Le module relie la définition `p24` (un pli sur des listes, `DualScaleDyons/DMVV.lean`) au produit. Jusqu'à n = 5, `p24` n'est
donc plus seulement une liste d'entiers.

## Ce que ce module ne prouve pas

- Le produit infini ∏_{r≥1} (1 − X^r)^{−24} n'est pas défini ici. Q2 tient lieu de limite pour les coefficients, mais aucun objet
  « produit infini » n'existe dans le module (voir la forme B de la proposition, qui attend la bibliothèque de q-séries).
- Que p₂₄(n) compte les partitions en 24 couleurs, ni que ce sont les nombres d'Euler de Hilbⁿ(K3) (nombres de Göttsche) :
  Tier L.
- Le produit triple de Jacobi, le théorème pentagonal, les identités de Rogers–Ramanujan.
- Rien sur 1/Φ₁₀, sur les dyons ni sur les trous noirs.
- Les valeurs au-delà de n = 5 (Q2 est général, Q1 s'arrête à 5).

## Provenance

Preuves écrites par un sous-agent dans un brouillon hors dépôt, recompilées par le coordinateur, puis généralisées de
l'exposant 24 à e + 1 pour le contrôle sur l'exposant. Gates passés le 2026-12-06 :
- G1 : `lake build QSeriesBridge`, code de sortie 0 ;
- G2 : `sorry_grep`, 0 ;
- G3 : `axiom_audit`, 15 théorèmes audités, 0 en échec ;
- G4 : `statement_lock --check`, 0, avec 21 déclarations ajoutées et aucune modifiée.

Les gates ont d'abord été vus échouer :
- un `sorry` injecté donne G1 0, G2 1 et G3 1 (`sorryAx`) ;
- une mutation de `P24NegativeControl` donne G4 1 (`CHANGED`).

Personne d'autre n'a relu les preuves.

---
Generated-by: Claude (Opus 5.5) + sous-agent | Verified-by: recompilation par le coordinateur et gates G1–G4 | Reviewed-by: Xavier
(gel des énoncés le 2026-12-06)
