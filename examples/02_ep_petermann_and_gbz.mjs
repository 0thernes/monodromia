// SPDX-License-Identifier: Apache-2.0
// Example 02: Arbitrary-Order EP_n Petermann Cancellation & Hatano-Nelson Corner Catastrophe

import { epPetermannMetrics, hatanoNelsonSpectrum } from '../src/engine/monodromia-core.js';

console.log('=== Example 02: EP_n Petermann Cancellation (eps = 1e-4) ===');
for (let n = 2; n <= 6; n++) {
  const m = epPetermannMetrics(n, 1e-4);
  console.log(`EP_${n}: |dλ/dε|²=${m.splittingRateSq.toExponential(2)} | K_${n}=${m.petermannK.toExponential(2)} | SNR_Pet²=${m.snrPetSq.toFixed(6)} (< 1) | relErr=${m.relErr.toExponential(1)}`);
}

console.log('\n=== Hatano-Nelson Corner Catastrophe (N=16, tR=4, tL=1) ===');
for (const eps of [0, 1e-6, 1e-4, 1e-2]) {
  const s = hatanoNelsonSpectrum(16, 4.0, 1.0, eps, 0);
  const maxIm = Math.max(...s.perturbed.map(e => Math.abs(e.im)));
  console.log(`epsR=${eps.toExponential(1)} (epsCrit=${s.epsCrit.toExponential(2)}) -> max |Im(E)| = ${maxIm.toExponential(3)}`);
}
