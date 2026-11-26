# ADR-0001: Zero-Mathlib Pure Lean 4.35.0 Formal Core

- **Status:** Accepted (2026-11-25)
- **Context:** Large proof libraries (`Mathlib`) expand build times, version-pin fragility, and trusted external-kernel export surfaces (`con-leche`, `con-ron`, `nanoda_bin`, `lean4lean`).
- **Decision:** Build the entire 98-declaration MONODROMIA formal suite directly on Lean 4.35.0 core (`Init`/`Std`) with zero Mathlib dependencies, `autoImplicit = false`, `relaxedAutoImplicit = false`, and strict unused/deprecated linters.
- **Consequences:** Full clean build finishes in under 5 seconds; external checkers (`con-leche --verified`, `con-ron --verified`) verify all transitive declarations in milliseconds (`3,752` in the local run; 3,759 in CI run 45749048047); all theorems use exact cleared-denominator integer, Gaussian-integer, and sparse Laurent-polynomial encodings rather than real-analytic Cauchy integrals.
