// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander S. Donahue
//
// MONODROMIA Live WebGL2 + Canvas2D + 48 kHz AudioWorklet Observatory Controller

import {
  geronoBlochBands,
  twoBandTorusKnot,
  geronoDiscriminant,
  geronoKnotDeterminant,
  geronoSpectralWinding,
  geronoBipolarOBCChain,
  traceBraid3,
  tl3WordBracket,
  hatanoNelsonSpectrum,
  epPetermannMetrics,
  epRiemannSheetValues,
  nrCEPAnalysis,
  NonReciprocalField2D,
  ptDimerAnalysis,
  dipoleChainAnalyze,
  PLASTIC_SQUARED,
} from '../engine/monodromia-core.js';

const glCanvas = document.getElementById('gl-canvas');
const ovCanvas = document.getElementById('overlay-canvas');
const ctx2d = ovCanvas.getContext('2d');
const hudEl = document.getElementById('stage-hud');
const ctrlBox = document.getElementById('controls-container');
const teleEl = document.getElementById('telemetry-list');
const thmEl = document.getElementById('theorem-card');
const fpsEl = document.getElementById('fps-readout');

const reducedMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

// ============================================================================
// STATE
// ============================================================================
const state = {
  mode: 'knots',
  paused: false,
  audioOn: false,
  time: 0,
  camYaw: 0.62,
  camPitch: 0.42,
  camDist: 7.4,
  dragging: false,
  lastX: 0,
  lastY: 0,
  // Mode 1: Knots
  knotPreset: 'gerono2',
  surgeryAlpha: 1.0,
  // Mode 2: GBZ
  gbzModel: 'hatano',
  gbzN: 24,
  gbzRatio: 2.0,
  gbzLogEps: -8.0,
  gbzCache: null,
  // Mode 3: EP_n
  epOrder: 3,
  epRadius: 0.25,
  epTheta: 0.0,
  // Mode 4: Anti-Newtonian PDE
  cepRA: 1.0,
  cepRB: 1.0,
  cepJAB: 0.9,
  cepJBA: -0.9,
  pde: new NonReciprocalField2D(48, 2026),
  // Mode 5: Dipole Scars
  dipoleL: 10,
  dipoleTR: 2.5,
  dipoleTL: 0.4,
  dipoleCache: null,
};

// ============================================================================
// 48 kHz AUDIOWORKLET BRIDGE
// ============================================================================
let audioCtx = null;
let audioNode = null;

async function toggleAudio() {
  const btn = document.getElementById('btn-audio');
  if (!state.audioOn) {
    try {
      if (!audioCtx) {
        audioCtx = new AudioContext({ sampleRate: 48000 });
        await audioCtx.audioWorklet.addModule('./audio-worklet.js');
        audioNode = new AudioWorkletNode(audioCtx, 'monodromia-sonifier', {
          outputChannelCount: [2],
        });
        audioNode.connect(audioCtx.destination);
      }
      if (audioCtx.state === 'suspended') await audioCtx.resume();
      state.audioOn = true;
      audioNode.port.postMessage({ active: true });
      btn.textContent = 'Audio: ON (48 kHz)';
      btn.setAttribute('aria-pressed', 'true');
    } catch {
      btn.textContent = 'Audio: N/A';
    }
  } else {
    state.audioOn = false;
    if (audioNode) audioNode.port.postMessage({ active: false });
    btn.textContent = 'Audio: OFF';
    btn.setAttribute('aria-pressed', 'false');
  }
}

function updateAudioParams(voices, modRate, modDepth) {
  if (state.audioOn && audioNode) {
    audioNode.port.postMessage({ voices, modRate, modDepth });
  }
}

// ============================================================================
// MINIMAL WEBGL2 3D RENDERER (TUBULAR KNOTS & RIEMANN SURFACES)
// ============================================================================
const gl = glCanvas.getContext('webgl2', { antialias: true, alpha: true });
let prog = null;
let vboPos = null, vboNorm = null, vboCol = null;

const VS_SRC = `#version 300 es
precision highp float;
layout(location=0) in vec3 aPos;
layout(location=1) in vec3 aNorm;
layout(location=2) in vec3 aCol;
uniform mat4 uMVP;
out vec3 vNorm;
out vec3 vCol;
out vec3 vPos;
void main() {
  vNorm = aNorm;
  vCol = aCol;
  vPos = aPos;
  gl_Position = uMVP * vec4(aPos, 1.0);
}`;

const FS_SRC = `#version 300 es
precision highp float;
in vec3 vNorm;
in vec3 vCol;
in vec3 vPos;
out vec4 fragColor;
void main() {
  vec3 N = normalize(vNorm);
  vec3 L1 = normalize(vec3(0.6, 0.8, 0.9));
  vec3 L2 = normalize(vec3(-0.7, -0.4, 0.6));
  float diff = max(dot(N, L1), 0.0) * 0.78 + max(dot(N, L2), 0.0) * 0.32 + 0.24;
  float rim = pow(1.0 - abs(N.z), 2.2) * 0.45;
  vec3 col = vCol * diff + vec3(0.35, 0.75, 1.0) * rim;
  fragColor = vec4(col, 1.0);
}`;

function initGL() {
  if (!gl) return;
  const compile = (type, src) => {
    const s = gl.createShader(type);
    gl.shaderSource(s, src);
    gl.compileShader(s);
    return s;
  };
  prog = gl.createProgram();
  gl.attachShader(prog, compile(gl.VERTEX_SHADER, VS_SRC));
  gl.attachShader(prog, compile(gl.FRAGMENT_SHADER, FS_SRC));
  gl.linkProgram(prog);
  vboPos = gl.createBuffer();
  vboNorm = gl.createBuffer();
  vboCol = gl.createBuffer();
  gl.enable(gl.DEPTH_TEST);
}

function mat4Perspective(fovRad, aspect, near, far) {
  const f = 1 / Math.tan(fovRad / 2);
  const nf = 1 / (near - far);
  return new Float32Array([
    f / aspect, 0, 0, 0,
    0, f, 0, 0,
    0, 0, (far + near) * nf, -1,
    0, 0, 2 * far * near * nf, 0,
  ]);
}
function mat4Mul(a, b) {
  const o = new Float32Array(16);
  for (let c = 0; c < 4; c++) {
    for (let r = 0; r < 4; r++) {
      o[c * 4 + r] =
        a[0 * 4 + r] * b[c * 4 + 0] +
        a[1 * 4 + r] * b[c * 4 + 1] +
        a[2 * 4 + r] * b[c * 4 + 2] +
        a[3 * 4 + r] * b[c * 4 + 3];
    }
  }
  return o;
}
function mat4Orbit(yaw, pitch, dist) {
  const cy = Math.cos(yaw), sy = Math.sin(yaw);
  const cp = Math.cos(pitch), sp = Math.sin(pitch);
  // Translate(0, 0, -dist) * RotX(pitch) * RotY(yaw)
  const rx = new Float32Array([1, 0, 0, 0, 0, cp, sp, 0, 0, -sp, cp, 0, 0, 0, 0, 1]);
  const ry = new Float32Array([cy, 0, -sy, 0, 0, 1, 0, 0, sy, 0, cy, 0, 0, 0, 0, 1]);
  const tr = new Float32Array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, -dist, 1]);
  return mat4Mul(tr, mat4Mul(rx, ry));
}

function buildTubeGeometry(curves, colors, radius = 0.085, radialSegs = 10) {
  const pos = [], norm = [], col = [];
  const pushTri = (p1, n1, c1, p2, n2, c2, p3, n3, c3) => {
    pos.push(...p1, ...p2, ...p3);
    norm.push(...n1, ...n2, ...n3);
    col.push(...c1, ...c2, ...c3);
  };
  for (let ci = 0; ci < curves.length; ci++) {
    const pts = curves[ci];
    const baseCol = colors[ci % colors.length];
    const N = pts.length;
    for (let i = 0; i < N - 1; i++) {
      const p0 = pts[i], p1 = pts[i + 1];
      const tx = p1[0] - p0[0], ty = p1[1] - p0[1], tz = p1[2] - p0[2];
      const tl = Math.hypot(tx, ty, tz) || 1;
      const T = [tx / tl, ty / tl, tz / tl];
      const up = Math.abs(T[1]) < 0.9 ? [0, 1, 0] : [1, 0, 0];
      const bx = T[1] * up[2] - T[2] * up[1], by = T[2] * up[0] - T[0] * up[2], bz = T[0] * up[1] - T[1] * up[0];
      const bl = Math.hypot(bx, by, bz) || 1;
      const B = [bx / bl, by / bl, bz / bl];
      const Nv = [B[1] * T[2] - B[2] * T[1], B[2] * T[0] - B[0] * T[2], B[0] * T[1] - B[1] * T[0]];
      const ring0 = [], ring1 = [], nrm = [];
      for (let s = 0; s <= radialSegs; s++) {
        const a = (2 * Math.PI * s) / radialSegs;
        const ca = Math.cos(a), sa = Math.sin(a);
        const nx = Nv[0] * ca + B[0] * sa, ny = Nv[1] * ca + B[1] * sa, nz = Nv[2] * ca + B[2] * sa;
        nrm.push([nx, ny, nz]);
        ring0.push([p0[0] + radius * nx, p0[1] + radius * ny, p0[2] + radius * nz]);
        ring1.push([p1[0] + radius * nx, p1[1] + radius * ny, p1[2] + radius * nz]);
      }
      for (let s = 0; s < radialSegs; s++) {
        pushTri(ring0[s], nrm[s], baseCol, ring1[s], nrm[s], baseCol, ring1[s + 1], nrm[s + 1], baseCol);
        pushTri(ring0[s], nrm[s], baseCol, ring1[s + 1], nrm[s + 1], baseCol, ring0[s + 1], nrm[s + 1], baseCol);
      }
    }
  }
  return { pos: new Float32Array(pos), norm: new Float32Array(norm), col: new Float32Array(col), count: pos.length / 3 };
}

function drawMesh(geom, mvp) {
  if (!gl || !prog || geom.count === 0) return;
  gl.viewport(0, 0, glCanvas.width, glCanvas.height);
  gl.clearColor(0.025, 0.04, 0.08, 1.0);
  gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
  gl.useProgram(prog);
  gl.uniformMatrix4fv(gl.getUniformLocation(prog, 'uMVP'), false, mvp);

  gl.bindBuffer(gl.ARRAY_BUFFER, vboPos);
  gl.bufferData(gl.ARRAY_BUFFER, geom.pos, gl.DYNAMIC_DRAW);
  gl.enableVertexAttribArray(0);
  gl.vertexAttribPointer(0, 3, gl.FLOAT, false, 0, 0);

  gl.bindBuffer(gl.ARRAY_BUFFER, vboNorm);
  gl.bufferData(gl.ARRAY_BUFFER, geom.norm, gl.DYNAMIC_DRAW);
  gl.enableVertexAttribArray(1);
  gl.vertexAttribPointer(1, 3, gl.FLOAT, false, 0, 0);

  gl.bindBuffer(gl.ARRAY_BUFFER, vboCol);
  gl.bufferData(gl.ARRAY_BUFFER, geom.col, gl.DYNAMIC_DRAW);
  gl.enableVertexAttribArray(2);
  gl.vertexAttribPointer(2, 3, gl.FLOAT, false, 0, 0);

  gl.drawArrays(gl.TRIANGLES, 0, geom.count);
}

// ============================================================================
// UI CONTROLS & TELEMETRY BUILDER
// ============================================================================
function setTelemetry(rows) {
  teleEl.innerHTML = '';
  for (const [k, v, cls] of rows) {
    const dt = document.createElement('dt');
    dt.textContent = k;
    const dd = document.createElement('dd');
    dd.textContent = v;
    if (cls) dd.className = cls;
    teleEl.appendChild(dt);
    teleEl.appendChild(dd);
  }
}

function formatLPolyMap(m) {
  const keys = [...m.keys()].sort((a, b) => a - b);
  return keys.map(k => {
    const v = m.get(k);
    const tDeg = -k / 4;
    const lbl = tDeg === 0 ? '' : (Number.isInteger(tDeg) ? `t^${tDeg}` : `A^${k}`);
    return `${v > 0n ? '+' : ''}${v}${lbl}`;
  }).join(' ').replace(/^\+/, '');
}

function buildControls() {
  ctrlBox.innerHTML = '<h2>Interactive Parameters</h2>';
  const addSelect = (id, label, options, val, onChange) => {
    const row = document.createElement('div');
    row.className = 'ctrl-row';
    const l = document.createElement('label');
    l.htmlFor = id; l.textContent = label;
    const s = document.createElement('select');
    s.id = id;
    for (const [ov, ol] of options) {
      const o = document.createElement('option');
      o.value = ov; o.textContent = ol;
      if (ov === val) o.selected = true;
      s.appendChild(o);
    }
    s.addEventListener('change', () => onChange(s.value));
    row.appendChild(l); row.appendChild(s); ctrlBox.appendChild(row);
  };
  const addSlider = (id, label, min, max, step, val, fmt, onChange) => {
    const row = document.createElement('div');
    row.className = 'ctrl-row';
    const l = document.createElement('label');
    l.htmlFor = id;
    const sp = document.createElement('strong');
    sp.textContent = fmt(val);
    l.textContent = label + ' ';
    l.appendChild(sp);
    const inp = document.createElement('input');
    inp.id = id; inp.type = 'range'; inp.min = min; inp.max = max; inp.step = step; inp.value = val;
    inp.addEventListener('input', () => {
      const v = Number(inp.value);
      sp.textContent = fmt(v);
      onChange(v);
    });
    row.appendChild(l); row.appendChild(inp); ctrlBox.appendChild(row);
  };

  if (state.mode === 'knots') {
    addSelect('sel-knot', 'Non-Hermitian Bloch Knot Family', [
      ['gerono1', 'Gerono p=1 · Unknot (σ₁σ₂⁻¹) · 3-band'],
      ['gerono2', 'Gerono p=2 · Figure-Eight 4₁ (σ₁σ₂⁻¹)² · Hyperbolic'],
      ['gerono3', 'Gerono p=3 · Borromean Rings 6₂³ (σ₁σ₂⁻¹)³ · Brunnian'],
      ['gerono4', 'Gerono p=4 · Turk\'s Head 8₁₈ (σ₁σ₂⁻¹)⁴ · Hyperbolic'],
      ['gerono5', 'Gerono p=5 · Turk\'s Head 10₁₂₃ (σ₁σ₂⁻¹)⁵'],
      ['trefoil', '2-Band Trefoil 3₁ (R=2, w=3)'],
      ['hopf', '2-Band Hopf Link 2₁² (R=1, w=2)'],
    ], state.knotPreset, (v) => { state.knotPreset = v; refreshModeInfo(); });
    addSlider('sl-alpha', 'Surgery Deformation α (0 = EP collapse)', 0.0, 1.8, 0.02, state.surgeryAlpha,
      v => v.toFixed(2), (v) => { state.surgeryAlpha = v; refreshModeInfo(); });
    thmEl.innerHTML = `<p><code>T3a / T3b (SpectralKnots.lean)</code></p>
      <p>Gerono–Turk's-Head 3-band family has universal band gap <code>|ΔE| ≥ √3</code> and <code>Re Δ(e^{ik}) ≤ −783/4 &lt; 0</code> everywhere (exact zero discriminant winding!), yet pairwise-distinct Lucas knot determinants <code>L_{2p}−2</code> and Fox-Milnor non-slice even-<code>p</code> knots.</p>`;
  } else if (state.mode === 'gbz') {
    addSelect('sel-gbz', 'Non-Hermitian Crystal Model', [
      ['hatano', 'Hatano-Nelson Chain (PBC Ellipse → OBC Real Collapse)'],
      ['bipolar41', 'Gerono Figure-Eight 4₁ Crystal (Bipolar Left/Right Skin)'],
    ], state.gbzModel, (v) => { state.gbzModel = v; state.gbzCache = null; refreshModeInfo(); });
    addSlider('sl-gbz-n', 'Chain Length N', 8, 36, 2, state.gbzN, v => String(v),
      (v) => { state.gbzN = v; state.gbzCache = null; refreshModeInfo(); });
    addSlider('sl-gbz-r', 'Asymmetry Ratio r/ℓ (Hatano-Nelson)', 1.0, 3.0, 0.1, state.gbzRatio, v => v.toFixed(1),
      (v) => { state.gbzRatio = v; state.gbzCache = null; refreshModeInfo(); });
    addSlider('sl-gbz-eps', 'Corner Perturbation log₁₀(ε_R)', -14, 0, 0.2, state.gbzLogEps,
      v => v <= -13.9 ? '0 (OBC)' : `10^${v.toFixed(1)}`,
      (v) => { state.gbzLogEps = v; state.gbzCache = null; refreshModeInfo(); });
    thmEl.innerHTML = `<p><code>T1 (HatanoNelsonGBZ.lean)</code></p>
      <p>Exact cleared-denominator similarity <code>H_OBC D = D(rℓ A_path)</code> collapses the entire OBC spectrum onto <code>[−2rℓ, +2rℓ]</code>, while a corner link of exponentially tiny size <code>ε_crit = (ℓ/r)^{2m} r²</code> detonates the spectrum back into ℂ.</p>`;
  } else if (state.mode === 'ep') {
    addSlider('sl-ep-n', 'Exceptional Point Order n (EP_n)', 2, 6, 1, state.epOrder, v => `EP_${v}`,
      (v) => { state.epOrder = v; refreshModeInfo(); });
    addSlider('sl-ep-r', 'Perturbation Modulus |ε|', 0.01, 0.9, 0.01, state.epRadius, v => v.toFixed(2),
      (v) => { state.epRadius = v; refreshModeInfo(); });
    thmEl.innerHTML = `<p><code>T2 (ExceptionalPoints.lean)</code></p>
      <p>At <code>EP_n</code>, all <code>n</code> eigenstates coalesce into 1 Jordan vector; encircling <code>ε = r e^{iθ}</code> permutes sheets cyclically (requiring <code>n</code> full loops to close!). Meanwhile Petermann noise <code>K_n(ε)</code> cancels <code>|dλ/dε|²</code> identically: <code>SNR_Pet² = 1 / S_n(|ε|^{2/n})² &lt; 1</code>.</p>`;
  } else if (state.mode === 'cep') {
    addSlider('sl-cep-jab', 'Coupling J_AB (A chases B)', -1.5, 1.5, 0.05, state.cepJAB, v => v.toFixed(2),
      (v) => { state.cepJAB = v; refreshModeInfo(); });
    addSlider('sl-cep-jba', 'Coupling J_BA (B flees A when < 0)', -1.5, 1.5, 0.05, state.cepJBA, v => v.toFixed(2),
      (v) => { state.cepJBA = v; refreshModeInfo(); });
    addSlider('sl-cep-ra', 'Gain r_A', 0.2, 1.8, 0.05, state.cepRA, v => v.toFixed(2),
      (v) => { state.cepRA = v; refreshModeInfo(); });
    addSlider('sl-cep-rb', 'Gain r_B', 0.2, 1.8, 0.05, state.cepRB, v => v.toFixed(2),
      (v) => { state.cepRB = v; refreshModeInfo(); });
    thmEl.innerHTML = `<p><code>T4 / T5 (NonReciprocalCEP.lean &amp; PTSymmetryMetric.lean)</code></p>
      <p>Breaking Newton's 3rd law (<code>J_AB J_BA &lt; 0</code>) crosses a Critical Exceptional Point at <code>|J_AB J_BA| = (r_A − r_B)²/4</code>, shattering static order into quadrature time-crystalline rotation (<code>Δφ = ±90°</code>, <code>Ω = ∓J</code>) with non-zero curl <code>J_AB − J_BA ≠ 0</code>.</p>`;
  } else if (state.mode === 'scars') {
    addSlider('sl-dip-l', 'Dipole Spin-Chain Length L', 4, 12, 1, state.dipoleL, v => `L = ${v} (2^${v} states)`,
      (v) => { state.dipoleL = v; state.dipoleCache = null; refreshModeInfo(); });
    addSlider('sl-dip-tr', 'Right Dipole Hop t_R (0110 → 1001)', 0.1, 4.0, 0.1, state.dipoleTR, v => v.toFixed(1),
      (v) => { state.dipoleTR = v; state.dipoleCache = null; refreshModeInfo(); });
    addSlider('sl-dip-tl', 'Left Dipole Hop t_L (1001 → 0110)', 0.1, 4.0, 0.1, state.dipoleTL, v => v.toFixed(1),
      (v) => { state.dipoleTL = v; state.dipoleCache = null; refreshModeInfo(); });
    thmEl.innerHTML = `<p><code>T6 (DipoleScars.lean)</code></p>
      <p>Exact 4-state DFA proves frozen dipole scars obey <code>Z(L) = Z(L−1) + Z(L−2) + Z(L−4)</code>, growing asymptotically as <code>(ρ²)ᴸ ≈ 1.7549ᴸ</code> (Plastic Constant squared!), with identically <code>0.000</code> non-Hermitian skin drift for ALL <code>t_R, t_L</code>.</p>`;
  }
  refreshModeInfo();
}

function refreshModeInfo() {
  if (state.mode === 'knots') {
    const isGerono = state.knotPreset.startsWith('gerono');
    if (isGerono) {
      const p = Number(state.knotPreset.replace('gerono', ''));
      const traced = traceBraid3(k => geronoBlochBands(p, k, state.surgeryAlpha), 360);
      const det = geronoKnotDeterminant(p);
      const isEven = p % 2 === 0;
      const wL = geronoSpectralWinding(p, { re: -1, im: 0 }, 400);
      const wR = geronoSpectralWinding(p, { re: 1, im: 0 }, 400);
      const wordStr = traced.word.length
        ? traced.word.map(([g, s]) => `σ${g}${s < 0 ? '⁻¹' : ''}`).join('·')
        : 'identity (trivial)';
      let jonesStr = 'computed for p≤4';
      if (p <= 4 && Math.abs(state.surgeryAlpha - 1) < 0.15) {
        const w = [];
        for (let i = 0; i < p; i++) { w.push([1, 1], [2, -1]); }
        jonesStr = formatLPolyMap(tl3WordBracket(w));
      }
      setTelemetry([
        ['Braid Word', wordStr, 'ok'],
        ['Discriminant Winding ν(Δ)', `${traced.writhe} (Half-Plane Re Δ ≤ −195.75)`, traced.writhe === 0 ? 'hot' : 'warn'],
        ['Min Band Gap |ΔE|', `${traced.minGap.toFixed(4)} (Exact √3 = 1.7321)`, traced.minGap > 0.2 ? 'ok' : 'warn'],
        ['Lucas Knot Det L_{2p}−2', `${det.toString()} (${isEven ? '5·F_p² Non-Slice' : 'L_p² Square'})`, isEven ? 'hot' : 'ok'],
        ['Bipolar Skin W(−1)/W(+1)', `${wL.toFixed(2)} / +${wR.toFixed(2)}`, 'ok'],
        ['TL₃ Jones V(t)', jonesStr, ''],
      ]);
    } else {
      const w = state.knotPreset === 'trefoil' ? 3 : 2;
      const rMin = Math.ceil(w / 2);
      setTelemetry([
        ['2-Band Torus Link', w === 3 ? 'Trefoil 3₁ (Chiral Knot)' : 'Hopf Link 2₁² (2-comp)', 'ok'],
        ['Discriminant Writhe ν(Δ)', `${w}`, 'hot'],
        ['Sharp Min Hopping Range', `R_min = ${rMin} (R=1 forbids all knots!)`, 'ok'],
        ['Knot Determinant', `${w}`, ''],
      ]);
    }
  } else if (state.mode === 'gbz') {
    if (state.gbzModel === 'hatano') {
      const tR = state.gbzRatio * state.gbzRatio;
      const tL = 1.0;
      const epsR = state.gbzLogEps <= -13.9 ? 0 : Math.pow(10, state.gbzLogEps);
      state.gbzCache = hatanoNelsonSpectrum(state.gbzN, tR, tL, epsR, 0);
      const maxIm = Math.max(...state.gbzCache.perturbed.map(e => Math.abs(e.im)));
      setTelemetry([
        ['Chain Length N', `${state.gbzN}`, ''],
        ['t_R / t_L', `${tR.toFixed(2)} / 1.00 (β = ${state.gbzCache.beta.toFixed(3)})`, 'ok'],
        ['Exact Critical ε_crit', state.gbzCache.epsCrit.toExponential(2), 'hot'],
        ['Current ε_R', epsR === 0 ? '0 (Exact OBC)' : epsR.toExponential(2), epsR > state.gbzCache.epsCrit ? 'warn' : 'ok'],
        ['Max |Im(E)| (OBC Collapse)', maxIm.toExponential(3), maxIm < 1e-6 ? 'ok' : 'hot'],
      ]);
    } else {
      const nCells = Math.min(10, Math.max(6, Math.floor(state.gbzN / 2)));
      state.gbzCache = geronoBipolarOBCChain(2, nCells);
      setTelemetry([
        ['Model', `Gerono Figure-Eight 4₁ (${nCells} unit cells = ${3 * nCells} sites)`, 'ok'],
        ['Left-Lobe CoM ⟨x/N⟩', state.gbzCache.meanLeftCoM.toFixed(4), 'hot'],
        ['Right-Lobe CoM ⟨x/N⟩', state.gbzCache.meanRightCoM.toFixed(4), 'ok'],
        ['Bipolar Edge Split |ΔCoM|', state.gbzCache.bipolarSplit.toFixed(4), 'ok'],
        ['Bulk Winding W(−1)/W(+1)', '−2 / +2 (Zero Total Writhe!)', 'hot'],
      ]);
    }
  } else if (state.mode === 'ep') {
    const m = epPetermannMetrics(state.epOrder, state.epRadius);
    const pt = ptDimerAnalysis(0.6, 1.0);
    setTelemetry([
      ['EP Order n', `EP_${m.order} (1D coalesced eigenspace)`, 'hot'],
      ['Monodromy Closure', `${m.order} full 360° loops (2π·${m.order})`, 'ok'],
      ['Classical |dλ/dε|²', m.splittingRateSq.toExponential(3), 'warn'],
      ['Petermann Factor K_n(ε)', m.petermannK.toExponential(3), 'hot'],
      ['Exact SNR_Pet² = 1/S_n²', `${m.snrPetSq.toFixed(6)} (< 1 ALWAYS!)`, 'ok'],
      ['Cancellation Rel. Error', m.relErr.toExponential(2), 'ok'],
      ['PT Unbroken Metric det(η)', `${pt.detEta.toFixed(2)} (η ≻ 0)`, ''],
    ]);
  } else if (state.mode === 'cep') {
    const a = nrCEPAnalysis(state.cepRA, state.cepRB, state.cepJAB, state.cepJBA);
    const t = state.pde.telemetry();
    setTelemetry([
      ['Phase Regime', a.phase.toUpperCase(), a.disc < 0 ? 'hot' : 'ok'],
      ['CEP Discriminant Δ_NR', a.disc.toFixed(4), a.disc < 0 ? 'hot' : 'ok'],
      ['Non-Variational Curl', `${a.curl.toFixed(2)} (No Lyapunov V!)`, Math.abs(a.curl) > 1e-4 ? 'hot' : 'ok'],
      ['Exact Chiral Speed Ω', a.omega.toFixed(4), 'ok'],
      ['Mean Field ⟨Δφ⟩', `${t.meanDeltaPhiDeg.toFixed(1)}° (Target ±90°)`, 'ok'],
      ['Mean Amplitudes |u_A|,|u_B|', `${t.meanAmpA.toFixed(2)}, ${t.meanAmpB.toFixed(2)}`, ''],
    ]);
  } else if (state.mode === 'scars') {
    state.dipoleCache = dipoleChainAnalyze(state.dipoleL, state.dipoleTR, state.dipoleTL);
    const d = state.dipoleCache;
    setTelemetry([
      ['Hilbert Space Dim 2^L', `${d.totalStates}`, ''],
      ['Exact Frozen 1D Scars', `${d.frozenCount} (Recurrence = ${d.recurrenceCount})`, 'ok'],
      ['Plastic² Growth Base ρ²', `${PLASTIC_SQUARED.toFixed(6)} (Z(L) ~ ρ^{2L})`, 'hot'],
      ['Active Krylov Sectors', `${d.activeSectorCount} (Max dim ${d.largestActiveSectorDim})`, ''],
      ['Active Skin Asymmetry', `${(d.activeSkinAsymmetry * 100).toFixed(1)}%`, 'warn'],
      ['Frozen Scar Skin Drift', `${d.frozenScarSkinDrift.toFixed(3)} (100% IMMUNE)`, 'ok'],
    ]);
  }
}

// ============================================================================
// RENDERING LOOPS FOR ALL 5 MODES
// ============================================================================
function renderKnots(t) {
  const isGerono = state.knotPreset.startsWith('gerono');
  const steps = 220;
  const curves = [];
  const palette = [
    [0.22, 0.74, 0.97],
    [0.96, 0.45, 0.71],
    [0.20, 0.83, 0.60],
  ];
  if (isGerono) {
    const p = Number(state.knotPreset.replace('gerono', ''));
    // Map (Re E, Im E, k) onto a 3D torus knot tube in R^3 so k=0 and k=2pi close seamlessly!
    const Rmaj = 2.45;
    for (let j = 0; j < 3; j++) {
      const pts = [];
      for (let i = 0; i <= steps; i++) {
        const k = (2 * Math.PI * i) / steps;
        const phi = (p * k + 2 * Math.PI * j) / 3;
        const reE = 2 * Math.cos(phi) * 0.48;
        const imE = state.surgeryAlpha * Math.sin(2 * phi) * 0.68;
        const rad = Rmaj + reE;
        pts.push([rad * Math.cos(k), imE * 1.45, rad * Math.sin(k)]);
      }
      curves.push(pts);
    }
    const g = buildTubeGeometry(curves, palette, 0.085, 10);
    const aspect = glCanvas.width / glCanvas.height;
    const mvp = mat4Mul(mat4Perspective(0.75, aspect, 0.1, 50), mat4Orbit(state.camYaw, state.camPitch, state.camDist));
    drawMesh(g, mvp);

    // Draw 2D Discriminant Half-Plane Inset on overlay canvas
    ctx2d.clearRect(0, 0, ovCanvas.width, ovCanvas.height);
    const bx = ovCanvas.width - 210, by = 16, bw = 194, bh = 135;
    ctx2d.fillStyle = 'rgba(7,11,20,0.85)';
    ctx2d.strokeStyle = 'rgba(56,189,248,0.45)';
    ctx2d.fillRect(bx, by, bw, bh);
    ctx2d.strokeRect(bx, by, bw, bh);
    ctx2d.fillStyle = '#8fa6cc';
    ctx2d.font = '11px monospace';
    ctx2d.fillText(`Δ(e^{ik}) Half-Plane (ν=0)`, bx + 10, by + 17);
    const ox = bx + bw - 34, oy = by + 76;
    ctx2d.strokeStyle = 'rgba(251,113,133,0.6)';
    ctx2d.beginPath(); ctx2d.moveTo(ox, by + 24); ctx2d.lineTo(ox, by + bh - 8); ctx2d.stroke();
    ctx2d.fillStyle = '#fb7185';
    ctx2d.beginPath(); ctx2d.arc(ox, oy, 3, 0, Math.PI * 2); ctx2d.fill();
    ctx2d.fillText('0', ox + 5, oy + 4);
    ctx2d.strokeStyle = '#34d399';
    ctx2d.lineWidth = 1.8;
    ctx2d.beginPath();
    for (let i = 0; i <= 180; i++) {
      const d = geronoDiscriminant(p, (2 * Math.PI * i) / 180);
      const px = ox + d.re * 0.42;
      const py = oy - d.im * 0.42;
      if (i === 0) ctx2d.moveTo(px, py); else ctx2d.lineTo(px, py);
    }
    ctx2d.stroke();
    hudEl.textContent = `3D Spectral Knot H_Ger^(${p}) · α=${state.surgeryAlpha.toFixed(2)} · Re Δ(e^{ik}) ≤ −195.75 < 0 (Zero Winding!)`;

    // Sonify live eigenvalues at phase k = t
    const bands = geronoBlochBands(p, t * 0.6, state.surgeryAlpha);
    updateAudioParams(
      bands.map((b, idx) => ({
        freq: 240 * Math.pow(2, (b.re + 2) / 5) + idx * 14,
        pan: Math.max(-1, Math.min(1, b.re * 0.45)),
        gain: 0.14,
      })),
      0.8 + 0.4 * p,
      0.03 * state.surgeryAlpha
    );
  } else {
    const w = state.knotPreset === 'trefoil' ? 3 : 2;
    const Rmaj = 2.4;
    for (let j = 0; j < 2; j++) {
      const pts = [];
      for (let i = 0; i <= steps; i++) {
        const k = (2 * Math.PI * i) / steps;
        const ev = twoBandTorusKnot(w, k, (1 - state.surgeryAlpha) * 0.9)[j];
        const rad = Rmaj + ev.re * 0.72;
        pts.push([rad * Math.cos(k), ev.im * 0.9, rad * Math.sin(k)]);
      }
      curves.push(pts);
    }
    const g = buildTubeGeometry(curves, palette, 0.1, 10);
    const aspect = glCanvas.width / glCanvas.height;
    const mvp = mat4Mul(mat4Perspective(0.75, aspect, 0.1, 50), mat4Orbit(state.camYaw, state.camPitch, state.camDist));
    drawMesh(g, mvp);
    ctx2d.clearRect(0, 0, ovCanvas.width, ovCanvas.height);
    hudEl.textContent = `2-Band Torus ${w === 3 ? 'Trefoil 3₁ (R_min = 2)' : 'Hopf Link 2₁² (R_min = 1)'} · Discriminant Writhe ν = ${w}`;
    const evs = twoBandTorusKnot(w, t * 0.7, 0);
    updateAudioParams(
      evs.map(e => ({ freq: 260 + (e.re + 1.2) * 140, pan: e.im * 0.7, gain: 0.18 })),
      1.5, 0.04
    );
  }
}

function renderGBZ() {
  if (gl) { gl.clearColor(0.025, 0.04, 0.08, 1); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT); }
  ctx2d.clearRect(0, 0, ovCanvas.width, ovCanvas.height);
  const W = ovCanvas.width, H = ovCanvas.height;
  if (!state.gbzCache) refreshModeInfo();
  const data = state.gbzCache;

  // Left panel: Complex E-plane; Right panel: Spatial Localization
  const leftW = Math.floor(W * 0.56);
  ctx2d.strokeStyle = 'rgba(56,189,248,0.22)';
  ctx2d.strokeRect(20, 20, leftW - 30, H - 70);
  ctx2d.strokeRect(leftW + 10, 20, W - leftW - 30, H - 70);

  const cx = 20 + (leftW - 30) / 2, cy = 20 + (H - 70) / 2;
  ctx2d.strokeStyle = 'rgba(143,166,204,0.25)';
  ctx2d.beginPath(); ctx2d.moveTo(30, cy); ctx2d.lineTo(leftW - 20, cy); ctx2d.moveTo(cx, 30); ctx2d.lineTo(cx, H - 60); ctx2d.stroke();

  if (state.gbzModel === 'hatano') {
    const scale = Math.min(leftW - 100, H - 140) / (2.5 * (state.gbzRatio * state.gbzRatio + 1));
    // PBC loop
    ctx2d.strokeStyle = 'rgba(56,189,248,0.55)';
    ctx2d.lineWidth = 2;
    ctx2d.beginPath();
    data.pbc.forEach((e, i) => {
      const px = cx + e.re * scale, py = cy - e.im * scale;
      if (i === 0) ctx2d.moveTo(px, py); else ctx2d.lineTo(px, py);
    });
    ctx2d.closePath(); ctx2d.stroke();
    // OBC real segment
    ctx2d.strokeStyle = '#34d399';
    ctx2d.lineWidth = 3;
    const rad = 2 * state.gbzRatio * scale;
    ctx2d.beginPath(); ctx2d.moveTo(cx - rad, cy); ctx2d.lineTo(cx + rad, cy); ctx2d.stroke();
    // Perturbed eigenvalues
    for (const e of data.perturbed) {
      ctx2d.fillStyle = Math.abs(e.im) > 1e-4 ? '#f472b6' : '#fbbf24';
      ctx2d.beginPath(); ctx2d.arc(cx + e.re * scale, cy - e.im * scale, 4.2, 0, Math.PI * 2); ctx2d.fill();
    }
    ctx2d.fillStyle = '#e6eefc'; ctx2d.font = '13px monospace';
    ctx2d.fillText('Complex Spectrum: PBC (Cyan) vs OBC (Green) vs ε_R (Pink/Gold)', 32, 42);

    // Right panel: Skin profile
    const rx0 = leftW + 30, rw = W - leftW - 70, ry0 = H - 90, rh = H - 150;
    ctx2d.fillText('Exponential Skin Localization |ψ_x|² ∝ β^{2x}', rx0, 42);
    const N = data.skinProfile.length;
    const maxP = Math.max(...data.skinProfile, 1e-6);
    for (let i = 0; i < N; i++) {
      const bh = (data.skinProfile[i] / maxP) * rh;
      const bw = Math.max(4, rw / N - 2);
      ctx2d.fillStyle = '#38bdf8';
      ctx2d.fillRect(rx0 + (i * rw) / N, ry0 - bh, bw, bh);
    }
    hudEl.textContent = `Hatano-Nelson N=${state.gbzN} · ε_crit=${data.epsCrit.toExponential(2)} · Drag log₁₀(ε_R) across threshold to detonate OBC spectrum!`;
    updateAudioParams([
      { freq: 180 + state.gbzRatio * 60, pan: -0.85, gain: 0.16 },
      { freq: 360 + Math.max(0, state.gbzLogEps + 12) * 24, pan: 0.2, gain: 0.12 },
    ], 1.4, 0.03);
  } else {
    // Bipolar Figure-Eight 4_1 OBC spectrum + edge pileup
    const scale = Math.min(leftW - 90, H - 150) / 5.0;
    // Draw PBC Gerono Lemniscate
    ctx2d.strokeStyle = 'rgba(56,189,248,0.45)';
    ctx2d.lineWidth = 2;
    ctx2d.beginPath();
    for (let i = 0; i <= 240; i++) {
      const phi = (2 * Math.PI * i) / 240;
      const px = cx + 2 * Math.cos(phi) * scale;
      const py = cy - Math.sin(2 * phi) * scale;
      if (i === 0) ctx2d.moveTo(px, py); else ctx2d.lineTo(px, py);
    }
    ctx2d.stroke();
    // Draw OBC eigenvalues colored by lobe
    for (const e of data.eigs) {
      ctx2d.fillStyle = e.re < 0 ? '#f472b6' : '#34d399';
      ctx2d.beginPath(); ctx2d.arc(cx + e.re * scale, cy - e.im * scale, 4, 0, Math.PI * 2); ctx2d.fill();
    }
    ctx2d.fillStyle = '#e6eefc'; ctx2d.font = '13px monospace';
    ctx2d.fillText('Gerono 4₁ Lemniscate PBC vs Finite OBC Bipolar Skin', 32, 42);
    // Right panel: Bipolar CoM bars
    const rx0 = leftW + 36, rw = W - leftW - 82, ry = H / 2 - 40;
    ctx2d.fillText('Bipolar Boundary Pileup (Left Lobe vs Right Lobe)', rx0, 42);
    ctx2d.fillStyle = '#f472b6';
    ctx2d.fillRect(rx0, ry, rw * data.meanLeftCoM, 36);
    ctx2d.fillStyle = '#e6eefc';
    ctx2d.fillText(`Re E < 0 (W=−2): ⟨x/N⟩ = ${data.meanLeftCoM.toFixed(3)}`, rx0, ry - 8);
    ctx2d.fillStyle = '#34d399';
    ctx2d.fillRect(rx0, ry + 84, rw * data.meanRightCoM, 36);
    ctx2d.fillStyle = '#e6eefc';
    ctx2d.fillText(`Re E > 0 (W=+2): ⟨x/N⟩ = ${data.meanRightCoM.toFixed(3)}`, rx0, ry + 76);
    hudEl.textContent = `Figure-Eight 4₁ Bipolar Skin: Zero total writhe yet opposite edges capture opposite energy lobes (|ΔCoM| = ${data.bipolarSplit.toFixed(3)})`;
    updateAudioParams([
      { freq: 210, pan: -0.9, gain: 0.16 },
      { freq: 315, pan: 0.9, gain: 0.16 },
    ], 1.1, 0.03);
  }
}

function renderEP(t) {
  const n = state.epOrder;
  state.epTheta = (t * 1.15) % (2 * Math.PI * n);
  const loopNum = Math.floor(state.epTheta / (2 * Math.PI)) + 1;

  // Build 3D Riemann sheets for w = (r e^{i theta})^{1/n} as helical tubes around EP_n!
  const curves = [];
  const palette = [
    [0.22, 0.74, 0.97], [0.96, 0.45, 0.71], [0.20, 0.83, 0.60],
    [0.98, 0.75, 0.14], [0.66, 0.55, 0.98], [0.98, 0.44, 0.52],
  ];
  for (let ring = 0; ring < 3; ring++) {
    const r = 0.22 + ring * 0.45;
    const pts = [];
    const totalSteps = 90 * n;
    for (let i = 0; i <= totalSteps; i++) {
      const th = (2 * Math.PI * n * i) / totalSteps;
      const amp = Math.pow(r, 1 / n);
      const reW = amp * Math.cos(th / n);
      const imW = amp * Math.sin(th / n);
      pts.push([r * 1.6 * Math.cos(th), reW * 1.35, r * 1.6 * Math.sin(th) + imW * 0.18]);
    }
    curves.push(pts);
  }
  const geom = buildTubeGeometry(curves, palette, 0.055, 8);
  const aspect = glCanvas.width / glCanvas.height;
  const mvp = mat4Mul(mat4Perspective(0.75, aspect, 0.1, 50), mat4Orbit(state.camYaw, state.camPitch, state.camDist));
  drawMesh(geom, mvp);

  // Overlay: EP_n complex sheet constellation & Petermann cancellation plot
  ctx2d.clearRect(0, 0, ovCanvas.width, ovCanvas.height);
  const bx = ovCanvas.width - 236, by = 16, bw = 220, bh = 165;
  ctx2d.fillStyle = 'rgba(7,11,20,0.86)';
  ctx2d.strokeStyle = 'rgba(244,114,182,0.5)';
  ctx2d.fillRect(bx, by, bw, bh);
  ctx2d.strokeRect(bx, by, bw, bh);
  ctx2d.fillStyle = '#e6eefc'; ctx2d.font = '11px monospace';
  ctx2d.fillText(`EP_${n} Sheet Orbit · Loop ${loopNum}/${n}`, bx + 10, by + 18);
  const sheets = epRiemannSheetValues(n, state.epRadius, state.epTheta);
  const ox = bx + bw / 2, oy = by + 98, sc = 56;
  ctx2d.strokeStyle = 'rgba(143,166,204,0.3)';
  ctx2d.beginPath(); ctx2d.arc(ox, oy, Math.pow(state.epRadius, 1 / n) * sc, 0, Math.PI * 2); ctx2d.stroke();
  sheets.forEach((s, idx) => {
    ctx2d.fillStyle = idx === 0 ? '#fbbf24' : '#38bdf8';
    ctx2d.beginPath();
    ctx2d.arc(ox + s.re * sc, oy - s.im * sc, idx === 0 ? 6 : 4, 0, Math.PI * 2);
    ctx2d.fill();
  });
  const m = epPetermannMetrics(n, state.epRadius);
  hudEl.textContent = `EP_${n} Monodromy: Loop ${loopNum}/${n} (State closes only after ${n} loops!) · K_${n}=${m.petermannK.toFixed(2)} · SNR_Pet²=${m.snrPetSq.toFixed(4)} < 1`;
  updateAudioParams(
    sheets.slice(0, 4).map((s, idx) => ({
      freq: 220 * Math.pow(2, (s.re + 1) * 0.65) + idx * 12,
      pan: Math.max(-1, Math.min(1, s.im)),
      gain: idx === 0 ? 0.18 : 0.1,
    })),
    1.2 + n * 0.4,
    0.05
  );
}

function renderCEP() {
  if (gl) { gl.clearColor(0.025, 0.04, 0.08, 1); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT); }
  if (!state.paused) {
    for (let k = 0; k < 2; k++) {
      state.pde.step(0.028, state.cepRA, state.cepRB, state.cepJAB, state.cepJBA, 0.18);
    }
  }
  const N = state.pde.size;
  const W = ovCanvas.width, H = ovCanvas.height;
  ctx2d.clearRect(0, 0, W, H);
  const imgSize = Math.min(W - 60, H - 80);
  const ox = Math.floor((W - imgSize) / 2), oy = Math.floor((H - imgSize) / 2) - 10;
  const cell = imgSize / N;
  const { ax, ay, bx, by } = state.pde;
  for (let y = 0; y < N; y++) {
    for (let x = 0; x < N; x++) {
      const i = y * N + x;
      const phiA = Math.atan2(ay[i], ax[i]);
      const phiB = Math.atan2(by[i], bx[i]);
      const dphi = Math.sin(phiA - phiB); // +1 / -1 = chiral quadrature!
      const amp = Math.min(1, 0.5 * (Math.hypot(ax[i], ay[i]) + Math.hypot(bx[i], by[i])));
      const r = Math.floor(255 * Math.max(0, 0.5 + 0.5 * Math.cos(phiA)) * amp);
      const g = Math.floor(255 * Math.max(0, 0.5 + 0.5 * dphi) * amp);
      const b = Math.floor(255 * Math.max(0, 0.5 + 0.5 * Math.sin(phiB)) * amp);
      ctx2d.fillStyle = `rgb(${r},${g},${b})`;
      ctx2d.fillRect(ox + x * cell, oy + y * cell, Math.ceil(cell), Math.ceil(cell));
    }
  }
  ctx2d.strokeStyle = 'rgba(56,189,248,0.45)';
  ctx2d.strokeRect(ox, oy, imgSize, imgSize);
  const a = nrCEPAnalysis(state.cepRA, state.cepRB, state.cepJAB, state.cepJBA);
  const tel = state.pde.telemetry();
  hudEl.textContent = `2D Anti-Newtonian Chase PDE · Δ_NR=${a.disc.toFixed(2)} (${a.phase}) · Curl=${a.curl.toFixed(2)} · ⟨Δφ⟩=${tel.meanDeltaPhiDeg.toFixed(1)}°`;
  if (Math.floor(state.pde.time * 20) % 6 === 0) refreshModeInfo();
  updateAudioParams([
    { freq: 196 + 80 * Math.abs(tel.meanQuadratureSin), pan: -0.65, gain: 0.16 },
    { freq: 294 + 90 * a.omega, pan: 0.65, gain: 0.16 },
  ], Math.max(0.5, a.omega * 2), 0.04);
}

function renderScars() {
  if (gl) { gl.clearColor(0.025, 0.04, 0.08, 1); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT); }
  ctx2d.clearRect(0, 0, ovCanvas.width, ovCanvas.height);
  if (!state.dipoleCache) refreshModeInfo();
  const d = state.dipoleCache;
  const W = ovCanvas.width, H = ovCanvas.height;

  // Left: Growth comparison log-plot of Z_frozen(L) vs Plastic^(2L) vs 2^L
  ctx2d.fillStyle = '#e6eefc'; ctx2d.font = '13px monospace';
  ctx2d.fillText(`Dipole Chain (0110 ↔ 1001) Krylov Shattering at L = ${d.L}`, 28, 38);

  const bx = 34, by = 66, bw = W * 0.47, bh = H - 135;
  ctx2d.strokeStyle = 'rgba(56,189,248,0.3)';
  ctx2d.strokeRect(bx, by, bw, bh);
  const dp = [1, 2, 4, 8, 14];
  for (let i = 5; i <= 12; i++) dp.push(dp[i - 1] + dp[i - 2] + dp[i - 4]);
  const maxLog = Math.log2(1 << 12);
  const drawSeries = (vals, color, label, ly) => {
    ctx2d.strokeStyle = color; ctx2d.lineWidth = 2.4; ctx2d.beginPath();
    vals.forEach((v, idx) => {
      const px = bx + 20 + (idx / 11) * (bw - 40);
      const py = by + bh - 24 - (Math.log2(Math.max(1, v)) / maxLog) * (bh - 50);
      if (idx === 0) ctx2d.moveTo(px, py); else ctx2d.lineTo(px, py);
    });
    ctx2d.stroke();
    ctx2d.fillStyle = color; ctx2d.font = '11.5px monospace';
    ctx2d.fillText(label, bx + 26, by + ly);
  };
  drawSeries(Array.from({ length: 12 }, (_, i) => 1 << (i + 1)), '#8fa6cc', 'Total Hilbert Dim 2^L', 22);
  drawSeries(Array.from({ length: 12 }, (_, i) => dp[i + 1]), '#34d399', 'Exact Frozen Scars Z(L) (0% Skin Drift)', 40);
  drawSeries(Array.from({ length: 12 }, (_, i) => Math.pow(PLASTIC_SQUARED, i + 1)), '#f472b6', 'Plastic-Squared Asymptote (ρ²)^L ≈ 1.7549^L', 58);

  // Right: Active Krylov Sector Dimension Histogram + Immune Scar Tower
  const rx = W * 0.54, rw = W * 0.42;
  ctx2d.strokeStyle = 'rgba(56,189,248,0.3)';
  ctx2d.strokeRect(rx, by, rw, bh);
  ctx2d.fillStyle = '#e6eefc'; ctx2d.font = '12px monospace';
  ctx2d.fillText(`Top Active Sectors vs ${d.frozenCount} Frozen Scars`, rx + 14, by + 22);
  const bars = [
    { label: `Frozen 1D Scars (×${d.frozenCount})`, val: d.frozenCount, col: '#34d399' },
    ...d.sectorHistogram.slice(0, 8).map((dim, idx) => ({
      label: `Active Krylov #${idx + 1} (dim ${dim})`, val: dim, col: '#f472b6',
    })),
  ];
  const maxBar = Math.max(...bars.map(b => b.val), 1);
  bars.forEach((b, idx) => {
    const y = by + 44 + idx * 34;
    const len = ((rw - 36) * Math.log10(1 + b.val)) / Math.log10(1 + maxBar);
    ctx2d.fillStyle = b.col;
    ctx2d.fillRect(rx + 18, y + 10, Math.max(4, len), 14);
    ctx2d.fillStyle = '#e6eefc'; ctx2d.font = '11px monospace';
    ctx2d.fillText(b.label, rx + 18, y + 7);
  });
  hudEl.textContent = `L=${d.L}: ${d.frozenCount}/${d.totalStates} states (${(d.frozenFraction * 100).toFixed(1)}%) are 100% skin-effect-immune frozen scars matching Z(L)=Z(L−1)+Z(L−2)+Z(L−4)!`;
  updateAudioParams([
    { freq: 220, pan: 0, gain: 0.14 },
    { freq: 220 * PLASTIC_SQUARED, pan: 0.55 * (state.dipoleTR > state.dipoleTL ? 1 : -1), gain: 0.14 },
  ], 1.0, 0.02);
}

// ============================================================================
// MAIN ANIMATION LOOP & INPUT BINDINGS
// ============================================================================
let lastFrame = performance.now();
let frames = 0, fpsTimer = 0;

function tick(now) {
  const dt = Math.min(0.05, (now - lastFrame) / 1000);
  lastFrame = now;
  frames++; fpsTimer += dt;
  if (fpsTimer >= 0.5) {
    fpsEl.textContent = `${Math.round(frames / fpsTimer)} Hz`;
    frames = 0; fpsTimer = 0;
  }
  if (!state.paused) {
    state.time += dt;
    if (!reducedMotion && !state.dragging && (state.mode === 'knots' || state.mode === 'ep')) {
      state.camYaw += dt * 0.28;
    }
  }
  if (state.mode === 'knots') renderKnots(state.time);
  else if (state.mode === 'gbz') renderGBZ();
  else if (state.mode === 'ep') renderEP(state.time);
  else if (state.mode === 'cep') renderCEP();
  else if (state.mode === 'scars') renderScars();

  requestAnimationFrame(tick);
}

function switchMode(mode) {
  state.mode = mode;
  document.querySelectorAll('.tab').forEach(btn => {
    const active = btn.dataset.mode === mode;
    btn.classList.toggle('active', active);
    btn.setAttribute('aria-selected', String(active));
  });
  buildControls();
}

document.querySelectorAll('.tab').forEach(btn => {
  btn.addEventListener('click', () => switchMode(btn.dataset.mode));
});
document.getElementById('btn-audio').addEventListener('click', toggleAudio);
document.getElementById('btn-pause').addEventListener('click', (e) => {
  state.paused = !state.paused;
  e.target.textContent = state.paused ? 'Resume' : 'Pause';
  e.target.setAttribute('aria-pressed', String(state.paused));
});
document.getElementById('btn-reset').addEventListener('click', () => {
  state.camYaw = 0.62; state.camPitch = 0.42; state.camDist = 7.4;
  state.pde.reset(2026);
  state.gbzCache = null; state.dipoleCache = null;
  refreshModeInfo();
});

glCanvas.addEventListener('pointerdown', (e) => {
  state.dragging = true; state.lastX = e.clientX; state.lastY = e.clientY;
  glCanvas.setPointerCapture(e.pointerId);
});
glCanvas.addEventListener('pointermove', (e) => {
  if (!state.dragging) return;
  state.camYaw += (e.clientX - state.lastX) * 0.008;
  state.camPitch = Math.max(-1.3, Math.min(1.3, state.camPitch + (e.clientY - state.lastY) * 0.008));
  state.lastX = e.clientX; state.lastY = e.clientY;
});
glCanvas.addEventListener('pointerup', () => { state.dragging = false; });
glCanvas.addEventListener('wheel', (e) => {
  e.preventDefault();
  state.camDist = Math.max(3.5, Math.min(14, state.camDist + e.deltaY * 0.004));
}, { passive: false });

window.addEventListener('keydown', (e) => {
  if (e.target && ['INPUT', 'SELECT', 'TEXTAREA'].includes(e.target.tagName)) return;
  const map = { '1': 'knots', '2': 'gbz', '3': 'ep', '4': 'cep', '5': 'scars' };
  if (map[e.key]) switchMode(map[e.key]);
  else if (e.key === ' ') { e.preventDefault(); document.getElementById('btn-pause').click(); }
  else if (e.key.toLowerCase() === 'm') toggleAudio();
  else if (e.key.toLowerCase() === 'r') document.getElementById('btn-reset').click();
});

initGL();
buildControls();
requestAnimationFrame(tick);
