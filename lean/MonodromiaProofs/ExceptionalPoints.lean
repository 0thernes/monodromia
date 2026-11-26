module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

public import MonodromiaProofs.Spec

/-!
# Pillar II — Higher-Order Exceptional Points (`EP_n`), Jordan Defectiveness,
  Cyclic Puiseux Monodromy & Universal Petermann–Sensitivity Exact Cancellation

Zero-Mathlib Lean 4.35.0 proofs for Mega-Atlas frontier `CM-018`.
-/

namespace Monodromia.ExceptionalPoints

open Monodromia.Spec

@[expose] public section

/-- Helper: adding a constant `init` to a foldl sum lifts out cleanly. -/
theorem foldl_add_shift {α : Type} (f : α → Int) :
    ∀ (xs : List α) (init : Int),
      xs.foldl (fun acc x => acc + f x) init = init + xs.foldl (fun acc x => acc + f x) 0
  | [], init => by simp
  | x :: xs, init => by
    simp only [List.foldl_cons, Int.zero_add]
    rw [foldl_add_shift f xs (init + f x), foldl_add_shift f xs (f x)]
    grind

/-- Exact entry of the `k`-th power of the `n × n` superdiagonal shift `N_n`. -/
theorem nilpShift_pow_entry (n : Nat) :
    ∀ k i j, i < n → j < n →
      matPowFin n nilpShift k i j = if j = i + k then 1 else 0
  | 0, i, j, _, _ => by
    by_cases h : i = j
    · subst h; simp [matPowFin]
    · have h' : j ≠ i := fun heq => h heq.symm
      simp [matPowFin, h, h']
  | k + 1, i, j, hi, hj => by
    unfold matPowFin matMulFin
    have hfold : ∀ m, m ≤ n →
        (List.range m).foldl
          (fun acc r => acc + matPowFin n nilpShift k i r * nilpShift r j) 0 =
        if i + k < m ∧ j = i + k + 1 then 1 else 0 := by
      intro m hm
      induction m with
      | zero => simp
      | succ m ih =>
        rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil,
            ih (by omega), nilpShift_pow_entry n k i m hi (by omega)]
        unfold nilpShift
        by_cases hm1 : m = i + k
        · subst hm1
          have hnot : ¬ (i + k < i + k) := by omega
          have hlt : i + k < i + k + 1 := by omega
          by_cases hjm : j = i + k + 1 <;> simp [hjm, hnot, hlt]
        · have heq : (i + k < m + 1) ↔ (i + k < m) := by omega
          by_cases hlt : i + k < m <;> by_cases hjm : j = i + k + 1 <;> simp [hm1, hlt, hjm, heq]
    rw [hfold n (Nat.le_refl n)]
    by_cases hjeq : j = i + (k + 1)
    · have hlt : i + k < n := by omega
      have hassoc : i + (k + 1) = i + k + 1 := by omega
      simp [hjeq, hlt, hassoc]
    · have hnot : ¬ (i + k < n ∧ j = i + k + 1) := by omega
      simp [hjeq, hnot]

/-- Exact `n`-nilpotency of the `EP_n` Jordan shift: `(N_n)^n = 0`. -/
theorem ep_nilpotent_order_n (n : Nat) (i j : Nat) (hi : i < n) (hj : j < n) :
    matPowFin n nilpShift n i j = 0 := by
  rw [nilpShift_pow_entry n n i j hi hj]
  have hne : j ≠ i + n := by omega
  simp [hne]

/-- Minimal nilpotency witness: `(N_n)^{n-1}_{0, n-1} = 1 ≠ 0` for every `n ≥ 1`. -/
theorem ep_nilpotent_sharp_corner (n : Nat) (hn : 1 ≤ n) :
    matPowFin n nilpShift (n - 1) 0 (n - 1) = 1 := by
  rw [nilpShift_pow_entry n (n - 1) 0 (n - 1) (by omega) (by omega)]
  simp

/-- Matrix-vector action of `J_n(lam0)` on any vector `v`. -/
theorem jordanEP_matVec (n : Nat) (lam0 : Int) (v : Nat → Int) (i : Nat) (hi : i < n) :
    matVecFin n (jordanEP lam0) v i = lam0 * v i + (if i + 1 < n then v (i + 1) else 0) := by
  unfold matVecFin
  have hfold : ∀ m, m ≤ n →
      (List.range m).foldl (fun acc j => acc + jordanEP lam0 i j * v j) 0 =
      (if i < m then lam0 * v i else 0) + (if i + 1 < m then v (i + 1) else 0) := by
    intro m hm
    induction m with
    | zero => simp
    | succ m ih =>
      rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil, ih (by omega)]
      unfold jordanEP nilpShift
      by_cases h1 : i = m
      · subst h1
        have hnot : ¬ (i + 1 < i) := by omega
        have hnot2 : ¬ (i + 1 < i + 1) := by omega
        simp [hnot, hnot2]
      · by_cases h2 : m = i + 1
        · subst h2
          have hlt1 : i < i + 1 := by omega
          have hlt2 : i < i + 1 + 1 := by omega
          simp [hlt1, hlt2]
        · have c1 : (i < m + 1) ↔ (i < m) := by omega
          have c2 : (i + 1 < m + 1) ↔ (i + 1 < m) := by omega
          by_cases a : i < m <;> by_cases b : i + 1 < m <;> simp [h1, h2, a, b, c1, c2]
  rw [hfold n (Nat.le_refl n)]
  simp [hi]

/-- Total eigenvector coalescence at `EP_n`: geometric eigenspace is strictly 1-dimensional. -/
theorem ep_eigenspace_strictly_1d (n : Nat) (lam0 : Int) (v : Nat → Int)
    (heig : ∀ i, i < n → matVecFin n (jordanEP lam0) v i = lam0 * v i) :
    ∀ j, 1 ≤ j → j < n → v j = 0 := by
  intro j hj1 hjn
  have hi : j - 1 < n := by omega
  have hact := heig (j - 1) hi
  rw [jordanEP_matVec n lam0 v (j - 1) hi] at hact
  have hj1' : j - 1 + 1 = j := by omega
  rw [hj1'] at hact
  simp only [hjn, ↓reduceIte] at hact
  omega

/-- Exact action of the cyclic-perturbed `EP_n` matrix `J_n(lam0) + eps E_{n-1, 0}` on `v`. -/
theorem epPerturbed_matVec (n : Nat) (lam0 eps : Int) (v : Nat → Int) (i : Nat)
    (hn : 1 ≤ n) (hi : i < n) :
    matVecFin n (epPerturbed n lam0 eps) v i =
    lam0 * v i + (if i + 1 < n then v (i + 1) else 0) + (if i = n - 1 then eps * v 0 else 0) := by
  unfold matVecFin
  have hfold : ∀ m, m ≤ n →
      (List.range m).foldl (fun acc j => acc + epPerturbed n lam0 eps i j * v j) 0 =
      (List.range m).foldl (fun acc j => acc + jordanEP lam0 i j * v j) 0 +
      (if i = n - 1 ∧ 0 < m then eps * v 0 else 0) := by
    intro m hm
    induction m with
    | zero => simp
    | succ m ih =>
      rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil,
          List.foldl_append, List.foldl_cons, List.foldl_nil, ih (by omega)]
      unfold epPerturbed
      cases m with
      | zero =>
        by_cases hlast : i = n - 1
        · simp [hlast]; grind
        · simp [hlast]
      | succ m' =>
        have hpos : 0 < m' + 1 := by omega
        have hpos2 : 0 < m' + 2 := by omega
        by_cases hlast : i = n - 1 <;> simp [hlast, hpos, hpos2] <;> grind
  rw [hfold n (Nat.le_refl n)]
  have hj := jordanEP_matVec n lam0 v i hi
  unfold matVecFin at hj
  rw [hj]
  have hn0 : 0 < n := by omega
  by_cases hlast : i = n - 1 <;> simp [hlast, hn0]

/-- Exact right eigenvector theorem for cyclic `EP_n` Puiseux branch `ω^n = ε`. -/
theorem ep_puiseux_right_eigenvector (n : Nat) (lam0 w : Int) (hn : 1 ≤ n) :
    ∀ i, i < n →
      matVecFin n (epPerturbed n lam0 (w ^ n)) (epRightVec w) i =
      (lam0 + w) * epRightVec w i := by
  intro i hi
  rw [epPerturbed_matVec n lam0 (w ^ n) (epRightVec w) i hn hi]
  unfold epRightVec
  by_cases hlast : i = n - 1
  · subst hlast
    have hnot : ¬ (n - 1 + 1 < n) := by omega
    have hpow : w ^ n = w ^ (n - 1) * w := by
      cases n with
      | zero => omega
      | succ m => simp [Int.pow_succ]
    simp only [hnot, ↓reduceIte, Int.pow_zero, Int.mul_one, hpow]
    grind
  · have hlt : i + 1 < n := by omega
    simp only [hlt, hlast, ↓reduceIte, Int.pow_succ]
    grind

/-- Exact left eigenvector theorem for cyclic `EP_n` Puiseux branch `ω^n = ε`. -/
theorem ep_puiseux_left_eigenvector (n : Nat) (lam0 w : Int) (hn : 1 ≤ n) :
    ∀ j, j < n →
      vecMatFin n (epLeftVec n w) (epPerturbed n lam0 (w ^ n)) j =
      (lam0 + w) * epLeftVec n w j := by
  intro j hj
  unfold vecMatFin
  have hfold : ∀ m, m ≤ n →
      (List.range m).foldl (fun acc i => acc + epLeftVec n w i * epPerturbed n lam0 (w ^ n) i j) 0 =
      (if j < m then epLeftVec n w j * lam0 else 0)
      + (if 1 ≤ j ∧ j - 1 < m then epLeftVec n w (j - 1) else 0)
      + (if j = 0 ∧ n - 1 < m then epLeftVec n w (n - 1) * w ^ n else 0) := by
    intro m hm
    induction m with
    | zero => simp
    | succ m ih =>
      rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil, ih (by omega)]
      unfold epPerturbed jordanEP nilpShift
      have hd1 : (if j < m + 1 then epLeftVec n w j * lam0 else 0) -
                 (if j < m then epLeftVec n w j * lam0 else 0) =
                 epLeftVec n w m * (if m = j then lam0 else 0) := by
        by_cases hmj : m = j
        · subst hmj; simp
        · have c : (j < m + 1) ↔ (j < m) := by omega
          by_cases hlt : j < m <;> simp [hmj, hlt, c]
      have hd2 : (if 1 ≤ j ∧ j - 1 < m + 1 then epLeftVec n w (j - 1) else 0) -
                 (if 1 ≤ j ∧ j - 1 < m then epLeftVec n w (j - 1) else 0) =
                 epLeftVec n w m * (if j = m + 1 then 1 else 0) := by
        by_cases hsucc : j = m + 1
        · subst hsucc
          have h1 : 1 ≤ m + 1 := by omega
          simp [h1]
        · by_cases hlt : 1 ≤ j ∧ j - 1 < m
          · have hlt' : 1 ≤ j ∧ j - 1 < m + 1 := by omega
            simp [hsucc, hlt, hlt']
          · have hlt' : ¬ (1 ≤ j ∧ j - 1 < m + 1) := by omega
            simp [hsucc, hlt, hlt']
      have hd3 : (if j = 0 ∧ n - 1 < m + 1 then epLeftVec n w (n - 1) * w ^ n else 0) -
                 (if j = 0 ∧ n - 1 < m then epLeftVec n w (n - 1) * w ^ n else 0) =
                 epLeftVec n w m * (if m = n - 1 ∧ j = 0 then w ^ n else 0) := by
        by_cases hc : m = n - 1 ∧ j = 0
        · obtain ⟨h1, h2⟩ := hc
          subst h1; subst h2; simp
        · by_cases hlt : j = 0 ∧ n - 1 < m
          · have hlt' : j = 0 ∧ n - 1 < m + 1 := by omega
            have hmne : m ≠ n - 1 := by omega
            simp [hlt, hlt', hmne]
          · have hlt' : ¬ (j = 0 ∧ n - 1 < m + 1) := by omega
            simp [hc, hlt, hlt']
      grind
  rw [hfold n (Nat.le_refl n)]
  unfold epLeftVec
  by_cases hj0 : j = 0
  · subst hj0
    have hpow : w ^ n = w ^ (n - 1) * w := by
      cases n with
      | zero => omega
      | succ m => simp [Int.pow_succ]
    have hlt1 : 0 < n := by omega
    have hlt2 : n - 1 < n := by omega
    simp only [hlt1, hlt2, Nat.sub_self, Nat.sub_zero, Int.pow_zero, Int.one_mul, ↓reduceIte,
               Nat.not_le_of_lt (Nat.zero_lt_one), false_and, hpow]
    grind
  · have hge1 : 1 ≤ j := by omega
    have hsub : j - 1 < n := by omega
    have hexp : n - 1 - (j - 1) = (n - 1 - j) + 1 := by omega
    simp only [hj, hj0, hge1, hsub, and_self, false_and, ↓reduceIte, hexp, Int.pow_succ]
    grind

/-- Exact biorthogonal inner product `⟨v_L, v_R⟩ = n * w^(n-1)`. -/
theorem ep_biorthogonal_inner_product (n : Nat) (w : Int) :
    finSum n (fun j => epLeftVec n w j * epRightVec w j) = (n : Int) * w ^ (n - 1) := by
  unfold finSum epLeftVec epRightVec
  have hfold : ∀ m, m ≤ n →
      (List.range m).foldl (fun acc j => acc + w ^ (n - 1 - j) * w ^ j) 0 =
      (m : Int) * w ^ (n - 1) := by
    intro m hm
    induction m with
    | zero => simp
    | succ m ih =>
      rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil, ih (by omega)]
      have hadd : (n - 1 - m) + m = n - 1 := by omega
      rw [← Int.pow_add, hadd]
      have hcast : ((m + 1 : Nat) : Int) = (m : Int) + 1 := by omega
      rw [hcast]; grind
  exact hfold n (Nat.le_refl n)

/-- Exact right-eigenvector Euclidean norm squared: `‖v_R‖^2 = S_n(w^2)`. -/
theorem ep_right_vec_normSq (w : Int) : ∀ n : Nat,
    finSum n (fun j => epRightVec w j * epRightVec w j) = geomSum (w * w) n
  | 0 => by simp [finSum, geomSum]
  | n + 1 => by
    have ih := ep_right_vec_normSq w n
    unfold finSum at ih ⊢
    rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil, ih, geomSum]
    unfold epRightVec
    have hpow : (w * w) ^ n = w ^ n * w ^ n := Int.mul_pow
    rw [hpow]

/-- Exact left-eigenvector Euclidean norm squared: `‖v_L‖^2 = S_n(w^2)`. -/
theorem ep_left_vec_normSq (w : Int) (n : Nat) :
    finSum n (fun j => epLeftVec n w j * epLeftVec n w j) = geomSum (w * w) n := by
  unfold finSum epLeftVec
  have hrev : ∀ m, m ≤ n →
      (List.range m).foldl (fun acc j => acc + w ^ (n - 1 - j) * w ^ (n - 1 - j)) 0 =
      (List.range m).foldl (fun acc j => acc + (w * w) ^ (n - 1 - j)) 0 := by
    intro m hm
    induction m with
    | zero => simp
    | succ m ih =>
      rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil,
          List.foldl_append, List.foldl_cons, List.foldl_nil, ih (by omega)]
      have hpow : (w * w) ^ (n - 1 - m) = w ^ (n - 1 - m) * w ^ (n - 1 - m) := Int.mul_pow
      rw [hpow]
  rw [hrev n (Nat.le_refl n)]
  have hsum : ∀ k (q : Int),
      (List.range k).foldl (fun acc j => acc + q ^ (k - 1 - j)) 0 = geomSum q k := by
    intro k q
    induction k with
    | zero => simp [geomSum]
    | succ k ih =>
      have hr : List.range (k + 1) = 0 :: (List.range k).map Nat.succ := List.range_succ_eq_map
      rw [hr, List.foldl_cons, Int.zero_add, Nat.add_sub_cancel, Nat.sub_zero, geomSum]
      rw [foldl_add_shift (fun j => q ^ (k - j)) ((List.range k).map Nat.succ) (q ^ k)]
      have hmap : ∀ (xs : List Nat),
          (xs.map Nat.succ).foldl (fun acc j => acc + q ^ (k - j)) 0 =
          xs.foldl (fun acc j => acc + q ^ (k - 1 - j)) 0 := by
        intro xs
        induction xs with
        | nil => simp
        | cons x rest ihx =>
          simp only [List.map_cons, List.foldl_cons, Int.zero_add]
          rw [foldl_add_shift (fun j => q ^ (k - j)) (rest.map Nat.succ) (q ^ (k - Nat.succ x)),
              foldl_add_shift (fun j => q ^ (k - 1 - j)) rest (q ^ (k - 1 - x)), ihx]
          have : k - Nat.succ x = k - 1 - x := by omega
          rw [this]
      rw [hmap (List.range k), ih, Int.add_comm]
  exact hsum n (w * w)

/-- Strict lower bound `1 + q ≤ S_n(q)` for ALL `n ≥ 2` and `q > 0`. -/
theorem geomSum_gt_one (q : Int) (hq : 0 < q) : ∀ n : Nat, 2 ≤ n → 1 + q ≤ geomSum q n := by
  intro n hn
  induction n with
  | zero => omega
  | succ k ih =>
    cases k with
    | zero => omega
    | succ k' =>
      cases k' with
      | zero =>
        simp [geomSum, Int.pow_succ, Int.pow_zero]
      | succ k'' =>
        have hprev : 1 + q ≤ geomSum q (k'' + 2) := ih (by omega)
        have hrec : geomSum q (k'' + 3) = geomSum q (k'' + 2) + q ^ (k'' + 2) := rfl
        have hpos : 0 < q ^ (k'' + 2) := Int.pow_pos hq
        change 1 + q ≤ geomSum q (k'' + 3)
        rw [hrec]
        omega

/-- Strict monotonicity of the Petermann-normalized SNR denominator in EP order `n`. -/
theorem ep_petermann_snr_strictly_decreasing_in_order (q : Int) (hq : 0 < q) (n : Nat) :
    geomSum q n < geomSum q (n + 1) := by
  rw [geomSum]
  have hpos : 0 < q ^ n := Int.pow_pos hq
  omega

/-- Strict Petermann-normalized SNR ceiling `< 1` for ALL `n ≥ 2` and ALL `q > 0`. -/
theorem ep_petermann_snr_strictly_below_one (q : Int) (hq : 0 < q) (n : Nat) (hn : 2 ≤ n) :
    1 < geomSum q n * geomSum q n := by
  have hge := geomSum_gt_one q hq n hn
  have h1 : 1 < geomSum q n := by omega
  have hpos : 0 < geomSum q n := by omega
  have h2 : 1 * geomSum q n < geomSum q n * geomSum q n :=
    Int.mul_lt_mul_of_pos_right h1 hpos
  omega

/-- Cleared-denominator exact cancellation bridge connecting `⟨v_L, v_R⟩` and `‖v_L‖^2 ‖v_R‖^2`
    to `SNR_Pet^2 = 1 / S_n(w^2)^2`. -/
theorem ep_petermann_exact_cancellation_bridge (n : Nat) (w : Int) :
    let ip := finSum n (fun j => epLeftVec n w j * epRightVec w j)
    let nL2 := finSum n (fun j => epLeftVec n w j * epLeftVec n w j)
    let nR2 := finSum n (fun j => epRightVec w j * epRightVec w j)
    ip * ip = ((n : Int) * (n : Int)) * (w * w) ^ (n - 1) ∧
    nL2 * nR2 = geomSum (w * w) n * geomSum (w * w) n := by
  dsimp only
  constructor
  · rw [ep_biorthogonal_inner_product n w]
    have hpow : (w * w) ^ (n - 1) = w ^ (n - 1) * w ^ (n - 1) := Int.mul_pow
    rw [hpow]; grind
  · rw [ep_left_vec_normSq w n, ep_right_vec_normSq w n]

end

end Monodromia.ExceptionalPoints
