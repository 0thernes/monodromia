// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander S. Donahue
//
// Hardware-Tagged Performance Benchmarks with Explicit Budgets (A37, B26, B27).

import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {
  hatanoNelsonSpectrum,
  geronoBipolarOBCChain,
  traceBraid3,
  geronoBlochBands,
  NonReciprocalField2D,
  dipoleChainAnalyze,
} from '../src/engine/monodromia-core.js';

function bench(name, budgetMs, runs, fn) {
  // Warmup
  fn();
  const times = [];
  for (let i = 0; i < runs; i++) {
    const t0 = performance.now();
    fn();
    times.push(performance.now() - t0);
  }
  times.sort((a, b) => a - b);
  const medianMs = times[Math.floor(times.length / 2)];
  const p95Ms = times[Math.min(times.length - 1, Math.floor(times.length * 0.95))];
  return {
    name,
    runs,
    medianMs: Number(medianMs.toFixed(3)),
    p95Ms: Number(p95Ms.toFixed(3)),
    budgetMs,
    withinBudget: medianMs <= budgetMs,
  };
}

const pde = new NonReciprocalField2D(48, 2026);
const suites = [
  bench('Hatano-Nelson N=24 QR spectrum', 15.0, 20, () => hatanoNelsonSpectrum(24, 4.0, 1.0, 1e-4, 0)),
  bench('Gerono 4_1 braid word trace (360 steps)', 5.0, 30, () => traceBraid3(k => geronoBlochBands(2, k, 1.0), 360)),
  bench('Gerono 4_1 finite OBC bipolar chain (8 cells, 24x24)', 30.0, 10, () => geronoBipolarOBCChain(2, 8)),
  bench('2D Anti-Newtonian Chase PDE step (48x48)', 5.0, 60, () => pde.step(0.028, 1.0, 1.0, 0.9, -0.9, 0.18)),
  bench('Dipole chain exact Krylov BFS (L=10, 1024 states)', 10.0, 30, () => dipoleChainAnalyze(10, 3.0, 0.3)),
];

const out = {
  version: '1.0.0',
  timestampUtc: new Date().toISOString(),
  hardware: {
    platform: process.platform,
    arch: process.arch,
    nodeVersion: process.version,
    cpuModel: os.cpus()[0]?.model || 'unknown',
    cpuCount: os.cpus().length,
  },
  allWithinBudget: suites.every(s => s.withinBudget),
  benchmarks: suites,
};

fs.mkdirSync('results', { recursive: true });
fs.writeFileSync(path.join('results', 'perf-benchmarks.json'), JSON.stringify(out, null, 2) + '\n', 'utf8');
console.log(JSON.stringify(out, null, 2));
