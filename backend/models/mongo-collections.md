# MongoDB collections (via Sub0)

Document data: schema genuinely varies per write, so it doesn't belong in a
fixed relational table.

## `ocr_raw_log`
```json
{ "item_id": "uuid", "raw_text": "string", "detected_dates": ["string"], "captured_at": "datetime" }
```
Each document's OCR output has a different shape depending on what kind of
document was photographed (a warranty card layout vs. an STNK layout) — no
fixed column set fits both without a lot of NULLs.

## `notification_log`
```json
{ "item_id": "uuid", "threshold_day": "int", "sent_at": "datetime", "channel": "string" }
```
High write volume, append-only, queried by `item_id` — used to prevent
resending a reminder for a threshold already notified.
