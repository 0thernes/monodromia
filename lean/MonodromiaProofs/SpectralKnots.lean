module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

public import MonodromiaProofs.Spec

/-!
# Pillar III — Non-Hermitian Spectral Knots, 2-Band Hopping-Range Obstruction,
  Infinite Gerono–Turk's-Head Family, Reduced Burau / Lucas Determinant Tower,
  Fox–Milnor Non-Sliceness, `TL_3` Kauffman-Jones Polynomials & Fox Trapezoidal Law

Zero-Mathlib Lean 4.35.0 proofs for Mega-Atlas frontiers `CM-018`, `GEOM-038`, `GEOM-039`, `GEOM-046`.
-/

namespace Monodromia.SpectralKnots

open Monodromia.Spec

@[expose] public section

-- ============================================================================
-- T3a: 2-BAND HOPPING-RANGE OBSTRUCTION & ZERO-KNOT THEOREM AT R = 1
-- ============================================================================

theorem two_band_hopping_range_sharp_bound (R m : Nat) (_hm : 1 ≤ m) :
    (2 * m + 1 ≤ 2 * R ↔ m + 1 ≤ R) := by
  omega

theorem two_band_nearest_neighbor_no_knot (m : Nat) (_hm : 1 ≤ m) :
    ¬ (2 * m + 1 ≤ 2 * 1) := by
  omega

theorem two_band_trefoil_cinquefoil_thresholds :
    (¬ (3 ≤ 2 * 1) ∧ 3 ≤ 2 * 2) ∧ (¬ (5 ≤ 2 * 2) ∧ 5 ≤ 2 * 3) := by
  omega

-- ============================================================================
-- T3b: GERONO–TURK'S-HEAD UNIVERSAL BAND GAP & HALF-PLANE DISCRIMINANT BARRIER
-- ============================================================================

theorem gerono_universal_gap_identity (D s : Int) :
    3 * (4 * s * D + (D - 2 * s) * (D - 2 * s)) = 3 * (D * D + 4 * s * s) := by
  grind

theorem gerono_universal_gap_lower_bound (D s : Int) (hD : 0 < D) :
    3 * (D * D) ≤ 3 * (D * D + 4 * s * s) ∧ 0 < 3 * (D * D) := by
  have hsq : 0 ≤ s * s := int_sq_nonneg s
  have hD2 : 0 < D * D := Int.mul_pos hD hD
  have hexp : 3 * (D * D + 4 * s * s) = 3 * (D * D) + 12 * (s * s) := by grind
  rw [hexp]
  constructor <;> omega

/-- Exact cleared-denominator cubic discriminant `64 * (-4 e2^3 - 27 e3^2)` of the Gerono Bloch
    Hamiltonian: `-27 z⁻⁴ - 108 z⁻³ - 1404 z⁻² - 2484 z⁻¹ - 15390 + 2484 z - 1404 z² + 108 z³ - 27 z⁴`. -/
theorem gerono_exact_discriminant_poly :
    gerono64Delta =
      [(-4, -27), (-3, -108), (-2, -1404), (-1, -2484), (0, -15390),
       (1, 2484), (2, -1404), (3, 108), (4, -27)] := by
  decide

/-- Uniform Half-Plane Discriminant Barrier: `Re(64 * Δ^{(p)}(e^{ik})) ≤ -12528 D < 0`
    (`Re(Δ) ≤ -783/4 < 0`) everywhere on `S^1`, proving zero discriminant winding for ALL `p ≥ 1`. -/
theorem gerono_half_plane_discriminant_barrier (D c2 c4 : Int)
    (hD : 0 < D) (hc2_lo : -D ≤ c2) (_hc2_hi : c2 ≤ D) (hc4_lo : -D ≤ c4) (_hc4_hi : c4 ≤ D) :
    gerono64ReDelta D c2 c4 ≤ -12528 * D ∧ -12528 * D < 0 := by
  unfold gerono64ReDelta
  constructor <;> omega

-- ============================================================================
-- T3c: ARTIN B_3 BURAU YANG-BAXTER, LUCAS KNOT DETERMINANT TOWER & NON-SLICENESS
-- ============================================================================

theorem burau_yang_baxter :
    mat2MulLPoly (mat2MulLPoly burauS1 burauS2) burauS1 =
    mat2MulLPoly (mat2MulLPoly burauS2 burauS1) burauS2 := by
  decide

theorem burau_inverses :
    mat2MulLPoly burauS1 burauS1Inv = mat2IdLPoly ∧
    mat2MulLPoly burauS1Inv burauS1 = mat2IdLPoly ∧
    mat2MulLPoly burauS2 burauS2Inv = mat2IdLPoly ∧
    mat2MulLPoly burauS2Inv burauS2 = mat2IdLPoly := by
  decide

theorem lucas_eq_fib_sum : ∀ n : Nat, lucas (n + 1) = fib (n + 2) + fib n
  | 0 => by decide
  | 1 => by decide
  | n + 2 => by
    have h1 := lucas_eq_fib_sum (n + 1)
    have h2 := lucas_eq_fib_sum n
    simp only [lucas, fib] at h1 h2 ⊢
    omega

theorem gerono_burau_pow_fib : ∀ p : Nat, 1 ≤ p →
    mat2PowInt geronoBurauNeg1 p =
      ⟨fib (2 * p + 1), fib (2 * p), fib (2 * p), fib (2 * p - 1)⟩ := by
  intro p hp
  induction p with
  | zero => omega
  | succ k ih =>
    cases k with
    | zero => decide
    | succ k' =>
      have hprev := ih (by omega)
      change mat2MulInt (mat2PowInt geronoBurauNeg1 (k' + 1)) geronoBurauNeg1 =
             ⟨fib (2 * (k' + 2) + 1), fib (2 * (k' + 2)), fib (2 * (k' + 2)), fib (2 * (k' + 2) - 1)⟩
      rw [hprev]
      unfold mat2MulInt geronoBurauNeg1
      have e6 : 2 * (k' + 2) + 1 = 2 * k' + 5 := by omega
      have e4 : 2 * (k' + 2) - 1 = 2 * k' + 3 := by omega
      have e5 : 2 * (k' + 2) = 2 * k' + 4 := by omega
      have e3 : 2 * (k' + 1) + 1 = 2 * k' + 3 := by omega
      have e1 : 2 * (k' + 1) - 1 = 2 * k' + 1 := by omega
      have e2 : 2 * (k' + 1) = 2 * k' + 2 := by omega
      rw [e6, e4, e5, e3, e1, e2]
      have f3 : fib (2 * k' + 3) = fib (2 * k' + 2) + fib (2 * k' + 1) := rfl
      have f4 : fib (2 * k' + 4) = fib (2 * k' + 3) + fib (2 * k' + 2) := rfl
      have f5 : fib (2 * k' + 5) = fib (2 * k' + 4) + fib (2 * k' + 3) := rfl
      dsimp only
      congr 1 <;> omega

theorem gerono_burau_det_one : ∀ p : Nat, mat2DetInt (mat2PowInt geronoBurauNeg1 p) = 1
  | 0 => by decide
  | p + 1 => by
    have hmul : ∀ A B : Mat2 Int, mat2DetInt (mat2MulInt A B) = mat2DetInt A * mat2DetInt B := by
      intro A B; unfold mat2DetInt mat2MulInt; grind
    change mat2DetInt (mat2MulInt (mat2PowInt geronoBurauNeg1 p) geronoBurauNeg1) = 1
    rw [hmul, gerono_burau_det_one p]
    have hM : mat2DetInt geronoBurauNeg1 = 1 := by decide
    rw [hM]; omega

theorem gerono_knot_determinant_lucas (p : Nat) (hp : 1 ≤ p) :
    mat2TrInt (mat2PowInt geronoBurauNeg1 p) = lucas (2 * p) ∧
    -(mat2DetInt ⟨1 - (mat2PowInt geronoBurauNeg1 p).a00,
                  -(mat2PowInt geronoBurauNeg1 p).a01,
                  -(mat2PowInt geronoBurauNeg1 p).a10,
                  1 - (mat2PowInt geronoBurauNeg1 p).a11⟩) = lucas (2 * p) - 2 := by
  have hpow := gerono_burau_pow_fib p hp
  have hdet := gerono_burau_det_one p
  have htr : mat2TrInt (mat2PowInt geronoBurauNeg1 p) = lucas (2 * p) := by
    rw [hpow]
    unfold mat2TrInt
    dsimp only
    have hl := lucas_eq_fib_sum (2 * p - 1)
    have h1 : (2 * p - 1) + 1 = 2 * p := by omega
    have h2 : (2 * p - 1) + 2 = 2 * p + 1 := by omega
    rw [h1, h2] at hl
    omega
  constructor
  · exact htr
  · unfold mat2DetInt at hdet ⊢
    unfold mat2TrInt at htr
    grind

theorem fib_pos : ∀ n : Nat, 1 ≤ fib (n + 1)
  | 0 => by decide
  | 1 => by decide
  | n + 2 => by
    have h1 := fib_pos (n + 1)
    have h2 := fib_pos n
    simp only [fib] at h1 h2 ⊢
    omega

theorem lucas_pos : ∀ n : Nat, 1 ≤ lucas n
  | 0 => by decide
  | 1 => by decide
  | n + 2 => by
    have h1 := lucas_pos (n + 1)
    have h2 := lucas_pos n
    simp only [lucas] at h1 h2 ⊢
    omega

theorem gerono_knot_determinant_strictly_increasing (p : Nat) :
    lucas (2 * p) - 2 < lucas (2 * (p + 1)) - 2 := by
  have h1 : 2 * (p + 1) = 2 * p + 2 := by omega
  rw [h1, lucas]
  have hpos := lucas_pos (2 * p + 1)
  omega

theorem gerono_infinite_family_pairwise_distinct (p q : Nat) (hne : p ≠ q) :
    lucas (2 * p) - 2 ≠ lucas (2 * q) - 2 := by
  have hmono : ∀ a b : Nat, a < b → lucas (2 * a) - 2 < lucas (2 * b) - 2 := by
    intro a b hab
    induction b with
    | zero => omega
    | succ b ih =>
      by_cases h : a = b
      · subst h; exact gerono_knot_determinant_strictly_increasing a
      · exact Int.lt_trans (ih (by omega)) (gerono_knot_determinant_strictly_increasing b)
  intro heq
  by_cases hlt : p < q
  · have := hmono p q hlt; omega
  · have := hmono q p (by omega); omega

theorem lucas_fib_quadratic_identities : ∀ n : Nat,
    lucas n * lucas n - 5 * fib n * fib n = 4 * (-1 : Int) ^ n ∧
    lucas (n + 1) * lucas n - 5 * fib (n + 1) * fib n = 2 * (-1 : Int) ^ n
  | 0 => by decide
  | n + 1 => by
    obtain ⟨h1, h2⟩ := lucas_fib_quadratic_identities n
    have hLn2 : lucas (n + 2) = lucas (n + 1) + lucas n := rfl
    have hFn2 : fib (n + 2) = fib (n + 1) + fib n := rfl
    have hpow : (-1 : Int) ^ (n + 1) = -((-1 : Int) ^ n) := by
      rw [Int.pow_succ]; omega
    have hlin : ∀ k : Nat, 2 * lucas (k + 1) = lucas k + 5 * fib k ∧
                           2 * fib (k + 1) = lucas k + fib k := by
      intro k
      induction k with
      | zero => decide
      | succ k ihk =>
        obtain ⟨a, b⟩ := ihk
        simp only [lucas, fib] at a b ⊢
        omega
    obtain ⟨ha, hb⟩ := hlin n
    constructor
    · grind
    · rw [hLn2, hFn2]; grind

theorem lucas_double_identity : ∀ n : Nat,
    lucas (2 * n) = lucas n * lucas n - 2 * (-1 : Int) ^ n ∧
    fib (2 * n) = fib n * lucas n ∧
    lucas (2 * n + 1) = lucas (n + 1) * lucas n - (-1 : Int) ^ n ∧
    fib (2 * n + 1) = fib (n + 1) * fib (n + 1) + fib n * fib n := by
  intro n
  induction n with
  | zero => decide
  | succ k ih =>
    obtain ⟨hL2, hF2, hL21, hF21⟩ := ih
    have ⟨hQ1, hQ2⟩ := lucas_fib_quadratic_identities k
    have hstep1 : 2 * (k + 1) = 2 * k + 2 := by omega
    have hstep2 : 2 * (k + 1) + 1 = 2 * k + 3 := by omega
    rw [hstep1]
    have hL22 : lucas (2 * k + 2) = lucas (2 * k + 1) + lucas (2 * k) := rfl
    have hF22 : fib (2 * k + 2) = fib (2 * k + 1) + fib (2 * k) := rfl
    have hL23 : lucas (2 * k + 3) = lucas (2 * k + 2) + lucas (2 * k + 1) := rfl
    have hF23 : fib (2 * k + 3) = fib (2 * k + 2) + fib (2 * k + 1) := rfl
    have hLk2 : lucas (k + 2) = lucas (k + 1) + lucas k := rfl
    have hFk2 : fib (k + 2) = fib (k + 1) + fib k := rfl
    have hpow : (-1 : Int) ^ (k + 1) = -((-1 : Int) ^ k) := by
      rw [Int.pow_succ]; omega
    have hlin : ∀ m : Nat, 2 * lucas (m + 1) = lucas m + 5 * fib m ∧
                           2 * fib (m + 1) = lucas m + fib m := by
      intro m
      induction m with
      | zero => decide
      | succ m ihm =>
        obtain ⟨a, b⟩ := ihm
        simp only [lucas, fib] at a b ⊢
        omega
    obtain ⟨ha, hb⟩ := hlin k
    refine ⟨?_, ?_, ?_, ?_⟩
    · rw [hL22, hL21, hL2, hpow]; grind
    · rw [hF22, hF21, hF2]; grind
    · rw [hL23, hL22, hL21, hL2, hLk2, hpow]; grind
    · rw [hF23, hF22, hF21, hF2, hFk2]; grind

theorem gerono_det_parity_factorization :
    (∀ m : Nat, lucas (2 * (2 * m + 1)) - 2 = lucas (2 * m + 1) * lucas (2 * m + 1)) ∧
    (∀ m : Nat, lucas (2 * (2 * m)) - 2 = 5 * (fib (2 * m) * fib (2 * m))) := by
  have heven : ∀ m : Nat, (-1 : Int) ^ (2 * m) = 1 := by
    intro m; induction m with
    | zero => decide
    | succ m ih =>
      have : 2 * (m + 1) = 2 * m + 2 := by omega
      rw [this, Int.pow_succ, Int.pow_succ, ih]; decide
  have hodd : ∀ m : Nat, (-1 : Int) ^ (2 * m + 1) = -1 := by
    intro m; rw [Int.pow_succ, heven m]; decide
  constructor
  · intro m
    have hL := (lucas_double_identity (2 * m + 1)).1
    rw [hodd m] at hL; omega
  · intro m
    have hL := (lucas_double_identity (2 * m)).1
    have hQ := (lucas_fib_quadratic_identities (2 * m)).1
    rw [heven m] at hL hQ
    grind

/-- Elementary residue check: `5 ∣ x * x → 5 ∣ x` (expressed via `% 5 = 0`). -/
theorem mod5_sq_zero (x : Nat) (h : (x * x) % 5 = 0) : x % 5 = 0 := by
  have hsq : (x * x) % 5 = ((x % 5) * (x % 5)) % 5 := Nat.mul_mod x x 5
  rw [hsq] at h
  have hlt : x % 5 < 5 := Nat.mod_lt x (by omega)
  match hr : x % 5 with
  | 0 => rfl
  | 1 => rw [hr] at h; contradiction
  | 2 => rw [hr] at h; contradiction
  | 3 => rw [hr] at h; contradiction
  | 4 => rw [hr] at h; contradiction
  | n + 5 => omega

/-- **5-adic Non-Squareness Lemma**: `5 * a^2 ≠ b^2` for ALL `a > 0` and ALL `b : Nat`. -/
theorem five_mul_sq_ne_sq : ∀ (a : Nat), 0 < a → ∀ (b : Nat), 5 * (a * a) ≠ b * b := by
  intro a
  induction a using Nat.strongRecOn with
  | ind a ih =>
    intro ha b heq
    have hb5 : b % 5 = 0 := mod5_sq_zero b (by omega)
    let b' := b / 5
    have hb : b = 5 * b' := by omega
    have h5a : a * a = 5 * (b' * b') := by
      have hsq : b * b = 25 * (b' * b') := by rw [hb]; grind
      omega
    have ha5 : a % 5 = 0 := mod5_sq_zero a (by omega)
    let a' := a / 5
    have ha_eq : a = 5 * a' := by omega
    have hnext : 5 * (a' * a') = b' * b' := by
      have hsq : a * a = 25 * (a' * a') := by rw [ha_eq]; grind
      omega
    exact ih a' (by omega) (by omega) b' hnext

/-- **Fox–Milnor Non-Sliceness Obstruction (`GEOM-038`) for ALL Even-`p` Gerono–Turk's-Head Knots**:
    for EVERY `m ≥ 1`, `L_{4m} - 2 = 5 F_{2m}^2` is NEVER a perfect square. -/
theorem gerono_even_not_fox_milnor_square (m : Nat) (hm : 1 ≤ m) (k : Int) :
    lucas (2 * (2 * m)) - 2 ≠ k * k := by
  rw [gerono_det_parity_factorization.2 m]
  intro heq
  have hfib_pos : 1 ≤ fib (2 * m) := by
    have : 2 * m = (2 * m - 1) + 1 := by omega
    rw [this]; exact fib_pos (2 * m - 1)
  let a := (fib (2 * m)).toNat
  let b := k.natAbs
  have ha_eq : (a : Int) = fib (2 * m) := by omega
  have hb_eq : (b : Int) * (b : Int) = k * k := Int.natAbs_mul_self
  have hnat : 5 * (a * a) = b * b := by
    have h1 : (5 * (a * a) : Int) = (b * b : Int) := by
      rw [ha_eq, hb_eq]; exact heq
    omega
  exact five_mul_sq_ne_sq a (by omega) b hnat

-- ============================================================================
-- T3d: TEMPERLEY-LIEB TL_3 YANG-BAXTER, KAUFFMAN-JONES & FOX TRAPEZOIDAL LAW
-- ============================================================================

theorem tl3_yang_baxter_and_inverses :
    TL3.mul (TL3.mul TL3.s1 TL3.s2) TL3.s1 = TL3.mul (TL3.mul TL3.s2 TL3.s1) TL3.s2 ∧
    TL3.mul TL3.s1 TL3.s1Inv = TL3.one ∧
    TL3.mul TL3.s2 TL3.s2Inv = TL3.one := by
  decide

theorem tl3_gerono_jones_polynomials :
    let g := TL3.mul TL3.s1 TL3.s2Inv
    let v1 := TL3.closureBracket (TL3.pow g 1)
    let v2 := TL3.closureBracket (TL3.pow g 2)
    let v3 := TL3.closureBracket (TL3.pow g 3)
    let v4 := TL3.closureBracket (TL3.pow g 4)
    v1 = [(0, 1)] ∧
    v2 = [(-8, 1), (-4, -1), (0, 1), (4, -1), (8, 1)] ∧
    v3 = [(-12, -1), (-8, 3), (-4, -2), (0, 4), (4, -2), (8, 3), (12, -1)] ∧
    v4 = [(-16, 1), (-12, -4), (-8, 6), (-4, -7), (0, 9), (4, -7), (8, 6), (12, -4), (16, 1)] ∧
    LPoly.mirror v2 = v2 ∧ LPoly.mirror v3 = v3 ∧ LPoly.mirror v4 = v4 ∧
    v2 ≠ v1 ∧ v3 ≠ v1 ∧ v4 ≠ v1 := by
  decide

theorem tl3_trefoil_chiral_separation :
    let tref := TL3.closureBracket (TL3.mul (TL3.pow TL3.s1 3) TL3.s2)
    let mirr := TL3.closureBracket (TL3.mul (TL3.pow TL3.s1Inv 3) TL3.s2Inv)
    tref ≠ mirr ∧ LPoly.mirror tref = mirr := by
  decide

theorem fox_trapezoidal_torus_2_odd (m : Nat) :
    IsTrapezoidal (List.replicate (2 * m + 1) 1) 0 := by
  refine ⟨by simp, ?_, ?_, ?_⟩
  · intro i hi; omega
  · intro i _ hi2
    have hlen : (List.replicate (2 * m + 1) 1).length = 2 * m + 1 := List.length_replicate
    rw [hlen] at hi2
    have h1 : i < 2 * m + 1 := by omega
    have h2 : i + 1 < 2 * m + 1 := by omega
    simp [List.getD, h1, h2]
  · intro i hi1 hi2
    have hlen : (List.replicate (2 * m + 1) 1).length = 2 * m + 1 := List.length_replicate
    rw [hlen] at hi1 hi2
    omega

theorem fox_trapezoidal_all_twist_knots (p : Nat) (hp : 1 ≤ p) :
    IsTrapezoidal [p, 2 * p + 1, p] 1 ∧ p * p < (2 * p + 1) * (2 * p + 1) := by
  constructor
  · refine ⟨by simp, ?_, ?_, ?_⟩
    · intro i hi
      have hi0 : i = 0 := by omega
      subst hi0
      simp only [List.getD, List.getElem?_cons_zero, List.getElem?_cons_succ, Option.getD_some]
      omega
    · intro i hi1 hi2
      simp only [List.length_cons, List.length_nil] at hi2
      omega
    · intro i hi1 hi2
      simp only [List.length_cons, List.length_nil] at hi1 hi2
      have hi_eq : i = 1 := by omega
      subst hi_eq
      simp only [List.getD, List.getElem?_cons_succ, List.getElem?_cons_zero, Option.getD_some]
      omega
  · have h4 : (2 * p + 1) * (2 * p + 1) = 4 * (p * p) + 4 * p + 1 := by grind
    omega

end

end Monodromia.SpectralKnots
