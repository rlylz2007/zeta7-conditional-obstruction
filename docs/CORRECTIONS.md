# Corrections and known errata

This file records the corrections applied to the public preprint and points to
remaining limitations. It is not a complete history; see `CHANGELOG.md`.

## v1.6 (11 November 2026) — citation-only revision

- Added/corrected references for the classical endpoint congruence:
  Glaisher (1900/1901), Meštrović (2013), Gy (2019).
- Endpoint statement (paper §6.2): for p > s+2 and odd s,
  `p^3 | H_(p-1)^(s)` iff p divides the numerator of `B_(p-s-2)`.
  For s = 7 the nondegenerate cases are p = 67, 877; p = 7 is degenerate.
- No theorem, hypothesis, or numerical table changed.

## v1.5 (10 November 2026)

- Added the endpoint interpretation and its literature citation.
- Notation cleanup:
  - Eulerian variable `q` renamed `z` (the family parameter q=6 keeps its name);
  - product `D_m(t)` renamed `\mathcal D_m(t)`;
  - "admissible positive kernel" unified to "nonnegative integrable kernel".
- Metadata, PDF, and source package regenerated.

## v1.4 and earlier corrections (summary)

- **Corrected collapse identity**: the identity used in earlier work omitted
  factors `κ_j = A_0(-j^2)` and shifts `δ_j`; the corrected identity is
  Theorem 3.1, with an exact counterexample for (K,s)=(6,5).
- **Real-side monotonicity**: `U_7 ≥ U_5` for every K and every nonnegative
  integrable kernel.
- **Exact decompositions**: DEFICIT identity, exact argmin-gap decomposition,
  `W_s = 2 + 2Z + F + D + N`, and the exchange identity.
- **Bernoulli-numerator remark**: an earlier conjecture was withdrawn after
  the Adams–Voronoi theorem showed it was vacuous; replaced by a remark.
- **Metadata/citations**: stale abstract numbers, bibliographic entries, and
  page/check counts were corrected in v1.4.
- **Numerical ranges**: content K ≤ 54, valuation deficit K ≤ 20000, W_s data
  to p ≤ 2.6×10⁶; the 10⁷ census is aggregate-only.

## Known limitations (not errata; open)

1. (V), (W), (A0′), (A″), (H1⁺), (CD) are not proved; the no-go theorem is
   conditional.
2. The endpoint part of (V) is a near-Wolstenholme / irregular-pair sparsity
   question; the fixed-offset sparse set is not known to be infinite or
   provably sparse.
3. Some notation (e.g. Δ0) is only minimally unified; a journal version may
   further normalize it.
4. The Altuntaş constants were not verified verbatim against the published
   paper; only the `O(p^{2/3+ε})` consequence is used.
5. The 10⁷ census per-prime data are not in the repository; only an aggregate
   table is available.
6. The paper has not been peer-reviewed; the arXiv math.NT endorsement is
   still required.
