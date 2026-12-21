import assert from "node:assert/strict";
import { MODULES, OPERATIONS, classifyRequest } from "../public/ai/operations.js";
import { readFile } from "node:fs/promises";

assert.deepEqual(MODULES, ["taj", "alfa", "growth", "smart"]);
assert.equal(OPERATIONS.length, 10, "Exactly ten bounded operations are required");
assert.equal(new Set(OPERATIONS.map(op => op.id)).size, 10, "Operation IDs must be unique");
for (const op of OPERATIONS) {
  assert.ok(op.modules.length > 0, `${op.id} must have an allowed module`);
  assert.ok(op.modules.every(module => MODULES.includes(module)), `${op.id} has an unknown module`);
  assert.ok(["read", "draft", "analysis"].includes(op.mode), `${op.id} has an invalid mode`);
}
assert.equal(classifyRequest("گزارش بازدید امروز", "taj").status, "matched");
assert.equal(classifyRequest("پیگیری مشتری", "alfa").status, "matched");
assert.equal(classifyRequest("", "taj").status, "empty");
assert.equal(classifyRequest("متن نامرتبط", "taj").status, "needs_clarification");
assert.notEqual(classifyRequest("ثبت گزارش بازدید", "growth").operation?.key, "visit_report",
  "TAJ-only visit reports must not be assigned to GROWTH");

const engine = await readFile(new URL("../public/ai/engine.js", import.meta.url), "utf8");
const html = await readFile(new URL("../public/ai/index.html", import.meta.url), "utf8");
assert.ok(html.includes('type="module" src="./engine.js"'));
assert.ok(engine.includes("MAX_LOCAL_PREVIEW_BYTES"));
assert.ok(engine.includes("window.open(\"https://chatgpt.com/\""));
assert.ok(!/fetch\s*\(|XMLHttpRequest|WebSocket|service_role|OPENAI_API_KEY|SUPABASE_URL/i.test(engine),
  "Browser AI bridge must not call remote APIs or contain credentials");
assert.ok(!engine.includes("localStorage") && !engine.includes("indexedDB"),
  "Initial preview must not persist prompts or responses");
console.log("ALFA AI engine validation passed: 10 bounded operations, manual bridge, no API or persistence.");
