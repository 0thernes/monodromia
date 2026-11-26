// SPDX-License-Identifier: Apache-2.0
// Example 01: Infinite Gerono-Turk's-Head Spectral Knots, Half-Plane Barrier & Bipolar Skin

import {
  geronoBlochBands,
  geronoDiscriminant,
  geronoKnotDeterminant,
  geronoSpectralWinding,
  geronoBipolarOBCChain,
  traceBraid3,
  tl3WordBracket,
} from '../src/engine/monodromia-core.js';

console.log('=== Example 01: Gerono-Turk\'s-Head Spectral Knots (p = 1..4) ===');
const names = { 1: 'Unknot', 2: 'Figure-Eight 4_1', 3: 'Borromean Rings 6_2^3', 4: 'Turk\'s Head 8_18' };
for (let p = 1; p <= 4; p++) {
  const tr = traceBraid3(k => geronoBlochBands(p, k, 1.0), 360);
  const det = geronoKnotDeterminant(p);
  const wL = geronoSpectralWinding(p, { re: -1, im: 0 }, 600);
  const wR = geronoSpectralWinding(p, { re: 1, im: 0 }, 600);
  const maxRe = Math.max(...Array.from({ length: 180 }, (_, i) => geronoDiscriminant(p, (2 * Math.PI * i) / 180).re));
  const w = [];
  for (let i = 0; i < p; i++) w.push([1, 1], [2, -1]);
  const v = tl3WordBracket(w);
  console.log(`p=${p} (${names[p]}): det=${det} | writhe=${tr.writhe} | max Re(Δ)=${maxRe.toFixed(2)} | W(±1)=${wL.toFixed(1)}/+${wR.toFixed(1)} | V_0=${v.get(0)}`);
}
const obc = geronoBipolarOBCChain(2, 8);
console.log(`Figure-Eight 4_1 OBC (8 cells): Left-lobe CoM=${obc.meanLeftCoM.toFixed(3)}, Right-lobe CoM=${obc.meanRightCoM.toFixed(3)}, Split=${obc.bipolarSplit.toFixed(3)}`);
