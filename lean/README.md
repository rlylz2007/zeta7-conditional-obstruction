# Lean 4 certificates

This directory contains the Lean 4 sources and logs for the formal certificates
used in the paper:

| File | Contents |
|---|---|
| `Deficit.lean` | valuation/deficit identities (14 audited declarations) |
| `T13_Collapse.lean` | corrected collapse identity (10 audited declarations) |
| `Collapse_K6_s5.lean` | concrete instance (K=6, s=5) |
| `*.log` | `#print axioms` output; only `propext`, `Classical.choice`, `Quot.sound` (or fewer) should appear |

The files were checked with Lean 4.34.0-rc2 and the Mathlib revision recorded in
the authors' workspace. To rebuild, place these files in a Lean 4 + Mathlib
project and run `lake env lean <file>.lean`; the authors' Windows-specific build
scripts are not included because they contain local toolchain paths.

The logs are evidence of a successful check, not a substitute for rebuilding in
your own environment.
