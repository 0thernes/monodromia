# Verification & Multi-Kernel Audit Summary (`VERIFICATION.md`)

**MONODROMIA (`v1.0.0`)** enforces defense-in-depth across five independent verification stacks:

1. **Zero-Mathlib Lean 4.35.0 Proof Suite (`lean/`):**
   - `14` sorry-free source modules (`MonodromiaProofs/*.lean`, `Challenge.lean`, `Solution.lean`, `PalomarSolution.lean`, `VerifyAxioms.lean`) plus isolated `PalomarChallenge.lean`.
   - `98` exported declarations audited in [`results/lean_axioms.txt`](results/lean_axioms.txt), strictly within `[propext, Classical.choice, Quot.sound]` (`0` custom axioms, `0` `sorry`, `0` `native_decide`, `0` compiler warnings).
   - `7` concrete non-vacuity witnesses (`NonVacuity.lean`) and `7` false-variant refutations (`AdversarialTests.lean`).
   - Verified locally by `lean`, `leanchecker --fresh`, `leanchecker-paranoid --fresh`, `con-leche --verified` (`3,752` decls), `con-ron --verified` (`3,752` decls), and `nanoda_bin` (`unpermitted_axiom_hard_error: true`), plus sandboxed 6-kernel `lake comparator --config comparator.json --paranoid` (adding `lean4lean` in `bubblewrap`) on Ubuntu Linux CI.
2. **Safe Native Rust Differential Oracle (`native/`):**
   - `#![forbid(unsafe_code)]`, `#![deny(warnings)]`, pure `std` (zero external crates).
   - `6/6` release unit & fuzz tests (`512` deterministic fuzz cases) + differential JSON audit matching Lean and Node bit-for-bit.
3. **Exact Arbitrary-Precision Python Oracle (`scripts/verify_exact.py`):**
   - `33` exact `Fraction` Hatano–Nelson determinants, `44` exact `Fraction` $\mathrm{EP}_n$ Petermann cancellations, exact Gerono half-plane barrier (`-783/4`), Lucas tower & 5-adic check `p=1..20`, CEP/PT exact checks, exhaustive dipole BFS `L=1..14` (`Z(14)=3,794`), nested-comment-safe Lean forbidden-token scan, and SHA-256 manifest verification.
4. **Node.js Core, Property, Mutation, Golden & Security Suite (`test/`):**
   - `test/verify.mjs`: `15/15` theorem, negative-input, Rust differential, and `B07` regression tests.
   - `test/properties.mjs`: `7/7` `prop_check` property & metamorphic suites (`2,400` deterministic trials).
   - `test/mutants.mjs`: `8/8` planted mathematical defects killed (`100.0%`).
   - `test/golden.mjs`: Bit-exact golden snapshot lock (`test/golden/invariants.snapshot.json`).
   - `test/server.mjs`: `7/7` STRIDE HTTP contract, path-traversal, CSP, and disk `EIO` failure-injection tests.
5. **Confirmatory Statistics, Citations & Zero-Warning Manuscript (`scripts/`, `paper/`, `dist/`):**
   - `scripts/stats_eval.mjs`: `4/4` pre-registered hypotheses confirmed across `20` paired seeds (`2^{20}` exact sign-flip permutation, `p_Holm = 7.63e-6`).
   - `scripts/check_citations.py`: `27/27` live Crossref-verified non-retracted DOIs; all `27` cited keys resolve cleanly.
   - `scripts/package_dist.py`: `0` LaTeX warnings/overfull/underfull hboxes; standalone `dist/arxiv_submission.tar.gz` compiles cleanly in a fresh temporary directory.
