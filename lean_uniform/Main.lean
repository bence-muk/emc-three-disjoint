/-
  Main.lean — the two theorems on uniform families once more, with every definition of this development written out.
  The statements below use only Mathlib.  `#print axioms` for all main results is at the end.
-/
import LargeR

open Finset

/-- **Theorem U1.**  Let `r ≥ 1` and `n ≥ 3r + 10√r`.  A family `F` of `r`-subsets of `[n]` without three pairwise disjoint members has at most
`C(n, r) - C(n-2, r)` members.  For `r ≥ 2` equality holds if and only if `F` consists of all `r`-sets that contain `u` or `v`, for two points
`u ≠ v`. -/
theorem UniformEMC.U1 (r n : ℕ) (hr : 1 ≤ r) (hn : (3 * r : ℝ) + 10 * Real.sqrt r ≤ n) (F : Finset (Finset (Fin n))) (hF : ∀ S ∈ F, S.card = r)
    (h : ¬ ∃ X ∈ F, ∃ Y ∈ F, ∃ Z ∈ F, X ≠ Y ∧ X ≠ Z ∧ Y ≠ Z ∧ Disjoint X Y ∧ Disjoint X Z ∧ Disjoint Y Z) :
    F.card ≤ n.choose r - (n - 2).choose r ∧
      (2 ≤ r → (F.card = n.choose r - (n - 2).choose r ↔ ∃ u v : Fin n, u ≠ v ∧ F = univ.filter fun S => S.card = r ∧ (u ∈ S ∨ v ∈ S))) :=
  ⟨UniformEMC.emc_uniform_10sqrt r n hr hn F hF h, fun hr2 => UniformEMC.emc_uniform_10sqrt_eq_iff r n hr2 hn F hF h⟩

/-- **Theorem U2.**  There is `r₀` such that for all `r ≥ r₀` and all `n ≥ 3r + 1` the same holds. -/
theorem UniformEMC.U2 : ∃ r₀ : ℕ, ∀ r ≥ r₀, ∀ n ≥ 3 * r + 1, ∀ F : Finset (Finset (Fin n)), (∀ S ∈ F, S.card = r) →
    (¬ ∃ X ∈ F, ∃ Y ∈ F, ∃ Z ∈ F, X ≠ Y ∧ X ≠ Z ∧ Y ≠ Z ∧ Disjoint X Y ∧ Disjoint X Z ∧ Disjoint Y Z) →
    F.card ≤ n.choose r - (n - 2).choose r ∧
      (F.card = n.choose r - (n - 2).choose r ↔ ∃ u v : Fin n, u ≠ v ∧ F = univ.filter fun S => S.card = r ∧ (u ∈ S ∨ v ∈ S)) := by
  obtain ⟨r₁, h₁⟩ := UniformEMC.emc_large_r
  obtain ⟨r₂, h₂⟩ := UniformEMC.emc_large_r_eq_iff
  exact ⟨max r₁ r₂, fun r hr n hn F hF h =>
    ⟨h₁ r ((le_max_left _ _).trans hr) n hn F hF h, h₂ r ((le_max_right _ _).trans hr) n hn F hF h⟩⟩

#print axioms UniformEMC.U1
#print axioms UniformEMC.U2
#print axioms UniformEMC.emc_uniform_10sqrt
#print axioms UniformEMC.emc_uniform_10sqrt_eq_iff
#print axioms UniformEMC.near_star_lemma
#print axioms UniformEMC.stability_S'
#print axioms UniformEMC.E0
#print axioms UniformEMC.E2
#print axioms UniformEMC.E3
#print axioms UniformEMC.end_lemma
#print axioms UniformEMC.two_sided_stability
#print axioms UniformEMC.slice_end
#print axioms UniformEMC.emc_large_r
#print axioms UniformEMC.emc_large_r_eq_iff
