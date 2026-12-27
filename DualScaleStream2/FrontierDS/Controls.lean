import DualScaleStream2.FrontierDS.Window

/-!
# Negative and non-vacuity controls for `SocrateAI.FrontierDS` (N1–N4)

Standing rule: every headline theorem ships explicit Lean-proved boundary and negative controls.
-/

namespace SocrateAI.FrontierDS

/-- N1 — bord Minkowski (A = 1, B = 2, C = 1, m = 6) : x = 1 est critique avec V = 0,
    et la borne inférieure stricte 1/4 < AC/B² échoue. -/
theorem ctl_minkowski_edge :
    (6 : ℝ) * 1 - 7 * 2 * 1 + 8 * 1 * (1 : ℝ) ^ 2 = 0 ∧
    (1 : ℝ) - 2 * 1 + 1 * (1 : ℝ) ^ 2 = 0 ∧
    ¬ ((1 : ℝ) / 4 < 1 * 1 / (2 : ℝ) ^ 2) := by
  refine ⟨by norm_num, by norm_num, by norm_num⟩

/-- N2 — bord de fusion minimum/maximum (A = 49, B = 192, C = 192, m = 6) : x = 7/16 est
    critique dégénéré (g'(7/16) = 0), et la borne supérieure stricte AC/B² < 49/192 échoue. -/
theorem ctl_merger_edge :
    (6 : ℝ) * 49 - 7 * 192 * (7 / 16) + 8 * 192 * (7 / 16 : ℝ) ^ 2 = 0 ∧
    16 * (192 : ℝ) * (7 / 16) - 7 * 192 = 0 ∧
    ¬ ((49 : ℝ) * 192 / (192 : ℝ) ^ 2 < upperEdge 6) := by
  rw [upperEdge_six]
  refine ⟨by norm_num, by norm_num, by norm_num⟩

/-- N3 — régime AdS (A = 6/25, B = 1, C = 1, m = 6) : aucun minimum local positif sur x > 0. -/
theorem ctl_ads :
    ¬ ∃ x : ℝ, 0 < x ∧ IsLocalMin (V3 6 (6 / 25) 1 1) x ∧ 0 < V3 6 (6 / 25) 1 1 x := by
  rw [dS_window_isLocalMin 6 (by norm_num) (by norm_num) (by norm_num) (by norm_num)]
  intro ⟨hlo, _⟩
  norm_num at hlo

/-- N4 — témoin de non-vacuité (A = 2511/10000, B = 1, C = 1, m = 6) : il existe x > 0
    satisfaisant simultanément les trois conditions de T1. -/
theorem ctl_nonvacuous :
    ∃ x : ℝ, 0 < x ∧
      (6 : ℝ) * (2511 / 10000) - 7 * 1 * x + 8 * 1 * x ^ 2 = 0 ∧
      0 < (2511 : ℝ) / 10000 - 1 * x + 1 * x ^ 2 ∧
      0 < 16 * (1 : ℝ) * x - 7 * 1 := by
  have h := (dS_window_tier2 (A := (2511 : ℝ) / 10000) (B := 1) (C := 1)
    (by norm_num) (by norm_num) (by norm_num)).mpr ⟨by norm_num, by norm_num⟩
  exact h

end SocrateAI.FrontierDS
