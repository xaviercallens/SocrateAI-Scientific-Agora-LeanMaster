# Pont q-séries (P1 #7) : énoncés proposés au gel, 6 décembre 2026

*Note datée du 2026-12-06 : la forme A a été **GELÉE** par Xavier (« Geler + contrôle sur l'exposant »), dans le module `QSeriesBridge/` ; voir son README. La forme B reste une proposition.*

**Statut initial : PROPOSÉ, NON GELÉ.** Le plan de travail (`docs/RAPPORT_CLAUDE_CODE_2026-12.md`, §2 point 7 et prompt « Agent
Q-séries » au §3) demande d'importer la bibliothèque de q-séries épinglée, puis de réécrire le produit qui donne 1, 24, 324, 3200 sous
forme de théorème, avec un contrôle négatif. On vise le Tier A pour l'arithmétique seulement ; rien n'est dit sur les trous noirs.
Ce document propose des énoncés à Xavier. Aucun n'entre dans la bibliothèque avant son gel, et aucune preuve n'est commitée ici.

## 1. La bibliothèque de q-séries : deux obstacles avant toute importation

**Source.** Lau, Lee et Ono, « Formalized q-series: The Rogers–Ramanujan Identities and Beyond », arXiv 2607.01544. Le code est
dans le dépôt `github.com/AxiomMath/RogersRamanujan`, lu au commit `dd2ad2fe532b84a189812a30e3d3aec15a87eb60` (dernier push
le 2026-11-24).

On y trouve le produit triple de Jacobi (`jacobi_triple_product`, `jacobi_triple_product_hasSum`), le théorème pentagonal
(`pentagonal_number_theorem`, avec sa forme dans `ℤ⟦X⟧` : `hasSum_qPochhammerInf_self_powerSeries`), les identités de
Rogers–Ramanujan et le lemme de Bailey. Il définit aussi le symbole `(a; q)_∞` (`qPochhammerInf`) et l'inverse « à valeur poubelle »
`bInv`.

1. **Version.** Le dépôt est sur `leanprover/lean4:v4.36.0`, avec Mathlib `fc4f59e5…` (son `lean-toolchain` et son
   `lake-manifest.json` ; son README dit « Lean and Mathlib version 4.36.0 »). LeanMaster est en `v4.34.0-rc2`. Une dépendance Lake
   directe est impossible sans aligner les deux toolchains.
2. **Licence.** Le dépôt n'a **aucun fichier de licence** : l'arbre du commit contient zéro chemin avec « licen », et l'API GitHub
   renvoie `license: null`. Sans licence, on ne peut ni copier ce code dans nos dépôts ni le redistribuer. Une dépendance Lake
   (téléchargement depuis leur dépôt, sans copie) est moins problématique, mais les droits d'usage restent flous.

Conséquence : je propose deux formes du pont. La forme A est utilisable tout de suite avec Mathlib seul. La forme B s'appuie sur la
bibliothèque, une fois les deux obstacles levés.

## 2. Forme A : Mathlib seul, toolchain actuelle (Tier A visé)

**Ce qui existe déjà.** `DualScaleDyons/DMVV.lean` l. 139 définit `p24` par un pli sur des listes d'entiers. Son commentaire dit
« coefficient of qⁿ in Π (1 − qᵏ)^{−24} », mais aucun théorème ne relie `p24` à un produit. Le théorème `p24_values` (l. 146) dit
seulement que la liste vaut `[1, 24, 324, 3200, 25650, 176256]`, par `decide`. C'est exactement ce que le point 7 veut remplacer :
« pour que les identités de produit soient des théorèmes et non des listes d'entiers ».

```lean
open PowerSeries

/-- Q1 : les coefficients du produit tronqué ∏_{r=1}^{5} (1 − X^r)^{−24} sont p₂₄(0), …, p₂₄(5). -/
def P24ProductValues : Prop :=
  ∀ n, n ≤ 5 → coeff n (∏ r ∈ Finset.Icc 1 5, ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ 24) =
    ((DualScaleDyons.p24 n : ℤ) : ℚ)

/-- Q2 : la troncature est sans effet ; le coefficient n ne dépend pas des facteurs r > n. -/
def P24ProductStable : Prop :=
  ∀ n M, n ≤ M → coeff n (∏ r ∈ Finset.Icc 1 M, ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ 24) =
    coeff n (∏ r ∈ Finset.Icc 1 n, ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ 24)

/-- Q3 (contrôle négatif) : 3201 n'est pas le coefficient de X³. -/
def P24NegativeControl : Prop :=
  coeff 3 (∏ r ∈ Finset.Icc 1 5, ((1 - X ^ r : ℚ⟦X⟧)⁻¹) ^ 24) ≠ 3201
```

- **Q1 et Q2 ensemble** disent que, pour tout n ≤ 5, le coefficient de Xⁿ dans *tout* produit tronqué assez long vaut `p24 n`. Comme
  le produit infini n'est pas défini dans Mathlib v4.34, Q2 joue le rôle de la limite.
- **Contrôle positif :** Q1 lui-même, avec les valeurs de `p24_values`. Pour le cas n = 1, une route indépendante existe : seul le
  facteur r = 1 contribue, et le coefficient vaut `choose 24 23 = 24` (`invOneSubPow` de Mathlib).
- **Choix à faire au gel :**
  - ℚ ou ℤ. Sur ℚ, `⁻¹` est l'inverse du corps des séries. Sur ℤ, il faudrait `invOneSubPow` ou des unités, ce qui est plus lourd
    à lire.
  - L'ordre : n ≤ 5 (comme `p24_values`) ou n ≤ 3 (les quatre nombres du rapport).
  - Garder `p24` comme membre de droite (cela relie le code existant) ou une liste littérale (énoncé autonome).
- **Ce que la forme A ne prouve pas :**
  - que p₂₄(n) compte les partitions en 24 couleurs ;
  - que ce sont les nombres d'Euler de Hilbᵏ(K3), c'est-à-dire les nombres de Göttsche (Tier L) ;
  - le produit triple de Jacobi ;
  - quoi que ce soit sur les trous noirs ou sur 1/Φ₁₀.

## 3. Forme B : au-dessus de la bibliothèque (après alignement de la toolchain et clarification de la licence)

```lean
open scoped QTheory
/-- Q1′ : le produit infini (X; X)_∞^{−24} de la bibliothèque a pour coefficients p₂₄. -/
def P24InfiniteProduct : Prop :=
  ∀ n, n ≤ 5 → PowerSeries.coeff n ((bInv (PowerSeries.X; PowerSeries.X)_∞) ^ 24 : ℤ⟦X⟧) = DualScaleDyons.p24 n
```

- **Produit triple de Jacobi :** on ne le ré-énonce pas. On l'importe tel quel (`jacobi_triple_product`) et on le cite dans un
  module pont. Ré-énoncer un théorème déjà prouvé ailleurs ne crée aucun contenu nouveau.
- **Ce qu'il faudrait pour la forme B :**
  - soit monter LeanMaster en v4.36, ce qui est un gros changement, à tester sur toute la bibliothèque ;
  - soit créer un petit projet Lake séparé en v4.36, qui dépend de la bibliothèque et de rien d'autre de chez nous ;
  - et dans les deux cas, une licence explicite des auteurs (Axiom Math), ou leur accord.

## 4. Où vivraient ces énoncés après le gel

Je propose un module `QSeriesBridge/` sur le modèle de `DualScaleP0/` :
- `Statements.lean`, verrouillé par `tools/statement_lock.py` ;
- `Proofs.lean` et `Controls.lean` ;
- un README avec la section « Ce que ce module ne prouve pas » ;
- une cible `lean_lib` qui n'est pas une cible par défaut.

L'audit des axiomes doit rester à `{propext, Classical.choice, Quot.sound}`.

## 5. Vérification brouillon (hors dépôt, 2026-12-06)

- **Fichier :** `/mnt/disks/disk-socrateai-local-1/leanmaster/scratch/qseries_proposal_2026-12-06/QScratch.lean`, compilé par
  `lake env lean` depuis la racine du dépôt (Lean v4.34.0-rc2).
- **Typage :** les trois énoncés de la forme A sont bien typés (`#check` : `Prop`), avec un code de sortie 0.
- **Prouvabilité : les trois énoncés de la forme A se prouvent.** Le fichier fait 129 lignes, sha256 `633dbf1b7fda5829…`. Les
  lignes 1 à 25 (les énoncés) sont inchangées ; les preuves sont ajoutées à la suite. Il ne contient ni `sorry`, ni `axiom`, ni
  `native_decide`, ni `decide +kernel`, ni `set_option`.
  - **Code de sortie 0** avec `lake env lean -DmaxHeartbeats=1000000` (environ 8 s).
  - `#print axioms` sur `p24ProductValues`, `p24ProductStable` et `p24NegativeControl` : `[propext, Classical.choice, Quot.sound]`.
  - **Stratégie :**
    - `(1 − X^r)⁻¹ = expand r (mk 1)`, puis `((1 − X^r)⁻¹)^24 = mk (k ↦ si r ∣ k alors choose (23 + k/r) 23 sinon 0)`, via
      `invOneSubPow` et `coeff_expand` ;
    - le produit tronqué vaut `mk (P M)`, où `P` est une convolution calculable sur ℕ, ce qui se montre par récurrence sur M ;
    - les valeurs de `P 5` s'obtiennent par `decide` et sont confrontées à `p24_values` ;
    - Q2 se démontre par `Nat.le_induction`, parce que les coefficients 1 à r − 1 du facteur r sont nuls.
- **Producteur ≠ vérificateur :** un sous-agent a écrit les preuves ; je les ai recompilées moi-même, avec le même code de sortie 0
  et la même sortie de `#print axioms`. Personne d'autre n'a relu les preuves.
- **Remarques, à trancher au gel :**
  - Q3 est un contrôle négatif faible : il découle de Q1 (le coefficient vaut 3200) et ne teste que 3200 ≠ 3201. Je propose
    d'ajouter un contrôle qui teste l'exposant, par exemple « le coefficient de X³ dans ∏(1 − X^r)^{−23} n'est pas 3200 »
    (la valeur attendue est p₂₃(3) = 2852 : calcul exact en Python, recoupé par la formule fermée C(k+2, 3) + k² + k, qui donne 2852 pour k = 23 et 3200 pour k = 24). Cet énoncé n'est pas encore écrit.
  - Q2 est trivial pour n = 0 (le produit vide vaut 1). C'est sans gravité.
  - Q1 relie le produit à `p24`, la définition par pli sur des listes ; ce théorème rend précisément `p24` digne de confiance
    jusqu'à n = 5.
- **Forme B :** non compilée, faute de toolchain v4.36. Ses énoncés sont recopiés à partir des noms lus dans les fichiers de la
  bibliothèque (`Defs.lean`, `JacobiTripleProduct/Basic.lean`, `Pentagonal.lean`, au commit ci-dessus).

## 6. Décisions demandées à Xavier

1. Geler la forme A telle quelle, ou avec les variantes du §2 (ℚ ou ℤ, n ≤ 5 ou n ≤ 3, `p24` ou liste littérale).
2. Bibliothèque : écrire aux auteurs pour la licence, ou attendre ; et choisir entre la montée en v4.36 et un projet pont séparé.

---
Generated-by: Claude (Opus 5.5), 2026-12-06 | Verified-by: typage par compilation brouillon (§5), pas de vérificateur tiers |
Reviewed-by: Xavier (en attente du gel)
