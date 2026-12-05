# DualScaleP0 — tâches P0 du plan de travail de décembre 2026

Énoncés gelés par Xavier Callens le 5 décembre 2026 (« Geler tel quel », à partir de
`docs/STATEMENTS_P0_PROPOSAL_2026-12-05.md`). Cible du WP4 décidée le même jour : le §7.2 de la v2 de Chandrasekaran
(« Uniqueness of the physical extension »).

| fichier | contenu | qui peut le modifier |
|---|---|---|
| `Statements.lean` | les cinq énoncés gelés, sous forme de définitions `Prop` verrouillées par `tools/statement_lock.py` | Xavier seulement (nouveau gel) |
| `Proofs.lean` | une preuve par énoncé | agents |
| `Controls.lean` | un contrôle négatif et un contrôle positif par énoncé | agents |
| `Audit.lean` | `#print axioms` sur chaque déclaration (hors bibliothèque : `lake env lean DualScaleP0/Audit.lean`) | agents |

| énoncé | preuve | tier | source |
|---|---|---|---|
| `WP1Chain` | `wp1_chain` | A (arithmétique) | Chandrasekaran 2611.34924 v1 (5.68)–(5.69), `papers/foundations/2611_34924v1.txt` l. 3308–3320 |
| `WP1QUnique` | `wp1_q_unique` | A (arithmétique) | idem |
| `WP4UniqueByDensity` | `wp4_unique_by_density` | A (énoncé abstrait) | v2 §7.2, `2611_34924v2.txt` l. 4075–4088 |
| `ForcedTransitionAtGeometricMean` | `forced_transition_at_geometric_mean` | A (énoncé) ; sa lecture physique est C | rapport §2 ter |
| `FKSelfdualPoint` | `fk_selfdual_point` | A (énoncé) ; la criticité est L | rapport §2 quater |

Construire : `lake build DualScaleP0`. Axiomes autorisés : `propext`, `Classical.choice`, `Quot.sound` ; pas de `sorry`,
pas d'`axiom`.

## Ce que ce module ne prouve pas

- **WP1** : que 106/45 est le coefficient de Sen, ni que la dérivation physique de q = 257/302 est correcte. Seule l'arithmétique
  qui relie les deux nombres est vérifiée. L'accord avec Sen est l'affirmation de Chandrasekaran (Tier L ; Sen n'est pas épinglé
  ici). L'article n'est pas évalué par les pairs, et un commentaire (Mogni, arXiv 2611.40520) conteste son résultat central.
- **WP4** : que les produits de sources de l'article sont denses dans l'algèbre. C'est précisément la question ouverte ; le module
  montre seulement qu'elle est la seule hypothèse nécessaire, au niveau d'un énoncé abstrait sur des fonctionnelles linéaires
  continues. L'énoncé est le lemme de Mathlib `ContinuousLinearMap.ext_on` ; il ne dit rien de la positivité ni de la
  normalisation d'un état.
- **D2 (a)** : qu'un système physique satisfait l'hypothèse d'échange `hswap`. La règle « qu'est-ce qui se condense ? » qui la
  motive est Tier C. Rien sur l'échelle Planck–Hubble : la quarantaine de α′ = ℓ_P c/H₀ reste en vigueur. D2 (b) et (c) ne sont
  pas formalisés (le rapport ne définit ni l'observable ni S).
- **FK** : la criticité au point auto-dual (Tier L, arXiv 2512.05867, non épinglé ici), ni aucun lien avec la double échelle.
- Rien sur la gravité quantique, les trous noirs ou la cosmologie.
