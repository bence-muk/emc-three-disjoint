/-
  EndCertificate.lean — the certificate for the END POTENTIAL, and the kernel computations that check it.

    * `eTop`, `es`   the polynomial 3·10⁹ G_h of degree 10 in x = t + 2;   G_h(-2) = 0, G_h(1) = 1, G_h(0) = 0.5523…
    * `tX`, `tZ`     two piecewise linear functions X, Z on [-2, 1] with mesh 1/8;  entries 2¹⁸ (X + 2) and 2¹⁸ Z
    * the numbers k, ν₀, ν₁, ν₂ of `runB0` … `runB5`

  WHAT IS CHECKED, by `decide +kernel`, in integer arithmetic
    (E3)  `runE3`: G_h(t) ≤ G(X(t)) on the 24 cells;   `runLat`: X(t₁) + X(t₂) + X(t₃) ≤ 0 at the lattice points with t₁ + t₂ + t₃ = 0
    (E0)  `runE0`: G_h(t) ≤ Z(t);                      `runLat`: Z(t₁) + Z(t₂) + Z(t₃) ≤ 2 at these points
    (E2)  `runB0` … `runB5`:  G_h(t-ρ) + 2 G_h(t) ≤ 3 G_h(ψ),  ψ = (1 - kρ²)(t - ρ/3) + ν(ρ) ℓ - ρ²/1000,  on 32 rectangles that cover 0 ≤ ρ ≤ 6/5,
          each with its own linear function ℓ(t) ≤ G_h(t) - 2/3.  Summed over three slots, ρ = t₁ + t₂ + t₃, ∑ G_h(t_j) ≤ 2:  ∑ ψ_j ≤ -3ρ²/1000
          `runR`: ρ > 6/5 does not occur
    `runGh`: G_h is increasing
-/
import Certificate

namespace UniformEMC

noncomputable section

/-! ### The data -/

/-- The coefficient of `x¹⁰` in `3·10⁹ G_h`. -/
def eTop : ℤ := 12574912

/-- The coefficients of `x⁹, …, x⁰` in `3·10⁹ G_h`. -/
def es : List ℤ := [-193670278, 1220819090, -4021127419, 7344881598, -7400330333, 4049570330, -1041110761, 87378808, 19229857, 0]

/-- `2¹⁸ (X(i/8 - 2) + 2)` -/
def tX : List ℕ := [0, 9824, 14192, 21040, 32672, 48192, 67744, 94144, 130256, 175472, 225856, 277792, 329216, 379680, 428960, 477696, 524144, 570560, 614048, 655840, 693888, 727488, 754528, 776528, 786432]

/-- `2¹⁸ Z(i/8 - 2)` -/
def tZ : List ℕ := [0, 1072, 2048, 2240, 2640, 3248, 4160, 5712, 8512, 13408, 21328, 33072, 49088, 69312, 93120, 119344, 146592, 173104, 197360, 218032, 234624, 246944, 255552, 260656, 262144]

/-! ### The programs -/

/-- `3·10⁶ G` as a polynomial of formal degree 10. -/
def qs10 : List ℤ := [0, -5300, 61360, -258681, 459124, -317583, 186735, 117679, 71188, 0]

/-- The polynomial `x`, with formal degree 10. -/
def xs10 : List ℤ := [0, 0, 0, 0, 0, 0, 0, 0, 1, 0]

/-- `∑_k q_k L^k (s (l+m+n))^(10-k)` with `L = x₁ l + x₂ (m + n)`. -/
def sg (s : ℤ) (q : List ℤ) (top x₁ x₂ : ℤ) : List (List ℤ) := comp x₁ x₂ x₂ (qpows s s s q [[1]]) [[top]]

/-- All coefficients of `α P₁ + β P₂` are `≥ 0`. -/
def chk2 (α β : ℤ) (P₁ P₂ : List (List ℤ)) : Bool := chkT α β 0 0 P₁ P₂ P₁ P₁

/-- (E3) on the cell number `i`. -/
def okE3 (i : ℕ) : Bool :=
  chk2 1000 (-1) (sg 262144 qs10 0 (Int.ofNat (nthN tX i)) (Int.ofNat (nthN tX (i + 1)))) (sg 262144 es eTop (sc i) (sc (i + 1)))

/-- (E0) on the cell number `i`. -/
def okE0 (i : ℕ) : Bool :=
  chk2 3000000000 (-1) (sg 262144 xs10 0 (Int.ofNat (nthN tZ i)) (Int.ofNat (nthN tZ (i + 1)))) (sg 262144 es eTop (sc i) (sc (i + 1)))

/-- `∑_k e_k L^k σ^(10-k)` with `σ = 96·10⁹ (a+b)(c+d)³` and `L = ∑_j c^(3-j) d^j (α_j a + β_j b)`. -/
def gE (α₀ α₁ α₂ α₃ β₀ β₁ β₂ β₃ : ℤ) : List (List ℤ) :=
  compV β₀ α₀ β₁ α₁ β₂ α₂ β₃ α₃ (qpowsV 96000000000 288000000000 288000000000 96000000000 es [[1]]) [[eTop]]

/-- The coefficients of `c³, c²d, cd², d³` in `E₀ + E₁ r + E₂ r² + E₃ r³` for `r = r₀ c + r₁ d`, `c + d = 1`. -/
def c0 (r₀ _r₁ E₀ E₁ E₂ E₃ : ℤ) : ℤ := E₀ + r₀ * (E₁ + r₀ * (E₂ + r₀ * E₃))
def c1 (r₀ r₁ E₀ E₁ E₂ E₃ : ℤ) : ℤ := 3 * E₀ + E₁ * (2 * r₀ + r₁) + r₀ * (E₂ * (r₀ + 2 * r₁) + 3 * E₃ * r₀ * r₁)
def c2 (r₀ r₁ E₀ E₁ E₂ E₃ : ℤ) : ℤ := 3 * E₀ + E₁ * (r₀ + 2 * r₁) + r₁ * (E₂ * (r₁ + 2 * r₀) + 3 * E₃ * r₀ * r₁)
def c3 (_r₀ r₁ E₀ E₁ E₂ E₃ : ℤ) : ℤ := E₀ + r₁ * (E₁ + r₁ * (E₂ + r₁ * E₃))

/-- `G_h` of a function that is linear in `z` and a cubic polynomial in `r = 20 ρ`; the arguments are its coefficients (times `96·10⁹`)
at the two ends of the `z`-interval. -/
def gF (r₀ r₁ E₀ E₁ E₂ E₃ F₀ F₁ F₂ F₃ : ℤ) : List (List ℤ) :=
  gE (c0 r₀ r₁ E₀ E₁ E₂ E₃) (c1 r₀ r₁ E₀ E₁ E₂ E₃) (c2 r₀ r₁ E₀ E₁ E₂ E₃) (c3 r₀ r₁ E₀ E₁ E₂ E₃)
    (c0 r₀ r₁ F₀ F₁ F₂ F₃) (c1 r₀ r₁ F₀ F₁ F₂ F₃) (c2 r₀ r₁ F₀ F₁ F₂ F₃) (c3 r₀ r₁ F₀ F₁ F₂ F₃)

/-- All four coefficients are `≥ 0`. -/
def pos4 (r₀ r₁ E₀ E₁ E₂ E₃ : ℤ) : Bool :=
  decide (0 ≤ c0 r₀ r₁ E₀ E₁ E₂ E₃) && decide (0 ≤ c1 r₀ r₁ E₀ E₁ E₂ E₃) && decide (0 ≤ c2 r₀ r₁ E₀ E₁ E₂ E₃) &&
    decide (0 ≤ c3 r₀ r₁ E₀ E₁ E₂ E₃)

/-! The four coefficients of `96·10⁹ (ψ + 2)` at the point `p = 16(z+2)`, where `z = t - s ρ`, `s ∈ {0, 1}`, `k = K/1000`,
`ν = (N₀ + N₁ ρ + N₂ ρ²)/1000` and `ℓ = (l₀ + l₁ (t+2))/1000`.  The term `-240000` is the margin `-ρ²/1000`. -/

def e0 (N₀ p l₀ l₁ : ℤ) : ℤ := 6000000000 * p + 6000 * N₀ * (16 * l₀ + l₁ * p)
def e1 (s N₀ N₁ p l₀ l₁ : ℤ) : ℤ := 1600000000 * (3 * s - 1) + 300 * N₁ * (16 * l₀ + l₁ * p) + 4800 * N₀ * l₁ * s
def e2 (s K N₁ N₂ p l₀ l₁ : ℤ) : ℤ := -(15000 * K * (p - 32)) + 15 * N₂ * (16 * l₀ + l₁ * p) + 240 * N₁ * l₁ * s - 240000
def e3 (s K N₂ l₁ : ℤ) : ℤ := -(4000 * K * (3 * s - 1)) + 12 * N₂ * l₁ * s

/-- `ℓ ≤ G_h - 2/3` on the interval `a ≤ 80(t+2) ≤ b`. -/
def okEll (l₀ l₁ a b : ℤ) : Bool :=
  chkT 1 (-(3000000 * l₁)) (-(2000000000 + 3000000 * l₀)) 0 (sg 80 es eTop a b) (sg 80 xs10 0 a b) (powT 80 80 80 10) (powT 80 80 80 10)

/-- **One rectangle**: `r₀ ≤ 20ρ ≤ r₁`, `p₀ ≤ 16(t - sρ + 2) ≤ p₁`. -/
def okB (s r₀ r₁ K N₀ N₁ N₂ p₀ p₁ l₀ l₁ : ℤ) : Bool :=
  decide (p₀ < p₁) && okEll l₀ l₁ (5 * p₀ + 4 * (s * r₀)) (5 * p₁ + 4 * (s * r₁)) &&
  pos4 r₀ r₁ (e0 N₀ p₀ l₀ l₁) (e1 s N₀ N₁ p₀ l₀ l₁) (e2 s K N₁ N₂ p₀ l₀ l₁) (e3 s K N₂ l₁) &&
  pos4 r₀ r₁ (e0 N₀ p₁ l₀ l₁) (e1 s N₀ N₁ p₁ l₀ l₁) (e2 s K N₁ N₂ p₁ l₀ l₁) (e3 s K N₂ l₁) &&
  chkE (gF r₀ r₁ (e0 N₀ p₀ l₀ l₁) (e1 s N₀ N₁ p₀ l₀ l₁) (e2 s K N₁ N₂ p₀ l₀ l₁) (e3 s K N₂ l₁)
      (e0 N₀ p₁ l₀ l₁) (e1 s N₀ N₁ p₁ l₀ l₁) (e2 s K N₁ N₂ p₁ l₀ l₁) (e3 s K N₂ l₁))
    (gF r₀ r₁ (6000000000 * p₀) (4800000000 * (s - 1)) 0 0 (6000000000 * p₁) (4800000000 * (s - 1)) 0 0)
    (gF r₀ r₁ (6000000000 * p₀) (4800000000 * s) 0 0 (6000000000 * p₁) (4800000000 * s) 0 0)

/-- A chain of rectangles that covers `p ≤ 16(t - sρ + 2) ≤ b`; the list contains the right ends and the functions `ℓ`. -/
def okC (s r₀ r₁ K N₀ N₁ N₂ : ℤ) : List (ℤ × ℤ × ℤ) → ℤ → ℤ → Bool
  | [], _, _ => false
  | x :: xs, p, b => okB s r₀ r₁ K N₀ N₁ N₂ p x.1 x.2.1 x.2.2 && (decide (b ≤ x.1) || okC s r₀ r₁ K N₀ N₁ N₂ xs x.1 b)

/-- **One interval** `r₀ ≤ 20ρ ≤ r₁`:  `k ≥ 0`, `ν ≥ 0`, a chain with `s = 1` from `t - ρ = -2` on, and a chain with `s = 0` up to `t = 1`. -/
def okI (r₀ r₁ K N₀ N₁ N₂ z q : ℤ) (L R : List (ℤ × ℤ × ℤ)) : Bool :=
  decide (r₀ < r₁) && decide (0 ≤ K) && decide (0 ≤ 400 * N₀ + 20 * N₁ * r₀ + N₂ * r₀ * r₀) && decide (0 ≤ 400 * N₀ + 10 * N₁ * (r₀ + r₁) + N₂ * r₀ * r₁) &&
  decide (0 ≤ 400 * N₀ + 20 * N₁ * r₁ + N₂ * r₁ * r₁) && decide (5 * q ≤ 5 * z + 4 * r₀) && okC 1 r₀ r₁ K N₀ N₁ N₂ L 0 z &&
  okC 0 r₀ r₁ K N₀ N₁ N₂ R q 48

/-! ### The runs -/

set_option maxRecDepth 100000

theorem runE3 : allLT okE3 24 = true := by decide +kernel

theorem runE0 : allLT okE0 24 = true := by decide +kernel

/-- The sums at the lattice points with `i + j + k = 48`, and the sizes of the entries of `tX`. -/
theorem runLat : allLT (fun i => Nat.ble (nthN tX i) 786432 && allLT (fun j => bif Nat.ble 24 (i + j) then
    Nat.ble (nthN tX i + nthN tX j + nthN tX (48 - i - j)) 1572864 &&
    Nat.ble (nthN tZ i + nthN tZ j + nthN tZ (48 - i - j)) 524288 else true) 25) 25 = true := by decide +kernel

/-- `0 ≤ ρ ≤ 0.1` -/
theorem runB0 : okI 0 2 506 0 0 0 4 4 [(4, -667, 0)]
    [(12, -667, 0), (16, -667, 0), (24, -667, 0), (40, -667, 0), (48, -667, 0)] = true := by decide +kernel

/-- `0.1 ≤ ρ ≤ 0.2` -/
theorem runB1 : okI 2 4 487 0 0 0 4 5 [(4, -667, 0)]
    [(17, -667, 0), (33, -667, 0), (45, -667, 0), (48, -667, 0)] = true := by decide +kernel

/-- `0.2 ≤ ρ ≤ 0.4` -/
theorem runB2 : okI 4 8 456 0 0 0 4 7 [(4, -667, 0)]
    [(19, -667, 0), (35, -667, 0), (47, -667, 0), (48, -667, 0)] = true := by decide +kernel

/-- `0.4 ≤ ρ ≤ 0.6` -/
theorem runB3 : okI 8 12 553 98 (-464) 714 8 14 [(8, -815, 170)]
    [(30, -1848, 869), (36, -1698, 789), (42, -1058, 504), (48, -197, 176)] = true := by decide +kernel

/-- `0.6 ≤ ρ ≤ 0.9` -/
theorem runB4 : okI 12 18 532 231 (-925) 1070 1 10 [(1, -2521, 1949)]
    [(14, -707, 62), (30, -1758, 821), (36, -1698, 789), (42, -1058, 504), (48, -197, 176)] = true := by decide +kernel

/-- `0.9 ≤ ρ ≤ 1.2` -/
theorem runB5 : okI 18 24 522 (-1152) 1911 (-395) 2 16 [(2, -1055, 368)]
    [(24, -1314, 551), (32, -1773, 829), (40, -1452, 668), (48, -349, 227)] = true := by decide +kernel

/-- `1830 (G_h(t) - 2/3) + 400 - 1000 t ≥ 0` on `[-2, -1/2]` and on `[-1/2, 1]`. -/
theorem runR : (chkT 1830 (-3000000000000) (3000000000 * (2400 - 1220)) 0 (sg 2 es eTop 0 3) (sg 2 xs10 0 0 3) (powT 2 2 2 10) (powT 2 2 2 10) &&
    chkT 1830 (-3000000000000) (3000000000 * (2400 - 1220)) 0 (sg 2 es eTop 3 6) (sg 2 xs10 0 3 6) (powT 2 2 2 10) (powT 2 2 2 10)) = true := by
  decide +kernel

/-- The coefficients of `x⁹, …, x⁰` in the density `3·10⁹ G_h'`. -/
def ds : List ℤ := [125749120, -1743032502, 9766552720, -28147891933, 44069289588, -37001651665, 16198281320, -3123332283, 174757616, 19229857]

/-- `G_h' ≥ 1/400` on `[-2, -13/8]` and on `[-13/8, 1]`. -/
theorem runGh : (chk2 1 (-7500000) (comp 0 3 3 (qpows 8 8 8 ds [[1]]) [[0]]) (powT 8 8 8 10) &&
    chk2 1 (-7500000) (comp 3 24 24 (qpows 8 8 8 ds [[1]]) [[0]]) (powT 8 8 8 10)) = true := by decide +kernel

end

end UniformEMC
