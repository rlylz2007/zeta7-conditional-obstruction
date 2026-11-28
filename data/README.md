# Data subset

This directory contains compressed scan/census data and summary JSONs used in
the paper. It is **not** the full raw dataset; see `DATA_AVAILABILITY.md` at the
repository root.

## Files

| File | Description |
|---|---|
| `v13_s7_w7.csv.gz` | v13 scan, s=7, p ≤ 2.6×10⁶: p, Wsum, Wcount |
| `v13_s5_w7.csv.gz` | v13 scan, s=5, p ≤ 2.6×10⁶ |
| `v13_s7_endpoint_d2.txt.gz` | endpoint valuations d ≥ 2, s=7 |
| `v13_s5_endpoint_d2.txt.gz` | endpoint valuations d ≥ 2, s=5 |
| `v13_s7_internal_d2.txt` | internal double-zero events, s=7 |
| `v13_s5_internal_d2.txt` | internal double-zero events, s=5 |
| `z7_census.csv.gz` | half-interval zero census, p ≤ 2.6×10⁶, s=5/7 |
| `t18r_deficit_highK.json` | DEFICIT/Rlead data, K = 6000…20000 |
| `wsplit_2600_summary.json` | weighted W_s summary to p ≤ 2.6×10⁶ |
| `SHA256SUMS.txt` | SHA-256 of every file here (generated on release) |

## Notes

- CSV files are compressed with gzip; use `gzip -dc` or Python's `gzip`.
- The v13 scans are numerical evidence for (V), not a proof.
- The full 10⁷ per-prime census and the 31 MB per-prime Wsplit table are not in
  this directory; see `DATA_AVAILABILITY.md`.
