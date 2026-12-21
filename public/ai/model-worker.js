import { env, pipeline } from "https://cdn.jsdelivr.net/npm/@huggingface/transformers@3.8.1";

const MODEL_ID = "onnx-community/Qwen2.5-0.5B-Instruct";
const MODEL_DTYPE = "q4f16";
let generator = null;
let loading = false;
let lastUsedAt = Date.now();
let unloadTimer = null;

function send(type, data = {}) { self.postMessage({ type, ...data }); }

async function loadModel() {
  if (generator) return;
  if (loading) throw new Error("بارگذاری مدل در حال انجام است.");
  loading = true;
  env.useBrowserCache = true;
  env.cacheKey = "alfa-dragon-local-model-qwen25-05b-q4f16-v2";
  env.allowRemoteModels = true;
  const progress_callback = (event) => {
    if (event && typeof event === "object") send("progress", { progress: event });
  };
  try {
    if (typeof navigator !== "undefined" && navigator.gpu) {
      try {
        send("status", { message: "در حال راه‌اندازی مدل با WebGPU…" });
        generator = await pipeline("text-generation", MODEL_ID, {
          dtype: MODEL_DTYPE, device: "webgpu", progress_callback
        });
        send("backend", { backend: "webgpu" });
      } catch (gpuError) {
        generator = null;
        send("status", { message: "شتاب‌دهی WebGPU در این مرورگر پایدار نبود؛ تلاش با WASM/CPU…" });
      }
    }
    if (!generator) {
      generator = await pipeline("text-generation", MODEL_ID, {
        dtype: MODEL_DTYPE, progress_callback
      });
      send("backend", { backend: "wasm" });
    }
    send("ready", { modelId: MODEL_ID, dtype: MODEL_DTYPE });
  } finally {
    loading = false;
  }
}

function scheduleUnload() {
  clearTimeout(unloadTimer);
  unloadTimer = setTimeout(() => {
    if (Date.now() - lastUsedAt >= 5 * 60 * 1000) {
      generator = null;
      send("unloaded", { reason: "idle" });
    }
  }, 5 * 60 * 1000);
}

function extractText(output) {
  const item = Array.isArray(output) ? output[0] : output;
  const generated = item?.generated_text;
  if (Array.isArray(generated)) return generated.at(-1)?.content || "";
  return typeof generated === "string" ? generated : "";
}

function parseJson(text) {
  const cleaned = String(text).replace(/<think>[\s\S]*?<\/think>/g, "").trim();
  const fenced = cleaned.match(/```(?:json)?\s*([\s\S]*?)\s*```/i);
  const candidate = fenced ? fenced[1] : cleaned.slice(cleaned.indexOf("{"), cleaned.lastIndexOf("}") + 1);
  if (!candidate || candidate === cleaned) {
    if (!cleaned.startsWith("{")) throw new Error("مدل خروجی JSON معتبر تولید نکرد.");
  }
  return JSON.parse(candidate);
}

async function classify({ moduleKey, request, operations }) {
  await loadModel();
  lastUsedAt = Date.now();
  const allowed = operations.map(({ id, key, title }) => ({ id, key, title }));
  const messages = [
    {
      role: "system",
      content: "تو فقط یک مسیریاب عملیات برای نرم‌افزار ALFA DRAGON هستی. هیچ ابزار، دیتابیس، شبکه یا مجوز اجرایی نداری. از فهرست عملیات مجاز دقیقاً یک مورد انتخاب کن یا اگر مبهم است confidence کمتر از 0.55 و clarification بده. هیچ شناسه یا فیلدی خارج از فهرست نساز. فقط یک JSON خام و بدون Markdown برگردان با کلیدهای operation_id, confidence, search_terms, fields, clarification. search_terms حداکثر 6 عبارت کوتاه هستند. فیلدهای استخراجی را فقط در کلید fields و با کلیدهای عمومی مانند name, phone, address, date, amount, quantity, notes, next_step, status, product, supplier, area, contact_name بنویس. هرگز دستور SQL، نام جدول، کد یا عملیات حذف تولید نکن."
    },
    {
      role: "user",
      content: JSON.stringify({
        module: moduleKey,
        allowed_operations: allowed,
        user_request: String(request).slice(0, 3000),
        required_output: { operation_id: "one allowed ID", confidence: 0.0, search_terms: [], fields: {}, clarification: "" }
      })
    }
  ];
  const output = await generator(messages, { max_new_tokens: 180, do_sample: false, temperature: 0 });
  const raw = extractText(output);
  lastUsedAt = Date.now();
  scheduleUnload();
  return { raw, intent: parseJson(raw) };
}

self.addEventListener("message", async (event) => {
  const { type, payload } = event.data || {};
  try {
    if (type === "load") {
      await loadModel();
      lastUsedAt = Date.now();
      scheduleUnload();
    } else if (type === "classify") {
      const result = await classify(payload);
      send("classified", { ...result, requestId: payload?.requestId });
    } else if (type === "unload") {
      clearTimeout(unloadTimer);
      generator = null;
      send("unloaded", { reason: "manual" });
    }
  } catch (error) {
    send("error", { message: error?.message || "خطای نامشخص مدل محلی", requestId: payload?.requestId });
  }
});
