# ADR-0003: Safe Zero-Crate Native Rust Differential Oracle

- **Status:** Accepted (2026-11-25)
- **Context:** Relying solely on JavaScript/Python scripts risks shared dynamic-typing bugs or floating-point drift across the numerical observatory and formal Lean specifications.
- **Decision:** Implement an independent pure-Rust differential oracle under `native/` enforcing `#![forbid(unsafe_code)]` and `#![deny(warnings)]` with zero external crates, compiled into a release CLI (`audit` and `fuzz 512`) called directly by `test/verify.mjs` and CI.
- **Consequences:** Adds statically typed `i128` exact cross-validation and 512 deterministic fuzz cases with zero memory-safety exposure and zero supply-chain crate bloat.
