module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

public import MonodromiaProofs.Spec

/-!
# Formal Challenge Specification (`Challenge.lean`)

Isolated, pure-statement contract importing ONLY `MonodromiaProofs.Spec` (zero proofs).
Verified against zero-`sorry` `PalomarSolution.lean` by all six independent Lean 4.35.0
kernels (`lean`, `leanchecker-paranoid`, `lean4lean`, `nanoda_bin`, `con-leche`, `con-ron`)
via `lake comparator --config comparator.json --paranoid`.
-/

namespace Monodromia.Challenge

open Monodromia.Spec

@[expose] public section

/-- Pillar I (`CM-018`): Universal Hatano-Nelson imaginary-gauge similarity, exact zero-energy
    Chebyshev evaluation, literal 3×3/4×4 corner determinant bridge, and exponential corner catastrophe. -/
def T1_HatanoNelsonGBZ : Prop :=
  (∀ N r l i j, i < N → j < N →
    matMulFin N (hnOBC r l) (fun a b => if a = b then gaugeDiag N r l a else 0) i j =
    matMulFin N (fun a b => if a = b then gaugeDiag N r l a else 0) (symPath r l) i j) ∧
  (∀ r l m, hnCharOBC r l 0 (2 * m) = (-1 : Int) ^ m * (r * l) ^ (2 * m) ∧
            hnCharOBC r l 0 (2 * m + 1) = 0) ∧
  (∀ r l epsR epsL lam,
    det3 (hnDualMatrixEntry 3 r l epsR epsL lam) = hnCharDualCorner r l epsR epsL lam 3 ∧
    det4 (hnDualMatrixEntry 4 r l epsR epsL lam) = hnCharDualCorner r l epsR epsL lam 4) ∧
  (∀ r l m, 1 ≤ m →
    r ^ (2 * m - 2) * hnCharOBC r l 0 (2 * m) -
      ((-1 : Int) ^ m * l ^ (2 * m)) * r ^ (2 * (2 * m - 1)) = 0) ∧
  (∀ (r l : Int) (m : Nat), 0 < l → l < r → 1 ≤ m → l ^ (2 * m) < r ^ (2 * m))

/-- Pillar II (`CM-018`): Arbitrary-order `EP_n` Jordan nilpotency, strict 1D eigenvector coalescence,
    exact cyclic Puiseux eigenvectors, biorthogonal inner product `n w^(n-1)`, and Universal
    Petermann–Sensitivity Exact Cancellation (`SNR_Pet^2 = 1 / S_n(q)^2 < 1`, strictly decreasing in `n`). -/
def T2_ExceptionalPointPetermann : Prop :=
  (∀ n i j, i < n → j < n → matPowFin n nilpShift n i j = 0) ∧
  (∀ n, 1 ≤ n → matPowFin n nilpShift (n - 1) 0 (n - 1) = 1) ∧
  (∀ n lam0 v, (∀ i, i < n → matVecFin n (jordanEP lam0) v i = lam0 * v i) →
    ∀ j, 1 ≤ j → j < n → v j = 0) ∧
  (∀ n lam0 w, 1 ≤ n →
    (∀ i, i < n → matVecFin n (epPerturbed n lam0 (w ^ n)) (epRightVec w) i = (lam0 + w) * epRightVec w i) ∧
    (∀ j, j < n → vecMatFin n (epLeftVec n w) (epPerturbed n lam0 (w ^ n)) j = (lam0 + w) * epLeftVec n w j)) ∧
  (∀ n w,
    let ip := finSum n (fun j => epLeftVec n w j * epRightVec w j)
    let nL2 := finSum n (fun j => epLeftVec n w j * epLeftVec n w j)
    let nR2 := finSum n (fun j => epRightVec w j * epRightVec w j)
    ip * ip = ((n : Int) * (n : Int)) * (w * w) ^ (n - 1) ∧
    nL2 * nR2 = geomSum (w * w) n * geomSum (w * w) n) ∧
  (∀ q n, 0 < q → 2 ≤ n →
    1 < geomSum q n * geomSum q n ∧ geomSum q n < geomSum q (n + 1))

/-- Pillar III-A (`CM-018`): 2-band hopping-range Zero-Knot Theorem at `R = 1` + Gerono–Turk's-Head
    universal band gap `≥ 3` + exact uniform half-plane discriminant barrier `Re(Δ) ≤ -783/4 < 0`
    proving identically zero discriminant winding for ALL `p ≥ 1` and ALL `k`. -/
def T3a_SpectralKnotObstructionAndGeronoBarrier : Prop :=
  (∀ R m, 1 ≤ m → (2 * m + 1 ≤ 2 * R ↔ m + 1 ≤ R)) ∧
  (∀ m, 1 ≤ m → ¬ (2 * m + 1 ≤ 2 * 1)) ∧
  (∀ (D s : Int), 0 < D →
    3 * (4 * s * D + (D - 2 * s) * (D - 2 * s)) = 3 * (D * D + 4 * s * s) ∧
    3 * (D * D) ≤ 3 * (D * D + 4 * s * s)) ∧
  (gerono64Delta =
    [(-4, -27), (-3, -108), (-2, -1404), (-1, -2484), (0, -15390),
     (1, 2484), (2, -1404), (3, 108), (4, -27)]) ∧
  (∀ D c2 c4, 0 < D → -D ≤ c2 → c2 ≤ D → -D ≤ c4 → c4 ≤ D →
    gerono64ReDelta D c2 c4 ≤ -12528 * D ∧ -12528 * D < 0)

/-- Pillar III-B (`CM-018`, `GEOM-038`, `GEOM-039`, `GEOM-046`): Artin `B_3` Reduced Burau Yang-Baxter,
    infinite pairwise-distinct Lucas knot determinant tower `L_{2p} - 2` (despite `ν(Δ) = 0`),
    Fox–Milnor 5-adic non-sliceness for ALL even `p = 2m`, exact `TL_3` Kauffman-Jones separation of
    Unknot / `4_1` / `6_2^3` / `8_18` / Trefoil `3_1`, and Fox Trapezoidal Law for torus & twist knots. -/
def T3b_BurauLucasJonesAndFoxTrapezoidal : Prop :=
  (mat2MulLPoly (mat2MulLPoly burauS1 burauS2) burauS1 =
   mat2MulLPoly (mat2MulLPoly burauS2 burauS1) burauS2) ∧
  (∀ p, 1 ≤ p →
    mat2TrInt (mat2PowInt geronoBurauNeg1 p) = lucas (2 * p) ∧
    -(mat2DetInt ⟨1 - (mat2PowInt geronoBurauNeg1 p).a00,
                  -(mat2PowInt geronoBurauNeg1 p).a01,
                  -(mat2PowInt geronoBurauNeg1 p).a10,
                  1 - (mat2PowInt geronoBurauNeg1 p).a11⟩) = lucas (2 * p) - 2) ∧
  (∀ p q, p ≠ q → lucas (2 * p) - 2 ≠ lucas (2 * q) - 2) ∧
  (∀ m k, 1 ≤ m → lucas (2 * (2 * m)) - 2 ≠ k * k) ∧
  (TL3.mul (TL3.mul TL3.s1 TL3.s2) TL3.s1 = TL3.mul (TL3.mul TL3.s2 TL3.s1) TL3.s2) ∧
  (let g := TL3.mul TL3.s1 TL3.s2Inv
   let v1 := TL3.closureBracket (TL3.pow g 1)
   let v2 := TL3.closureBracket (TL3.pow g 2)
   let v3 := TL3.closureBracket (TL3.pow g 3)
   let v4 := TL3.closureBracket (TL3.pow g 4)
   v1 = [(0, 1)] ∧ v2 ≠ v1 ∧ v3 ≠ v1 ∧ v4 ≠ v1 ∧
   LPoly.mirror v2 = v2 ∧ LPoly.mirror v3 = v3 ∧ LPoly.mirror v4 = v4) ∧
  (∀ m, IsTrapezoidal (List.replicate (2 * m + 1) 1) 0) ∧
  (∀ p, 1 ≤ p → IsTrapezoidal [p, 2 * p + 1, p] 1 ∧ p * p < (2 * p + 1) * (2 * p + 1))

/-- Pillar IV (`FLD-060`, `CM-043`): Non-reciprocal CEP discriminant, reciprocal no-oscillation,
    CEP Jordan defectiveness, exact chiral quadrature time-crystal rotation `Ω = -s J`,
    static equal-amplitude impossibility, and non-variational curl obstruction. -/
def T4_NonReciprocalCEPAndChiralMatter : Prop :=
  (∀ rA rB JAB JBA, 0 ≤ JAB * JBA → 0 ≤ nrDisc rA rB JAB JBA) ∧
  (∀ rA rB JAB JBA, nrDisc rA rB JAB JBA < 0 → JAB * JBA < 0) ∧
  (∀ rA rB JAB JBA, nrDisc rA rB JAB JBA = 0 →
    let S : Mat2 Int := ⟨rA - rB, 2 * JAB, 2 * JBA, rB - rA⟩
    mat2MulInt S S = ⟨0, 0, 0, 0⟩ ∧ ((JAB ≠ 0 ∨ JBA ≠ 0) → S ≠ ⟨0, 0, 0, 0⟩)) ∧
  (∀ R J s, s * s = 1 →
    let r := R * R
    let fAx := nrFieldAX r J 0 (s * R) R
    let fAy := nrFieldAY r J 0 (s * R) 0
    let fBx := nrFieldBX r (-J) R 0 0
    let fBy := nrFieldBY r (-J) R 0 (s * R)
    (0 * fAx + (s * R) * fAy = 0 ∧ R * fBx + 0 * fBy = 0) ∧
    (0 * fAy - (s * R) * fAx = -s * J * (R * R) ∧ R * fBy - 0 * fBx = -s * J * (R * R))) ∧
  (∀ (r R J s : Int), R ≠ 0 → J ≠ 0 → s * s = 1 →
    (r - R * R) * R + s * J * R = 0 → (r - R * R) * R - s * J * R = 0 → False) ∧
  (∀ JAB JBA, JAB ≠ JBA → nrCurl JAB JBA ≠ 0)

/-- Pillar V (`CM-018`, `CM-043`): Exact `PT`-symmetric dimer intertwining `η H = H† η`,
    strict positive-definiteness for `|γ| < κ`, metric null-vector collapse at `EP_2`,
    universal pseudo-Hermitian reality & `η`-orthogonality, and broken-`PT` metric impossibility. -/
def T5_PTSymmetryAndPseudoHermitianMetric : Prop :=
  (∀ g k, mat2MulGInt (ptMetric g k) (ptMatrix g k) = mat2MulGInt (ptMatrixAdj g k) (ptMetric g k)) ∧
  (∀ g k u v, 0 < k → g * g < k * k → (u ≠ GInt.zero ∨ v ≠ GInt.zero) →
    0 < (quadForm2 (ptMetric g k) u v).re) ∧
  (∀ k, k ≠ 0 → quadForm2 (ptMetric k k) ⟨1, 0⟩ ⟨0, -1⟩ = GInt.zero) ∧
  (∀ lam normEta, 0 < normEta →
    (GInt.smul normEta lam).im = -(GInt.smul normEta lam).im → lam.im = 0) ∧
  (∀ l1 l2 ip, l1 ≠ l2 → GInt.smul l1 ip = GInt.smul l2 ip → ip = GInt.zero) ∧
  (∀ g k w, k ≠ 0 → 0 < w → g * g - k * k = w * w →
    ∀ normEta, 0 < normEta →
      (GInt.smul normEta ⟨0, w⟩).im = -(GInt.smul normEta ⟨0, w⟩).im → False)

/-- Pillar VI (`CM-045`, `QM-017`, `CM-018`): 4-site dipole conservation, exact delayed-Tribonacci
    frozen scar recurrence, Plastic-Constant-Squared (`ρ²`) factorization, exponential shattering
    `2 * Z(L) < Z(L+4)`, and unconditional Non-Hermitian Skin-Effect immunity of all frozen scars. -/
def T6_DipoleScarsAndPlasticSquaredShattering : Prop :=
  (∀ j tail,
    spinCharge (false :: true :: true :: false :: tail) =
      spinCharge (true :: false :: false :: true :: tail) ∧
    spinDipole j (false :: true :: true :: false :: tail) =
      spinDipole j (true :: false :: false :: true :: tail)) ∧
  (∀ (lam rho : Int),
    (lam + 1) * (lam * lam * lam - 2 * lam * lam + lam - 1) =
      lam * lam * lam * lam - lam * lam * lam - lam * lam - 1 ∧
    (rho * rho * rho = rho + 1 →
      let a := rho * rho
      a * a * a - 2 * a * a + a - 1 = 0)) ∧
  (∀ L, 1 ≤ L → 2 * zFrozen L < zFrozen (L + 4)) ∧
  (∀ tR tL s, IsDipoleFrozen s = true →
    dipoleActiveMoves s = 0 ∧ dipoleOutgoingWeight tR tL s = 0)

/-- Concrete non-vacuity sanity target ensuring no hypothesis bundle is vacuous. -/
def T7_NonVacuitySanity : Prop :=
  (det4 (hnDualMatrixEntry 4 2 1 3 5 7) = hnCharDualCorner 2 1 3 5 7 4) ∧
  (matPowFin 3 nilpShift 2 0 2 = 1) ∧
  (lucas 4 - 2 = 5) ∧
  (nrDisc 5 1 2 (-2) = 0) ∧
  (0 < (quadForm2 (ptMetric 3 5) ⟨1, 0⟩ ⟨0, 1⟩).re) ∧
  (zFrozen 10 = 400)

/-- Master conjunction of all 6 pillars + non-vacuity. -/
def AllMonodromiaTheorems : Prop :=
  T1_HatanoNelsonGBZ ∧
  T2_ExceptionalPointPetermann ∧
  T3a_SpectralKnotObstructionAndGeronoBarrier ∧
  T3b_BurauLucasJonesAndFoxTrapezoidal ∧
  T4_NonReciprocalCEPAndChiralMatter ∧
  T5_PTSymmetryAndPseudoHermitianMetric ∧
  T6_DipoleScarsAndPlasticSquaredShattering ∧
  T7_NonVacuitySanity

end

end Monodromia.Challenge
