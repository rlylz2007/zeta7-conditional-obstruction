# Reflection towers and the p-adic zero set of partial harmonic sums

Draft v0.1, 2 December 2026. Author: Zhenqi Liu.

This is a **second, self-contained paper** extracted from the project workspace.
It is independent of the conditional no-go paper
(`paper/main.tex`, v1.6) and does **not** prove (V), (W), or the irrationality
of ζ(7).

## Contents

- `main.tex` — LaTeX source.
- `main.pdf` — compiled draft (9 pages).

## Main results

1. **Reflection identity.** For odd `s ≥ 3`, `p > s + 2`, `0 ≤ M ≤ p−1`,
   `r ≥ 1`,
   `H_{p−1−M}^{(s)} ≡ H_{p−1}^{(s)} + Σ_{j=0}^{r−1} C(s+j−1,j) p^j H_M^{(s+j)} mod p^r`.
2. **Zero pairing and double-zero criterion.** Zeros of `H_M^{(s)}` mod p are
   paired by `M ↦ p−1−M`; hence `$\mathcal B_s = 1 + F_s + 2Z_s$`. If `p² | H_M^{(s)}`,
   then its mirror is a double zero iff `p | H_M^{(s+1)}`; otherwise the
   mirror has valuation exactly 1.
3. **Reflection tower.** The higher reflection levels give nested conditions
   `Φ_r(M) ≡ 0 mod p^r` equivalent to `v_p(H_{p−1−M}^{(s)}) ≥ r`.
4. **Census to 10^7.** For s=7, the internal double-zero set is
   `{(208121, 35897)}`, the endpoint `v=3` cases are `67, 877` (plus the
   degenerate `p=7`), and `F_7 ≡ 0`; hence
   `W_7(p) = 2 + 2Z_7(p) + 1_{p∈{67,877}} + 1_{p=208121}` for `p ≥ 11`.
   The weighted averages `W̄_7^w(K)` are computed exactly for `K ≤ 2×10^7`
   (maximum 3.0103).
   For s=5, the internal double zeros to `2.6×10^6` are `(37,6)`, `(93739,86322)`;
   `F_5` is supported at `{37}` to `10^7`; marginal statistics are recorded.

## Evidence levels

- The reflection identity, zero pairing, double-zero criterion and tower are
  proved in the paper (`[strict]`).
- The census statements are finite computations (`[numerical]`); they are
  reproducible from the archived data but are not proofs of (V)/(W).
- The paper corrects an over-strong explicit constant in an earlier internal
  note (M3, Lemma B): the correct small-M bound sums with denominator
  `log(2M)` and gives `O(X²/log X)`; see Appendix A.

## Verification

```bash
python papers/reflection-census/verify_numbers.py
```

Expected: **14/14 checks PASS**. This checks the Wbar table, the D7/N7/F7
supports, the small-prime W7 values, the s=5 summary statistics, and the
reflection identities (p <= 200).

## Relation to the companion paper

The decomposition `W_s = 2 + 2Z_s + F_s + D_s + N_s` and the weighted averages
appear in the companion conditional no-go paper. This paper isolates the
p-adic zero structure and the census; it does not use the conditional inputs
(V)/(W)/(A0′)/(A″)/(H1⁺)/(CD).

## Data / reproducibility

The computations use the scanners and data recorded in the project workspace:

- `vscan13` (mod p³, s=5/7, p ≤ 2.6×10^6);
- `vscan_z7` (zero census, p ≤ 10^7);
- internal double-zero scans for s=7 to 10^7;
- `W_full_1e7_wbar_2026-11-18.json` for the weighted table.

The public companion repository contains the scanner sources and a compressed
data subset; the full census is available from the author on request.

## Status

Draft, not peer-reviewed. No claim of ζ(7) irrationality. Corrections and
comments welcome.
