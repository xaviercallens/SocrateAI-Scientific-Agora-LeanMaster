# LeanMaster — instructions for Claude sessions

Lean 4 (v4.34.0-rc2) + Mathlib (v4.34.0-rc2) formalization of the mathematics around T-duality, K3 × T² lattices,
double field theory and the dual-scale bound. Skills in `.claude/skills/` load automatically:
start with `/leanmaster-onboard`.

* Verified status and the exact statements others may build on: `docs/VERIFIED_FOUNDATION.md`.
* How other projects/sessions reuse this repo: `docs/USING_LEANMASTER.md`. Lessons: `LL.md` §S2, §S2-I.
* Before claiming anything is proved: build the library target, `sorry` grep, `tools/axiom_audit.py`,
  `tools/statement_lock.py --check`; recompile subagent output yourself.
* Single-file compile: `lake env lean -DmaxHeartbeats=1000000 -DmaxRecDepth=8000 File.lean`
  (`lake env lean` ignores `lakefile.lean` options).
* Tiers in all prose: A kernel-checked / L literature (pin `papers/foundations/<file>.txt` + lines) /
  C conjecture. Never "zero axioms" or "100% verified"; the axioms are `propext`, `Classical.choice`,
  `Quot.sound`.
* Large data (`.lake`, Mathlib, clones, models, scratch projects) → `/mnt/disks/disk-socrateai-local-1/leanmaster/`.
* Book: `papers/book/` (`BOOK_BIBLE.md` is binding for chapter work; build with `papers/book/build_book.sh`).

## Plan de travail en cours (décembre 2026)

Avant toute tâche, lis `docs/RAPPORT_CLAUDE_CODE_2026-12.md` (version du 4 décembre 2026). Il fixe les priorités P0 à P3, la décision sur le sélecteur K3 (section 1 bis : X₃ retenu, X₄ en contrôle, Fricke en repli) et les prompts par agent (section 3).

Règles qui s'appliquent à toute session :

- Tiers A / As / L / C / X sur chaque affirmation ; aucun agent ne promeut seul une affirmation d'un tier à un autre.
- Énoncés gelés dans `Statements.lean` ; l'agent ne fournit que preuves, certificats et contrôles.
- Axiomes autorisés : propext, Classical.choice, Quot.sound. Pas de sorry, pas d'axiom.
- Un contrôle négatif et un contrôle positif par module ; une section « Ce que ce module ne prouve pas » dans chaque README.
- Pré-enregistrement sous tag git avant toute expérience numérique.
- Quarantaine : α′ = ℓ_P c/H₀, énergie noire holographique avec L = c/H, identification fluide ↔ K3, M₂₄ comme sélecteur, verrou 27720.

Ordre de démarrage : tâches P0 en Lean d'abord. Le test des rapports de charges (point 8) reste bloqué tant que les conventions de cadre de dualité ne sont pas vérifiées.
