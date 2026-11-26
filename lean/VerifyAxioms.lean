module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

public import MonodromiaProofs
public import Solution
public import PalomarSolution

/-!
# Exhaustive Kernel Axiom Audit (`VerifyAxioms.lean`)

Prints exact kernel axiom dependencies for every theorem across all 6 pillars,
NonVacuity witnesses, AdversarialTests refutations, and Palomar comparator targets.
Allowed axioms strictly within `[propext, Classical.choice, Quot.sound]` (or zero axioms).
-/

-- Pillar I: Hatano-Nelson NHSE & Corner-Perturbation Catastrophe
#print axioms Monodromia.HatanoNelsonGBZ.hn_obc_imaginary_gauge_similarity
#print axioms Monodromia.HatanoNelsonGBZ.hn_obc_matrix_similarity
#print axioms Monodromia.HatanoNelsonGBZ.gauge_exponential_step
#print axioms Monodromia.HatanoNelsonGBZ.hn_obc_zero_even
#print axioms Monodromia.HatanoNelsonGBZ.hn_obc_zero_odd
#print axioms Monodromia.HatanoNelsonGBZ.hn_dual_corner_det3
#print axioms Monodromia.HatanoNelsonGBZ.hn_dual_corner_det4
#print axioms Monodromia.HatanoNelsonGBZ.hn_exponential_corner_catastrophe
#print axioms Monodromia.HatanoNelsonGBZ.hn_threshold_strict_exponential_decay
#print axioms Monodromia.HatanoNelsonGBZ.hn_pbc_reduction

-- Pillar II: Arbitrary-Order EP_n & Universal Petermann-Sensitivity Cancellation
#print axioms Monodromia.ExceptionalPoints.nilpShift_pow_entry
#print axioms Monodromia.ExceptionalPoints.ep_nilpotent_order_n
#print axioms Monodromia.ExceptionalPoints.ep_nilpotent_sharp_corner
#print axioms Monodromia.ExceptionalPoints.jordanEP_matVec
#print axioms Monodromia.ExceptionalPoints.ep_eigenspace_strictly_1d
#print axioms Monodromia.ExceptionalPoints.epPerturbed_matVec
#print axioms Monodromia.ExceptionalPoints.ep_puiseux_right_eigenvector
#print axioms Monodromia.ExceptionalPoints.ep_puiseux_left_eigenvector
#print axioms Monodromia.ExceptionalPoints.ep_biorthogonal_inner_product
#print axioms Monodromia.ExceptionalPoints.ep_right_vec_normSq
#print axioms Monodromia.ExceptionalPoints.ep_left_vec_normSq
#print axioms Monodromia.ExceptionalPoints.geomSum_gt_one
#print axioms Monodromia.ExceptionalPoints.ep_petermann_snr_strictly_decreasing_in_order
#print axioms Monodromia.ExceptionalPoints.ep_petermann_snr_strictly_below_one
#print axioms Monodromia.ExceptionalPoints.ep_petermann_exact_cancellation_bridge

-- Pillar III: Spectral Knots, Gerono-Turk's-Head Family, Burau/Lucas & TL_3 Jones
#print axioms Monodromia.SpectralKnots.two_band_hopping_range_sharp_bound
#print axioms Monodromia.SpectralKnots.two_band_nearest_neighbor_no_knot
#print axioms Monodromia.SpectralKnots.two_band_trefoil_cinquefoil_thresholds
#print axioms Monodromia.SpectralKnots.gerono_universal_gap_identity
#print axioms Monodromia.SpectralKnots.gerono_universal_gap_lower_bound
#print axioms Monodromia.SpectralKnots.gerono_exact_discriminant_poly
#print axioms Monodromia.SpectralKnots.gerono_half_plane_discriminant_barrier
#print axioms Monodromia.SpectralKnots.burau_yang_baxter
#print axioms Monodromia.SpectralKnots.burau_inverses
#print axioms Monodromia.SpectralKnots.lucas_eq_fib_sum
#print axioms Monodromia.SpectralKnots.gerono_burau_pow_fib
#print axioms Monodromia.SpectralKnots.gerono_burau_det_one
#print axioms Monodromia.SpectralKnots.gerono_knot_determinant_lucas
#print axioms Monodromia.SpectralKnots.fib_pos
#print axioms Monodromia.SpectralKnots.lucas_pos
#print axioms Monodromia.SpectralKnots.gerono_knot_determinant_strictly_increasing
#print axioms Monodromia.SpectralKnots.gerono_infinite_family_pairwise_distinct
#print axioms Monodromia.SpectralKnots.lucas_fib_quadratic_identities
#print axioms Monodromia.SpectralKnots.lucas_double_identity
#print axioms Monodromia.SpectralKnots.gerono_det_parity_factorization
#print axioms Monodromia.SpectralKnots.five_mul_sq_ne_sq
#print axioms Monodromia.SpectralKnots.gerono_even_not_fox_milnor_square
#print axioms Monodromia.SpectralKnots.tl3_yang_baxter_and_inverses
#print axioms Monodromia.SpectralKnots.tl3_gerono_jones_polynomials
#print axioms Monodromia.SpectralKnots.tl3_trefoil_chiral_separation
#print axioms Monodromia.SpectralKnots.fox_trapezoidal_torus_2_odd
#print axioms Monodromia.SpectralKnots.fox_trapezoidal_all_twist_knots

-- Pillar IV: Non-Reciprocal CEP & Chiral Quadrature Time Crystals
#print axioms Monodromia.NonReciprocalCEP.nr_reciprocal_no_cep_oscillation
#print axioms Monodromia.NonReciprocalCEP.nr_cep_jordan_defective
#print axioms Monodromia.NonReciprocalCEP.nr_chiral_requires_anti_newtonian
#print axioms Monodromia.NonReciprocalCEP.nr_chiral_quadrature_time_crystal
#print axioms Monodromia.NonReciprocalCEP.nr_chiral_twin_asymmetry
#print axioms Monodromia.NonReciprocalCEP.nr_equal_amp_static_impossible
#print axioms Monodromia.NonReciprocalCEP.nr_static_radial_energy_balance
#print axioms Monodromia.NonReciprocalCEP.nr_no_lyapunov_gradient_potential

-- Pillar V: PT-Symmetric Phase Transition & Pseudo-Hermitian Metric
#print axioms Monodromia.PTSymmetryMetric.pt_metric_intertwining
#print axioms Monodromia.PTSymmetryMetric.pt_metric_quadForm_exact
#print axioms Monodromia.PTSymmetryMetric.pt_unbroken_metric_pos_def
#print axioms Monodromia.PTSymmetryMetric.pt_ep2_metric_singular
#print axioms Monodromia.PTSymmetryMetric.pseudo_hermitian_eigenvalue_real
#print axioms Monodromia.PTSymmetryMetric.pseudo_hermitian_eta_orthogonality
#print axioms Monodromia.PTSymmetryMetric.pt_broken_imaginary_eigenvector_and_no_pos_metric

-- Pillar VI: Dipole-Conserving Non-Hermitian Scars & Plastic-Squared Shattering
#print axioms Monodromia.DipoleScars.dipole_gate_conserves_charge_and_dipole
#print axioms Monodromia.DipoleScars.dfa_baa_eq_aba
#print axioms Monodromia.DipoleScars.dfa_total_eq_zFrozen
#print axioms Monodromia.DipoleScars.exact_frozen_matches_zFrozen_small
#print axioms Monodromia.DipoleScars.plastic_constant_squared_factorization
#print axioms Monodromia.DipoleScars.zFrozen_pos_and_mono
#print axioms Monodromia.DipoleScars.zFrozen_strict_exponential_shattering
#print axioms Monodromia.DipoleScars.dipole_frozen_skin_effect_immune

-- Non-Vacuity Witnesses (7)
#print axioms Monodromia.NonVacuity.nonvac_pillar1_hatano_nelson
#print axioms Monodromia.NonVacuity.nonvac_pillar2_exceptional_points
#print axioms Monodromia.NonVacuity.nonvac_pillar3_spectral_knots
#print axioms Monodromia.NonVacuity.nonvac_pillar4_nonreciprocal_cep
#print axioms Monodromia.NonVacuity.nonvac_pillar5_pt_symmetry
#print axioms Monodromia.NonVacuity.nonvac_pillar6_dipole_scars
#print axioms Monodromia.NonVacuity.nonvac_all_pillars

-- Adversarial False-Variant Refutations (7)
#print axioms Monodromia.AdversarialTests.refute_symmetric_hatano_decay
#print axioms Monodromia.AdversarialTests.refute_ep_snr_exceeds_one
#print axioms Monodromia.AdversarialTests.refute_nearest_neighbor_trefoil
#print axioms Monodromia.AdversarialTests.refute_fig8_is_unknot_or_slice
#print axioms Monodromia.AdversarialTests.refute_reciprocal_cep_oscillation
#print axioms Monodromia.AdversarialTests.refute_broken_pt_positive_metric
#print axioms Monodromia.AdversarialTests.refute_active_dipole_frozen

-- Palomar Comparator Targets (9)
#print axioms Monodromia.Palomar.t1_hatano_nelson_gbz
#print axioms Monodromia.Palomar.t2_exceptional_point_petermann
#print axioms Monodromia.Palomar.t3a_spectral_knot_obstruction_and_gerono_barrier
#print axioms Monodromia.Palomar.t3b_burau_lucas_jones_and_fox_trapezoidal
#print axioms Monodromia.Palomar.t4_non_reciprocal_cep_and_chiral_matter
#print axioms Monodromia.Palomar.t5_pt_symmetry_and_pseudo_hermitian_metric
#print axioms Monodromia.Palomar.t6_dipole_scars_and_plastic_squared_shattering
#print axioms Monodromia.Palomar.t7_non_vacuity_sanity
#print axioms Monodromia.Palomar.prove_all_monodromia_theorems
