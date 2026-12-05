# Énoncés P0 proposés au gel — 5 décembre 2026

> **Note datée du 2026-12-05 : GELÉ.** Xavier a choisi « Geler tel quel » (hq conservé dans FK) et a confirmé que le WP4
> vise le §7.2 de la v2. Les énoncés sont dans `DualScaleP0/Statements.lean`. Le texte ci-dessous est laissé tel qu'il a été
> proposé.

**Statut : PROPOSÉ, NON GELÉ.** Les règles du plan de travail (`docs/RAPPORT_CLAUDE_CODE_2026-12.md`, §0, et `CLAUDE.md`) disent :
« énoncés gelés dans `Statements.lean` ; l'agent ne fournit que preuves, certificats et contrôles ». Ce document propose donc des
énoncés à Xavier. Aucun n'entre dans `Statements.lean` ni dans la bibliothèque avant son gel. Aucune preuve n'est commitée ici.

Pour chaque énoncé, j'ai vérifié dans un fichier brouillon hors dépôt (`import Mathlib`, Lean v4.34.0-rc2, Mathlib du dépôt)
qu'il est bien typé et qu'il se prouve sans `sorry`. Le résultat de cette vérification figure à la fin du document. Cela ne
remplace pas le gel : un énoncé prouvable peut être mal choisi.

Sources épinglées dans `papers/foundations/` (voir `MANIFEST.md`) : la prépublication de Chandrasekaran, arXiv 2611.34924, en
trois versions. Les versions diffèrent par la numérotation et par la dérivation, ce qui compte pour WP1 et WP4.

| version | date | sha256 du PDF |
|---|---|---|
| v1 | 25 nov. 2026 | `d17caccbee57cfbee6fc2eeed2e5a53467c9401be979fd2952aa2bf92d5443af` |
| v2 | 30 nov. 2026 | `ff2372d9715a2dbca6931dde451536e5244974763c16e317ea05d122bbd6606b` |
| v3 | 3 déc. 2026 | `653b134dbe2207d98186a35152bac7cb935c419105a494d6e42f234817466371` |

Le mémo « Chandrasekaran × SocrateAI », qui définit WP1 à WP7 et D2, n'est toujours dans aucun dépôt. Les énoncés ci-dessous
suivent le texte du rapport et de l'article ; là où le mémo pourrait dire autre chose, c'est signalé.

## 1. WP1 — chaîne arithmétique du coefficient logarithmique (Tier A visé pour l'arithmétique seule)

**Source.** Le rapport dit « 257/302 donne 106/45 ». C'est la relation (5.69) de la v1 (`2611_34924v1.txt`, l. 3320), (5.74) de
la v2 (l. 3725) : q/(2(1−q)) − 1/2 = 106/45, avec q = 257/302 donné par (5.68) v1 (l. 3308). La v3 suit une autre route :
c_D = 167/90 + 1 = 257/90 (5.95), q = 257/302, c_M = c_D − 1 + 1/2 = 106/45 (5.104).

```lean
theorem wp1_chain :
    ((257 : ℚ) / 302) / (2 * (1 - 257 / 302)) - 1 / 2 = 106 / 45

theorem wp1_q_unique (q : ℚ) (hq : q ≠ 1) :
    q / (2 * (1 - q)) - 1 / 2 = 106 / 45 ↔ q = 257 / 302
```

- **Contrôle négatif :** `((1 : ℚ) / 2) / (2 * (1 - 1 / 2)) - 1 / 2 ≠ 106 / 45`.
- **Contrôle positif (route indépendante, v3) :** avec `cD := 167/90 + 1`, `2 * cD / (1 + 2 * cD) = 257 / 302 ∧ cD - 1 + 1/2 = 106/45`.
- **Ce que ce module ne prouve pas :**
  - que 106/45 est le coefficient de Sen : c'est l'affirmation de Chandrasekaran, Tier L, et Sen n'est pas épinglé ici ;
  - que la dérivation physique de q est correcte ;
  - rien sur la gravité quantique.

## 2. WP4 — unicité de l'état par densité (Tier A visé pour l'énoncé abstrait)

**Source.** Le rapport renvoie à « la question ouverte §7.2 ». C'est le §7.2 de la **v2**, « Uniqueness of the physical
extension » (`2611_34924v2.txt`, l. 4075–4088) : « To establish uniqueness, it would suffice to show that the prescribed overlaps
fix ω on products of sources whose span is norm dense in A. Continuity would then fix it on the full algebra. » Dans la v3, ce
passage est devenu le §7.1, et le §7.2 traite du spectre de l'horloge. **À confirmer par Xavier : le WP4 vise bien ce passage.**

```lean
theorem wp4_unique_by_density {A : Type*} [NormedAddCommGroup A] [NormedSpace ℂ A]
    (S : Set A) (hdense : Dense (Submodule.span ℂ S : Set A))
    (ω₁ ω₂ : A →L[ℂ] ℂ) (hagree : ∀ s ∈ S, ω₁ s = ω₂ s) : ω₁ = ω₂
```

- **L'hypothèse nommée :** `hdense`, la densité en norme de l'espace engendré par les produits de sources. C'est ce que la
  question ouverte demande de démontrer. La continuité est portée par le type `A →L[ℂ] ℂ`.
- **Avertissement honnête :** l'énoncé est le lemme de Mathlib `ContinuousLinearMap.ext_on`. Le contenu Tier A est donc
  mince ; sa valeur est de rendre explicite que la question se réduit à `hdense`. Un énoncé plus fidèle porterait sur un
  état d'une C*-algèbre (positivité, normalisation, forme ω(a†b)). Je ne le propose pas sans le mémo.
- **Contrôle négatif :** sans densité, la conclusion tombe : `S = ∅` dans `ℂ`, `ω₁ = id`, `ω₂ = 0`.
- **Contrôle positif proposé (non écrit) :** `S = Set.univ`.
- **Ce que ce module ne prouve pas :**
  - que les produits de sources de l'article sont denses (c'est la question ouverte) ;
  - que ω est un état ;
  - rien sur la v3 §7.2 (spectre de l'horloge).

## 3. D2 (a) — transition forcée au point auto-dual (Tier A visé)

**Source.** Énoncé recopié tel quel du rapport, §2 ter. Le même énoncé attend déjà son gel dans la ROADMAP du dépôt
DualScaleSimulator.

```lean
theorem forced_transition_at_geometric_mean {a L : ℝ} (ha : 0 < a) (hL : 0 < L)
    (φ : ℝ → Bool)
    (hmono : ∀ x y, 0 < x → x ≤ y → φ x ≤ φ y)
    (hswap : ∀ ℓ, 0 < ℓ → ℓ ≠ Real.sqrt (a * L) → φ (a * L / ℓ) = !φ ℓ) :
    (∀ ℓ, 0 < ℓ → ℓ < Real.sqrt (a * L) → φ ℓ = false) ∧
    (∀ ℓ, Real.sqrt (a * L) < ℓ → φ ℓ = true)
```

- **Contrôle négatif (celui du rapport, formalisé) :** avec `hswap` remplacé par `φ (a*L/ℓ) = φ ℓ`, la fonction constante
  `true` satisfait les hypothèses et la première conclusion est fausse. La formulation brouillon est une disjonction avec le
  cas dégénéré `√(aL) ≤ 0`, à simplifier au gel.
- **Contrôle positif proposé (non écrit) :** φ ℓ = (√(aL) < ℓ) satisfait les hypothèses.
- **D2 (b) et (c)**, l'observable fonction de |log(ℓ/s)| et S_XX = S_X̃X̃ au point auto-dual, ne sont pas proposés : le rapport
  ne définit pas l'observable, ni S. Il faut le mémo.
- **Ce que ce module ne prouve pas :** qu'un système physique satisfait `hswap` (la règle « qu'est-ce qui se condense ? » est
  Tier C) ; rien sur l'échelle Planck–Hubble (la quarantaine de α′ = ℓ_P c/H₀ reste en vigueur).

## 4. Point fixe de la dualité FK (§2 quater ; Tier A visé)

**Source.** Énoncé recopié tel quel du rapport, §2 quater. La criticité elle-même reste Tier L (arXiv 2512.05867, non épinglé ici).

```lean
theorem fk_selfdual_point {q p : ℝ} (hq : 0 < q) (hp0 : 0 < p) (hp1 : p < 1)
    (hfix : p / (1 - p) = q / (p / (1 - p))) :
    p = Real.sqrt q / (1 + Real.sqrt q)
```

- **Remarque :** l'hypothèse `hq` n'est pas utilisée par la preuve (x² = q avec x > 0 l'entraîne). Le linter le signale.
  Garder `hq` ou non est un choix de lisibilité, à faire au gel.
- **Contrôle négatif (celui du rapport) :** q = 4, p = 1/2 ne satisfait pas `hfix`.
- **Contrôle positif proposé (non écrit) :** q = 1 donne p = 1/2.
- **Ce que ce module ne prouve pas :** la criticité au point auto-dual ; tout lien avec la double échelle.

## 5. Où ces énoncés vivraient après le gel (à décider)

Proposition : un module `DualScaleP0/` avec `Statements.lean` (énoncés gelés, verrouillés par `tools/statement_lock.py`),
`Proofs/*.lean` (une preuve par énoncé) et `Controls/*.lean` (contrôles positifs et négatifs), plus un README avec la section
« Ce que ce module ne prouve pas ». L'axiome-audit doit rester à {propext, Classical.choice, Quot.sound}.

## 6. Vérification brouillon (hors dépôt, 2026-12-05)

- Fichier : `/mnt/disks/disk-socrateai-local-1/leanmaster/scratch/p0_proposal_2026-12-05/P0Scratch.lean` (hors dépôt, sha256
  `c6fbcec6ff3d182a9223af30cd8dff47d4c4172991ad0366b711ac9a94fe017c`), compilé par `lake env lean` depuis la racine du dépôt.
- Contenu : les dix déclarations nommées ci-dessus, soit les quatre énoncés WP1 (avec leurs contrôles), WP4 et son contrôle,
  D2 (a) et son contrôle négatif, FK et son contrôle négatif. Les contrôles positifs « proposés (non écrits) » n'y sont pas.
- **Code de sortie 0**, un seul avertissement (`hq` inutilisé dans `fk_selfdual_point`). Aucun `sorry` dans le fichier.
- `#print axioms` sur les dix : chacune dépend de `[propext, Classical.choice, Quot.sound]`, rien d'autre.
- Producteur = vérificateur pour ce brouillon : aucune seconde partie n'a relu les preuves. Ce n'est pas le gate du dépôt ; il
  sera passé (build de la bibliothèque, `sorry_grep`, `axiom_audit`, `statement_lock`) après le gel, sur les fichiers commités.

---
Generated-by: Claude (Opus 5.5), 2026-12-05 | Verified-by: compilation brouillon décrite au §6, pas de vérificateur tiers |
Reviewed-by: Xavier N (en attente du gel)
