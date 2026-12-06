# WP6 v3 — S3.0 : re-dérivation à l'aveugle (producteur ≠ vérificateur)

Les fichiers de ce répertoire ont été produits le 2026-12-06 par un agent distinct du rédacteur de
`docs/PREREG_WP6_V3_DRAFT_2026-12-06.md` et de l'agent D1. Ils sont copiés **sans modification** depuis le répertoire de
travail de cet agent.

## Règle de périmètre

- Seule lecture autorisée : le texte source `papers/foundations/2611_34924v3.txt` (arXiv 2611.34924 v3), cité par numéro de
  ligne.
- Interdits : tout fichier WP6, en particulier `experiments/`, `docs/PREREG_WP6*`, `docs/WP6_*`, `docs/wp6_v3_sizing/` et le
  brouillon v3.
- L'agent a donc dérivé la formule, la correspondance de signe et l'orientation de la variation (P3) sans connaître la forme
  proposée par v3.

## Fichiers

| fichier | sha256 | contenu |
|---|---|---|
| `DERIVATION.md` | `7f71fcf14c3f7ba50b8ba09e27d0ccf78b51241d03334ad28402ffdbc6166dae` | dérivation (Tier C), prémisses, points ouverts O1–O8 |
| `s1_sympy_checks.py` | `a5a776372bf03775589826fe5f1ac2b6de86f68cc333dc9e4b5c2103922bbf94` | 12 contrôles SymPy |
| `s1_out.txt` | `a2b9e4a84189d2fceb47af7cfe2da573fff33631b07c3ca475c46204fbe4631b` | sortie de s1 : 12 PASS |
| `s2_fock_wick.py` | `1d5238ebeaab31f40cd2a46154edbbc8218f4317aa8effab61f93aaece7a772c` | contrôle de Wick dans un espace de Fock tronqué (coefficients aléatoires) |
| `s3_fft_sign.py` | `ba29cff901ca78c97cd8d7dc0970b26bb6547aec23d44b95bec7ec13b92f657e` | contrôle numérique du terme principal de l. 5978–5985 aux grands J |
| `s3_out.txt` | `65ec6a0b8e0fe9f69e2530708b23ae250c741627cf050c832c1765d4598e6e85` | sortie de s3 |

## Remarques

- **CPU.** Le script `s2_fock_wick.py` a consommé environ **14,5 CPU-min**. La cause est le BLAS multithreadé sur des
  matrices complexes 2401 × 2401. Cela **dépasse l'allocation de 5 CPU-min** prévue pour ce contrôle. Les autres scripts ont
  tourné en un seul fil, en moins de 5 s chacun.
- **La sortie de s2 n'a pas été enregistrée.** Les nombres cités dans `DERIVATION.md` §2b et §6 (écart maximal 1,3·10⁻¹⁵,
  |Π|² = 0,22662, etc.) sont repris du terminal de l'agent. Ils ne sont pas vérifiables sur fichier.
- **Instance de s3.** `s3_fft_sign.py` utilise ϵ = 0,1, δ = 0,1 et un ψ lisse propre à l'agent. Ce n'est **pas** l'instance
  figée de v2/v3. Son tableau (rapport total/prédiction = 3,5 à J = 10, 17 à J = 20, 1,001 à J = 1280) renseigne sur
  l'asymptotique du seul terme ⟨MM⟩Re⟨VδV⟩, pas sur 𝔇 ni sur le terme croisé.
- **Tiers.** Tout est Tier C ou Tier X : dérivation d'agent, contrôles SymPy et NumPy. Rien n'est Tier A.

## Comparaison avec v3 (faite par le coordinateur, puis par le rédacteur de v3)

L'agent aveugle obtient :

  c = −2k_y𝒲[⟨MM⟩Re⟨VδV⟩ − Re⟨MV⟩Re⟨MδV⟩ − Im⟨MV⟩Im⟨MδV⟩] = −k_y𝒲 δ_g𝒢,  𝒲 > 0,

et donc c > 0 ⟺ crochet < 0.

v3 définit 𝔪 = s⟨MM⟩, 𝔅(τ_S, g; κ) = s Re⟨VδV⟩, 𝔠_Q = s Re⟨MV⟩ et κ𝔠_P = s Im⟨MV⟩. Ces définitions reprennent les mêmes
conventions Re = ½⟨{·,·}⟩ et Im = (1/2i)⟨[·,·]⟩. Elles donnent 𝔇 = s² × crochet, et c > 0 ⟺ 𝔇 < 0.

**Résultat : ACCORD**, sur la formule, sur la correspondance de signe et sur l'orientation de la variation. Le détail est dans
le brouillon v3, §3.0.

Generated-by: agent S3.0 aveugle (Claude) ; README par Claude (Opus 5.5) | Verified-by: comparaison par le coordinateur et par le rédacteur v3 | Reviewed-by: Xavier (en attente)
