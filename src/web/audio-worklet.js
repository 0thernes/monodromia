// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander S. Donahue
//
// 48 kHz AudioWorkletProcessor mapping complex non-Hermitian eigenvalues & chiral
// monodromy into stereo harmonic synthesis (left-wall vs right-wall bipolar skin pan,
// Petermann excess shimmer, and quadrature chase beat).

class MonodromiaSonifier extends AudioWorkletProcessor {
  constructor() {
    super();
    this.phases = new Float64Array(6);
    this.freqs = new Float64Array([220, 277.18, 329.63, 440, 554.37, 659.25]);
    this.pans = new Float64Array([-0.6, 0.0, 0.6, -0.4, 0.4, 0.0]);
    this.gains = new Float64Array([0.16, 0.16, 0.16, 0.0, 0.0, 0.0]);
    this.modRate = 1.2;
    this.modDepth = 0.04;
    this.masterGain = 0.0;
    this.targetGain = 0.0;
    this.lfoPhase = 0;

    this.port.onmessage = (ev) => {
      const d = ev.data || {};
      if (typeof d.active === 'boolean') this.targetGain = d.active ? 0.18 : 0.0;
      if (Array.isArray(d.voices)) {
        for (let i = 0; i < 6; i++) {
          const v = d.voices[i];
          if (v) {
            this.freqs[i] = Math.max(60, Math.min(1800, Number(v.freq) || 220));
            this.pans[i] = Math.max(-1, Math.min(1, Number(v.pan) || 0));
            this.gains[i] = Math.max(0, Math.min(0.35, Number(v.gain) || 0));
          } else {
            this.gains[i] = 0;
          }
        }
      }
      if (typeof d.modRate === 'number') this.modRate = Math.max(0.1, Math.min(18, d.modRate));
      if (typeof d.modDepth === 'number') this.modDepth = Math.max(0, Math.min(0.25, d.modDepth));
    };
  }

  process(_inputs, outputs) {
    const out = outputs[0];
    if (!out || out.length === 0) return true;
    const chL = out[0];
    const chR = out[1] || chL;
    const dt = 1 / sampleRate;
    const twoPi = 2 * Math.PI;

    for (let i = 0; i < chL.length; i++) {
      this.masterGain += (this.targetGain - this.masterGain) * 0.0025;
      this.lfoPhase += twoPi * this.modRate * dt;
      if (this.lfoPhase > twoPi) this.lfoPhase -= twoPi;
      const lfo = Math.sin(this.lfoPhase);

      let sumL = 0;
      let sumR = 0;
      for (let v = 0; v < 6; v++) {
        const g = this.gains[v];
        if (g <= 1e-4) continue;
        const f = this.freqs[v] * (1 + this.modDepth * lfo * (v % 2 === 0 ? 1 : -1));
        this.phases[v] += twoPi * f * dt;
        if (this.phases[v] > twoPi) this.phases[v] -= twoPi;
        const s = (Math.sin(this.phases[v]) + 0.25 * Math.sin(2 * this.phases[v])) * g;
        const pan = 0.5 * (this.pans[v] + 1);
        sumL += s * Math.cos(pan * Math.PI * 0.5);
        sumR += s * Math.sin(pan * Math.PI * 0.5);
      }
      chL[i] = Math.tanh(sumL * this.masterGain * 2.2);
      if (chR !== chL) chR[i] = Math.tanh(sumR * this.masterGain * 2.2);
    }
    return true;
  }
}

registerProcessor('monodromia-sonifier', MonodromiaSonifier);
