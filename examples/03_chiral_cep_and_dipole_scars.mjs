// SPDX-License-Identifier: Apache-2.0
// Example 03: Anti-Newtonian Chase-and-Run CEP & Plastic^2 Dipole Quantum Scars

import {
  nrCEPAnalysis,
  NonReciprocalField2D,
  dipoleChainAnalyze,
  PLASTIC_SQUARED,
} from '../src/engine/monodromia-core.js';

console.log('=== Example 03: Anti-Newtonian CEP & Plastic^2 Dipole Quantum Scars ===');
const cep = nrCEPAnalysis(1.0, 1.0, 0.9, -0.9);
console.log(`Anti-Newtonian CEP: Δ_NR=${cep.disc.toFixed(2)}, curl=${cep.curl.toFixed(2)}, Ω=${cep.omega.toFixed(2)}, phase=${cep.phase}`);
const pde = new NonReciprocalField2D(24, 2026);
for (let i = 0; i < 80; i++) pde.step(0.03, 1.0, 1.0, 0.9, -0.9, 0.16);
const tel = pde.telemetry();
console.log(`2D Chase PDE (t=${tel.time.toFixed(2)}): ⟨Δφ⟩=${tel.meanDeltaPhiDeg.toFixed(1)}°, ⟨sin Δφ⟩=${tel.meanQuadratureSin.toFixed(3)}`);

for (const L of [6, 8, 10, 12]) {
  const d = dipoleChainAnalyze(L, 3.0, 0.3);
  console.log(`Dipole L=${L}: frozen=${d.frozenCount}/${d.totalStates} (exact=${d.exactMatch}) | active_asym=${d.activeSkinAsymmetry.toFixed(3)} | scar_drift=${d.frozenScarSkinDrift.toFixed(3)} | ρ²=${PLASTIC_SQUARED.toFixed(6)}`);
}
