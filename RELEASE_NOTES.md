# Release notes — v1.6 (11 November 2026)

This is the public reproducibility release accompanying the preprint:

> Zhenqi Liu, *A conditional obstruction to the Hankel–Gram approach to ζ(7)*, v1.6, 2026.

## Verification status

- Paper: 17 pages, compiled locally with Tectonic 0.15.0; no unresolved references.
- Self-contained repository check: **14/14 PASS** (`python verify/verify_ancillary.py`).
- Full authors' certificate: **24/24 PASS** in the authors' workspace (requires full data; see `DATA_AVAILABILITY.md`).
- Lean logs: axioms only `propext`, `Classical.choice`, `Quot.sound` (or fewer); no `sorry`.

## Artifact hashes

- `paper/main.tex`: `079b1664cbc29156a32e5a80ded2a2e49ad8d06897e7d384df49e10cfe1a8afb`
- `paper/main.pdf`: `7afa28c5f5c8000c3a14fd3077f4521adac029b27700ca407cf1637f1068b716`

## Scope

This release does **not** prove ζ(7) irrational. The no-go theorem is conditional on six explicitly stated inputs; the numerical data are evidence, not proofs of (V)/(W).

