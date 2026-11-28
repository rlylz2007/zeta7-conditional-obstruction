# Reproducing the checks

## 1. Self-contained repository check (recommended)

```bash
python verify/verify_ancillary.py
```

Expected: `14/14 checks PASS, 0 FAIL`.

This uses only `verify/verify_ancillary.py`, `verify/data/*.gz`, and the Lean
logs in `verify/`. No external data or Lean installation is needed.

## 2. Build the paper

Install a TeX distribution (or [Tectonic](https://tectonic-typesetting.github.io/)):

```bash
cd paper
tectonic -X compile main.tex
```

The source is a single file (`main.tex`), with no figures and no BibTeX. The
compiled reference PDF is 17 pages.

## 3. Lean certificates

The Lean sources and their `#print axioms` logs are in `lean/`. Rebuilding
requires Lean 4.34.0-rc2 and the matching Mathlib revision. See
`lean/README.md`.

## 4. Full datasets and the 24-check certificate

The full raw scans and the per-prime Wsplit table are not stored in Git (see
`DATA_AVAILABILITY.md`). The authors' full 24-check certificate was run in the
complete workspace; its result is recorded in `RELEASE_NOTES.md` and the
documentation. For the public repository, the self-contained 14-check script is
the reproducible entry point.

## 5. Numerical claim boundaries

- The scans verify (V) only numerically for the stated ranges.
- The weighted averages are numerical evidence for (W).
- The endpoint part of (V) has a classical Bernoulli/irregular-pair
  interpretation (Glaisher; Meštrović 2013; Gy 2019); this does not prove (V).
- Nothing here proves ζ(7) irrational.
