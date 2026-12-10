# `lean_p_biased/` — The $p$-Biased Erdős Matching Conjecture ($s = 2$, all $p \le 1/3$) in Lean 4

Lean toolchain: `leanprover/lean4:v4.37.0-rc1` + Mathlib.

**Every theorem in this directory is unconditional.** There is no external C++/Python verifier hypothesis:

```lean
theorem FullEMC.emc_p_le_third :
    ∀ (m : ℕ) (A : Finset (Finset (Fin m))), ∅ ∉ A → NoThreeDisjoint A →
    ∀ p ∈ Set.Ioc (0 : ℝ) (1 / 3), muP p A ≤ 1 - (1 - p) ^ 2

theorem FullEMC.emc_eq_iff
    {A : Finset (Finset (Fin m))} (h0 : ∅ ∉ A) (h : NoThreeDisjoint A)
    {p : ℝ} (hp : p ∈ Set.Ioc (0 : ℝ) (1 / 3)) :
    muP p A = 1 - (1 - p) ^ 2 ↔ ∃ u v : Fin m, u ≠ v ∧ A = starOn u v
```

No `sorry`, no `admit`, no `native_decide`, and no custom axioms. Every `#print axioms` check returns only `[propext, Classical.choice, Quot.sound]` (see `build.log`).

## Reproduce the Verification

```bash
./build.sh        # ~6 minutes with a compiled Mathlib; fetches Mathlib cache if needed, builds all 11 modules + Standalone.lean, replays with leanchecker
./crosscheck.sh   # ~1 minute; independently verifies all 19 theorems (35,296 declarations) in Rust nanoda
```

If you already have a compiled Mathlib `v4.37.0-rc1` `.lake/packages` directory, pass `MATHLIB_PACKAGES=/path/to/.lake/packages ./build.sh` to skip downloading the cache.

`Standalone.lean` concatenates all 11 modules into a single file importing only `Mathlib`. Both `build.log` and `crosscheck.log` (showing exit code 0 and `nanoda` acceptance of all 35,296 declarations) are included in this directory.

## Module Overview (namespace `FullEMC`)

| File | Key Definitions & Theorems | Role |
|---|---|---|
| `BiasedMeasure.lean` | `muP`, `nu`, `NoThreeDisjoint`, `bollobas_thomason`, `muP_le_star`, `muP_lt_star` | Definitions; reduction from $p < 1/3$ to $p = 1/3$ |
| `Shifting.lean` | `shift_preserves_muP`, `shift_preserves_nu`, `shifted_chain`, `exists_shifted` | Shifting reduction and $L^{11} \supseteq L^{10} \supseteq L^{01} \supseteq L^{00}$ |
| `Forms.lean` | `chkT_sound`, `chkP_sound` | Soundness of exact integer Bernstein-basis positivity on triangles and rectangles |
| `Certificate.lean` | Degree-8 polynomial $G$, 3 affine planes, 235-value table $\varphi$ | Kernel evaluation (~60 s) |
| `Potential.lean` | `G`, `Y`, `Ψ`, `slot_of_children` | Potential $\Psi = G^{-1} \circ Y$ and 5 active child-type bounds |
| `SmallStep.lean` | `slot_small`, `small_step` | Closure for steps $0 \le r \le 1/2$ (13 rectangles) |
| `TableStep.lean` | `cell_sound`, `table_step` | Closure for steps $r > 1/2$ (400 triangles, 4,044 vertices) |
| `Induction.lean` | `closure`, `lemma1`, `root`, `shifted_third` | Shifted-influence induction and $\mu_{1/3}(A) \le 5/9$ |
| `Main.lean` | `emc_p_le_third`, `emc_third_eq_iff`, `emc_eq_iff`, `emc_setBernoulli` | Theorem M, equality iff 2-star, bridge to Mathlib's product Bernoulli law |
| `Corollaries.lean` | `csoka`, `csoka_eq_iff`, `csoka_countable`, `fractional_emc`, `fractional_emc_tau`, `ltf_p13` | Csóka's conjecture ($p \le 1/3, t \in (1/3, 1/2]$), fractional EMC ($\nu^* < 3$), LTF bound |
| `Remarks.lean` | `csoka_near_diagonal` | $\pi(0.38, 0.4) > 1 - 0.62^2$: Csóka's bound fails near the diagonal $1/3 < p < t < 1/2$ |
