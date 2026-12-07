# Brouillon de mail aux auteurs de la bibliothèque de q-séries (NON ENVOYÉ)

**Statut : brouillon pour Xavier, qui l'enverra lui-même s'il le souhaite ; rien n'a été envoyé.**

Destinataires : les auteurs de arXiv 2607.01544. Adresses relevées le 2026-12-07 sur la première page de la v3 (14 août
2026) : Kenny Lau <kenny@axiommath.ai>, Seewoo Lee <seewoo5@berkeley.edu>, Ken Ono <ken@axiommath.ai>.

**Revérifié le 2026-12-07** : toujours aucune licence (`license: null`), et le dernier commit reste `dd2ad2f` (2026-11-24).
Notre dépendance Lake (`bridges/qseries_v436/`) est toujours épinglée sur `dd2ad2f`. Le texte ci-dessous reste exact. Une autre voie possible est une issue GitHub sur `AxiomMath/RogersRamanujan`, ce qui
serait public.

Contexte (vérifié le 2026-12-06) :
- le dépôt `github.com/AxiomMath/RogersRamanujan`, au commit `dd2ad2f`, ne contient aucun fichier de licence, et l'API GitHub renvoie
  `license: null` ;
- son README annonce « Lean and Mathlib version 4.36.0 ».

---

**Subject:** Licence for AxiomMath/RogersRamanujan (formalized q-series, arXiv 2607.01544)

Dear Dr. Lau, Dr. Lee and Prof. Ono,

Thank you for "Formalized q-series: The Rogers–Ramanujan Identities and Beyond" and for releasing the Lean code. We maintain
LeanMaster (github.com/xaviercallens/SocrateAI-Scientific-Agora-LeanMaster), a public Lean 4 + Mathlib project on lattices,
T-duality and modular objects around K3. We would like to build on your library, in particular `qPochhammerInf`, `bInv` and the
Jacobi triple product, in order to state product identities such as ∏(1 − qʳ)^{−24} = Σ p₂₄(n) qⁿ as theorems over your
infinite products rather than over truncations.

The repository does not currently include a licence file, so we have not copied or redistributed any of its code. For now we
only reference it as a Lake dependency pinned to commit dd2ad2f, in a separate project. Would you consider adding an
open-source licence, for example Apache-2.0 as Mathlib uses? If you plan to upstream parts of it to Mathlib, we would also be
glad to wait for that and depend on Mathlib directly.

We will cite the paper and the repository in anything we publish that uses it.

With best regards,
Xavier Callens

---
Generated-by: Claude (Opus 5.5), 2026-12-06 | Verified-by: — | Reviewed-by: Xavier (en attente)
