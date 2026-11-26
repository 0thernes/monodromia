# Execution & Verification Run Log (`docs/run-log.md`)

Append-only chronological record of local verification runs, defect discoveries, and CI audits (`B40`).

| Timestamp (UTC) | Stage | Command / Action | Outcome | Notes |
|---|---|---|---|---|
| 2026-11-25T23:10Z | Pillar V Lean audit | `lake build` on initial `PTSymmetryMetric.lean` | **CAUGHT BUG** | Lean kernel rejected `[[k, +i*g],[-i*g, k]]`; fixed to `[[k, -i*g],[+i*g, k]]`, added regression `B07` & mutant `M7` |
| 2026-11-25T23:25Z | Pillar III Lean audit | `lake build` on initial `SpectralKnots.lean` | **CAUGHT BUG** | Lean kernel caught missing factor `4` in `gerono64Delta`; fixed to `-4*(4*e2)^3 - 27*(8*e3)^2` |
| 2026-11-25T23:55Z | Multi-kernel Lean audit | `lake build`, `VerifyAxioms.lean`, `leanchecker --fresh`, `leanchecker-paranoid --fresh`, `con-leche --verified`, `con-ron --verified`, `nanoda_bin` | **PASS** | `18/18` Lake jobs, `0` warnings, `98` decls strictly in `[propext, Classical.choice, Quot.sound]`, `3,752` decls verified by `con-leche`/`con-ron` |
| 2026-11-26T00:40Z | Native Rust engine | `cargo test --release && cargo run --release -- audit` | **PASS** | `6/6` tests + `512` fuzz cases, `#![forbid(unsafe_code)]`, bit-exact parity with Lean/Node |
| 2026-11-26T01:30Z | Node verification suite | `npm run verify:all && npm run examples` | **PASS** | `15/15` verify, `7/7` prop_check (`2,400` trials), `8/8` mutants killed, golden PASS, `7/7` STRIDE/EIO server tests |
| 2026-11-26T02:20Z | Benchmark optimization | `npm run bench` (before/after flat `Float64Array` QR) | **IMPROVED -> PASS** | Hatano–Nelson `N=24` QR median dropped `18.78 ms -> 0.641 ms` (`29x`); `5/5` within budget |
| 2026-11-26T02:35Z | Pre-registered stats & exact Python | `npm run stats && python scripts/verify_exact.py` | **PASS** | `4/4` hypotheses confirmed (`20/20` wins, `p_Holm = 7.63e-6`); `33` HN + `44` EP + `L=1..14` dipole exact PASS |
| 2026-11-26T02:45Z | Live Crossref citation audit | `python scripts/check_citations.py` | **CAUGHT & FIXED -> PASS** | Caught wrong author/title on `10.1038/s41467-021-25626-z`, `vuong2025`, `stoimenow2018`, `chbili2024`; fixed & verified `27/27 PASS` |
| 2026-11-26T03:05Z | Visual PDF & figure audit | `read_file` on all 16 pages of `dist/Donahue_2026_Monodromia.pdf` | **CAUGHT & FIXED -> PASS** | Caught legend/curve overlaps, caption/panel mismatches, en-dash CLI flags, and Eq. (2.1)/(4.1) statement-fidelity slips; fixed & recompiled with `0` LaTeX warnings and verified standalone `arxiv_submission.tar.gz` |
