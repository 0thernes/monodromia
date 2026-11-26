# MONODROMIA (`v1.0.0`)

[![CI](https://github.com/0thernes/monodromia/actions/workflows/ci.yml/badge.svg)](https://github.com/0thernes/monodromia/actions/workflows/ci.yml)
[![Lean 4.35.0](https://img.shields.io/badge/Lean_4-v4.35.0_(Zero_Mathlib)-38bdf8?logo=lean)](lean/)
[![6-Kernel Audited](https://img.shields.io/badge/Formal_Proofs-98_Decls_%C2%B7_0_Sorry-34d399)](results/lean_axioms.txt)
[![Rust Safe](https://img.shields.io/badge/Rust-forbid(unsafe__code)-f472b6)](native/)
[![License: Apache-2.0 / CC-BY-4.0](https://img.shields.io/badge/License-Apache_2.0_%2F_CC_BY_4.0-6366f1)](LICENSE)
[![Status: active](https://img.shields.io/badge/Status-active-22c55e)](ROADMAP.md)

Machine-checked zero-Mathlib Lean 4.35.0 formalization, safe-Rust differential oracle, exact Python rational falsifier, pre-registered 20-seed confirmatory study, publication preprint, and live 3D WebGL2 + 48 kHz AudioWorklet observatory unifying six coupled non-Hermitian and topological mathematical-physics phenomena.

![MONODROMIA Social Preview — Gerono–Turk's-Head Spectral Knot Lemniscate & 6-Pillar Formal Verification](docs/media/social-preview.svg)

- **Live 3D WebGL2 + AudioWorklet Observatory:** <https://0thernes.github.io/monodromia/>
- **Interactive Lean 4 Dependency Blueprint:** <https://0thernes.github.io/monodromia/blueprint/>
- **Frozen Preprint PDF (`v1.0.0`):** [`dist/Donahue_2026_Monodromia.pdf`](dist/Donahue_2026_Monodromia.pdf) (16 pages, 0 warnings, 27 live Crossref-verified DOIs)
- **Standalone arXiv Source Bundle:** [`dist/arxiv_submission.tar.gz`](dist/arxiv_submission.tar.gz)
- **Author:** Alexander Stephen Donahue · Independent Researcher, Spokane, WA, USA · ORCID [`0009-0006-8168-9648`](https://orcid.org/0009-0006-8168-9648)
- **Status:** `active` (see [`ROADMAP.md`](ROADMAP.md) and [`CHANGELOG.md`](CHANGELOG.md))

---

## 5-Second Formal Verification Audit (`#print axioms`)

Every theorem across all 6 pillars is proved in pure **Lean 4.35.0** with **zero Mathlib**, `autoImplicit = false`, **0 `sorry`**, **0 `admit`**, **0 `native_decide`**, and **0 custom axioms**. Full 98-declaration ledger: [`results/lean_axioms.txt`](results/lean_axioms.txt).

```text
'Monodromia.Palomar.t1_hatano_nelson_gbz' depends on axioms: [propext, Classical.choice, Quot.sound]
'Monodromia.Palomar.t2_exceptional_point_petermann' depends on axioms: [propext, Classical.choice, Quot.sound]
'Monodromia.Palomar.t3a_spectral_knot_obstruction_and_gerono_barrier' depends on axioms: [propext, Classical.choice, Quot.sound]
'Monodromia.Palomar.t3b_burau_lucas_jones_and_fox_trapezoidal' depends on axioms: [propext, Classical.choice, Quot.sound]
'Monodromia.Palomar.t4_non_reciprocal_cep_and_chiral_matter' depends on axioms: [propext, Classical.choice, Quot.sound]
'Monodromia.Palomar.t5_pt_symmetry_and_pseudo_hermitian_metric' depends on axioms: [propext, Classical.choice, Quot.sound]
'Monodromia.Palomar.t6_dipole_scars_and_plastic_squared_shattering' depends on axioms: [propext, Classical.choice, Quot.sound]
'Monodromia.Palomar.t7_non_vacuity_sanity' depends on axioms: [propext, Classical.choice, Quot.sound]
'Monodromia.Palomar.prove_all_monodromia_theorems' depends on axioms: [propext, Classical.choice, Quot.sound]
'Monodromia.DipoleScars.dipole_frozen_skin_effect_immune' depends on axioms: [propext]
```

Audited locally by `lean` 4.35.0, `leanchecker --fresh`, `leanchecker-paranoid --fresh`, `con-leche --verified` (`3,752` decls), `con-ron --verified` (`3,752` decls), and `nanoda_bin`, plus full 6-kernel sandboxed `lake comparator --config comparator.json --paranoid` (including `lean4lean` in `bubblewrap`) on Ubuntu Linux CI.

---

## Six Coupled Non-Hermitian & Topological Pillars

| Pillar | Mathematical Result | Lean Contract | Independent Oracle |
|---|---|---|---|
| **I. Hatano–Nelson GBZ** | Universal arbitrary-$N$ cleared-denominator imaginary-gauge similarity, zero-energy Chebyshev parity, literal $3\times 3$/$4\times 4$ dual-corner determinant bridge, and exponential corner-perturbation catastrophe (`CM-018`) | `T1_HatanoNelsonGBZ` (10 thms) | 33 exact `Fraction` dets; safe-Rust + Node QR; Pre-reg `H3` |
| **II. Higher-Order $\mathrm{EP}_n$** | Arbitrary-order Jordan nilpotency, strict 1D eigenvector coalescence, exact cyclic Puiseux eigenvectors, and **Universal Petermann–Sensitivity Exact Cancellation** ($\mathrm{SNR}_{\mathrm{Pet}}^2(n,q) = 1/S_n(q)^2 < 1$, strictly decreasing in $n$) | `T2_ExceptionalPointPetermann` (15 thms) | 44 exact `Fraction` cases; Mutant `M2`; Pre-reg `H1` |
| **III. Spectral Knots** | 2-band $R=1$ Zero-Knot obstruction; infinite 3-band **Gerono–Turk's-Head** family with universal gap $\ge \sqrt{3}$, uniform barrier $\operatorname{Re}(\Delta) \le -783/4 < 0$ ($\nu(\Delta)=0$ for all $p \ge 1$), strictly increasing **Lucas determinant tower** $L_{2p}-2$, **$5$-adic Fox–Milnor non-sliceness** for all even $p$ (`GEOM-038`), exact $\mathrm{TL}_3$ Jones polynomials ($p=1..4$ + chiral $3_1$), and Fox Trapezoidal Law for torus & twist knots (`GEOM-046`) | `T3a_...`, `T3b_...` (26 thms) | Safe-Rust exact Burau/$\mathrm{TL}_3$; Python $p=1..20$; Pre-reg `H2` |
| **IV. Non-Reciprocal CEP** | Anti-Newtonian coupling necessity ($J_{AB}J_{BA}<0$), CEP Jordan defectiveness, exact chiral quadrature time-crystal orbit ($\Omega = -sJ$), static equal-amplitude impossibility, and non-variational curl (`FLD-060`, `CM-043`) | `T4_NonReciprocalCEPAndChiralMatter` (8 thms) | 2D Chase-and-Run PDE; exact Python/Rust checks |
| **V. $\mathcal{PT}$ Metric Collapse** | Exact intertwining $\eta H_{\mathcal{PT}} = H_{\mathcal{PT}}^\dagger \eta$ for $\eta = \begin{psmallmatrix}\kappa & -i\gamma \\ i\gamma & \kappa\end{psmallmatrix}$, unbroken positivity ($|\gamma|<\kappa$), $\mathrm{EP}_2$ null collapse $(1,-i)$, universal pseudo-Hermitian reality, and broken-$\mathcal{PT}$ metric impossibility | `T5_PTSymmetryAndPseudoHermitianMetric` (7 thms) | Regression `B07`; Mutant `M7`; exact Rust check |
| **VI. Dipole Scars** | 4-site dipole conservation ($0110 \leftrightarrow 1001$), exact 4-state DFA delayed-Tribonacci recurrence $Z(L)=Z(L-1)+Z(L-2)+Z(L-4)$, **Plastic-Constant-Squared** ($\rho^2 \approx 1.754878$) factorization, exponential shattering $2Z(L)<Z(L+4)$, and **unconditional NHSE immunity** (`CM-045`, `QM-017`) | `T6_DipoleScarsAndPlasticSquaredShattering` (8 thms) | Exhaustive BFS $L=1..14$ ($Z(14)=3{,}794$); Pre-reg `H4` |

---

## Quickstart

Clone and run the entire zero-dependency verification suite (Node.js `>=20`, Python `>=3.11`, Rust `>=1.80`, Lean `v4.35.0` optional per subsystem):

```bash
git clone https://github.com/0thernes/monodromia.git
cd monodromia

# 1. Node.js verification: 15 core tests + 2,400 property checks + 8/8 killed mutants + golden + server EIO
npm run verify:all

# 2. Exact arbitrary-precision Python Fraction falsifier & SHA-256 manifest verification
python scripts/verify_exact.py --check-checksums

# 3. Safe native Rust differential oracle & 512-case fuzzer (#![forbid(unsafe_code)])
cd native && cargo test --release && cargo run --release -- audit && cd ..

# 4. Launch local 3D WebGL2 + 48 kHz AudioWorklet Observatory (loopback 127.0.0.1:4173)
npm start
```

Or run the full end-to-end reproduction (Node + Examples + Rust + Python + Lean 4 + LaTeX PDF + arXiv tarball) in one command:

```bash
just reproduce
```

---

## Usage Examples

Three zero-dependency runnable examples demonstrate all six pillars programmatically:

```bash
npm run examples
# Runs:
#   node examples/01_gerono_spectral_knots.mjs
#   node examples/02_ep_petermann_and_gbz.mjs
#   node examples/03_chiral_cep_and_dipole_scars.mjs
```

Importing the core engine directly in ES modules:

```js
import {
  geronoKnotDeterminant,
  geronoDiscriminant,
  epPetermannAnalysis,
  dipoleExactFrozenCount,
} from './src/engine/monodromia-core.js';

console.log('Figure-Eight 4_1 det:', geronoKnotDeterminant(2).toString()); // 5
console.log('Gerono Re(Delta) at k=0:', geronoDiscriminant(2, 0).re);      // -285.1875 <= -195.75
console.log('EP_3 Petermann SNR^2:', epPetermannAnalysis(3, 0.01).snrPetSq); // < 1
console.log('Dipole frozen scars L=14:', dipoleExactFrozenCount(14).toString()); // 3794
```

---

## Pre-Registered Confirmatory Results & Benchmarks

- **Pre-Registered 20-Seed Study ([`docs/preregistration.md`](docs/preregistration.md), [`results/stats-eval.json`](results/stats-eval.json)):** Exact paired sign-flip permutation across all $2^{20} = 1{,}048{,}576$ assignments confirms **4/4 hypotheses** (`H1`–`H4`, `20/20` wins each, Holm–Bonferroni `p_Holm = 7.63e-6 < 0.01`, Cliff's $\delta \in [0.725, 1.000]$).
- **Hardware-Tagged Benchmarks ([`docs/benchmarks.md`](docs/benchmarks.md), [`results/perf-benchmarks.json`](results/perf-benchmarks.json)):** All `5/5` real-time kernels pass budget (`Hatano–Nelson N=24 QR`: `0.641 ms` vs `15 ms` budget; `Gerono 4_1 braid trace`: `2.082 ms`; `2D Chase PDE 48x48`: `0.083 ms`; `Dipole BFS L=10`: `0.055 ms`).

---

## Limitations & Epistemic Scope

This repository is an independent mathematical-physics, formal-verification, and scientific-software preprint, **not** a peer-reviewed journal publication. Cross-checking all 1,900 entries of `0thernes/unsolved-problems-mega-atlas` ([`docs/MEGA_ATLAS_CROSSCHECK.md`](docs/MEGA_ATLAS_CROSSCHECK.md)) records strictly **0/1,900 full solutions**; every machine-checked theorem proves an exact result on a concrete sub-frontier. Full literal-vs-metaphor boundaries are documented in [`LIMITATIONS.md`](LIMITATIONS.md), and every claim's explicit falsification condition is listed in [`CLAIMS.md`](CLAIMS.md).

---

## Repository Navigation

| Document | Purpose |
|---|---|
| [`CLAIMS.md`](CLAIMS.md) | Claim ledger (`C1`–`C9`) with explicit *What Would Prove Us Wrong* falsification triggers |
| [`LIMITATIONS.md`](LIMITATIONS.md) | Scope boundaries, threats to validity, and literal-vs-metaphor table |
| [`REPLICATION.md`](REPLICATION.md) | Clean-clone reproduction instructions, tolerances, and dated replication log |
| [`VERIFICATION.md`](VERIFICATION.md) | Complete multi-kernel Lean, Rust, Node, Python, and LaTeX audit summary |
| [`docs/architecture.md`](docs/architecture.md) | System architecture with Mermaid diagram & module boundaries |
| [`docs/statement-fidelity.md`](docs/statement-fidelity.md) | 1-to-1 mapping from manuscript theorems to Lean declarations and literature |
| [`docs/MEGA_ATLAS_CROSSCHECK.md`](docs/MEGA_ATLAS_CROSSCHECK.md) | Honest cross-check against `0thernes/unsolved-problems-mega-atlas` (`0/1,900`) |
| [`docs/threat-model.md`](docs/threat-model.md) | STRIDE security threat model mapped to `test/server.mjs` |
| [`docs/reviews/2026-11-25-hardening-cycles.md`](docs/reviews/2026-11-25-hardening-cycles.md) | 3-cycle, 10-class forensic hardening dossier & 10-pass red-team audit |
| [`INDEX.md`](INDEX.md) | Full file-by-file repository index and table of contents |

---

## Citation & License

- **Code (`src/`, `lean/`, `native/`, `test/`, `examples/`, `scripts/`, `server.mjs`):** Apache-2.0 ([`LICENSE`](LICENSE)).
- **Manuscript, Figures & Documentation (`paper/`, `dist/`, `docs/`, `data/`, `*.md`):** CC-BY-4.0 ([`LICENSE-DOCS`](LICENSE-DOCS)).
- **Machine-Readable Citation:** [`CITATION.cff`](CITATION.cff).
