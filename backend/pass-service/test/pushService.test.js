import { test } from "node:test";
import assert from "node:assert/strict";
import { sendReminderPush } from "../src/pushService.js";

// The real APNs error path (no credentials configured) is exercised via
// POST /push/reminder in index.test.js. These tests cover the notification
// construction itself — alert/topic/sound/routing — by injecting a fake
// `{ send }` provider (the 4th, test-only argument) instead of hitting
// Apple's servers on every run.

test("sendReminderPush is exported as an async function", () => {
  assert.equal(typeof sendReminderPush, "function");
  assert.equal(sendReminderPush.constructor.name, "AsyncFunction");
});

test("sends a notification with title/body as the alert", async () => {
  const calls = [];
  const fakeProvider = {
    send: async (note, deviceToken) => {
      calls.push({ note, deviceToken });
      return { sent: [{ device: deviceToken }], failed: [] };
    },
  };

  await sendReminderPush("abc123token", "Renewly", "STNK jatuh tempo dalam 7 hari", fakeProvider);

  assert.equal(calls.length, 1);
  assert.equal(calls[0].deviceToken, "abc123token");
  // apn.Notification only exposes `alert` as a setter — the actual APNs
  // payload lands on `note.aps.alert`, which is what gets JSON-serialized
  // and sent to Apple, so that's what's worth asserting on.
  assert.deepEqual(calls[0].note.aps.alert, { title: "Renewly", body: "STNK jatuh tempo dalam 7 hari" });
});

test("always targets the Renewly bundle ID as the APNs topic", async () => {
  const fakeProvider = { send: async (note) => ({ note }) };
  const result = await sendReminderPush("token", "Title", "Body", fakeProvider);
  assert.equal(result.note.topic, "com.maziazi.Renewly");
});

test("requests the default notification sound", async () => {
  const fakeProvider = { send: async (note) => ({ note }) };
  const result = await sendReminderPush("token", "Title", "Body", fakeProvider);
  assert.equal(result.note.aps.sound, "default");
});

test("propagates the provider's send result (sent/failed) unchanged", async () => {
  const fakeProvider = {
    send: async () => ({ sent: [], failed: [{ device: "dead-token", error: "BadDeviceToken" }] }),
  };
  const result = await sendReminderPush("dead-token", "Title", "Body", fakeProvider);
  assert.equal(result.failed.length, 1);
  assert.equal(result.failed[0].error, "BadDeviceToken");
});

test("accepts an empty body (reminder with no extra detail)", async () => {
  const fakeProvider = { send: async (note) => ({ note }) };
  const result = await sendReminderPush("token", "Title", "", fakeProvider);
  assert.equal(result.note.aps.alert.body, "");
});

// Not tested here: calling sendReminderPush with no 4th argument opens a
// real HTTP/2 session to Apple via `apn.Provider`, which the library keeps
// alive past the request's rejection — it hangs the test process instead
// of failing fast. That path is exercised instead through
// POST /push/reminder in index.test.js, run in a child process that gets
// torn down after the assertion regardless of dangling sockets.
