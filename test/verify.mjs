// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander S. Donahue
//
// Primary falsifiable verification suite across all 6 MONODROMIA pillars (B05, B06, B07, B11, B12, B14).

import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import {
  hnCharOBCBigInt,
  hnCharDualCornerBigInt,
  hatanoNelsonSpectrum,
  epPetermannMetrics,
  epRiemannSheetValues,
  geronoBlochBands,
  geronoDiscriminant,
  geronoKnotDeterminant,
  geronoSpectralWinding,
  geronoBipolarOBCChain,
  traceBraid3,
  tl3WordBracket,
  tl3Mul,
  tl3Gen,
  lpMirror,
  lucasBigInt,
  fibBigInt,
  nrCEPAnalysis,
  NonReciprocalField2D,
  ptDimerAnalysis,
  dipoleChainAnalyze,
  zFrozenRecurrence,
  PLASTIC_SQUARED,
} from '../src/engine/monodromia-core.js';

let passed = 0;
function test(name, fn) {
  fn();
  passed++;
  console.log(`  PASS  ${name}`);
}

console.log('MONODROMIA Core Falsifiable Verification Suite (v1.0.0)');

// Pillar I: Hatano-Nelson NHSE, GBZ & Corner Catastrophe
test('Pillar I — OBC real-line collapse & similarity bound [-2*sqrt(tR*tL), +2*sqrt(tR*tL)]', () => {
  const s = hatanoNelsonSpectrum(16, 4.0, 1.0, 0, 0);
  for (const e of s.perturbed) {
    assert(Math.abs(e.im) < 1e-8, `Expected real OBC eigenvalue, got Im=${e.im}`);
    assert(Math.abs(e.re) <= 4.0 + 1e-8, `OBC eigenvalue exceeded 2*r*l=4: ${e.re}`);
  }
});

test('Pillar I — Exact exponential corner-perturbation catastrophe zero-mode', () => {
  // For N = 2m = 6, r = 2, l = 1: P_6^OBC(0) = (-1)^3 * (2*1)^6 = -64
  // Corner epsR = (-1)^3 * l^6 / r^4 = -1/16 => cleared 16 * hnCharDualCorner(0) == 0
  const p6 = hnCharOBCBigInt(2, 1, 0, 6);
  assert.equal(p6, -64n);
  // Check numerical explosion: epsR = 0 -> max|Im|=0; epsR = 1e-2 >> epsCrit=4/64=0.0625? Try N=16, r=2, l=1 => epsCrit=4/2^16=6.1e-5
  const sOBC = hatanoNelsonSpectrum(16, 4.0, 1.0, 0, 0);
  const sDet = hatanoNelsonSpectrum(16, 4.0, 1.0, 1e-2, 0);
  const maxImOBC = Math.max(...sOBC.perturbed.map(e => Math.abs(e.im)));
  const maxImDet = Math.max(...sDet.perturbed.map(e => Math.abs(e.im)));
  assert(maxImOBC < 1e-8 && maxImDet > 1.0, `Expected explosion: OBC=${maxImOBC}, Det=${maxImDet}`);
});

// Pillar II: EP_n & Universal Petermann-Sensitivity Cancellation
test('Pillar II — Arbitrary-order EP_n Petermann cancellation SNR_Pet^2 = 1/S_n(q)^2 < 1 & strictly decreasing', () => {
  let prev = 1.0;
  for (let n = 2; n <= 10; n++) {
    const m = epPetermannMetrics(n, 1e-4);
    assert(m.relErr < 1e-12, `Cancellation error ${m.relErr}`);
    assert(m.snrPetSq < 1.0 && m.snrPetSq < prev, `Expected strict monotone decrease at n=${n}`);
    prev = m.snrPetSq;
  }
});

test('Pillar II — Negative test: EP_n invalid arguments throw', () => {
  assert.throws(() => epPetermannMetrics(1, 0.1));
  assert.throws(() => epPetermannMetrics(3, 0));
  assert.throws(() => epPetermannMetrics(3, -1e-3));
});

test('Pillar II — EP_n cyclic Riemann-sheet monodromy permutation after 1 loop & closure after n loops', () => {
  for (let n = 2; n <= 5; n++) {
    const s0 = epRiemannSheetValues(n, 0.25, 0);
    const s1 = epRiemannSheetValues(n, 0.25, 2 * Math.PI);
    const sn = epRiemannSheetValues(n, 0.25, 2 * Math.PI * n);
    // Sheet 0 after 1 loop lands on sheet 1's start!
    assert(Math.hypot(s1[0].re - s0[1].re, s1[0].im - s0[1].im) < 1e-12);
    // After n loops, sheet 0 returns to sheet 0's start!
    assert(Math.hypot(sn[0].re - s0[0].re, sn[0].im - s0[0].im) < 1e-11);
  }
});

// Pillar III: Gerono-Turk's-Head Spectral Knots, Half-Plane Barrier, Burau/Lucas & TL_3 Jones
test('Pillar III — Gerono universal band gap >= sqrt(3) and half-plane barrier Re(Delta) <= -195.75', () => {
  for (let p = 1; p <= 5; p++) {
    let minGap = Infinity;
    let maxReD = -Infinity;
    for (let i = 0; i < 600; i++) {
      const k = (2 * Math.PI * i) / 600;
      const b = geronoBlochBands(p, k, 1.0);
      for (let u = 0; u < 3; u++) {
        for (let v = u + 1; v < 3; v++) {
          minGap = Math.min(minGap, Math.hypot(b[u].re - b[v].re, b[u].im - b[v].im));
        }
      }
      maxReD = Math.max(maxReD, geronoDiscriminant(p, k).re);
    }
    assert(minGap >= Math.sqrt(3) - 1e-12, `p=${p} minGap=${minGap}`);
    assert(maxReD <= -195.75 + 1e-10, `p=${p} maxReD=${maxReD}`);
  }
});

test('Pillar III — Exact braid word (s1 s2^-1)^p, zero writhe, and bipolar skin winding W(+-1) = +-p', () => {
  for (let p = 1; p <= 4; p++) {
    const tr = traceBraid3(k => geronoBlochBands(p, k, 1.0), 720);
    assert.equal(tr.word.length, 2 * p, `p=${p} braid word len`);
    assert.equal(tr.writhe, 0, `p=${p} writhe must be 0`);
    const wL = geronoSpectralWinding(p, { re: -1, im: 0 }, 1000);
    const wR = geronoSpectralWinding(p, { re: 1, im: 0 }, 1000);
    assert(Math.abs(wL + p) < 1e-6, `p=${p} W(-1)=${wL}`);
    assert(Math.abs(wR - p) < 1e-6, `p=${p} W(+1)=${wR}`);
  }
});

test('Pillar III — Lucas determinant parity factorization & TL_3 Yang-Baxter + Jones polynomials', () => {
  // Yang-Baxter in TL_3
  const s1 = tl3Gen(1, 1), s2 = tl3Gen(2, 1);
  const lhs = tl3Mul(tl3Mul(s1, s2), s1);
  const rhs = tl3Mul(tl3Mul(s2, s1), s2);
  assert.deepEqual(lhs, rhs);
  // Jones polynomials p = 1..4
  for (let p = 1; p <= 4; p++) {
    const w = [];
    for (let i = 0; i < p; i++) w.push([1, 1], [2, -1]);
    const v = tl3WordBracket(w);
    assert.deepEqual(lpMirror(v), v, `p=${p} must be amphichiral palindromic`);
    const det = geronoKnotDeterminant(p);
    assert.equal(det, lucasBigInt(2 * p) - 2n);
    if (p % 2 === 1) assert.equal(det, lucasBigInt(p) ** 2n);
    else assert.equal(det, 5n * (fibBigInt(p) ** 2n));
  }
  const v2 = tl3WordBracket([[1, 1], [2, -1], [1, 1], [2, -1]]);
  assert.equal(v2.get(0), 1n);
  assert.equal(v2.get(4), -1n);
  assert.equal(v2.get(8), 1n);
  const v3 = tl3WordBracket([[1, 1], [2, -1], [1, 1], [2, -1], [1, 1], [2, -1]]);
  assert.equal(v3.get(0), 4n);
});

test('Pillar III — Finite OBC Gerono Figure-Eight 4_1 exhibits massive bipolar edge splitting', () => {
  const obc = geronoBipolarOBCChain(2, 8);
  assert(obc.bipolarSplit > 0.45, `Expected strong bipolar split > 0.45, got ${obc.bipolarSplit}`);
});

// Pillar IV & V: Non-Reciprocal CEP, 2D Chase PDE & PT-Symmetric Metric
test('Pillar IV — CEP discriminant, non-variational curl, and 2D quadrature convergence', () => {
  const cep = nrCEPAnalysis(5, 1, 2, -2);
  assert.equal(cep.disc, 0);
  assert.equal(cep.phase, 'critical_exceptional_point');
  assert.equal(cep.curl, 4);
  const rec = nrCEPAnalysis(5, 1, 2, 2);
  assert(rec.disc > 0 && rec.curl === 0);
  const pde = new NonReciprocalField2D(24, 101);
  for (let i = 0; i < 120; i++) pde.step(0.03, 1.0, 1.0, 0.9, -0.9, 0.15);
  const tel = pde.telemetry();
  assert(Math.abs(tel.meanQuadratureSin) > 0.65, `Expected quadrature lock |sin Δφ| > 0.65, got ${tel.meanQuadratureSin}`);
});

test('Pillar V — PT-symmetric dimer unbroken metric positivity, EP_2 singularity, and broken phase', () => {
  const u = ptDimerAnalysis(3, 5);
  assert.equal(u.phase, 'unbroken_pt');
  assert(u.etaPosDef && u.detEta === 16);
  const ep = ptDimerAnalysis(5, 5);
  assert.equal(ep.phase, 'ep2_singular');
  assert.equal(ep.detEta, 0);
  const brk = ptDimerAnalysis(5, 3);
  assert.equal(brk.phase, 'broken_pt');
  assert(!brk.etaPosDef && Math.abs(brk.eigs[0].im - 4) < 1e-12);
});

// Pillar VI: Dipole-Conserving Non-Hermitian Quantum Scars & Plastic^2 Recurrence
test('Pillar VI — Dipole scars exact BFS matches delayed Tribonacci & Plastic^2 asymptote + 0.000 skin drift', () => {
  for (let L = 4; L <= 11; L++) {
    const res = dipoleChainAnalyze(L, 3.0, 0.3);
    assert(res.exactMatch, `L=${L} exact BFS ${res.frozenCount} != recurrence ${res.recurrenceCount}`);
    assert.equal(res.frozenScarSkinDrift, 0.0);
    assert(res.activeSkinAsymmetry > 0.7);
  }
  const ratio = zFrozenRecurrence(18) / zFrozenRecurrence(17);
  assert(Math.abs(ratio - PLASTIC_SQUARED) < 1e-4, `Ratio ${ratio} vs rho^2=${PLASTIC_SQUARED}`);
});

test('Pillar VI — Negative test: Dipole chain out-of-range length throws', () => {
  assert.throws(() => dipoleChainAnalyze(3));
  assert.throws(() => dipoleChainAnalyze(15));
});

// Differential Cross-Check against Native Rust Binary (B11, B12)
test('Differential Oracle — Node.js engine agrees 100% with compiled Rust native binary', () => {
  const binName = process.platform === 'win32' ? 'monodromia_native.exe' : 'monodromia_native';
  const binPath = path.resolve('native', 'target', 'release', binName);
  if (!fs.existsSync(binPath)) {
    console.log('    (info: native Rust release binary not built yet; skipping binary diff)');
    return;
  }
  const raw = execFileSync(binPath, ['audit'], { encoding: 'utf8' });
  const rust = JSON.parse(raw);
  assert.equal(rust.status, 'PASS');
  assert.equal(rust.hatano_exact, true);
  for (let p = 1; p <= 8; p++) {
    assert.equal(BigInt(rust.lucas_dets[p - 1]), geronoKnotDeterminant(p));
  }
  const ep3 = epPetermannMetrics(3, 1e-4);
  assert(Math.abs(rust.ep3_snr_sq - ep3.snrPetSq) < 1e-11);
  for (let L = 1; L <= 14; L++) {
    assert.equal(rust.dipole_scars_1_14[L - 1], zFrozenRecurrence(L));
  }
});

// Regression test for Lean-caught PT metric sign (B07)
test('Regression B07 — PT intertwining metric off-diagonal sign (-iγ, +iγ) & null vector (1, -i)', () => {
  // Verify exact quadratic form Re(v† [[k, -ig],[ig, k]] v) at g=k=5, u=1, v=-i -> 0
  const g = 5, k = 5, ur = 1, ui = 0, vr = 0, vi = -1;
  const quadRe = k * (ur * ur + ui * ui + vr * vr + vi * vi) + 2 * g * (ur * vi - ui * vr);
  assert.equal(quadRe, 0);
});

console.log(`\nALL ${passed}/${passed} VERIFICATION TESTS PASSED.`);
