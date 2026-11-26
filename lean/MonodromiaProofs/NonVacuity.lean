module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

public import MonodromiaProofs.Spec
public import MonodromiaProofs.HatanoNelsonGBZ
public import MonodromiaProofs.ExceptionalPoints
public import MonodromiaProofs.SpectralKnots
public import MonodromiaProofs.NonReciprocalCEP
public import MonodromiaProofs.PTSymmetryMetric
public import MonodromiaProofs.DipoleScars

/-!
# Concrete Non-Vacuity Witnesses (`MonodromiaProofs.NonVacuity`)

Exhibits explicit, non-degenerate concrete witnesses instantiating EVERY hypothesis bundle
across all six pillars (`T1a`–`T6c`), certifying that no theorem holds vacuously.
-/

namespace Monodromia.NonVacuity

open Monodromia.Spec
open Monodromia.HatanoNelsonGBZ
open Monodromia.ExceptionalPoints
open Monodromia.SpectralKnots
open Monodromia.NonReciprocalCEP
open Monodromia.PTSymmetryMetric
open Monodromia.DipoleScars

@[expose] public section

/-- Pillar I witness: `N = 4`, `r = 2`, `l = 1`, `epsR = 3`, `epsL = 5`, `lam = 7`:
    concrete non-trivial similarity entry, concrete 4×4 corner-perturbed determinant match,
    and exponential decay `1^4 < 2^4`. -/
theorem nonvac_pillar1_hatano_nelson :
    hnOBC 2 1 0 1 * gaugeDiag 4 2 1 1 = gaugeDiag 4 2 1 0 * symPath 2 1 0 1 ∧
    det4 (hnDualMatrixEntry 4 2 1 3 5 7) = hnCharDualCorner 2 1 3 5 7 4 ∧
    (1 : Int) ^ (2 * 2) < (2 : Int) ^ (2 * 2) := by
  exact ⟨hn_obc_imaginary_gauge_similarity 4 2 1 0 1 (by omega) (by omega),
         hn_dual_corner_det4 2 1 3 5 7,
         hn_threshold_strict_exponential_decay 2 1 (by omega) (by omega) 2 (by omega)⟩

/-- Pillar II witness: `EP_3` (`n = 3`, `lam0 = 5`, `w = 2`, `ε = 8`):
    nilpotent index 3, exact right/left Puiseux eigenvectors, exact biorthogonal IP `3 * 4 = 12`,
    and strict Petermann-normalized SNR ceiling `1 < S_3(4)^2 = 21^2 = 441`. -/
theorem nonvac_pillar2_exceptional_points :
    matPowFin 3 nilpShift 3 0 2 = 0 ∧
    matPowFin 3 nilpShift 2 0 2 = 1 ∧
    finSum 3 (fun j => epLeftVec 3 2 j * epRightVec 2 j) = 12 ∧
    geomSum 4 3 = 21 ∧
    1 < geomSum 4 3 * geomSum 4 3 := by
  refine ⟨ep_nilpotent_order_n 3 0 2 (by omega) (by omega),
          ep_nilpotent_sharp_corner 3 (by omega),
          ?_, by decide, ep_petermann_snr_strictly_below_one 4 (by omega) 3 (by omega)⟩
  have h := ep_biorthogonal_inner_product 3 2
  simpa using h

/-- Pillar III witness: Gerono–Turk's-Head knot determinants (`p=1..5`: `1, 5, 16, 45, 121`),
    half-plane discriminant bound at `(D=100, c2=-100, c4=-100)`, and Fox-Milnor non-square
    determinant `5` for the Figure-Eight knot `4_1` (`p = 2`). -/
theorem nonvac_pillar3_spectral_knots :
    lucas 2 - 2 = 1 ∧ lucas 4 - 2 = 5 ∧ lucas 6 - 2 = 16 ∧
    lucas 8 - 2 = 45 ∧ lucas 10 - 2 = 121 ∧
    gerono64ReDelta 100 (-100) (-100) = -1252800 ∧
    gerono64ReDelta 100 (-100) (-100) ≤ -12528 * 100 ∧
    (∀ k : Int, lucas 4 - 2 ≠ k * k) := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide,
          (gerono_half_plane_discriminant_barrier 100 (-100) (-100)
            (by omega) (by omega) (by omega) (by omega) (by omega)).1,
          fun k => gerono_even_not_fox_milnor_square 1 (by omega) k⟩

/-- Pillar IV witness: Exact CEP at `(rA=5, rB=1, JAB=2, JBA=-2)` (`Δ_NR = 16 - 16 = 0`,
    defective Jordan block), chiral quadrature time crystal at `(R=3, J=2, s=1)`, and non-zero
    curl `nrCurl 2 (-2) = 4 ≠ 0`. -/
theorem nonvac_pillar4_nonreciprocal_cep :
    nrDisc 5 1 2 (-2) = 0 ∧
    nrDisc 3 3 2 (-2) = -16 ∧
    nrCurl 2 (-2) = 4 ∧
    (let S : Mat2 Int := ⟨5 - 1, 2 * 2, 2 * (-2), 1 - 5⟩
     mat2MulInt S S = ⟨0, 0, 0, 0⟩ ∧ S ≠ ⟨0, 0, 0, 0⟩) := by
  have hcep := nr_cep_jordan_defective 5 1 2 (-2) (by decide)
  exact ⟨by decide, by decide, by decide, hcep.1, hcep.2 (Or.inl (by omega))⟩

/-- Pillar V witness: Unbroken `PT` dimer `(g=3, k=5)` with strictly positive metric form on `(1, i)`,
    `EP_2` null vector at `(g=5, k=5)`, and broken `PT` purely imaginary eigenpair at `(g=5, k=3, w=4)`. -/
theorem nonvac_pillar5_pt_symmetry :
    0 < (quadForm2 (ptMetric 3 5) ⟨1, 0⟩ ⟨0, 1⟩).re ∧
    quadForm2 (ptMetric 5 5) ⟨1, 0⟩ ⟨0, -1⟩ = GInt.zero ∧
    (ptMatrix 5 3).a00 * ⟨3, 0⟩ + (ptMatrix 5 3).a01 * ⟨0, -1⟩ = ⟨0, 4⟩ * ⟨3, 0⟩ := by
  refine ⟨pt_unbroken_metric_pos_def 3 5 (by omega) (by omega) ⟨1, 0⟩ ⟨0, 1⟩
            (Or.inl (by decide)),
          (pt_ep2_metric_singular 5 (by omega)).2.2.2,
          (pt_broken_imaginary_eigenvector_and_no_pos_metric 5 3 4 (by omega) (by omega)
            (by omega)).2.1⟩

/-- Pillar VI witness: Concrete dipole-frozen scar `[true, false, true, false, true, false]`
    (`L = 6`), exact count `zFrozen 10 = 400`, and zero outgoing weight under `tR = 7, tL = 1`. -/
theorem nonvac_pillar6_dipole_scars :
    IsDipoleFrozen [true, false, true, false, true, false] = true ∧
    dipoleOutgoingWeight 7 1 [true, false, true, false, true, false] = 0 ∧
    zFrozen 10 = 400 ∧
    2 * zFrozen 10 < zFrozen 14 := by
  have himm := dipole_frozen_skin_effect_immune 7 1 [true, false, true, false, true, false] (by decide)
  exact ⟨by decide, himm.2, by decide, zFrozen_strict_exponential_shattering 10 (by omega)⟩

/-- Master non-vacuity witness conjunction across all 6 pillars. -/
theorem nonvac_all_pillars :
    (det4 (hnDualMatrixEntry 4 2 1 3 5 7) = hnCharDualCorner 2 1 3 5 7 4) ∧
    (matPowFin 3 nilpShift 2 0 2 = 1) ∧
    (lucas 4 - 2 = 5) ∧
    (nrDisc 5 1 2 (-2) = 0) ∧
    (0 < (quadForm2 (ptMetric 3 5) ⟨1, 0⟩ ⟨0, 1⟩).re) ∧
    (zFrozen 10 = 400) := by
  exact ⟨nonvac_pillar1_hatano_nelson.2.1,
         nonvac_pillar2_exceptional_points.2.1,
         nonvac_pillar3_spectral_knots.2.1,
         nonvac_pillar4_nonreciprocal_cep.1,
         nonvac_pillar5_pt_symmetry.1,
         nonvac_pillar6_dipole_scars.2.2.1⟩

end

end Monodromia.NonVacuity
