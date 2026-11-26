# Configuration Reference (`docs/configuration.md`)

MONODROMIA's local HTTP observatory server (`server.mjs`) follows twelve-factor configuration with safe loopback defaults and fail-fast startup validation (`A33`, `A34`). See `.env.example` for a ready template.

| Environment Variable | Type | Default | Validation / Behavior |
|---|---|---|---|
| `HOST` | string | `127.0.0.1` | Loopback-only default prevents accidental LAN exposure. |
| `PORT` | integer | `4173` | Must be an integer in `1..65535` (or `0` for ephemeral OS port in tests). Invalid values fail fast with exit code `1`. |
| `LOG_FORMAT` | enum (`text` \| `json`) | `text` | Controls structured request & error logging on `stdout`/`stderr`. |

## Health & Observability Endpoints (`A34`)
- `GET /healthz`: Returns HTTP `200 OK` with `application/json`:
  ```json
  { "status": "ok", "service": "monodromia", "version": "1.0.0", "uptimeSeconds": 12.3 }
  ```
- Unhandled read errors (e.g., disk `EIO`, tested via `test/server.mjs`) log structured error details to `stderr`, return a clean HTTP `500`, and keep the server alive without crashing.
