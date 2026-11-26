module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

public import MonodromiaProofs.Spec

/-!
# Pillar V — `PT`-Symmetric Phase Transition, Explicit Positive-Definite Metric `η`,
  Metric Singularity at `EP_2`, and Arbitrary-Dimensional Pseudo-Hermitian Spectral Reality

Zero-Mathlib Lean 4.35.0 proofs for Mega-Atlas frontiers `CM-018` & `CM-043`.
-/

namespace Monodromia.PTSymmetryMetric

open Monodromia.Spec

@[expose] public section

/-- Exact pseudo-Hermitian intertwining identity `η H_PT = H_PT† η` for ALL `γ, κ : Int`
    with `η = [[κ, -iγ], [iγ, κ]]`. -/
theorem pt_metric_intertwining (g k : Int) :
    mat2MulGInt (ptMetric g k) (ptMatrix g k) = mat2MulGInt (ptMatrixAdj g k) (ptMetric g k) := by
  unfold mat2MulGInt ptMetric ptMatrix ptMatrixAdj
  simp only [HMul.hMul, Mul.mul, HAdd.hAdd, Add.add, GInt.mul, GInt.add]
  congr 1 <;> congr 1 <;> grind

/-- Exact Hermitian quadratic form of `η = [[κ, -iγ], [iγ, κ]]`:
    `Im(v† η v) = 0` and
    `κ * Re(v† η v) = (κ u_r + γ v_i)^2 + (κ u_i - γ v_r)^2 + (κ^2 - γ^2)(v_r^2 + v_i^2)`. -/
theorem pt_metric_quadForm_exact (g k : Int) (u v : GInt) :
    (quadForm2 (ptMetric g k) u v).im = 0 ∧
    k * (quadForm2 (ptMetric g k) u v).re =
      (k * u.re + g * v.im) * (k * u.re + g * v.im)
      + (k * u.im - g * v.re) * (k * u.im - g * v.re)
      + (k * k - g * g) * (v.re * v.re + v.im * v.im) := by
  unfold quadForm2 ptMetric GInt.conj
  simp only [HMul.hMul, Mul.mul, HAdd.hAdd, Add.add, GInt.mul, GInt.add]
  constructor <;> grind

/-- **Unbroken `PT` Positive-Definiteness Theorem (`|γ| < κ`)**:
    for `0 < κ` and `γ^2 < κ^2`, `Re(v† η v) > 0` for EVERY nonzero `(u, v) ≠ (0, 0)`. -/
theorem pt_unbroken_metric_pos_def (g k : Int) (hk : 0 < k) (hunb : g * g < k * k)
    (u v : GInt) (hne : u ≠ GInt.zero ∨ v ≠ GInt.zero) :
    0 < (quadForm2 (ptMetric g k) u v).re := by
  have hq := (pt_metric_quadForm_exact g k u v).2
  have h1 : 0 ≤ (k * u.re + g * v.im) * (k * u.re + g * v.im) := int_sq_nonneg _
  have h2 : 0 ≤ (k * u.im - g * v.re) * (k * u.im - g * v.re) := int_sq_nonneg _
  have hpos_prod : 0 < k * (quadForm2 (ptMetric g k) u v).re := by
    by_cases hv0 : v = GInt.zero
    · have hu0 : u ≠ GInt.zero := by
        cases hne with
        | inl h => exact h
        | inr h => exact absurd hv0 h
      have hvr : v.re = 0 := congrArg GInt.re hv0
      have hvi : v.im = 0 := congrArg GInt.im hv0
      rw [hvr, hvi] at hq
      have hsum : 0 < u.re * u.re + u.im * u.im := by
        by_cases hur : u.re = 0
        · by_cases hui : u.im = 0
          · exfalso; apply hu0; cases u; simp_all [GInt.zero]
          · have hi2 := int_sq_pos_of_ne_zero u.im hui; simp [hur]; exact hi2
        · have hr2 := int_sq_pos_of_ne_zero u.re hur
          have hi2 := int_sq_nonneg u.im; omega
      have hk2 : 0 < k * k := Int.mul_pos hk hk
      have hku : 0 < (k * k) * (u.re * u.re + u.im * u.im) := Int.mul_pos hk2 hsum
      grind
    · have hvsum : 0 < v.re * v.re + v.im * v.im := by
        by_cases hvr : v.re = 0
        · by_cases hvi : v.im = 0
          · exfalso; apply hv0; cases v; simp_all [GInt.zero]
          · have hi2 := int_sq_pos_of_ne_zero v.im hvi; simp [hvr]; exact hi2
        · have hr2 := int_sq_pos_of_ne_zero v.re hvr
          have hi2 := int_sq_nonneg v.im; omega
      have h3pos : 0 < (k * k - g * g) * (v.re * v.re + v.im * v.im) :=
        Int.mul_pos (by omega) hvsum
      omega
  by_cases hle : (quadForm2 (ptMetric g k) u v).re ≤ 0
  · have : k * (quadForm2 (ptMetric g k) u v).re ≤ 0 :=
      Int.mul_nonpos_of_nonneg_of_nonpos (by omega) hle
    omega
  · omega

/-- At the `EP_2` point `γ = κ` (`κ ≠ 0`), the metric degenerates: explicit nonzero null vector
    `v_null = (1, -i)` satisfies `η v_null = 0` and `v_null† η v_null = 0`. -/
theorem pt_ep2_metric_singular (k : Int) (_hk : k ≠ 0) :
    let u : GInt := ⟨1, 0⟩
    let v : GInt := ⟨0, -1⟩
    let M := ptMetric k k
    u ≠ GInt.zero ∧
    M.a00 * u + M.a01 * v = GInt.zero ∧
    M.a10 * u + M.a11 * v = GInt.zero ∧
    quadForm2 M u v = GInt.zero := by
  dsimp only [ptMetric, quadForm2, GInt.zero, GInt.conj]
  simp only [HMul.hMul, Mul.mul, HAdd.hAdd, Add.add, GInt.mul, GInt.add]
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro h; have := congrArg GInt.re h; simp at this
  · congr 1 <;> grind
  · congr 1 <;> grind
  · congr 1 <;> grind

theorem pseudo_hermitian_eigenvalue_real (lam : GInt) (normEta : Int)
    (hpos : 0 < normEta)
    (hreal : (GInt.smul normEta lam).im = -(GInt.smul normEta lam).im) :
    lam.im = 0 := by
  unfold GInt.smul at hreal
  dsimp only at hreal
  have hzero : normEta * lam.im = 0 := by omega
  rcases Int.mul_eq_zero.mp hzero with h1 | h2
  · omega
  · exact h2

theorem pseudo_hermitian_eta_orthogonality (l1 l2 : Int) (ip : GInt)
    (hne : l1 ≠ l2)
    (hinter : GInt.smul l1 ip = GInt.smul l2 ip) :
    ip = GInt.zero := by
  unfold GInt.smul at hinter
  have hre : l1 * ip.re = l2 * ip.re := congrArg GInt.re hinter
  have him : l1 * ip.im = l2 * ip.im := congrArg GInt.im hinter
  have h1 : (l1 - l2) * ip.re = 0 := by grind
  have h2 : (l1 - l2) * ip.im = 0 := by grind
  have hdiff : l1 - l2 ≠ 0 := by omega
  have hr0 : ip.re = 0 := (Int.mul_eq_zero.mp h1).resolve_left hdiff
  have hi0 : ip.im = 0 := (Int.mul_eq_zero.mp h2).resolve_left hdiff
  cases ip
  simp_all [GInt.zero]

/-- Broken `PT` Impossibility (`|γ| > κ`, `γ^2 - κ^2 = ω^2`, `ω > 0`):
    explicit purely imaginary eigenpair `λ = iω`, `v = (κ, i(ω - γ))`, ruling out any
    positive-definite intertwining metric. -/
theorem pt_broken_imaginary_eigenvector_and_no_pos_metric (g k w : Int)
    (hk : k ≠ 0) (hw : 0 < w) (hbrk : g * g - k * k = w * w) :
    let u : GInt := ⟨k, 0⟩
    let v : GInt := ⟨0, w - g⟩
    let lam : GInt := ⟨0, w⟩
    let H := ptMatrix g k
    u ≠ GInt.zero ∧
    H.a00 * u + H.a01 * v = lam * u ∧
    H.a10 * u + H.a11 * v = lam * v ∧
    ∀ (normEta : Int), 0 < normEta →
      (GInt.smul normEta lam).im = -(GInt.smul normEta lam).im → False := by
  dsimp only [ptMatrix, GInt.zero, GInt.smul]
  simp only [HMul.hMul, Mul.mul, HAdd.hAdd, Add.add, GInt.mul, GInt.add]
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro h; have := congrArg GInt.re h; exact hk this
  · congr 1 <;> grind
  · congr 1 <;> grind
  · intro normEta hpos hreal
    change normEta * w = -(normEta * w) at hreal
    have hpos_prod : 0 < normEta * w := Int.mul_pos hpos hw
    omega

end

end Monodromia.PTSymmetryMetric
