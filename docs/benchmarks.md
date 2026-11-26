# Performance Benchmarks & Budgets (`docs/benchmarks.md`)

All interactive observatory kernels are benchmarked deterministically by [`scripts/bench.mjs`](../scripts/bench.mjs) and recorded in [`results/perf-benchmarks.json`](../results/perf-benchmarks.json) (`A37`, `B26`, `B27`).

## Reference Hardware & Runtime
- **CPU:** Intel(R) Core(TM) Ultra 9 275HX (24 logical cores)
- **OS / Arch:** Windows 11 x64 (`win32`, `x64`)
- **Node.js:** `v25.8.2` (zero external packages)

## Hard Latency Budgets (`v1.0.0`)

| Kernel | Runs | Median (ms) | p95 (ms) | Budget (ms) | Status |
|---|---:|---:|---:|---:|---|
| Hatano–Nelson $N=24$ QR spectrum | 20 | `0.641` | `24.599` | `15.0` | **PASS** |
| Gerono $4_1$ braid word trace (360 steps) | 30 | `2.082` | `4.128` | `5.0` | **PASS** |
| Gerono $4_1$ finite OBC bipolar chain ($24\times 24$) | 10 | `23.898` | `38.992` | `30.0` | **PASS** |
| 2D Anti-Newtonian Chase PDE step ($48\times 48$) | 60 | `0.083` | `0.218` | `5.0` | **PASS** |
| Dipole chain exact Krylov BFS ($L=10$, $1{,}024$ states) | 30 | `0.055` | `0.459` | `10.0` | **PASS** |

## Honest Caveats & Performance Tracking (`B27`)
- **Optimization history:** Switching `complexEigenvalues` from `{re, im}` objects to flat `Float64Array` buffers cut the $N=24$ Hatano–Nelson median solve from `18.78 ms` to `0.641 ms` (`29x` speedup, ADR-0002).
- **JIT Warm-Up Variance:** On short bursts (`20` runs), V8 tier-up causes occasional p95 tail spikes (e.g., `24.599 ms` p95 vs `0.641 ms` median on $N=24$ QR).
- **Scaling Ceiling:** Dense non-Hermitian QR scales as $O(N^3)$; interactive OBC solves are intentionally bounded to $N \le 32$ both for frame-rate stability and because IEEE-754 double precision breaks Hatano–Nelson OBC reality around $N \approx 53$ at $t_R/t_L = 2$ (Theorem 2.1).
- **CI Tracking:** Benchmarks re-run report-only on Ubuntu Linux CI on every push to `main`.
