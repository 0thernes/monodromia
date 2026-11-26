module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander S. Donahue

public import Challenge

/-!
# Palomar Comparator Challenge Contract (`PalomarChallenge.lean`)

Statement-only contract for `lake comparator --config comparator.json --paranoid`.
Excluded from `defaultTargets` in `lakefile.toml`; every theorem is proved with zero
`sorry`, zero `native_decide`, and zero custom axioms in `PalomarSolution.lean`.
-/

namespace Monodromia.Palomar

open Monodromia.Challenge

public theorem t1_hatano_nelson_gbz : T1_HatanoNelsonGBZ := by sorry
public theorem t2_exceptional_point_petermann : T2_ExceptionalPointPetermann := by sorry
public theorem t3a_spectral_knot_obstruction_and_gerono_barrier : T3a_SpectralKnotObstructionAndGeronoBarrier := by sorry
public theorem t3b_burau_lucas_jones_and_fox_trapezoidal : T3b_BurauLucasJonesAndFoxTrapezoidal := by sorry
public theorem t4_non_reciprocal_cep_and_chiral_matter : T4_NonReciprocalCEPAndChiralMatter := by sorry
public theorem t5_pt_symmetry_and_pseudo_hermitian_metric : T5_PTSymmetryAndPseudoHermitianMetric := by sorry
public theorem t6_dipole_scars_and_plastic_squared_shattering : T6_DipoleScarsAndPlasticSquaredShattering := by sorry
public theorem t7_non_vacuity_sanity : T7_NonVacuitySanity := by sorry
public theorem prove_all_monodromia_theorems : AllMonodromiaTheorems := by sorry

end Monodromia.Palomar
