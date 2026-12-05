# Inventaire des déclarations `axiom` Lean dans cinq dépôts, avec un plan de retrait

Date : 2026-12-05. Rédigé par un agent Claude Code à la demande du propriétaire. Statut : inventaire et proposition. Aucun axiome n'a été retiré, aucun fichier `.lean` n'a été modifié, et aucun autre dépôt n'a été touché.

Tiers (règle du `CLAUDE.md`) : les comptages et les emplacements viennent de commandes `git` (reproductibles) ; les tests de cohérence sur des copies d'énoncés sont des vérifications noyau sans rejeu nanoda (As) ; le classement R1–R5 et le plan sont du raisonnement d'agent (C).

Règle visée (`CLAUDE.md`, « Plan de travail en cours (décembre 2026) » ; `docs/RAPPORT_CLAUDE_CODE_2026-12.md` §0) : « Axiomes autorisés : propext, Classical.choice, Quot.sound. Pas de sorry, pas d'axiom. » Le propriétaire a choisi « inventaire puis retrait » : d'abord cet inventaire, puis un plan de retrait qu'il valide point par point.

## 0. Commits lus et méthode

| Dépôt | Copie locale | Branche distante | Commit lu | Fichiers `.lean` suivis |
|---|---|---|---|---|
| Stream 1 / DualScale-LeanProposal | `~/SocrateAI-DualScaleTopologicalUniverseModel-LeanProposal` | `origin/main` | `d990fc4cde951800910720785443b06d7a0dd0a5` | 47 |
| Agora-LeanMaster | `~/LeanMaster-wt-axioms` (worktree) | `origin/main` | `8cb355509a4bd565ec44b989da87dcc1c12e914d` | 887 |
| DualScaleSimulator | `~/SocrateAI-Scientific-DualScaleSimulator` | `origin/main` | `b6879a861a09ba5f4777c942430c4b7e3d53be07` | 291 |
| QuantumFluids | `/mnt/disks/disk-socrateai-local-1/SocrateAI-Scientific-QuantumFluids` | `origin/master` | `0786e0afc1edfedd13c6f3e2c825a1b08dc24932` | 95 |
| Agora-LeanFlow | `/mnt/disks/disk-socrateai-local-1/SocrateAI-Scientific-Agora-LeanFlow` | `origin/main` | `f9c00c8c70290419cb7e4866f8df3c09ca68fc85` | 3 |

Tout a été lu dans les objets git aux commits ci-dessus (`git grep <motif> <sha>`, `git show <sha>:<chemin>`), jamais dans les arbres de travail, qui peuvent contenir le travail non commité de quelqu'un d'autre.

Commandes, pour chaque dépôt `$R` au commit `$C` :

```sh
# 1. Déclarations (motif de référence)
git -C $R grep -nE '^\s*axiom ' $C -- '*.lean'
# 2. Modificateurs ou attributs devant axiom
git -C $R grep -nE '(private|protected|noncomputable|unsafe|partial|@\[[^]]*\])\s+axiom\b' $C -- '*.lean'
# 3. Mentions de « axiom » ailleurs qu'en début de ligne
git -C $R grep -nE '\baxiom\s+[A-Za-z_]' $C -- '*.lean' | grep -vE ':[0-9]+:\s*axiom '
# 4. Déclarations opaque
git -C $R grep -nE '^\s*(private |protected |noncomputable )*opaque ' $C -- '*.lean'
# 5. sorryAx, implemented_by, extern
git -C $R grep -nE 'sorryAx|@\[implemented_by|@\[extern' $C -- '*.lean'
# 6. Axiomes produits par métaprogramme
git -C $R grep -nE 'axiomDecl|addDecl' $C -- '*.lean'
# 7. Cibles de build
git -C $R ls-tree -r --name-only $C | grep -E '(^|/)lakefile\.(lean|toml)$'
git -C $R show $C:lakefile.lean
# 8. Usage aval : nom de l'axiome (et des théorèmes qui l'utilisent) dans tout le dépôt
git -C $R grep -nw <nom> $C
# 9. Sous-modules (gitlinks)
git -C $R ls-tree -r $C | awk '$1=="160000"'
```

Les totaux par classe du §1 ont été recomptés sur ce fichier même, après rédaction :

```sh
grep -E '^\| (S1|LM|SIM|QF)-[0-9]{2} \|' docs/AXIOM_INVENTORY_2026-12-05.md \
  | awk -F'|' '{split($2,a,"-"); gsub(/ /,"",a[1]); gsub(/ /,"",$3); print a[1], $3}' | sort | uniq -c
# 21 LM R4 · 2 QF R4 · 2 S1 R1 · 8 S1 R5 · 27 SIM R4  (60 lignes)
```

Deux scripts Python d'appoint, gardés hors des dépôts (`/tmp/axinv/`), lisent les fichiers par `git show` :
- un analyseur de commentaires qui, pour chaque occurrence, dit si elle tombe dans du code, un commentaire (`--`, `/- … -/` imbriqués) ou une chaîne ; il sert à séparer les vraies déclarations des faux positifs (§3) ;
- un extracteur qui recolle sur une ligne l'énoncé d'un axiome écrit sur plusieurs lignes (colonne « énoncé » du §2).

Les tests de cohérence du §3.4 ont été compilés avec `~/.elan/toolchains/leanprover--lean4---v4.34.0-rc2/bin/lean` sur des fichiers témoins dans `/tmp/axinv/scratch/`, sans Lake ni Mathlib.

Usage aval : il vient de `git grep -nw <nom>` et, quand un audit est commité, de cet audit. Pour DualScaleSimulator, c'est `audit/lean_axiom_report.json` (commit `391ac14`, 2026-09-18). Ni `BuscherRules.lean` ni `HoloAlg.lean` n'ont changé depuis le 2026-09-10 (`git log b6879a8 -- <fichiers>` donne un seul commit, `a9dbb11`), donc ce rapport décrit bien l'état lu. Aucun `lake build` ni `#print axioms` n'a été lancé aux commits lus (§5).

## 1. Synthèse

Classes :
- **R1** : prouvable maintenant avec Mathlib ou le dépôt (esquisse fournie).
- **R2** : convertible en hypothèse explicite des théorèmes qui l'utilisent ; leurs énoncés changent, donc il faut un gel du propriétaire.
- **R3** : résultat de la littérature trop coûteux à prouver ; il reste en quarantaine avec une exception du propriétaire.
- **R4** : code mort ou hors build ; à supprimer ou à sortir du build.
- **R5** : code tiers vendu ; à exclure du périmètre de la règle.

| Dépôt | Occurrences du motif 1 | Faux positifs | Déclarations réelles | R1 | R2 | R3 | R4 | R5 | dont témoins plantés | dans une cible `lean_lib` construite |
|---|---|---|---|---|---|---|---|---|---|---|
| Stream 1 / DualScale-LeanProposal | 10 | 0 | 10 | 2 | 0 | 0 | 0 | 8 | 0 | 2 |
| Agora-LeanMaster | 21 | 0 | 21 | 0 | 0 | 0 | 21 | 0 | 21 | 0 |
| DualScaleSimulator | 27 | 0 | 27 | 0 | 0 | 0 | 27 | 0 | 0 | 27 |
| QuantumFluids | 2 | 0 | 2 | 0 | 0 | 0 | 2 | 0 | 2 | 0 |
| Agora-LeanFlow | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **Total** | **60** | **0** | **60** | **2** | **0** | **0** | **50** | **8** | **23** | **29** |

Les comptages du motif 1 retrouvent les chiffres annoncés (10, 21, 27, 2, 0).

Ce qui en ressort :
1. **Aucune déclaration `axiom` dans les cibles `lean_lib` de LeanMaster, QuantumFluids et LeanFlow** (constat lexical : il ne dit rien des empreintes `#print axioms`, par exemple `Lean.ofReduceBool` via `native_decide`, non inventorié ici). Les 21 + 2 occurrences de LeanMaster et QuantumFluids sont des témoins négatifs plantés exprès, hors build, pour vérifier que les auditeurs les détectent. Dans DualScaleSimulator, `vacua_filter/lean` et `lean_foundation` ne déclarent aucun axiome ; les 27 sont dans `proofs/`.
2. **Seuls 29 axiomes sont dans des cibles construites** : 2 dans Stream 1 (`lean_lib Agora`) et 27 dans DualScaleSimulator (`lean_lib BuscherRules` et `lean_lib LeanscratchDB.HoloAlg`, toutes deux `@[default_target]` et construites par la CI avec `lake build`).
3. **8 axiomes de DualScaleSimulator sont réfutables** : on dérive `False` de copies verbatim de leurs énoncés (§3.4). Il s'agit des 5 axiomes de `BuscherRules.lean`, ainsi que de `pi_sq`, `int_tr_F_wedge_F` et `int_omega_wedge_omega_bar` dans `HoloAlg.lean`. On ne peut pas les prouver (pas R1). Les convertir en hypothèses (R2) ne servirait qu'avec un nouvel énoncé correct.
4. **Aucun élément n'est classé R2 ou R3 en premier choix.** Le seul axiome de littérature (O'Brien 2016) a déjà un remplaçant sans axiome dans le dépôt. Les variantes R2 possibles sont signalées dans le plan (§4) comme options, pas comme recommandations.
5. **Les deux axiomes de Stream 1 sont R1**, mais chacun va contre une décision consignée : D3 pour `pipeline_upper_bound`, et pour O'Brien le choix d'AXIOMS.md de garder les deux dérivations. Les retirer demande donc une décision du propriétaire.

## 2. Tableau complet

Noms qualifiés : dans DualScaleSimulator, `Buscher.x` vaut `SocrateAI.StringTheory.Buscher.x` et `Phase….x` vaut `SocrateAI.StringTheory.LeanscratchDB.HoloAlg.Phase….x`. `Phase2_RR.K3` et `Phase4_IndexTheorem.K3` sont deux axiomes distincts. Dans Stream 1, `obrien2016_theorem6_2` vaut `Agora.Axioms.obrien2016_theorem6_2` et `pipeline_upper_bound` vaut `Agora.Swampland.pipeline_upper_bound`. Les axiomes du fichier PCF vendu sont au niveau racine.

L'énoncé est recollé sur une ligne depuis `git show` (commentaires de fin de ligne retirés).

| ID | classe | fichier:ligne | nom | énoncé (une ligne) | construit ? | usage aval | justification / source | remarque |
|---|---|---|---|---|---|---|---|---|
| S1-01 | R1 | `Agora/Axioms/OBrien2016.lean:76` | `obrien2016_theorem6_2` | `axiom obrien2016_theorem6_2 (c : ℕ → ℚ) (h0 : c 0 = 1) (h1 : c 1 = 2) (hrec : ∀ k : ℕ, ((k : ℚ) + 2) ^ 2 * c (k + 2) = (26 * ((k : ℚ) + 1) ^ 2 + 13 * ((k : ℚ) + 1) + 2) * c (k + 1) + 3 * (3 * (k : ℚ) + 1) * (3 * (k : ℚ) + 2) * c k) : ∀ n, ∃ m : ℤ, c n = (m : ℚ)` | oui : `lean_lib Agora` (Agora → Agora.Sequences → PartnerIntegrality → Agora.Axioms.OBrien2016) | `Agora.Sequences.Partner.s7_partner_integral` (PartnerIntegrality.lean:223) → `open_goal_partner_integral_s7` (OpenGoals/PartnerIntegrality.lean:103, `lean_lib OpenGoals`). AXIOMS.md : « utilisé par exactement un théorème, dont rien d'autre n'a besoin ». | L. O'Brien, mémoire de MSc, Massey University, 2016, Théorème 6.2, p. 47 ; épinglé par Stream 2 (`refs/literature_provenance.txt`). AXIOMS.md : SUPERSEDED 2026-09-20. | Remplacé par `S7Mod4.s7_partner_integral_axiom_free` (propext, Classical.choice, Quot.sound selon AXIOMS.md). Voir étape 3 du plan. |
| S1-02 | R1 | `Agora/Axioms/PipelineBound.lean:31` | `pipeline_upper_bound` | `axiom pipeline_upper_bound : ∃ (S12_max : ℝ), S12_max ≤ 1.177 ∧ S12_max > 0` | oui : `lean_lib Agora` (Agora → Agora.Unverified → DualScaleStability → Agora.Axioms.PipelineBound) | `pipeline_ensures_perturbative` (DualScaleStability.lean:300) → `lvs_potential_positivity_and_placeholder` (:343, conjonction (v)). | Docstring : « GPU pipeline », données SDSS/Euclid. AXIOMS.md : DISCLOSED-VACUOUS (E-005 / D3), vrai avec le témoin 1. | Preuve : `⟨1, by norm_num, by norm_num⟩` (non compilée ici). La décision T0 D3 (« maintenir la quarantaine ») s'y oppose. Voir étape 2. |
| S1-03 | R5 | `external/zenodo_20290893/omega-pcf-01-hilbert-polya-65ab6d0/lean/PCF_Complete_v11_Unified.lean:44` | `i_sq` | `axiom i_sq : i_const ^ 2 = -1` | non : paquet Lake séparé (`lakefile.toml` du dossier vendu, Mathlib v4.29.0) ; hors des `lean_lib` Agora/OpenGoals/Tests ; aucun `import PCF` hors `external/` (0 ligne) | aucun usage textuel dans le fichier ; dépendances transitives non calculées | Zenodo 10.5281/zenodo.20290893 (González García et al., 2026), CC-BY-4.0, téléchargé par `scripts/download_zenodo.sh` | Porte sur l'`opaque i_const : ℂ := I` (l. 43). |
| S1-04 | R5 | `external/zenodo_20290893/omega-pcf-01-hilbert-polya-65ab6d0/lean/PCF_Complete_v11_Unified.lean:47` | `phi_sq` | `axiom phi_sq : φ ^ 2 = φ + 1` | non : paquet Lake séparé (`lakefile.toml` du dossier vendu, Mathlib v4.29.0) ; hors des `lean_lib` Agora/OpenGoals/Tests ; aucun `import PCF` hors `external/` (0 ligne) | `golden_fixed_point_unique` (l. 100), `φ_self_ref_aux` (l. 147), `φ_nested_ref_aux` (l. 151) ; dépendances transitives non calculées | Zenodo 10.5281/zenodo.20290893 (González García et al., 2026), CC-BY-4.0, téléchargé par `scripts/download_zenodo.sh` | Prouvable depuis Mathlib (sans objet : code tiers). |
| S1-05 | R5 | `external/zenodo_20290893/omega-pcf-01-hilbert-polya-65ab6d0/lean/PCF_Complete_v11_Unified.lean:55` | `golden_coupling` | `axiom golden_coupling : z = φ * y` | non : paquet Lake séparé (`lakefile.toml` du dossier vendu, Mathlib v4.29.0) ; hors des `lean_lib` Agora/OpenGoals/Tests ; aucun `import PCF` hors `external/` (0 ligne) | aucun usage textuel dans le fichier ; dépendances transitives non calculées | Zenodo 10.5281/zenodo.20290893 (González García et al., 2026), CC-BY-4.0, téléchargé par `scripts/download_zenodo.sh` | Déclaré sous `variable (x y z : ℝ)` : l'énoncé devient `∀ y z, z = φ * y`, donc faux (y = 0, z = 1). Comportement des lieurs vérifié sur une copie de substitution (ℤ, φ := 2), pas sur le fichier réel. |
| S1-06 | R5 | `external/zenodo_20290893/omega-pcf-01-hilbert-polya-65ab6d0/lean/PCF_Complete_v11_Unified.lean:62` | `modulus_Omega` | `axiom modulus_Omega : ∀ (z : ℂ) (σ : ℝ), ‖Omega z σ‖ = 1/2` | non : paquet Lake séparé (`lakefile.toml` du dossier vendu, Mathlib v4.29.0) ; hors des `lean_lib` Agora/OpenGoals/Tests ; aucun `import PCF` hors `external/` (0 ligne) | aucun usage textuel dans le fichier ; dépendances transitives non calculées | Zenodo 10.5281/zenodo.20290893 (González García et al., 2026), CC-BY-4.0, téléchargé par `scripts/download_zenodo.sh` | Porte sur trois `opaque` sans valeur (l. 58–60). |
| S1-07 | R5 | `external/zenodo_20290893/omega-pcf-01-hilbert-polya-65ab6d0/lean/PCF_Complete_v11_Unified.lean:89` | `E3_basis` | `axiom E3_basis : LinearIndependent ℝ (![(1:ℝ), 0, φ] : Fin 3 → ℝ)` | non : paquet Lake séparé (`lakefile.toml` du dossier vendu, Mathlib v4.29.0) ; hors des `lean_lib` Agora/OpenGoals/Tests ; aucun `import PCF` hors `external/` (0 ligne) | aucun usage textuel dans le fichier ; dépendances transitives non calculées | Zenodo 10.5281/zenodo.20290893 (González García et al., 2026), CC-BY-4.0, téléchargé par `scripts/download_zenodo.sh` |  |
| S1-08 | R5 | `external/zenodo_20290893/omega-pcf-01-hilbert-polya-65ab6d0/lean/PCF_Complete_v11_Unified.lean:125` | `phi_continued_fraction` | `axiom phi_continued_fraction : Filter.Tendsto cf Filter.atTop (nhds φ)` | non : paquet Lake séparé (`lakefile.toml` du dossier vendu, Mathlib v4.29.0) ; hors des `lean_lib` Agora/OpenGoals/Tests ; aucun `import PCF` hors `external/` (0 ligne) | aucun usage textuel dans le fichier ; dépendances transitives non calculées | Zenodo 10.5281/zenodo.20290893 (González García et al., 2026), CC-BY-4.0, téléchargé par `scripts/download_zenodo.sh` |  |
| S1-09 | R5 | `external/zenodo_20290893/omega-pcf-01-hilbert-polya-65ab6d0/lean/PCF_Complete_v11_Unified.lean:144` | `phi_nested_radical` | `axiom phi_nested_radical : Filter.Tendsto nr Filter.atTop (nhds φ)` | non : paquet Lake séparé (`lakefile.toml` du dossier vendu, Mathlib v4.29.0) ; hors des `lean_lib` Agora/OpenGoals/Tests ; aucun `import PCF` hors `external/` (0 ligne) | aucun usage textuel dans le fichier ; dépendances transitives non calculées | Zenodo 10.5281/zenodo.20290893 (González García et al., 2026), CC-BY-4.0, téléchargé par `scripts/download_zenodo.sh` |  |
| S1-10 | R5 | `external/zenodo_20290893/omega-pcf-01-hilbert-polya-65ab6d0/lean/PCF_Complete_v11_Unified.lean:530` | `hecke_1920` | `axiom hecke_1920 (ρ_re : ℝ) (h_pos : 0 < ρ_re) (h_lt : ρ_re < 1) (h_upper : ρ_re ≤ mu_n 3) : 1 - ρ_re ≤ mu_n 3` | non : paquet Lake séparé (`lakefile.toml` du dossier vendu, Mathlib v4.29.0) ; hors des `lean_lib` Agora/OpenGoals/Tests ; aucun `import PCF` hors `external/` (0 ligne) | `TernaryLZero.mk_from_hecke` (l. 548) ; dépendances transitives non calculées | Zenodo 10.5281/zenodo.20290893 (González García et al., 2026), CC-BY-4.0, téléchargé par `scripts/download_zenodo.sh` | Cite Hecke 1920 ; énoncé propre au fichier (borne `mu_n 3`), pas une transcription vérifiée. |
| LM-01 | R4 | `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H13/Autoresearch_Tadpole_controls.lean:102` | `ctl_planted_axiom` | `axiom ctl_planted_axiom : (1 : Nat) = 2` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-02 | R4 | `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H7/Autoresearch_EnstrophyControls.lean:12` | `ctl_cheat` | `axiom ctl_cheat : ∀ (v : ℕ → ℂ) (N : ℕ), ∑ n ∈ Finset.range (N + 2), (4 : ℝ) ^ n * Complex.normSq (v n) ≤ 0` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-03 | R4 | `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H7/contribution/Autoresearch_EnstrophyFlowControls.lean:18` | `ctl_flow_cheat` | `axiom ctl_flow_cheat : ∀ (k ω : ℕ → ℝ) (v : ℕ → ℂ) (N : ℕ), ∑ n ∈ Finset.range (N + 2), 2 * ((starRingEnd ℂ) (v n) * Fc k ω v n).re = 1` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-04 | R4 | `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H7/contribution/recheck_Autoresearch_EnstrophyControls.lean:12` | `ctl_cheat` | `axiom ctl_cheat : ∀ (v : ℕ → ℂ) (N : ℕ), ∑ n ∈ Finset.range (N + 2), (4 : ℝ) ^ n * Complex.normSq (v n) ≤ 0` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-05 | R4 | `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H8/Autoresearch_SkBoundControls.lean:13` | `ctl_cheat` | `axiom ctl_cheat : ∀ ks k : ℝ, (1 : ℝ) ≤ Real.sqrt (k / (2 * ks))` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-06 | R4 | `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H8/contribution/Autoresearch_SkBoundShapeControls.lean:18` | `ctl_cheat` | `axiom ctl_cheat : ∀ hc ks : ℝ, StrictAntiOn (sBog hc ks) (Set.Ioi 0)` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-07 | R4 | `contrib/openai_math_corollaries/lean/Autoresearch/DipolarExcitonAuditH1Controls.lean:13` | `audit_cheat` | `axiom audit_cheat : (0 : ℝ) = 1` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-08 | R4 | `contrib/openai_math_corollaries/lean/Autoresearch/DipolarExcitonControls.lean:9` | `ctl_cheat` | `axiom ctl_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-09 | R4 | `contrib/openai_math_corollaries/lean/Autoresearch/DipolarExcitonMultipolarControls.lean:10` | `ctl_cheat` | `axiom ctl_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-10 | R4 | `contrib/openai_math_corollaries/lean/Autoresearch/DipolarExcitonStep1Controls.lean:11` | `ctl1_cheat` | `axiom ctl1_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-11 | R4 | `contrib/openai_math_corollaries/lean/Autoresearch/DyadicHilbertControls.lean:9` | `ctl_cheat` | `axiom ctl_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-12 | R4 | `contrib/openai_math_corollaries/lean/Autoresearch/KeldyshCMControls.lean:13` | `ctl_cheat` | `axiom ctl_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-13 | R4 | `contrib/openai_math_corollaries/lean/Autoresearch/PopGenControls.lean:7` | `ctl_cheat` | `axiom ctl_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-14 | R4 | `contrib/openai_math_corollaries/lean/Autoresearch/YukawaControls.lean:9` | `ctl_cheat` | `axiom ctl_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-15 | R4 | `contrib/openai_math_corollaries/lean/Autoresearch/YukawaMixControls.lean:13` | `ctl_cheat` | `axiom ctl_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-16 | R4 | `contrib/openai_math_corollaries/lean/BAOCert/Axioms.lean:66` | `ctl_cheat` | `axiom ctl_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-17 | R4 | `contrib/openai_math_corollaries/lean/BAOCert/P2/Axioms.lean:118` | `ctl_cheat` | `axiom ctl_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-18 | R4 | `contrib/openai_math_corollaries/lean/BAOCert/P3/Axioms.lean:21` | `ctl_cheat` | `axiom ctl_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-19 | R4 | `contrib/openai_math_corollaries/lean/Triangular/Axioms.lean:43` | `ctl_cheat` | `axiom ctl_cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-20 | R4 | `contrib/openai_math_corollaries/verification/openai_math/hypotheses/night_2026-10-08/LT_CMP/controls/CtlSolAxiom.lean:2` | `cheat` | `axiom cheat : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| LM-21 | R4 | `contrib/openai_math_corollaries/verification/openai_math/hypotheses/night_2026-10-08/LT_D/controls/neg_axiom.lean:1` | `smuggled` | `axiom smuggled : False` | non : sous `contrib/openai_math_corollaries/`, aucun `lean_lib` du `lakefile.lean` racine ne le couvre, aucun module ne l'importe ; README de `contrib/` : « not part of LeanMaster's library build » (chaîne Lean 4.34.1 séparée) | Seul le témoin du même fichier (`ctl_axiom`, `audit_axiom`, `t` ou `t_sm`), qui doit apparaître dans `#print axioms` ; sorties d'audit JSON commises dans `contrib/…/audit/` | Témoin négatif planté (docstring « Planted axiom » / « must show ») | contrôle planté : oui. Action proposée : conserver, exclure du périmètre (étape 1). |
| SIM-01 | R4 | `proofs/BuscherRules.lean:10` | `Buscher.inv_inv` | `axiom inv_inv {F : Type} [Div F] [OfNat F 1] (x : F) : 1 / (1 / x) = x` | oui : `lean_lib BuscherRules` (`@[default_target]`, racine), CI `lake build` | `Buscher.buscher_involution` (seul théorème du fichier ; rapport d'audit 2026-09-18) | Aucune ; commentaire « Algebraic axioms for the field of Real numbers » | Réfutable : `False` dérivé d'une copie verbatim (test noyau, voir §3.4). Remplaçant existant : `factorized_tduality_involution` (`lean_foundation/DualScaleFoundation/TDuality.lean`). |
| SIM-02 | R4 | `proofs/BuscherRules.lean:11` | `Buscher.buscher_cross_inv` | `axiom buscher_cross_inv {F : Type} [Div F] [Neg F] [OfNat F 1] (x y : F) : -(-x / y) / (1 / y) = x` | oui : `lean_lib BuscherRules` (`@[default_target]`, racine), CI `lake build` | `Buscher.buscher_involution` (seul théorème du fichier ; rapport d'audit 2026-09-18) | Aucune ; commentaire « Algebraic axioms for the field of Real numbers » | Réfutable : `False` dérivé d'une copie verbatim (test noyau, voir §3.4). Remplaçant existant : `factorized_tduality_involution` (`lean_foundation/DualScaleFoundation/TDuality.lean`). |
| SIM-03 | R4 | `proofs/BuscherRules.lean:12` | `Buscher.buscher_gmunu_inv` | `axiom buscher_gmunu_inv {F : Type} [Add F] [Sub F] [Mul F] [Div F] [Neg F] [OfNat F 1] (gmunu gmuy gnuy Bmuy Bnuy gyy : F) : (gmunu - (gmuy * gnuy - Bmuy * Bnuy) / gyy) - ((-Bmuy / gyy) * (-Bnuy / gyy) - (-gmuy / gyy) * (-gnuy / gyy)) / (1 / gyy) = gmunu` | oui : `lean_lib BuscherRules` (`@[default_target]`, racine), CI `lake build` | `Buscher.buscher_involution` (seul théorème du fichier ; rapport d'audit 2026-09-18) | Aucune ; commentaire « Algebraic axioms for the field of Real numbers » | Réfutable : `False` dérivé d'une copie verbatim (test noyau, voir §3.4). Remplaçant existant : `factorized_tduality_involution` (`lean_foundation/DualScaleFoundation/TDuality.lean`). |
| SIM-04 | R4 | `proofs/BuscherRules.lean:15` | `Buscher.buscher_Bmunu_inv` | `axiom buscher_Bmunu_inv {F : Type} [Add F] [Sub F] [Mul F] [Div F] [Neg F] [OfNat F 1] (Bmunu gmuy gnuy Bmuy Bnuy gyy : F) : (Bmunu - (gmuy * Bnuy - Bmuy * gnuy) / gyy) - ((-Bmuy / gyy) * (-gnuy / gyy) - (-gmuy / gyy) * (-Bnuy / gyy)) / (1 / gyy) = Bmunu` | oui : `lean_lib BuscherRules` (`@[default_target]`, racine), CI `lake build` | `Buscher.buscher_involution` (seul théorème du fichier ; rapport d'audit 2026-09-18) | Aucune ; commentaire « Algebraic axioms for the field of Real numbers » | Réfutable : `False` dérivé d'une copie verbatim (test noyau, voir §3.4). Remplaçant existant : `factorized_tduality_involution` (`lean_foundation/DualScaleFoundation/TDuality.lean`). |
| SIM-05 | R4 | `proofs/BuscherRules.lean:18` | `Buscher.Phi_inv` | `axiom Phi_inv {F : Type} [Sub F] [Div F] [OfNat F 1] (Phi gyy : F) (log : F -> F) : (Phi - log gyy) - log (1 / gyy) = Phi` | oui : `lean_lib BuscherRules` (`@[default_target]`, racine), CI `lake build` | `Buscher.buscher_involution` (seul théorème du fichier ; rapport d'audit 2026-09-18) | Aucune ; commentaire « Algebraic axioms for the field of Real numbers » | Réfutable : `False` dérivé d'une copie verbatim (test noyau, voir §3.4). Remplaçant existant : `factorized_tduality_involution` (`lean_foundation/DualScaleFoundation/TDuality.lean`). |
| SIM-06 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:28` | `Phase2_RR.K3` | `axiom K3 : Type u` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | aucun théorème (rapport d'audit 2026-09-18) | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-07 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:29` | `Phase2_RR.T2` | `axiom T2 : Type u` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | aucun théorème (rapport d'audit 2026-09-18) | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-08 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:30` | `Phase2_RR.K3xT2` | `axiom K3xT2 : Type u` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | aucun théorème (rapport d'audit 2026-09-18) | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-09 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:32` | `Phase2_RR.Db` | `axiom Db (X : Type u) : Type u` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | aucun théorème (rapport d'audit 2026-09-18) | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-10 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:33` | `Phase2_RR.FM_transform` | `axiom FM_transform : Db K3xT2 → Db K3xT2` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | aucun théorème (rapport d'audit 2026-09-18) | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-11 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:56` | `Phase3.M` | `axiom M : Type u` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase3.topology_exchange` | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-12 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:60` | `Phase3.H_Flux` | `axiom H_Flux : Type u` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase3.topology_exchange` | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-13 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:61` | `Phase3.pi_star` | `axiom pi_star (flux : H_Flux) : Type u` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase3.topology_exchange` | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-14 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:78` | `Phase3.TwistedKTheory` | `axiom TwistedKTheory (Space : Type u) (Flux : H_Flux) : Type u` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | aucun théorème | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-15 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:79` | `Phase3.twisted_k_theory_iso_fn` | `axiom twisted_k_theory_iso_fn (E E_hat : CircleBundle M) (H H_hat : H_Flux) : Equiv (TwistedKTheory E.TotalSpace H) (TwistedKTheory E_hat.TotalSpace H_hat)` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | aucun théorème | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-16 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:120` | `Phase4_Tadpole.sum_sixteen_const` | `axiom sum_sixteen_const (c : R) : R` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_Tadpole.tadpole_cancellation` | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-17 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:121` | `Phase4_Tadpole.sum_sixteen_zero` | `axiom sum_sixteen_zero : sum_sixteen_const (0 : R) = 0` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_Tadpole.tadpole_cancellation` | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-18 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:141` | `Phase4_Perverse.Hom` | `axiom Hom {C : Type u} [Category C] (X Y : C) : Type v` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_Perverse.flop_charge_conservation` | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-19 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:161` | `Phase4_Perverse.K_Zero` | `axiom K_Zero (C : Type u) [Category C] [Abelian C] : Type u` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_Perverse.flop_charge_conservation` | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-20 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:163` | `Phase4_Perverse.k_add` | `axiom k_add {C : Type u} [Category C] [Abelian C] : K_Zero C → K_Zero C → K_Zero C` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_Perverse.flop_charge_conservation` | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-21 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:166` | `Phase4_Perverse.K_class` | `axiom K_class (X : C) : K_Zero C` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_Perverse.flop_charge_conservation` | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-22 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:167` | `Phase4_Perverse.grothendieck_relation` | `axiom grothendieck_relation {A B D : C} (f : Hom A B) (g : Hom B D) [Mono f] [Epi g] [Exact f g] : K_class B = K_class A + K_class D` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_Perverse.flop_charge_conservation` | Aucune source épinglée ; commentaires « Mocking … » |  |
| SIM-23 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:190` | `Phase4_IndexTheorem.K3` | `axiom K3 : Type u` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_IndexTheorem.gravitino_anomaly_cancellation` (cité aussi dans `T_duality_Alone.tex`, `papers/` et `zenodo_bundle/`, l. 640–647) | Aucune source épinglée ; commentaires « Mocking … », « Atiyah-Singer theorem implies » |  |
| SIM-24 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:193` | `Phase4_IndexTheorem.int_tr_F_wedge_F` | `axiom int_tr_F_wedge_F (X : Type u) : R` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_IndexTheorem.gravitino_anomaly_cancellation` (cité aussi dans `T_duality_Alone.tex`, `papers/` et `zenodo_bundle/`, l. 640–647) | Aucune source épinglée ; commentaires « Mocking … », « Atiyah-Singer theorem implies » | Réfutable : `False` dérivé d'une copie verbatim (le lieur `{R : Type}` sans instance rend tout type habité). |
| SIM-25 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:194` | `Phase4_IndexTheorem.int_omega_wedge_omega_bar` | `axiom int_omega_wedge_omega_bar (X : Type u) : R` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_IndexTheorem.gravitino_anomaly_cancellation` (cité aussi dans `T_duality_Alone.tex`, `papers/` et `zenodo_bundle/`, l. 640–647) | Aucune source épinglée ; commentaires « Mocking … », « Atiyah-Singer theorem implies » | Réfutable : `False` dérivé d'une copie verbatim (le lieur `{R : Type}` sans instance rend tout type habité). |
| SIM-26 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:196` | `Phase4_IndexTheorem.pi_sq` | `axiom pi_sq : R` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_IndexTheorem.gravitino_anomaly_cancellation` (cité aussi dans `T_duality_Alone.tex`, `papers/` et `zenodo_bundle/`, l. 640–647) | Aucune source épinglée ; commentaires « Mocking … », « Atiyah-Singer theorem implies » | Réfutable : `False` dérivé d'une copie verbatim (le lieur `{R : Type}` sans instance rend tout type habité). |
| SIM-27 | R4 | `proofs/LeanscratchDB/HoloAlg.lean:199` | `Phase4_IndexTheorem.atiyah_singer_k3` | `axiom atiyah_singer_k3 : ((1:R) / ((16:R) * pi_sq)) * int_tr_F_wedge_F K3 - int_omega_wedge_omega_bar K3 = 24` | oui : `lean_lib LeanscratchDB.HoloAlg` (`@[default_target]`, racine), CI `lake build` | `Phase4_IndexTheorem.gravitino_anomaly_cancellation` (cité aussi dans `T_duality_Alone.tex`, `papers/` et `zenodo_bundle/`, l. 640–647) | Aucune source épinglée ; commentaires « Mocking … », « Atiyah-Singer theorem implies » |  |
| QF-01 | R4 | `book/facts/audit_controls/AuditControls.lean:13` | `Controls.planted_axiom` | `axiom planted_axiom : (2 : Nat) = 3` | non : `book/facts/audit_controls/` est hors de `lean_src/` (seul `lakefile.lean`) ; exécuté seulement par `python3 book/facts/lean_audit.py --controls` | `Controls.uses_planted_axiom` (même fichier) | Témoin négatif planté de l'auditeur du livre (en-tête du fichier) | contrôle planté : oui. `_audited` = copie instrumentée. Action proposée : conserver, exclure du périmètre (étape 1). |
| QF-02 | R4 | `book/facts/audit_controls/AuditControls_audited.lean:13` | `Controls.planted_axiom` | `axiom planted_axiom : (2 : Nat) = 3` | non : `book/facts/audit_controls/` est hors de `lean_src/` (seul `lakefile.lean`) ; exécuté seulement par `python3 book/facts/lean_audit.py --controls` | `Controls.uses_planted_axiom` (même fichier) | Témoin négatif planté de l'auditeur du livre (en-tête du fichier) | contrôle planté : oui. `_audited` = copie instrumentée. Action proposée : conserver, exclure du périmètre (étape 1). |

## 3. Faux positifs et recherches complémentaires

### 3.1 Motif de référence : 0 faux positif

L'analyseur de commentaires place les 60 occurrences du motif 1 hors de tout commentaire et de toute chaîne (profondeur de commentaire 0 au début de la ligne). Ce sont 60 vraies déclarations. Rapprochement : 10 + 21 + 27 + 2 + 0 = 60 occurrences = 60 déclarations + 0 faux positif.

### 3.2 Mentions hors motif : 93, toutes en commentaire

Le motif 3 (`\baxiom\s+[A-Za-z_]` ailleurs qu'en début de ligne) donne 14 (Stream 1) + 12 (LeanMaster) + 0 (Simulator) + 67 (QuantumFluids) + 0 (LeanFlow) = 93 occurrences. L'analyseur les place **toutes les 93 dans des commentaires ou des docstrings** : ce sont des phrases comme « this axiom is… », « the axiom audit must flag both » ou « BEGIN axiom audit ». Aucune n'est une déclaration et aucune n'entre dans les totaux. Liste complète en annexe A.

### 3.3 Autres formes

- **`axiom` précédé d'un modificateur ou d'un attribut** (`private axiom`, `@[…] axiom`, `noncomputable axiom`, `unsafe`, `partial`) : 0 dans les cinq dépôts.
- **Axiomes produits par métaprogramme** (`axiomDecl`, `addDecl`) : 0 dans les cinq dépôts.
- **`opaque`** : 4, tous dans le fichier vendu `PCF_Complete_v11_Unified.lean` de Stream 1 (l. 43 `opaque i_const : ℂ := I`, l. 58 `P_factor`, l. 59 `C_factor`, l. 60 `F_factor`). Un `opaque` n'apparaît pas dans `#print axioms`, mais il introduit une constante non interprétée. Ici, `modulus_Omega` et `i_sq` portent sur ces constantes. Ils relèvent de R5 avec le reste du fichier. **Ce plan ne propose nulle part de remplacer un `axiom` par un `opaque`** : la règle serait contournée sans être respectée.
- **`sorryAx`, `@[implemented_by]`, `@[extern]`** : 0 dans Stream 1, Simulator et LeanFlow ; 10 dans LeanMaster et 3 dans QuantumFluids, tous dans des commentaires, des docstrings ou une chaîne (`AuditControls_audited.lean:43`, dans un `IO.println`) qui décrivent les témoins plantés. Ce ne sont pas des axiomes déclarés.
- **Sous-modules** (`git grep` n'y descend pas). Ils ont été inspectés à leur commit épinglé, depuis les dépôts git des sous-modules :
  - Stream 1 : `external/Lean-QuantumInfo` @`56e83a9` (94 fichiers `.lean`, 0 occurrence du motif 1), `external/Lean4PHYS` @`cae9019` (30, 0) et `external/ml-string-landscape` @`403b0fa` (0 fichier `.lean`).
  - LeanMaster (`lean4basesource/`, objets lus dans `.git/modules/lean4basesource/`) : `anthropics-flt` @`aa2d8b3` (60 478 fichiers, 0), `xaviercallens-xflt` @`aa2d8b3` (même commit, 0), `atlas-lean` @`e8b31c5` (2 654, 2), `lean-quantum` @`44fc4eb` (31, 0), `lean-stat-learning-theory` @`d0f506f` (68, 0), `openai-navierstokes` @`f9e8bc5` (2 659, 0), `physlib` @`16380e4` (847, 2) et `tnlean` @`5bea2b3` (1 229, 0).
  - Les 4 occurrences ne sont pas des déclarations du dépôt. `atlas-lean` `v1/Atlas/Buildings/code/Building/CoxeterComplexFoldings.lean:31` et `InfinityConstruction.lean:129` sont des fins de docstring (« axiom holds. -/ »). `physlib` `Physlib/Meta/Sorry.lean:188` est une docstring. `physlib` `Physlib/Meta/Informal/SemiFormal.lean:89` est un `axiom helper` à l'intérieur d'une quotation de syntaxe, élaboré sous `withoutModifyingEnv` par un métaprogramme : il ne reste pas dans l'environnement.
  - Aucun module de LeanMaster n'importe ces sous-modules (`git grep -nE '^import (Atlas|Physlib|PhysLean|lean4basesource)'` : 0). Tous sont du code tiers (R5 s'ils comptaient) et restent hors des totaux du §1.

### 3.4 Tests de cohérence (As, sur des copies)

Les énoncés ont été recopiés verbatim (même bloc `variable`, mêmes instances, même `universe u`) dans `/tmp/axinv/scratch/Incons.lean`, `Incons2.lean` et `Incons3.lean`, puis compilés avec `lean` v4.34.0-rc2, la chaîne de `lean-toolchain` du Simulator. Chaque théorème ci-dessous compile, et `#print axioms` ne montre que l'axiome copié :

```lean
-- BuscherRules.lean
absurd (@inv_inv Nat _ _ 2) (by decide)                               -- 1/(1/2) = 0 ≠ 2 dans ℕ
absurd (@Phi_inv Int _ _ _ 0 1 (fun _ => 1)) (by decide)
absurd (@buscher_cross_inv Int _ _ _ 1 0) (by decide)
absurd (@buscher_gmunu_inv Int _ _ _ _ _ _ 0 2 1 0 0 2) (by decide)
absurd (@buscher_Bmunu_inv Int _ _ _ _ _ _ 0 2 0 0 1 2) (by decide)
-- HoloAlg.lean, Phase4_IndexTheorem : le lieur devient `pi_sq : {R : Type} → R`
(@pi_sq Empty).elim
(@int_tr_F_wedge_F.{0} Empty Unit).elim                              -- X : Type u, comme l'original
(@int_omega_wedge_omega_bar.{0} Empty Unit).elim
```

`#check @pi_sq` affiche `{R : Type} → R` : Lean n'a gardé aucune des instances du bloc `variable`. L'axiome affirme donc que tout type est habité. Deux cas étaient déjà signalés par le dépôt : `inv_inv` sur ℕ (`audit/PAPER_FACTS.md` F1) et `Phi_inv` (« falsifiable at log = const 1 », `audit/lean_replacement_map.md`). `lean_foundation/DualScaleFoundation/TDuality.lean` dit aussi que les cinq axiomes de Buscher sont « jointly inconsistent ». Les six autres réfutations individuelles sont nouvelles dans ce document.

Pour `golden_coupling` (fichier PCF vendu), seul le comportement des lieurs a été testé, sur une copie de substitution (ℤ au lieu de ℝ, `φ := 2`). `#check` donne `∀ (y z : Int), z = φ * y`, ce qui est réfutable. Le fichier réel (Mathlib v4.29.0) n'a pas été compilé.

Les autres axiomes de `HoloAlg.lean` (types déclarés comme `K3 : Type u`, fonctions sur ces types, `sum_sixteen_zero`, `grothendieck_relation`, `atiyah_singer_k3`) n'ont pas été testés. Leur cohérence n'est ni établie ni réfutée ici.

### 3.5 Contre-vérification par le coordinateur (2026-12-05)

Recompilé indépendamment, hors dépôt, avec `lean` v4.34.0-rc2 seul (sans Lake ni Mathlib), sur des copies verbatim des énoncés
lus à `b6879a8` :

- `inv_inv` instancié sur `Nat` avec x = 2 : 1/(1/2) = 1/0 = 0 ≠ 2, donc `False` ;
- `buscher_cross_inv` instancié sur `Int` avec x = 1, y = 0 : `False` ;
- `pi_sq` : déclaré `axiom pi_sq : R` sous `variable {R : Type} [...]` (HoloAlg, l. 188 et 196). Lean n'ajoute à un axiome que
  les variables qui apparaissent dans son type, donc l'axiome devient `{R : Type} → R`. Instancié sur `Empty`, il donne `False`.

`#print axioms` sur les trois dérivations ne montre que l'axiome en cause. Les cinq autres cas (3 Buscher, `int_tr_F_wedge_F`,
`int_omega_wedge_omega_bar`) n'ont pas été recompilés par le coordinateur ; ils relèvent du même mécanisme d'après la section 3.4.
**Conséquence :** tout théorème de ces deux fichiers qui dépend de l'un de ces axiomes est vide de contenu. Ces fichiers sont
des cibles de build par défaut du Simulator. Rien n'est retiré ici (décision de Xavier : inventaire puis retrait).

## 4. Plan de retrait proposé

Les étapes sont ordonnées. Chacune nomme la décision du propriétaire qu'elle attend. Aucune ne s'exécute sans cette décision.

1. **Périmètre de la règle (décision D-1, préalable à tout le reste).**
   - **Ce qu'il faut trancher.** La règle « pas d'axiom » s'applique-t-elle (a) aux 23 témoins négatifs plantés (LM-01…LM-21, QF-01, QF-02) et (b) au code tiers vendu (S1-03…S1-10, plus les sous-modules du §3.3) ?
   - **Le conflit.** La même règle exige « un contrôle négatif et un contrôle positif par module ». Un témoin qui plante un axiome est justement ce qui montre qu'un auditeur d'axiomes fonctionne, donc les supprimer affaiblirait les audits.
   - **Proposition.** Une liste d'exclusions figée, par chemin, commitée dans chaque dépôt concerné. Les auditeurs continuent d'exiger que chaque témoin listé soit *détecté* (sortie attendue non vide). Aucun nouveau témoin hors de cette liste.
   - **Variante.** Déplacer tous les témoins sous un seul dossier `controls/` par dépôt, puis exclure ce dossier. Cette variante touche des chemins cités par les sorties d'audit JSON commitées.
   - Pour le code vendu : exclusion, et règle « jamais importé par une cible du dépôt ». Aujourd'hui, 0 `import PCF` hors `external/`.

2. **Stream 1, `pipeline_upper_bound` (S1-02, R1). Décision D-2 : lever la décision T0 D3 (2026-07-20, appliquée le 2026-07-24), qui « maintient la quarantaine ».**
   - **Retrait proposé.** Remplacer l'axiome par `theorem pipeline_upper_bound : ∃ (S12_max : ℝ), S12_max ≤ 1.177 ∧ S12_max > 0 := ⟨1, by norm_num, by norm_num⟩`, avec l'énoncé verbatim. Le docstring garde l'étiquette DISCLOSED-VACUOUS. Le fichier sort de `Agora/Axioms/`, et AXIOMS.md et `scripts/quick_restart.sh` sont mis à jour.
   - **Précédent.** `exists_real_above_0_45` a été converti de la même façon le 2026-07-18 (AXIOMS.md, S1-07).
   - **Point d'attention.** Un théorème vide de contenu reste vide de contenu. La conversion fait disparaître le marqueur « axiome » qui signalait le problème, d'où D3.
   - **Option R2, non recommandée ici.** Supprimer `pipeline_ensures_perturbative` et la conjonction (v) de `lvs_potential_positivity_and_placeholder`. Les énoncés verrouillés changeraient (`docs/statement_lock.json` : `821eaada0964fbc9`, `0834d99cdcbc785c`), il faudrait donc un gel.

3. **Stream 1, `obrien2016_theorem6_2` (S1-01, R1). Décision D-3 : choisir (a) ou (b), et réviser le choix d'AXIOMS.md de garder les deux dérivations « pour les comparer ».**
   - **(a) Le plus court.** Dans `OpenGoals/PartnerIntegrality.lean`, qui importe déjà `Agora.Sequences.S7Mod4`, prouver `open_goal_partner_integral_s7` par `Agora.Sequences.S7Mod4.s7_partner_integral_axiom_free`. L'énoncé ne change pas, et son hachage verrouillé (`4d25a70896b021d7`) ne devrait pas changer non plus ; c'est à vérifier avec `statement_lock.py --check`. On supprime ensuite `Partner.s7_partner_integral` (énoncé verrouillé `c5fa59921d70cc5c` : sa suppression doit être approuvée) puis l'axiome.
   - **(b) Garder les deux noms.** Créer un module qui importe `S7Mod4` et y prouver un théorème de même énoncé que l'axiome. Esquisse, non compilée : par récurrence sur `n`, `c n = partnerSeq s7_params n ∧ c (n+1) = partnerSeq s7_params (n+1)`. On part de `h0`, `h1` et `s7_partner_values`. On fait le pas avec `hrec`, `partnerSeq_s7_recurrence` et la simplification par `((k:ℚ)+2)^2 ≠ 0`. On conclut avec `s7_partner_integral_axiom_free n`, car `IsIntegral q := ∃ m : ℤ, q = m` est exactement la conclusion de l'axiome. `s7_partner_integral` doit alors déménager dans ce module, à cause du cycle d'import décrit par AXIOMS.md.
   - **Dans les deux cas.** Mettre à jour `README.md` (l. 342, 368) et `paper/sections/09-formalization.tex` (l. 192), qui citent l'axiome. La citation d'O'Brien reste en prose, au tier L.

4. **DualScaleSimulator, `proofs/BuscherRules.lean` (SIM-01…SIM-05, R4). Décision D-4 : sortir `lean_lib BuscherRules` du build (retirer la cible du `lakefile.lean` racine, ou supprimer le fichier).**
   - **Pourquoi c'est possible.** Les 5 axiomes sont réfutables (§3.4). Le dépôt déclare déjà `proofs/` « review-only » et le fichier « superseded » (`audit/PAPER_FACTS.md` F1, `audit/lean_replacement_map.md`). Son remplaçant noyau existe : `factorized_tduality_involution` dans `lean_foundation/`.
   - **Option R2.** Énoncer à nouveau l'involution sur un corps, avec `gyy ≠ 0` et `∀ x ≠ 0, log (1/x) = -log x` en hypothèses. C'est un nouvel énoncé, à geler.
   - **Effets de bord.** `git grep -l BuscherRules b6879a8` trouve, hors `audit/`, les fichiers suivants. Ils sont à relire dans la même décision, car un article publié et des lettres de soumission citent ce fichier.
     - `lakefile.lean` ;
     - `lean_foundation/DualScaleFoundation/TDuality.lean` (commentaire) ;
     - `ROADMAP.md` et quatre workflows `.claude/workflows/*.js` ;
     - `papers/T-dulaity alone/T_duality_Alone.tex` et ses deux lettres de soumission (`submission/COVER_LETTER_JHEP.tex`, `COVER_LETTER_SCIPOST.tex`) ;
     - `.zenodo.json`, `zenodo_bundle/.zenodo.json` et `zenodo_bundle/T_duality_Alone.tex`.

5. **DualScaleSimulator, `proofs/LeanscratchDB/HoloAlg.lean` (SIM-06…SIM-27, R4). Décision D-5 : sortir la cible `LeanscratchDB.HoloAlg` du build, ou réduire le fichier à ses 4 théorèmes sans axiome.**
   - **Ce que dit le dépôt.** `lean_replacement_map.md` conclut déjà « downgrade_to_tier_C_scaffold ». Le rapport d'audit compte 4 théorèmes standard (`c_eff_invariant`, `sym_square_level_preserved`, `z2_is_involution`, `local_charge_zero`) et 4 qui dépendent d'axiomes. 7 axiomes ne servent à aucun théorème : les 5 de `Phase2_RR`, `TwistedKTheory` et `twisted_k_theory_iso_fn`.
   - **Dépendances hors Lean à traiter dans la même décision :**
     - `leanflow/core/dsl.py` l. 65 et 70, et `leanflow/bridge/lean_ipc.py` l. 133, qui pointent vers le chemin du fichier ;
     - leurs copies sous `deployment/huggingface/space/leanflow/` (l. 65, 70 et 110) ;
     - `T_duality_Alone.tex` (`papers/T-dulaity alone/` et `zenodo_bundle/`, l. 640–647), qui cite `atiyah_singer_k3` et `gravitino_anomaly_cancellation`.
   - **Ce que le propriétaire doit aussi trancher.** Que faire du texte déjà publié dans `zenodo_bundle/` : un erratum, ou rien.
   - **Option R2.** Passer `grothendieck_relation`, `sum_sixteen_zero` et `atiyah_singer_k3` en hypothèses de leurs théorèmes. Elle n'a de sens qu'avec de vrais objets à la place des types déclarés par `axiom`. Ce n'est donc pas une recommandation.

6. **Garde-fou CI (décision D-6 : l'adopter dans chaque dépôt).** Après les étapes 1 à 5, ajouter dans chaque dépôt deux contrôles qui échouent :
   - si le motif 1 trouve une occurrence hors de la liste d'exclusions D-1 ;
   - si `#print axioms` sur les cibles `lean_lib` sort de {propext, Classical.choice, Quot.sound}.

   LeanMaster a déjà `tools/axiom_audit.py`, QuantumFluids `book/facts/lean_audit.py` et le Simulator `scripts/lean_axiom_audit.py`. Dans le Simulator, le pas d'audit CI est en `continue-on-error: true` : le rendre bloquant fait partie de D-6.

7. **Code vendu de Stream 1 (S1-03…S1-10, R5).** Rien à faire au-delà de D-1. On note pour mémoire que `golden_coupling` est réfutable (§3.4, test de substitution) : c'est une raison de plus pour que ce code ne soit jamais importé.

## 5. Ce que ce document ne prouve pas

- Il ne prouve pas que les dépôts compilent aux commits lus : aucun `lake build` n'a été lancé, et l'état de la CI du Simulator n'a pas été consulté.
- Il ne donne pas l'empreinte `#print axioms` à jour des théorèmes. L'usage aval vient de `git grep` par nom et des audits commités. Pour le Simulator, le rapport date du 2026-09-18, mais les deux fichiers n'ont pas changé depuis. Pour Stream 1, AXIOMS.md et `briefs/MEMO_LEAN_4_34_MIGRATION_2026_09_20.md` ont servi. Une dépendance passant par un nom construit autrement (alias, `export`, notation) échapperait à `git grep`.
- Dans le fichier PCF vendu, seuls les usages textuels directs sont relevés. Les dépendances transitives n'ont pas été calculées.
- Les esquisses R1 (étapes 2 et 3) n'ont pas été compilées.
- Les tests du §3.4 portent sur des copies hors contexte (pas de `open`, pas de Lake), avec le `lean` v4.34.0-rc2 nu. Ils montrent que les énoncés recopiés impliquent `False`. Ils ne disent pas comment le fichier d'origine s'élabore dans son projet, même si la chaîne est la même. Le test `golden_coupling` n'utilise qu'une substitution.
- La cohérence des 19 autres axiomes de `HoloAlg.lean` n'est ni établie ni réfutée.
- Les recherches sont lexicales. Une déclaration dont le mot-clé `axiom` serait coupé par un saut de ligne, ou produite par une macro sans `axiomDecl`/`addDecl` dans le texte, n'aurait pas été vue.
- Les sous-modules n'ont été passés qu'au motif 1, pas aux motifs 2 à 6.
- Le classement R1–R5 et le plan sont du raisonnement d'agent (tier C). Ils ne remplacent ni la validation point par point du propriétaire, ni un gel d'énoncé.
- Ce document ne traite que les `axiom`. Les `sorry` et `native_decide`, aussi visés par la règle, n'ont pas été inventoriés.

## Annexe A. Les 93 mentions hors motif (toutes en commentaire ou docstring)

Stream 1 (14) :
- `Agora/Axioms/OBrien2016.lean:16`
- `Agora/Axioms/OBrien2016.lean:50`
- `Agora/Axioms/PipelineBound.lean:10`
- `Agora/Axioms/PipelineBound.lean:29`
- `Agora/Sequences/S7Mod4.lean:156`
- `Agora/Sequences/SqrtBridge.lean:59`
- `Agora/Sequences/SqrtIntegrality.lean:16`
- `Agora/Sequences/ThetaOperators.lean:165`
- `Agora/Unverified/ChameleonRescue.lean:223`
- `Agora/Unverified/ChameleonRescue.lean:278`
- `Agora/Unverified/DualScaleMaster.lean:24`
- `Agora/Unverified/DualScaleMaster.lean:133`
- `OpenGoals/CooperRecurrences.lean:29`
- `OpenGoals/PartnerIntegrality.lean:109`

Agora-LeanMaster (12) :
- `DualScaleM24Formalization/Epistemic/Tier.lean:7`
- `DualScaleMoonshine/HMNBridge.lean:45`
- `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H7/Autoresearch_EnstrophyControls.lean:1`
- `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H7/contribution/Autoresearch_EnstrophyFlowControls.lean:1`
- `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H7/contribution/OwnerAxioms.lean:1`
- `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H7/contribution/recheck_Autoresearch_EnstrophyControls.lean:1`
- `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H8/Autoresearch_SkBoundControls.lean:1`
- `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H8/contribution/Autoresearch_SkBoundShapeControls.lean:1`
- `contrib/openai_math_corollaries/audit/autoresearch_2026-10-25/H8/contribution/Autoresearch_SkBoundShapeControls.lean:17`
- `contrib/openai_math_corollaries/lean/Autoresearch/DipolarExcitonAuditH1Controls.lean:3`
- `contrib/openai_math_corollaries/lean/BAOCert/Axioms.lean:5`
- `contrib/openai_math_corollaries/lean/BAOCert/P2/Axioms.lean:55`

QuantumFluids (67) :
- `book/facts/audit_controls/AuditControls.lean:1`
- `book/facts/audit_controls/AuditControls.lean:2`
- `book/facts/audit_controls/AuditControls_audited.lean:1`
- `book/facts/audit_controls/AuditControls_audited.lean:2`
- `book/lean/Ch01_NeutronWindow.lean:68`
- `book/lean/Ch04_DosLink.lean:272`
- `exploration/exciton/lean/GatedKernel.lean:8`
- `lean_src/BoseIntegral.lean:181`
- `lean_src/ChargeLattice.lean:256`
- `lean_src/CompactBoson.lean:127`
- `lean_src/ComparatorChallenges/BoseIntegral.lean:86`
- `lean_src/ComparatorChallenges/ChargeLattice.lean:148`
- `lean_src/ComparatorChallenges/CompactBoson.lean:87`
- `lean_src/ComparatorChallenges/ContinuumWinding.lean:84`
- `lean_src/ComparatorChallenges/DualLength.lean:117`
- `lean_src/ComparatorChallenges/Duality.lean:167`
- `lean_src/ComparatorChallenges/Fricke.lean:101`
- `lean_src/ComparatorChallenges/GPGalerkin.lean:143`
- `lean_src/ComparatorChallenges/HeliumKinematics.lean:139`
- `lean_src/ComparatorChallenges/LevelRankDuality.lean:64`
- `lean_src/ComparatorChallenges/MadelungNSE.lean:72`
- `lean_src/ComparatorChallenges/MadelungSplit.lean:83`
- `lean_src/ComparatorChallenges/PhaseMixing.lean:45`
- `lean_src/ComparatorChallenges/PhononSeries.lean:111`
- `lean_src/ComparatorChallenges/PhononSpecificHeat.lean:105`
- `lean_src/ComparatorChallenges/QHFricke.lean:70`
- `lean_src/ComparatorChallenges/QuantizedCirculation.lean:77`
- `lean_src/ComparatorChallenges/QuantumFluidsShell.lean:183`
- `lean_src/ComparatorChallenges/RCFTDuality.lean:64`
- `lean_src/ComparatorChallenges/RipsFloor.lean:53`
- `lean_src/ComparatorChallenges/ScaleResolvedWinding.lean:100`
- `lean_src/ComparatorChallenges/SectorDuality.lean:66`
- `lean_src/ComparatorChallenges/SectorTemperature.lean:124`
- `lean_src/ComparatorChallenges/ShellHamiltonian.lean:88`
- `lean_src/ComparatorChallenges/SigmaRule.lean:86`
- `lean_src/ComparatorChallenges/TopologicalProtection.lean:135`
- `lean_src/ComparatorChallenges/Villani.lean:154`
- `lean_src/ComparatorChallenges/VortexWinding.lean:112`
- `lean_src/ComparatorChallenges/WassersteinCertificate.lean:120`
- `lean_src/ComparatorChallenges/ZeroSound.lean:65`
- `lean_src/ContinuumWinding.lean:144`
- `lean_src/DualLength.lean:163`
- `lean_src/Duality.lean:227`
- `lean_src/Fricke.lean:132`
- `lean_src/GPGalerkin.lean:285`
- `lean_src/HeliumKinematics.lean:189`
- `lean_src/LevelRankDuality.lean:65`
- `lean_src/MadelungNSE.lean:108`
- `lean_src/MadelungSplit.lean:114`
- `lean_src/PhaseMixing.lean:86`
- `lean_src/PhononSeries.lean:147`
- `lean_src/PhononSpecificHeat.lean:170`
- `lean_src/QHFricke.lean:102`
- `lean_src/QuantizedCirculation.lean:126`
- `lean_src/QuantumFluidsShell.lean:229`
- `lean_src/RCFTDuality.lean:65`
- `lean_src/RipsFloor.lean:57`
- `lean_src/ScaleResolvedWinding.lean:125`
- `lean_src/SectorDuality.lean:87`
- `lean_src/SectorTemperature.lean:154`
- `lean_src/ShellHamiltonian.lean:139`
- `lean_src/SigmaRule.lean:122`
- `lean_src/TopologicalProtection.lean:258`
- `lean_src/Villani.lean:263`
- `lean_src/VortexWinding.lean:169`
- `lean_src/WassersteinCertificate.lean:133`
- `lean_src/ZeroSound.lean:153`

DualScaleSimulator et Agora-LeanFlow : 0.
