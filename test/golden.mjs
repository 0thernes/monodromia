// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander S. Donahue
//
// Golden Snapshot Regression Test (B08): locks exact algebraic invariants across all 6 pillars.

import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {
  hnCharDualCornerBigInt,
  epPetermannMetrics,
  geronoKnotDeterminant,
  tl3WordBracket,
  zFrozenRecurrence,
  nrCEPAnalysis,
  ptDimerAnalysis,
} from '../src/engine/monodromia-core.js';

function computeSnapshot() {
  const jonesObj = (p) => {
    const w = [];
    for (let i = 0; i < p; i++) w.push([1, 1], [2, -1]);
    const m = tl3WordBracket(w);
    return Object.fromEntries([...m.entries()].sort((a, b) => a[0] - b[0]).map(([k, v]) => [String(k), Number(v)]));
  };
  return {
    version: '1.0.0',
    hatano_dual_corner_n4_2_1_3_5_7: hnCharDualCornerBigInt(2, 1, 3, 5, 7, 4).toString(),
    hatano_dual_corner_n6_3_2_1_0_4: hnCharDualCornerBigInt(3, 2, 1, 0, 4, 6).toString(),
    ep3_snr_sq_1e4: Number(epPetermannMetrics(3, 1e-4).snrPetSq.toFixed(12)),
    lucas_knot_dets_p1_to_p8: Array.from({ length: 8 }, (_, i) => Number(geronoKnotDeterminant(i + 1))),
    tl3_jones_p1: jonesObj(1),
    tl3_jones_p2_fig8: jonesObj(2),
    tl3_jones_p3_borromean: jonesObj(3),
    tl3_jones_p4_8_18: jonesObj(4),
    nr_cep_5_1_2_neg2: nrCEPAnalysis(5, 1, 2, -2).disc,
    pt_dimer_unbroken_3_5_det: ptDimerAnalysis(3, 5).detEta,
    dipole_frozen_scars_L1_to_L14: Array.from({ length: 14 }, (_, i) => zFrozenRecurrence(i + 1)),
  };
}

const goldenPath = path.resolve('test', 'golden', 'invariants.snapshot.json');
const current = computeSnapshot();
if (!fs.existsSync(goldenPath)) {
  fs.mkdirSync(path.dirname(goldenPath), { recursive: true });
  fs.writeFileSync(goldenPath, JSON.stringify(current, null, 2) + '\n', 'utf8');
  console.log(`Created golden snapshot at ${goldenPath}`);
} else {
  const expected = JSON.parse(fs.readFileSync(goldenPath, 'utf8'));
  assert.deepEqual(current, expected);
  console.log('  PASS  Golden snapshot invariants match bit-for-bit across all 6 pillars.');
}
