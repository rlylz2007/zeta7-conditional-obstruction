# Changelog

## 2026-12-02 — second paper draft
- Added `papers/reflection-census/`:
  *Reflection towers and the p-adic zero set of partial harmonic sums* (draft
  v0.1, 9 pages), with summary data and `verify_numbers.py` (14 checks).
- The paper is independent of the main conditional no-go paper; it proves
  reflection/zero-pairing/tower identities and records a finite census to
  `10^7`. It does not prove (V), (W), or ζ(7) irrationality.
- CI now runs both the main ancillary check and the second-paper check.

## v1.6 (2026-11-11) — citation-only revision of v1.5
- Added/corrected references for the classical endpoint congruence:
  Glaisher (1900/1901), Meštrović (2013), Gy (2019).
- Endpoint interpretation now cites Glaisher's classical congruence and its
  modern restatements; no mathematical claim in the theorem chain changed.
- For p > s+2, p³ | H_(p−1)^(s) iff p divides the numerator of B_(p−s−2);
  for s = 7 the nondegenerate cases are p = 67, 877 (irregular pairs
  (67,58), (877,868)); p = 7 is the degenerate case p ≤ s+2.
- Metadata, PDF, and source package regenerated.

## v1.5 (2026-11-10)
- Added the endpoint interpretation and notation cleanup:
  Eulerian variable q renamed z; D_m(t) renamed \mathcal D_m(t);
  kernel wording unified to "nonnegative integrable kernel".
- 17 pages; verification certificate 24/24; ancillary self-test 14/14.

## v1.4 and earlier
- v1.4: content K ≤ 54; valuation deficit K ≤ 20000; W_s data to 2.6×10⁶;
  corrected metadata, citations, Bernoulli remark withdrawal, and the 24-item
  certificate.
- v1.3 and earlier: corrected collapse identity, real-side monotonicity,
  exact decompositions, Lean certificates; see `docs/` for the audit trail.
