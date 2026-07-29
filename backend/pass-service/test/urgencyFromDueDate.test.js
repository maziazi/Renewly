import { test } from "node:test";
import assert from "node:assert/strict";
import { urgencyFromDueDate } from "../src/buildPass.js";

test("urgent: due date less than 7 days away", () => {
  const in3Days = new Date(Date.now() + 3 * 86_400_000).toISOString();
  assert.equal(urgencyFromDueDate(in3Days), "urgent");
});

test("soon: due date between 7 and 30 days away", () => {
  const in15Days = new Date(Date.now() + 15 * 86_400_000).toISOString();
  assert.equal(urgencyFromDueDate(in15Days), "soon");
});

test("safe: due date more than 30 days away", () => {
  const in45Days = new Date(Date.now() + 45 * 86_400_000).toISOString();
  assert.equal(urgencyFromDueDate(in45Days), "safe");
});

test("urgent: already overdue (negative days)", () => {
  const yesterday = new Date(Date.now() - 86_400_000).toISOString();
  assert.equal(urgencyFromDueDate(yesterday), "urgent");
});

test("boundary: exactly 7 days away is soon, not urgent", () => {
  const in7Days = new Date(Date.now() + 7 * 86_400_000 + 60_000).toISOString();
  assert.equal(urgencyFromDueDate(in7Days), "soon");
});

test("boundary: exactly 30 days away is soon, not safe", () => {
  const in30Days = new Date(Date.now() + 30 * 86_400_000).toISOString();
  assert.equal(urgencyFromDueDate(in30Days), "soon");
});
