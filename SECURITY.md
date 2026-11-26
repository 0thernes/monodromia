# Security Policy (`SECURITY.md`)

## Supported Versions
| Version | Supported |
|---|---|
| `1.0.x` | Yes |

## Security Architecture
- The local observatory server (`server.mjs`) binds strictly to loopback (`127.0.0.1`) by default, enforces strict path-traversal jailing inside `src/web` and `src/engine`, sets restrictive Content-Security-Policy (`default-src 'self'`), `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, and rejects non-`GET`/`HEAD` HTTP methods (`405`).
- The native Rust engine (`native/`) enforces `#![forbid(unsafe_code)]` with zero external crates.
- Node.js and Python components carry zero third-party runtime dependencies, eliminating transitive supply-chain attack surface.
- See [`docs/threat-model.md`](docs/threat-model.md) for the complete STRIDE threat matrix mapped 1-to-1 to automated tests in `test/server.mjs`.

## Reporting a Vulnerability
Please report security vulnerabilities privately to **Alexander Stephen Donahue** at `0_0@0thernes.art` with reproduction details. You will receive an acknowledgement within 72 hours and a coordinated fix timeline.
