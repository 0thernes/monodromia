// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander S. Donahue
//
// Property-Based & Metamorphic Testing Suite (B10, B14, B03) — deterministic prop_check runner.

import assert from 'node:assert/strict';
import {
  hnCharOBCBigInt,
  hnCharDualCornerBigInt,
  epPetermannMetrics,
  geronoBlochBands,
  geronoDiscriminant,
  geronoKnotDeterminant,
  nrCEPAnalysis,
  ptDimerAnalysis,
  zFrozenRecurrence,
} from '../src/engine/monodromia-core.js';

// Deterministic SplitMix-style property generator (`prop_check`)
function prop_check(name, trials, seed, prop) {
  let s = seed >>> 0;
  const nextInt = (lo, hi) => {
    s = (Math.imul(s, 1664525) + 1013904223) >>> 0;
    return lo + (s % (hi - lo + 1));
  };
  const nextFloat = (lo, hi) => {
    s = (Math.imul(s, 1664525) + 1013904223) >>> 0;
    return lo + (s / 4294967296) * (hi - lo);
  };
  for (let t = 0; t < trials; t++) {
    prop({ nextInt, nextFloat, trial: t });
  }
  console.log(`  PASS  prop_check: ${name} (${trials} trials, seed=${seed})`);
}

console.log('MONODROMIA Property-Based & Metamorphic Verification (B10 / B14)');

// Property 1: Hatano-Nelson OBC parity & symmetry P_N(r, l, lam) == P_N(l, r, lam) (metamorphic swap!)
prop_check('Hatano-Nelson OBC metamorphic r<->l symmetry & sign parity', 400, 1001, ({ nextInt }) => {
  const n = nextInt(2, 12);
  const r = nextInt(-6, 6);
  const l = nextInt(-6, 6);
  const lam = nextInt(-8, 8);
  assert.equal(hnCharOBCBigInt(r, l, lam, n), hnCharOBCBigInt(l, r, lam, n));
  const pNeg = hnCharOBCBigInt(r, l, -lam, n);
  const sign = n % 2 === 0 ? 1n : -1n;
  assert.equal(pNeg, sign * hnCharOBCBigInt(r, l, lam, n));
});

// Property 2: Dual-corner metamorphic swap (r,l,epsR,epsL) <-> (l,r,epsL,epsR) preserves determinant!
prop_check('Hatano-Nelson dual-corner metamorphic transpose invariance', 400, 1002, ({ nextInt }) => {
  const n = nextInt(3, 10);
  const r = nextInt(-5, 5);
  const l = nextInt(-5, 5);
  const er = nextInt(-5, 5);
  const el = nextInt(-5, 5);
  const lam = nextInt(-7, 7);
  assert.equal(
    hnCharDualCornerBigInt(r, l, er, el, lam, n),
    hnCharDualCornerBigInt(l, r, el, er, lam, n)
  );
});

// Property 3: EP_n Petermann cancellation holds across random orders & logarithmic scales
prop_check('EP_n Petermann SNR < 1 and strictly monotone in order n', 300, 1003, ({ nextInt, nextFloat }) => {
  const n = nextInt(2, 9);
  const eps = Math.pow(10, nextFloat(-7, -0.1));
  const m1 = epPetermannMetrics(n, eps);
  const m2 = epPetermannMetrics(n + 1, eps);
  assert(m1.relErr < 1e-11);
  assert(m1.snrPetSq < 1.0);
  assert(m2.snrPetSq < m1.snrPetSq);
});

// Property 4: Gerono universal band-gap & half-plane discriminant barrier over random (p, k)
prop_check('Gerono gap^2 >= 3 and Re(Delta) <= -195.75 over random (p, k)', 600, 1004, ({ nextInt, nextFloat }) => {
  const p = nextInt(1, 15);
  const k = nextFloat(0, 2 * Math.PI);
  const bands = geronoBlochBands(p, k, 1.0);
  for (let i = 0; i < 3; i++) {
    for (let j = i + 1; j < 3; j++) {
      const d2 = (bands[i].re - bands[j].re) ** 2 + (bands[i].im - bands[j].im) ** 2;
      assert(d2 >= 3.0 - 1e-11);
    }
  }
  const disc = geronoDiscriminant(p, k);
  assert(disc.re <= -195.75 + 1e-10);
});

// Property 5: Gerono Lucas knot determinants strictly increasing & parity-factored
prop_check('Gerono Lucas knot determinant strict monotonicity', 200, 1005, ({ nextInt }) => {
  const p = nextInt(1, 25);
  const q = p + nextInt(1, 10);
  assert(geronoKnotDeterminant(p) < geronoKnotDeterminant(q));
});

// Property 6: Non-reciprocal CEP & PT dimer invariants
prop_check('Non-reciprocal reciprocal-sign prevents oscillation; PT metric pos-def iff |g| < k', 400, 1006, ({ nextInt }) => {
  const rA = nextInt(-10, 10);
  const rB = nextInt(-10, 10);
  const j = nextInt(0, 10);
  const rec = nrCEPAnalysis(rA, rB, j, j);
  assert(rec.disc >= 0);
  const g = nextInt(-9, 9);
  const k = nextInt(1, 12);
  const pt = ptDimerAnalysis(g, k);
  assert.equal(pt.etaPosDef, Math.abs(g) < k);
});

// Property 7: Dipole scar delayed Tribonacci exponential shattering 2 * Z(L) < Z(L + 4)
prop_check('Dipole frozen scars 2*Z(L) < Z(L+4) for all L >= 1', 100, 1007, ({ nextInt }) => {
  const L = nextInt(1, 35);
  assert(2 * zFrozenRecurrence(L) < zFrozenRecurrence(L + 4));
});

console.log('\nALL 7 PROPERTY & METAMORPHIC SUITES (2,400 TRIALS) PASSED.');
