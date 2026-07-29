import apn from "apn";

// Lazily constructed — env vars (APNS_KEY_ID etc.) may not be set until
// deploy time, and requiring them at import time would crash pass signing
// (which doesn't need APNs) too.
let provider;

function getProvider() {
  if (!provider) {
    provider = new apn.Provider({
      token: {
        key: process.env.APNS_AUTH_KEY_PATH,
        keyId: process.env.APNS_KEY_ID,
        teamId: process.env.APNS_TEAM_ID,
      },
      // node-apn picks api.push.apple.com vs api.sandbox.push.apple.com
      // based on this flag — Xcode dev builds need sandbox (false).
      production: process.env.NODE_ENV === "production",
    });
  }
  return provider;
}

// `providerOverride` exists only so tests can inject a fake `{ send }`
// without touching real APNs credentials or the network.
export async function sendReminderPush(deviceToken, title, body, providerOverride) {
  const note = new apn.Notification();
  note.alert = { title, body };
  note.topic = "com.maziazi.Renewly";
  note.sound = "default";
  return (providerOverride ?? getProvider()).send(note, deviceToken);
}

// The `apn` HTTP/2 client keeps its socket open for connection reuse and
// never closes it on its own — fine for a long-running server, but it
// leaves a dangling handle that stops the test process from exiting once
// a test has exercised the real (non-overridden) provider.
export function shutdownProvider() {
  provider?.shutdown();
  provider = undefined;
}
