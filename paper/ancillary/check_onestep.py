#!/usr/bin/env python3
"""
Exact check of the one-step linear bounds (Lemma 4.1 and Tables 1-2 of the paper).

For a potential with planes Y_0, Y_1, Y_2 and a kind (k1, k0) of the two children, let P be the polytope of
(a1, b1, a0, b0) with
    1 >= a1 >= b1 >= a0 >= b0 >= 0,
    Y_k1(a1, b1) <= Y_0(a1, b1)   (if k1 != 0),
    Y_k0(a0, b0) <= Y_0(a0, b0)   (if k0 != 0).
A bound (j, alpha, beta, gamma) of the list of this kind asserts
    Y_j(parent) <= alpha * Y_k1(a1, b1) + beta * Y_k0(a0, b0) + gamma     on P,
where parent = ((a1 + 2 b1)/3, (a0 + 2 b0)/3).  Both sides are affine, so it suffices to check the vertices of P.
The script enumerates the vertices exactly (rational arithmetic) and also checks that the four kinds in which both
children are special have empty polytopes.

Usage:  python3 check_onestep.py cert_main.json main
        python3 check_onestep.py cert_gapped.json gapped
        python3 check_onestep.py cert_gapped.json gapped root     (the root bounds of the stability section, used in Proposition 6.1(b))
"""
import itertools
import json
import sys
from fractions import Fraction as F


def planes(which):
    if which == "main":
        g = F(73466241, 256000000)              # G(-1/2)
        Y0 = (F(0), F(1, 3), F(2, 3))           # (const, coef a, coef b)
        Y1 = (g - F(2437, 10000), F(2437, 10000), F(11333, 10000))
        Y2 = (F(532, 100000), F(3135, 10000), F(9543, 10000))
        N, D = 76800000, 9000000
    else:
        w = F(101, 10000)
        Y0 = (F(0), F(1, 3) - w, F(2, 3) + w)
        Y1 = (F(349, 10000), F(247, 1000), F(11436, 10000))
        Y2 = (F(3, 1000), F(31, 100), F(951, 1000))
        N, D = 300000, 3000000
    return [Y0, Y1, Y2], N, D


def ev(P, a, b):
    return P[0] + P[1] * a + P[2] * b


def constraints(Ys, k1, k0):
    """Affine constraints c . (1, a1, b1, a0, b0) >= 0."""
    cs = [
        (1, -1, 0, 0, 0),    # 1 - a1
        (0, 1, -1, 0, 0),    # a1 - b1
        (0, 0, 1, -1, 0),    # b1 - a0
        (0, 0, 0, 1, -1),    # a0 - b0
        (0, 0, 0, 0, 1),     # b0
    ]
    cs = [tuple(F(x) for x in c) for c in cs]
    if k1:
        Y0, Yk = Ys[0], Ys[k1]
        cs.append((Y0[0] - Yk[0], Y0[1] - Yk[1], Y0[2] - Yk[2], F(0), F(0)))
    if k0:
        Y0, Yk = Ys[0], Ys[k0]
        cs.append((Y0[0] - Yk[0], F(0), F(0), Y0[1] - Yk[1], Y0[2] - Yk[2]))
    return cs


def solve(A, rhs):
    """Exact Gaussian elimination; returns None if singular."""
    n = len(A)
    M = [list(A[i]) + [rhs[i]] for i in range(n)]
    for col in range(n):
        piv = next((r for r in range(col, n) if M[r][col] != 0), None)
        if piv is None:
            return None
        M[col], M[piv] = M[piv], M[col]
        for r in range(n):
            if r != col and M[r][col] != 0:
                f = M[r][col] / M[col][col]
                M[r] = [x - f * y for x, y in zip(M[r], M[col])]
    return [M[i][n] / M[i][i] for i in range(n)]


def vertices(cs):
    vs = set()
    for sub in itertools.combinations(cs, 4):
        A = [c[1:] for c in sub]
        rhs = [-c[0] for c in sub]
        x = solve(A, rhs)
        if x is None:
            continue
        if all(c[0] + sum(ci * xi for ci, xi in zip(c[1:], x)) >= 0 for c in cs):
            vs.add(tuple(x))
    return vs


def main():
    cert, which = sys.argv[1], sys.argv[2]
    Ys, N, D = planes(which)
    data = json.load(open(cert))
    bounds = data["bounds"]
    if isinstance(bounds, dict):
        bounds = [bounds[str(i)] for i in range(5)]
    kinds = [(0, 0), (0, 1), (0, 2), (1, 0), (2, 0)]
    ok = True
    for (k1, k0), lst in zip(kinds, bounds):
        V = vertices(constraints(Ys, k1, k0))
        for (j, A, B, K) in lst:
            alpha, beta, gamma = F(A, N), F(B, N), F(K, N * D)
            worst = None
            for (a1, b1, a0, b0) in V:
                x1, x0 = (a1 + 2 * b1) / 3, (a0 + 2 * b0) / 3
                lhs = ev(Ys[j], x1, x0)
                rhs = alpha * ev(Ys[k1], a1, b1) + beta * ev(Ys[k0], a0, b0) + gamma
                d = rhs - lhs
                worst = d if worst is None else min(worst, d)
            good = worst >= 0 and alpha >= 0 and beta >= 0
            ok &= good
            print(f"kind {(k1, k0)}  plane {j}  alpha={float(alpha):.6f} beta={float(beta):.6f} gamma={float(gamma):+.8f}"
                  f"  vertices={len(V)}  min slack={float(worst):.3e}  {'OK' if good else 'FAIL'}")
    for k1, k0 in [(1, 1), (1, 2), (2, 1), (2, 2)]:
        V = vertices(constraints(Ys, k1, k0))
        print(f"kind {(k1, k0)}: polytope empty: {len(V) == 0}")
        ok &= len(V) == 0
    print("ALL OK" if ok else "FAILURE")
    sys.exit(0 if ok else 1)




def check_root(cert):
    """Root bounds of the stability section (used in Proposition 6.1(b)): E g = (x1 + 2 x0)/3 <= A Y_k1(a1,b1) + B Y_k0(a0,b0) + K on the polytope of the kind,
    with the additional constraint b1 + a0 <= 2 - 3/20 (that is, u >= 3/20)."""
    Ys, N, D = planes("gapped")
    data = json.load(open(cert))
    kinds = [(0, 0), (0, 1), (0, 2), (1, 0), (2, 0)]
    ok = True
    for (k1, k0), (A, B, K) in zip(kinds, data["root"]):
        alpha, beta, gamma = F(A, N), F(B, N), F(K, N * D)
        for extra in (True, False):
            cs = constraints(Ys, k1, k0)
            if extra:
                cs.append((F(2) - F(3, 20), F(0), F(-1), F(-1), F(0)))    # 2 - 3/20 - b1 - a0 >= 0
            V = vertices(cs)
            worst = min(alpha * ev(Ys[k1], a1, b1) + beta * ev(Ys[k0], a0, b0) + gamma - ((a1 + 2 * b1) / 3 + 2 * (a0 + 2 * b0) / 3) / 3
                        for (a1, b1, a0, b0) in V)
            note = "" if extra else "   (informational only: the bound is claimed only under u >= 3/20)"
            print(f"root kind {(k1, k0)}  A={float(alpha):.6f} B={float(beta):.6f} K={float(gamma):+.8f}  with u>=3/20: {extra}"
                  f"  vertices={len(V)}  min slack={float(worst):.3e}{note}")
            if extra:
                ok &= worst >= 0 and alpha >= 0 and beta >= 0
    print("ROOT OK" if ok else "ROOT FAILURE")
    return ok


if __name__ == "__main__":
    if len(sys.argv) > 3 and sys.argv[3] == "root":
        sys.exit(0 if check_root(sys.argv[1]) else 1)
    main()
