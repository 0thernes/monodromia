#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander S. Donahue
"""Generate deterministic MONODROMIA reference datasets (`data/*.json`), `data/MANIFEST.sha256`, and root `MANIFEST.sha256`."""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def build_datasets() -> None:
    DATA.mkdir(parents=True, exist_ok=True)

    # 1. Exact Gerono-Turk's-Head Knot Determinant & Fox-Milnor Parity Table (p = 1..20)
    L = [2, 1]
    F = [0, 1]
    for _ in range(42):
        L.append(L[-1] + L[-2])
        F.append(F[-1] + F[-2])
    names = {1: "Unknot (0_1)", 2: "Figure-Eight (4_1)", 3: "Borromean Rings (6_2^3)", 4: "Knot 8_18"}
    knot_rows = []
    for p in range(1, 21):
        det = L[2 * p] - 2
        if p % 2 == 1:
            factor_form = f"L_{p}^2 = {L[p]}^2"
            is_sq = True
            fox_milnor = "passes_necessary_square_check"
        else:
            factor_form = f"5 * F_{p}^2 = 5 * {F[p]}^2"
            r = math.isqrt(det)
            assert r * r != det
            is_sq = False
            fox_milnor = "obstructed_non_slice_5adic"
        knot_rows.append(
            {
                "p": p,
                "braid_word": f"(s1 s2^-1)^{p}",
                "knot_or_link": names.get(p, f"Turk's-Head TH(3,{p})"),
                "discriminant_winding_nu": 0,
                "re_delta_sup": "-783/4",
                "determinant_L2p_minus_2": det,
                "parity_factorization": factor_form,
                "is_perfect_square": is_sq,
                "fox_milnor_status": fox_milnor,
            }
        )
    (DATA / "gerono_knot_table.json").write_text(
        json.dumps(
            {
                "dataset": "MONODROMIA Gerono-Turk's-Head Exact Spectral Knot Table",
                "version": "1.0.0",
                "provenance": "Exact integer arithmetic matching lean/MonodromiaProofs/SpectralKnots.lean",
                "rows": knot_rows,
            },
            indent=2,
        )
        + "\n",
        encoding="utf-8",
        newline="\n",
    )

    # 2. Exact Dipole-Conserving Frozen Scar Tower Z(L) (L = 1..24)
    dp = [1, 2, 4, 8, 14]
    for i in range(5, 25):
        dp.append(dp[i - 1] + dp[i - 2] + dp[i - 4])
    rho = 1.32471795724474602596
    rho2 = rho * rho
    scar_rows = []
    for length in range(1, 25):
        z = dp[length]
        tot = 1 << length
        scar_rows.append(
            {
                "L": length,
                "hilbert_dim_2_pow_L": tot,
                "exact_frozen_scars_Z_L": z,
                "ratio_Z_L_over_Z_L_minus_1": round(z / dp[length - 1], 8) if length >= 2 else None,
                "plastic_squared_limit": round(rho2, 8),
                "nhse_outgoing_weight": 0,
            }
        )
    (DATA / "dipole_scar_counts.json").write_text(
        json.dumps(
            {
                "dataset": "MONODROMIA Exact 4-Site Dipole-Conserving Frozen Scar Counts",
                "version": "1.0.0",
                "recurrence": "Z(L) = Z(L-1) + Z(L-2) + Z(L-4) for L >= 5",
                "asymptotic_growth_base": round(rho2, 12),
                "rows": scar_rows,
            },
            indent=2,
        )
        + "\n",
        encoding="utf-8",
        newline="\n",
    )


def build_manifests() -> None:
    data_files = ["dipole_scar_counts.json", "gerono_knot_table.json"]
    data_lines = [f"{sha256_file(DATA / name)}  {name}" for name in data_files]
    (DATA / "MANIFEST.sha256").write_text("\n".join(data_lines) + "\n", encoding="utf-8", newline="\n")

    root_targets = [
        "VERSION",
        "LICENSE",
        "LICENSE-DOCS",
        "CITATION.cff",
        "dist/Donahue_2026_Monodromia.pdf",
        "dist/arxiv_submission.tar.gz",
        "paper/main.tex",
        "paper/refs.bib",
        "results/lean_axioms.txt",
        "results/exact_audit_summary.json",
        "results/stats-eval.json",
        "results/perf-benchmarks.json",
        "data/gerono_knot_table.json",
        "data/dipole_scar_counts.json",
        "data/MANIFEST.sha256",
        "test/golden/invariants.snapshot.json",
        "src/engine/monodromia-core.js",
        "server.mjs",
        "native/src/lib.rs",
        "native/src/main.rs",
        "lean/Challenge.lean",
        "lean/PalomarSolution.lean",
        "lean/VerifyAxioms.lean",
    ]
    root_lines = []
    for rel in root_targets:
        p = ROOT / rel
        if not p.is_file():
            raise FileNotFoundError(f"Expected manifest target missing: {rel}")
        root_lines.append(f"{sha256_file(p)}  {rel}")
    (ROOT / "MANIFEST.sha256").write_text("\n".join(root_lines) + "\n", encoding="utf-8", newline="\n")
    print(f"PASS: Generated data/MANIFEST.sha256 ({len(data_lines)} files) and MANIFEST.sha256 ({len(root_lines)} files).")


def main() -> None:
    build_datasets()
    build_manifests()


if __name__ == "__main__":
    main()
