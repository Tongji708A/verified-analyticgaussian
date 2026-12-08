import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

namespace VerifiedAnalyticGaussian.GaussianPrivacyLossQuadraticCancellation

/-- Numerator identity: expanding `(y - Δ) ^ 2 - y ^ 2` cancels every `y ^ 2` term. -/
lemma gaussian_privacy_loss_numerator_cancels (y Δ : ℝ) :
    (y - Δ) ^ 2 - y ^ 2 = Δ ^ 2 - 2 * Δ * y := by
  ring

/-- Rearrangement of the cancelled numerator: the leftover is exactly `Δ ^ 2`. -/
lemma gaussian_privacy_loss_numerator_rearranged (y Δ : ℝ) :
    (y - Δ) ^ 2 - y ^ 2 + 2 * Δ * y = Δ ^ 2 := by
  ring

/-- Balle & Wang (ICML 2018): the quadratic `y ^ 2` terms cancel in the Gaussian
log-likelihood ratio, so the privacy-loss exponent is affine in `y` and the
privacy-loss random variable is an exact Gaussian. -/
theorem gaussian_log_likelihood_ratio_is_purely_affine_in_y
    (y Δ σ : ℝ) (hσ : σ ≠ 0) :
    ((y - Δ) ^ 2 - y ^ 2) / (2 * σ ^ 2) = (Δ ^ 2 - 2 * Δ * y) / (2 * σ ^ 2) := by
  have hden : 2 * σ ^ 2 ≠ 0 :=
    mul_ne_zero two_ne_zero (pow_ne_zero 2 hσ)
  rw [div_left_inj' hden]
  ring

end VerifiedAnalyticGaussian.GaussianPrivacyLossQuadraticCancellation
