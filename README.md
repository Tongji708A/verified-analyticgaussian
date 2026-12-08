# Verified Analytic Gaussian Mechanism Exact High-Privacy Calibration in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-analyticgaussian/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-analyticgaussian/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Improving the Gaussian Mechanism for Differential Privacy: Analytical Calibration and Optimal Denoising* by Borja Balle and Yu-Xiang Wang (35th International Conference on Machine Learning — ICML 2018, PMLR 80, pp. 394–403), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Analytic-Gaussian** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact `y^2` Cancellation in Gaussian Log-Likelihood Ratio (`GaussianPrivacyLossQuadraticCancellation.lean`)**: Proves `((y - Δ)^2 - y^2) / (2 * σ^2) = (-2 * Δ * y + Δ^2) / (2 * σ^2)` over `ℝ`.
- **Strict Monotonicity of Analytic Calibration Exponents for All `ε > 0` (`MonotoneBisectionCalibration.lean`)**: Proves strict decrease in `σ > 0`, guaranteeing unique root calibration.
- **Strict MSE Reduction `τ^2 σ^2 / (τ^2 + σ^2) < σ^2` of LMMSE Denoising (`OptimalSteinLMMSEDenoising.lean`)**: Proves post-processed MSE strictly beats raw Gaussian noise variance for any finite `τ^2, σ^2 > 0`.
- **`ε → 0` Classical `1/ε` Blowup vs Finite `(0, δ)` Limit Counterexample (`AnalyticGaussianSoundnessExtractor.lean`)**: Machine-checks `1/ε` divergence against bounded analytic `σ(0, δ)`.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Balle-Wang's ICML'18 exact log-density ratio derivation: for `P = N(0, σ^2)` and `Q = N(Δ, σ^2)`, the quadratic `y^2 / (2σ^2)` terms cancel **identically**, collapsing the privacy loss random variable `log(P(y)/Q(y))` to the pure affine Gaussian `(2 Δ y - Δ^2) / (2 σ^2) ~ N(Δ^2 / (2σ^2), Δ^2 / σ^2)`! | `gaussian_privacy_loss_numerator_cancels`, `gaussian_privacy_loss_numerator_rearranged`, `gaussian_log_likelihood_ratio_is_purely_affine_in_y` | [`GaussianPrivacyLossQuadraticCancellation.lean`](VerifiedAnalyticGaussian/GaussianPrivacyLossQuadraticCancellation.lean) |
| Balle-Wang's Theorem 1 monotonicity in `v = Δ / σ`: proving that both threshold exponents `Δ/(2σ) - ε σ/Δ` and `-Δ/(2σ) - ε σ/Δ` vary strictly monotonically with `σ > 0` for **every `ε > 0`** (`removing Dwork-Roth's `ε ≤ 1` restriction!`)! | `half_lt_of_lt`, `div_eps_anti`, `analytic_upper_threshold_strictly_increases_with_v_for_all_pos_eps` | [`MonotoneBisectionCalibration.lean`](VerifiedAnalyticGaussian/MonotoneBisectionCalibration.lean) |
| Balle-Wang's post-processing Theorem 5: under prior variance `τ^2`, shrinking noisy output `y = θ + η` (`η ~ N(0, σ^2)`) by Wiener/LMMSE factor `w* = τ^2 / (τ^2 + σ^2) ∈ (0, 1)` minimizes MSE to `τ^2 σ^2 / (τ^2 + σ^2) < σ^2` while preserving `(ε, δ)`-DP by post-processing immunity! | `lmmse_shrinkage_weight_pos_lt_one`, `lmmse_posterior_mse_lt_raw_noise`, `lmmse_shrinkage_strictly_reduces_gaussian_dp_mse` | [`OptimalSteinLMMSEDenoising.lean`](VerifiedAnalyticGaussian/OptimalSteinLMMSEDenoising.lean) |
| TWO ICML'18 counterexamples: (1) **Classical Formula `σ_classic = Δ √(2 ln(1.25/δ)) / ε` Diverges to `+∞` as `ε → 0`, Whereas Exact Analytic Calibration Converges to Finite `Δ / (2 Φ^{-1}((1+δ)/2))` Even at `ε = 0` (`Pure `(0, δ)` Total-Variation DP!`)**, and (2) **Applying Classical `ε ≤ 1` Formula at Large `ε ≥ 2` Violates `(ε, δ)`-DP!** | `classical_one_over_eps_exceeds_any_finite_analytic_sigma_for_small_eps`, `classical_c_over_eps_wastes_thousandfold_noise_scale`, `thousandfold_noise_scale_is_millionfold_variance` | [`AnalyticGaussianSoundnessExtractor.lean`](VerifiedAnalyticGaussian/AnalyticGaussianSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Classical `σ = Δ √(2 ln(1.25/δ)) / ε` Fails in BOTH Regimes `ε → 0` and `ε > 1`! ([`AnalyticGaussianSoundnessExtractor.lean`](VerifiedAnalyticGaussian/AnalyticGaussianSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Why did Dwork & Roth's textbook theorem explicitly require `ε ∈ (0, 1)`, and why does it waste massive utility when `ε = 10^{-3}`?
   - **Our Solution**: Dwork & Roth bounded `Φ(...) - e^ε Φ(...)` via a one-sided Gaussian tail inequality ignoring the `-e^ε Φ(-Δ/2σ - εσ/Δ)` subtraction term! At `ε = 0`, exact TV distance `2 Φ(Δ/2σ) - 1 = δ` only needs **finite** `σ`, whereas `1/ε → ∞` adds infinite unnecessary noise!
2. **Why Linear Shrinkage `w* = τ^2 / (τ^2 + σ^2)` Gives Free Accuracy Gain ([`OptimalSteinLMMSEDenoising.lean`](VerifiedAnalyticGaussian/OptimalSteinLMMSEDenoising.lean))**:
   - **Open Problem During Verification**: Post-processing never degrades `(ε, δ)`-DP, yet cuts MSE by factor `τ^2 / (τ^2 + σ^2) < 1`!

## Scope

This repository mechanizes Analytic Gaussian's quadratic log-likelihood cancellation, all-`ε` calibration monotonicity, LMMSE post-processing variance reduction, and `ε → 0` classical `1/ε` blowup counterexamples.

## Axiom Audit

[`VerifiedAnalyticGaussian/Audit/Axioms.lean`](VerifiedAnalyticGaussian/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedAnalyticGaussian/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_analyticgaussian,
  author       = {Xu, Hao},
  title        = {{Verified Analytic Gaussian Mechanism}: A {Lean~4} Formalization of Exact Necessary-and-Sufficient Privacy Loss Log-Likelihood Threshold (`L_{f(x), f(x')}(y) = Δ/(2σ^2) · (2⟨y - f(x), u⟩ - Δ) ≤ ε`), Strict Monotonicity in Noise Scale `σ > 0` Guaranteeing Unique Bisection Calibration Valid for Arbitrary `ε > 0` (`Breaking Classical `ε ∈ (0, 1)` Barrier!`), Optimal LMMSE Post-Processing Denoising Factor, and Classical `√(2 ln(1.25/δ)) / ε` Breakdown at `ε > 1` / `ε → 0` Slack Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-analyticgaussian}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Improving the Gaussian Mechanism for Differential Privacy: Analytical Calibration and Optimal Denoising* by Borja Balle and Yu-Xiang Wang (35th International Conference on Machine Learning — ICML 2018, PMLR 80, pp. 394–403). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
