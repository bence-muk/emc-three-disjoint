# `lean_uniform/` — The Uniform Erdős Matching Conjecture ($s = 2$) in Lean 4

Lean toolchain: `leanprover/lean4:v4.37.0-rc1` + Mathlib.

**Both uniform theorems are unconditional and stated purely in Mathlib primitives (`Finset`, `Nat.choose`, `Real.sqrt`, `Disjoint`):**

```lean
theorem UniformEMC.U1
    (r n : ℕ) (hr : 1 ≤ r) (hn : (3 * r : ℝ) + 10 * Real.sqrt r ≤ n)
    (F : Finset (Finset (Fin n))) (hF : ∀ S ∈ F, S.card = r)
    (h : ¬ ∃ X ∈ F, ∃ Y ∈ F, ∃ Z ∈ F,
      X ≠ Y ∧ X ≠ Z ∧ Y ≠ Z ∧ Disjoint X Y ∧ Disjoint X Z ∧ Disjoint Y Z) :
    F.card ≤ n.choose r - (n - 2).choose r ∧
      (2 ≤ r → (F.card = n.choose r - (n - 2).choose r ↔
        ∃ u v : Fin n, u ≠ v ∧ F = univ.filter fun S => S.card = r ∧ (u ∈ S ∨ v ∈ S)))

theorem UniformEMC.U2 :
    ∃ r₀ : ℕ, ∀ r ≥ r₀, ∀ n ≥ 3 * r + 1, ∀ F : Finset (Finset (Fin n)), ...
```

- **U1**: every $r \ge 1$ and every $n \ge 3r + 10\sqrt{r}$ (no $r_0$, no $\log r$, no Frankl).
- **U2**: every $r \ge r_0$ and every $n \ge 3r + 1$ (sharp threshold; at $n = 3r$, Kleitman's clique $\binom{3r-1}{r}$ is strictly larger). Uses a purely discrete **Slice End Lemma** (`SliceEnd.lean`) — no Brownian bridge, no local limit theorem, no Ehrhard–Borell inequality, and no external C++/Python verifier.

No `sorry`, no `admit`, no `native_decide`, and no custom axioms. Every `#print axioms` check returns only `[propext, Classical.choice, Quot.sound]` (see `build.log`).

## Reproduce the Verification

```bash
./build.sh        # ~12 minutes with a compiled Mathlib; fetches Mathlib cache if needed, builds all 24 modules + Standalone.lean, replays with leanchecker
./crosscheck.sh   # ~2 minutes; independently verifies all 24 theorems (52,602 declarations) in Rust nanoda
```

If you already have a compiled Mathlib `v4.37.0-rc1` `.lake/packages` directory, pass `MATHLIB_PACKAGES=/path/to/.lake/packages ./build.sh` to skip downloading the cache.

`Standalone.lean` concatenates all 24 modules into a single file importing only `Mathlib`. Both `build.log` and `crosscheck.log` (showing exit code 0 and `nanoda` acceptance of all 52,602 declarations) are included in this directory.

## Module Overview (namespace `UniformEMC`)

| File(s) | Key Theorems | Role |
|---|---|---|
| `Main.lean` | `U1`, `U2` | Top-level Mathlib-only statements |
| `Corollary.lean` | `EMC_all_n`, `emc_diagonal`, `U1_all`, `emc2_of_diagonal`, `slice_end_fails_c_zero` | Corollary 1.3 (all $n$, with Kleitman's bound at $n = 3r$), U1 for $r = 1$, the reduction to $n = 3r + 1$, and the remark that the Slice End Lemma needs $c \ge 1$ |
| `Uniform.lean` | `emc_uniform_10sqrt`, `emc_uniform_10sqrt_eq_iff` | Theorem U1 + equality iff 2-star |
| `LargeR.lean` | `emc_large_r`, `emc_large_r_eq_iff`, `core_large` | Theorem U2 + stability at density $5/9$ |
| `NearStar.lean` | `near_star_lemma` | Near-Star Lemma ($D \neq \emptyset,\; e \le 2/25 \implies \|\mathcal{F}\| < \binom{n}{r} - \binom{n-2}{r}$) |
| `Stability.lean`, `Functions.lean` | `stability_S'`, `lemma1_fun` | Functional induction and quantitative stability $S'$ |
| `EndCertificate.lean`, `EndPotential.lean`, `EndLemma.lean` | `E0`, `E2`, `E2_margin`, `E3`, `end_lemma` | Degree-10 end potential $G_h$ and product-cube End Lemma |
| `SliceEnd.lean` | `slice_end` | Purely discrete Slice End Lemma on $\binom{[N]}{k}$ |
| `Slice.lean`, `Families.lean`, `Levels.lean`, `Tail.lean` | `slice_contract`, `shift_induction`, `kk_strict`, `tail_A..C` | Johnson-scheme contraction, shifting, Kruskal–Katona, exact + Chernoff binomial tails |
| `Cube.lean`, `SliceMean.lean`, `Front.lean`, `Compare.lean` | `Ex`, `SI`, `Av`, `Av_le_Ex` | Cube and slice expectations, front/rest reduction |
| `Forms.lean`, `Certificate.lean`, `Potential.lean`, `SmallStep.lean`, `TableStep.lean` | Gapped degree-8 polynomial $G_{\mathrm{stab}}$ ($G_{\mathrm{stab}}(0) \approx 0.5531$) | Kernel-verified closure engine |
