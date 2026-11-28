# Paper

`main.tex` — LaTeX source, v1.6 (11 November 2026).  
`main.pdf` — compiled preprint, 17 pages.

## Build

```bash
tectonic -X compile main.tex
```

or with a standard TeX Live installation:

```bash
pdflatex main.tex
pdflatex main.tex
```

The file is self-contained (no BibTeX, no figures).

## Claim boundaries

- The paper **does not prove** that ζ(7) is irrational.
- The no-go theorem is **conditional** on six explicitly stated inputs and
  quantifies over a fixed Fauzan-type sequence.
- Numerical tables are evidence, not proofs of (V)/(W). The endpoint part of
  (V) has a classical Bernoulli/irregular-pair interpretation (Glaisher;
  Meštrović 2013; Gy 2019), but this does not prove (V).

See the top-level `README.md` and `docs/CORRECTIONS.md` for details.
