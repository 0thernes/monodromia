module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

public import Challenge
public import MonodromiaProofs

/-!
# Verified Solution Implementation (`Solution.lean`)

Zero-`sorry`, zero-`native_decide`, zero-Mathlib proof of every target in `Challenge.lean`.
-/

namespace Monodromia.Solution

open Monodromia.Spec
open Monodromia.Challenge
open Monodromia.HatanoNelsonGBZ
open Monodromia.ExceptionalPoints
open Monodromia.SpectralKnots
open Monodromia.NonReciprocalCEP
open Monodromia.PTSymmetryMetric
open Monodromia.DipoleScars
open Monodromia.NonVacuity

@[expose] public section

theorem t1_hatano_nelson_gbz : T1_HatanoNelsonGBZ := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro N r l i j hi hj
    exact hn_obc_matrix_similarity N r l i j hi hj
  · intro r l m
    exact ⟨hn_obc_zero_even r l m, hn_obc_zero_odd r l m⟩
  · intro r l epsR epsL lam
    exact ⟨hn_dual_corner_det3 r l epsR epsL lam, hn_dual_corner_det4 r l epsR epsL lam⟩
  · intro r l m hm
    exact hn_exponential_corner_catastrophe r l m hm
  · intro r l m hl hlr hm
    exact hn_threshold_strict_exponential_decay r l hl hlr m hm

theorem t2_exceptional_point_petermann : T2_ExceptionalPointPetermann := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro n i j hi hj
    exact ep_nilpotent_order_n n i j hi hj
  · intro n hn
    exact ep_nilpotent_sharp_corner n hn
  · intro n lam0 v heig j hj1 hjn
    exact ep_eigenspace_strictly_1d n lam0 v heig j hj1 hjn
  · intro n lam0 w hn
    exact ⟨ep_puiseux_right_eigenvector n lam0 w hn, ep_puiseux_left_eigenvector n lam0 w hn⟩
  · intro n w
    exact ep_petermann_exact_cancellation_bridge n w
  · intro q n hq hn
    exact ⟨ep_petermann_snr_strictly_below_one q hq n hn,
           ep_petermann_snr_strictly_decreasing_in_order q hq n⟩

theorem t3a_spectral_knot_obstruction_and_gerono_barrier :
    T3a_SpectralKnotObstructionAndGeronoBarrier := by
  refine ⟨?_, ?_, ?_, gerono_exact_discriminant_poly, ?_⟩
  · intro R m hm
    exact two_band_hopping_range_sharp_bound R m hm
  · intro m hm
    exact two_band_nearest_neighbor_no_knot m hm
  · intro D s hD
    exact ⟨gerono_universal_gap_identity D s, (gerono_universal_gap_lower_bound D s hD).1⟩
  · intro D c2 c4 hD hc2l hc2h hc4l hc4h
    exact gerono_half_plane_discriminant_barrier D c2 c4 hD hc2l hc2h hc4l hc4h

theorem t3b_burau_lucas_jones_and_fox_trapezoidal :
    T3b_BurauLucasJonesAndFoxTrapezoidal := by
  have htl := tl3_gerono_jones_polynomials
  refine ⟨burau_yang_baxter, ?_, ?_, ?_, tl3_yang_baxter_and_inverses.1, ?_, ?_, ?_⟩
  · intro p hp
    exact gerono_knot_determinant_lucas p hp
  · intro p q hne
    exact gerono_infinite_family_pairwise_distinct p q hne
  · intro m k hm
    exact gerono_even_not_fox_milnor_square m hm k
  · exact ⟨htl.1, htl.2.2.2.2.2.2.2.1, htl.2.2.2.2.2.2.2.2.1, htl.2.2.2.2.2.2.2.2.2,
           htl.2.2.2.2.1, htl.2.2.2.2.2.1, htl.2.2.2.2.2.2.1⟩
  · intro m
    exact fox_trapezoidal_torus_2_odd m
  · intro p hp
    exact fox_trapezoidal_all_twist_knots p hp

theorem t4_non_reciprocal_cep_and_chiral_matter : T4_NonReciprocalCEPAndChiralMatter := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro rA rB JAB JBA hrec
    exact nr_reciprocal_no_cep_oscillation rA rB JAB JBA hrec
  · intro rA rB JAB JBA hosc
    exact nr_chiral_requires_anti_newtonian rA rB JAB JBA hosc
  · intro rA rB JAB JBA hcep
    exact nr_cep_jordan_defective rA rB JAB JBA hcep
  · intro R J s hs
    exact nr_chiral_quadrature_time_crystal R J s hs
  · intro r R J s hR hJ hs hA hB
    exact nr_equal_amp_static_impossible r R J s hR hJ hs hA hB
  · intro JAB JBA hnr
    exact (nr_no_lyapunov_gradient_potential JAB JBA hnr).1

theorem t5_pt_symmetry_and_pseudo_hermitian_metric : T5_PTSymmetryAndPseudoHermitianMetric := by
  refine ⟨pt_metric_intertwining, ?_, ?_, ?_, ?_, ?_⟩
  · intro g k u v hk hunb hne
    exact pt_unbroken_metric_pos_def g k hk hunb u v hne
  · intro k hk
    exact (pt_ep2_metric_singular k hk).2.2.2
  · intro lam normEta hpos hreal
    exact pseudo_hermitian_eigenvalue_real lam normEta hpos hreal
  · intro l1 l2 ip hne hinter
    exact pseudo_hermitian_eta_orthogonality l1 l2 ip hne hinter
  · intro g k w hk hw hbrk normEta hpos hreal
    exact (pt_broken_imaginary_eigenvector_and_no_pos_metric g k w hk hw hbrk).2.2.2 normEta hpos hreal

theorem t6_dipole_scars_and_plastic_squared_shattering :
    T6_DipoleScarsAndPlasticSquaredShattering := by
  refine ⟨dipole_gate_conserves_charge_and_dipole,
          plastic_constant_squared_factorization,
          zFrozen_strict_exponential_shattering,
          dipole_frozen_skin_effect_immune⟩

theorem t7_non_vacuity_sanity : T7_NonVacuitySanity := nonvac_all_pillars

theorem prove_all_monodromia_theorems : AllMonodromiaTheorems :=
  ⟨t1_hatano_nelson_gbz,
   t2_exceptional_point_petermann,
   t3a_spectral_knot_obstruction_and_gerono_barrier,
   t3b_burau_lucas_jones_and_fox_trapezoidal,
   t4_non_reciprocal_cep_and_chiral_matter,
   t5_pt_symmetry_and_pseudo_hermitian_metric,
   t6_dipole_scars_and_plastic_squared_shattering,
   t7_non_vacuity_sanity⟩

end

end Monodromia.Solution
