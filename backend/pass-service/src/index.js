import express from "express";
import { fileURLToPath } from "node:url";
import { buildPass } from "./buildPass.js";
import { sendReminderPush } from "./pushService.js";

const app = express();
app.use(express.json());

// Called by the iOS app right before presenting PKAddPassesViewController.
// The app already has the item's fields from Sub0's item-list/item-detail
// endpoint — this service only signs, it does not own item data.
app.post("/passes/:itemId", async (req, res) => {
  const { itemId } = req.params;
  const { title, dueDate, categoryName } = req.body;

  if (!title || !dueDate || !categoryName) {
    return res.status(400).json({ error: "title, dueDate, categoryName are required" });
  }

  try {
    const pkpass = await buildPass({ id: itemId, title, dueDate, categoryName });
    res.set("Content-Type", "application/vnd.apple.pkpass");
    res.set("Content-Disposition", `attachment; filename="${itemId}.pkpass"`);
    res.send(pkpass);
  } catch (err) {
    console.error("[pass-service] signing failed:", err);
    res.status(500).json({ error: "pass signing failed" });
  }
});

// Called by Sub0's cron-reminder-check via webhook_dispatch — replaces the
// Discord webhook so reminders arrive as a real push notification.
app.post("/push/reminder", async (req, res) => {
  const { device_token, title, body } = req.body;

  if (!device_token || !title) {
    return res.status(400).json({ error: "device_token, title are required" });
  }

  try {
    const result = await sendReminderPush(device_token, title, body ?? "");
    res.json({ sent: result.sent.length, failed: result.failed });
  } catch (err) {
    console.error("[pass-service] push failed:", err);
    res.status(500).json({ error: "push failed" });
  }
});

app.get("/health", (_req, res) => res.json({ ok: true }));

// Only auto-start the server when run directly (`node src/index.js`), not
// when imported by tests importing `app` to drive requests in-process.
if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const port = process.env.PORT || 4000;
  app.listen(port, () => console.log(`[pass-service] listening on :${port}`));
}

export { app };
