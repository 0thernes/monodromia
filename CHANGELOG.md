# Changelog

All notable changes to **MONODROMIA** are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-11-25

### Added
- **Zero-Mathlib Lean 4.35.0 Formal Suite (`lean/`):** 98 audited declarations strictly within `[propext, Classical.choice, Quot.sound]` across all 6 pillars (`HatanoNelsonGBZ`, `ExceptionalPoints`, `SpectralKnots`, `NonReciprocalCEP`, `PTSymmetryMetric`, `DipoleScars`), `NonVacuity` (7 witnesses), `AdversarialTests` (7 false-variant refutations), and Palomar isolated `Spec`/`Challenge`/`Solution` contracts verified across `lean`, `leanchecker`, `leanchecker-paranoid`, `con-leche --verified`, `con-ron --verified`, `nanoda_bin`, and sandboxed 6-kernel `lake comparator --paranoid`.
- **Safe Native Rust Oracle (`native/`):** `#![forbid(unsafe_code)]`, `#![deny(warnings)]`, zero external crates, 6 release tests including 512 deterministic fuzz cases and differential CLI (`audit`, `fuzz`).
- **Zero-Dependency Node.js Engine & Hardened Server (`src/engine/monodromia-core.js`, `server.mjs`):** Flat-`Float64Array` Householder--Hessenberg Wilkinson-shifted QR solver (29x speedup), STRIDE-hardened HTTP server with CSP, traversal jail, loopback default, and `/healthz`.
- **Live 3D WebGL2 + 48 kHz AudioWorklet Observatory & Lean Blueprint (`src/web/`, `scripts/build_pages.mjs`):** Interactive 6-pillar spectral knot / EP / GBZ / Chase PDE / PT / Dipole observatory plus static Lean 4 dependency graph at `/blueprint/`.
- **Verification & Statistical Suite (`test/`, `scripts/`):** 15 core theorem + differential tests, 7 property/metamorphic suites (2,400 checks), 8/8 killed planted mutants, golden snapshot lock, 7 HTTP contract + EIO failure-injection tests, exact Python `Fraction` falsifier, pre-registered 20-seed exact $2^{20}$ permutation confirmatory study (`4/4` confirmed, `p_Holm = 7.63e-6`), and hardware-tagged performance benchmarks (`5/5` within budget).
- **Publication Manuscript & Standalone arXiv Package (`paper/`, `dist/`):** 16-page zero-warning PDF (`dist/Donahue_2026_Monodromia.pdf`), 5 pure-Python vector PDF figures, 27 live Crossref-verified non-retracted DOIs, and verified standalone `dist/arxiv_submission.tar.gz`.

### Fixed
- **PT-Symmetric Metric Off-Diagonal Sign (`B07`):** Lean 4 kernel rejected initial `[[k, +i*g],[-i*g, k]]`; corrected to exact intertwining metric `eta = [[k, -i*g],[+i*g, k]]` with `EP_2` null vector `(1, -i)` across Lean, Rust, and Node, locked by regression test `B07` and planted mutant `M7`.
- **Gerono Discriminant Cleared-Denominator Factor:** Lean kernel caught missing factor of 4 in `-4*(4*e2)^3 - 27*(8*e3)^2`; corrected and verified via `gerono_exact_discriminant_poly`.
- **QR Inner-Loop Object Allocation Bottleneck:** Replaced `{re, im}` objects with flat `Float64Array` buffers, cutting $N=24$ Hatano--Nelson median QR time from `18.78 ms` to `0.641 ms` (`29x` speedup).
