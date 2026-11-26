# Runnable Examples (`examples/`)

Three zero-dependency Node.js (`>=20`) scripts exercise all six MONODROMIA pillars directly from `src/engine/monodromia-core.js`:

1. [`01_gerono_spectral_knots.mjs`](01_gerono_spectral_knots.mjs) — Evaluates the Gerono–Turk's-Head spectral knot family ($p=1..6$), uniform discriminant barrier ($\operatorname{Re}(\Delta) \le -783/4$), Lucas knot determinant tower, $5$-adic Fox–Milnor non-sliceness, and exact $\mathrm{TL}_3$ Kauffman–Jones polynomials.
2. [`02_ep_petermann_and_gbz.mjs`](02_ep_petermann_and_gbz.mjs) — Demonstrates arbitrary-order $\mathrm{EP}_n$ Petermann–sensitivity exact cancellation (`SNR_Pet^2 = 1/S_n(q)^2 < 1`) and Hatano–Nelson OBC collapse vs. exponential corner-perturbation catastrophe.
3. [`03_chiral_cep_and_dipole_scars.mjs`](03_chiral_cep_and_dipole_scars.mjs) — Runs anti-Newtonian CEP chiral quadrature dynamics, $\mathcal{PT}$-symmetric metric intertwining & $\mathrm{EP}_2$ null collapse, and exact dipole-conserving Krylov BFS fragmentation (`Plastic^2` scars).

Run all three examples:
```bash
npm run examples
```
