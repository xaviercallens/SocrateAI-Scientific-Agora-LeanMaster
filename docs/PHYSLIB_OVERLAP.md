# Recouvrement LeanMaster / Physlib

- **Date** : 2026-12-05.
- **Demande** : `docs/RAPPORT_CLAUDE_CODE_2026-12.md`, section 1.1, paquet P0 point 4, et prompt « Agent Veille » de la section 3.
- **Dépôt Physlib inspecté** : https://github.com/leanprover-community/physlib, branche `master`.
- **Commit Physlib épinglé** : `22985cd1281c320ebf6a3dc30a2032c5b55ae83d`, daté du 2026-12-05T05:52:48Z (« feat(QuantumMechanics): basic properties of `unitaryConj` (#2277) »).
- **Base LeanMaster** : `78b5a451e31bc24c682efb3522c81b8b42d8c567`, branche `docs/physlib-overlap-2026-12-05`.
- **Statut** : inventaire documentaire, sans code Lean. Aucune conclusion physique.
- **Tiers** : les verdicts sont des jugements d'agent (Tier C). Les affirmations sur le contenu de Physlib sont lues dans le dépôt au commit `22985cd`. Elles ne sont pas épinglées sous `papers/foundations/`.

Tous les chemins Physlib cités ci-dessous existent au commit `22985cd`. Les chemins LeanMaster sont relatifs à la racine du dépôt, au commit `78b5a45`.

## 1. Méthode

### 1.1 Où est Physlib

- Les anciennes adresses `HEPLean/PhysLean`, `HEPLean/HepLean` et `lean-phys-community/PhysLean` redirigent toutes vers `leanprover-community/physlib` (vérifié avec `gh api repos/<owner>/<repo>`).
- `leanprover-community/PhysLean` et `lean-phys-community/physlib` répondent 404.
- Le dépôt déclare `https://physlib.io` comme page d'accueil.
- Le dépôt a été cloné avec `git clone --depth 1` hors du worktree.
- Il contient trois bibliothèques Lean (`lakefile.toml`) :
  - `Physlib` : 753 fichiers `.lean` ;
  - `PhyslibAlpha` : 870 fichiers, la zone à relecture allégée ;
  - `QuantumInfo` : 81 fichiers.
- Dossiers de premier niveau :
  - `Physlib/` : ClassicalFieldTheory, ClassicalMechanics, CondensedMatter, Cosmology, Electromagnetism, FluidDynamics, LatticeQFT, Mathematics, Meta, Optics, Particles, ProbabilisticTheory, QFT, QuantumMechanics, Relativity, SpaceAndTime, StatisticalMechanics, StringTheory, Thermodynamics, Units ;
  - `PhyslibAlpha/` : ClassicalFieldTheory, ClassicalMechanics, CondensedMatter, Cosmology, Electromagnetism, Mathematics, Particles, ProbabilisticTheory, QuantumMechanics, Relativity, SpaceAndTime ;
  - `QuantumInfo/` : Capacity, Channels, ClassicalInfo, Entropy, ForMathlib, Measurements, Operators, ResourceTheory, States.
- Physlib utilise Lean `v4.36.0` et Mathlib `v4.36.0`. LeanMaster utilise `v4.34.0-rc2` des deux.

### 1.2 Lean-QuantumInfo est-il fusionné ?

Oui, d'après trois sources concordantes :

- `README.md` de Physlib, ligne 195 : « Physlib was formed by merging the general physics Lean library PhysLean (formerly called HepLean) with the quantum-information library Lean-QuantumInfo ».
- Le dossier `QuantumInfo/` est une cible par défaut : `lakefile.toml`, ligne 9, `defaultTargets = ["Physlib", "QuantumInfo"]`. Son fichier racine `QuantumInfo.lean` est signé Alex Meiburg, qui maintient Lean-QuantumInfo.
- Le README de `github.com/Timeroot/Lean-QuantumInfo`, lu via `gh api`, dit : « In March 2026, it merged with PhysLean […] and formed Physlib ». Ce dépôt n'est pas archivé ; son dernier push date du 2026-11-14.

La fusion n'est pas complète :

- `README.md`, ligne 62 : « Currently a distinct codebase with its own conventions and review norms ».
- `README.md`, ligne 143 : « two essentially disjoint halves, `Physlib` and `QuantumInfo` ».

### 1.3 physlib.io

La page d'accueil a été lue. Elle se présente comme « Digitalizing Physics in Lean 4 ». Elle ne contient aucune liste thématique et ne mentionne ni QuantumInfo, ni la théorie des cordes, ni les réseaux, ni les formes modulaires. Elle renvoie vers une page « Monthly Updates ». Je ne l'ai pas ouverte. Le caractère « automatique » du rapport mensuel, affirmé en 1.1 du rapport, n'est donc **pas vérifié**.

### 1.4 Inventaire de nos modules

- Les bibliothèques sont celles déclarées dans `lakefile.lean` : `StringTheoryFoundation`, `DualScaleM24Formalization`, `DoubleFieldTheory`, `DualScaleValidation`, `StringTheoryFormalization`, `DualScaleStream2`, `DualScaleCosmology`, `DualScaleMoonshine` et `DualScaleDyons`.
- Le sujet de chaque fichier a été lu dans sa docstring d'en-tête et dans ses premières déclarations.
- **Unité de ligne du tableau** : un sous-dossier, ou un groupe de fichiers d'une bibliothèque plate. Un groupe est découpé dès que les verdicts diffèrent à l'intérieur.
- Le tableau compte 43 lignes. Elles couvrent tous les fichiers `.lean` des neuf bibliothèques. `DualScaleM24Formalization/lakefile.lean` est exclu : c'est un fichier de configuration, pas un module.

**Non inventoriés** :

- `Lean5Corpus/` : c'est une `lean_lib` par défaut, exclue sur instruction.
- `contrib/`, `prove2me_engine/`, `examples/`, `Tests/`, `tests/` et `tools/`.
- `lean4basesource/` : sous-modules vendus, non initialisés.
- `external/` n'existe pas dans ce worktree.

### 1.5 Recherche dans Physlib

Chaque ligne du tableau a été cherchée de deux façons :

- en parcourant l'arborescence `Physlib/`, `PhyslibAlpha/` et `QuantumInfo/` ;
- par `grep -E` sur tous les `.lean` de ces trois dossiers, au commit épinglé.

Ces motifs donnent **zéro fichier** :

- `Narain`, `E8|E₈|E_8`, `K3`, `unimodular`, `Lorentzian lattice|even lattice|EvenLattice|hyperbolic plane`, `Mukai` ;
- `moonshine|Mathieu|M24|M₂₄`, `theta function|thetaFunction|jacobiTheta|Jacobi theta`, `modular form|ModularForm|Eisenstein`, `eta function|Dedekind` ;
- `tadpole|Tadpole`, `dyon|Dyon|Siegel|Igusa|Φ₁₀`, `cosmic string|CosmicString`, `XY model|XYModel|Kosterlitz|BKT|vortex|Vortex`, `Cohen.*Kaplan|CKN|holograph` ;
- `swampland|Swampland`, `elliptic genus|EllipticGenus`, `Hodge|Calabi|CalabiYau`, `Virasoro|central charge|centralCharge|vertex operator`, `critical dimension|bosonic string|Polyakov|Nambu` ;
- `Fourier.Mukai|derived category`, `Kummer`, `tensor network|TensorNetwork|MPS`, `Mukhanov|inflation|Inflation`, `BPS`, `attractor|Attractor` ;
- `Fricke|Atkin|Γ₀|Gamma0`, `tachyon|Tachyon|vacuum decay|Coleman|bounce`, `Euler characteristic|eulerChar`, `orderOf|totient|crystallographic` ;
- sans distinction de casse : `tensor network|TensorNetwork|matrix product state|holographic code|error.correct`, et `crystallograph` dans `CondensedMatter/Crystal`.

Quelques motifs donnent des correspondances. Je les ai lues : ce sont des faux amis.

- `T-dual|TDual|T_dual|Buscher` trouve 7 fichiers, tous sous `Physlib/Relativity/` (`Tensors/` et `Bispinors/Pauli/ToTensor.lean`). Dans chacun, la chaîne trouvée est `T_dual`, un fragment de noms comme `contrT_dual_metricTensor_metricTensor` (`MetricTensor.lean:102`). Ce n'est pas la dualité T.
- `winding` ne trouve que le mot « Unwinding » dans une docstring : `PhyslibAlpha/ProbabilisticTheory/CStarAlgebra/ConjugationSymmetry.lean:173`.
- `Raychaudhuri` ne trouve que `Physlib/Cosmology/FLRW/Basic.lean:316-318`. Le fichier y nomme la seconde équation de Friedmann et refuse explicitement le sens « congruence de géodésiques ».
- `focusing` ne trouve que le verbe anglais, dans `Physlib/QFT/PerturbationTheory/FieldOpFreeAlgebra/Basic.lean:30`.
- `generalized metric|Courant|double field` trouve 3 fichiers, tous liés à « Courant–Fischer » :
  - `PhyslibAlpha/Mathematics/TauCeti/Analysis/InnerProductSpace/CourantFischer.lean` ;
  - `PhyslibAlpha/Mathematics/TauCeti/Analysis/InnerProductSpace/BasisSpan.lean`, qui le cite ;
  - `PhyslibAlpha/ProbabilisticTheory/Representation/Bands.lean`, qui l'importe.
- `Gram matrix|gramMatrix|Cartan matrix|cartanMatrix|root system|RootSystem` trouve 13 fichiers :
  - des matrices de Gram de doublets de Higgs (`Physlib/Particles/BeyondTheStandardModel/TwoHDM/GramMatrix.lean`) ;
  - des matrices de Gram d'incertitude et de noyaux, dans `PhyslibAlpha/ProbabilisticTheory/` ;
  - la « matrice de Maurer–Cartan » de `PhyslibAlpha/SpaceAndTime/SpaceTime/SpaceTimeAlgebra/Matrix.lean`.

  Aucune matrice de Cartan de système de racines, aucun système de racines.
- `Physlib/StringTheory/Basic.lean` se déclare lui-même « currently a place holder ». Le seul contenu réel de cordes est `Physlib/StringTheory/FTheory/SU5/` : charges, flux d'hypercharge et indices chiraux de modèles SU(5) en théorie F.
- `PhyslibAlpha/Mathematics/TauCeti/` traite de la dualité de Pontryagin, des fonctions de type positif et des représentations unitaires. Il ne contient ni fonction thêta ni fonction de Jacobi.

### 1.6 Verdicts

- **doublon** : Physlib contient le même énoncé mathématique, ou un énoncé qui le contient.
- **complémentaire** : Physlib traite le même objet (même équation, même espace, même structure) avec d'autres énoncés, de sorte que l'un des deux pourrait s'appuyer sur l'autre.
- **absent** : rien de pertinent dans Physlib. Une infrastructure générique, par exemple de l'algèbre linéaire, ne suffit pas à changer ce verdict.

Une absence établie par `grep` et par lecture de l'arborescence n'est pas une preuve d'absence (voir la section 4).

## 2. Tableau

Abréviations : STF = `StringTheoryFoundation`, STFm = `StringTheoryFormalization`, S2 = `DualScaleStream2`, M24F = `DualScaleM24Formalization`. « (hors champ) » marque un module qui n'est pas de la physique ; il est compté comme absent.

| # | Notre module (fichiers) | Sujet | Fichier(s) Physlib le(s) plus proche(s) @ `22985cd` | Verdict | Justification |
|---|---|---|---|---|---|
| 1 | `DoubleFieldTheory/GeneralizedGeometry`, `CourantAlgebroid`, `PhysicsDSL` | Géométrie généralisée O(D,D), crochet de Courant, condition de section forte de la DFT | aucun | absent | Aucune géométrie généralisée ni algébroïde de Courant ; la seule correspondance « Courant » est Courant–Fischer. |
| 2 | `DoubleFieldTheory/ActionCurvature` | Action de la DFT, scalaire de Ricci généralisé, réduction NS-NS | `PhyslibAlpha/Relativity/General/Riemann/Basic.lean` (Riemann ordinaire) | absent | Physlib n'a que la courbure riemannienne ordinaire, pas la courbure généralisée de la DFT. |
| 3 | `DoubleFieldTheory/TDualityBuscher` | Règles de Buscher, invariance du dilaton | aucun | absent | Aucune dualité T (les correspondances sont du bruit `_dual`, voir 1.5). |
| 4 | `DoubleFieldTheory/K3Topology` | Diamant de Hodge de K3, indice de Dirac | aucun | absent | Zéro correspondance pour `K3` et `Hodge`. |
| 5 | `DoubleFieldTheory/TorusMoonshine` | Invariance modulaire sur T², pont M₂₄ | aucun | absent | Zéro correspondance pour moonshine, Mathieu et forme modulaire. |
| 6 | S2 `Lattice/` : `Basic`, `E8`, `E8PosDef`, `Hyperbolic`, `Mukai`, `Reflection`, `K3T2Signature` | Réseaux pairs : E8 unimodulaire et défini positif, plan hyperbolique U, accouplement de Mukai, réflexions en vecteurs (−2), signatures K3 → Mukai → K3×T² | `Physlib/CondensedMatter/Crystal/Bravais/Basic.lean` (réseaux de Bravais ℤᵈ plongés) | absent | Les réseaux de Physlib sont des cristaux dans un espace normé, sans forme bilinéaire entière ni unimodularité ; ce n'est pas le même objet. Il n'y a ni matrice de Cartan ni système de racines (voir 1.5). |
| 7 | S2 `TDuality/` : `ODD`, `Factorized`, `Mirror`, `SL2Product`, `Spectrum` | Groupe O(d,d;ℤ), dualités factorisées, τ/ρ sur T², invariance du spectre | aucun | absent | Aucune dualité T, aucun groupe O(d,d). |
| 8 | S2 `DFT/` : `GeneralizedMetric`, `BShift`, `SectionCondition` | Métrique généralisée sur un d-tore, décalages de B entiers, accord de niveaux | aucun | absent | Même constat qu'aux lignes 1 et 7. |
| 9 | S2 `DualScale/TraceBound` | Borne tr G + tr G⁻¹ ≥ 2d | aucun | absent | Aucun énoncé analogue trouvé. |
| 10 | S2 `Flux/` : `Tadpole`, `Integrality`, `T6TadpoleFiniteness`, `FluxLattice`, `FluxQuantisation`, `InvariantH3`, `ISDFiniteness` | Tadpoles D3 d'orientifolds (K3×K3, T⁶/ℤ₂×ℤ₂), quantification de flux, finitude ISD | `Physlib/StringTheory/FTheory/SU5/Fluxes/Basic.lean` | absent | Les flux de Physlib sont des flux G₄ et d'hypercharge sur des courbes de matière, qui fixent des indices chiraux ; ils ne parlent ni de tadpoles ni de H³(T⁶,ℤ). Zéro correspondance pour `tadpole`. |
| 11 | S2 `Orientifold/NarainT6`, `InvariantSublattice` | Réseau Γ₆,₆, involutions d'orientifold, sous-réseau invariant isotrope | aucun | absent | Zéro correspondance pour `Narain` et `orientifold`. |
| 12 | S2 `Orientifold/Crystallography`, `CrystallographicOrders`, `CrystallographicArithmetic` | Restriction cristallographique : ordres possibles d'une isométrie entière d'un réseau, ψ(n) ≤ Σ φ(e) | `PhyslibAlpha/CondensedMatter/Crystal/PointGroup/Basic.lean`, `Count.lean`, `Cubic.lean`, `Hypercubic.lean`, `Monoclinic.lean`, `Orthorhombic.lean`, `Rhombohedral.lean`, `TetragonalHexagonal.lean`, `Sublattices.lean` | complémentaire | Même objet, les automorphismes de ℤⁿ qui préservent un réseau. Physlib compte les groupes ponctuels de réseaux de Bravais donnés et calcule leurs exposants (`tetragonal_pow_four`, `hexagonal_pow_six` dans `TetragonalHexagonal.lean`). Nous bornons les ordres possibles en toute dimension. Physlib n'énonce pas la restriction générale : ni `orderOf`, ni `totient`, ni « crystallograph ». |
| 13 | S2 `Moonshine/EOT` | Coefficients de moonshine de Mathieu du genre elliptique de K3 | aucun | absent | Zéro correspondance pour moonshine et genre elliptique. |
| 14 | `DualScaleMoonshine/` : `QSeries`, `Twining`, `TwiningAll`, `Characters`, `CharactersAll`, `Decompositions`, `Shadow`, `ForgerTest`, `HMNBridge` | q-séries des coefficients de moonshine, séries tordues, caractères de M₂₄, ombre 24·η³, indices BPS des DSLST de Harvey–Murthy–Nazaroglu | aucun | absent | Zéro correspondance pour M₂₄, q-série, η de Dedekind et forme mock ; les « partition function » de Physlib relèvent de la physique statistique. |
| 15 | `DualScaleDyons/DMVV`, `Immortal`, `ImmortalHigher`, `TwistedDyons`, `TwistedNotes`, `TwinedHilbert` | Du genre elliptique de K3 à 1/Φ₁₀, dyons immortels et nombres de classes, dyons tordus par M₂₄ | aucun | absent | Zéro correspondance pour dyon, Siegel, Igusa et BPS. |
| 16 | `DualScaleDyons/AttractorCharges`, `WhichK3`, `FormAutomorphs`, `DefiniteAndIndefinite`, `DefinitenessCriterion`, `FrickeCriterion`, `FrickeRepair`, `RankJump` | K3 attractives (ρ = 20), formes quadratiques binaires réduites, automorphes, critère de Fricke, sauts de rang | aucun | absent | Zéro correspondance pour attracteur, Fricke et K3. |
| 17 | `DualScaleDyons/KummerE3`, `KummerD4`, `KummerOmegaE4`, `ForgerE4`, `GTVWPoint`, `K3Enhancement`, `K3EnhancementSO40`, `K3EnhancementSO44`, `TrappingObstruction`, `SelfDualT2` | Réseau de Kummer, octade du code de Golay, tore D₄, points d'enrichissement de jauge maximal, point autodual de T² | aucun | absent | Zéro correspondance pour Kummer, K3 et Golay ; aucun système de racines dans Physlib (voir 1.5). |
| 18 | `DualScaleDyons/GridQuantum` | Arithmétique entière des séparations entre centres de faces d'une grille cubique | `Physlib/CondensedMatter/Crystal/Bravais/Basic.lean` | absent | Physlib définit des réseaux de Bravais, mais pas cette métrologie des séparations sur une grille de simulation. |
| 19 | M24F `DualScale/EffectiveMetric`, `Sym2Lock` | Métrique effective « dual-scale », foncteur Sym² sur des opérateurs entiers | aucun | absent | Constructions propres au programme, sans analogue. |
| 20 | M24F `Epistemic/Tier`, `Ledger` | Système de tiers épistémiques, registre | aucun | absent (hors champ) | Ce n'est pas de la physique. |
| 21 | M24F `FrontierTriad/` : `FluxVacuumDecay`, `SwamplandDistance`, `TachyonCondensation`, `TriadContract` | Désintégration du vide (Coleman–De Luccia), conjecture de distance, condensation tachyonique et K-théorie | aucun | absent | Zéro correspondance pour Coleman, swampland, tachyon et K-théorie. |
| 22 | M24F `Moonshine/` : `GysinBEMSequence`, `KummerTadpole`, `MathieuRigidity` | Suite de Gysin et dualité BEM, résolution de Kummer et tadpole RR, rigidité M₂₄ | aucun | absent | Même constat qu'aux lignes 10, 14 et 17. |
| 23 | `DualScaleCosmology/ScaleFactorDuality`, `Stream7CA` | Dualité a ↦ 1/a et paramètre de Hubble a′/a ; FRW plat avec matière conservée et ρ_Λ ∝ H² | `Physlib/Cosmology/FLRW/Basic.lean` (`FirstOrderFriedmann`, seconde équation), `Physlib/Cosmology/FLRW/MatterContent.lean` (`ContinuityEquation`), `Physlib/Cosmology/FLRW/Solutions.lean`, `Physlib/Cosmology/FLRW/DeSitter.lean` | complémentaire | Même objet, le facteur d'échelle FLRW et l'équation de Friedmann. Physlib a les équations générales ; nos fichiers définissent leur propre `hubble` et ajoutent la dualité a ↦ 1/a, absente de Physlib. |
| 24 | `DualScaleCosmology/ViscousDefectNetwork`, `DarkEnergyScale` | w_eff avec viscosité de volume ; ρ_Λ = 3Ω_Λ/(8π ℓ_P² L²) | `Physlib/Cosmology/FLRW/MatterContent.lean` (`CosmicFluid.EquationOfState`), `Physlib/Cosmology/FLRW/DensityParameters.lean` (`criticalDensity`, `lambdaDensityParameter`) | complémentaire | Même objet (équation d'état, densité critique et paramètre Ω_Λ). Physlib n'a pas de viscosité de volume (zéro correspondance pour `bulk viscosity`/`viscous` dans `Cosmology`). |
| 25 | `DualScaleCosmology/CKNBound`, `CKNInstance`, `SelfDualCutoff`, `DualTower`, `CosmicString`, `Stream6Verdict`, `Stream7CB` | Borne de Cohen–Kaplan–Nelson, coupure autoduale, tours duales, cordes cosmiques (p,q), verdict sur une dimension supplémentaire, gravitons reliques pré-big-bang | `Physlib/Cosmology/FLRW/*` (cadre seulement) | absent | Aucun de ces énoncés ; zéro correspondance pour CKN, holographie, corde cosmique, Kaluza et graviton. |
| 26 | `DualScaleValidation/Observables`, `UseCase1_ModuliStabilization`, `UseCase2_MoonshineBPS`, `UseCase3_FrontierTriad` | Contrôles d'arithmétique exacte sur des relations phénoménologiques, cas d'usage K3×T² | aucun | absent | Ces modules dépendent de sujets absents de Physlib (lignes 6 à 22). |
| 27 | STF `Core/Topology`, `K3/K3Surfaces`, `Atlas/AtlasGeometryBridge` | Nombres de Betti et caractéristique d'Euler de K3, forme d'intersection | aucun | absent | Zéro correspondance pour K3 et caractéristique d'Euler. |
| 28 | STF `Duality/T_Duality`, `Duality/DualScale` | Échange impulsion KK / enroulement sur le cercle, longueur duale | aucun | absent | Aucune dualité T. |
| 29 | STF `StringTheory/` : `K3xT2`, `WittenDuality`, `StromingerSYZ`, `Swampland`, `VafaSwampland`, `TadpoleCancellation` | Dualités de cordes IIA/hétérotique, SYZ, critères du swampland, annulation des tadpoles | `Physlib/StringTheory/Basic.lean` (placeholder) | absent | Le dossier `StringTheory` de Physlib est un placeholder, à l'exception de `FTheory/SU5`, qui est sans rapport. |
| 30 | STF `ModularForms/FermatModularBridge` | Pont nominal entre formes modulaires et surface de Kummer | aucun | absent | Zéro correspondance pour forme modulaire. |
| 31 | STF `PhysLib/PhysLibKinematicsBridge` | Norme de Minkowski d'une 4-impulsion entière, signature, η² = 1 ; plus des comptes triviaux de dimension (8 = 2·4) | `Physlib/Relativity/MinkowskiMatrix.lean` (`minkowskiMatrix`, `minkowskiMatrix.sq`, `η_apply_sq_eq_one`, `minkowskiMatrix.dual`) | doublon | La partie Minkowski est un cas particulier entier, en dimension 4, de ce que Physlib démontre en dimension d+1 sur ℝ ; le fichier le reconnaît lui-même dans sa « SCOPE NOTE ». Les lignes de dimension DFT n'ont pas d'analogue mais sont de l'arithmétique sur littéraux. |
| 32 | STF `FluidDynamics/NavierStokesBridge` | Valeurs propres entières du laplacien sur le tore, configuration de fluide | `Physlib/FluidDynamics/CauchyFlow/NavierStokes.lean`, `Physlib/FluidDynamics/FluidFlow/Incompressible.lean` | complémentaire | Même objet physique (Navier–Stokes), mais Physlib définit les équations et nous ne faisons que de l'arithmétique sur les modes de Fourier du tore. |
| 33 | STF `Quantum/TensorNetworkBridge` | Paramètres du code de Golay, entropie de coupe Ryu–Takayanagi entière (code HaPPY) | `QuantumInfo/Entropy/*` (entropies, sans réseau de tenseurs) | absent | Ni réseau de tenseurs ni code holographique dans QuantumInfo ni dans Physlib. |
| 34 | STF `StatisticalLearning/StatisticalLearningBridge` | Généralisation PAC, complexité de Rademacher | aucun | absent (hors champ) | Ce n'est pas de la physique. |
| 35 | STFm `Foundations/MathlibCore`, `Pipeline/DAGOrchestrator`, `Pipeline/TacticSearch` | Couche d'import Mathlib, DAG des lemmes `sorry`, interface de recherche de tactiques | aucun | absent (hors champ) | Outillage, pas de la physique. |
| 36 | STFm `Frontier/CentralCharge`, `ChiralPrimaries`, `SL2CSymmetry` | Charge centrale c = 6, primaires chiraux, transformations de Möbius et identités de Ward | `Physlib/Relativity/SL2C/Basic.lean`, `Cover.lean` | absent | Le SL(2,ℂ) de Physlib est le revêtement du groupe de Lorentz, pas le groupe conforme global d'une CFT ; zéro correspondance pour Virasoro, charge centrale et Ward. |
| 37 | STFm `Frontier/FTermPotential` | Potentiel de Kähler dilaton-axion, superpotentiel GVW, potentiel F, identité no-scale | `Physlib/Particles/SuperSymmetry/N1/Superpotential.lean`, `Physlib/Particles/SuperSymmetry/N1/Basic.lean` | complémentaire | Physlib définit un superpotentiel holomorphe N=1 générique et prépare la contraction g^{IJ̄} D_I W D̄_J̄ W̄ (`N1/Basic.lean`) ; le superpotentiel de flux GVW et le cadre de supergravité n'y sont pas. |
| 38 | STFm `Frontier/HodgeNumbers`, `ModuliGeodesics` | Nombres de Hodge de K3, métrique de Weil–Petersson et géodésiques des modules | `PhyslibAlpha/Relativity/General/CoordinateMetric/Christoffel.lean` (cadre générique) | absent | Physlib a des symboles de Christoffel en coordonnées, mais ni espace de modules ni métrique de Weil–Petersson ; l'infrastructure générique ne suffit pas pour « complémentaire ». |
| 39 | STFm `NSMath/` : `FractionalSobolev`, `FourierMultipliers`, `MildPDEs`, `EnergyBounds`, `OpenAIBridging` | Sobolev fractionnaires H^s, multiplicateurs de Fourier et estimations d'énergie sur le tore ℤ², solutions mild | `Physlib/QuantumMechanics/HilbertSpaces/SpaceD/SobolevSubmodule.lean`, `PhyslibAlpha/Mathematics/Distribution/FourierMultiplier.lean`, `PhyslibAlpha/Mathematics/Distribution/Duhamel.lean` | complémentaire | Mêmes objets (H^s, multiplicateurs de Fourier, formule de Duhamel), mais Physlib travaille sur ℝᵈ ou les fonctions de Schwartz, nous sur le tore. Nos en-têtes déclarent ces fichiers « IN_PROGRESS » avec des `sorry`. |
| 40 | STFm `StringDynamics/` : `BPSMultiplicities`, `FourierMukai`, `InvariantLocks`, `KummerBlowup`, `MathieuM24`, `MukaiLattice`, `ODDMetric`, `PicardSpectral`, `SwamplandSafe`, `TDualityGysin`, `TadpoleConstraint`, `VertexOperators` | Sujets propres aux cordes et à K3 (Mukai, M₂₄, O(D,D), Gysin, tadpoles, opérateurs de vertex, module τ) | aucun | absent | Zéro correspondance pour chacun de ces sujets (voir 1.5). |
| 41 | STFm `StringDynamics/MukhanovSasaki` | Équation de Mukhanov–Sasaki | `PhyslibAlpha/Cosmology/FLRW/LinearGrowth.lean` (croissance linéaire de la matière) | absent | Physlib n'a ni inflation ni perturbations de l'inflaton ; la croissance linéaire de la matière est un autre objet. |
| 42 | STFm `StringDynamics/AutoEvolve`, `StiffIntegrators`, `TDAMapper` | Flot d'EFT décroissant, bornes d'intégrateurs raides (Euler implicite, BDF2), définitions du mapper TDA | aucun | absent (hors champ) | Numérique et analyse de données, pas de la physique. |
| 43 | STFm `UseCases/` : `CriticalDimension`, `K3SignatureTheorem`, `MathieuTower`, `NarainLattice`, `TDualityMassSpectrum` | D = 26 et 10, σ(K3) = −16, tour M₂₄ ⊃ M₂₃ ⊃ M₂₂ ⊃ M₂₁, Γ^{1,1} pair autodual, spectre invariant par dualité T | aucun | absent | Zéro correspondance pour dimension critique, K3, Mathieu, Narain et dualité T. |

### Décompte

| Verdict | Lignes | Numéros |
|---|---|---|
| doublon | 1 | 31 |
| complémentaire | 6 | 12, 23, 24, 32, 37, 39 |
| absent | 36 | toutes les autres, dont 4 « hors champ » : 20, 34, 35, 42 |
| **Total** | **43** | |

En une phrase : Physlib ne contient au commit épinglé aucun contenu sur les réseaux pairs, la dualité T, la DFT, K3, la moonshine, les dyons, les tadpoles ou le swampland. Les seuls recouvrements concernent la cosmologie FLRW, l'analyse de Fourier et Sobolev, Navier–Stokes, la cristallographie, le superpotentiel N=1 et la matrice de Minkowski.

## 3. Candidats de contribution

Cette liste ne retient que des lignes marquées « absent » ou « complémentaire » dont le contenu est générique, c'est-à-dire indépendant des hypothèses Tier C du programme. Être candidat n'est pas une recommandation de contribuer, et une contribution ne vaudrait pas revendication de « première formalisation » (quarantaine du rapport, section 0).

### 3.1 Les trois modules nommés dans le rapport

Le rapport cite trois modules génériques. Aucun n'est dans LeanMaster.

- **Chaîne d'enroulement U(1)** : absente de LeanMaster (`grep` sans résultat sur les `.lean` et `.md`). Des fichiers aux noms proches existent dans le dépôt QuantumFluids, worktree `QuantumFluids-wt-rapport`, commit `46feb82`, sous `lean_src/` : `VortexWinding.lean`, `ContinuumWinding.lean` (« the discrete winding number equals the continuum degree ») et `ScaleResolvedWinding.lean`. Je ne les ai pas lus au-delà de leurs en-têtes.
  - Côté Physlib : rien. La seule correspondance pour `winding` est le mot « Unwinding » (voir 1.5).
- **Barrière XY** : absente de LeanMaster. Dans QuantumFluids, `lean_src/TopologicalProtection.lean:167` contient « The barrier: on an XY ring a phase slip costs a finite energy (mountain pass) », non lu au-delà.
  - Côté Physlib : zéro correspondance pour `XY`, `Kosterlitz`, `BKT` et `vortex`.
  - `Physlib/CondensedMatter/LatticeModels/Basic.lean` n'est qu'une docstring : il annonce un futur emplacement pour les « spin lattice models ».
  - `PhyslibAlpha/CondensedMatter/IsingModel/` existe et traite le modèle d'Ising.
- **Focalisation scalaire** : introuvable dans les dépôts fouillés.
  - LeanMaster : rien.
  - QuantumFluids : la seule correspondance, `lean_src/GPGalerkin.lean:13` et `:109`, dit « defocusing sign » pour une énergie d'interaction de Gross–Pitaevskii. Ce n'est pas un théorème de focalisation.
  - Côté Physlib : aucune équation de Raychaudhuri pour des congruences de géodésiques (`Physlib/Cosmology/FLRW/Basic.lean:316-318` écarte ce sens).
  - Dépôts fouillés par `grep` : LeanMaster (ce worktree), `QuantumFluids-wt-rapport`, `LeanFlow-wt-rapport`, `DualScaleSimulator-wt-rapport` et `SocrateAI-DualScaleTopologicalUniverseModel-LeanProposal`. Ni `LeanFlow-wt-p1` ni le clone principal de DualScaleSimulator n'ont été fouillés.

### 3.2 Candidats trouvés dans LeanMaster

| Ligne | Module | Pourquoi générique | Où cela irait dans Physlib (à discuter) | Réserve |
|---|---|---|---|---|
| 6 | S2 `Lattice/` (E8, U, Mukai, réflexions) | Énoncés de réseaux entiers sans hypothèse physique | `Physlib/StringTheory/` (placeholder) ou `Physlib/Mathematics/` | Mathlib n'a pas été vérifié ici ; ces énoncés relèvent peut-être de Mathlib plutôt que de Physlib. |
| 7, 8 | S2 `TDuality/ODD`, `DFT/GeneralizedMetric`, `DFT/BShift` | O(d,d;ℤ) et métrique généralisée du tore : manuel standard (Giveon–Porrati–Rabinovici, Hull–Zwiebach) | `Physlib/StringTheory/` | Il n'existe aucun socle de cordes dans Physlib ; il faudrait l'ouvrir. |
| 12 | S2 `Orientifold/Crystallography*` | Restriction cristallographique sur les ordres d'isométries entières | `PhyslibAlpha/CondensedMatter/Crystal/PointGroup/` | Vérifier l'interface avec `PointGroup/Basic.lean` avant toute proposition. |
| 23, 24 | `DualScaleCosmology/ScaleFactorDuality` (a ↦ 1/a), `ViscousDefectNetwork` (w_eff avec viscosité) | Identités FLRW élémentaires | `Physlib/Cosmology/FLRW/` | Il faudrait réécrire sur les types de Physlib (`Time`, `CosmicFluid`, `SpeedOfLight`) ; le lien avec nos hypothèses (longueur autoduale) n'a pas sa place dans Physlib. |
| 37 | STFm `Frontier/FTermPotential` | Superpotentiel GVW sur l'infrastructure N=1 existante | `Physlib/Particles/SuperSymmetry/N1/` ou `Physlib/StringTheory/` | Le fichier porte un `sorry` d'après son en-tête ; il ne peut pas être proposé avant d'être propre. |
| 39 | STFm `NSMath/` | Sobolev et multiplicateurs de Fourier sur le tore | `PhyslibAlpha/Mathematics/Distribution/` | Même réserve : ces fichiers déclarent des `sorry`. |

Contraintes vérifiées dans le dépôt Physlib au commit épinglé :

- **Écart de version** : Physlib est en Lean et Mathlib `v4.36.0`, LeanMaster en `v4.34.0-rc2`. Tout reversement demande un portage.
- **Politique IA** (`AI-POLICY.md`) :
  - §1.7 : un humain doit garantir que chaque définition, énoncé et étape signifie ce qu'il prétend ;
  - §2.1 : les références bibliographiques doivent être vérifiées par un humain, pas par une IA ;
  - §3.1 : toute communication avec les relecteurs doit être faite par des humains.

  Nos modules sont écrits par des agents. Un reversement exige donc qu'un humain le porte.
- **PhyslibAlpha** (`README.md`, ligne 102) accepte du contenu généré par IA avec une relecture allégée. Cette relecture vérifie notamment « Whether the content is main-stream physics ». Les modules liés aux hypothèses du programme (dual-scale, sélecteur K3) ne passeraient pas ce critère ; seuls les morceaux génériques ci-dessus sont concernés.
- **Point 13 du rapport** (thêta et Jacobi pour Tau Ceti) : le dossier `PhyslibAlpha/Mathematics/TauCeti/` ne contient aucune fonction thêta ni de Jacobi au commit épinglé. Le créneau semble donc ouvert de ce côté. Le dépôt Tau Ceti lui-même n'a pas été consulté.

## 4. Ce que ce document ne prouve pas

- **Il ne prouve aucune absence.** Les verdicts « absent » reposent sur un parcours de l'arborescence et sur des `grep` aux motifs listés en 1.5. Un objet nommé autrement, ou caché dans un fichier générique, a pu échapper à la recherche.
- **Il ne prouve aucune équivalence.** Le seul « doublon » (ligne 31) repose sur la lecture des énoncés. Aucun théorème n'a été compilé ni mis en correspondance formelle.
- **Il ne couvre qu'un instantané.** Le dépôt Physlib bouge vite : un push a eu lieu le jour même. Tout résultat ne vaut que pour le commit `22985cd`.
- **Aucune compilation n'a été lancée**, ni de LeanMaster ni de Physlib. Les statuts « VERIFIED », « 0 sorry » ou « IN_PROGRESS » cités viennent des en-têtes de nos fichiers et n'ont pas été recontrôlés.
- **Mathlib n'a pas été inventorié.** Certains candidats de la section 3, les réseaux en particulier, pourraient déjà s'y trouver.
- **Le sous-module vendu `lean4basesource/physlib` n'a pas été utilisé.** Il est épinglé à `16380e4e` (`git submodule status`), un autre commit, et il est vide dans ce worktree. `StringTheoryFoundation/PhysLib/PhysLibKinematicsBridge.lean` cite des noms vus en septembre 2026 ; ceux qui figurent à la ligne 31 ont été revérifiés au commit `22985cd`.
- **La page « Monthly Updates » de physlib.io n'a pas été lue.** Le caractère automatique du rapport mensuel n'est pas vérifié.
- **Les fichiers de QuantumFluids cités en 3.1** n'ont été repérés que par leurs noms et leurs en-têtes. Leur contenu n'a pas été examiné.
- **Ce document ne dit rien de la physique.** Ni sur la validité de nos modules, ni sur celle des hypothèses du programme, ni sur la valeur scientifique d'un reversement.
