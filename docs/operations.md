# Operations, Backups, Offsite Mirror & Rollback Runbook (`docs/operations.md`)

This runbook documents deployment, backup, offsite archival mirroring, and one-command rollback procedures (`A35`, `A36`).

## 1. Local Deployment & Health Check
- Run `npm start` (binds `127.0.0.1:4173` by default; configure via `.env` per `docs/configuration.md`).
- Probe readiness: `curl -fsS http://127.0.0.1:4173/healthz` -> `{"status":"ok","service":"monodromia","version":"1.0.0",...}`.

## 2. GitHub Pages Deployment
- `.github/workflows/pages.yml` automatically runs `npm run pages` (building `_site/` with the 3D WebGL2 Observatory at `/` and the Lean 4 Dependency Blueprint at `/blueprint/`) and deploys via `actions/deploy-pages@v4` on every push to `main`.

## 3. Backups & Offsite Archival Mirrors (`A35`)
1. **Self-Contained Git Bundle Backup:**
   ```bash
   git bundle create monodromia-v1.0.0.bundle --all
   git bundle verify monodromia-v1.0.0.bundle
   ```
2. **Master Archive Offsite Pin:** Every frozen release commit, PDF, and SHA-256 checksum is pinned as a Git submodule inside `https://github.com/0thernes/0thernes-research-archive` under `repos/monodromia`.
3. **Permanent Third-Party Offsite Mirror (Software Heritage):** Submitted to the Software Heritage universal source archive via Save Code Now (`https://archive.softwareheritage.org/api/1/origin/save/git/url/https://github.com/0thernes/monodromia/`).

## 4. One-Command Safe Rollback (`A36`)
Because MONODROMIA uses a linear direct-to-`main` history (no force-pushes), rolling back a faulty commit or GitHub Pages deploy is a single forward revert:
```bash
just rollback HEAD
# or revert a specific commit SHA:
just rollback <commit-sha>
```
This creates an auditable revert commit on `main` and automatically triggers `.github/workflows/pages.yml` and `.github/workflows/ci.yml` to restore the prior known-good state.
