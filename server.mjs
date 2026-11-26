// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander S. Donahue
//
// MONODROMIA Hardened Local Observatory HTTP Server (Zero External Dependencies)
// Implements STRIDE threat-model mitigations: strict loopback default, canonical root
// traversal jail, security headers (CSP, X-Content-Type-Options, X-Frame-Options,
// Referrer-Policy), bounded request path length, GET/HEAD-only enforcement, and /healthz.

import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { VERSION, geronoKnotDeterminant, zFrozenRecurrence } from './src/engine/monodromia-core.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const ROOT_DIR = path.resolve(__dirname);
const ALLOWED_PREFIXES = ['/src/web/', '/src/engine/', '/dist/', '/docs/'];

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.pdf': 'application/pdf',
  '.txt': 'text/plain; charset=utf-8',
  '.md': 'text/markdown; charset=utf-8',
};

const SECURITY_HEADERS = {
  'X-Content-Type-Options': 'nosniff',
  'X-Frame-Options': 'DENY',
  'Referrer-Policy': 'no-referrer',
  'Cross-Origin-Resource-Policy': 'same-origin',
  'Content-Security-Policy':
    "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self'; object-src 'none'; frame-ancestors 'none'; base-uri 'none'",
};

export function createMonodromiaServer() {
  const startedAt = Date.now();
  return http.createServer((req, res) => {
    const method = req.method || 'GET';
    if (method !== 'GET' && method !== 'HEAD') {
      res.writeHead(405, { ...SECURITY_HEADERS, 'Allow': 'GET, HEAD', 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'Method Not Allowed' }));
      return;
    }
    const rawUrl = req.url || '/';
    if (rawUrl.length > 1024 || rawUrl.includes('\0')) {
      res.writeHead(400, { ...SECURITY_HEADERS, 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'Bad Request' }));
      return;
    }
    let pathname;
    try {
      const u = new URL(rawUrl, 'http://127.0.0.1');
      pathname = decodeURIComponent(u.pathname);
    } catch {
      res.writeHead(400, { ...SECURITY_HEADERS, 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'Malformed URI' }));
      return;
    }

    if (pathname === '/healthz') {
      const payload = JSON.stringify({
        status: 'ok',
        service: 'monodromia-observatory',
        version: VERSION,
        uptimeMs: Date.now() - startedAt,
        fig8Det: Number(geronoKnotDeterminant(2)),
        dipoleScarsL10: zFrozenRecurrence(10),
      });
      res.writeHead(200, { ...SECURITY_HEADERS, 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' });
      if (method === 'HEAD') res.end(); else res.end(payload);
      return;
    }

    const mapped = pathname === '/' ? '/src/web/index.html' : pathname;
    if (mapped.includes('..') || mapped.includes('\\') || !ALLOWED_PREFIXES.some(p => mapped.startsWith(p))) {
      res.writeHead(403, { ...SECURITY_HEADERS, 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'Forbidden' }));
      return;
    }

    const absPath = path.resolve(ROOT_DIR, '.' + mapped);
    if (!absPath.startsWith(ROOT_DIR + path.sep)) {
      res.writeHead(403, { ...SECURITY_HEADERS, 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'Forbidden' }));
      return;
    }

    fs.stat(absPath, (err, st) => {
      if (err || !st.isFile()) {
        res.writeHead(404, { ...SECURITY_HEADERS, 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: 'Not Found' }));
        return;
      }
      const ext = path.extname(absPath).toLowerCase();
      const mime = MIME[ext] || 'application/octet-stream';
      res.writeHead(200, { ...SECURITY_HEADERS, 'Content-Type': mime, 'Content-Length': st.size });
      if (method === 'HEAD') { res.end(); return; }
      const stream = fs.createReadStream(absPath);
      stream.on('error', () => { if (!res.headersSent) res.writeHead(500, SECURITY_HEADERS); res.end(); });
      stream.pipe(res);
    });
  });
}

if (process.argv[1] && path.resolve(process.argv[1]) === __filename) {
  const host = process.env.HOST || '127.0.0.1';
  const port = Number(process.env.PORT || 4177);
  const srv = createMonodromiaServer();
  srv.listen(port, host, () => {
    console.log(JSON.stringify({ event: 'listening', url: `http://${host}:${port}`, version: VERSION }));
  });
}
