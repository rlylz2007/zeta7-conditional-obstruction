# Verification

## Self-contained check (recommended for this repository)

```bash
python verify/verify_ancillary.py
```

Expected: **14/14 checks PASS, 0 FAIL**. It uses only `verify/data/` and the
Lean logs in this directory; no external data, no Lean installation required.

The 14 checks cover:

1. the 41,537-prime census;
2. the (V) numerical range;
3–4. the identity W_s = 2 + 2Z + F + D + N for s = 5, 7;
5–6. weighted averages and ψ < 1.9;
7. the deep-scan W7 cross-check;
8. the s=7 anomaly set;
9. the s=5 midpoint-zero event;
10–12. Lean axiom audits (only `propext`, `Classical.choice`, `Quot.sound`);
13. high-K Rlead monotonicity;
14. the extended W_s data to p ≤ 2.6×10⁶.

## Full 24-check certificate

The authors' full 24-check certificate (`verify_all.py`) is not included here:
it depends on the complete workspace data (including the 31 MB per-prime Wsplit
table and full v13/census files). Its successful result is recorded in the paper
and in `docs/FINAL_v15_AND_SIX_INPUTS_2026-11-10.md`; the full data archive is
described in `DATA_AVAILABILITY.md`.
