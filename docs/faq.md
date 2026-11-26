# Frequently Asked Questions (`docs/faq.md`)

**Q1: Does MONODROMIA solve the Slice–Ribbon Conjecture, Jones Unknot Conjecture, or Fox Trapezoidal Conjecture?**
No. As documented explicitly in [`docs/MEGA_ATLAS_CROSSCHECK.md`](MEGA_ATLAS_CROSSCHECK.md) and [`LIMITATIONS.md`](../LIMITATIONS.md), MONODROMIA solves **0/1,900** overarching open problems in `0thernes/unsolved-problems-mega-atlas`. Instead, it machine-checks exact results on infinite subfamilies: $5$-adic Fox–Milnor non-sliceness for all even-winding Gerono–Turk's-Head knots, exact $\mathrm{TL}_3$ Jones separation for $p=1..4$ and $3_1$, and Fox trapezoidality for all $(2,2m+1)$ torus knots and all alternating twist knots $K_p$.

**Q2: How can the Gerono–Turk's-Head family have zero discriminant winding $\nu(\Delta) = 0$ yet produce infinitely many distinct spectral knots?**
For 2-band non-Hermitian Bloch Hamiltonians, the scalar discriminant winding $\nu(\Delta)$ classifies the abelian braid group $B_2 \cong \mathbb{Z}$. For $m \ge 3$ bands, $B_3$ is non-abelian: the alternating word $(\sigma_1 \sigma_2^{-1})^p$ has exponent sum (writhe/abelianization) $p - p = 0$, forcing $\nu(\Delta) = 0$ identically, while its non-abelian braid conjugacy class carries strictly increasing Lucas knot determinants $L_{2p} - 2 \in \{1, 5, 16, 45, 121, \dots\}$.

**Q3: Why does Lean 4.35.0 use zero Mathlib?**
Eliminating Mathlib shrinks the trusted computing base to pure Lean 4 core (`3,752` transitive declarations), compiles from scratch in under 5 seconds, and allows five independent external checkers (`leanchecker-paranoid`, `lean4lean`, `nanoda_bin`, `con-leche`, `con-ron`) to verify every proof object end-to-end.

**Q4: Why did you prove `SNR_Pet^2 = 1 / S_n(q)^2 < 1` instead of claiming EP sensing enhancement?**
Because near an exceptional point $\mathrm{EP}_n$, the divergent eigenvalue sensitivity $|\partial\lambda/\partial\varepsilon|^2 = 1/(n^2 q^{n-1})$ is multiplied by the inverse of the Petermann excess-noise factor $K_n = S_n(q)^2 / (n^2 q^{n-1})$, cancelling $n^2 q^{n-1}$ identically and proving rigorously that higher EP order strictly *reduces* Petermann-normalized SNR for canonical Jordan perturbations.

**Q5: Why does `lean4lean` run on Ubuntu Linux CI instead of Windows locally?**
The Windows build of `lean4lean` currently rejects `.olean` headers produced by Lean 4.35.0 on Windows. Locally we verify five independent checkers (`lean`, `leanchecker`, `leanchecker-paranoid`, `con-leche`, `con-ron`, `nanoda_bin`), and Ubuntu Linux CI executes all six kernels via `lake comparator --config comparator.json --paranoid`.

**Q6: Are the 48 kHz AudioWorklet tones real physical waves?**
No — they are deterministic perceptual sonifications of computed eigenvalues and chase frequencies (see the literal-vs-metaphor table in [`LIMITATIONS.md`](../LIMITATIONS.md)).
