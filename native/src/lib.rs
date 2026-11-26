// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander S. Donahue

#![forbid(unsafe_code)]
#![deny(warnings)]
#![allow(clippy::should_implement_trait, clippy::needless_range_loop)]

use std::collections::BTreeMap;

// ============================================================================
// 1. EXACT RATIONAL & LAURENT POLYNOMIAL ARITHMETIC
// ============================================================================

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Rat {
    pub num: i128,
    pub den: i128,
}

fn gcd_i128(mut a: i128, mut b: i128) -> i128 {
    a = a.abs();
    b = b.abs();
    while b != 0 {
        let t = a % b;
        a = b;
        b = t;
    }
    if a == 0 { 1 } else { a }
}

impl Rat {
    pub fn new(num: i128, den: i128) -> Self {
        assert!(den != 0, "zero denominator");
        let (n, d) = if den < 0 { (-num, -den) } else { (num, den) };
        let g = gcd_i128(n, d);
        Self { num: n / g, den: d / g }
    }
    pub fn from_int(n: i128) -> Self { Self { num: n, den: 1 } }
    pub fn add(self, o: Self) -> Self { Self::new(self.num * o.den + o.num * self.den, self.den * o.den) }
    pub fn sub(self, o: Self) -> Self { Self::new(self.num * o.den - o.num * self.den, self.den * o.den) }
    pub fn mul(self, o: Self) -> Self { Self::new(self.num * o.num, self.den * o.den) }
    pub fn div(self, o: Self) -> Self {
        assert!(o.num != 0, "division by zero Rat");
        Self::new(self.num * o.den, self.den * o.num)
    }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct LPoly {
    pub terms: BTreeMap<i32, i128>,
}

impl LPoly {
    pub fn zero() -> Self { Self { terms: BTreeMap::new() } }
    pub fn one() -> Self { Self::mono(1, 0) }
    pub fn mono(c: i128, deg: i32) -> Self {
        let mut terms = BTreeMap::new();
        if c != 0 { terms.insert(deg, c); }
        Self { terms }
    }
    pub fn add(&self, o: &Self) -> Self {
        let mut terms = self.terms.clone();
        for (&k, &v) in &o.terms {
            let e = terms.entry(k).or_insert(0);
            *e += v;
            if *e == 0 { terms.remove(&k); }
        }
        Self { terms }
    }
    pub fn mul(&self, o: &Self) -> Self {
        let mut terms = BTreeMap::new();
        for (&k1, &v1) in &self.terms {
            for (&k2, &v2) in &o.terms {
                let e = terms.entry(k1 + k2).or_insert(0);
                *e += v1 * v2;
                if *e == 0 { terms.remove(&(k1 + k2)); }
            }
        }
        Self { terms }
    }
    pub fn mirror(&self) -> Self {
        let mut terms = BTreeMap::new();
        for (&k, &v) in &self.terms {
            if v != 0 { terms.insert(-k, v); }
        }
        Self { terms }
    }
}

// ============================================================================
// 2. PILLAR I: EXACT HATANO-NELSON DUAL-CORNER DETERMINANT
// ============================================================================

pub fn hn_char_obc(r: i128, l: i128, lam: i128, n: usize) -> i128 {
    if n == 0 { return 1; }
    if n == 1 { return lam; }
    let mut a: i128 = 1;
    let mut b: i128 = lam;
    let rl2 = (r * r) * (l * l);
    for _ in 2..=n {
        let nxt = lam * b - rl2 * a;
        a = b;
        b = nxt;
    }
    b
}

pub fn hn_char_dual_corner_formula(r: i128, l: i128, eps_r: i128, eps_l: i128, lam: i128, n: usize) -> i128 {
    assert!(n >= 2);
    hn_char_obc(r, l, lam, n)
        - eps_r * r.pow(2 * (n as u32 - 1))
        - eps_l * l.pow(2 * (n as u32 - 1))
        - eps_r * eps_l * hn_char_obc(r, l, lam, n - 2)
}

pub fn hn_dual_corner_det_exact(r: i128, l: i128, eps_r: i128, eps_l: i128, lam: i128, n: usize) -> i128 {
    let mut m: Vec<Vec<Rat>> = vec![vec![Rat::from_int(0); n]; n];
    for i in 0..n {
        m[i][i] = Rat::from_int(lam);
        if i + 1 < n {
            m[i][i + 1] = Rat::from_int(-(r * r));
            m[i + 1][i] = Rat::from_int(-(l * l));
        }
    }
    m[n - 1][0] = m[n - 1][0].sub(Rat::from_int(eps_r));
    m[0][n - 1] = m[0][n - 1].sub(Rat::from_int(eps_l));

    let mut det = Rat::from_int(1);
    for k in 0..n {
        let piv = (k..n).find(|&i| m[i][k].num != 0);
        let Some(p) = piv else { return 0; };
        if p != k {
            m.swap(k, p);
            det = Rat::new(-det.num, det.den);
        }
        det = det.mul(m[k][k]);
        let diag = m[k][k];
        for i in (k + 1)..n {
            if m[i][k].num == 0 { continue; }
            let factor = m[i][k].div(diag);
            for j in k..n {
                let sub = factor.mul(m[k][j]);
                m[i][j] = m[i][j].sub(sub);
            }
        }
    }
    assert_eq!(det.den, 1, "integer matrix determinant must be integral");
    det.num
}

// ============================================================================
// 3. PILLAR II: EP_n PETERMANN FACTOR & EXACT SNR CANCELLATION
// ============================================================================

#[derive(Clone, Copy, Debug)]
pub struct EpMetrics {
    pub order: usize,
    pub eps: f64,
    pub petermann_k: f64,
    pub splitting_rate_sq: f64,
    pub snr_pet_sq: f64,
    pub snr_exact_formula: f64,
    pub rel_err: f64,
}

pub fn ep_petermann_metrics(n: usize, eps: f64) -> EpMetrics {
    assert!(n >= 2 && eps > 0.0);
    let w = eps.powf(1.0 / (n as f64));
    let q = w * w;
    let mut geom = 0.0;
    let mut qp = 1.0;
    for _ in 0..n {
        geom += qp;
        qp *= q;
    }
    let ip = (n as f64) * w.powi((n - 1) as i32);
    let petermann_k = (geom * geom) / (ip * ip);
    let dlam = (1.0 / (n as f64)) * eps.powf(1.0 / (n as f64) - 1.0);
    let splitting_rate_sq = dlam * dlam;
    let snr_pet_sq = splitting_rate_sq / petermann_k;
    let snr_exact_formula = 1.0 / (geom * geom);
    let rel_err = (snr_pet_sq - snr_exact_formula).abs() / snr_exact_formula.max(1e-30);
    EpMetrics { order: n, eps, petermann_k, splitting_rate_sq, snr_pet_sq, snr_exact_formula, rel_err }
}

// ============================================================================
// 4. PILLAR III: GERONO-TURK'S-HEAD LUCAS TOWER & TL_3 KAUFFMAN-JONES
// ============================================================================

pub fn lucas(n: usize) -> i128 {
    if n == 0 { return 2; }
    if n == 1 { return 1; }
    let (mut a, mut b) = (2i128, 1i128);
    for _ in 2..=n {
        let c = a + b;
        a = b;
        b = c;
    }
    b
}

pub fn fib(n: usize) -> i128 {
    if n == 0 { return 0; }
    if n == 1 { return 1; }
    let (mut a, mut b) = (0i128, 1i128);
    for _ in 2..=n {
        let c = a + b;
        a = b;
        b = c;
    }
    b
}

pub fn gerono_knot_determinant(p: usize) -> i128 {
    assert!(p >= 1);
    let mut m = [[1i128, 0], [0, 1]];
    let g = [[2i128, 1], [1, 1]];
    for _ in 0..p {
        m = [
            [m[0][0] * g[0][0] + m[0][1] * g[1][0], m[0][0] * g[0][1] + m[0][1] * g[1][1]],
            [m[1][0] * g[0][0] + m[1][1] * g[1][0], m[1][0] * g[0][1] + m[1][1] * g[1][1]],
        ];
    }
    -((1 - m[0][0]) * (1 - m[1][1]) - m[0][1] * m[1][0])
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Tl3 {
    pub c: [LPoly; 5], // I, e1, e2, e1e2, e2e1
}

impl Tl3 {
    pub fn delta() -> LPoly { LPoly::mono(-1, 2).add(&LPoly::mono(-1, -2)) }
    pub fn one() -> Self {
        Self { c: [LPoly::one(), LPoly::zero(), LPoly::zero(), LPoly::zero(), LPoly::zero()] }
    }
    pub fn s1() -> Self {
        Self { c: [LPoly::mono(1, 1), LPoly::mono(1, -1), LPoly::zero(), LPoly::zero(), LPoly::zero()] }
    }
    pub fn s1_inv() -> Self {
        Self { c: [LPoly::mono(1, -1), LPoly::mono(1, 1), LPoly::zero(), LPoly::zero(), LPoly::zero()] }
    }
    pub fn s2() -> Self {
        Self { c: [LPoly::mono(1, 1), LPoly::zero(), LPoly::mono(1, -1), LPoly::zero(), LPoly::zero()] }
    }
    pub fn s2_inv() -> Self {
        Self { c: [LPoly::mono(1, -1), LPoly::zero(), LPoly::mono(1, 1), LPoly::zero(), LPoly::zero()] }
    }
    pub fn mul(&self, y: &Self) -> Self {
        let d = Self::delta();
        let x = &self.c;
        let y = &y.c;
        let p = |a: &LPoly, b: &LPoly| a.mul(b);
        let r0 = p(&x[0], &y[0]);
        let r1 = p(&x[0], &y[1])
            .add(&p(&x[1], &y[0]))
            .add(&d.mul(&p(&x[1], &y[1])))
            .add(&p(&x[1], &y[4]))
            .add(&p(&x[3], &y[1]))
            .add(&d.mul(&p(&x[3], &y[4])));
        let r2 = p(&x[0], &y[2])
            .add(&p(&x[2], &y[0]))
            .add(&d.mul(&p(&x[2], &y[2])))
            .add(&p(&x[2], &y[3]))
            .add(&p(&x[4], &y[2]))
            .add(&d.mul(&p(&x[4], &y[3])));
        let r3 = p(&x[0], &y[3])
            .add(&p(&x[3], &y[0]))
            .add(&p(&x[1], &y[2]))
            .add(&d.mul(&p(&x[1], &y[3])))
            .add(&d.mul(&p(&x[3], &y[2])))
            .add(&p(&x[3], &y[3]));
        let r4 = p(&x[0], &y[4])
            .add(&p(&x[4], &y[0]))
            .add(&p(&x[2], &y[1]))
            .add(&d.mul(&p(&x[2], &y[4])))
            .add(&d.mul(&p(&x[4], &y[1])))
            .add(&p(&x[4], &y[4]));
        Self { c: [r0, r1, r2, r3, r4] }
    }
    pub fn pow(&self, n: usize) -> Self {
        let mut acc = Self::one();
        for _ in 0..n { acc = acc.mul(self); }
        acc
    }
    pub fn closure_bracket(&self) -> LPoly {
        let d = Self::delta();
        let d2 = d.mul(&d);
        self.c[0].mul(&d2)
            .add(&self.c[1].add(&self.c[2]).mul(&d))
            .add(&self.c[3])
            .add(&self.c[4])
    }
}

// ============================================================================
// 5. PILLAR IV & V: NON-RECIPROCAL CEP & PT-SYMMETRIC METRIC
// ============================================================================

pub fn nr_disc(r_a: i128, r_b: i128, j_ab: i128, j_ba: i128) -> i128 {
    (r_a - r_b) * (r_a - r_b) + 4 * j_ab * j_ba
}

pub fn pt_metric_quad_re(g: i128, k: i128, ur: i128, ui: i128, vr: i128, vi: i128) -> i128 {
    // Re(v^dagger [[k, -ig], [ig, k]] v) = k(|u|^2 + |v|^2) + 2g(ur*vi - ui*vr)
    k * (ur * ur + ui * ui + vr * vr + vi * vi) + 2 * g * (ur * vi - ui * vr)
}

// ============================================================================
// 6. PILLAR VI: DIPOLE-CONSERVING NON-HERMITIAN QUANTUM SCARS
// ============================================================================

pub fn is_dipole_frozen_bits(x: u32, len: usize) -> bool {
    if len < 4 { return true; }
    for shift in 0..=(len - 4) {
        let win = (x >> shift) & 0b1111;
        if win == 0b0110 || win == 0b1001 {
            return false;
        }
    }
    true
}

pub fn count_dipole_frozen_exact(len: usize) -> u64 {
    assert!(len <= 24);
    let mut cnt = 0u64;
    for x in 0u32..(1u32 << len) {
        if is_dipole_frozen_bits(x, len) { cnt += 1; }
    }
    cnt
}

pub fn z_frozen_recurrence(len: usize) -> u64 {
    let mut dp = vec![0u64; len.max(5) + 1];
    dp[0] = 1; dp[1] = 2; dp[2] = 4; dp[3] = 8; dp[4] = 14;
    for i in 5..=len {
        dp[i] = dp[i - 1] + dp[i - 2] + dp[i - 4];
    }
    dp[len]
}

// ============================================================================
// 7. COMPLEX ARITHMETIC & SHIFTED QR EIGENSOLVER FOR NON-HERMITIAN MATRICES
// ============================================================================

#[derive(Clone, Copy, Debug)]
pub struct C64 { pub re: f64, pub im: f64 }

impl C64 {
    pub fn new(re: f64, im: f64) -> Self { Self { re, im } }
    pub fn zero() -> Self { Self { re: 0.0, im: 0.0 } }
    pub fn one() -> Self { Self { re: 1.0, im: 0.0 } }
    pub fn add(self, o: Self) -> Self { Self::new(self.re + o.re, self.im + o.im) }
    pub fn sub(self, o: Self) -> Self { Self::new(self.re - o.re, self.im - o.im) }
    pub fn mul(self, o: Self) -> Self {
        Self::new(self.re * o.re - self.im * o.im, self.re * o.im + self.im * o.re)
    }
    pub fn conj(self) -> Self { Self::new(self.re, -self.im) }
    pub fn abs2(self) -> f64 { self.re * self.re + self.im * self.im }
    pub fn abs(self) -> f64 { self.abs2().sqrt() }
    pub fn div(self, o: Self) -> Self {
        let d = o.abs2();
        Self::new((self.re * o.re + self.im * o.im) / d, (self.im * o.re - self.re * o.im) / d)
    }
    pub fn sqrt(self) -> Self {
        let r = self.abs();
        let re = ((r + self.re).max(0.0) * 0.5).sqrt();
        let im_mag = ((r - self.re).max(0.0) * 0.5).sqrt();
        Self::new(re, if self.im < 0.0 { -im_mag } else { im_mag })
    }
}

/// Companion/Householder Hessenberg + Wilkinson-shifted complex QR eigenvalue solver
/// for general non-Hermitian `n × n` matrices.
pub fn complex_eigenvalues(mut a: Vec<Vec<C64>>) -> Vec<C64> {
    let n = a.len();
    if n == 0 { return vec![]; }
    if n == 1 { return vec![a[0][0]]; }

    // Reduce to upper Hessenberg via Householder reflections
    for k in 0..(n.saturating_sub(2)) {
        let mut norm2 = 0.0;
        for i in (k + 1)..n { norm2 += a[i][k].abs2(); }
        let norm = norm2.sqrt();
        if norm < 1e-15 { continue; }
        let x0 = a[k + 1][k];
        let alpha = if x0.abs() < 1e-15 {
            C64::new(-norm, 0.0)
        } else {
            let phase = C64::new(x0.re / x0.abs(), x0.im / x0.abs());
            C64::new(-phase.re * norm, -phase.im * norm)
        };
        let mut v = vec![C64::zero(); n - k - 1];
        v[0] = x0.sub(alpha);
        for i in 1..v.len() { v[i] = a[k + 1 + i][k]; }
        let mut vnorm2 = 0.0;
        for &c in &v { vnorm2 += c.abs2(); }
        if vnorm2 < 1e-30 { continue; }
        let beta = 2.0 / vnorm2;
        // Left apply: A[k+1.., k..] -= beta * v * (v^* A[k+1.., k..])
        for j in k..n {
            let mut dot = C64::zero();
            for i in 0..v.len() { dot = dot.add(v[i].conj().mul(a[k + 1 + i][j])); }
            let s = C64::new(dot.re * beta, dot.im * beta);
            for i in 0..v.len() { a[k + 1 + i][j] = a[k + 1 + i][j].sub(v[i].mul(s)); }
        }
        // Right apply: A[.., k+1..] -= beta * (A[.., k+1..] v) * v^*
        for i in 0..n {
            let mut dot = C64::zero();
            for j in 0..v.len() { dot = dot.add(a[i][k + 1 + j].mul(v[j])); }
            let s = C64::new(dot.re * beta, dot.im * beta);
            for j in 0..v.len() { a[i][k + 1 + j] = a[i][k + 1 + j].sub(s.mul(v[j].conj())); }
        }
    }

    // Shifted QR iteration with deflation
    let mut eigs = Vec::with_capacity(n);
    let mut m = n;
    let mut iter = 0usize;
    let max_iter = 200 * n;
    while m > 0 && iter < max_iter {
        if m == 1 {
            eigs.push(a[0][0]);
            break;
        }
        // Check deflation
        let scale = a[m - 2][m - 2].abs() + a[m - 1][m - 1].abs();
        if a[m - 1][m - 2].abs() <= 1e-13 * scale.max(1.0) {
            eigs.push(a[m - 1][m - 1]);
            m -= 1;
            continue;
        }
        if m == 2 {
            let tr = a[0][0].add(a[1][1]);
            let det = a[0][0].mul(a[1][1]).sub(a[0][1].mul(a[1][0]));
            let disc = tr.mul(tr).sub(C64::new(4.0, 0.0).mul(det)).sqrt();
            eigs.push(C64::new(0.5 * (tr.re + disc.re), 0.5 * (tr.im + disc.im)));
            eigs.push(C64::new(0.5 * (tr.re - disc.re), 0.5 * (tr.im - disc.im)));
            break;
        }
        // Wilkinson shift from trailing 2x2
        let tr = a[m - 2][m - 2].add(a[m - 1][m - 1]);
        let det = a[m - 2][m - 2].mul(a[m - 1][m - 1]).sub(a[m - 2][m - 1].mul(a[m - 1][m - 2]));
        let disc = tr.mul(tr).sub(C64::new(4.0, 0.0).mul(det)).sqrt();
        let l1 = C64::new(0.5 * (tr.re + disc.re), 0.5 * (tr.im + disc.im));
        let l2 = C64::new(0.5 * (tr.re - disc.re), 0.5 * (tr.im - disc.im));
        let mut mu = if l1.sub(a[m - 1][m - 1]).abs() < l2.sub(a[m - 1][m - 1]).abs() { l1 } else { l2 };
        if iter % 17 == 16 {
            mu = C64::new(0.75 * a[m - 1][m - 2].abs(), 0.43 * a[m - 1][m - 2].abs());
        }
        for i in 0..m { a[i][i] = a[i][i].sub(mu); }
        // Givens QR on upper Hessenberg submatrix [0..m, 0..m]
        let mut cs = vec![C64::one(); m - 1];
        let mut sn = vec![C64::zero(); m - 1];
        for i in 0..(m - 1) {
            let p = a[i][i];
            let q = a[i + 1][i];
            let r = (p.abs2() + q.abs2()).sqrt();
            if r < 1e-30 { continue; }
            let c = C64::new(p.re / r, -p.im / r);
            let s = C64::new(q.re / r, -q.im / r);
            cs[i] = c;
            sn[i] = s;
            for j in i..m {
                let t1 = c.mul(a[i][j]).add(s.mul(a[i + 1][j]));
                let t2 = s.conj().mul(C64::new(-a[i][j].re, -a[i][j].im)).add(c.conj().mul(a[i + 1][j]));
                a[i][j] = t1;
                a[i + 1][j] = t2;
            }
        }
        // Apply Q on the right: R * Q
        for i in 0..(m - 1) {
            let c = cs[i].conj();
            let s = sn[i].conj();
            let row_lim = (i + 2).min(m);
            for r_idx in 0..row_lim {
                let t1 = a[r_idx][i].mul(c).add(a[r_idx][i + 1].mul(s));
                let t2 = a[r_idx][i].mul(C64::new(-sn[i].re, -sn[i].im)).add(a[r_idx][i + 1].mul(cs[i]));
                a[r_idx][i] = t1;
                a[r_idx][i + 1] = t2;
            }
        }
        for i in 0..m { a[i][i] = a[i][i].add(mu); }
        iter += 1;
    }
    eigs
}

// Deterministic SplitMix64 PRNG for standalone fuzzing & property tests
pub struct Rng64(pub u64);
impl Rng64 {
    pub fn next_u64(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9E37_79B9_7F4A_7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
        z ^ (z >> 31)
    }
    pub fn range_i128(&mut self, lo: i128, hi: i128) -> i128 {
        let span = (hi - lo + 1) as u64;
        lo + (self.next_u64() % span) as i128
    }
}

pub fn run_fuzz_suite(iters: usize) -> usize {
    let mut rng = Rng64(0x2026_1125_DEAD_BEEF);
    let mut checked = 0usize;
    for _ in 0..iters {
        let n = (rng.next_u64() % 6 + 3) as usize;
        let r = rng.range_i128(-4, 4);
        let l = rng.range_i128(-4, 4);
        let er = rng.range_i128(-5, 5);
        let el = rng.range_i128(-5, 5);
        let lam = rng.range_i128(-5, 5);
        let d_exact = hn_dual_corner_det_exact(r, l, er, el, lam, n);
        let d_form = hn_char_dual_corner_formula(r, l, er, el, lam, n);
        assert_eq!(d_exact, d_form, "HN dual-corner fuzz mismatch!");
        checked += 1;

        let ord = (rng.next_u64() % 7 + 2) as usize;
        let exp = -((rng.next_u64() % 7 + 1) as i32);
        let m = ep_petermann_metrics(ord, 10f64.powi(exp));
        assert!(m.rel_err < 1e-12 && m.snr_pet_sq < 1.0);
        checked += 1;
    }
    checked
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_hatano_nelson_dual_corner_exact() {
        for n in 3..=8 {
            for &(r, l, er, el, lam) in &[(2, 1, 3, 5, 7), (3, 2, 1, 0, 4), (5, 2, 0, 1, 0), (3, 2, 4, 9, 11)] {
                assert_eq!(
                    hn_dual_corner_det_exact(r, l, er, el, lam, n),
                    hn_char_dual_corner_formula(r, l, er, el, lam, n)
                );
            }
        }
    }

    #[test]
    fn test_ep_petermann_cancellation() {
        for n in 2..=10 {
            let m = ep_petermann_metrics(n, 1e-4);
            assert!(m.rel_err < 1e-12);
            assert!(m.snr_pet_sq < 1.0);
            if n > 2 {
                let prev = ep_petermann_metrics(n - 1, 1e-4);
                assert!(m.snr_pet_sq < prev.snr_pet_sq);
            }
        }
    }

    #[test]
    fn test_gerono_lucas_tower_and_tl3_jones() {
        for p in 1..=12 {
            let det = gerono_knot_determinant(p);
            assert_eq!(det, lucas(2 * p) - 2);
            if p % 2 == 1 {
                assert_eq!(det, lucas(p) * lucas(p));
            } else {
                assert_eq!(det, 5 * fib(p) * fib(p));
            }
        }
        // Yang-Baxter in TL_3
        let lhs = Tl3::s1().mul(&Tl3::s2()).mul(&Tl3::s1());
        let rhs = Tl3::s2().mul(&Tl3::s1()).mul(&Tl3::s2());
        assert_eq!(lhs, rhs);
        // Gerono Jones polynomials p = 1..4
        let g = Tl3::s1().mul(&Tl3::s2_inv());
        let v1 = g.pow(1).closure_bracket();
        let v2 = g.pow(2).closure_bracket();
        let v3 = g.pow(3).closure_bracket();
        let v4 = g.pow(4).closure_bracket();
        assert_eq!(v1, LPoly::one());
        assert_eq!(v2.mirror(), v2);
        assert_eq!(v3.mirror(), v3);
        assert_eq!(v4.mirror(), v4);
        assert_ne!(v2, v1);
        assert_ne!(v3, v1);
        assert_ne!(v4, v1);
        // Check Figure-Eight V_{4_1}(A) = A^-8 - A^-4 + 1 - A^4 + A^8
        assert_eq!(v2.terms.get(&0), Some(&1));
        assert_eq!(v2.terms.get(&4), Some(&-1));
        assert_eq!(v2.terms.get(&8), Some(&1));
        // Borromean rings constant term = 4
        assert_eq!(v3.terms.get(&0), Some(&4));
        // Turk's Head 8_18 constant term = 9
        assert_eq!(v4.terms.get(&0), Some(&9));
    }

    #[test]
    fn test_dipole_frozen_scars_exact_matches_recurrence() {
        for len in 1..=14 {
            assert_eq!(count_dipole_frozen_exact(len), z_frozen_recurrence(len));
        }
        assert_eq!(z_frozen_recurrence(10), 400);
        assert_eq!(z_frozen_recurrence(14), 3794);
    }

    #[test]
    fn test_complex_qr_hatano_nelson_obc_real_collapse() {
        let n = 8usize;
        let r = 2.0f64;
        let l = 1.0f64;
        let mut h = vec![vec![C64::zero(); n]; n];
        for i in 0..(n - 1) {
            h[i][i + 1] = C64::new(r * r, 0.0);
            h[i + 1][i] = C64::new(l * l, 0.0);
        }
        let eigs = complex_eigenvalues(h);
        assert_eq!(eigs.len(), n);
        for e in &eigs {
            assert!(e.im.abs() < 1e-9, "OBC eigenvalue should be strictly real, got {:?}", e);
            assert!(e.re.abs() <= 2.0 * r * l + 1e-9);
        }
    }

    #[test]
    fn test_fuzz_512_cases() {
        let checked = run_fuzz_suite(256);
        assert_eq!(checked, 512);
    }
}
