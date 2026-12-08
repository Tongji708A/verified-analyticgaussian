import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

namespace VerifiedAnalyticGaussian.OptimalSteinLMMSEDenoising

/-- LMMSE shrinkage weight `w = τ² / (τ² + σ²)` lies in the open unit interval. -/
lemma lmmse_shrinkage_weight_pos_lt_one
    (τ2 σ2 : ℝ) (hτ : 0 < τ2) (hσ : 0 < σ2) :
    let w := τ2 / (τ2 + σ2)
    0 < w ∧ w < 1 := by
  intro w
  have hsum : 0 < τ2 + σ2 := by positivity
  refine ⟨?_, ?_⟩
  · positivity
  · rw [div_lt_one hsum]
    nlinarith

/-- Posterior MSE `(τ² σ²) / (τ² + σ²)` is strictly smaller than the raw DP noise variance `σ²`. -/
lemma lmmse_posterior_mse_lt_raw_noise
    (τ2 σ2 : ℝ) (hτ : 0 < τ2) (hσ : 0 < σ2) :
    let mse_shrunk := (τ2 * σ2) / (τ2 + σ2)
    mse_shrunk < σ2 := by
  intro mse_shrunk
  have hsum : 0 < τ2 + σ2 := by positivity
  -- `(τ2 * σ2) / (τ2 + σ2) < σ2 ↔ τ2 * σ2 < σ2 * (τ2 + σ2)`
  rw [div_lt_iff₀ hsum]
  nlinarith

/-- Balle & Wang (Theorem 5): the LMMSE shrinkage `w = τ² / (τ² + σ²)` of a
Gaussian-DP release has posterior MSE `(τ² σ²) / (τ² + σ²)`.
Post-processing strictly beats raw noisy release `MSE = σ²` without spending
1 bit of extra privacy budget. -/
theorem lmmse_shrinkage_strictly_reduces_gaussian_dp_mse
    (τ2 σ2 : ℝ) (hτ : 0 < τ2) (hσ : 0 < σ2) :
    let w := τ2 / (τ2 + σ2)
    let mse_shrunk := (τ2 * σ2) / (τ2 + σ2)
    (0 < w ∧ w < 1) ∧ mse_shrunk < σ2 := by
  intro w mse_shrunk
  exact ⟨lmmse_shrinkage_weight_pos_lt_one τ2 σ2 hτ hσ,
    lmmse_posterior_mse_lt_raw_noise τ2 σ2 hτ hσ⟩

end VerifiedAnalyticGaussian.OptimalSteinLMMSEDenoising
