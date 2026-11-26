module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

public import MonodromiaProofs.Spec

/-!
# Pillar IV — Non-Reciprocal Critical Exceptional Points (CEP), Chiral Quadrature
  Time-Crystal Solutions & Non-Variational Curl Obstruction

Zero-Mathlib Lean 4.35.0 proofs for Mega-Atlas frontiers `FLD-060` & `CM-043`.
-/

namespace Monodromia.NonReciprocalCEP

open Monodromia.Spec

@[expose] public section

theorem nr_reciprocal_no_cep_oscillation (rA rB JAB JBA : Int) (hrec : 0 ≤ JAB * JBA) :
    0 ≤ nrDisc rA rB JAB JBA := by
  unfold nrDisc
  have hsq : 0 ≤ (rA - rB) * (rA - rB) := int_sq_nonneg (rA - rB)
  have h4 : 0 ≤ 4 * JAB * JBA := by
    have : 4 * JAB * JBA = 4 * (JAB * JBA) := by grind
    omega
  omega

theorem nr_cep_jordan_defective (rA rB JAB JBA : Int)
    (hcep : nrDisc rA rB JAB JBA = 0) :
    let S : Mat2 Int := ⟨rA - rB, 2 * JAB, 2 * JBA, rB - rA⟩
    mat2MulInt S S = ⟨0, 0, 0, 0⟩ ∧
    ((JAB ≠ 0 ∨ JBA ≠ 0) → S ≠ ⟨0, 0, 0, 0⟩) := by
  unfold nrDisc at hcep
  dsimp only
  constructor
  · unfold mat2MulInt
    congr 1 <;> grind
  · intro hne heq
    have h01 : 2 * JAB = 0 := congrArg Mat2.a01 heq
    have h10 : 2 * JBA = 0 := congrArg Mat2.a10 heq
    omega

theorem nr_chiral_requires_anti_newtonian (rA rB JAB JBA : Int)
    (hosc : nrDisc rA rB JAB JBA < 0) :
    JAB * JBA < 0 := by
  unfold nrDisc at hosc
  have hsq : 0 ≤ (rA - rB) * (rA - rB) := int_sq_nonneg (rA - rB)
  have h4 : 4 * JAB * JBA = 4 * (JAB * JBA) := by grind
  omega

theorem nr_chiral_quadrature_time_crystal (R J s : Int) (hs : s * s = 1) :
    let r := R * R
    let xA := (0 : Int)
    let yA := s * R
    let xB := R
    let yB := (0 : Int)
    let fAx := nrFieldAX r J xA yA xB
    let fAy := nrFieldAY r J xA yA yB
    let fBx := nrFieldBX r (-J) xB yB xA
    let fBy := nrFieldBY r (-J) xB yB yA
    (xA * fAx + yA * fAy = 0 ∧ xB * fBx + yB * fBy = 0) ∧
    (xA * fAy - yA * fAx = -s * J * (R * R) ∧ xB * fBy - yB * fBx = -s * J * (R * R)) := by
  dsimp only [nrFieldAX, nrFieldAY, nrFieldBX, nrFieldBY]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> grind

theorem nr_chiral_twin_asymmetry (R J : Int) (hR : R ≠ 0) (hJ : J ≠ 0) :
    -(1 : Int) * J * (R * R) ≠ -(-1 : Int) * J * (R * R) := by
  have hR2 : R * R ≠ 0 := Int.mul_ne_zero hR hR
  have hJR2 : J * (R * R) ≠ 0 := Int.mul_ne_zero hJ hR2
  intro heq
  have h2 : 2 * (J * (R * R)) = 0 := by grind
  omega

theorem nr_equal_amp_static_impossible (r R J s : Int)
    (hR : R ≠ 0) (hJ : J ≠ 0) (hs : s * s = 1)
    (hA : (r - R * R) * R + s * J * R = 0)
    (hB : (r - R * R) * R - s * J * R = 0) : False := by
  have hsub : 2 * (s * J * R) = 0 := by grind
  have hs0 : s ≠ 0 := by intro h; rw [h] at hs; omega
  have h1 : s * J ≠ 0 := Int.mul_ne_zero hs0 hJ
  have h2 : s * J * R ≠ 0 := Int.mul_ne_zero h1 hR
  omega

theorem nr_static_radial_energy_balance (rA rB RA RB J s : Int)
    (hA : (rA - RA * RA) * RA + s * J * RB = 0)
    (hB : (rB - RB * RB) * RB - s * J * RA = 0) :
    (rA - RA * RA) * (RA * RA) + (rB - RB * RB) * (RB * RB) = 0 := by
  have h1 : RA * ((rA - RA * RA) * RA + s * J * RB) = 0 := by rw [hA]; simp
  have h2 : RB * ((rB - RB * RB) * RB - s * J * RA) = 0 := by rw [hB]; simp
  grind

theorem nr_no_lyapunov_gradient_potential (JAB JBA : Int) (hnr : JAB ≠ JBA) :
    nrCurl JAB JBA ≠ 0 ∧ (∀ hAB hBA : Int, hAB = hBA → hAB = JAB → hBA = JBA → False) := by
  unfold nrCurl
  constructor
  · omega
  · intro hAB hBA hsym h1 h2; omega

end

end Monodromia.NonReciprocalCEP
