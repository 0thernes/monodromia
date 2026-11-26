# MONODROMIA (`v1.0.0`)

[![CI](https://github.com/0thernes/monodromia/actions/workflows/ci.yml/badge.svg)](https://github.com/0thernes/monodromia/actions/workflows/ci.yml)
[![Lean 4.35.0](https://img.shields.io/badge/Lean_4-v4.35.0_(Zero_Mathlib)-38bdf8?logo=lean)](lean/)
[![98 audited declarations](https://img.shields.io/badge/Formal_Proofs-98_Decls_%C2%B7_0_Sorry-34d399)](results/lean_axioms.txt)
[![Rust Safe](https://img.shields.io/badge/Rust-forbid(unsafe__code)-f472b6)](native/)
[![License: Apache-2.0 / CC-BY-4.0](https://img.shields.io/badge/License-Apache_2.0_%2F_CC_BY_4.0-6366f1)](LICENSE)
[![Status: active](https://img.shields.io/badge/Status-active-22c55e)](ROADMAP.md)

Zero-Mathlib Lean 4.35.0 proofs of exact integer, Gaussian-integer and Laurent-polynomial identities and inequalities for six known non-Hermitian and topological models, with a safe-Rust differential oracle, an exact Python rational checker, a pre-registered 20-seed numerical study, a preprint, and a WebGL2 + AudioWorklet visualization. The physical and topological conclusions drawn from these identities are argued in the paper and checked numerically; they are not formalized in Lean. No published open problem is solved.

![MONODROMIA Social Preview — Gerono–Turk's-Head Spectral Knot Lemniscate & 6-Pillar Formal Verification](docs/media/social-preview.svg)

- **Live 3D WebGL2 + AudioWorklet Observatory:** <https://0thernes.github.io/monodromia/>
- **Interactive Lean 4 Dependency Blueprint:** <https://0thernes.github.io/monodromia/blueprint/>
- **Frozen Preprint PDF (`v1.0.0`):** [`dist/Donahue_2026_Monodromia.pdf`](dist/Donahue_2026_Monodromia.pdf) (16 pages, 0 warnings, 27 live Crossref-verified DOIs)
- **Standalone arXiv Source Bundle:** [`dist/arxiv_submission.tar.gz`](dist/arxiv_submission.tar.gz)
- **Author:** Alexander Stephen Donahue · Independent Researcher, Spokane, WA, USA · ORCID [`0009-0006-8168-9648`](https://orcid.org/0009-0006-8168-9648)
- **Status:** `active` (see [`ROADMAP.md`](ROADMAP.md) and [`CHANGELOG.md`](CHANGELOG.md))

---

## 5-Second Formal Verification Audit (`#print axioms`)

The integer, Gaussian-integer and Laurent-polynomial identities and inequalities underlying each pillar are machine-checked in pure **Lean 4.35.0** with **zero Mathlib**, `autoImplicit = false`, **0 `admit`**, **0 `native_decide`** and **0 custom axioms**. No proof uses `sorry`; the 9 `sorry` in `lean/PalomarChallenge.lean` are comparator statement stubs and are not imported by any proof. Their identification with Bloch Hamiltonians, knot invariants, winding numbers, Petermann SNR, pseudo-Hermitian metrics and growth rates is argued in the paper and checked numerically, not formalized (see [`CLAIMS.md`](CLAIMS.md) and [`ERRATA.md`](ERRATA.md)). The ledger [`results/lean_axioms.txt`](results/lean_axioms.txt) lists 98 audited declarations out of 111 proven theorem declarations; the other 13 are dependencies of audited ones.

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

Checked locally by `lean` 4.35.0, `leanchecker --fresh`, `leanchecker-paranoid --fresh`, `con-leche --verified` and `con-ron --verified` (`3,752` declarations each in the local run), and `nanoda_bin`. On Ubuntu Linux CI, `lake comparator --config comparator.json --paranoid` makes six checker runs: the Lean kernel in default and paranoid modes, `lean4lean` (in `bubblewrap`), `nanoda`, `con-leche` and `con-ron`. In CI run [45749048047](https://github.com/0thernes/monodromia/actions/runs/45749048047), `con-leche` and `con-ron` accepted 3,759 declarations and `lean4lean` checked 3,756.

---

## Six Pillars: What Lean Checks and What Rests on the Paper

| Pillar | Kernel-checked in Lean | Paper-level or numerical (not formalized) | Lean Contract | Independent Oracle |
|---|---|---|---|---|
| **I. Hatano–Nelson chain** | For integer hoppings $r^2, l^2$ and every $N$: imaginary-gauge intertwining $H_{\mathrm{OBC}} D = D S$; zero-energy values $P_{2m}(0) = (-1)^m (rl)^{2m}$, $P_{2m+1}(0) = 0$; the dual-corner determinant formula for $N = 3, 4$; a cleared-denominator power identity at $\lambda = 0$; $l^{2m} < r^{2m}$ for $0 < l < r$ | The zero-energy critical corner coupling for general $N$ is conditional on the dual-corner determinant formula, which is kernel-checked for $N = 3, 4$ only (exact `Fraction` checks to $N = 10$). Related to, not a partial case of, `CM-018` | `T1_HatanoNelsonGBZ` (10 thms) | 33 exact `Fraction` dets; safe-Rust + Node QR; Pre-reg `H3` |
| **II. Jordan-block $\mathrm{EP}_n$** | For the $n \times n$ Jordan block with corner perturbation $w^n$ ($w$ an integer): $N^n = 0$ with nonzero corner of $N^{n-1}$; eigenvectors of $J_n$ vanish beyond index 0; right and left eigenvectors $(w^j)$, $(w^{n-1-j})$; $\langle L, R\rangle^2 = n^2 q^{n-1}$ and $\lvert L\rvert^2 \lvert R\rvert^2 = S_n(q)^2$ with $q = w^2$; $S_n(q)^2 > 1$ and $S_n(q) < S_{n+1}(q)$ for integer $q > 0$, $n \ge 2$ | The ratio $\mathrm{SNR}_{\mathrm{Pet}}^2 = 1/S_n(q)^2$ is formed on paper; no SNR, Petermann factor or eigenvalue derivative is defined in Lean. One model and one perturbation only | `T2_ExceptionalPointPetermann` (15 thms) | 44 exact `Fraction` cases; Mutant `M2`; Pre-reg `H1` |
| **III. Spectral knots** | The arithmetic step $2m+1 \le 2R \iff m+1 \le R$ over $\mathbb{N}$; the integer inequality $-15390D - 2808c_2 - 54c_4 \le -12528D < 0$ for $D > 0$, $-D \le c_2, c_4 \le D$; the identity $3(4sD + (D-2s)^2) = 3(D^2 + 4s^2)$; the reduced Burau braid relation; for $M = \begin{psmallmatrix}2 & 1 \\ 1 & 1\end{psmallmatrix}$: $\operatorname{tr}(M^p) = L_{2p}$, $-\det(I - M^p) = L_{2p} - 2$, injectivity in $p$, and $L_{4m} - 2$ is never a perfect square; $\mathrm{TL}_3$ closure brackets of $(s_1 s_2^{-1})^p$, $p = 1..4$, and of $s_1^3 s_2$ versus its mirror; trapezoidality of the lists $[1, \dots, 1]$ (length $2m+1$) and $[p, 2p+1, p]$ | The 2-band hopping-range obstruction for Bloch Hamiltonians, the gap formula $\lvert E_a - E_b\rvert^2 = 3(1+4s^2)$, $\operatorname{Re}(\Delta) \le -783/4$ on the unit circle and zero discriminant winding; $M$ as the Burau image of $\sigma_1\sigma_2^{-1}$ at $t = -1$; knot determinants; non-sliceness via the Fox–Milnor condition, which applies to even $p$ with $3 \nmid p$ (for $3 \mid p$ the closure is a 3-component link); identification of the brackets and lists with Jones and Alexander polynomials of named knots. Related to, not partial cases of, `GEOM-038`, `GEOM-039`; the two `GEOM-046` families are already-settled two-bridge cases | `T3a_...`, `T3b_...` (27 thms) | Safe-Rust exact Burau/$\mathrm{TL}_3$; Python $p=1..20$; Pre-reg `H2` |
| **IV. Non-reciprocal $2\times 2$ system** | Over $\mathbb{Z}$: $J_{AB}J_{BA} \ge 0 \Rightarrow (r_A - r_B)^2 + 4J_{AB}J_{BA} \ge 0$ (stated with its contrapositive); at zero discriminant the traceless part $S$ has $S^2 = 0$, and $S \ne 0$ unless both couplings vanish; at $\psi_A = isR$, $\psi_B = R$, $r = R^2$ the cubic field is tangential with moment $-sJR^2$ (pointwise identity); static equal-amplitude impossibility; $J_{AB} \ne J_{BA}$ | No differential equation, orbit, stability statement, limit cycle or "time crystal" is formalized; the "non-variational curl" conjunct is $J_{AB} - J_{BA} \ne 0$ with the curl defined as subtraction. Related to `FLD-060`; does not bear on `CM-043` (many-body time crystals) | `T4_NonReciprocalCEPAndChiralMatter` (8 thms) | 2D Chase-and-Run PDE; exact Python/Rust checks |
| **V. $\mathcal{PT}$ dimer** | Over $\mathbb{Z}[i]$ with integer $\gamma, \kappa$: $\eta H_{\mathcal{PT}} = H_{\mathcal{PT}}^\dagger \eta$ for $\eta = \begin{psmallmatrix}\kappa & -i\gamma \\ i\gamma & \kappa\end{psmallmatrix}$; $\operatorname{Re}(v^\dagger \eta v) > 0$ for every nonzero Gaussian-integer vector $v$ when $\kappa > 0$, $\gamma^2 < \kappa^2$; $(1, -i)$ is $\eta$-null at $\gamma = \kappa$; three scalar cancellation steps | Reality of eigenvalues with positive $\eta$-norm, $\eta$-orthogonality, and the non-existence of a positive-definite metric in the broken phase are paper-level; the corresponding Lean conjuncts are scalar arithmetic that does not use the $\mathcal{PT}$ hypotheses | `T5_PTSymmetryAndPseudoHermitianMetric` (7 thms) | Regression `B07`; Mutant `M7`; exact Rust check |
| **VI. 4-site dipole gate** | The $0110 \leftrightarrow 1001$ swap preserves charge and dipole; $Z$ with $Z(L) = Z(L-1) + Z(L-2) + Z(L-4)$ equals the number of $0110$/$1001$-free strings for $L = 1, \dots, 6$; $x^4 - x^3 - x^2 - 1 = (x+1)(x^3 - 2x^2 + x - 1)$ over $\mathbb{Z}$; $2Z(L) < Z(L+4)$ for $L \ge 1$; frozen strings have zero outgoing move weight for all integer $t_R, t_L$ (immediate from the definition of frozen) | The count identity for $L > 6$ is numerical ($L \le 14$, $Z(14) = 3{,}794$); the growth rate $\rho^2$ and $\Theta(\rho^{2L})$ are paper-level; the Lean conjunct about $\rho^3 = \rho + 1$ is vacuous over $\mathbb{Z}$ (see [`ERRATA.md`](ERRATA.md)). Related to, not partial cases of, `CM-045`, `QM-017` | `T6_DipoleScarsAndPlasticSquaredShattering` (8 thms) | Exhaustive BFS $L=1..14$ ($Z(14)=3{,}794$); Pre-reg `H4` |

Per-pillar counts are audited declarations in `lean/VerifyAxioms.lean` (10 + 15 + 27 + 8 + 7 + 8 = 75), plus 7 non-vacuity witnesses, 7 adversarial refutations and 9 comparator targets, for 98 in total.

## Prior Work and What Is Contributed

The core mathematics of every pillar is known. The contribution of this repository is zero-Mathlib Lean proofs of exact integer, Gaussian-integer and Laurent-polynomial identities for these known models, together with the Rust, Node and Python oracles and the visualization.

- **Pillar I.** The imaginary-gauge picture is due to Hatano and Nelson (1996) and Yao and Wang (2018). The fragility of the skin effect under small boundary perturbations is shown by Guo, Liu, Zhao, Liu and Chen, Phys. Rev. Lett. 127, 116801 (2021), arXiv:2102.03781.
- **Pillar II.** Order-$n$ Petermann-factor scaling at an exceptional point is given at leading order by Wiersig, Phys. Rev. Research 5, 033042 (2023), arXiv:2304.00764, Eq. (29). Only the exact finite-$q$ factor for this one model may be new; that was not searched.
- **Pillar III.** The 3-strand braid family on the lemniscate of Gerono ($4_1$, Borromean rings, $8_{18}$, ...) is described by Bode, Dennis, Foster and King, arXiv:1611.02563 (2017), after Perron (1982). The values $L_{2p} - 2$ are OEIS A004146, recorded there as determinants of Turk's-head links (see Kim, Stees and Taalman, J. Integer Seq. 19 (2016), Article 16.1.4). The slice determinant condition is due to Fox and Milnor (1966). Fox's trapezoidal conjecture is proved for two-bridge knots (Hartley 1979; review: Chbili, Symmetry 16 (2024) 495). That the discriminant winding sees only the braid exponent sum for three or more bands is known (Wojcik et al. 2020; Hu and Zhao 2021).
- **Pillar IV.** The discriminant facts are textbook properties of real $2 \times 2$ matrices; the exceptional-point mechanism is due to Fruchart, Hanai, Littlewood and Vitelli (Nature 2021).
- **Pillar V.** The dimer and its metric are the standard example (Bender and Boettcher 1998; Mostafazadeh 2002).
- **Pillar VI.** The counting sequence agrees with OEIS A164394 for $L = 0..15$ (A164394 is stated for the pattern pair $\{0001, 0100\}$); exponentially many frozen (inert) states in dipole-conserving models are known (Sala et al., PRX 2020; Khemani, Hermele and Nandkishore, PRB 2020).

An independent statement audit of this release (2026-11-26) is logged at <https://github.com/0thernes/0thernes-research-archive/blob/main/docs/reviews/2026-11-26-statement-audit.md>. Errors found in the frozen paper and known issues in the formal code are listed in [`ERRATA.md`](ERRATA.md).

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

This repository is an independent mathematical-physics, formal-verification, and scientific-software preprint, **not** a peer-reviewed journal publication. Cross-checking all 1,900 entries of `0thernes/unsolved-problems-mega-atlas` ([`docs/MEGA_ATLAS_CROSSCHECK.md`](docs/MEGA_ATLAS_CROSSCHECK.md)) records **0/1,900 full solutions**. The listed atlas problems (`CM-018`, `GEOM-038`, `GEOM-039`, `GEOM-046`, `FLD-060`, `CM-043`, `CM-045`, `QM-017`) remain open; the Lean results are algebraic cores of paper arguments about known models, not formal statements about the named objects, and they are related to these problems rather than partial cases of them. Literal-vs-metaphor boundaries are documented in [`LIMITATIONS.md`](LIMITATIONS.md), and each claim's falsification condition is listed in [`CLAIMS.md`](CLAIMS.md).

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
| [`docs/MEGA_ATLAS_CROSSCHECK.md`](docs/MEGA_ATLAS_CROSSCHECK.md) | Cross-check against `0thernes/unsolved-problems-mega-atlas` (`0/1,900`) |
| [`ERRATA.md`](ERRATA.md) | Errata in the frozen paper and known issues in the formal code (statement audit of 2026-11-26) |
| [`docs/threat-model.md`](docs/threat-model.md) | STRIDE security threat model mapped to `test/server.mjs` |
| [`docs/reviews/2026-11-25-hardening-cycles.md`](docs/reviews/2026-11-25-hardening-cycles.md) | Pre-release hardening review (2026-11-25) |
| [`INDEX.md`](INDEX.md) | Full file-by-file repository index and table of contents |

---

## Citation & License

- **Code (`src/`, `lean/`, `native/`, `test/`, `examples/`, `scripts/`, `server.mjs`):** Apache-2.0 ([`LICENSE`](LICENSE)).
- **Manuscript, Figures & Documentation (`paper/`, `dist/`, `docs/`, `data/`, `*.md`):** CC-BY-4.0 ([`LICENSE-DOCS`](LICENSE-DOCS)).
- **Machine-Readable Citation:** [`CITATION.cff`](CITATION.cff).
