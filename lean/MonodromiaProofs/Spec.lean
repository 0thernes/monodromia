module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

/-!
# Monodromia Core Specification (`MonodromiaProofs.Spec`)

Pure, zero-Mathlib, zero-`sorry` definitions shared across all six theorem pillars
and the isolated Palomar `Challenge` / `Solution` comparator contract.
-/

namespace Monodromia.Spec

@[expose] public section

-- ============================================================================
-- 0. EXACT GAUSSIAN INTEGERS, 2x2 MATRICES & SPARSE LAURENT POLYNOMIALS
-- ============================================================================

/-- Elementary non-negativity of squares over `Int` (zero-Mathlib helper). -/
theorem int_sq_nonneg (x : Int) : 0 ≤ x * x := by
  by_cases hx : 0 ≤ x
  · exact Int.mul_nonneg hx hx
  · have hneg : 0 ≤ -x := by omega
    have hmul : 0 ≤ (-x) * (-x) := Int.mul_nonneg hneg hneg
    have heq : (-x) * (-x) = x * x := Int.neg_mul_neg x x
    omega

/-- Strict positivity of nonzero squares over `Int`. -/
theorem int_sq_pos_of_ne_zero (x : Int) (hx : x ≠ 0) : 0 < x * x := by
  by_cases hp : 0 < x
  · exact Int.mul_pos hp hp
  · have hn : 0 < -x := by omega
    have hm : 0 < (-x) * (-x) := Int.mul_pos hn hn
    have heq : (-x) * (-x) = x * x := Int.neg_mul_neg x x
    omega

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
