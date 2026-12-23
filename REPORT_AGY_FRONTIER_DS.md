# Rapport Antigravity (agy) — `ds-frontier` × `LeanMaster` : intégration, vérification V2, certification Arb et rejeu `nanoda`

**Date :** 23 décembre 2026  
**Responsable :** Xavier Callens (SocrateAI Lab)  
**Agent vérificateur & implémenteur du pont :** Antigravity (agy) — machine et modèle indépendants de Claude Code  
**Cible externe :** `https://github.com/gbdl/ds-frontier` (licence MIT, G. Bruno De Luca), commit épinglé `17e778f1a80e3e3f0ec495c77283360f00e2feb4` (`arXiv:2612.30255`, De Luca–Silverstein–Torroba)  
**Dépôt local de travail :** `xaviercallens/SocrateAI-Scientific-Agora-LeanMaster` (`main @ aa78de1`) — **aucun push, aucune PR, aucune issue publiée ; aucun palier promu** (propositions uniquement ; décision réservée à Xavier). `SocrateAI-Scientific-Agora-K3-DarkMatter` n'a pas été touché.

---

## 1. Synthèse exécutive

- **Coordination (§2) :** aucune branche `frontier-ds/window` n'existait dans `LeanMaster` ; nous avons donc implémenté le module portable (`DualScaleStream2/FrontierDS/{Window,Controls,DeSitterContract}.lean`, `T1`–`T5`, `N1`–`N4`) sur la branche locale `agy/frontier-ds-window`, puis le pont `bridges/ds-frontier/` (`B1`–`B5`) sur `agy/frontier-ds-bridge`, et les scripts d'audit §5 sur `agy/frontier-ds-audit`.
- **Intégrité externe (§5.1) :** `sha256sum -c SHA256SUMS` sur `ext/ds-frontier` (`17e778f1`) donne **439/440 OK** ; **confirmé** que `.gitignore` (ligne 1 de `SHA256SUMS`, empreinte `0afd996d…`) est absent du dépôt. `appendix-f/SHA256SUMS` passe à **100 %**. `python3 -I check_root_traces.py` passe (`All 36 normalized entries agree: Tr248/30 = Tr27/3.`).
- **Preuves Lean 4 :**
  - **Module portable (`v4.34.0-rc2`) :** 16 théorèmes (`T1`, `T1′`, `T2`, `T3`, `T4`, `N1`–`N4`, `T5`, `T5b`, `refined_ds_no_minimum`) prouvés, verrouillés avant preuve (`docs/statement_lock.json`), audités (`[propext, Classical.choice, Quot.sound]`), **rejoués par `nanoda`** (`19 878` déclarations, 0 erreur). `Window.lean` compile à l'identique (empreinte SHA-256 bit-à-bit identique vérifiée par `sync_window.py --check`) sous `v4.34.0-rc2` et `v4.35.0`.
  - **Pont `FrontierBridge` (`v4.35.0`) :** `B1` (`latticeSum_scale`), `B2` (`term_summable`, `latticeSum_pos`), `B3` (`referenceEnergy_radial`), `B4` (`radial_window_iff`), et `B5` (`witness_in_window`, verrouillé dans un second fichier `statement_lock_b5.json` après certification Arb) prouvés sans aucune modification d'énoncé verrouillé, audités (`[propext, Classical.choice, Quot.sound]`), **rejoués par `nanoda`** (`29 040` déclarations, 0 erreur).
  - **Dépôt externe `ds-frontier/appendix-f` (`v4.35.0`) :** les 13 déclarations de `CheckBundle` et `WallLevelChecks` compilent, dépendent uniquement de `[propext, Classical.choice, Quot.sound]`, zéro `sorry`/`axiom`/`native_decide`/`implemented_by`/`extern`/`unsafe`, **rejouées par `nanoda`** (`48 403` déclarations, 0 erreur, `unpermitted_axiom_hard_error: true`).
- **Certification Arb + Rust (§5.3) :** pour `OM5.Casimir.latticeSum` (boîte $|n+\tfrac{1}{2}|_\infty \le 40{,}5$ en intervalles IEEE-754 arrondis vers l'extérieur en Rust, contre-vérifiée à $K=10$ par `python-flint` Arb 128 bits à $2{,}80\times 10^{-13}$, plus queue par couronnes §5.3 en Arb zêta de Hurwitz) :
  - **`witnessLengths` ($d_w = 0$) :** $[1{,}7205307399763167\times 10^{-24},\; 1{,}7205539160358106\times 10^{-24}]$ (largeur relative $1{,}35\times 10^{-5}$), arrondi extérieur injecté dans `B5` : `LO = 1.72053e-24`, `HI = 1.72056e-24` $\implies AC/B^2 \in [0{,}251062,\; 0{,}251075] \subset (\tfrac{1}{4}, \tfrac{49}{192})$.
  - **`Unrounded fit for reuse` (`spectrum-output.txt`, split `4.0`) :** $[1{,}7206028288347321\times 10^{-24},\; 1{,}7206259720738511\times 10^{-24}]$, qui encadre strictement leur resommation `check_spectrum.py --convergence` ($1{,}7206028289957462\times 10^{-24}$, à $+1{,}61\times 10^{-34}$ de la borne basse).
- **Audit des définitions (§5.2) :** `integral_wall` n'est pas vide (`Turns = AddCircle 1`, cycles bar non triviaux) ; `compatible_wall` repose sur 17 paramètres/hypothèses explicites (lois de restriction $E_8$, formule de Borel–Friedman–Morgan) ; aucune des 13 déclarations auditées ne dépend transitivement de `OM5.Casimir.latticeSum` (vérifié avec `withoutExporting` + `allowOpaque := true`, contrôles positifs sur `referenceEnergy` et `wilson_endpoint`) ; `Estimates.lean` et `AdmissibleProfiles.lean` sont de l'arithmétique rationnelle exacte conditionnée aux constantes EFT de l'annexe C.

---

## 2. Empreintes SHA-256 (verrous, sources, scripts)

| Rôle | Fichier (chemin relatif ou branche) | SHA-256 |
|---|---|---|
| Verrou Phase 1 (portable) | `docs/statement_lock.json` (`agy/frontier-ds-window`) | `7e7f4f6da8d489b5cd9c3998be2e274ea424bd23b88782eb841d964842d690b3` |
| Verrou Phase 1 (pont B1–B4) | `bridges/ds-frontier/docs/statement_lock.json` | `03570b91446ab1874c92a5e17f08f3b1fcc6739295037b98bfc3a7286ca9aaaf` |
| Verrou Phase 4 (pont B5) | `bridges/ds-frontier/docs/statement_lock_b5.json` | `3c18d7741006124e34002f6ece00084d9dcfc34529451aed34dbc3b4ed5dc29c` |
| Source portable (T1–T4) | `DualScaleStream2/FrontierDS/Window.lean` | `2baf6e09db5ec1618922849952b7c95e2e93e551c290f51c6dd03c1af9c8952e` |
| Copie synchronisée (T1–T4) | `bridges/ds-frontier/FrontierBridge/Window.lean` | `2baf6e09db5ec1618922849952b7c95e2e93e551c290f51c6dd03c1af9c8952e` |
| Contrôles négatifs (N1–N4) | `DualScaleStream2/FrontierDS/Controls.lean` | `13b70d368d1d21fa43f1fa23a9342e3f0adc7ccbec3c8912cb02c732837c75b0` |
| Contrat de Sitter (T5, T5b) | `DualScaleStream2/FrontierDS/DeSitterContract.lean` | `0ed724a5a578cc2cb65267496295e4ed68e5af3308173f3e28745d12725bb803` |
| Docstring clarifié | `Lean5Corpus/Problems/Problem6_FluxSwampland.lean` | `d090919874938c8b0a1fe5cd77349d630a292499bee1a7b55fceb8e4284b7bdd` |
| Config pont | `bridges/ds-frontier/lean-toolchain` | `ca5f1f601d34c49079e38d7e7041eb0f2a9c227fbc1df0f404820069a052330c` |
| Config pont | `bridges/ds-frontier/lakefile.toml` | `2d2676d97d9a71ec5296b0c0c3dfa14f69114dbf0d22464215c6fbe6c16893b3` |
| Script sync Window | `bridges/ds-frontier/sync_window.py` | `294d8e4f13214f39e07ad43ba994d6c638f149325c882cce6a76fc17f61737c5` |
| Pont Casimir (B1–B2) | `bridges/ds-frontier/FrontierBridge/Lattice.lean` | `b583f1b58d9dbf673bd625905ad04ce9fb8c1754843068fa944011375414081d` |
| Pont radial (B3–B4) | `bridges/ds-frontier/FrontierBridge/Radial.lean` | `00883d52ae029c39083939d78f5fe7437b2a42ad5d0f9b95c85e08f2f245c6bf` |
| Pont témoin (B5) | `bridges/ds-frontier/FrontierBridge/Witness.lean` | `4f53531240cf1ae4df5de95091b7188a5b22cec63040f027b9a04b447b80eb74` |
| Noyau Rust intervalles (§5.3) | `audits/ds-frontier/casimir_interval_sum.rs` (`agy/frontier-ds-audit`) | `44dcbadc6ed8e967f34b421159761160665ad4a835720033dc9027ea3569f5e9` |
| Driver Arb (§5.3) | `audits/ds-frontier/certify_casimir_arb.py` | `b2ec629b8d5052d72b87b0233c7e890dd28128e4f3263482475bd5789804a137` |
| Résultats certifiés (§5.3) | `audits/ds-frontier/casimir_cert_results.json` | `57fd448313b3bb72fbedf4a83e0ddeca28e4639d78f77c0e30370d6efd6c247a` |
| Méta-audit Lean (§5.2) | `audits/ds-frontier/dep_audit_latticeSum.lean` | `50a9e666a6c9a6942b9ff1632ab9837ccf97f0861bf476d8d70639c8f5bbe023` |
| Script rejeu `nanoda` (§5.4) | `audits/ds-frontier/run_nanoda_replay.sh` | `472aede004dfa987324b3ec9dd059bcf00c5f0629010ba443d15748c710b3089` |
| Vérifieur NDJSON (§5.4) | `audits/ds-frontier/verify_ndjson_exports.py` | `58e47934360c02f8b14a9c69ffcd33be5efe6302a212552949cfe0787825c5b5` |

---

## 3. Tableau des théorèmes (état, axiomes, `nanoda`, palier proposé)

> **Rappel (§1) :** les paliers ci-dessous sont des **propositions** ; seul Xavier promeut.  
> **Légende axiomes :** `Std3` = `[propext, Classical.choice, Quot.sound]`.

### 3.1 Module portable (`DualScaleStream2/FrontierDS/`, toolchain `v4.34.0-rc2` ; `Window.lean` également compilé et rejoué sous `v4.35.0`)

| Id | Déclaration Lean | État | Axiomes | `nanoda` | Palier proposé |
|---|---|---|---|---|---|
| T1 | `SocrateAI.FrontierDS.dS_window` | prouvé | `Std3` | OK (`v4.34` & `v4.35`) | **A** |
| T1′ | `SocrateAI.FrontierDS.dS_window_isLocalMin` | prouvé | `Std3` | OK (`v4.34` & `v4.35`) | **A** |
| T2 | `SocrateAI.FrontierDS.upperEdge_six`, `upperEdge_three`, `dS_window_tier2`, `dS_window_tier1` | prouvé | `Std3` | OK (`v4.34` & `v4.35`) | **A** |
| T3 | `SocrateAI.FrontierDS.tier1_perfect_square`, `tier1_on_minkowski_edge` | prouvé | `Std3` | OK (`v4.34` & `v4.35`) | **A** |
| T4 | `SocrateAI.FrontierDS.window_width` | prouvé | `Std3` | OK (`v4.34` & `v4.35`) | **A** |
| N1 | `SocrateAI.FrontierDS.ctl_minkowski_edge` | prouvé | `Std3` | OK (`v4.34`) | **A** |
| N2 | `SocrateAI.FrontierDS.ctl_merger_edge` | prouvé | `Std3` | OK (`v4.34`) | **A** |
| N3 | `SocrateAI.FrontierDS.ctl_ads` | prouvé | `Std3` | OK (`v4.34`) | **A** |
| N4 | `SocrateAI.FrontierDS.ctl_nonvacuous` | prouvé | `Std3` | OK (`v4.34`) | **A** |
| T5 | `SocrateAI.FrontierDS.refined_ds_no_minimum`, `window_violates_dSC`, `window_violates_dSC_canonical` | prouvé | `Std3` | OK (`v4.34`) | **A** |

### 3.2 Package pont (`bridges/ds-frontier/FrontierBridge/`, toolchain `v4.35.0`, dépendant de `gauge_bundle_lean @ 17e778f1`)

| Id | Déclaration Lean | État | Axiomes | `nanoda` | Palier proposé |
|---|---|---|---|---|---|
| B1 | `SocrateAI.FrontierDS.Bridge.latticeSum_scale` | prouvé | `Std3` | OK (`v4.35`) | **A** |
| B2 | `SocrateAI.FrontierDS.Bridge.term_summable` | prouvé | `Std3` | OK (`v4.35`) | **A** |
| B2b | `SocrateAI.FrontierDS.Bridge.latticeSum_pos` | prouvé | `Std3` | OK (`v4.35`) | **A** |
| B3 | `SocrateAI.FrontierDS.Bridge.referenceEnergy_radial` | prouvé | `Std3` | OK (`v4.35`) | **A** |
| B4 | `SocrateAI.FrontierDS.Bridge.radial_window_iff` | prouvé | `Std3` | OK (`v4.35`) | **A** |
| B5 | `SocrateAI.FrontierDS.Bridge.witness_in_window` (`LO=1.72053e-24`, `HI=1.72056e-24`) | prouvé | `Std3` | OK (`v4.35`) | **A conditionnel + B** (bornes Casimir certifiées Arb+Rust) |

### 3.3 Dépôt externe `gbdl/ds-frontier` (`17e778f1`, toolchain `v4.35.0`) — 13 déclarations auditées

| Module | Déclaration | État | Axiomes | `nanoda` | Palier proposé (mathématique) |
|---|---|---|---|---|---|
| `CheckBundle` | `OM5.BundleSection24.integral_wall` | rejoué | `Std3` | OK (`v4.35`) | **A** (cohomologie/période ; slice plat) |
| `CheckBundle` | `OM5.BundleSection24.concrete_wall` | rejoué | `Std3` | OK (`v4.35`) | **A** |
| `CheckBundle` | `OM5.BundleSection24.generic_test` | rejoué | `Std3` | OK (`v4.35`) | **A** |
| `CheckBundle` | `OM5.BundleFlux.integrals` | rejoué | `Std3` | OK (`v4.35`) | **A** |
| `CheckBundle` | `OM5.BundleGaugeChange.all_windings` | rejoué | `Std3` | OK (`v4.35`) | **A** |
| `CheckBundle` | `OM5.BundleGaugeChange.group_valued` | rejoué | `Std3` | OK (`v4.35`) | **A** |
| `CheckBundle` | `OM5.BundleCanonical.compatible_wall` | rejoué | `Std3` | OK (`v4.35`) | **A conditionnel** (17 hypothèses, §5.2) |
| `WallInvariantForms` | `WallInvariantForms.normalized_traces_equal` | rejoué | `Std3` | OK (`v4.35`) | **A** |
| `WallTraceReduction` | `WallTraceReduction.hw_trace_on_cartan` | rejoué | `Std3` | OK (`v4.35`) | **A** |
| `WallTraceReduction` | `WallTraceReduction.periodic27_eq_cut_adjoint` | rejoué | `Std3` | OK (`v4.35`) | **A** |
| `WallTraceReduction` | `WallTraceReduction.cut_adjoint_period` | rejoué | `Std3` | OK (`v4.35`) | **A** |
| `GenericWallBackground` | `GenericWallBackground.generic_wall_background` | rejoué | `Std3` | OK (`v4.35`) | **A** |
| `GenericWallBackground` | `GenericWallBackground.generic_wall_trace_reduction` | rejoué | `Std3` | OK (`v4.35`) | **A** |

---

## 4. Ajustements d'énoncés effectués AVANT verrou (zéro modification après verrou)

1. **`upperEdge` et `window_width` (`DualScaleStream2/FrontierDS/Window.lean`) :** conversions explicites `(m : ℝ)` au dénominateur (`4 * (m : ℝ) * ((m : ℝ) + 2)`) pour garantir une élaboration identique sans ambiguïté de coercition sous Lean `v4.34.0-rc2` et `v4.35.0`.
2. **T2 (`Window.lean`) :** ajout des deux spécialisations `dS_window_tier2` (`m = 6`, borne `49/192`) et `dS_window_tier1` (`m = 3`, borne `4/15`) en plus de `upperEdge_six` et `upperEdge_three`, conformément au tableau §4.1.
3. **T5 (`DeSitterContract.lean`) :** `Lean5Corpus/Problems/Problem6_FluxSwampland.lean` ne formalise qu'une identité entière sur `ℕ` (`desitter_swampland_master_contract` : `N² > 0 ∧ 2N² ≥ 2N² ∧ 2N² ≠ 0`, déjà divulguée en place), et le contrat de Sitter raffiné de l'exercice 33.8 (`papers/book/chapters/ch33_triad.tex`) n'était pas encore défini dans `LeanMaster`. Nous avons donc défini `RefinedDeSitterContract` exactement selon l'exercice 33.8, prouvé `refined_ds_no_minimum`, `window_violates_dSC` (en coordonnée réduite `x`) et `window_violates_dSC_canonical` (en coordonnée canonique `φ` via `x = exp(-s γ φ)`), et ajouté la phrase de clarification dans le docstring de `no_flat_desitter_vacuum` sans modifier son énoncé.
4. **Pont `B1`–`B4` (`FrontierBridge/{Lattice,Radial}.lean`) :** **aucune modification** par rapport aux spécifications §4.3.
5. **Pont `B5` (`FrontierBridge/Witness.lean`) :** gabarits `LO` et `HI` remplacés avant le verrou `statement_lock_b5.json` par les littéraux décimaux arrondis vers l'extérieur issus de §5.3 : `1.72053e-24` et `1.72056e-24`.
6. **Contrôle des verrous :** `statement_lock.py --check` retourne `statement lock: OK` sur tous les fichiers (portable + pont `B1`–`B4`), et `statement_lock_b5.json` correspond au hachage exact `ed01d938942dbc36` sur `witness_in_window`.

---

## 5. Vérification indépendante de `gbdl/ds-frontier` (§5.1)

### 5.1 Intégrité, compilation et recherche de mots-clés interdits

- **Commit vérifié :** `17e778f1a80e3e3f0ec495c77283360f00e2feb4` (cloné hors dépôt dans `/home/antigravity/ext/ds-frontier`).
- **`sha256sum -c SHA256SUMS` (racine) :** **439 / 440 OK** ; unique échec confirmé :
  ```text
  sha256sum: .gitignore: No such file or directory
  .gitignore: FAILED open or read
  sha256sum: WARNING: 1 listed file could not be read
  ```
  Ligne 1 de `SHA256SUMS` : `0afd996d9e482ca43d035c4440fa849d58adced8990028d430146c3438e33621  .gitignore`.
- **`sha256sum -c SHA256SUMS` (`appendix-f/`) :** **100 % OK**.
- **`python3 -I appendix-f/check_root_traces.py` :** `All 36 normalized entries agree: Tr248/30 = Tr27/3.`
- **Compilation `appendix-f` :** `lake exe cache get` (Mathlib `56a00585…`) + `lake build CheckBundle WallLevelChecks OM5.Homogeneous OM5.Winding OM5.Estimates OM5.AdmissibleProfiles` → `Build completed successfully (3891 jobs).`
- **Grep sécurité :**
  ```sh
  grep -rnE --exclude-dir=.lake '\b(sorry|axiom|native_decide|implemented_by|extern|unsafe)\b' /home/antigravity/ext/ds-frontier/appendix-f
  ```
  Sortie : **vide (aucune occurrence)**. (Note : `WallTraceReduction.lean` émet 2 avertissements bénins du linter `unusedTactic` aux lignes 77 et 96.)

### 5.2 Sorties brutes des 13 `#print axioms`

```text
=== AXIOMS: CheckBundle.lean ===
OM5.BundleSection24.integral_wall (p : ℝ) (other : OM5.BundleFlux.Components) (Y : OM5.BundleFlux.TransverseField)
  (n : ℤ) :
  have T := fun g h k =>
    OM5.BundleCanonical.transgress (OM5.BundleCanonical.chernLevel (-1)) (OM5.BundleCanonical.proj g)
      (OM5.BundleCanonical.proj h) (OM5.BundleCanonical.proj k);
  OM5.BundleMapping.torusCycle T = ↑(-(1 / 3)) ∧
    OM5.BundleMapping.chain T = ↑(-(1 / 6)) ∧
      (↑(OM5.BundleSection24.bulk false (-8) p other Y) = OM5.BundleMapping.torusCycle T ∧
            ↑(OM5.BundleSection24.bulk true (-8) p other Y) = OM5.BundleMapping.chain T ↔
          ∃ m, p = 20 / 3 + 8 * ↑m) ∧
        OM5.BundleFrame.integral
            (OM5.BundleGaugeChange.hermitian
              (OM5.BundleGaugeCS.compose (OM5.BundleGaugeChange.large n) OM5.BundleGaugeCS.V)) =
          -(1 / 3) - ↑n
'OM5.BundleSection24.integral_wall' depends on axioms: [propext, Classical.choice, Quot.sound]
OM5.BundleSection24.concrete_wall (y p : ℝ) (other : OM5.BundleFlux.Components) (Y : OM5.BundleFlux.TransverseField) :
  OM5.BundleFrame.integral OM5.BundleGaugeCS.density = -(1 / 3) ∧
    OM5.BundleMapping.torusCycle (OM5.BundleMapping.chernEvaluation 1 y) = ↑(-(1 / 3)) ∧
      OM5.BundleMapping.chain (OM5.BundleMapping.chernEvaluation 1 y) = ↑(-(1 / 6)) ∧
        (↑(OM5.BundleSection24.bulk false (-8) p other Y) =
              OM5.BundleMapping.torusCycle (OM5.BundleMapping.chernEvaluation 1 y) ∧
            ↑(OM5.BundleSection24.bulk true (-8) p other Y) =
              OM5.BundleMapping.chain (OM5.BundleMapping.chernEvaluation 1 y) ↔
          ∃ m, p = 20 / 3 + 8 * ↑m)
'OM5.BundleSection24.concrete_wall' depends on axioms: [propext, Classical.choice, Quot.sound]
OM5.BundleSection24.generic_test (p : ℝ) (other : OM5.BundleFlux.Components) (Y : OM5.BundleFlux.TransverseField) :
  ↑(OM5.BundleSection24.bulk false (-8) p other Y) = OM5.BundleMapping.torusCycle (OM5.BundleMapping.explicitClass 1) ↔
    ∃ m, p = 20 / 3 + 4 * ↑m
'OM5.BundleSection24.generic_test' depends on axioms: [propext, Classical.choice, Quot.sound]
OM5.BundleFlux.integrals (c p : ℝ) (other : OM5.BundleFlux.Components) (Y : OM5.BundleFlux.TransverseField) (x y : ℝ) :
  OM5.BundleFlux.genericIntegral (OM5.BundleFlux.density c p other Y x y) = (c + p) / 4 ∧
    OM5.BundleFlux.smallIntegral (OM5.BundleFlux.density c p other Y (1 / 4) (1 / 4)) = (c + p) / 8
'OM5.BundleFlux.integrals' depends on axioms: [propext, Classical.choice, Quot.sound]
OM5.BundleGaugeChange.all_windings (n : ℤ) :
  OM5.BundleGaugeChange.TorusGauge (OM5.BundleGaugeChange.large n) ∧
    OM5.BundleGaugeChange.cs (OM5.BundleGaugeChange.large n) = -↑n ∧
      OM5.BundleGaugeChange.cs (OM5.BundleGaugeCS.compose (OM5.BundleGaugeChange.large n) OM5.BundleGaugeCS.V) =
        -(1 / 3) - ↑n
'OM5.BundleGaugeChange.all_windings' depends on axioms: [propext, Classical.choice, Quot.sound]
OM5.BundleGaugeChange.group_valued (n : ℤ) (p : OM5.BundleProjector.Cube) :
  ∃ g, ↑↑g = (OM5.BundleGaugeChange.large n).val p
'OM5.BundleGaugeChange.group_valued' depends on axioms: [propext, Classical.choice, Quot.sound]
OM5.BundleCanonical.compatible_wall (r : OM5.BundleMapping.Deck →* OM5.BundleGlide.Joint)
  (h : OM5.BundleGlide.fullFaces r) (K : OM5.BundleGlide.Level OM5.BundleGlide.Joint)
  (C : OM5.BundleGlide.Level ↥OM5.BundleHolonomy.SU) (E : OM5.BundleGlide.Level ↥OM5.BundleHolonomy.H)
  (kc : OM5.BundleGlide.closing K) (kn : OM5.BundleGlide.normalize4 K) (ec : OM5.BundleGlide.closing E)
  (en : OM5.BundleGlide.normalize4 E) (negative : Bool) (P : OM5.BundleGlide.Correction OM5.BundleGlide.Lift)
  (W : OM5.BundleGlide.Correction ↥OM5.BundleHolonomy.SU) (product : OM5.BundleGlide.productClass K C E negative P)
  (whitney : OM5.BundleGlide.whitneyClass C W) (b a : OM5.WallColour.Coord)
  (hb : b ∈ OM5.BundleCanonical.Triple.centralizerLattice true) (ha : OM5.BundleCanonical.Lattice.inE8 a)
  (torusFormula :
    OM5.BundleMapping.torusCycle (OM5.BundleGlide.finitePhase (OM5.BundleGlide.restrictedJoint r h K)) =
      ↑(OM5.BundleCanonical.Lattice.dot
          (OM5.BundleCanonical.Lattice.coords OM5.BundleCanonical.Triple.comm + OM5.BundleCanonical.Lattice.coords b)
          (OM5.BundleCanonical.Triple.zlog true + OM5.BundleCanonical.Lattice.coords a))) :
  OM5.BundleMapping.torusCycle (OM5.BundleGlide.finitePhase (OM5.BundleGlide.restrictedJoint r h K)) = ↑(-(1 / 3)) ∧
    OM5.BundleMapping.chain (OM5.BundleGlide.finitePhase (OM5.BundleGlide.restrictedJoint r h K)) = ↑(-(1 / 6))
'OM5.BundleCanonical.compatible_wall' depends on axioms: [propext, Classical.choice, Quot.sound]
=== AXIOMS: WallInvariantForms.lean ===
'WallInvariantForms.normalized_traces_equal' depends on axioms: [propext, Classical.choice, Quot.sound]
=== AXIOMS: WallTraceReduction.lean ===
'WallTraceReduction.hw_trace_on_cartan' depends on axioms: [propext, Classical.choice, Quot.sound]
'WallTraceReduction.periodic27_eq_cut_adjoint' depends on axioms: [propext, Classical.choice, Quot.sound]
'WallTraceReduction.cut_adjoint_period' depends on axioms: [propext, Classical.choice, Quot.sound]
=== AXIOMS: GenericWallBackground.lean ===
'GenericWallBackground.generic_wall_background' depends on axioms: [propext, Classical.choice, Quot.sound]
'GenericWallBackground.generic_wall_trace_reduction' depends on axioms: [propext, Classical.choice, Quot.sound]
```

---

## 6. Audit sémantique des définitions (§5.2)

### 6.1 `integral_wall` (`OM5/BundleSection24.lean:151`)

| Objet | Définition Lean exacte | Sens mathématique & test de non-vacuité |
|---|---|---|
| `Turns` | `AddCircle (1 : ℝ)` (`BundleMappingPeriod.lean:10`) | Cercle additif $\mathbb{R}/\mathbb{Z}$ ; **non trivial** (`(-1/3 : Turns) ≠ (-1/6 : Turns) ≠ (1/3 : Turns)`). |
| `Deck` | `ℤ × ℤ × ℤ` avec `compose g h = ⟨g.u + (-1)^g.s * h.u, g.v + (-1)^g.s * h.v, g.s + h.s⟩` (`BundleMappingTorus.lean:11-45`) | Groupe fondamental $\mathbb{Z}^2 \rtimes_{\pm 1} \mathbb{Z}$ du tore de suspension de $-\mathrm{id}$ sur $T^2$. |
| `BundleMapping.torusCycle` | Somme alternée à 6 termes sur `torusDeck (1,0,0), (0,1,0), (0,0,1)` (`BundleMappingDouble.lean:30-35`) | 3-cycle bar fondamental du revêtement double $T^3$ ($\sigma \mapsto 2\sigma$). Prouvé égal à `2 • chain C` pour tout 3-cocycle normalisé (`double_degree`, 4-chaîne explicite à 30 termes `filling`). |
| `BundleMapping.chain` | `-F x y xyTop + F y x xyTop - F x xTop y + F y yTop x - F z x y + F z y x` (`BundleMappingTorus.lean:88-89`) | 3-cycle bar fondamental du parallélépipède du tore de suspension ; prouvé cycle dans le complexe bar non normalisé (`theorem cycle : chain (d2 F) = 0`). |
| `bulk` | Intégrale itérée sur `[0,1]² × [0, sWidth] × [0, 1/4]` (`sWidth = 1` ou `1/2`) de la 4-forme tirée en arrière `BundleFlux.density` (`BundleSection24.lean:43`, `BundleFluxPeriods.lean:17-44`) | `pulled_density` prouve que le tiré en arrière se réduit identiquement à la constante `c + p` (les composantes `other` et la 4-forme transverse `Y` s'annulent par `transverse_zero`), donnant `(c+p)/4` et `(c+p)/8`. |

**Verdict sur `integral_wall` :** énoncé **non vide** — la cohomologie de groupe et les 3-cycles sont non triviaux, et les deux périodes `-1/3` et `-1/6 mod 1` séparent effectivement la branche `p = 20/3 + 8m` de la branche alternative `p = 32/3 + 8m` (`alternate_flux`, où `chain = 1/3 mod 1`). **Nuance de portée :** `bulk` intègre la composante homogène sur une tranche plate où toute perturbation transverse `Y` s'annule par tiré en arrière ; l'identification de la classe physique de $G_4$ avec cette cochaîne reste un énoncé géométrique externe (cf. `section5/Exact.md` §1–2).

### 6.2 `compatible_wall` (`OM5/BundleCanonicalPhysical.lean:29-43`)

| Hypothèse(s) | Contenu mathématique | Justification dans l'article / documentation |
|---|---|---|
| `r : Deck →* Joint`, `h : fullFaces r` | Représentation du groupe de revêtement dans le quotient central `Joint = (SU(3) × H)/ℤ₃`, coïncidant sur les 3 faces pleines `(u, v, 2σ)` avec les lignes de Wilson du manuscrit (`BundleGlideWall.lean:45`). | §2, Annexe A et `section5/Sector.md` §1 (table des transitions de $U, V, T, W$). |
| `K : Level Joint`, `kc : closing K`, `kn : normalize4 K` | 4-cocycle entier normalisé représentant la classe caractéristique canonique $a_{E_8} \in H^4(B\text{Joint}; \mathbb{Z})$. | Annexe F, §2.4 et `section5/Sector.md` §2. |
| `C : Level SU`, `E : Level H`, `ec`, `en`, `negative : Bool` | 4-cocycles entiers sur les facteurs magnétique `SU(3)` et électrique `H ⊂ E₆` (avec choix de signe d'orientation `negative`). | `section5/Sector.md` §1–2. |
| `P : Correction Lift`, `product : productClass K C E negative P` | Loi de restriction du produit : le tiré en arrière de `K` sur `SU(3) × H` vaut `±C + E + δ₃ P` (cohomologue à la somme des classes des facteurs). | Propriété standard des classes caractéristiques sur un produit de groupes (Annexe F, `BundleGlideCharacteristicRestriction.lean:48`). |
| `W : Correction SU`, `whitney : whitneyClass C W` | Formule de somme de Whitney sur les matrices diagonales de `SU(3)` : `C = diagonalC2 + δ₃ W`. | Propriété standard de $c_2$ sur le tore maximal de $SU(3)$ (Annexe F, `BundleGlideCharacteristicRestriction.lean:54`). |
| `b, a : WallColour.Coord`, `hb : b ∈ centralizerLattice true`, `ha : Lattice.inE8 a` | Ambiguïtés arbitraires de relèvement des logarithmes d'holonomie dans le réseau des coracines du centralisateur et dans le réseau $E_8$. | Borel–Friedman–Morgan (Def. 11.1.3 & Prop. 11.3.6), cité dans `BundleCanonicalTriple.lean:4-9`. |
| `torusFormula` | Égalité de la période générique `torusCycle` avec le produit scalaire $E_8$ des logarithmes d'holonomie `(comm + b) · (zlog + a) mod 1`. | **Théorème de groupe de Lie cité (non formalisé dans Lean)** : identification du caractère de Chern–Simons d'un triplet commutant sur $T^3$ avec la formule algébrique de Borel–Friedman–Morgan (Annexe A & Annexe F). |

### 6.3 Dépendance transitive sur `OM5.Casimir.latticeSum` (`dep_audit_latticeSum.lean`)

`OM5/Winding.lean` ne contient **aucune occurrence** de `Summable` (confirmé par grep sur tout `appendix-f`). Exécuté avec `withoutExporting` et `info.value? (allowOpaque := true)` (traversant à la fois les types ET les termes de preuve opaques), notre méta-script Lean 4.35 produit :

```text
[FULL allowOpaque=true + withoutExporting] Checking 13 audited declarations for transitive dependency on OM5.Casimir.latticeSum:
  OM5.BundleSection24.integral_wall: found=true, hasProofTerm=true, total_const_deps=46184, uses_latticeSum=false, OM5.Casimir_deps=[]
  OM5.BundleSection24.concrete_wall: found=true, hasProofTerm=true, total_const_deps=45797, uses_latticeSum=false, OM5.Casimir_deps=[]
  OM5.BundleSection24.generic_test: found=true, hasProofTerm=true, total_const_deps=36078, uses_latticeSum=false, OM5.Casimir_deps=[]
  OM5.BundleFlux.integrals: found=true, hasProofTerm=true, total_const_deps=35608, uses_latticeSum=false, OM5.Casimir_deps=[]
  OM5.BundleGaugeChange.all_windings: found=true, hasProofTerm=true, total_const_deps=45623, uses_latticeSum=false, OM5.Casimir_deps=[]
  OM5.BundleGaugeChange.group_valued: found=true, hasProofTerm=true, total_const_deps=33726, uses_latticeSum=false, OM5.Casimir_deps=[]
  OM5.BundleCanonical.compatible_wall: found=true, hasProofTerm=true, total_const_deps=21772, uses_latticeSum=false, OM5.Casimir_deps=[]
  WallInvariantForms.normalized_traces_equal: found=true, hasProofTerm=true, total_const_deps=9909, uses_latticeSum=false, OM5.Casimir_deps=[]
  WallTraceReduction.hw_trace_on_cartan: found=true, hasProofTerm=true, total_const_deps=9743, uses_latticeSum=false, OM5.Casimir_deps=[]
  WallTraceReduction.periodic27_eq_cut_adjoint: found=true, hasProofTerm=true, total_const_deps=45323, uses_latticeSum=false, OM5.Casimir_deps=[]
  WallTraceReduction.cut_adjoint_period: found=true, hasProofTerm=true, total_const_deps=45261, uses_latticeSum=false, OM5.Casimir_deps=[]
  GenericWallBackground.generic_wall_background: found=true, hasProofTerm=true, total_const_deps=45429, uses_latticeSum=false, OM5.Casimir_deps=[]
  GenericWallBackground.generic_wall_trace_reduction: found=true, hasProofTerm=true, total_const_deps=45419, uses_latticeSum=false, OM5.Casimir_deps=[]
  [CONTROL] OM5.Homogeneous.referenceEnergy: total_const_deps=16139, uses_latticeSum=true
  [CONTROL] OM5.Homogeneous.wilson_endpoint: total_const_deps=16312, uses_latticeSum=true
```

**Conclusion :** les 13 théorèmes de l'annexe F sont totalement indépendants de `OM5.Casimir.latticeSum` ; notre théorème `B2` (`term_summable`, `latticeSum_pos`) comble cette lacune pour `OM5.Homogeneous.referenceEnergy` et `wilson_endpoint`.

### 6.4 Inventaire des entrées EFT de `Estimates.lean` et `AdmissibleProfiles.lean`

| Fichier & théorème | Constante(s) EFT d'entrée (hypothèses ou `def` figées) | Référence article (`Lean-equations.md`) |
|---|---|---|
| `Estimates.short_displacements` | `shortBulkForce = 5.806 + 0.20`, `shortWallForce = 0.529 + 0.07`, marge `1.34`, couplages `(0.174, 0.028, 0.014, 0.0035, 0.037)`, raideurs `0.90` & `0.845` | Éq. (C.15), p. 98 (`eq:eftshortwavedisplacements`) |
| `Estimates.short_energy_exact`, `short_energy_enclosure` | `susceptibility = 1.80 / 0.83`, `shortBulkForce`, `shortWallForce` → `shortEnergy ∈ (19.75, 19.76)` ppm | Éq. (C.18), p. 99 (`eq:eftshortenergy`) |
| `Estimates.reduced_coefficients` | `bulkCost = 0.936 − 0.133`, `wallCost = 0.847 − 0.094`, `warpCost = 1.484 − 0.133`, `bulkWallMix = 0.014 + 0.070`, `bulkRowSq`, `wallRowSq`, `susceptibility` | Éq. (C.19)–(C.20), p. 99–100 (`eq:eftlongshort`, `eq:eftreducedcosts`) |
| `Estimates.physical_stiffness` | Mêmes constantes + borne inférieure quadratique en hypothèse `hcost` → minoration `0.47 (s² + r²)` | Éq. (C.21), p. 100 (`eq:eftreducedpositive`) |
| `Estimates.long_displacements` | `bulkDrive = 0.20 + 4.674 + 2(0.290·7.00 + 0.0754·0.85)`, `wallDrive`, `bulkCost`, `bulkWallMix`, `0.847` | Éq. (C.22)–(C.23), p. 100 (`eq:eftlongforces`, `eq:eftlongdisplacements`) |
| `Estimates.radius_at_zero`, `quadratic_drop` | Lemmes quadratiques purement algébriques (aucune constante EFT figée) | Algèbre auxiliaire, Annexe C |
| `Estimates.long_endpoints`, `long_energy` | `longFall < 26.46`, `longRise < 15.20` + inégalités de Taylor `hdrop`, `hrise`, `hlower`, `hupper` → `|relaxed − matched| ≤ 27` ppm | Éq. (C.2a) p. 90 (`eq:eftwarpcomparison`) & Éq. (C.24) p. 101 (`eq:eftlongenergy`) |
| `Estimates.matched_from_rows` | 8 allocations absolues de la Table 3 : `![0.30, 25, 4, 90, 23, 69, 11, 1]` ppm → somme `≤ 223.30` ppm | Table 3, Annexe C |
| `Estimates.relaxation_budget` | Hypothèses `|matched| ≤ 223.30`, `|short| ≤ shortEnergy`, `|long| ≤ 27`, `|low| ≤ 7`, `|remaining| ≤ 1.50` → `< 279` ppm | Éq. (C.32), p. 104 (`eq:eftappendixsum`) |
| `AdmissibleProfiles.constrainedChart`, `warpChart` | Homéomorphismes topologiques généraux sur espaces normés (aucune constante EFT) | Coordonnées de profils contraints, §5.2–5.3 |
| `AdmissibleProfiles.extended_neutral_gap` | Coefficients `(0.47 − 0.064)`, `0.075`, `(0.24 − 0.118)` → minoration `0.103 (s² + t²)` (le docstring avertit explicitement qu'il n'établit pas le `0.030` de (C.29)) | Note `Lean-equations.md` vs Éq. (C.29), p. 103 (`eq:eftextendedcost`) |
| `AdmissibleProfiles.omitted_drop` | `drive² ≤ 0.618` et coût `0.103` → chute `≥ −1.50` ppm | Annexe C (`section5/Additional-modes.md`) |

---

## 7. Certification Arb + Rust de `OM5.Casimir.latticeSum` (§5.3)

### 7.1 Méthode et validation croisée

1. **Symétrie exacte ×16 :** `lengthSq(u, v, t, s, z)` est invariant par renversement de signe de $h_u$, $h_v$, $h_z$ et de la paire $(h_t, h_s)$ simultanément ($h_n = n + \tfrac{1}{2}$). Vérifié directement à $K = 2$ (somme dépliée vs repliée ×16 en Arb 128 bits) : `overlap = True`, écart relatif $1{,}034\times 10^{-35}$.
2. **Noyau Rust (`casimir_interval_sum.rs`) vs Arb pur (`python-flint 0.9.0`, 128 bits) :** chaque opération primitive (`+`, `-`, `*`, `/`, `sqrt`) en `f64` est arrondie vers l'extérieur d'un ULP complet (`f64::next_down` / `f64::next_up`), avec paramètres convertis en bits hexadécimaux exacts encadrant les bornes Arb.
   - À $K = 10$ (`witnessLengths`, $d_w = 0$) : Arb (`0.57 s`) donne `1.7205302949329359…e-24` ; Rust (`0.014 s`) donne `[1.7205302949326934e-24, 1.7205302949331757e-24]` (largeur relative $2{,}803\times 10^{-13}$). **Inclusion stricte vérifiée :** $\text{rust\_lo} \le \text{arb\_lo} \le \text{arb\_hi} \le \text{rust\_hi}$. Idem à $K = 10$ avec $d_w \neq 0$ (`0.55 s`).
3. **Troncature $K = 40$ :** somme exacte en intervalles sur $|n + \tfrac{1}{2}|_\infty \le 40{,}5$ ($82^5 \approx 3{,}71\times 10^9$ points du réseau, $2{,}32\times 10^8$ points repliés ×16, calculés en `2.89 s` sur 4 cœurs). *Pourquoi $K = 40$ plutôt que $K = 10$ ?* Avec la borne isotrope par couronnes de §5.3 ($\lambda_{\min} \approx 5121{,}8$), $K = 10$ laisse une queue de $4{,}79\,\%$ (trop large pour la marge de $0{,}43\,\%$ de `B5`), $K = 20$ donne $0{,}087\,\%$, et $K = 40$ descend la queue à **$13{,}5$ ppm** ($0{,}00135\,\%$).
4. **Borne de queue par couronnes (§5.3, en Arb 128 bits) :**
   - Plus petite valeur propre $\lambda_{\min} = \min(U^2, V^2, Z^2, \lambda_{\min}(M_{ts}^T M_{ts}))$ encadrée rigoureusement en Arb.
   - Chaque couronne $|n + \tfrac{1}{2}|_\infty = k + \tfrac{1}{2}$ contient $(2k+2)^5 - (2k)^5 \le 10(2k+2)^4$ points, chacun borné par $(\lambda_{\min}(k+\tfrac{1}{2})^2)^{-11/2}$.
   - En posant $x = k + \tfrac{1}{2}$, $(2k+2)^4 / x^{11} = 16 x^{-7} + 32 x^{-8} + 24 x^{-9} + 8 x^{-10} + x^{-11}$, sommé rigoureusement sur $k \ge 41$ via `arb(p).zeta(41.5)` (zêta de Hurwitz Arb) et contre-vérifié par la borne intégrale élémentaire $a_0^{-p} + a_0^{1-p}/(p-1)$.

### 7.2 Résultats certifiés (palier B proposé) et contrôles croisés

| Géométrie | Boîte Rust $K=40$ | $\lambda_{\min}$ (Arb) | Queue $k \ge 41$ (Hurwitz / intégrale) | Encadrement total certifié | Littéraux arrondis ext. |
|---|---|---|---|---|---|
| `witnessLengths` ($d_w = 0$) | `[1.7205307399763167e-24, 1.7205307399924701e-24]` | `≥ 5121.830191739442` | `≤ 2.317604e-29` (`≤ 2.470101e-29`) | `[1.7205307399763167e-24, 1.7205539160358106e-24]` (`1.35e-5` rel.) | **`1.72053e-24`**, **`1.72056e-24`** (injectés dans `B5`) |
| `Unrounded fit` (`spectrum-output.txt` l. 69, split `4.0`, $d_w = -6{,}0395\times 10^{-4}$) | `[1.7206028288347321e-24, 1.7206028288508845e-24]` | `≥ 5123.150059319591` | `≤ 2.314322e-29` (`≤ 2.466603e-29`) | `[1.7206028288347321e-24, 1.7206259720738511e-24]` (`1.35e-5` rel.) | `[1.72060e-24, 1.72063e-24]` |

- **Contrôle croisé vs `check_radial.py` (palier X) :** écart relatif B3 $\le 4{,}09\times 10^{-14}$ sur $t \in \{0{,}9; 1; 1{,}07; 1{,}3\}$ ; $AC/B^2(K=8) = 0{,}251075995$.
- **Contrôle croisé vs `verify_abc.py` (palier X) :** `lat(0, 10) = 1.720529988016959e-24` (`AC/B^2 = 0.2510754478`). L'écart de $3{,}07\times 10^{-31}$ par rapport à notre Arb $K=10$ (`1.7205302949e-24`) vient uniquement de la convention `np.arange(-K, K)+0.5` ($|h|_\infty \le 9{,}5$) dans `verify_abc.py` contre $|h|_\infty \le 10{,}5$ en §5.3.
- **Contrôle croisé vs `section5/check_spectrum.py --convergence` :**
  - `split = 1.7` : `S_resum = 1.7206028289957458e-24` → **strictement à l'intérieur** de notre encadrement certifié (`+1.610e-34` au-dessus de `total_lo`).
  - `split = 4.0` : `S_resum = 1.7206028289957462e-24` → **strictement à l'intérieur** (`+1.610e-34` au-dessus de `total_lo`).

---

## 8. Rejeu indépendant `lean4export` + `nanoda` (§5.4)

Aucun export d'une autre version n'a été utilisé : nous avons compilé les deux commits exacts de `leanprover/lean4export` correspondant aux deux toolchains, et `ammkrn/nanoda_lib` `v0.4.33` (`cargo build --release`), avec `"permitted_axioms": ["propext", "Classical.choice", "Quot.sound"]` et **`"unpermitted_axiom_hard_error": true`** :

| Cible | Toolchain | `lean4export` commit | Lignes NDJSON | Déclarations vérifiées par `nanoda` | Théorèmes cibles présents (`verify_ndjson_exports.py`) | Verdict `nanoda` | Durée (export + nanoda) |
|---|---|---|---|---|---|---|---|
| Portable (`Window`, `Controls`, `DeSitterContract`) | `v4.34.0-rc2` | `cacf989` (`v4.34.0-rc2`) | `1 777 053` | `19 878` | `16 / 16` (`missing=[]`), axiomes = `Std3` | **0 typechecker errors** | `15 s + 5 s` |
| `gbdl/ds-frontier` (`CheckBundle` + `WallLevelChecks`) | `v4.35.0` | `5a9a355` (`v4.35.0`) | `6 101 841` | `48 403` | `13 / 13` (`missing=[]`), axiomes = `Std3` | **0 typechecker errors** | `42 s + 48 s` |
| `FrontierBridge` (`Window`, `Lattice`, `Radial`, `Witness`) | `v4.35.0` | `5a9a355` (`v4.35.0`) | `3 197 806` | `29 040` | `15 / 15` (`missing=[]`), axiomes = `Std3` | **0 typechecker errors** | `24 s + 11 s` |

*(Note : dans les trois runs, `nanoda_bin` affiche `1 pretty printer errors: ["Unable to print axioms"]` lorsqu'aucun `pp_declars` n'est demandé ; le typechecker lui-même rapporte `with no typechecker errors` et code de sortie `0`.)*

---

## 9. Matériel utilisé et durées par phase

- **Matériel :** Linux `x86_64` (`6.18.65`), 4 vCPUs (`Intel(R) Xeon(R) CPU @ 2.00GHz`), 15 GiB RAM.
- **Chaînes d'outils :** Lean `v4.34.0-rc2` (`6a10ac8c`), Lean `v4.35.0` (`eb6cafb7`), `rustc 1.100.0`, `python-flint 0.9.0`, `numpy 2.5.5`, `scipy 1.18.1`, `nanoda_lib v0.4.33`.

| Phase | Contenu | Durée approximative |
|---|---|---|
| Phase 0 | Clonage `ds-frontier` + `LeanMaster`, `SHA256SUMS`, `cache get` (`v4.35.0` & `v4.34.0-rc2`), compilation `appendix-f` (3891 jobs) & `Lean5Corpus`, 13 `#print axioms` | ~15 min |
| Phase 1 | Squelettes `sorry` + verrous commités seuls (`T1`–`T5`, `N1`–`N4` ; puis `B1`–`B4` après setup du pont) | ~4 min |
| Phase 2 | Preuves `Window`, `Controls`, `DeSitterContract`, docstring `Problem6_FluxSwampland`, `axiom_audit` | ~6 min |
| Phase 3 | Setup `bridges/ds-frontier` (`lake update` 125 s, `cache get` 26 s, `Window` v4.35 45 s), preuves `B1`–`B4`, `axiom_audit` | ~9 min |
| Phase 4 | Certification Rust+Arb (`K=40`, 10 s), contrôle croisé resommation, verrou `statement_lock_b5.json`, preuve `B5` (`8.6 s` build) | ~4 min |
| Phase 5 | Méta-audit Lean `allowOpaque`, audit §5.2, compilation `nanoda_lib` (32 s) & `lean4export` ×2 (15 s), 3 rejeux `nanoda` (145 s) | ~6 min |
| Phase 6 | `REPORT_AGY_FRONTIER_DS.md`, `ISSUE_DRAFT.md`, `LL.md` (§S14), branche `agy/frontier-ds-audit` | ~3 min |

---

## 10. État des branches locales et note sur les dépôts

- **Branches locales dans `/home/antigravity/xaviercallens/SocrateAI-Scientific-Agora-LeanMaster` (rien de poussé) :**
  - `agy/frontier-ds-window` : verrou `docs/statement_lock.json` (`1ac5c70`) + preuves `DualScaleStream2/FrontierDS/` & docstring `Problem6_FluxSwampland` (`62c2c6f`).
  - `agy/frontier-ds-bridge` : hérite de `agy/frontier-ds-window` + verrou `B1`–`B4` (`8519d48`) + preuves `B1`–`B4` (`8e509e2`) + verrou `B5` (`9ae1f04`) + preuve `B5` (`8a0c11c`) + `REPORT_AGY_FRONTIER_DS.md`, `ISSUE_DRAFT.md`, `LL.md`.
  - `agy/frontier-ds-audit` : depuis `main`, contient `audits/ds-frontier/` (scripts §5 et JSON certifié, sans aucun fichier de `ext/ds-frontier`).
- **Note sur le dépôt mentionné (`xaviercallens-SocrateAI-Scientific-LeanMaster-StringTheoryFormalization`) :** ce dépôt date du 14 septembre 2026 (`v1.0.0-certified-string-theory`, commit `319ff604`) et ne contient ni `DualScaleStream2/`, ni `Lean5Corpus/Problems/Problem6_FluxSwampland.lean`, ni `bridges/`, ni `tools/{statement_lock,axiom_audit}.py`, ni `LL.md`. Le dépôt actif correspondant à la consigne est bien `xaviercallens/SocrateAI-Scientific-Agora-LeanMaster` (totalement distinct de `SocrateAI-Scientific-Agora-K3-DarkMatter`, qui n'a pas été touché). Tout reste strictement local jusqu'à décision de Xavier.
