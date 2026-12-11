# The Erdős Matching Conjecture for Families with No Three Pairwise Disjoint Sets: All n for Sufficiently Large r

[![Lean 4](https://img.shields.io/badge/Lean%204-v4.37.0--rc1-blue)](https://lean-lang.org/)
[![Rust nanoda](https://img.shields.io/badge/Rust%20nanoda-verified%20(exit%200)-brightgreen)](#independent-verification)
[![Code License: MIT](https://img.shields.io/badge/Code-MIT-yellow.svg)](LICENSE)
[![Paper License: CC BY 4.0](https://img.shields.io/badge/Paper-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)

Unconditional Lean 4 formalization and companion paper (with complete proofs) for the $s = 2$ Erdős Matching Conjecture (families with no three pairwise disjoint sets, $\nu(\mathcal{F}) \le 2$), together with the sharp $p$-biased theorem ($p \le 1/3$) and its corollaries for Csóka's conjecture and fractional matchings.

**Paper:** [`paper/emc_three_disjoint.pdf`](paper/emc_three_disjoint.pdf) ([LaTeX source](paper/emc_three_disjoint.tex) and the section files in `paper/`; certificate data and checking scripts in [`paper/ancillary/`](paper/ancillary))

---

## Main Unconditional Results

Every theorem and corollary of the paper, and the remarks on the reduction to $n = 3r + 1$, on Csóka's near-diagonal region and on the Slice End Lemma, are formally verified **unconditionally** in Lean 4 (`v4.37.0-rc1` + Mathlib, pinned in `lake-manifest.json`) — zero external C++/Python verifiers, zero `sorry`, zero `admit`, zero `native_decide`, standard axioms `[propext, Classical.choice, Quot.sound]` only — replayed through `leanchecker` and independently verified by **`nanoda`** (a second Lean 4 kernel written in Rust).

| Result | Statement | Lean 4 Declaration | `nanoda` Verified |
|---|---|---|---|
| **Theorem U1** | $\forall r \ge 1,\; \forall n \ge 3r + 10\sqrt{r},\; \nu(\mathcal{F}) \le 2 \implies \|\mathcal{F}\| \le \binom{n}{r} - \binom{n-2}{r}$, equality iff 2-star | [`UniformEMC.U1`](lean_uniform/Main.lean), [`UniformEMC.U1_all`](lean_uniform/Corollary.lean) (equality also for $r = 1$) | 52,602 decls (exit 0) |
| **Theorem U2** | $\exists r_0 \in \mathbb{N},\; \forall r \ge r_0,\; \forall n \ge 3r + 1,\; \nu(\mathcal{F}) \le 2 \implies \|\mathcal{F}\| \le \binom{n}{r} - \binom{n-2}{r}$, equality iff 2-star | [`UniformEMC.U2`](lean_uniform/Main.lean) | 52,602 decls (exit 0) |
| **Corollary (EMC, $s = 2$)** | $\exists r_0,\; \forall r \ge r_0,\; \forall n,\; \nu(\mathcal{F}) \le 2 \implies \|\mathcal{F}\| \le \max\bigl(\binom{3r-1}{r}, \binom{n}{r} - \binom{n-2}{r}\bigr)$ (the case $n = 3r$ by Kleitman's averaging argument) | [`UniformEMC.EMC_all_n`](lean_uniform/Corollary.lean) | 52,602 decls (exit 0) |
| **Reduction** | $(\mathrm{EMC}_2)$ for all $n = 3r + 1$ implies $(\mathrm{EMC}_2)$ for all $n \ge 3r + 1$ | [`UniformEMC.emc2_of_diagonal`](lean_uniform/Corollary.lean) | 52,602 decls (exit 0) |
| **Theorem M** | $\forall m,\; \mathcal{A} \not\ni \emptyset,\; \nu(\mathcal{A}) \le 2,\; \forall p \in (0, 1/3],\; \mu_p(\mathcal{A}) \le 1 - (1-p)^2$, equality iff 2-star | [`FullEMC.emc_p_le_third`](lean_p_biased/Main.lean), [`FullEMC.emc_eq_iff`](lean_p_biased/Main.lean) | 35,296 decls (exit 0) |
| **Corollary (Csóka)** | $\pi(p, t) = 1 - (1-p)^2$ for all $p \in (0, 1/3]$ and $t \in (1/3, 1/2]$ (finite & countable sums) | [`FullEMC.csoka`](lean_p_biased/Corollaries.lean), [`FullEMC.csoka_countable`](lean_p_biased/Corollaries.lean) | 35,296 decls (exit 0) |
| **Corollary (Fractional)** | $\nu^*(\mathcal{A}) < 3 \implies \mu_p(\mathcal{A}) \le 1 - (1-p)^2$ for all $p \in (0, 1/3]$, attained by 2-stars | [`FullEMC.fractional_emc`](lean_p_biased/Corollaries.lean), [`FullEMC.fractional_emc_sharp`](lean_p_biased/Corollaries.lean) | 35,296 decls (exit 0) |
| **Remark (Csóka, near diagonal)** | $\pi(0.38, 0.4) > 1 - 0.62^2$: the bound fails at $(p, t) = (0.38, 0.4)$, inside the region $1/3 < p < t < 1/2$ | [`FullEMC.csoka_near_diagonal`](lean_p_biased/Remarks.lean) | 35,296 decls (exit 0) |

*(Note: the two `nanoda` declaration counts—35,296 and 52,602—each include their respective Mathlib transitive dependencies, many of which overlap between the two packages.)*

### What Is Resolved vs. What Remains Open

- **Resolved:**
  - The uniform $s = 2$ Erdős Matching Conjecture for **every** $r \ge 1$ and $n \ge 3r + 10\sqrt{r}$ (no $r_0$, no $\log r$), and for **all** $r \ge r_0$ and every $n \ge 3r + 1$ (which together with Kleitman's bound $\binom{3r-1}{r}$ at $n = 3r$, also formalised, resolves $s = 2$ for all sufficiently large $r \ge r_0$ and all $n$: `UniformEMC.EMC_all_n`).
  - The $p$-biased $s = 2$ Erdős Matching Conjecture on its entire maximal range $p \in (0, 1/3]$ with equality iff $2$-star (previously $p < 1/5$ via Frankl's $n \ge 5r - 2$ theorem).
  - Csóka's betting conjecture for all $p \in (0, 1/3]$ and $t \in (1/3, 1/2]$ (new for $p \in [1/5, 1/3]$, $t \in (1/3, 1/2)$; the remaining cases are due to Fokkink, Meester, and Pelekis, *ALEA* 2023).
- **Open:**
  - The finite window $7 \le r < r_0$ with $3r + 1 \le n < 3r + 10\sqrt{r}$, which by the shifted Pascal cascade $f(n; r) \le f(n - 1; r) + f(n - 1; r - 1)$ ($n \ge 3r$) reduces inductively to $n = 3r + 1$ for $7 \le r < r_0$ (the inductive step is formalised as `UniformEMC.emc2_step`, and the reduction for all $r$ at once as `UniformEMC.emc2_of_diagonal`; $r = 2$ is Erdős–Gallai 1959; $r = 3$ is Frankl 2017; $r \in \{4, 5, 6\}$ was proved and formally verified in our earlier preprint [arXiv:2612.17085](https://arxiv.org/abs/2612.17085); $r_0$ in `U2` is existential/non-explicit).
  - The $s = 2$ triangle $1/3 < p < t < 1/2$ in Csóka's conjecture (bold play fails at $(0.38, 0.40)$, where five equal stakes of $1/5$ achieve $\mathbb{P}(\mathrm{Bin}(5, 0.38) \ge 2) \approx 0.62764 > 0.6156$; formalised as `FullEMC.csoka_near_diagonal`).
  - Higher matching numbers $s \ge 3$.

---

## Independent Verification

### Quick Audit (No Build Required)

Complete build logs (UTC timestamp, toolchain version, pinned Mathlib revision, module SHA-256 hashes, `leanchecker` replay, hard-failing forbidden-keyword and axiom checks) and Rust `nanoda` crosscheck logs are committed directly in the repo:

- [`lean_p_biased/build.log`](lean_p_biased/build.log) & [`lean_p_biased/crosscheck.log`](lean_p_biased/crosscheck.log)
- [`lean_uniform/build.log`](lean_uniform/build.log) & [`lean_uniform/crosscheck.log`](lean_uniform/crosscheck.log)

### Full Replay From Scratch

**Prerequisites:** [`elan`](https://github.com/leanprover/elan) (for `leanprover/lean4:v4.37.0-rc1` and `leanchecker`), `make`, `python3`, `shasum`, and `bash`, plus `git` and `curl` if the Mathlib cache has to be fetched (`lake exe cache get`), and `tectonic` if recompiling the paper PDF. `./build.sh` needs nothing else. Each `make verify-*` target runs both `./build.sh` and `./crosscheck.sh`; the latter calls `leanexport` (the [lean4export](https://github.com/leanprover/lean4export) exporter) and `nanoda_bin` (the [nanoda](https://github.com/ammkrn/nanoda_lib) kernel) through `elan run leanprover/lean4:v4.37.0-rc1`. Lean toolchains from `v4.35.0-rc2` on ship both tools (together with `leanchecker`), so `elan` installs them with `v4.37.0-rc1`; with an older or custom toolchain, run `./build.sh` directly. Note that running verification overwrites the committed `Standalone.lean`, `build.log`, and `crosscheck.log` files.

```bash
# Verify the p-biased suite (~8 min total with a compiled Mathlib: 11 modules + Standalone.lean + leanchecker + nanoda)
make verify-p-biased

# Verify the uniform suite (~15 min total with a compiled Mathlib: 24 modules + Standalone.lean + leanchecker + nanoda)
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
│   ├── emc_three_disjoint.tex    # Paper, main LaTeX file (CC-BY-4.0); s1_intro.tex … appB_lean.tex are its sections
│   ├── emc_three_disjoint.pdf    # Compiled paper with complete proofs
│   └── ancillary/                # Certificate data (JSON), check_onestep.py, make_tables.py
├── lean_p_biased/                # 11 Lean 4 modules + Standalone.lean (Theorem M, Csóka, Fractional EMC)
│   ├── Main.lean                 # FullEMC.emc_p_le_third, emc_eq_iff, emc_setBernoulli
│   ├── Corollaries.lean          # FullEMC.csoka, csoka_countable, fractional_emc, ltf_p13
│   ├── Remarks.lean              # FullEMC.csoka_near_diagonal
│   ├── lakefile.toml / lake-manifest.json / lean-toolchain
│   ├── build.sh / crosscheck.sh  # Hard-checking Lean 4 + leanchecker + Rust nanoda scripts
│   └── build.log / crosscheck.log
├── lean_uniform/                 # 24 Lean 4 modules + Standalone.lean (Theorems U1, U2, Near-Star, SliceEnd)
│   ├── Main.lean                 # UniformEMC.U1, UniformEMC.U2 (Mathlib-only statements)
│   ├── Corollary.lean            # UniformEMC.EMC_all_n, U1_all, emc2_of_diagonal, slice_end_fails_c_zero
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

- **Lean 4 code and all scripts (including `paper/ancillary/*.py`):** [MIT License](LICENSE).
- **Paper (`paper/*.tex` and the PDF) and the certificate data (`paper/ancillary/*.json`):** [CC-BY-4.0](https://creativecommons.org/licenses/by/4.0/).

The paper refers to its "ancillary files": in this repository these are `paper/ancillary/` together with the two Lean packages `lean_p_biased/` and `lean_uniform/` at the top level.

```bibtex
@misc{bencemuk2026emc3,
  author = {Daniel-Antoniu Bence-Muk},
  title  = {The Erd\H{o}s Matching Conjecture for Families with No Three Pairwise Disjoint Sets: All $n$ for Sufficiently Large $r$},
  year   = {2026},
  note   = {Paper and unconditional Lean 4 formalization}
}
```
