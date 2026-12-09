# The Erdős Matching Conjecture for Families with No Three Pairwise Disjoint Sets

[![Lean 4](https://img.shields.io/badge/Lean%204-v4.37.0--rc1-blue)](https://lean-lang.org/)
[![Rust nanoda](https://img.shields.io/badge/Rust%20nanoda-verified%20(exit%200)-brightgreen)](#independent-verification)
[![Code License: MIT](https://img.shields.io/badge/Code-MIT-yellow.svg)](LICENSE)
[![Paper License: CC BY 4.0](https://img.shields.io/badge/Paper-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)

Unconditional Lean 4 formalization and companion 10-page preprint for the $s = 2$ Erdős Matching Conjecture (families with no three pairwise disjoint sets, $\nu(\mathcal{F}) \le 2$), together with the sharp $p$-biased theorem ($p \le 1/3$) and its corollaries for Csóka's conjecture and fractional matchings.

**Preprint:** [`paper/emc_three_disjoint.pdf`](paper/emc_three_disjoint.pdf) ([LaTeX source](paper/emc_three_disjoint.tex))

---

## Main Unconditional Results

Every main theorem and corollary is formally verified **unconditionally** in Lean 4 (`v4.37.0-rc1` + Mathlib, pinned in `lake-manifest.json`) — zero external C++/Python verifiers, zero `sorry`, zero `admit`, zero `native_decide`, standard axioms `[propext, Classical.choice, Quot.sound]` only — replayed through `leanchecker` and independently verified by **`nanoda`** (a second Lean 4 kernel written in Rust).

| Result | Statement | Lean 4 Declaration | `nanoda` Verified |
|---|---|---|---|
| **Theorem U1** | $\forall r \ge 1,\; \forall n \ge 3r + 10\sqrt{r},\; \nu(\mathcal{F}) \le 2 \implies \|\mathcal{F}\| \le \binom{n}{r} - \binom{n-2}{r}$, equality iff 2-star ($r \ge 2$) | [`UniformEMC.U1`](lean_uniform/Main.lean) | 52,463 decls (exit 0) |
| **Theorem U2** | $\exists r_0 \in \mathbb{N},\; \forall r \ge r_0,\; \forall n \ge 3r + 1,\; \nu(\mathcal{F}) \le 2 \implies \|\mathcal{F}\| \le \binom{n}{r} - \binom{n-2}{r}$, equality iff 2-star | [`UniformEMC.U2`](lean_uniform/Main.lean) | 52,463 decls (exit 0) |
| **Theorem M** | $\forall m,\; \mathcal{A} \not\ni \emptyset,\; \nu(\mathcal{A}) \le 2,\; \forall p \in (0, 1/3],\; \mu_p(\mathcal{A}) \le 1 - (1-p)^2$, equality iff 2-star | [`FullEMC.emc_p_le_third`](lean_p_biased/Main.lean), [`FullEMC.emc_eq_iff`](lean_p_biased/Main.lean) | 35,170 decls (exit 0) |
| **Corollary (Csóka)** | $\pi(p, t) = 1 - (1-p)^2$ for all $p \in (0, 1/3]$ and $t \in (1/3, 1/2]$ (finite & countable sums) | [`FullEMC.csoka`](lean_p_biased/Corollaries.lean), [`FullEMC.csoka_countable`](lean_p_biased/Corollaries.lean) | 35,170 decls (exit 0) |
| **Corollary (Fractional)** | $\nu^*(\mathcal{A}) < 3 \implies \mu_p(\mathcal{A}) \le 1 - (1-p)^2$ for all $p \in (0, 1/3]$, attained by 2-stars | [`FullEMC.fractional_emc`](lean_p_biased/Corollaries.lean), [`FullEMC.fractional_emc_sharp`](lean_p_biased/Corollaries.lean) | 35,170 decls (exit 0) |

*(Note: the two `nanoda` declaration counts—35,170 and 52,463—each include their respective Mathlib transitive dependencies, many of which overlap between the two packages.)*

### What Is Resolved vs. What Remains Open

- **Resolved:**
  - The uniform $s = 2$ Erdős Matching Conjecture for **every** $r \ge 1$ and $n \ge 3r + 10\sqrt{r}$ (no $r_0$, no $\log r$), and for **all** $r \ge r_0$ and every $n \ge 3r + 1$ (which together with Kleitman's 1968 theorem at $n = 3r$ resolves $s = 2$ for all sufficiently large $r \ge r_0$ and all $n$).
  - The $p$-biased $s = 2$ Erdős Matching Conjecture on its entire maximal range $p \in (0, 1/3]$ with equality iff $2$-star (previously $p \le 1/5$ via Frankl's $n \ge 5r - 2$ theorem).
  - Csóka's betting conjecture on the open region $p \in [1/5, 1/3]$, $t \in (1/3, 1/2)$ (completing all $p \in (0, 1/3]$ and $t \in (1/3, 1/2]$ alongside Fokkink, Meester, and Pelekis, *ALEA* 2023).
- **Open:**
  - The finite window $7 \le r < r_0$ with $3r + 1 \le n < 3r + 10\sqrt{r}$, which by the shifted Pascal cascade $f(n; r) \le f(n - 1; r) + f(n - 1; r - 1)$ ($n \ge 3r$) reduces inductively to $n = 3r + 1$ for $7 \le r < r_0$ ($r = 2$ is Erdős–Gallai 1959; $r = 3$ is Frankl 2017; $r \in \{4, 5, 6\}$ was proved and formally verified in our earlier preprint [doi:10.5281/zenodo.24608317](https://doi.org/10.5281/zenodo.24608317); $r_0$ in `U2` is existential/non-explicit).
  - The $s = 2$ triangle $1/3 < p < t < 1/2$ in Csóka's conjecture (bold play fails at $(0.38, 0.40)$, where five equal stakes of $1/5$ achieve $\mathbb{P}(\mathrm{Bin}(5, 0.38) \ge 2) = 0.627636 > 0.6156$).
  - Higher matching numbers $s \ge 3$.

---

## Independent Verification

### Quick Audit (No Build Required)

Complete build logs (UTC timestamp, toolchain version, pinned Mathlib revision, module SHA-256 hashes, `leanchecker` replay, hard-failing forbidden-keyword and axiom checks) and Rust `nanoda` crosscheck logs are committed directly in the repo:

- [`lean_p_biased/build.log`](lean_p_biased/build.log) & [`lean_p_biased/crosscheck.log`](lean_p_biased/crosscheck.log)
- [`lean_uniform/build.log`](lean_uniform/build.log) & [`lean_uniform/crosscheck.log`](lean_uniform/crosscheck.log)

### Full Replay From Scratch

**Prerequisites:** [`elan`](https://github.com/leanprover/elan) (for `leanprover/lean4:v4.37.0-rc1` and `leanchecker`), `make`, `python3`, `shasum`, and `bash` (plus `tectonic` if recompiling the paper PDF). Each `make verify-*` target runs both `./build.sh` and `./crosscheck.sh` (which invokes `leanexport` and `nanoda_bin` via `elan run leanprover/lean4:v4.37.0-rc1`; if your toolchain distribution does not bundle `nanoda_bin`, run `./build.sh` directly or install `nanoda` from source). Note that running verification overwrites the committed `Standalone.lean`, `build.log`, and `crosscheck.log` files.

```bash
# Verify the p-biased suite (~9 min total: 10 modules + Standalone.lean + leanchecker + nanoda)
make verify-p-biased

# Verify the uniform suite (~22 min total: 23 modules + Standalone.lean + leanchecker + nanoda)
make verify-uniform

# Or verify both:
make verify-all
```

If you already have a compiled Mathlib `v4.37.0-rc1` `.lake/packages` folder, pass it via:

```bash
MATHLIB_PACKAGES=/path/to/.lake/packages make verify-all
```

---

## Repository Structure

```text
.
├── paper/
│   ├── emc_three_disjoint.tex    # Preprint LaTeX source (CC-BY-4.0)
│   └── emc_three_disjoint.pdf    # Compiled 10-page preprint
├── lean_p_biased/                # 10 Lean 4 modules + Standalone.lean (Theorem M, Csóka, Fractional EMC)
│   ├── Main.lean                 # FullEMC.emc_p_le_third, emc_eq_iff, emc_setBernoulli
│   ├── Corollaries.lean          # FullEMC.csoka, csoka_countable, fractional_emc, ltf_p13
│   ├── lakefile.toml / lake-manifest.json / lean-toolchain
│   ├── build.sh / crosscheck.sh  # Hard-checking Lean 4 + leanchecker + Rust nanoda scripts
│   └── build.log / crosscheck.log
├── lean_uniform/                 # 23 Lean 4 modules + Standalone.lean (Theorems U1, U2, Near-Star, SliceEnd)
│   ├── Main.lean                 # UniformEMC.U1, UniformEMC.U2 (Mathlib-only statements)
│   ├── NearStar.lean             # Near-Star Lemma (Johnson scheme + slice martingale)
│   ├── SliceEnd.lean             # Purely discrete Slice End Lemma (no Brownian bridge / LLT)
│   ├── lakefile.toml / lake-manifest.json / lean-toolchain
│   ├── build.sh / crosscheck.sh  # Hard-checking Lean 4 + leanchecker + Rust nanoda scripts
│   └── build.log / crosscheck.log
├── Makefile
├── LICENSE                       # MIT license (code & scripts; paper is CC-BY-4.0)
└── README.md
```

---

## Transparency Note

The mathematical discovery, polynomial certificate search, adversarial audits, and Lean 4 formalizations were carried out through a human-steered AI research workflow. Because every main theorem and corollary is formally checked unconditionally inside Lean 4, replayed by `leanchecker`, and independently verified by the Rust kernel `nanoda`, mathematical correctness does not rely on trusting any AI-generated script, floating-point code, or external verifier.

## Licensing & Citation

- **Lean 4 code and scripts:** [MIT License](LICENSE).
- **Preprint (`paper/emc_three_disjoint.tex` and `.pdf`):** [CC-BY-4.0](https://creativecommons.org/licenses/by/4.0/).

```bibtex
@misc{bencemuk2026emc3,
  author = {Daniel-Antoniu Bence-Muk},
  title  = {On the Erd\H{o}s Matching Conjecture for Families with No Three Pairwise Disjoint Sets},
  year   = {2026},
  note   = {Preprint and unconditional Lean 4 formalization}
}
```
