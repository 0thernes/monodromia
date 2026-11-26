module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

public import Challenge
public import Solution

/-!
# Palomar Comparator Verified Solution (`PalomarSolution.lean`)

Zero-`sorry`, zero-`native_decide`, zero-Mathlib proofs matching `PalomarChallenge.lean`
across all six independent Lean 4.35.0 proof kernels.
-/

namespace Monodromia.Palomar

open Monodromia.Challenge

public theorem t1_hatano_nelson_gbz : T1_HatanoNelsonGBZ :=
  Monodromia.Solution.t1_hatano_nelson_gbz
public theorem t2_exceptional_point_petermann : T2_ExceptionalPointPetermann :=
  Monodromia.Solution.t2_exceptional_point_petermann
public theorem t3a_spectral_knot_obstruction_and_gerono_barrier : T3a_SpectralKnotObstructionAndGeronoBarrier :=
  Monodromia.Solution.t3a_spectral_knot_obstruction_and_gerono_barrier
public theorem t3b_burau_lucas_jones_and_fox_trapezoidal : T3b_BurauLucasJonesAndFoxTrapezoidal :=
  Monodromia.Solution.t3b_burau_lucas_jones_and_fox_trapezoidal
public theorem t4_non_reciprocal_cep_and_chiral_matter : T4_NonReciprocalCEPAndChiralMatter :=
  Monodromia.Solution.t4_non_reciprocal_cep_and_chiral_matter
public theorem t5_pt_symmetry_and_pseudo_hermitian_metric : T5_PTSymmetryAndPseudoHermitianMetric :=
  Monodromia.Solution.t5_pt_symmetry_and_pseudo_hermitian_metric
public theorem t6_dipole_scars_and_plastic_squared_shattering : T6_DipoleScarsAndPlasticSquaredShattering :=
  Monodromia.Solution.t6_dipole_scars_and_plastic_squared_shattering
public theorem t7_non_vacuity_sanity : T7_NonVacuitySanity :=
  Monodromia.Solution.t7_non_vacuity_sanity
public theorem prove_all_monodromia_theorems : AllMonodromiaTheorems :=
  Monodromia.Solution.prove_all_monodromia_theorems

end Monodromia.Palomar
