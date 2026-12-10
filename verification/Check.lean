import PaperComparator.Solution
import SymplecticOrthogonal.Applications
import SymplecticOrthogonal.Proposition2_1
import SymplecticOrthogonal.Proposition2_5
import SymplecticOrthogonal.HaarGroupTheorems
import SymplecticOrthogonal.BesselOrderedLaw
import SymplecticOrthogonal.BesselTodaPortfolio
import SymplecticOrthogonal.JacobiPainlevePortfolio
import SymplecticOrthogonal.LaguerreMomentPortfolio
import SymplecticOrthogonal.JacobiHankelPaperProof
import SymplecticOrthogonal.PolynomialDerivativeLaplaceEndpoint
import SymplecticOrthogonal.JacobiElementaryCoupling
import SymplecticOrthogonal.JacobiLowOrderLaplaceRecurrences
import SymplecticOrthogonal.LaplaceSigmaReconstruction

 

open Filter MeasureTheory Set SymplecticOrthogonal
open scoped BigOperators Topology ENNReal

namespace SymplecticOrthogonal.ReleaseChecks

example :
  ∀ a : ℝ, -1 < a → ∃ ν : ProbabilityMeasure InverseWishart.Omega, IsBesselLaw a ν :=
  SymplecticOrthogonal.bessel_lawExists

example :
  ∀ (a : ℝ) (ν : ProbabilityMeasure InverseWishart.Omega), -1 < a → IsBesselLaw a ν →
    (∀ᵐ ω ∂ν.toMeasure, StrictMono (besselPoint ω) ∧
      (∀ j, 0 < besselPoint ω j) ∧ infinitePowerSumENNReal 1 (besselPoint ω) < ∞) ∧
    ∀ ν' : ProbabilityMeasure InverseWishart.Omega, IsBesselLaw a ν' →
      ν.map besselPoint = ν'.map besselPoint :=
  SymplecticOrthogonal.bessel_orderedLaw

example :
  ∀ (N : ℕ) (a b : ℝ), -1 < a → -1 < b → IsProbabilityMeasure (jacobiLaw N a b) :=
  SymplecticOrthogonal.jacobi_isProbability

example :
  ∀ (μ : (N : ℕ) → ProbabilityMeasure (Fin N → ℝ)) (ν : ProbabilityMeasure (ℕ → ℝ)),
    PowerSumHypotheses μ ν →
    (∀ k : ℕ, ∀ᵐ x ∂ν.toMeasure, infinitePowerSumENNReal (k + 1) x < ∞) ∧
    (∀ m : ℕ, Tendsto (fun N => (μ N).map (finitePowerVector m)) atTop
      (𝓝 (ν.map (infinitePowerVector m)))) ∧
    ∀ (r : ℝ), 1 ≤ r → HasUniformFirstPowerMoment μ r →
      ∀ (m : ℕ) (h : Fin m → ℝ), (∀ k, 0 ≤ h k) → momentWeight h < r →
        (∀ N, Integrable (fun x => powerMoment h (finitePowerVector m x)) (μ N).toMeasure) ∧
        Integrable (fun x => powerMoment h (infinitePowerVector m x)) ν.toMeasure ∧
        Tendsto (fun N => ∫ x, powerMoment h (finitePowerVector m x) ∂(μ N).toMeasure)
          atTop (𝓝 (∫ x, powerMoment h (infinitePowerVector m x) ∂ν.toMeasure)) :=
  SymplecticOrthogonal.proposition2_1

example :
  ∀ (a b : ℝ) (ν : ProbabilityMeasure InverseWishart.Omega),
    0 < a → -1 < b → IsBesselLaw a ν →
    ∀ (m : ℕ),
      (∀ f : BoundedContinuousFunction (Fin m → ℝ) ℝ,
        Tendsto (fun N : ℕ => ∫ x, f (fun k => scaledJacobiPowerSum (k.val + 1) x)
          ∂jacobiLaw N a b) atTop (𝓝 (∫ ω, f (fun k => besselPowerSum (k.val + 1) ω)
          ∂ν.toMeasure))) ∧
      ∀ h : Fin m → ℝ, (∀ k, 0 ≤ h k) →
        (∃ r : ℕ, momentWeight h < (r : ℝ) ∧ (r : ℝ) < a + 1) →
        (∀ N : ℕ, Integrable (fun x => powerMoment h (fun k =>
          scaledJacobiPowerSum (k.val + 1) x)) (jacobiLaw N a b)) ∧
        Integrable (fun ω => powerMoment h (fun k => besselPowerSum (k.val + 1) ω))
          ν.toMeasure ∧
        Tendsto (fun N : ℕ => ∫ x, powerMoment h (fun k =>
          scaledJacobiPowerSum (k.val + 1) x) ∂jacobiLaw N a b) atTop
          (𝓝 (∫ ω, powerMoment h (fun k => besselPowerSum (k.val + 1) ω) ∂ν.toMeasure)) :=
  SymplecticOrthogonal.proposition2_5

example (a b : ℝ) (ha : 0 < a) (hb : -1 < b)
    {ν : ProbabilityMeasure InverseWishart.Omega} (hν : IsBesselLaw a ν) (m : ℕ) :
    ∃ c : ProbabilityMeasure ((ℕ → (Fin m → ℝ)) × (Fin m → ℝ)),
      ∃ J : ℕ → ((ℕ → (Fin m → ℝ)) × (Fin m → ℝ)) → Fin m → ℝ,
        (∀ n, Measurable (J n)) ∧
        (∀ n, c.toMeasure.map (J n) = (jacobiLaw (n + 1) a b).map
          (fun x k => finiteElementary (k.val + 1) (fun j => (x j)⁻¹))) ∧
        c.toMeasure.map Prod.snd =
          ν.toMeasure.map (fun ω k => besselElementary (k.val + 1) ω) ∧
        ∀ᵐ p ∂c.toMeasure, Tendsto
          (fun n k => J n p k / ((n + 1 : ℕ) : ℝ) ^ (2 * (k.val + 1)))
          atTop (𝓝 p.2) :=
  SymplecticOrthogonal.exists_jacobiElementary_coupling a b ha hb hν m

example :
  ∀ (m : ℕ) (h₀ : ℝ) (h : Fin m → ℝ) (ν : ProbabilityMeasure InverseWishart.Omega),
    0 ≤ h₀ → (∀ k, 0 ≤ h k) → IsBesselLaw (h₀ + (∑ k, h k) + 1 / 2) ν →
    let s := h₀ + ∑ k, h k
    Integrable (derivativeLimitMoment h) ν.toMeasure ∧
    Tendsto (fun N : ℕ => uspJointMoment N h₀ h /
      Real.rpow (N : ℝ) (s * (s + 1) / 2 + momentWeight h)) atTop
      (𝓝 (uspBarnesConstant s * ∫ ω, derivativeLimitMoment h ω ∂ν.toMeasure)) :=
  SymplecticOrthogonal.theorem1_3_USp

example :
  ∀ (m : ℕ) (h₀ : ℝ) (h : Fin m → ℝ) (ν : ProbabilityMeasure InverseWishart.Omega),
    1 / 2 < h₀ → (∀ k, 0 ≤ h k) → IsBesselLaw (h₀ + (∑ k, h k) - 1 / 2) ν →
    let s := h₀ + ∑ k, h k
    Integrable (derivativeLimitMoment h) ν.toMeasure ∧
    Tendsto (fun N : ℕ => soJointMoment N h₀ h /
      Real.rpow (N : ℝ) (s * (s - 1) / 2 + momentWeight h)) atTop
      (𝓝 (soBarnesConstant s * ∫ ω, derivativeLimitMoment h ω ∂ν.toMeasure)) :=
  SymplecticOrthogonal.theorem1_3_SO

example :
  ∀ (m : ℕ) (a : ℝ) (h : Fin (m + 1) → ℕ) (ν : ProbabilityMeasure InverseWishart.Omega),
    0 < a → IsBesselLaw a ν → h (Fin.last m) ≠ 0 →
    (∑ k, (h k : ℝ)) < a + 1 →
    let Q := elementaryWeight h
    Integrable (besselElementaryMoment h) ν.toMeasure ∧
    (∀ j ∈ Finset.Icc (m + 1) Q, Integrable (elementaryMoment h)
      (InverseWishart.laguerreEigenvalueLaw a j)) ∧
    (∫ ω, besselElementaryMoment h ω ∂ν.toMeasure) =
      (1 / (Nat.factorial Q : ℝ)) *
        ∑ j ∈ Finset.Icc (m + 1) Q, (-1 : ℝ) ^ (Q + j) * (Nat.choose Q j : ℝ) *
          (∫ x, elementaryMoment h x ∂InverseWishart.laguerreEigenvalueLaw a j) :=
  SymplecticOrthogonal.proposition1_4

example :
  (∀ s : ℝ, 1 / 2 < s →
    Tendsto (fun N : ℕ => uspRatio N 2 s) atTop
      (𝓝 (4 * (2 * s ^ 3 + 5 * s ^ 2 + 2 * s - 2) /
        ((2 * s + 1) * (2 * s - 1) * (2 * s + 3)))) ∧
    Tendsto (fun N : ℕ => uspRatio N 4 s) atTop
      (𝓝 (16 * (4 * s ^ 6 + 56 * s ^ 5 + 307 * s ^ 4 + 806 * s ^ 3 +
        967 * s ^ 2 + 380 * s + 36) /
        ((2 * s + 1) ^ 2 * (2 * s + 7) * (2 * s + 5) * (2 * s + 3) * (2 * s - 1))))) ∧
  ∀ s : ℝ, 3 / 2 < s →
    Tendsto (fun N : ℕ => soRatio N 2 s) atTop
      (𝓝 (4 * (2 * s ^ 3 - s ^ 2 - 2 * s - 1) /
        ((2 * s - 1) * (2 * s - 3) * (2 * s + 1)))) ∧
    Tendsto (fun N : ℕ => soRatio N 4 s) atTop
      (𝓝 (16 * (4 * s ^ 6 + 32 * s ^ 5 + 87 * s ^ 4 + 58 * s ^ 3 -
        109 * s ^ 2 - 108 * s + 72) /
        ((2 * s - 1) ^ 2 * (2 * s + 5) * (2 * s + 3) * (2 * s + 1) * (2 * s - 3)))) :=
  SymplecticOrthogonal.corollary1_8

example :
  ∀ (m : ℕ) (h₀ : ℝ) (h : Fin m → ℕ) (ν : ProbabilityMeasure InverseWishart.Omega),
    0 ≤ h₀ → IsBesselLaw (h₀ + (∑ k, (h k : ℝ)) - 1 / 2) ν →
    let hReal : Fin m → ℝ := fun k => h k
    let s := h₀ + ∑ k, hReal k
    Integrable (derivativeLimitMoment hReal) ν.toMeasure ∧
    Tendsto (fun N : ℕ => soJointMoment N h₀ hReal /
      Real.rpow (N : ℝ) (s * (s - 1) / 2 + momentWeight hReal)) atTop
      (𝓝 (soBarnesConstant s * ∫ ω, derivativeLimitMoment hReal ω ∂ν.toMeasure)) :=
  SymplecticOrthogonal.corollary1_10

example :
  ∀ (s k : ℕ), 0 < s → 0 < k →
    (∀ ν : ProbabilityMeasure InverseWishart.Omega, IsBesselLaw ((s : ℝ) + 1 / 2) ν →
      PolynomialDerivativeConstantIntegrable s k ν ∧
      Tendsto (fun N : ℕ => uspPolynomialMoment N s k /
        Real.rpow (N : ℝ) ((s : ℝ) * (s + 1) / 2 + (k : ℝ) * s)) atTop
        (𝓝 (uspBarnesConstant s * polynomialDerivativeConstant s k ν))) ∧
    ∀ ν : ProbabilityMeasure InverseWishart.Omega, IsBesselLaw ((s : ℝ) - 1 / 2) ν →
      PolynomialDerivativeConstantIntegrable s k ν ∧
      Tendsto (fun N : ℕ => soPolynomialMoment N s k /
        Real.rpow (N : ℝ) ((s : ℝ) * (s - 1) / 2 + (k : ℝ) * s)) atTop
        (𝓝 (soBarnesConstant s * polynomialDerivativeConstant s k ν)) :=
  SymplecticOrthogonal.corollary1_12

example :
  ∀ (N k : ℕ) (a b : ℝ) (n : Fin k → ℕ),
    0 < N → -1 < b → (insertionWeight n : ℝ) - 1 < a →
    0 < jacobiShiftedHankel N a b 0 (fun _ => 0) ∧
    ∀ t : ℝ, 0 ≤ t →
      let f := fun x : Fin N → ℝ =>
        Real.exp (-t * finitePowerSum 1 x) * ∏ i, finitePowerSum (i.val + 2) x ^ n i
      Integrable f (jacobiLaw N a b) ∧
      (∫ x, f x ∂jacobiLaw N a b) =
        jacobiMixedHankel N a b t n / jacobiShiftedHankel N a b 0 (fun _ => 0) :=
  SymplecticOrthogonal.proposition4_1

example :
  ∀ (a : ℝ) (νMinus ν νPlus : ProbabilityMeasure InverseWishart.Omega),
    1 < a → IsBesselLaw (a - 2) νMinus → IsBesselLaw a ν → IsBesselLaw (a + 2) νPlus →
    ∀ t : ℝ, 0 ≤ t →
      let F := besselLaplace ν
      besselLaplace νMinus t * besselLaplace νPlus t =
        a ^ 2 * (a ^ 2 - 1) * (iteratedDerivWithin 2 F (Ici 0) t * F t -
          (derivWithin F (Ici 0) t) ^ 2) :=
  SymplecticOrthogonal.proposition4_2

example :
  ∀ (N : ℕ) (a b t : ℝ), 0 < N → 0 < a → -1 < b → 0 < t →
    let σ := jacobiSigma N a b
    let p := deriv σ t
    let q := iteratedDeriv 2 σ t
    (t * q) ^ 2 = jacobiSigmaRhs (N : ℝ) a b t (σ t) p :=
  SymplecticOrthogonal.jacobi_painleveV

example (N : ℕ) (a b t : ℝ) :
    0 < N → -1 < a → -1 < b → 0 < t →
    let σ := jacobiSigma N a b
    let p := deriv σ t
    let q := iteratedDeriv 2 σ t
    (t * q) ^ 2 = jacobiSigmaRhs (N : ℝ) a b t (σ t) p :=
  SymplecticOrthogonal.jacobi_painleveV_of_admissible_shapes N a b t

example :
  ∀ (a : ℝ) (ν : ProbabilityMeasure InverseWishart.Omega), -1 < a → IsBesselLaw a ν →
    let τ := besselSigma ν
    (∀ t : ℝ, 0 < t →
      (t * iteratedDeriv 2 τ t) ^ 2 + 4 * deriv τ t ^ 2 * (t * deriv τ t - τ t) -
        (a * deriv τ t + 1) ^ 2 = 0) ∧
    (0 < a → ContinuousWithinAt τ (Ici 0) 0 ∧ τ 0 = 0) ∧
    (1 < a → HasDerivWithinAt τ (-1 / a) (Ici 0) 0) :=
  SymplecticOrthogonal.bessel_painleveIII

example :
  ∀ (k : ℕ) (n : Fin k → ℕ), 0 < ∑ i, n i →
    let W := insertionWeight n
    let D := derivativeBound n
    ∃ A : Fin (D + 1) → JacobiCoefficient,
      (∀ m, (A m).natDegree ≤ W - 1 ∧
        (∀ j, ((A m).coeff j).natDegree ≤ 2 * D) ∧
        (∀ j l, (((A m).coeff j).coeff l).totalDegree ≤ D) ∧
        (1 ≤ m.val → Polynomial.X ^ (m.val - 1) ∣ A m)) ∧
      ∀ (N : ℕ) (a b : ℝ), 0 < N → -1 < b → (W : ℝ) - 1 < a →
        (∀ t : ℝ, 0 ≤ t → Integrable (jacobiMixedIntegrand n t) (jacobiLaw N a b)) ∧
        ExtendsFromPositive
          (laplaceRepresentation W D (fun m => evalJacobiCoefficient N a b (A m))
            (jacobiLaplace N a b))
          (jacobiMixed N a b n) :=
  SymplecticOrthogonal.theorem1_9_via_shiftedHankel

example :
  ∀ (k : ℕ) (n : Fin k → ℕ), 0 < ∑ i, n i →
    let W := insertionWeight n
    let D := derivativeBound n
    ∃ A : Fin (D + 1) → Polynomial (Polynomial ℝ),
      (∀ m, (A m).natDegree ≤ D - 1 ∧ (∀ j, ((A m).coeff j).natDegree ≤ D) ∧
        (1 ≤ m.val → Polynomial.X ^ (m.val - 1) ∣ A m)) ∧
      ∀ (a : ℝ) (ν : ProbabilityMeasure InverseWishart.Omega),
        (W : ℝ) - 1 < a → IsBesselLaw a ν →
        (∀ t : ℝ, 0 ≤ t → Integrable (besselMixedIntegrand n t) ν.toMeasure) ∧
        ExtendsFromPositive
          (laplaceRepresentation W D (fun m => (A m).map (Polynomial.evalRingHom a))
            (besselLaplace ν))
          (besselMixed ν n) :=
  SymplecticOrthogonal.theorem1_6_via_shiftedHankel

example :
  ∀ (a : ℝ) (ν : ProbabilityMeasure InverseWishart.Omega), IsBesselLaw a ν →
    let F := besselLaplace ν
    (1 < a → ExtendsFromPositive (fun t => (a * deriv F t + F t) / t)
      (besselMixed ν (fun _ : Fin 1 => 1))) ∧
    (3 < a → ExtendsFromPositive (fun t =>
      ((a ^ 2 + 2) * t * iteratedDeriv 2 F t + (-3 * a ^ 2 + 2 * a * t) * deriv F t +
        (t - 3 * a) * F t) / t ^ 3)
      (besselMixed ν (fun _ : Fin 1 => 2))) :=
  SymplecticOrthogonal.corollary1_7

example :
  ∀ (m : ℕ) (h : Fin m → ℕ),
    let W := elementaryWeight h
    ∃ A : Fin (W + 1) → Polynomial (Polynomial ℝ),
      ∀ (a : ℝ) (ν : ProbabilityMeasure InverseWishart.Omega),
        0 < a → (∑ j, (h j : ℝ)) < a + 1 → IsBesselLaw a ν →
        (∀ t : ℝ, 0 ≤ t → Integrable (besselElementaryLaplaceIntegrand h t) ν.toMeasure) ∧
        ExtendsFromPositive
          (laplaceRepresentation W W (fun j => (A j).map (Polynomial.evalRingHom a))
            (besselLaplace ν))
          (fun t => ∫ ω, besselElementaryLaplaceIntegrand h t ω ∂ν.toMeasure) :=
  SymplecticOrthogonal.elementaryLaplaceRepresentation_via_shiftedHankel

example (s k : ℕ) :
    let W := s*(k/2)
    ∃ A : Fin (W+1) → Polynomial (Polynomial ℝ),
      ∀ (a : ℝ) (ν : ProbabilityMeasure InverseWishart.Omega),
        0 < a → (s:ℝ) < a+1 → IsBesselLaw a ν →
        let R := laplaceRepresentation W W (fun j => (A j).map (Polynomial.evalRingHom a))
          (besselLaplace ν)
        (∀ t : ℝ, 0 < t → R t =
          ∫ ω, Real.exp (-t * besselPowerSum 1 ω) * derivativeLimit k ω ^ s ∂ν.toMeasure) ∧
        Tendsto R (𝓝[>] 0) (𝓝 (polynomialDerivativeConstant s k ν)) :=
  SymplecticOrthogonal.polynomialDerivativeConstant_laplaceRepresentation s k

example {a : ℝ} (ha : 0 < a)
    {ν : ProbabilityMeasure InverseWishart.Omega} (hν : IsBesselLaw a ν)
    {t : ℝ} (ht : 0 ≤ t) :
    besselLaplace ν t = Real.exp (∫ u in 0..t, besselSigma ν u / u) :=
  SymplecticOrthogonal.besselLaplace_eq_exp_integral_sigma ha hν ht

end SymplecticOrthogonal.ReleaseChecks

#print axioms PaperComparator.bessel_lawExists
#print axioms PaperComparator.bessel_orderedLaw
#print axioms PaperComparator.jacobi_isProbability
#print axioms PaperComparator.proposition2_1
#print axioms PaperComparator.proposition2_5
#print axioms PaperComparator.exists_jacobiElementary_coupling
#print axioms PaperComparator.theorem1_3_USp
#print axioms PaperComparator.theorem1_3_SO
#print axioms PaperComparator.proposition1_4
#print axioms PaperComparator.corollary1_8
#print axioms PaperComparator.corollary1_10
#print axioms PaperComparator.corollary1_12
#print axioms PaperComparator.proposition4_1
#print axioms PaperComparator.proposition4_2
#print axioms PaperComparator.jacobi_painleveV
#print axioms PaperComparator.jacobi_painleveV_of_admissible_shapes
#print axioms PaperComparator.bessel_painleveIII
#print axioms PaperComparator.theorem1_9_via_shiftedHankel
#print axioms PaperComparator.theorem1_6_via_shiftedHankel
#print axioms PaperComparator.corollary1_7
#print axioms PaperComparator.elementaryLaplaceRepresentation_via_shiftedHankel
#print axioms PaperComparator.polynomialDerivativeConstant_laplaceRepresentation
#print axioms PaperComparator.besselLaplace_eq_exp_integral_sigma
