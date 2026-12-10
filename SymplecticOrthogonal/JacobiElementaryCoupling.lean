import SymplecticOrthogonal.JacobiElementaryLimit
import ISDE.Probability.SkorokhodCoupling

/-! A common probability space for the elementary statistics in Lemma 3.3. -/

open Filter MeasureTheory
open scoped Topology

namespace SymplecticOrthogonal

/-- The unscaled finite vectors have the Jacobi laws at ranks (n+1).
After the coordinatewise hard-edge normalization they converge almost surely
to the elementary statistics of the limiting point process. -/
theorem exists_jacobiElementary_coupling (a b : ℝ) (ha : 0 < a) (hb : -1 < b)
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
          atTop (𝓝 p.2) := by
  let S (N : ℕ) (x : Fin N → ℝ) := fun k : Fin m => scaledJacobiElementary (k.val + 1) x
  let B (ω : InverseWishart.Omega) := fun k : Fin m => besselElementary (k.val + 1) ω
  have hS (N : ℕ) : Measurable (S N) :=
    measurable_pi_iff.mpr fun k => measurable_scaledJacobiElementary N (k.val + 1)
  have hB : Measurable B := measurable_pi_iff.mpr fun k => measurable_besselElementary (k.val + 1)
  let P (N : ℕ) : ProbabilityMeasure (Fin N → ℝ) :=
    ⟨jacobiLaw N a b, jacobi_isProbability N a b (by linarith) hb⟩
  let law (N : ℕ) := (P N).map (S N)
  let limit := ν.map B
  have hWeak : Tendsto law atTop (𝓝 limit) := by
    apply ProbabilityMeasure.tendsto_iff_forall_integral_tendsto.mpr
    intro f
    change Tendsto (fun N => ∫ x, f x ∂(law N).toMeasure) atTop
      (𝓝 (∫ x, f x ∂limit.toMeasure))
    simp only [law, limit, ProbabilityMeasure.toMeasure_map]
    simp_rw [integral_map (hS _).aemeasurable f.continuous.measurable.aestronglyMeasurable,
      integral_map hB.aemeasurable f.continuous.measurable.aestronglyMeasurable]
    exact tendsto_jacobi_elementaryVector a b ha hb hν m f
  obtain ⟨c, hc, hlim, hAE⟩ := ISDE.Skorokhod.exists_coupling_of_weak_tendsto
    (fun n => law (n + 1)) limit (hWeak.comp (tendsto_add_atTop_nat 1))
  let U (n : ℕ) (y : Fin m → ℝ) := fun k => y k * ((n + 1 : ℕ) : ℝ) ^ (2 * (k.val + 1))
  have hU (n : ℕ) : Measurable (U n) :=
    measurable_pi_iff.mpr fun k => (measurable_pi_apply k).mul_const _
  have heval (n : ℕ) : Measurable (fun p : (ℕ → (Fin m → ℝ)) × (Fin m → ℝ) => p.1 n) :=
    (measurable_pi_apply n).comp measurable_fst
  let J (n : ℕ) (p : (ℕ → (Fin m → ℝ)) × (Fin m → ℝ)) := U n (p.1 n)
  have hN (n : ℕ) (k : Fin m) : ((n + 1 : ℕ) : ℝ) ^ (2 * (k.val + 1)) ≠ 0 := by positivity
  refine ⟨c, J, fun n => (hU n).comp (heval n), ?_, ?_, ?_⟩
  · intro n
    change c.toMeasure.map (U n ∘ fun p => p.1 n) = _
    rw [← Measure.map_map (hU n) (heval n)]
    have hn := congrArg ProbabilityMeasure.toMeasure (hc n)
    simp only [ProbabilityMeasure.toMeasure_map] at hn
    rw [hn]
    change ((P (n + 1)).toMeasure.map (S (n + 1))).map (U n) = _
    rw [Measure.map_map (hU n) (hS (n + 1))]
    congr 1
    funext x k
    simpa only [Function.comp_apply, U, S, scaledJacobiElementary_eq] using
      div_mul_cancel₀ (finiteElementary (k.val + 1) (fun j : Fin (n + 1) => (x j)⁻¹))
        (hN n k)
  · simpa only [ProbabilityMeasure.toMeasure_map, limit] using
      congrArg ProbabilityMeasure.toMeasure hlim
  · filter_upwards [hAE] with p hp
    convert hp using 1
    funext n k
    exact mul_div_cancel_right₀ _ (hN n k)

end SymplecticOrthogonal
