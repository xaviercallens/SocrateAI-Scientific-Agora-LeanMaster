# Pont q-séries v4.36 (`bridges/qseries_v436/`)

> Note datée du 2026-12-06 : la bibliothèque s'appelait d'abord `QSeriesBridge` ; renommée `QSeriesBridgeV436` pour ne pas la confondre avec le module `QSeriesBridge/` de LeanMaster (forme A gelée, Lean v4.34, sans dépendance à cette bibliothèque), qui obtient les mêmes six coefficients par une route indépendante.

Petit projet Lake **séparé** (sa propre chaîne d'outils, son propre `lakefile.toml`), qui dépend de la
bibliothèque de q-séries `AxiomMath/RogersRamanujan` (arXiv 2607.01544) et y vérifie un énoncé « pont ».
Décision du propriétaire, 2026-12-06 : « projet pont ; on verra la question ouverte de licence après ».

Ce répertoire **ne fait pas partie** de la construction de LeanMaster : le `lakefile.lean` de LeanMaster ne
le référence pas (ses bibliothèques ont des racines explicites), et LeanMaster reste sur Lean v4.34.0-rc2.

Ne pas confondre avec la bibliothèque `QSeriesBridgeV436` de la branche LeanMaster
`docs/qseries-bridge-proposal-2026-12-06` (Lean v4.34.0-rc2, à l'intérieur de LeanMaster, sans dépendance à
`RogersRamanujan`) : même nom de module racine, projets distincts, aucune construction ne voit les deux.

## Versions

| élément | valeur |
|---|---|
| Lean | `leanprover/lean4:v4.36.0` |
| Mathlib | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (tag `v4.36.0`, même commit que le manifeste de la bibliothèque) |
| `AxiomMath/RogersRamanujan` | commit épinglé `dd2ad2fe532b84a189812a30e3d3aec15a87eb60` |

Le `lake-manifest.json` fourni fige aussi les dépendances transitives (batteries, aesop, Qq, etc.) aux mêmes
révisions que la bibliothèque ; il ne contient que des URL et des numéros de commit.

## Licence : aucune licence

Le dépôt `AxiomMath/RogersRamanujan` n'a **aucune licence** (pas de fichier `LICENSE` ; l'API GitHub renvoie
`license: null`). Règles suivies ici :

- **ne rien copier** : aucun fichier, aucune ligne, aucun énoncé de la bibliothèque n'est recopié, vendu
  (« vendored ») ou commité ici ;
- **dépendance Lake seulement** : la bibliothèque est téléchargée par `lake` dans `.lake/packages/`, qui est
  ignoré par git ;
- **question ouverte** : voir le brouillon de mail aux auteurs,
  `docs/MAIL_DRAFT_QSERIES_LICENCE_2026-12-06.md` sur la branche `docs/qseries-bridge-proposal-2026-12-06`
  (non envoyé ; c'est au propriétaire de l'envoyer).

## Contenu

`QSeriesBridgeV436/Bridge.lean` :

1. `#check` de `jacobi_triple_product` et de `hasSum_qPochhammerInf_self_powerSeries` (cités, non réénoncés),
   plus un `example` qui applique le théorème pentagonal de la bibliothèque au terme `(X; X)_∞` de ce fichier :
   c'est la garde qui montre qu'on parle bien du même produit infini, avec la même topologie.
2. Le théorème

   ```lean
   theorem p24_infinite_product : ∀ n, n ≤ 5 →
       PowerSeries.coeff n ((bInv (PowerSeries.X; PowerSeries.X)_∞ : ℤ⟦X⟧) ^ 24) =
         [1, 24, 324, 3200, 25650, 176256].getD n 0
   ```

   L'énoncé est celui demandé, sans changement mathématique. Seul le contexte est fixé : `open PowerSeries`
   (notation `ℤ⟦X⟧`), `open scoped QTheory` (notation `(a; q)_∞`) et
   `open scoped PowerSeries.DiscreteTopology`. Cette dernière ouverture choisit la topologie de `ℤ⟦X⟧`
   (topologie produit, `ℤ` discret), celle que la bibliothèque utilise pour ses énoncés sur les séries
   formelles. Sans topologie, `(X; X)_∞` ne s'élabore pas ; avec une autre topologie, ce serait un autre terme.
3. `#print axioms` pour chaque théorème.

Schéma de la preuve (tout est dans le fichier) :

- `(X; X)_n ≡ (X; X)_6 (mod X⁶)` pour `n ≥ 6`, par récurrence ;
- d'où `(X; X)_∞ ≡ (X; X)_6 (mod X⁶)`, via la convergence des produits partiels de la bibliothèque
  (`tendsto_qPochhammer_qPochhammerInf`) lue coefficient par coefficient ;
- `(X; X)_6 ≡ 1 - X - X² + X⁵ (mod X⁶)`, cofacteur explicite vérifié par `ring` ;
- partie purement algébrique (`coeff_bInv_pow24_of_congr`) : pour toute unité `E ≡ 1 - X - X² + X⁵`,
  `E²⁴ · Q ≡ 1 (mod X⁶)` avec `Q = 1 + 24X + 324X² + 3200X³ + 25650X⁴ + 176256X⁵` (chaîne de carrés, cofacteurs
  calculés hors Lean avec sympy puis vérifiés par `ring`), donc `bInv E ^ 24 = Q - X⁶ · (…)` ;
- `(X; X)_∞` est une unité (`isUnit_qPochhammerInf` de la bibliothèque).

Axiomes (sortie de `#print axioms`, identique pour les 8 théorèmes du fichier et pour les deux théorèmes cités) :
`[propext, Classical.choice, Quot.sound]`. Ni `sorry`, ni `axiom`, ni `native_decide`.

## Construire

Depuis ce répertoire (ou depuis la copie de travail sur le disque de données,
`/mnt/disks/disk-socrateai-local-1/leanmaster/qseries_bridge_v436/`) :

```bash
elan toolchain install leanprover/lean4:v4.36.0   # si besoin
lake exe cache get                                # oléans de Mathlib, ne pas compiler Mathlib
nice -n 19 env LEAN_NUM_THREADS=2 lake build QSeriesBridgeV436
```

Le premier `lake build` compile la bibliothèque `RogersRamanujan` (92 fichiers ; environ 2 min 40 s sur 2
cœurs) ; ensuite le pont seul prend quelques secondes. Le dossier `.lake/` (environ 7,5 Go avec Mathlib) est
ignoré par git : mettez le projet sur le disque de données, pas sur le disque racine.

## Ce que ce module ne prouve pas

- Il ne prouve rien au-delà du coefficient `X⁵` : ni une formule générale pour les coefficients de
  `((q; q)_∞)⁻²⁴`, ni leur lien avec la fonction de partition des 24 couleurs `p₂₄(n)` (le nom
  `p24_infinite_product` est un nom, pas un théorème sur `p₂₄`).
- Il ne relie pas ce produit infini à `η(τ)⁻²⁴`, au discriminant modulaire, à la fonction τ de Ramanujan, au
  genre elliptique de K3, à la moonshine, ni à aucune grandeur physique.
- Il ne réénonce ni ne reprouve le triple produit de Jacobi ou le théorème pentagonal : il les cite.
- Il ne vérifie pas la bibliothèque `AxiomMath/RogersRamanujan` elle-même : on fait confiance à sa
  construction au commit épinglé (`#print axioms` ne montre que les trois axiomes standard pour les deux
  théorèmes cités, ce qui exclut `sorry` et `native_decide` dans leurs dépendances, rien de plus).
- Il ne règle pas la question de licence.
- Producteur = vérificateur : écrit et vérifié par la même session (noyau Lean comme seul juge) ; pas de
  relecture par un tiers.
