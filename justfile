# MONODROMIA (`v1.0.0`) — One-Word Task Runner (Build Standard A31 / A36 / B01)
set shell := ["bash", "-euo", "pipefail", "-c"]
set windows-shell := ["pwsh", "-NoLogo", "-NoProfile", "-Command"]

default:
  @just --list

# Run all Node.js tests (core, properties, mutants, golden, HTTP/EIO)
test:
  npm run verify:all

# Run all 3 runnable pillar examples
examples:
  npm run examples

# Build & test safe native Rust differential oracle + 512 fuzz cases
rust:
  cd native && cargo test --release && cargo run --release -- audit && cargo run --release -- fuzz 512

# Run exact Python Fraction falsifier, SHA-256 checks & README axiom guard
falsify:
  python scripts/verify_exact.py --check-checksums
  python scripts/check_readme_axioms.py

# Run pre-registered 20-seed confirmatory evaluation & hardware benchmarks
stats:
  npm run stats
  npm run bench

# Build Lean 4.35.0 proof suite & run 98-declaration axiom audit + leanchecker
lean:
  cd lean && lake build && lake env lean VerifyAxioms.lean && lake env leanchecker --fresh PalomarSolution

# Regenerate vector PDF figures, compile zero-warning PDF & verify standalone arXiv tarball
paper:
  python scripts/generate_figures.py
  python scripts/package_dist.py

# Build static GitHub Pages bundle (WebGL2 Observatory + Lean 4 Blueprint)
pages:
  npm run pages

# Regenerate llms-full.txt and cryptographic SHA-256 manifests
checksums:
  python scripts/build_llms_full.py
  python scripts/make_manifest.py

# Score repository against Build Standard v1.2.0 (90 items)
audit:
  pwsh scripts/Audit-Repo.ps1 -Path . -Json results/build-standard-audit.json

# Full clean-clone end-to-end reproduction pipeline (B01)
reproduce: test examples rust falsify stats lean paper pages
  @echo "MONODROMIA v1.0.0 full reproduction pipeline PASSED."

# Launch local 3D WebGL2 + 48 kHz AudioWorklet observatory (127.0.0.1:4173)
serve:
  npm start

# Safe forward-revert rollback helper for deployed GitHub Pages / release commit (A36)
rollback commit="HEAD~1":
  git revert --no-edit {{commit}} && git push origin main
