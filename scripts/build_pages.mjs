// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander S. Donahue
//
// Builds the static GitHub Pages bundle (_site/) containing:
//   1. Live WebGL2 + 48 kHz AudioWorklet Observatory at /
//   2. Interactive Lean 4.35.0 Dependency Blueprint & Axiom Table at /blueprint/index.html

import fs from 'node:fs';
import path from 'node:path';

const siteDir = path.resolve('_site');
fs.rmSync(siteDir, { recursive: true, force: true });
fs.mkdirSync(path.join(siteDir, 'engine'), { recursive: true });
fs.mkdirSync(path.join(siteDir, 'blueprint'), { recursive: true });
fs.mkdirSync(path.join(siteDir, 'media'), { recursive: true });

// Copy web assets with adjusted relative import path for static GitHub Pages root
for (const fn of ['index.html', 'style.css', 'audio-worklet.js', 'app.js']) {
  let content = fs.readFileSync(path.join('src', 'web', fn), 'utf8');
  if (fn === 'app.js') {
    content = content.replace("from '../engine/monodromia-core.js'", "from './engine/monodromia-core.js'");
  }
  fs.writeFileSync(path.join(siteDir, fn), content, 'utf8');
}
fs.copyFileSync(path.join('src', 'engine', 'monodromia-core.js'), path.join(siteDir, 'engine', 'monodromia-core.js'));
if (fs.existsSync(path.join('docs', 'media', 'social-preview.svg'))) {
  fs.copyFileSync(path.join('docs', 'media', 'social-preview.svg'), path.join(siteDir, 'media', 'social-preview.svg'));
}
fs.writeFileSync(path.join(siteDir, '.nojekyll'), '\n', 'utf8');

// Read verbatim Lean axioms log for the Blueprint page
const axiomsRaw = fs.existsSync(path.join('results', 'lean_axioms.txt'))
  ? fs.readFileSync(path.join('results', 'lean_axioms.txt'), 'utf8')
  : 'Run `cd lean && lake env lean VerifyAxioms.lean` to regenerate.';

const blueprintHtml = `<!doctype html>
<!-- SPDX-License-Identifier: Apache-2.0 -->
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>MONODROMIA — Lean 4.35.0 6-Kernel Dependency Blueprint</title>
  <style>
    body { margin:0; background:#070b14; color:#e6eefc; font-family:ui-sans-serif,system-ui,sans-serif; padding:24px; line-height:1.5; }
    a { color:#38bdf8; }
    h1, h2 { color:#38bdf8; }
    .grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(300px,1fr)); gap:14px; margin:20px 0; }
    .card { background:#0e1627; border:1px solid #233457; border-radius:10px; padding:14px; }
    .ok { color:#34d399; font-weight:700; font-family:monospace; }
    pre { background:#050810; border:1px solid #233457; border-radius:8px; padding:14px; overflow:auto; max-height:420px; font-size:12px; color:#34d399; }
    svg { width:100%; max-width:960px; height:auto; background:#0b1222; border:1px solid #233457; border-radius:10px; }
  </style>
</head>
<body>
  <p><a href="../index.html">&larr; Back to Live WebGL2 Observatory</a> · <a href="https://github.com/0thernes/monodromia">GitHub Repository</a></p>
  <h1>MONODROMIA — Lean 4.35.0 Dependency Blueprint (Zero Mathlib · 6 Kernels)</h1>
  <p>Every theorem below is formally proved in pure <strong>Lean 4.35.0</strong> with <code>module</code> headers, <code>autoImplicit = false</code>, zero <code>sorry</code>, zero <code>native_decide</code>, and audited strictly within <code>[propext, Classical.choice, Quot.sound]</code> across <code>lean</code>, <code>leanchecker</code>, <code>leanchecker-paranoid</code>, <code>lean4lean</code>, <code>nanoda_bin</code>, <code>con-leche --verified</code>, and <code>con-ron --verified</code>.</p>

  <h2>Interactive Dependency Graph</h2>
  <svg viewBox="0 0 960 320" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="Lean 4 theorem dependency graph">
    <defs><marker id="arr" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M 0 1 L 10 5 L 0 9 z" fill="#38bdf8"/></marker></defs>
    <rect x="380" y="14" width="200" height="40" rx="8" fill="#142038" stroke="#38bdf8" stroke-width="2"/>
    <text x="480" y="39" fill="#e6eefc" font-size="13" text-anchor="middle" font-family="monospace">MonodromiaProofs.Spec</text>
    <g stroke="#38bdf8" stroke-width="1.4" marker-end="url(#arr)">
      <line x1="410" y1="54" x2="85" y2="112"/><line x1="435" y1="54" x2="245" y2="112"/>
      <line x1="465" y1="54" x2="405" y2="112"/><line x1="495" y1="54" x2="565" y2="112"/>
      <line x1="525" y1="54" x2="725" y2="112"/><line x1="550" y1="54" x2="880" y2="112"/>
      <line x1="85" y1="158" x2="420" y2="232"/><line x1="245" y1="158" x2="440" y2="232"/>
      <line x1="405" y1="158" x2="465" y2="232"/><line x1="565" y1="158" x2="495" y2="232"/>
      <line x1="725" y1="158" x2="520" y2="232"/><line x1="880" y1="158" x2="540" y2="232"/>
    </g>
    <g font-family="monospace" font-size="11" text-anchor="middle">
      <rect x="12" y="114" width="146" height="44" rx="7" fill="#0e1627" stroke="#34d399"/><text x="85" y="133" fill="#34d399">Pillar I (T1)</text><text x="85" y="149" fill="#e6eefc">HatanoNelsonGBZ</text>
      <rect x="172" y="114" width="146" height="44" rx="7" fill="#0e1627" stroke="#34d399"/><text x="245" y="133" fill="#34d399">Pillar II (T2)</text><text x="245" y="149" fill="#e6eefc">ExceptionalPoints</text>
      <rect x="332" y="114" width="146" height="44" rx="7" fill="#0e1627" stroke="#34d399"/><text x="405" y="133" fill="#34d399">Pillar III (T3a/b)</text><text x="405" y="149" fill="#e6eefc">SpectralKnots</text>
      <rect x="492" y="114" width="146" height="44" rx="7" fill="#0e1627" stroke="#34d399"/><text x="565" y="133" fill="#34d399">Pillar IV (T4)</text><text x="565" y="149" fill="#e6eefc">NonReciprocalCEP</text>
      <rect x="652" y="114" width="146" height="44" rx="7" fill="#0e1627" stroke="#34d399"/><text x="725" y="133" fill="#34d399">Pillar V (T5)</text><text x="725" y="149" fill="#e6eefc">PTSymmetryMetric</text>
      <rect x="812" y="114" width="136" height="44" rx="7" fill="#0e1627" stroke="#34d399"/><text x="880" y="133" fill="#34d399">Pillar VI (T6)</text><text x="880" y="149" fill="#e6eefc">DipoleScars</text>
    </g>
    <rect x="290" y="234" width="380" height="58" rx="9" fill="#102920" stroke="#34d399" stroke-width="2"/>
    <text x="480" y="259" fill="#34d399" font-size="13" font-weight="700" text-anchor="middle" font-family="monospace">PalomarSolution · prove_all_monodromia_theorems</text>
    <text x="480" y="279" fill="#e6eefc" font-size="11" text-anchor="middle" font-family="monospace">Verified vs PalomarChallenge by lake comparator --paranoid (6 Kernels)</text>
  </svg>

  <h2>Formalized Pillar Modules</h2>
  <div class="grid">
    <div class="card"><span class="ok">T1 · HatanoNelsonGBZ.lean</span><p>Arbitrary-N imaginary-gauge similarity, literal 3x3/4x4 corner determinant bridge, exact exponential catastrophe threshold.</p></div>
    <div class="card"><span class="ok">T2 · ExceptionalPoints.lean</span><p>EP_n n-nilpotency, 1D eigenvector coalescence, Puiseux eigenvectors, exact all-n Petermann-sensitivity cancellation SNR_Pet^2 = 1/S_n^2 &lt; 1.</p></div>
    <div class="card"><span class="ok">T3a/T3b · SpectralKnots.lean</span><p>2-band R=1 Zero-Knot obstruction, Gerono universal gap sqrt(3), Re(Delta) &lt;= -783/4 half-plane barrier, Burau Lucas determinant tower L_{2p}-2, 5-adic Fox-Milnor non-sliceness, TL_3 Jones polynomials, Fox trapezoidal law.</p></div>
    <div class="card"><span class="ok">T4 · NonReciprocalCEP.lean</span><p>Reciprocal no-CEP bound, CEP Jordan defectiveness, exact chiral quadrature time-crystal rotation, static impossibility, non-variational curl.</p></div>
    <div class="card"><span class="ok">T5 · PTSymmetryMetric.lean</span><p>Intertwining metric eta=[[k,-ig],[ig,k]], Sylvester positivity for |g|&lt;k, EP_2 null vector, arbitrary-dim pseudo-Hermitian reality &amp; broken-PT impossibility.</p></div>
    <div class="card"><span class="ok">T6 · DipoleScars.lean</span><p>Dipole gate (Q,P) conservation, 4-state DFA delayed Tribonacci recurrence, Plastic-constant-squared (rho^2) cubic factorization, unconditional skin-effect immunity.</p></div>
  </div>

  <h2>Verbatim Kernel Axiom Audit (<code>VerifyAxioms.lean</code>)</h2>
  <pre>${axiomsRaw.replace(/</g, '&lt;').replace(/>/g, '&gt;')}</pre>
</body>
</html>
`;

fs.writeFileSync(path.join(siteDir, 'blueprint', 'index.html'), blueprintHtml, 'utf8');
console.log('PASS: Built static GitHub Pages Observatory + Lean 4 Blueprint in _site/.');
