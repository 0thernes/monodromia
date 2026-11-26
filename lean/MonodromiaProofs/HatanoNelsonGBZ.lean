module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

public import MonodromiaProofs.Spec

/-!
# Pillar I — Non-Hermitian Skin Effect (NHSE), GBZ Similarity & Corner-Perturbation Catastrophe

Zero-Mathlib Lean 4.35.0 proofs for Mega-Atlas frontier `CM-018`.
-/

namespace Monodromia.HatanoNelsonGBZ

open Monodromia.Spec

@[expose] public section

/-- Entrywise cleared-denominator imaginary-gauge similarity:
    `(H_OBC · D)_{i,j} = (D · (r l A_path))_{i,j}` for ALL `N, r, l, i < N, j < N`. -/
theorem hn_obc_imaginary_gauge_similarity (N : Nat) (r l : Int) (i j : Nat)
    (hi : i < N) (hj : j < N) :
    hnOBC r l i j * gaugeDiag N r l j = gaugeDiag N r l i * symPath r l i j := by
  unfold hnOBC symPath gaugeDiag
  by_cases h1 : j = i + 1
  · subst h1
    have hsplit : N - 1 - i = (N - 1 - (i + 1)) + 1 := by omega
    simp only [↓reduceIte, hsplit, Int.pow_succ]
    grind
  · by_cases h2 : i = j + 1
    · subst h2
      have hsplit : N - 1 - j = (N - 1 - (j + 1)) + 1 := by omega
      simp only [h1, ↓reduceIte, hsplit, Int.pow_succ]
      grind
    · simp [h1, h2]

/-- Matrix-level similarity `(H_OBC · D)_{i, j} = (D · (r l A_path))_{i, j}` summed over `Fin N`. -/
theorem hn_obc_matrix_similarity (N : Nat) (r l : Int) (i j : Nat)
    (hi : i < N) (hj : j < N) :
    matMulFin N (hnOBC r l) (fun a b => if a = b then gaugeDiag N r l a else 0) i j =
    matMulFin N (fun a b => if a = b then gaugeDiag N r l a else 0) (symPath r l) i j := by
  have hL : ∀ k, k ≤ N →
      (List.range k).foldl
        (fun acc m => acc + hnOBC r l i m * (if m = j then gaugeDiag N r l m else 0)) 0 =
      if j < k then hnOBC r l i j * gaugeDiag N r l j else 0 := by
    intro k hk
    induction k with
    | zero => simp
    | succ k ih =>
      rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil, ih (by omega)]
      by_cases hkj : k = j
      · subst hkj; simp
      · have hlt : (j < k + 1) ↔ (j < k) := by omega
        by_cases hjlt : j < k <;> simp [hkj, hjlt, hlt]
  have hR : ∀ k, k ≤ N →
      (List.range k).foldl
        (fun acc m => acc + (if i = m then gaugeDiag N r l i else 0) * symPath r l m j) 0 =
      if i < k then gaugeDiag N r l i * symPath r l i j else 0 := by
    intro k hk
    induction k with
    | zero => simp
    | succ k ih =>
      rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil, ih (by omega)]
      by_cases hki : i = k
      · subst hki; simp
      · have hlt : (i < k + 1) ↔ (i < k) := by omega
        by_cases hilt : i < k <;> simp [hki, hilt, hlt]
  unfold matMulFin
  rw [hL N (Nat.le_refl N), hR N (Nat.le_refl N)]
  simp only [hi, hj, ↓reduceIte]
  exact hn_obc_imaginary_gauge_similarity N r l i j hi hj

/-- Exponential localization ratio between consecutive gauge sites: `l * D_i = r * D_{i+1}`. -/
theorem gauge_exponential_step (N : Nat) (r l : Int) (i : Nat) (hi : i + 1 < N) :
    l * gaugeDiag N r l i = r * gaugeDiag N r l (i + 1) := by
  unfold gaugeDiag
  have hsplit : N - 1 - i = (N - 1 - (i + 1)) + 1 := by omega
  rw [hsplit, Int.pow_succ, Int.pow_succ]
  grind

/-- Exact evaluation of `P_{2m}^OBC(0) = (-1)^m * (r * l)^{2m}` for ALL `m : Nat`. -/
theorem hn_obc_zero_even (r l : Int) : ∀ m : Nat,
    hnCharOBC r l 0 (2 * m) = (-1 : Int) ^ m * (r * l) ^ (2 * m)
  | 0 => by simp [hnCharOBC]
  | m + 1 => by
    have hstep : 2 * (m + 1) = 2 * m + 2 := by omega
    rw [hstep, hnCharOBC, hn_obc_zero_even r l m]
    simp only [Int.zero_mul, Int.zero_sub, Int.pow_succ]
    grind

/-- Exact zero-energy mode for EVERY odd chain length `N = 2m + 1`: `P_{2m+1}^OBC(0) = 0`. -/
theorem hn_obc_zero_odd (r l : Int) : ∀ m : Nat,
    hnCharOBC r l 0 (2 * m + 1) = 0
  | 0 => by simp [hnCharOBC]
  | m + 1 => by
    have hstep : 2 * (m + 1) + 1 = (2 * m + 1) + 2 := by omega
    rw [hstep, hnCharOBC, hn_obc_zero_odd r l m]
    simp

/-- Literal 3×3 determinant bridge matching `hnCharDualCorner` identically over `Int`. -/
theorem hn_dual_corner_det3 (r l epsR epsL lam : Int) :
    det3 (hnDualMatrixEntry 3 r l epsR epsL lam) = hnCharDualCorner r l epsR epsL lam 3 := by
  unfold det3 hnDualMatrixEntry hnOBC hnCharDualCorner
  simp only [hnCharOBC, Nat.reduceSub, Nat.reduceAdd, Nat.reduceMul, Nat.reduceEqDiff,
             and_false, false_and, ↓reduceIte, Int.pow_succ, Int.pow_zero]
  grind

/-- Literal 4×4 determinant bridge matching `hnCharDualCorner` identically over `Int`. -/
theorem hn_dual_corner_det4 (r l epsR epsL lam : Int) :
    det4 (hnDualMatrixEntry 4 r l epsR epsL lam) = hnCharDualCorner r l epsR epsL lam 4 := by
  unfold det4 det3 hnDualMatrixEntry hnOBC hnCharDualCorner
  simp only [hnCharOBC, Nat.reduceSub, Nat.reduceAdd, Nat.reduceMul, Nat.reduceEqDiff, Nat.reduceLT,
             and_false, false_and, ↓reduceIte, Int.pow_succ, Int.pow_zero]
  grind

/-- Exact cleared-denominator exponential corner-perturbation catastrophe for ALL even `N = 2m`. -/
theorem hn_exponential_corner_catastrophe (r l : Int) (m : Nat) (hm : 1 ≤ m) :
    r ^ (2 * m - 2) * hnCharOBC r l 0 (2 * m)
    - ((-1 : Int) ^ m * l ^ (2 * m)) * r ^ (2 * (2 * m - 1)) = 0 := by
  rw [hn_obc_zero_even r l m]
  have h1 : (r * l) ^ (2 * m) = r ^ (2 * m) * l ^ (2 * m) := Int.mul_pow
  rw [h1]
  have hexp : (2 * m - 2) + 2 * m = 2 * (2 * m - 1) := by omega
  have hpow : r ^ (2 * m - 2) * r ^ (2 * m) = r ^ (2 * (2 * m - 1)) := by
    rw [← Int.pow_add, hexp]
  grind

/-- Strict exponential decay of the critical boundary perturbation threshold whenever `0 < l < r`. -/
theorem hn_threshold_strict_exponential_decay (r l : Int) (hl : 0 < l) (hlr : l < r) :
    ∀ m : Nat, 1 ≤ m → l ^ (2 * m) < r ^ (2 * m) := by
  intro m hm
  have hr : 0 < r := Int.lt_trans hl hlr
  have hsq : l * l < r * r :=
    Int.lt_trans (Int.mul_lt_mul_of_pos_left hlr hl) (Int.mul_lt_mul_of_pos_right hlr hr)
  have hr2 : 0 < r * r := Int.mul_pos hr hr
  induction m with
  | zero => omega
  | succ k ih =>
    cases k with
    | zero =>
      simp only [Int.pow_succ, Int.pow_zero, Int.one_mul]
      exact hsq
    | succ k' =>
      have hprev := ih (by omega)
      have heqL : l ^ (2 * (k' + 2)) = l ^ (2 * (k' + 1)) * (l * l) := by
        have : 2 * (k' + 2) = 2 * (k' + 1) + 2 := by omega
        rw [this, Int.pow_succ, Int.pow_succ, Int.mul_assoc]
      have heqR : r ^ (2 * (k' + 2)) = r ^ (2 * (k' + 1)) * (r * r) := by
        have : 2 * (k' + 2) = 2 * (k' + 1) + 2 := by omega
        rw [this, Int.pow_succ, Int.pow_succ, Int.mul_assoc]
      rw [heqL, heqR]
      have hposL : 0 < l ^ (2 * (k' + 1)) := Int.pow_pos hl
      exact Int.lt_trans (Int.mul_lt_mul_of_pos_left hsq hposL)
                         (Int.mul_lt_mul_of_pos_right hprev hr2)

/-- Exact PBC specialization (`epsR = l^2, epsL = r^2`). -/
theorem hn_pbc_reduction (r l lam : Int) (N : Nat) (_hN : 2 ≤ N) :
    hnCharDualCorner r l (l * l) (r * r) lam N =
    hnCharOBC r l lam N - (r * l) ^ 2 * hnCharOBC r l lam (N - 2)
    - (l * l * r ^ (2 * (N - 1)) + r * r * l ^ (2 * (N - 1))) := by
  unfold hnCharDualCorner
  simp only [Int.pow_succ, Int.pow_zero, Int.one_mul]
  grind

end

end Monodromia.HatanoNelsonGBZ
