# Acknowledgments and disclosure

This repository is a research preprint and reproducibility package. It is not a
proof that ζ(7) is irrational.

## AI assistance

Parts of the research workflow used large language model assistants for
literature search, drafting, code generation, proofreading, and independent
audits. External AI outputs (including reports produced by other assistants)
were treated as leads, not as evidence or authority. The mathematical claims and
numerical values included in the paper and in `verify/` were independently
checked with exact rational/modular computation where applicable; the remaining
open inputs are explicitly marked as such.

AI assistants are not authors. Any errors are the author's responsibility.

## Independent computation and data

Some cross-checks used data or independent computations from an external AI
assistant; these are cited only as independent numerical evidence, not as
mathematical proof. The full provenance (including file hashes) is described in
`DATA_AVAILABILITY.md` and in the audit notes under `docs/`.

## Software and libraries

The verification scripts use only the Python standard library. The paper was
typeset with LaTeX/Tectonic and standard packages. The Lean certificates use
Lean 4 and Mathlib; exact versions are recorded in the Lean files/logs and the
paper's appendix.

## Literature

The paper relies on published results of Altuntaş, Glaisher, Gy, Meštrović,
Vandiver, Kellner, and others; all citations are in `paper/main.tex`. The
endpoint interpretation is classical and is not claimed as new.
