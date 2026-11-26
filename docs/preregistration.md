# Pre-Registration of Confirmatory Statistical Hypotheses (`docs/preregistration.md`)

- **Protocol Version:** `1.0.0` (2026-11-25)
- **Executor:** `scripts/stats_eval.mjs` -> `results/stats-eval.json`
- **Design:** Paired treatment-vs-control evaluation across `N = 20` deterministic PRNG seeds (`seed_k = 202601 + 97 * k`, `k = 0..19`).
- **Primary Test Statistic:** Exact one-sided paired sign-flip permutation test enumerating **all** $2^{20} = 1{,}048{,}576$ sign assignments (zero Monte Carlo sampling noise).
- **Multiplicity Control:** Holm–Bonferroni step-down family-wise error rate (FWER) control at $\alpha_{\mathrm{FWER}} = 0.01$ across all `M = 4` hypotheses (`B28`–`B32`).
- **Effect Sizes & Uncertainty:** Exact paired mean difference with 95% confidence interval, non-parametric Cliff's $\delta$, and small-sample bias-corrected Hedges' $g$.

## Pre-Registered Directional Hypotheses

| ID | Pillar | Treatment Arm | Matched Control Arm | Confirmatory Criterion |
|---|---|---|---|---|
| **H1** | II ($\mathrm{EP}_n$) | $\mathrm{EP}_2$ Petermann-normalized $\mathrm{SNR}_{\mathrm{Pet}}^2(2, q)$ across random perturbation scales $q$ | $\mathrm{EP}_4$ Petermann-normalized $\mathrm{SNR}_{\mathrm{Pet}}^2(4, q)$ at the same seed/scale | `H1_treat > H1_ctrl`, $p_{\mathrm{Holm}} < 0.01$ |
| **H2** | III (Knots) | Gerono $4_1$ ($p=2$) finite OBC chain under random disorder — bipolar left/right skin localization asymmetry | Matched Hermitian-symmetrized control chain at identical disorder realization | `H2_treat > H2_ctrl`, $p_{\mathrm{Holm}} < 0.01$ |
| **H3** | I (GBZ) | Asymmetric Hatano–Nelson chain with tiny seeded corner perturbation — $\max_j |\operatorname{Im} E_j|$ | Matched reciprocal Hermitian chain ($t_R = t_L$) under identical corner perturbation | `H3_treat > H3_ctrl`, $p_{\mathrm{Holm}} < 0.01$ |
| **H4** | VI (Scars) | Active Krylov sector under seeded asymmetric non-Hermitian dipole hopping $(t_R, t_L)$ — spectral/skin asymmetry | Frozen dipole scar sector under identical $(t_R, t_L)$ (exact drift `0`) | `H4_treat > H4_ctrl`, $p_{\mathrm{Holm}} < 0.01$ |

## Observed Outcomes (`results/stats-eval.json`)
All **4/4** pre-registered hypotheses were confirmed (`20/20` paired wins each, exact `p_raw = 1.9073e-6`, `p_Holm = 7.6294e-6 < 0.01`, Cliff's $\delta \in [0.725, 1.000]$).
