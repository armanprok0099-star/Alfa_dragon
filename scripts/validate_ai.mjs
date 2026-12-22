import assert from "node:assert/strict";
import { MODULES, OPERATIONS, getOperationsForModule, validateModelIntent } from "../public/ai/operations.js";
import { readFile } from "node:fs/promises";

assert.deepEqual(MODULES, ["taj", "alfa", "growth", "smart"]);
assert.equal(OPERATIONS.length, 48, "The registry must contain 48 bounded operations");
assert.equal(new Set(OPERATIONS.map(op => op.id)).size, 48, "Operation IDs must be unique");
for (const moduleKey of MODULES) {
  const items = getOperationsForModule(moduleKey);
  assert.equal(items.length, 12, moduleKey + " must have exactly 12 operations");
  assert.ok(items.every(item => item.root === moduleKey));
}
for (const item of OPERATIONS) {
  assert.ok(MODULES.includes(item.root));
  assert.ok(item.module_key === "smart" || item.module_key.startsWith(item.root + "."));
  assert.ok(["read", "analysis", "draft"].includes(item.mode));
  assert.ok(Array.isArray(item.tables));
  assert.ok(item.tables.every(table => /^[a-z][a-z0-9_]*$/.test(table)));
}
const allowed = getOperationsForModule("taj")[0];
assert.equal(validateModelIntent({operation_id:allowed.id,confidence:0.9,search_terms:["کافه"],fields:{name:"نمونه",sql:"DROP TABLE"}},"taj").valid,true);
assert.deepEqual(validateModelIntent({operation_id:allowed.id,confidence:0.9,fields:{name:"نمونه",sql:"DROP TABLE"}},"taj").fields,{name:"نمونه"});
assert.equal(validateModelIntent({operation_id:"ALFA-01",confidence:0.99},"taj").valid,false);
assert.equal(validateModelIntent({operation_id:allowed.id,confidence:0.2},"taj").valid,false);
assert.equal(validateModelIntent(null,"taj").valid,false);

const engine = await readFile(new URL("../public/ai/engine.js", import.meta.url), "utf8");
const worker = await readFile(new URL("../public/ai/model-worker.js", import.meta.url), "utf8");
const embedded = await readFile(new URL("../public/ai/embedded.js", import.meta.url), "utf8");
const html = await readFile(new URL("../public/ai/index.html", import.meta.url), "utf8");
assert.ok(html.includes('type="module" src="./engine.js"'));
assert.ok(html.includes("دانلود و نگهداری مدل روی این دستگاه"));
assert.ok(engine.includes('action: "bootstrap"'));
assert.ok(engine.includes('action: "read"'));
assert.ok(engine.includes("workflow.source_tables"));
assert.ok(engine.includes("confirm_final_write") === false, "AI page must not implement an unreviewed write path");
assert.ok(embedded.includes("mountEmbeddedAssistant"));
assert.ok(embedded.includes("window.confirm"), "Model load must require user approval before a possible re-download");
assert.ok(embedded.includes("requestId"), "Embedded model responses must be scoped to the active request");
assert.ok(embedded.includes("allowedTables.includes(table)"));
assert.ok(embedded.includes("limit: 25"));
assert.ok(embedded.includes("پیش‌نویس"));
assert.ok(worker.includes("Qwen2.5-0.5B-Instruct"));
assert.ok(worker.includes('dtype: MODEL_DTYPE'));
assert.ok(worker.includes('const MODEL_DTYPE_WEBGPU = "q4f16"'));
assert.ok(worker.includes('const MODEL_DTYPE_WASM = "q4"'));
assert.ok(worker.includes('env.cacheKey = "alfa-dragon-local-model-qwen25-05b-q4f16-v2"'));
assert.ok(worker.includes("await requestFallbackApproval()"));
assert.ok(embedded.includes('message.type === "fallback-confirm"'));
assert.ok(engine.includes('message.type === "fallback-confirm"'));
assert.ok(worker.includes("async function summarize"));
assert.ok(worker.includes('type === "summarize"'));
assert.ok(embedded.includes('message.type === "summarized"'));
assert.ok(embedded.includes('type: "summarize"'));
assert.ok(worker.includes('device: "webgpu"'));
assert.ok(worker.includes('send("unloaded"'));
assert.ok(!/service_role|SUPABASE_SERVICE_ROLE_KEY|OPENAI_API_KEY/i.test(engine + worker));
assert.ok(engine.includes("sb_publishable_"), "Only the public publishable key may be used in the browser");
console.log("ALFA AI validation passed: 48 bounded operations, 12 per module, local model guardrails, session-scoped reads, no AI write path.");
