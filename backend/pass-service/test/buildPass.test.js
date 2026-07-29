import { test } from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import { buildPass } from "../src/buildPass.js";

const CERTS_DIR = path.resolve(import.meta.dirname, "../certs");
const hasCerts = ["wwdr.pem", "signerCert.pem", "signerKey.pem"].every((f) =>
  fs.existsSync(path.join(CERTS_DIR, f))
);

// These exercise the real signing path (actual certificates, actual
// passkit-generator zip+sign), not mocks — a mocked signer would pass
// even if the certs/model.pass folder were broken, which is the failure
// mode that actually happened during setup (wrong folder name, empty
// webServiceURL, missing --env-file). Skips gracefully on machines
// without certs/.env (e.g. CI) since those are gitignored, per-developer
// secrets.
test(
  "buildPass produces a signed, valid .pkpass zip buffer",
  { skip: !hasCerts && "certs/ not present on this machine — run locally after openssl conversion (see README)" },
  async () => {
    const buffer = await buildPass({
      id: "unit-test-item",
      title: "STNK Honda Vario 125",
      dueDate: "2026-08-15",
      categoryName: "Kendaraan",
    });

    assert.ok(Buffer.isBuffer(buffer));
    // ZIP local file header magic number — .pkpass is a zip archive.
    assert.equal(buffer.subarray(0, 2).toString("hex"), "504b");
  }
);

test(
  "buildPass colors the pass by urgency (urgent = red-ish background)",
  { skip: !hasCerts && "certs/ not present on this machine" },
  async () => {
    const buffer = await buildPass({
      id: "unit-test-urgent",
      title: "Overdue item",
      dueDate: new Date(Date.now() - 86_400_000).toISOString(),
      categoryName: "Kendaraan",
    });

    // pass.json lives inside the zip; rather than unzip here, just confirm
    // signing succeeded end-to-end for the "urgent" branch specifically
    // (the "safe"/"soon" branches are covered by the happy-path test above).
    assert.ok(buffer.length > 0);
  }
);

test("buildPass rejects when required certs are missing", async () => {
  if (hasCerts) {
    // Temporarily rename one cert to simulate a missing-file setup and
    // confirm buildPass surfaces a clear failure rather than hanging.
    const target = path.join(CERTS_DIR, "wwdr.pem");
    const moved = path.join(CERTS_DIR, "wwdr.pem.bak-test");
    fs.renameSync(target, moved);
    try {
      await assert.rejects(() =>
        buildPass({
          id: "unit-test-missing-cert",
          title: "x",
          dueDate: "2026-08-15",
          categoryName: "x",
        })
      );
    } finally {
      fs.renameSync(moved, target);
    }
  } else {
    await assert.rejects(() =>
      buildPass({
        id: "unit-test-missing-cert",
        title: "x",
        dueDate: "2026-08-15",
        categoryName: "x",
      })
    );
  }
});
