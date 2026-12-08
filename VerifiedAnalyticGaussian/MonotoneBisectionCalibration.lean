import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp

namespace VerifiedAnalyticGaussian.MonotoneBisectionCalibration

/-- Analytic Gaussian upper threshold `u₊(ε, v) = v / 2 - ε / v`
for the calibration parameter `v = Δ / σ > 0`. -/
noncomputable def u_plus (ε v : ℝ) : ℝ := v / 2 - ε / v

/-- Halving preserves a strict inequality of real calibration parameters. -/
lemma half_lt_of_lt {v1 v2 : ℝ} (hv12 : v1 < v2) : v1 / 2 < v2 / 2 := by
  linarith

/-- For `ε > 0` and `0 < v1 < v2`, the term `ε / v` is strictly decreasing in `v`. -/
lemma div_eps_anti {ε v1 v2 : ℝ} (hε : 0 < ε) (hv1 : 0 < v1) (hv12 : v1 < v2) :
    ε / v2 < ε / v1 :=
  div_lt_div_of_pos_left hε hv1 hv12

/-- Balle & Wang: the analytic upper threshold is strictly increasing in
`v = Δ / σ > 0` for every `ε > 0`, including `ε > 1`. -/
theorem analytic_upper_threshold_strictly_increases_with_v_for_all_pos_eps
    (ε v1 v2 : ℝ) (hε : 0 < ε) (hv1 : 0 < v1) (hv12 : v1 < v2) :
    u_plus ε v1 < u_plus ε v2 := by
  unfold u_plus
  have hvhalf : v1 / 2 < v2 / 2 := half_lt_of_lt hv12
  have hinv : ε / v2 < ε / v1 := div_eps_anti hε hv1 hv12
  linarith

end VerifiedAnalyticGaussian.MonotoneBisectionCalibration
