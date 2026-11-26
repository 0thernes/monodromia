# System Architecture (`docs/architecture.md`)

**MONODROMIA (`v1.0.0`)** is structured as five decoupled, cross-checking verification layers sharing zero external runtime dependencies.

```mermaid
flowchart TD
  subgraph Formal["1. Formal Core (Lean 4.35.0, Zero Mathlib)"]
    SPEC["MonodromiaProofs/Spec.lean (Pure Defs)"]
    PILLARS["6 Pillar Proof Modules + NonVacuity + AdversarialTests"]
    CHAL["Challenge.lean / PalomarChallenge.lean"]
    SOL["Solution.lean / PalomarSolution.lean"]
    KERNELS["6 Independent Kernels: lean, leanchecker-paranoid, lean4lean, nanoda_bin, con-leche, con-ron"]
    SPEC --> PILLARS --> SOL --> KERNELS
    SPEC --> CHAL --> KERNELS
  end

  subgraph Oracles["2. Independent Exact & Safe Native Oracles"]
    RUST["native/ (Safe Rust, forbid unsafe_code, 512 Fuzz)"]
    PY["scripts/verify_exact.py (Python Fraction + SHA-256)"]
  end

  subgraph Engine["3. Zero-Dependency JS Engine & Observatory"]
    CORE["src/engine/monodromia-core.js (Flat Float64Array QR)"]
    SRV["server.mjs (STRIDE Hardened, Loopback, /healthz)"]
    WEB["src/web/ (3D WebGL2 + 48 kHz AudioWorklet)"]
    PAGES["scripts/build_pages.mjs -> _site/ (+ /blueprint/)"]
    CORE --> SRV --> WEB
    CORE --> PAGES
  end

  subgraph Quality["4. Tests, Statistics & Manuscript"]
    TESTS["test/{verify,properties,mutants,golden,server}.mjs"]
    STATS["scripts/{stats_eval,bench}.mjs"]
    PAPER["paper/main.tex + 5 Vector PDFs -> dist/Donahue_2026_Monodromia.pdf"]
    CORE --> TESTS
    CORE --> STATS
    RUST -. "Differential Check" .-> TESTS
    PY -. "Exact Rational Check" .-> PAPER
    KERNELS -. "98-Decl Axiom Audit" .-> PAPER
  end
```

## Module Boundaries
- **`lean/`:** Pure Lean 4.35.0 formal proofs over `Int`, `GInt` ($\mathbb{Z}[i]$), and structurally recursive sparse Laurent polynomials `LPoly` ($\mathbb{Z}[t,t^{-1}]$). Strictly isolated `Spec` -> `Challenge` -> `Solution` Palomar architecture.
- **`native/`:** Safe Rust (`#![forbid(unsafe_code)]`, `#![deny(warnings)]`, pure `std`) computing exact arbitrary-`N` Hatano–Nelson recurrence, Burau/Lucas invariants, $\mathrm{TL}_3$ Kauffman–Jones polynomials, $\mathcal{PT}$ metric intertwining, and dipole frozen scar counts (`audit` & `fuzz` subcommands).
- **`src/engine/monodromia-core.js`:** Browser + Node.js ES module implementing flat-`Float64Array` Householder–Hessenberg Wilkinson-shifted QR eigensolving, 3-strand Artin braid tracing, 2D anti-Newtonian chase-and-run PDE stepping, and exact Krylov BFS.
- **`server.mjs`:** Minimal STRIDE-hardened static HTTP server serving `src/web/` and `src/engine/` on `127.0.0.1:4173` with `/healthz`, strict CSP, and canonical-path traversal jailing.
- **`paper/` & `dist/`:** Zero-warning LaTeX preprint compiled via Tectonic, 5 pure-Python vector PDF figures, 27 live Crossref-verified DOIs, and standalone `dist/arxiv_submission.tar.gz`.
