# ADR-0004: Cleared-Denominator Integer & Structurally Recursive Sparse LPoly Encodings

- **Status:** Accepted (2026-11-25)
- **Context:** Dense array-based polynomial multiplication hit Lean 4.35.0 kernel heartbeat limits under `module` opacity during `TL_3` Jones polynomial `decide` proofs, and fractional hoppings/discriminants introduce unnecessary division side conditions.
- **Decision:** Represent all Laurent polynomials (`gerono4e2`, `gerono8e3`, `gerono64Delta`, Burau matrices, and `TL_3` Kauffman brackets) as canonical strictly ascending sparse `List (Int × Int)` with structurally recursive `insertTerm`/`add`, and clear denominators explicitly (`r^2, l^2`, `64 * Delta`, `kappa * (v† eta v)`).
- **Consequences:** All `TL_3` Yang–Baxter, Burau, and Gerono discriminant identities reduce cleanly inside the Lean kernel with zero `native_decide` and zero custom axioms.
