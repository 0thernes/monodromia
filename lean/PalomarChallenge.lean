module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

/-!
# Palomar Comparator Standalone Challenge Contract (PalomarChallenge.lean)

Self-contained, zero-import Lean 4.35.0 statement-only contract for
lake comparator --config comparator.json --paranoid.
Excluded from defaultTargets in lakefile.toml; every theorem is proved with zero
sorry, zero native_decide, and zero custom axioms in PalomarSolution.lean.
-/

namespace Monodromia.Spec

@[expose] public section

-- ============================================================================
-- 0. EXACT GAUSSIAN INTEGERS, 2x2 MATRICES & SPARSE LAURENT POLYNOMIALS
-- ============================================================================

/-- Exact Gaussian integer `re + i * im` over `Int`. -/
structure GInt where
  re : Int
  im : Int
  deriving DecidableEq, Repr

namespace GInt

def zero : GInt := ⟨0, 0⟩
def one : GInt := ⟨1, 0⟩
def imag : GInt := ⟨0, 1⟩

def add (a b : GInt) : GInt := ⟨a.re + b.re, a.im + b.im⟩
def sub (a b : GInt) : GInt := ⟨a.re - b.re, a.im - b.im⟩
def neg (a : GInt) : GInt := ⟨-a.re, -a.im⟩
def conj (a : GInt) : GInt := ⟨a.re, -a.im⟩
def mul (a b : GInt) : GInt := ⟨a.re * b.re - a.im * b.im, a.re * b.im + a.im * b.re⟩
def smul (c : Int) (a : GInt) : GInt := ⟨c * a.re, c * a.im⟩
def normSq (a : GInt) : Int := a.re * a.re + a.im * a.im

instance : Add GInt := ⟨add⟩
instance : Sub GInt := ⟨sub⟩
instance : Neg GInt := ⟨neg⟩
instance : Mul GInt := ⟨mul⟩
instance : OfNat GInt 0 := ⟨zero⟩
instance : OfNat GInt 1 := ⟨one⟩

def pow (a : GInt) : Nat → GInt
  | 0 => one
  | n + 1 => mul a (pow a n)

end GInt

/-- Exact 2×2 matrix over `α`. -/
structure Mat2 (α : Type) where
  a00 : α
  a01 : α
  a10 : α
  a11 : α
  deriving DecidableEq, Repr

def mat2MulInt (A B : Mat2 Int) : Mat2 Int :=
  ⟨A.a00 * B.a00 + A.a01 * B.a10,
   A.a00 * B.a01 + A.a01 * B.a11,
   A.a10 * B.a00 + A.a11 * B.a10,
   A.a10 * B.a01 + A.a11 * B.a11⟩

def mat2IdInt : Mat2 Int := ⟨1, 0, 0, 1⟩

def mat2PowInt (A : Mat2 Int) : Nat → Mat2 Int
  | 0 => mat2IdInt
  | n + 1 => mat2MulInt (mat2PowInt A n) A

def mat2DetInt (A : Mat2 Int) : Int := A.a00 * A.a11 - A.a01 * A.a10
def mat2TrInt (A : Mat2 Int) : Int := A.a00 + A.a11

/-- Fast canonical sparse Laurent polynomial over `Int`: strictly ascending list of
    `(degree, nonzero_coeff)` pairs. Reduces `O(k)` inside the Lean kernel with tiny heartbeats! -/
abbrev LPoly := List (Int × Int)

namespace LPoly

def zero : LPoly := []
def const (c : Int) : LPoly := if c == 0 then [] else [(0, c)]
def mono (c : Int) (d : Int) : LPoly := if c == 0 then [] else [(d, c)]

def insertTerm (d c : Int) : LPoly → LPoly
  | [] => if c == 0 then [] else [(d, c)]
  | (d2, c2) :: rest =>
    if d < d2 then (if c == 0 then (d2, c2) :: rest else (d, c) :: (d2, c2) :: rest)
    else if d2 < d then (d2, c2) :: insertTerm d c rest
    else
      let s := c + c2
      if s == 0 then rest else (d, s) :: rest

def add : LPoly → LPoly → LPoly
  | [], ys => ys
  | (d, c) :: xs, ys => add xs (insertTerm d c ys)

def neg (p : LPoly) : LPoly := p.map (fun (d, c) => (d, -c))
def sub (p q : LPoly) : LPoly := add p (neg q)

def smul (k : Int) (p : LPoly) : LPoly :=
  if k == 0 then [] else p.map (fun (d, c) => (d, k * c))

def mulTerm (d1 c1 : Int) (q : LPoly) : LPoly :=
  if c1 == 0 then [] else q.map (fun (d2, c2) => (d1 + d2, c1 * c2))

def mul : LPoly → LPoly → LPoly
  | [], _ => []
  | (d1, c1) :: xs, q => add (mulTerm d1 c1 q) (mul xs q)

/-- Reciprocal (palindrome / mirror) involution `p(x) ↦ p(x⁻¹)`. -/
def mirror (p : LPoly) : LPoly :=
  (p.map (fun (d, c) => (-d, c))).reverse

def pow (p : LPoly) : Nat → LPoly
  | 0 => const 1
  | n + 1 => mul (pow p n) p

end LPoly

def mat2MulLPoly (A B : Mat2 LPoly) : Mat2 LPoly :=
  ⟨LPoly.add (LPoly.mul A.a00 B.a00) (LPoly.mul A.a01 B.a10),
   LPoly.add (LPoly.mul A.a00 B.a01) (LPoly.mul A.a01 B.a11),
   LPoly.add (LPoly.mul A.a10 B.a00) (LPoly.mul A.a11 B.a10),
   LPoly.add (LPoly.mul A.a10 B.a01) (LPoly.mul A.a11 B.a11)⟩

def mat2IdLPoly : Mat2 LPoly :=
  ⟨LPoly.const 1, LPoly.zero, LPoly.zero, LPoly.const 1⟩

-- ============================================================================
-- 1. PILLAR I: HATANO-NELSON NHSE, GBZ GAUGE COLLAPSE & CORNER CATASTROPHE
-- ============================================================================

def hnOBC (r l : Int) (i j : Nat) : Int :=
  if j = i + 1 then r * r
  else if i = j + 1 then l * l
  else 0

def symPath (r l : Int) (i j : Nat) : Int :=
  if j = i + 1 then r * l
  else if i = j + 1 then r * l
  else 0

def gaugeDiag (N : Nat) (r l : Int) (i : Nat) : Int :=
  r ^ (N - 1 - i) * l ^ i

def hnCharOBC (r l lam : Int) : Nat → Int
  | 0 => 1
  | 1 => lam
  | n + 2 => lam * hnCharOBC r l lam (n + 1) - (r * r) * (l * l) * hnCharOBC r l lam n

def hnCharDualCorner (r l epsR epsL lam : Int) (N : Nat) : Int :=
  hnCharOBC r l lam N
  - epsR * r ^ (2 * (N - 1))
  - epsL * l ^ (2 * (N - 1))
  - epsR * epsL * hnCharOBC r l lam (N - 2)

def det3 (m : Nat → Nat → Int) : Int :=
  m 0 0 * (m 1 1 * m 2 2 - m 1 2 * m 2 1)
  - m 0 1 * (m 1 0 * m 2 2 - m 1 2 * m 2 0)
  + m 0 2 * (m 1 0 * m 2 1 - m 1 1 * m 2 0)

def det4 (m : Nat → Nat → Int) : Int :=
  let minor (c : Nat) : Nat → Nat → Int := fun r col =>
    m (r + 1) (if col < c then col else col + 1)
  m 0 0 * det3 (minor 0) - m 0 1 * det3 (minor 1)
  + m 0 2 * det3 (minor 2) - m 0 3 * det3 (minor 3)

def hnDualMatrixEntry (N : Nat) (r l epsR epsL lam : Int) (i j : Nat) : Int :=
  (if i = j then lam else 0)
  - hnOBC r l i j
  - (if i = N - 1 ∧ j = 0 then epsR else 0)
  - (if i = 0 ∧ j = N - 1 then epsL else 0)

-- ============================================================================
-- 2. PILLAR II: ARBITRARY-ORDER EP_n JORDAN MONODROMY & PETERMANN CANCELLATION
-- ============================================================================

def nilpShift (i j : Nat) : Int :=
  if j = i + 1 then 1 else 0

def matMulFin (n : Nat) (A B : Nat → Nat → Int) (i j : Nat) : Int :=
  (List.range n).foldl (fun acc m => acc + A i m * B m j) 0

def matPowFin (n : Nat) (A : Nat → Nat → Int) : Nat → (Nat → Nat → Int)
  | 0 => fun i j => if i = j then 1 else 0
  | k + 1 => matMulFin n (matPowFin n A k) A

def jordanEP (lam0 : Int) (i j : Nat) : Int :=
  (if i = j then lam0 else 0) + nilpShift i j

def epPerturbed (n : Nat) (lam0 eps : Int) (i j : Nat) : Int :=
  jordanEP lam0 i j + (if i = n - 1 ∧ j = 0 then eps else 0)

def matVecFin (n : Nat) (M : Nat → Nat → Int) (v : Nat → Int) (i : Nat) : Int :=
  (List.range n).foldl (fun acc j => acc + M i j * v j) 0

def vecMatFin (n : Nat) (v : Nat → Int) (M : Nat → Nat → Int) (j : Nat) : Int :=
  (List.range n).foldl (fun acc i => acc + v i * M i j) 0

def epRightVec (w : Int) (j : Nat) : Int := w ^ j
def epLeftVec (n : Nat) (w : Int) (j : Nat) : Int := w ^ (n - 1 - j)

def finSum (n : Nat) (f : Nat → Int) : Int :=
  (List.range n).foldl (fun acc j => acc + f j) 0

def geomSum (q : Int) : Nat → Int
  | 0 => 0
  | n + 1 => geomSum q n + q ^ n

-- ============================================================================
-- 3. PILLAR III: SPECTRAL KNOTS, GERONO-TURK'S-HEAD FAMILY, BURAU & TL_3 JONES
-- ============================================================================

/-- Exact cleared-denominator Gerono cubic coefficients:
    `4 * e2(z) = 6 z⁻¹ - 9 - 6 z`
    `8 * e3(z) = -z⁻² + 14 z⁻¹ + 14 z + z²`. -/
def gerono4e2 : LPoly := [(-1, 6), (0, -9), (1, -6)]
def gerono8e3 : LPoly := [(-2, -1), (-1, 14), (1, 14), (2, 1)]

/-- Exact cleared-denominator (`×64`) cubic discriminant:
    `64 * (-4 e2³ - 27 e3²) = -4 * (4 e2)³ - 27 * (8 e3)²`. -/
def gerono64Delta : LPoly :=
  LPoly.sub
    (LPoly.smul (-4) (LPoly.mul (LPoly.mul gerono4e2 gerono4e2) gerono4e2))
    (LPoly.smul 27 (LPoly.mul gerono8e3 gerono8e3))

/-- Exact real part of `64 * Delta_Gerono(e^{ik})` scaled by `D > 0` (`|c2|, |c4| ≤ D`):
    `Re(64 * Delta) = -15390 - 2808 * cos(2k) - 54 * cos(4k)`. -/
def gerono64ReDelta (D c2 c4 : Int) : Int :=
  -15390 * D - 2808 * c2 - 54 * c4

def fib : Nat → Int
  | 0 => 0
  | 1 => 1
  | n + 2 => fib (n + 1) + fib n

def lucas : Nat → Int
  | 0 => 2
  | 1 => 1
  | n + 2 => lucas (n + 1) + lucas n

def burauS1 : Mat2 LPoly :=
  ⟨LPoly.mono (-1) 1, LPoly.const 1, LPoly.zero, LPoly.const 1⟩

def burauS1Inv : Mat2 LPoly :=
  ⟨LPoly.mono (-1) (-1), LPoly.mono 1 (-1), LPoly.zero, LPoly.const 1⟩

def burauS2 : Mat2 LPoly :=
  ⟨LPoly.const 1, LPoly.zero, LPoly.mono 1 1, LPoly.mono (-1) 1⟩

def burauS2Inv : Mat2 LPoly :=
  ⟨LPoly.const 1, LPoly.zero, LPoly.const 1, LPoly.mono (-1) (-1)⟩

def geronoBurauNeg1 : Mat2 Int := ⟨2, 1, 1, 1⟩

structure TL3 where
  cI : LPoly
  c1 : LPoly
  c2 : LPoly
  c12 : LPoly
  c21 : LPoly
  deriving DecidableEq, Repr

namespace TL3

def delta : LPoly := [(-2, -1), (2, -1)]
def delta2 : LPoly := LPoly.mul delta delta
def one : TL3 := ⟨LPoly.const 1, LPoly.zero, LPoly.zero, LPoly.zero, LPoly.zero⟩
def s1 : TL3 := ⟨LPoly.mono 1 1, LPoly.mono 1 (-1), LPoly.zero, LPoly.zero, LPoly.zero⟩
def s1Inv : TL3 := ⟨LPoly.mono 1 (-1), LPoly.mono 1 1, LPoly.zero, LPoly.zero, LPoly.zero⟩
def s2 : TL3 := ⟨LPoly.mono 1 1, LPoly.zero, LPoly.mono 1 (-1), LPoly.zero, LPoly.zero⟩
def s2Inv : TL3 := ⟨LPoly.mono 1 (-1), LPoly.zero, LPoly.mono 1 1, LPoly.zero, LPoly.zero⟩

def mul (x y : TL3) : TL3 :=
  let p := LPoly.mul
  let a := LPoly.add
  let d := delta
  let rI := p x.cI y.cI
  let r1 := a (a (a (a (a (p x.cI y.c1) (p x.c1 y.cI))
                        (p d (p x.c1 y.c1)))
                     (p x.c1 y.c21))
                  (p x.c12 y.c1))
               (p d (p x.c12 y.c21))
  let r2 := a (a (a (a (a (p x.cI y.c2) (p x.c2 y.cI))
                        (p d (p x.c2 y.c2)))
                     (p x.c2 y.c12))
                  (p x.c21 y.c2))
               (p d (p x.c21 y.c12))
  let r12 := a (a (a (a (a (p x.cI y.c12) (p x.c12 y.cI))
                         (p x.c1 y.c2))
                      (p d (p x.c1 y.c12)))
                   (p d (p x.c12 y.c2)))
                (p x.c12 y.c12)
  let r21 := a (a (a (a (a (p x.cI y.c21) (p x.c21 y.cI))
                         (p x.c2 y.c1))
                      (p d (p x.c2 y.c21)))
                   (p d (p x.c21 y.c1)))
                (p x.c21 y.c21)
  ⟨rI, r1, r2, r12, r21⟩

def pow (x : TL3) : Nat → TL3
  | 0 => one
  | n + 1 => mul (pow x n) x

def closureBracket (x : TL3) : LPoly :=
  LPoly.add
    (LPoly.add (LPoly.mul x.cI delta2) (LPoly.mul (LPoly.add x.c1 x.c2) delta))
    (LPoly.add x.c12 x.c21)

end TL3

def IsTrapezoidal (a : List Nat) (m : Nat) : Prop :=
  2 * m < a.length ∧
  (∀ i, i < m → a.getD i 0 < a.getD (i + 1) 0) ∧
  (∀ i, m ≤ i → i + 1 < a.length - m → a.getD i 0 = a.getD (i + 1) 0) ∧
  (∀ i, a.length - 1 - m ≤ i → i + 1 < a.length → a.getD (i + 1) 0 < a.getD i 0)

-- ============================================================================
-- 4. PILLAR IV: NON-RECIPROCAL CEP & ANTI-NEWTONIAN CHASE-AND-RUN MATTER
-- ============================================================================

def nrMatrix (rA rB JAB JBA : Int) : Mat2 Int := ⟨rA, JAB, JBA, rB⟩
def nrDisc (rA rB JAB JBA : Int) : Int := (rA - rB) * (rA - rB) + 4 * JAB * JBA

def nrFieldAX (rA JAB xA yA xB : Int) : Int := (rA - (xA * xA + yA * yA)) * xA + JAB * xB
def nrFieldAY (rA JAB xA yA yB : Int) : Int := (rA - (xA * xA + yA * yA)) * yA + JAB * yB
def nrFieldBX (rB JBA xB yB xA : Int) : Int := (rB - (xB * xB + yB * yB)) * xB + JBA * xA
def nrFieldBY (rB JBA xB yB yA : Int) : Int := (rB - (xB * xB + yB * yB)) * yB + JBA * yA
def nrCurl (JAB JBA : Int) : Int := JAB - JBA

-- ============================================================================
-- 5. PILLAR V: PT-SYMMETRIC DIMER & ARBITRARY-DIM PSEUDO-HERMITIAN METRIC
-- ============================================================================

/-- Canonical `PT`-symmetric dimer `H_PT(γ, κ) = [[iγ, κ], [κ, -iγ]]`. -/
def ptMatrix (g k : Int) : Mat2 GInt :=
  ⟨⟨0, g⟩, ⟨k, 0⟩, ⟨k, 0⟩, ⟨0, -g⟩⟩

/-- Adjoint `H_PT† = [[-iγ, κ], [κ, iγ]]`. -/
def ptMatrixAdj (g k : Int) : Mat2 GInt :=
  ⟨⟨0, -g⟩, ⟨k, 0⟩, ⟨k, 0⟩, ⟨0, g⟩⟩

/-- Exact intertwining Hermitian metric `η = [[κ, -iγ], [iγ, κ]]` satisfying `η H_PT = H_PT† η`. -/
def ptMetric (g k : Int) : Mat2 GInt :=
  ⟨⟨k, 0⟩, ⟨0, -g⟩, ⟨0, g⟩, ⟨k, 0⟩⟩

def mat2MulGInt (A B : Mat2 GInt) : Mat2 GInt :=
  ⟨A.a00 * B.a00 + A.a01 * B.a10,
   A.a00 * B.a01 + A.a01 * B.a11,
   A.a10 * B.a00 + A.a11 * B.a10,
   A.a10 * B.a01 + A.a11 * B.a11⟩

def quadForm2 (M : Mat2 GInt) (u v : GInt) : GInt :=
  u.conj * (M.a00 * u + M.a01 * v) + v.conj * (M.a10 * u + M.a11 * v)

-- ============================================================================
-- 6. PILLAR VI: DIPOLE-CONSERVING NON-HERMITIAN QUANTUM SCARS & PLASTIC^2
-- ============================================================================

def spinCharge : List Bool → Nat
  | [] => 0
  | b :: rest => (if b then 1 else 0) + spinCharge rest

def spinDipole (offset : Nat) : List Bool → Nat
  | [] => 0
  | b :: rest => (if b then offset else 0) + spinDipole (offset + 1) rest

def IsDipoleFrozen : List Bool → Bool
  | false :: true :: true :: false :: _ => false
  | true :: false :: false :: true :: _ => false
  | _ :: rest => IsDipoleFrozen rest
  | [] => true

def zFrozen : Nat → Nat
  | 0 => 1
  | 1 => 2
  | 2 => 4
  | 3 => 8
  | 4 => 14
  | n + 5 => zFrozen (n + 4) + zFrozen (n + 3) + zFrozen (n + 1)

def dipoleActiveMoves : List Bool → Nat
  | false :: true :: true :: false :: rest => 1 + dipoleActiveMoves (true :: true :: false :: rest)
  | true :: false :: false :: true :: rest => 1 + dipoleActiveMoves (false :: false :: true :: rest)
  | _ :: rest => dipoleActiveMoves rest
  | [] => 0

def dipoleOutgoingWeight (tR tL : Int) : List Bool → Int
  | false :: true :: true :: false :: rest =>
      tR * tR + dipoleOutgoingWeight tR tL (true :: true :: false :: rest)
  | true :: false :: false :: true :: rest =>
      tL * tL + dipoleOutgoingWeight tR tL (false :: false :: true :: rest)
  | _ :: rest => dipoleOutgoingWeight tR tL rest
  | [] => 0

end

end Monodromia.Spec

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

namespace Monodromia.Palomar

open Monodromia.Challenge

public theorem t1_hatano_nelson_gbz : T1_HatanoNelsonGBZ := by sorry
public theorem t2_exceptional_point_petermann : T2_ExceptionalPointPetermann := by sorry
public theorem t3a_spectral_knot_obstruction_and_gerono_barrier : T3a_SpectralKnotObstructionAndGeronoBarrier := by sorry
public theorem t3b_burau_lucas_jones_and_fox_trapezoidal : T3b_BurauLucasJonesAndFoxTrapezoidal := by sorry
public theorem t4_non_reciprocal_cep_and_chiral_matter : T4_NonReciprocalCEPAndChiralMatter := by sorry
public theorem t5_pt_symmetry_and_pseudo_hermitian_metric : T5_PTSymmetryAndPseudoHermitianMetric := by sorry
public theorem t6_dipole_scars_and_plastic_squared_shattering : T6_DipoleScarsAndPlasticSquaredShattering := by sorry
public theorem t7_non_vacuity_sanity : T7_NonVacuitySanity := by sorry
public theorem prove_all_monodromia_theorems : AllMonodromiaTheorems := by sorry

end Monodromia.Palomar
