# Contributing to MONODROMIA (`CONTRIBUTING.md`)

Thank you for your interest in auditing, falsifying, or extending **MONODROMIA**.

## Solo-Maintainer Workflow
This repository uses a clean, linear direct-to-`main` workflow for releases and maintenance. Community feedback, counterexamples, mathematical errata, and reproduction reports are welcome via GitHub Issues using the structured issue templates in `.github/ISSUE_TEMPLATE/`.

## Reporting Findings (10-Class Taxonomy)
When filing an issue, classify your finding using one of our 10 standard labels (`bug`, `error`, `issue`, `problem`, `concern`, `dilemma`, `conflict`, `gap`, `hole`, `blindspot`) and include exact reproduction steps and environment details.

## Verification Checklist for Contributions
Before proposing any patch or formal proof extension, verify:
1. `npm run verify:all && npm run examples`
2. `python scripts/verify_exact.py --check-checksums && python scripts/check_readme_axioms.py`
3. `cd native && cargo test --release && cargo clippy -- -D warnings`
4. `cd lean && lake build && lake env lean VerifyAxioms.lean` (zero `sorry`, zero `native_decide`, strictly `[propext, Classical.choice, Quot.sound]`)
5. Never alter `Challenge.lean` or weaken theorem hypotheses to make a proof pass.

By contributing code, you agree that your contributions will be licensed under Apache-2.0 (`LICENSE`), and documentation/manuscript edits under CC-BY-4.0 (`LICENSE-DOCS`).
