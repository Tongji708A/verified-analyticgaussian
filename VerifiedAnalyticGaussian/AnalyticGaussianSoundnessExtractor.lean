import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace VerifiedAnalyticGaussian.AnalyticGaussianSoundnessExtractor

/-- ICML 2018 counterexample: for every `c > 0` and every finite analytic
`(0, δ)` noise scale `σ_analytic > 0`, the privacy budget
`ε := c / (2 * σ_analytic) > 0` makes the classical formula return
`c / ε = 2 * σ_analytic`, which is strictly larger than `σ_analytic`.
Sending `ε → 0^+` only makes `c / ε` larger, while `σ_analytic` stays finite. -/
theorem classical_one_over_eps_exceeds_any_finite_analytic_sigma_for_small_eps
    (c σ_analytic : ℝ) (hc : 0 < c) (hσ : 0 < σ_analytic) :
    let ε := c / (2 * σ_analytic)
    0 < ε ∧ c / ε = 2 * σ_analytic ∧ σ_analytic < c / ε := by
  intro ε
  have hden : 0 < 2 * σ_analytic := mul_pos two_pos hσ
  have hε : 0 < ε := div_pos hc hden
  have h_eq : c / ε = 2 * σ_analytic := by
    dsimp [ε]
    field_simp
  refine ⟨hε, h_eq, ?_⟩
  rw [h_eq]
  linarith [hσ]

/-- Choosing `ε = c / (1000 * σ_analytic)` makes the classical formula prescribe
`1000 * σ_analytic` (`1000×` the analytic noise scale). -/
theorem classical_c_over_eps_wastes_thousandfold_noise_scale
    (c σ_analytic : ℝ) (hc : 0 < c) (hσ : 0 < σ_analytic) :
    c / (c / (1000 * σ_analytic)) = 1000 * σ_analytic := by
  have hc0 : c ≠ 0 := ne_of_gt hc
  have hσ0 : σ_analytic ≠ 0 := ne_of_gt hσ
  have hscale : c * (1000 * σ_analytic) = 1000 * c * σ_analytic := by ring
  calc
    c / (c / (1000 * σ_analytic))
        = (c * (1000 * σ_analytic)) / c := by field_simp
      _ = (1000 * c * σ_analytic) / c := by rw [hscale]
      _ = 1000 * σ_analytic := by field_simp [hc0, hσ0]

/-- The same choice wastes `1_000_000×` variance, since
`(1000 * σ_analytic) ^ 2 / σ_analytic ^ 2 = 1000000`. -/
lemma thousandfold_noise_scale_is_millionfold_variance
    (σ_analytic : ℝ) (hσ : 0 < σ_analytic) :
    (1000 * σ_analytic) ^ 2 / σ_analytic ^ 2 = (1000000 : ℝ) := by
  have hσ0 : σ_analytic ≠ 0 := ne_of_gt hσ
  have hsq : (1000 * σ_analytic) ^ 2 = (1000000 : ℝ) * σ_analytic ^ 2 := by ring
  rw [hsq]
  field_simp [hσ0]

end VerifiedAnalyticGaussian.AnalyticGaussianSoundnessExtractor
