# AGENTS.md — Canonical Agent Guide for MONODROMIA (`v1.0.0`)

This file is the canonical instruction entry point for AI coding and verification agents operating on **MONODROMIA**. `CLAUDE.md`, `GEMINI.md`, and `.cursor/rules/build-standard.mdc` delegate here.

## 1. Repository Purpose & Identity
- **Project:** MONODROMIA (`v1.0.0`) — Six-pillar non-Hermitian & topological mathematical-physics suite (Hatano–Nelson GBZ, arbitrary-order $\mathrm{EP}_n$ Petermann cancellation, Gerono–Turk's-Head spectral knots & Lucas/Fox–Milnor/$\mathrm{TL}_3$ invariants, non-reciprocal CEPs, $\mathcal{PT}$-symmetric metric collapse, and Plastic-squared dipole scars).
- **Author:** Alexander Stephen Donahue (`Independent Researcher, Spokane, WA, USA`), ORCID `0009-0006-8168-9648`, email `0_0@0thernes.art`, GitHub handle `0thernes`.
- **CRITICAL IDENTITY RULE:** Never claim an LLC or corporate affiliation anywhere in code, docs, citations, or manuscripts (Alexander Stephen Donahue publishes strictly as an Independent Researcher).
- **Licenses:** Code is Apache-2.0 (`LICENSE`); docs/manuscript/figures/data are CC-BY-4.0 (`LICENSE-DOCS`).

## 2. Hard Workflow Rules (Build Standard v1.2.0 R1–R8)
1. **Direct-to-`main` linear history:** Commit and push directly to `main`; never open PRs, never create feature branches unless requested, never add branch protection or PR templates.
2. **No commit/tag signing & no git hooks:** Keep commits and tags plain unsigned git objects; never install `.git/hooks`, Husky, or pre-commit hooks.
3. **Informational CI only:** Keep static linters (`ruff`, `mypy`, `gitleaks`, `audit-repo.sh`) report-only (`continue-on-error: true`).
4. **Zero placeholders:** Never commit unfilled template markers, stub tokens, or fabricated DOIs/numbers/metrics.
5. **Windows PowerShell bracket safety:** When operating under `Z:\[Vibe Coded (AI)]\ANTIGRAVITY\monodromia`, always pass `-LiteralPath` to PowerShell file cmdlets (`Test-Path`, `Get-ChildItem`, `Get-Content`, `Set-Location`, `Copy-Item`).

## 3. Core Architecture & Verification Commands
- **Lean 4.35.0 Formal Suite (`lean/`):** Zero Mathlib, `autoImplicit = false`, 0 `sorry` (except intentional `PalomarChallenge.lean`), 0 `native_decide`, 0 custom axioms.
  - Build: `cd lean && lake build`
  - Axiom audit: `cd lean && lake env lean VerifyAxioms.lean` (must stay strictly within `[propext, Classical.choice, Quot.sound]`, >= 98 decls)
  - External kernels: `lake env leanchecker --fresh PalomarSolution`, `con-leche --verified`, `con-ron --verified`, `nanoda_bin`, and on Linux `lake comparator --config comparator.json --paranoid`.
- **Safe Rust Oracle (`native/`):** `#![forbid(unsafe_code)]`, `#![deny(warnings)]`, pure `std`.
  - Test & fuzz: `cd native && cargo test --release && cargo run --release -- audit && cargo run --release -- fuzz 512`
- **Node.js Core, Server & Tests (`src/`, `server.mjs`, `test/`):** Zero external npm deps.
  - Full suite: `npm run verify:all && npm run examples`
  - Stats & benchmarks: `npm run stats && npm run bench`
  - Static Pages + Blueprint: `npm run pages`
- **Python Exact Falsifier, Figures & Manuscript (`scripts/`, `paper/`, `dist/`):** Python 3.13 stdlib only.
  - Exact oracle & checksums: `python scripts/verify_exact.py --check-checksums`
  - README axiom guard: `python scripts/check_readme_axioms.py`
  - Citation DOI & retraction guard: `python scripts/check_citations.py`
  - Zero-warning PDF + standalone arXiv check: `python scripts/package_dist.py`
  - Build Standard v1.2.0 score: `pwsh scripts/Audit-Repo.ps1 -Path .` (or `bash scripts/audit-repo.sh .`)
- **One-Command Full Reproduction:** `just reproduce`

## 4. Invariant Guards Never to Break
- **PT Metric Sign (`B07`):** The exact intertwining metric for `H_PT = [[i*g, k],[k, -i*g]]` is `eta = [[k, -i*g],[+i*g, k]]` with `EP_2` null vector `(1, -i)`. Never flip the off-diagonal sign.
- **Gerono Discriminant:** `gerono64Delta = -4*(4*e2)^3 - 27*(8*e3)^2`, bounded uniformly by `Re(Delta) <= -783/4 < 0` (`nu(Delta) = 0`).
- **Honest Epistemic Claims:** Always state `0/1,900` full solutions to `0thernes/unsolved-problems-mega-atlas`; separate `kernel-checked`, `exact-rational`, `pre-registered statistical`, and `numerical` tiers explicitly.
