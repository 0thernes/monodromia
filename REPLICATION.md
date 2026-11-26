# Replication Protocol & Verification Log (`REPLICATION.md`)

This document specifies exact clean-clone reproduction commands, tolerances, required toolchains, and a dated verification log (`B43`, `B44`).

## 1. Environment & Toolchain Versions
- **Node.js:** `>= 20.0.0` (tested on `v22` CI and `v25.8.2` local; see `.nvmrc`) — zero npm packages.
- **Python:** `>= 3.11` (tested on `3.13.12`; see `.python-version`) — standard library only.
- **Rust / Cargo:** `>= 1.80` (tested on `1.94.1`) — zero external crates (`native/Cargo.lock`).
- **Lean 4:** `leanprover/lean4:v4.35.0` (pinned in `lean/lean-toolchain` and `lean/lake-manifest.json`) — zero Mathlib.
- **Tectonic (optional for PDF rebuild):** `0.17.0` (`paper/main.tex` -> `dist/Donahue_2026_Monodromia.pdf`).

## 2. Clean-Clone Reproduction Commands

```bash
git clone https://github.com/0thernes/monodromia.git
cd monodromia

# Step 1: Node core theorems (15), properties (2,400), mutants (8/8), golden, HTTP/EIO (7)
npm run verify:all
npm run examples

# Step 2: Safe native Rust tests, differential audit & 512 fuzz cases
cd native && cargo test --release && cargo run --release -- audit && cargo run --release -- fuzz 512 && cd ..

# Step 3: Exact Python Fraction falsifier, SHA-256 manifests & README axiom guard
python scripts/verify_exact.py --check-checksums
python scripts/check_readme_axioms.py

# Step 4: Pre-registered 20-seed confirmatory evaluation & performance benchmarks
npm run stats
npm run bench

# Step 5: Lean 4.35.0 clean build, 98-decl axiom audit & multi-kernel verification
cd lean
lake clean && lake build
lake env lean VerifyAxioms.lean
lake env leanchecker --fresh MonodromiaProofs
lake env leanchecker --fresh PalomarSolution
lake env leanchecker-paranoid --fresh PalomarSolution
# On Ubuntu Linux with bubblewrap:
# lake comparator --config comparator.json --paranoid
cd ..

# Step 6: Zero-warning PDF & standalone arXiv tarball verification
python scripts/package_dist.py
```

## 3. Exact Expected Outcomes & Tolerances
- **Lean 4 (`VerifyAxioms.lean`):** `98` declarations, strictly subset of `[propext, Classical.choice, Quot.sound]`, `0` errors, `0` warnings.
- **Exact Python & Rust Oracles:** Exact `0` discrepancy (`==` on `Fraction`, `i128`, `BigInt`).
- **Node-vs-Rust Floating-Point QR Differential:** Max spectral residual `< 1e-11`.
- **Pre-Registered Stats (`scripts/stats_eval.mjs`):** Exact bit-for-bit match on all 4 hypotheses (`wins = 20/20`, `pRaw = 1.9073486328125e-6`, `pHolm = 7.6294e-6`, `hypothesesConfirmed = 4`).
- **Manuscript (`scripts/package_dist.py`):** `0` LaTeX warnings, `0` overfull/underfull hboxes, `0` undefined refs, standalone arXiv tarball compiles cleanly in a fresh temp directory.

## 4. Dated Replication Log (`B44`)

| Date (UTC) | Version | Runner / Environment | Commands Executed | Result |
|---|---|---|---|---|
| 2026-11-25 | `1.0.0` | Windows 11 x64 · Intel Core Ultra 9 275HX · Node `v25.8.2` · Python `3.13.12` · Rust `1.94.1` · Lean `v4.35.0` · Tectonic `0.17.0` | `npm run verify:all`, `npm run examples`, `cargo test --release`, `verify_exact.py`, `stats_eval.mjs`, `bench.mjs`, `lake build`, `leanchecker-paranoid`, `con-leche --verified`, `con-ron --verified`, `nanoda_bin`, `package_dist.py`, `check_citations.py` | **PASS** (98 Lean decls, 5 local kernels, 6/6 Rust + 512 fuzz, 15/15 Node, 2,400 props, 8/8 mutants killed, 4/4 pre-reg `p_Holm=7.63e-6`, 5/5 bench, 27/27 DOIs, 0 LaTeX warnings) |
| 2026-11-25 | `1.0.0` | GitHub Actions CI (`ubuntu-24.04`, `macos-latest`, `windows-latest`) | Full cross-OS CI matrix + 6-kernel `lake comparator --config comparator.json --paranoid` (bubblewrap) + Tectonic zero-warning PDF & standalone arXiv build + GitHub Pages deploy (`45748483578`) | **PASS** (6/6 Lean kernels + SLSA, Tectonic PDF/arXiv + SLSA, 3/3 OS Node+Python, Rust clippy/512 fuzz, 100.0% Build Standard v1.2.0 `80/80`, Pages live) |
