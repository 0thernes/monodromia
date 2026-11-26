# MONODROMIA Repository Index & Table of Contents (`INDEX.md`)

Complete file-by-file map of **MONODROMIA (`v1.0.0`)** used during the 3-cycle hardening audit.

## 1. Root Governance, Manifests & Agent Entry Points
- `README.md` — Primary project overview, 5-second `#print axioms` audit, 6 pillars, quickstart, usage
- `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.cursor/rules/build-standard.mdc`, `llms.txt`, `llms-full.txt` — Canonical agent instructions & offline context bundle (`A32`)
- `CLAIMS.md` — Numbered claim ledger (`C1`–`C9`) with falsification triggers (`B04`, `B42`)
- `LIMITATIONS.md` — Scope boundaries and literal-vs-metaphor table (`B41`)
- `REPLICATION.md` — Clean-clone instructions, tolerances, and dated replication log (`B43`, `B44`)
- `VERIFICATION.md` — Multi-kernel Lean, Rust, Node, Python, and LaTeX audit summary
- `VERSION`, `CHANGELOG.md`, `CITATION.cff`, `LICENSE`, `LICENSE-DOCS`, `REUSE.toml`, `NOTICE`
- `ROADMAP.md`, `ERRATA.md`, `DEVIATIONS.md`, `UPGRADING.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, `SUPPORT.md`
- `INDEX.md`, `SUMMARY.md`, `repo.yaml`, `justfile`, `package.json`, `pyproject.toml`, `jsconfig.json`, `requirements.lock.txt`, `MANIFEST.sha256`
- `.gitignore`, `.gitattributes`, `.editorconfig`, `.env.example`, `.nvmrc`, `.python-version`

## 2. Zero-Mathlib Lean 4.35.0 Formal Suite (`lean/`)
- `lean/lean-toolchain`, `lean/lakefile.toml`, `lean/lake-manifest.json`, `lean/comparator.json`, `lean/formalization.yaml`
- `lean/MonodromiaProofs/Spec.lean` — Pure mathematical definitions (`GInt`, `Mat2`, sparse `LPoly`, all 6 pillars)
- `lean/MonodromiaProofs/HatanoNelsonGBZ.lean` — Pillar I (10 theorems)
- `lean/MonodromiaProofs/ExceptionalPoints.lean` — Pillar II (15 theorems)
- `lean/MonodromiaProofs/SpectralKnots.lean` — Pillar III (26 theorems)
- `lean/MonodromiaProofs/NonReciprocalCEP.lean` — Pillar IV (8 theorems)
- `lean/MonodromiaProofs/PTSymmetryMetric.lean` — Pillar V (7 theorems)
- `lean/MonodromiaProofs/DipoleScars.lean` — Pillar VI (8 theorems)
- `lean/MonodromiaProofs/NonVacuity.lean` — 7 concrete witnesses
- `lean/MonodromiaProofs/AdversarialTests.lean` — 7 false-variant refutations
- `lean/MonodromiaProofs.lean`, `lean/Challenge.lean`, `lean/Solution.lean`, `lean/PalomarChallenge.lean`, `lean/PalomarSolution.lean`, `lean/VerifyAxioms.lean`

## 3. Safe Native Rust Oracle (`native/`)
- `native/Cargo.toml`, `native/Cargo.lock`, `native/src/lib.rs`, `native/src/main.rs`

## 4. Node.js Core Engine, Server, WebGL2 Observatory & Examples
- `src/engine/monodromia-core.js`, `server.mjs`
- `src/web/{index.html,style.css,app.js,audio-worklet.js}`
- `examples/{README.md,01_gerono_spectral_knots.mjs,02_ep_petermann_and_gbz.mjs,03_chiral_cep_and_dipole_scars.mjs}`

## 5. Verification Tests, Benchmarks, Statistics & Packaging (`test/`, `scripts/`)
- `test/{verify.mjs,properties.mjs,mutants.mjs,golden.mjs,server.mjs}`, `test/golden/invariants.snapshot.json`
- `scripts/{verify_exact.py,stats_eval.mjs,bench.mjs,generate_figures.py,package_dist.py,build_pages.mjs,build_llms_full.py,make_manifest.py,check_readme_axioms.py,check_citations.py,Audit-Repo.ps1,audit-repo.sh,audit-checks.tsv}`

## 6. Publication Manuscript, Datasets, Results & Documentation
- `paper/{main.tex,refs.bib}`, `paper/figures/fig{1..5}_*.pdf`
- `dist/{Donahue_2026_Monodromia.pdf,arxiv_submission.tar.gz}`
- `data/{gerono_knot_table.json,dipole_scar_counts.json,MANIFEST.sha256}`
- `results/{lean_axioms.txt,exact_audit_summary.json,stats-eval.json,perf-benchmarks.json,build-standard-audit.json}`
- `docs/{architecture.md,benchmarks.md,configuration.md,faq.md,glossary.md,operations.md,preregistration.md,run-log.md,statement-fidelity.md,threat-model.md,MEGA_ATLAS_CROSSCHECK.md}`
- `docs/adr/000{1..4}-*.md`, `docs/media/social-preview.svg`, `docs/reviews/2026-11-25-hardening-cycles.md`
- `.github/{labels.tsv,ISSUE_TEMPLATE/{bug,feature,finding}.yml,workflows/{ci,pages,release}.yml}`
