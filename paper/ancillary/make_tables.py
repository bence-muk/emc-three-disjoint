#!/usr/bin/env python3
"""Generate the LaTeX tables of Appendix A from the certificate files. The only hand-entered data are the indices of the marked rows
(the bounds used in Facts seg and diag), which agree with runD and runEq in the Lean certificates."""
import json
from fractions import Fraction as F

def sgn(s):
    """Typeset a leading minus sign as a mathematical minus."""
    s = str(s)
    return "$-$" + s[1:] if s.startswith("-") else s

def dec(x, d=6):
    return sgn(f"{float(x):.{d}f}")

def bounds_table(cert, N, D, marked, label, caption, Ysym="Y"):
    d = json.load(open(cert))
    b = d["bounds"]
    if isinstance(b, dict):
        b = [b[str(i)] for i in range(5)]
    kinds = ["(0,0)", "(0,1)", "(0,2)", "(1,0)", "(2,0)"]
    out = [r"\begin{table}[ht]", r"\centering\footnotesize", r"\begin{tabular}{@{}cc rrr rrr@{}}", r"\toprule",
           r"kind & plane & $A'$ & $B'$ & $K'$ & $\alpha = A'/\mathsf N$ & $\beta = B'/\mathsf N$ & $\gamma = K'/(\mathsf N \mathsf D)$ \\", r"\midrule"]
    for i, lst in enumerate(b):
        for idx, (j, A, B, K) in enumerate(lst):
            star = r"$^{*}$" if marked.get(i) == idx else ""
            out.append(f"$\\kappa_{i}$ {kinds[i]} & ${Ysym}_{j}$ & {sgn(A)} & {sgn(B)} & {sgn(K)} & {dec(F(A,N))}{star} & {dec(F(B,N))} & {dec(F(K,N*D),8)} \\\\")
        if i < 4:
            out.append(r"\addlinespace[2pt]")
    out += [r"\bottomrule", r"\end{tabular}", f"\\caption{{{caption}}}", f"\\label{{{label}}}", r"\end{table}"]
    return "\n".join(out)

def root_table(cert, N, D):
    d = json.load(open(cert))
    kinds = ["(0,0)", "(0,1)", "(0,2)", "(1,0)", "(2,0)"]
    out = [r"\begin{table}[ht]", r"\centering\footnotesize", r"\begin{tabular}{@{}c rrr rrr@{}}", r"\toprule",
           r"kind & $A'$ & $B'$ & $K'$ & $A = A'/\mathsf N$ & $B = B'/\mathsf N$ & $K = K'/(\mathsf N\mathsf D)$ \\", r"\midrule"]
    for i, (A, B, K) in enumerate(d["root"]):
        out.append(f"$\\kappa_{i}$ {kinds[i]} & {sgn(A)} & {sgn(B)} & {sgn(K)} & {dec(F(A,N))} & {dec(F(B,N))} & {dec(F(K,N*D),8)} \\\\")
    out += [r"\bottomrule", r"\end{tabular}",
            r"\caption{The root bounds of Lemma~\ref{lem:rootbounds} ($\mathsf N = 300000$, $\mathsf D = 3\cdot 10^6$).}",
            r"\label{tab:root}", r"\end{table}"]
    return "\n".join(out)

def phi_table(cert, label, caption):
    d = json.load(open(cert)); T = d["table"]
    out = [r"\begin{table}[p]", r"\centering\tiny", r"\setlength{\tabcolsep}{1.6pt}", r"\resizebox{\textwidth}{!}{%",
           r"\begin{tabular}{@{}r" + "r" * 21 + "@{}}", r"\toprule",
           r"$a$ & \multicolumn{21}{l}{$T_{a,k}$ for $k = \min(a+4,24), \dots, 24$} \\", r"\midrule"]
    for a in range(25):
        lo = min(a + 4, 24)
        row = [str(T[a][k]) for k in range(lo, 25)]
        row += [""] * (21 - len(row))
        out.append(f"{a} & " + " & ".join(row) + r" \\")
    out += [r"\bottomrule", r"\end{tabular}}", f"\\caption{{{caption}}}", f"\\label{{{label}}}", r"\end{table}"]
    return "\n".join(out)

def end_tables(cert):
    d = json.load(open(cert))
    out = [r"\begin{table}[ht]", r"\centering\footnotesize", r"\begin{tabular}{@{}c c c c@{}}", r"\toprule",
           r"slab & $\rho \in$ & $k$ & $1000\,\nu(\rho)$ \\", r"\midrule"]
    for i, ((r0, r1), K, (n0, n1, n2)) in enumerate(zip(d["R"], d["K"], d["NU"])):
        nu = "0" if (n0, n1, n2) == (0, 0, 0) else f"${n0} {'+' if n1 >= 0 else '-'} {abs(n1)}\\rho {'+' if n2 >= 0 else '-'} {abs(n2)}\\rho^2$"
        out.append(f"{i} & $[{F(r0,20)}, {F(r1,20)}]$ & ${F(K,1000)}$ & {nu} \\\\".replace("$[0, ", "$[0, "))
    out += [r"\bottomrule", r"\end{tabular}",
            r"\caption{The slabs of the certificate for (E2): $k$ and $\nu(\rho)$ in~\eqref{eq:good}.}", r"\label{tab:E2}", r"\end{table}"]
    t1 = "\n".join(out)
    Z = d["Z"]; X = d["X"]
    t2 = [r"\begin{table}[ht]", r"\centering\scriptsize", r"\setlength{\tabcolsep}{2pt}", r"\begin{tabular}{@{}l" + "r" * 13 + "@{}}", r"\toprule",
          r"$i$ & " + " & ".join(str(i) for i in range(13)) + r" \\", r"\midrule",
          r"$Z_i$ & " + " & ".join(sgn(z) for z in Z[:13]) + r" \\", r"$X_i$ & " + " & ".join(sgn(x) for x in X[:13]) + r" \\", r"\midrule",
          r"$i$ & " + " & ".join(str(i) for i in range(13, 25)) + r" & \\", r"\midrule",
          r"$Z_i$ & " + " & ".join(sgn(z) for z in Z[13:]) + r" & \\", r"$X_i$ & " + " & ".join(sgn(x) for x in X[13:]) + r" & \\",
          r"\bottomrule", r"\end{tabular}", r"\caption{The tables for (E0) and (E3).}", r"\label{tab:ZX}", r"\end{table}"]
    return t1 + "\n\n" + "\n".join(t2)

parts = []
parts.append(bounds_table("cert_main.json", 76800000, 9000000, {1: 1, 2: 1, 3: 0, 4: 0}, "tab:bounds",
    r"One-step bounds for the main potential $(G,Y)$: the list $\mathcal B_i$ of the kind $\kappa_i$ consists of the triples $(\alpha,\beta,\gamma)$ in its rows "
    r"($\mathsf N = 76800000$, $\mathsf D = 9\cdot 10^6$). The column `plane' names the plane $Y_i$ of the parent that the row bounds. Marked rows ($^*$) are the bounds of Facts~\ref{fact:seg} and~\ref{fact:diag}."))
parts.append(bounds_table("cert_gapped.json", 300000, 3000000, {1: 1, 2: 4, 3: 1, 4: 1}, "tab:hbounds",
    r"One-step bounds for the gapped potential $(\widehat G,\widehat Y)$ ($\mathsf N = 300000$, $\mathsf D = 3\cdot 10^6$). Marked rows ($^*$) are the bounds of Fact~\ref{fact:seg}.", Ysym=r"\widehat Y"))
parts.append(root_table("cert_gapped.json", 300000, 3000000))
parts.append(end_tables("cert_end.json"))
parts.append(phi_table("cert_main.json", "tab:phi",
    r"The table $T_{a,k}$ of the main potential, row $a$, columns $k = \min(a+4,24), \dots, 24$; $T_{a,k} = 2^{18}(\varphi_T + 2)$."))
parts.append(phi_table("cert_gapped.json", "tab:hphi", r"The table $T_{a,k}$ of the gapped potential (same layout)."))
open("../appA_tables.tex", "w").write("\n\n".join(parts) + "\n")
print("written")
