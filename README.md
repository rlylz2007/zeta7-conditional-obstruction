# A conditional obstruction to the Hankel–Gram approach to ζ(7)

**Status:** research preprint, v1.6 (11 November 2026).  
**Important:** this repository does **not** prove that ζ(7) is irrational, and it does **not** claim that all possible approaches fail. The main theorem is a **conditional no-go** for one fixed Fauzan-type sequence, under six explicitly stated arithmetic inputs.

## What the paper does

The paper studies the Fauzan–Hankel–Gram construction, a Hankel-determinant method proposed as an approach to the irrationality of ζ(5) and, by extension, of ζ(7).

Unconditional results:

1. the determinant identity used in earlier work is **false** for the actual q=6 family; the paper gives the corrected identity (κ_j and δ_j terms) and an exact counterexample;
2. the real-side term is monotone: U₇ ≥ U₅ for every K and every nonnegative integrable kernel;
3. exact decompositions (DEFICIT, argmin-gap, W_s = 2+2Z+F+D+N, exchange identity) and Lean 4 certificates for the valuation identities.

Conditional result:

* for the fixed Fauzan-type sequence (N,q)=(3,6), if the six inputs (V), (W), (A0′), (A″), (H1⁺), (CD) hold (with c_A > β), then liminf B₇ > 0; hence no integer-normalized Gram determinant of this sequence can be exponentially small at ζ(7).

Numerically, content is computed for K ≤ 54, valuation deficit for K ≤ 20000, weighted averages over 41,537 primes, a zero-count census to 10⁷ (aggregate), and W_s data to 2.6×10⁶. These are numerical inputs/evidence, **not** proofs of (V) or (W).

## Repository layout

| Path | Contents |
|---|---|
| `paper/` | LaTeX source and compiled PDF of v1.6 |
| `lean/` | Lean 4 sources and logs for the formal certificates (rebuild notes in `lean/README.md`) |
| `verify/` | Self-contained `verify_ancillary.py` (14 checks) + compressed data |
| `data/` | Compressed scan/census data and summary JSONs (full datasets are not stored here) |
| `scanners/` | C sources for the valuation scanners (`vscan13`, `vscan_z7`, `vscan14`) |
| `docs/` | Research reports, audits, corrections, and plans (Markdown) |

## Quick verification

```bash
python verify/verify_ancillary.py
```

Expected output: **14/14 checks PASS, 0 FAIL**. This check needs only the files in this repository (no external data, no Lean installation).

## Build the paper

Requires a TeX distribution with the standard packages `amsmath`, `amsthm`, `booktabs`, `hyperref`, `mathtools`, `enumitem`, `microtype`, `lmodern`. With [Tectonic](https://tectonic-typesetting.github.io/):

```bash
cd paper
tectonic -X compile main.tex
```

## Full data and reproducibility

The complete raw scans, the 31 MB per-prime Wsplit table, and intermediate logs are **not** stored in Git. See [`DATA_AVAILABILITY.md`](DATA_AVAILABILITY.md) for sizes, hashes, generation commands, and the intended Zenodo record.

The full 24-check certificate was run in the authors' workspace; its result is recorded in the paper and in `docs/FINAL_v15_AND_SIX_INPUTS_2026-11-10.md`. The full dataset needed for that check is not stored in Git (see `DATA_AVAILABILITY.md`). Inside this repository, use the self-contained `verify_ancillary.py`.

## Known open inputs

* **(V)** pointwise `v_p(H_M^(s)) ≤ 6` for all 1 ≤ M < p: numerical evidence to p ≤ 2.6×10⁶ (max = 3), no proof.
* **(W)** weighted zero-count average `W̄₇^w ≤ 3.9`: numerical evidence ≈ 3.0, no proof.
* **(A0′), (A″)**: numerical/partial; **(H1⁺)**: external (Fauzan ζ(5) preprint); **(CD)**: reduced to the other inputs.

The endpoint part of (V) has a classical Bernoulli interpretation: for p > s+2, p³ | H_(p−1)^(s) iff p divides the numerator of B_(p−s−2) (Glaisher; Meštrović 2013; Gy 2019). This does not prove (V).

## Corrections / version history

See [`CHANGELOG.md`](CHANGELOG.md) and [`docs/CORRECTIONS.md`](docs/CORRECTIONS.md). v1.6 is a citation-only revision of v1.5; v1.5 added the endpoint interpretation and notation cleanup.

## Citation

If you use this material, please cite the preprint (see [`CITATION.cff`](CITATION.cff)):

> Zhenqi Liu, *A conditional obstruction to the Hankel–Gram approach to ζ(7)*, preprint v1.6, 2026.

## License

* Code (`verify/`, `scanners/`, scripts): MIT — see [`LICENSE`](LICENSE).
* Paper, data, and documentation: CC BY 4.0 — see [`LICENSE-PAPER.md`](LICENSE-PAPER.md).

## AI-assistance disclosure

Parts of the research workflow used large language model assistants for literature search, drafting, and independent audits. All mathematical statements and numerical claims included here were independently checked with exact or modular computation where applicable; external AI outputs are treated as leads, not evidence. See [`ACKNOWLEDGMENTS.md`](ACKNOWLEDGMENTS.md).

## Contact

Zhenqi Liu, Beijing University of Chemical Technology — `liuzq2706@gmail.com`.
