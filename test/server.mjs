// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander S. Donahue
//
// Hardened HTTP Server Contract, STRIDE Security & Failure-Injection Tests (B09, B21, B36).

import assert from 'node:assert/strict';
import http from 'node:http';
import { createMonodromiaServer } from '../server.mjs';

function req(port, method, urlPath) {
  return new Promise((resolve, reject) => {
    const r = http.request({ host: '127.0.0.1', port, method, path: urlPath }, (res) => {
      let body = '';
      res.on('data', (c) => { body += c; });
      res.on('end', () => resolve({ status: res.statusCode, headers: res.headers, body }));
    });
    r.on('error', reject);
    r.end();
  });
}

const srv = createMonodromiaServer();
await new Promise((resolve) => srv.listen(0, '127.0.0.1', resolve));
const { port } = srv.address();

try {
  // 1. Health endpoint contract
  const h = await req(port, 'GET', '/healthz');
  assert.equal(h.status, 200);
  const payload = JSON.parse(h.body);
  assert.equal(payload.status, 'ok');
  assert.equal(payload.fig8Det, 5);
  assert.equal(payload.dipoleScarsL10, 400);
  assert.equal(h.headers['x-content-type-options'], 'nosniff');
  assert.equal(h.headers['x-frame-options'], 'DENY');
  assert(h.headers['content-security-policy'].includes("default-src 'self'"));

  // 2. Root Observatory HTML
  const root = await req(port, 'GET', '/');
  assert.equal(root.status, 200);
  assert(root.body.includes('MONODROMIA'));

  // 3. HEAD method allowed
  const head = await req(port, 'HEAD', '/healthz');
  assert.equal(head.status, 200);
  assert.equal(head.body, '');

  // 4. STRIDE: Disallow POST/PUT/DELETE (405)
  const post = await req(port, 'POST', '/healthz');
  assert.equal(post.status, 405);

  // 5. STRIDE: Path traversal & disallowed root access blocked (403)
  for (const bad of ['/../package.json', '/src/web/../../package.json', '/server.mjs', '/.git/config']) {
    const r = await req(port, 'GET', bad);
    assert.equal(r.status, 403, `Expected 403 for ${bad}, got ${r.status}`);
  }

  // 6. Malformed URI & oversized path blocked (400)
  const mal = await req(port, 'GET', '/%E0%A4%A');
  assert.equal(mal.status, 400);
  const huge = await req(port, 'GET', '/src/web/' + 'a'.repeat(1100));
  assert.equal(huge.status, 400);

  // 7. Non-existent allowed-prefix file returns 404
  const nf = await req(port, 'GET', '/src/web/nonexistent.js');
  assert.equal(nf.status, 404);

  console.log('  PASS  All 7 HTTP server contract, STRIDE security & failure-injection checks passed.');
} finally {
  await new Promise((resolve) => srv.close(resolve));
}
