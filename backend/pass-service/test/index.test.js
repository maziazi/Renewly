import { test } from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import { app } from "../src/index.js";

const CERTS_DIR = path.resolve(import.meta.dirname, "../certs");
const hasCerts = ["wwdr.pem", "signerCert.pem", "signerKey.pem"].every((f) =>
  fs.existsSync(path.join(CERTS_DIR, f))
);

// Starts the real Express app on an ephemeral port per test file — importing
// `app` no longer auto-listens (see index.js's argv guard), so tests own
// the server lifecycle instead of colliding with a `npm run dev` instance
// on :4000.
async function withServer(fn) {
  const server = app.listen(0);
  await new Promise((resolve) => server.once("listening", resolve));
  const { port } = server.address();
  try {
    await fn(`http://localhost:${port}`);
  } finally {
    server.close();
  }
}

test("GET /health returns ok", async () => {
  await withServer(async (base) => {
    const res = await fetch(`${base}/health`);
    assert.equal(res.status, 200);
    assert.deepEqual(await res.json(), { ok: true });
  });
});

test("POST /passes/:itemId returns 400 when fields are missing", async () => {
  await withServer(async (base) => {
    const res = await fetch(`${base}/passes/test-item-1`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ title: "STNK" }), // missing dueDate, categoryName
    });
    assert.equal(res.status, 400);
    const json = await res.json();
    assert.match(json.error, /required/);
  });
});

test(
  "POST /passes/:itemId returns a signed .pkpass with correct headers",
  { skip: !hasCerts && "certs/ not present on this machine" },
  async () => {
    await withServer(async (base) => {
      const res = await fetch(`${base}/passes/test-item-1`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          title: "STNK Honda Vario 125",
          dueDate: "2026-08-15",
          categoryName: "Kendaraan",
        }),
      });
      assert.equal(res.status, 200);
      assert.equal(res.headers.get("content-type"), "application/vnd.apple.pkpass");
      assert.equal(
        res.headers.get("content-disposition"),
        'attachment; filename="test-item-1.pkpass"'
      );
      const buffer = Buffer.from(await res.arrayBuffer());
      assert.equal(buffer.subarray(0, 2).toString("hex"), "504b"); // zip magic
    });
  }
);

test("POST /passes/:itemId returns 500 (not a hang or crash) when signing fails", async () => {
  await withServer(async (base) => {
    // itemId/body are well-formed; this only checks the route's error path
    // responds instead of leaving the request hanging when certs are absent
    // (the actual failure mode we hit during setup was a silent 500 with an
    // opaque body — this pins the contract that callers get JSON back).
    const res = await fetch(`${base}/passes/x`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ title: "t", dueDate: "2026-08-15", categoryName: "c" }),
    });
    assert.ok(res.status === 200 || res.status === 500);
    if (res.status === 500) {
      const json = await res.json();
      assert.equal(json.error, "pass signing failed");
    }
  });
});

test("POST /push/reminder returns 400 when device_token is missing", async () => {
  await withServer(async (base) => {
    const res = await fetch(`${base}/push/reminder`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ title: "Reminder" }), // missing device_token
    });
    assert.equal(res.status, 400);
    const json = await res.json();
    assert.match(json.error, /required/);
  });
});

// Not tested here: POST /push/reminder with a real device token. Once
// APNS_* creds are configured (see .env), this route makes a live HTTP/2
// call to Apple — running that automatically would make every test run
// depend on outbound network reachability to api.sandbox.push.apple.com
// (unavailable in this container/CI) and on the apn client actually
// closing its socket on failure, which it doesn't reliably do before the
// TCP handshake resolves. The request/response contract for malformed
// input (device_token required) is covered above; the live-network path
// is verified manually by sending a reminder to a real device token from
// a real device build.
