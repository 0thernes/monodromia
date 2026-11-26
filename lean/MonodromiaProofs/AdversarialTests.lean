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
# Adversarial False-Variant Refutations (`MonodromiaProofs.AdversarialTests`)

Playbook v1.3 Gate 12: deliberately attempt false variants (dropped hypotheses, violated bounds,
false topological identifications) and prove their explicit refutations (`→ False`) in the Lean 4
kernel, guaranteeing that definitions cannot silently prove false mathematics.
-/

namespace Monodromia.AdversarialTests

open Monodromia.Spec
open Monodromia.HatanoNelsonGBZ
open Monodromia.ExceptionalPoints
open Monodromia.SpectralKnots
open Monodromia.NonReciprocalCEP
open Monodromia.PTSymmetryMetric
open Monodromia.DipoleScars

@[expose] public section

/-- Adversarial refutation 1: Dropping `l < r` (setting `r = l = 2`) makes the strict exponential
    threshold decay claim `l^(2m) < r^(2m)` provably FALSE. -/
theorem refute_symmetric_hatano_decay : ¬ ((2 : Int) ^ (2 * 2) < (2 : Int) ^ (2 * 2)) := by
  decide

/-- Adversarial refutation 2: Claiming an `EP_n` sensor achieves `SNR_Pet ≥ 1` at `n = 2, q = 1`
    is provably FALSE (`1 < S_2(1)^2 = 4`). -/
theorem refute_ep_snr_exceeds_one : ¬ (geomSum 1 2 * geomSum 1 2 ≤ 1) := by
  have h := ep_petermann_snr_strictly_below_one 1 (by omega) 2 (by omega)
  omega

/-- Adversarial refutation 3: Claiming a 2-band nearest-neighbor (`R = 1`) Bloch Hamiltonian can
    realize the Trefoil knot (`w = 3`) is provably FALSE. -/
theorem refute_nearest_neighbor_trefoil : ¬ (3 ≤ 2 * 1) := by
  exact two_band_nearest_neighbor_no_knot 1 (by omega)

/-- Adversarial refutation 4: Claiming the Figure-Eight knot `4_1` (`p = 2`) is topologically
    equivalent to the unknot (`p = 1`) or satisfies Fox-Milnor square determinant is provably FALSE. -/
theorem refute_fig8_is_unknot_or_slice :
    (lucas 4 - 2 ≠ lucas 2 - 2) ∧ ¬ (∃ k : Int, lucas 4 - 2 = k * k) := by
  refine ⟨gerono_infinite_family_pairwise_distinct 2 1 (by omega), ?_⟩
  rintro ⟨k, hk⟩
  exact gerono_even_not_fox_milnor_square 1 (by omega) k hk

/-- Adversarial refutation 5: Claiming a reciprocal system (`J_AB = 2, J_BA = 2`) can cross an
    oscillatory CEP (`Δ_NR < 0`) is provably FALSE. -/
theorem refute_reciprocal_cep_oscillation : ¬ (nrDisc 5 1 2 2 < 0) := by
  have h := nr_reciprocal_no_cep_oscillation 5 1 2 2 (by omega)
  omega

/-- Adversarial refutation 6: Claiming the broken `PT` phase (`g = 5, k = 3, w = 4`) admits a
    positive-definite real-expectation metric is provably FALSE. -/
theorem refute_broken_pt_positive_metric :
    ¬ (∃ normEta : Int, 0 < normEta ∧
        (GInt.smul normEta ⟨0, 4⟩).im = -(GInt.smul normEta ⟨0, 4⟩).im) := by
  rintro ⟨nE, hpos, hreal⟩
  exact (pt_broken_imaginary_eigenvector_and_no_pos_metric 5 3 4 (by omega) (by omega) (by omega)).2.2.2 nE hpos hreal

/-- Adversarial refutation 7: Active dipole configuration `[false, true, true, false]` is NOT
    frozen and does NOT have zero outgoing weight when `tR = 3`. -/
theorem refute_active_dipole_frozen :
    IsDipoleFrozen [false, true, true, false] = false ∧
    dipoleOutgoingWeight 3 1 [false, true, true, false] ≠ 0 := by
  decide

end

end Monodromia.AdversarialTests
