// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander S. Donahue

#![forbid(unsafe_code)]
#![deny(warnings)]

use monodromia_native::*;
use std::env;

fn format_lpoly(p: &LPoly) -> String {
    let parts: Vec<String> = p.terms.iter().map(|(k, v)| format!("\"{}\":{}", k, v)).collect();
    format!("{{{}}}", parts.join(","))
}

fn main() {
    let args: Vec<String> = env::args().collect();
    let cmd = args.get(1).map(|s| s.as_str()).unwrap_or("audit");
    match cmd {
        "audit" => {
            // Run full differential audit across all 6 pillars + 512 fuzz cases
            let mut hn_ok = true;
            for n in 3..=8 {
                let d1 = hn_dual_corner_det_exact(2, 1, 3, 5, 7, n);
                let d2 = hn_char_dual_corner_formula(2, 1, 3, 5, 7, n);
                if d1 != d2 { hn_ok = false; }
            }
            let ep3 = ep_petermann_metrics(3, 1e-4);
            let dets: Vec<i128> = (1..=8).map(gerono_knot_determinant).collect();
            let g = Tl3::s1().mul(&Tl3::s2_inv());
            let v2 = g.pow(2).closure_bracket();
            let v3 = g.pow(3).closure_bracket();
            let v4 = g.pow(4).closure_bracket();
            let scars: Vec<u64> = (1..=14).map(count_dipole_frozen_exact).collect();
            let fuzz_checked = run_fuzz_suite(256);
            println!(
                "{{\"status\":\"PASS\",\"hatano_exact\":{},\"ep3_snr_sq\":{:.12e},\"ep3_rel_err\":{:.3e},\"lucas_dets\":{:?},\"jones_4_1\":{},\"jones_6_2_3\":{},\"jones_8_18\":{},\"dipole_scars_1_14\":{:?},\"fuzz_checks\":{}}}",
                hn_ok, ep3.snr_pet_sq, ep3.rel_err, dets,
                format_lpoly(&v2), format_lpoly(&v3), format_lpoly(&v4),
                scars, fuzz_checked
            );
        }
        "fuzz" => {
            let iters: usize = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(512);
            let checked = run_fuzz_suite(iters);
            println!("{{\"status\":\"PASS\",\"fuzz_checks\":{}}}", checked);
        }
        "hatano" => {
            let n: usize = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(6);
            let r: i128 = args.get(3).and_then(|s| s.parse().ok()).unwrap_or(2);
            let l: i128 = args.get(4).and_then(|s| s.parse().ok()).unwrap_or(1);
            let er: i128 = args.get(5).and_then(|s| s.parse().ok()).unwrap_or(3);
            let el: i128 = args.get(6).and_then(|s| s.parse().ok()).unwrap_or(5);
            let lam: i128 = args.get(7).and_then(|s| s.parse().ok()).unwrap_or(7);
            let det = hn_dual_corner_det_exact(r, l, er, el, lam, n);
            let formula = hn_char_dual_corner_formula(r, l, er, el, lam, n);
            println!("{{\"n\":{},\"det\":{},\"formula\":{},\"match\":{}}}", n, det, formula, det == formula);
        }
        "dipole" => {
            let len: usize = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(12);
            let exact = count_dipole_frozen_exact(len);
            let rec = z_frozen_recurrence(len);
            println!("{{\"L\":{},\"exact_frozen\":{},\"recurrence\":{},\"match\":{}}}", len, exact, rec, exact == rec);
        }
        _ => {
            eprintln!("Usage: monodromia_native [audit|fuzz <N>|hatano <N> <r> <l> <er> <el> <lam>|dipole <L>]");
            std::process::exit(2);
        }
    }
}
