# ADR-0002: Flat Float64Array Householder–Hessenberg QR Solver

- **Status:** Accepted (2026-11-25)
- **Context:** The initial complex QR eigensolver allocated `{re, im}` heap objects inside the $O(N^3)$ Householder and Givens inner loops, taking `18.78 ms` median for $N=24$ Hatano–Nelson chains (violating our `15.0 ms` real-time observatory budget).
- **Decision:** Rewrite `complexEigenvalues` in `src/engine/monodromia-core.js` using flat contiguous `Float64Array` real/imaginary buffers while keeping the exact public `Array<Array<{re, im}>>` API unchanged.
- **Consequences:** Median $N=24$ Hatano–Nelson QR latency dropped **29x** (`18.78 ms -> 0.641 ms`) with zero external dependencies and identical `< 1e-12` numerical precision across all 15 tests and 2,400 property checks.
