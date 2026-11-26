# Deviations from Build Standard v1.2.0 (`DEVIATIONS.md`)

MONODROMIA (`v1.0.0`) aims for full compliance with the Build Standard for LLMs `v1.2.0` (90 items) and Defensible Independent AI Research Playbook `v1.3` (43 items). Every inapplicable item (`n/a`) or justified deviation is recorded explicitly below and mirrored in [`repo.yaml`](repo.yaml):

| Item | Status | Justification |
|---|---|---|
| `A40` | `n/a` | MONODROMIA is not a generative AI/LLM inference application (`ai: false`). AI development assistance is transparently disclosed in `paper/main.tex` and `AGENTS.md`. |
| `A45` | `n/a` | Zero personal data, user accounts, cookies, analytics, or telemetry are collected (`personal_data: false`). |
| `B15` / `B16` | `n/a` (safe Rust) | `native/` is pure safe Rust (`#![forbid(unsafe_code)]`, zero `unsafe` blocks, zero C/C++/asm sources, `native: false`). Even so, `native/` ships a deterministic 512-case fuzzer (`cargo run --release -- fuzz 512`) and runs `cargo clippy -- -D warnings` in CI. |
| `B19` | `n/a` | Core engine and server are single-threaded deterministic JS/Rust with a lock-free WebAudio `AudioWorkletProcessor` (`concurrent: false`). |
| `B23` / `B24` / `B25` | `n/a` | Formal verification uses machine-checked **Lean 4.35.0** theorem proving (`B22`, 98 declarations, 6-kernel `lake comparator --paranoid`) rather than TLA+/SPIN, Dafny/F*, or C bounded model checking (`kani`/`cbmc`). |
| `B33` / `B34` | `n/a` | No machine-learning models, training splits, or LLM inference evals are present (`ml: false`, `ai: false`). |
| Windows `lean4lean` | Environment note | On Windows x64, `lean4lean` emits an `.olean` header incompatibility; five other kernels pass locally (`lean`, `leanchecker`, `leanchecker-paranoid`, `con-leche`, `con-ron`, `nanoda_bin`), and all six kernels pass inside Ubuntu Linux CI (`lake comparator --config comparator.json --paranoid`). |
