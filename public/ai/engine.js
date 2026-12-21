import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0/+esm";
import { MODULES, OPERATIONS, getOperationsForModule, validateModelIntent } from "./operations.js";

const SUPABASE_URL = "https://lfzpyxfpktkpoemsivyj.supabase.co";
const SUPABASE_PUBLISHABLE_KEY = "sb_publishable_Fp0EjfWghuJWp9S_kbBrIA_czJOMBHZ";
const API_FUNCTION = "alfa-dragon-api";
const MODEL_ESTIMATE_BYTES = 700 * 1024 * 1024;
const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, {
  auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true }
});

const $ = (id) => document.getElementById(id);
const moduleSelect = $("module");
const requestInput = $("request");
const resultInput = $("chatgpt-result");
const fileInput = $("evidence");
const fileInfo = $("file-info");
const promptOutput = $("prompt-output");
const status = $("status");
const worker = new Worker("./model-worker.js", { type: "module" });

let bootstrap = null;
let selectedFile = null;
let previewUrl = null;
let currentIntent = null;
let modelReady = false;
let pendingClassify = false;
let lastRequest = "";
const MAX_LOCAL_PREVIEW_BYTES = 8 * 1024 * 1024;

function setStatus(message, kind = "info") {
  status.textContent = message;
  status.dataset.kind = kind;
}
function showJson(id, value) {
  $(id).textContent = JSON.stringify(value, null, 2);
  $(id).hidden = false;
}
function hide(id) { $(id).hidden = true; }

async function api(body) {
  const { data: sessionData, error: sessionError } = await supabase.auth.getSession();
  if (sessionError) throw new Error(sessionError.message);
  if (!sessionData.session?.access_token) throw new Error("نشست معتبر پیدا نشد؛ ابتدا از صفحه اصلی وارد شو.");
  const { data, error } = await supabase.functions.invoke(API_FUNCTION, { body });
  if (error) throw new Error(error.message || "خطا در ارتباط با API");
  if (data?.error) {
    const err = new Error(data.error);
    err.code = data.code || data.error;
    throw err;
  }
  return data;
}

function renderAllowedRoots() {
  const allowedRoots = new Set((bootstrap?.modules || [])
    .filter(item => item.parent_key === null && item.is_enabled)
    .map(item => item.module_key));
  for (const option of [...moduleSelect.options]) {
    option.disabled = !allowedRoots.has(option.value);
    option.hidden = !allowedRoots.has(option.value);
  }
  if (!allowedRoots.has(moduleSelect.value)) {
    moduleSelect.value = allowedRoots.has("taj") ? "taj" : (allowedRoots.values().next().value || "taj");
  }
  $("access-status").textContent = allowedRoots.size
    ? "دسترسی ماژول‌ها از رجیستری زنده و نشست فعلی خوانده شد."
    : "هیچ ماژول مجازی برای این نشست در رجیستری فعال نیست.";
  renderOperationList();
}

function renderOperationList() {
  const list = $("operation-list");
  list.replaceChildren();
  const items = getOperationsForModule(moduleSelect.value);
  for (const item of items) {
    const li = document.createElement("li");
    const strong = document.createElement("strong");
    strong.textContent = item.id + " · " + item.title;
    const small = document.createElement("small");
    small.textContent = item.module_key + " · " + (item.mode === "read" ? "خواندنی" : item.mode === "analysis" ? "تحلیل خواندنی" : "پیش‌نویس");
    li.append(strong, small);
    list.append(li);
  }
  $("operation-count").textContent = items.length + " عملیات محدود";
  hide("operation-preview");
  hide("data-results");
  currentIntent = null;
}

async function connectDatabase() {
  setStatus("در حال بررسی نشست و رجیستری مجاز…");
  try {
    const { data: sessionData, error } = await supabase.auth.getSession();
    if (error) throw error;
    if (!sessionData.session) {
      $("access-status").textContent = "نشست ورود پیدا نشد؛ ابتدا در برنامه اصلی وارد شو.";
      setStatus("برای خواندن داده‌های واقعی باید با همان حساب ALFA DRAGON وارد شده باشی.", "warning");
      return;
    }
    $("access-status").textContent = "نشست کاربر پیدا شد؛ در حال خواندن رجیستری مجاز ماژول‌ها…";
    bootstrap = await api({ action: "bootstrap" });
    if (!bootstrap || !Array.isArray(bootstrap.modules) || !Array.isArray(bootstrap.workflows)) {
      throw new Error("ساختار bootstrap معتبر نیست.");
    }
    if (bootstrap.ready === false) {
      setStatus("رجیستری برنامه خطای اعتبارسنجی دارد؛ دسترسی داده‌ای متوقف شد.", "warning");
    } else {
      setStatus("اتصال خواندنی به رجیستری برقرار شد. هیچ داده‌ای تغییر نکرده است.", "success");
    }
    renderAllowedRoots();
  } catch (error) {
    bootstrap = null;
    $("access-status").textContent = "اتصال به رجیستری برقرار نشد: " + error.message;
    setStatus("داده‌ای خوانده نشد. بررسی کن نشست معتبر باشد و API موجود پاسخ بدهد.", "warning");
  }
}

async function prepareStorageAndLoad() {
  const storage = navigator.storage;
  if (storage?.estimate) {
    const estimate = await storage.estimate();
    const available = Number(estimate.quota || 0) - Number(estimate.usage || 0);
    if (estimate.quota && available < MODEL_ESTIMATE_BYTES) {
      throw new Error("فضای ذخیره‌سازی مرورگر برای مدل کافی نیست. فضای آزاد تقریبی کمتر از ۶۰۰ مگابایت است.");
    }
  }
  let persistent = false;
  try {
    if (storage?.persist) persistent = await storage.persist();
  } catch { /* Persistence is best-effort and browser-controlled. */ }
  $("storage-status").textContent = persistent
    ? "مرورگر ذخیره‌سازی پایدار را پذیرفت."
    : "ذخیره‌سازی پایدار تضمین نشد؛ ممکن است مرورگر در فشار فضا cache را پاک کند.";
  $("load-model").disabled = true;
  setStatus("دانلود و آماده‌سازی مدل محلی شروع شد؛ حدود ۵۰۰ مگابایت یا بیشتر داده مصرف می‌شود.", "warning");
  worker.postMessage({ type: "load" });
}

function extractSearchText(row) {
  return JSON.stringify(row).toLocaleLowerCase("fa");
}
function normalizeSearch(value) {
  return String(value || "").replace(/[يى]/g, "ی").replace(/ك/g, "ک").trim().toLocaleLowerCase("fa");
}
function renderOperationPreview(intent, validation) {
  currentIntent = { ...validation, originalRequest: lastRequest };
  const op = validation.operation;
  const data = {
    operation_id: op.id,
    title: op.title,
    module_key: op.module_key,
    mode: op.mode,
    confidence: validation.confidence,
    extracted_fields: validation.fields,
    search_terms: validation.searchTerms,
    clarification: validation.clarification,
    request: lastRequest,
    boundary: "این نتیجه صرفاً مسیریابی است؛ مدل اجازه انتخاب جدول یا اجرای نوشتن ندارد."
  };
  showJson("operation-preview-json", data);
  $("operation-preview").hidden = false;
  const rootAllowed = bootstrap?.ready === true && bootstrap.modules.some(item => item.module_key === op.root && item.parent_key === null && item.is_enabled);
  $("read-data").hidden = !(op.mode === "read" || op.mode === "analysis") || !rootAllowed;
  $("read-data").disabled = false;
  $("read-data").textContent = op.mode === "analysis" ? "خواندن داده‌های مجاز برای تحلیل" : "خواندن داده‌های مجاز";
  setStatus(bootstrap?.ready === true ? "عملیات انتخاب شد؛ داده فقط با مجوز نشست خوانده می‌شود." : "طبقه‌بندی محلی انجام شد؛ برای خواندن داده باید نشست معتبر داشته باشی.", "success");
}

async function readAuthorizedData() {
  if (!currentIntent || !bootstrap || bootstrap.ready !== true) { setStatus("رجیستری معتبر نیست؛ خواندن داده متوقف شد.", "warning"); return; }
  const op = currentIntent.operation;
  const workflow = bootstrap.workflows.find(item => item.module_key === op.module_key && item.is_enabled);
  if (!workflow) {
    setStatus("برای این زیرماژول Workflow فعال در رجیستری پیدا نشد؛ هیچ درخواستی ارسال نشد.", "warning");
    return;
  }
  const allowedTables = Array.isArray(workflow.source_tables) ? workflow.source_tables : [];
  const tables = op.tables.filter(table => allowedTables.includes(table));
  if (!tables.length) {
    setStatus("هیچ‌یک از جدول‌های مجاز این عملیات در Workflow فعال ثبت نشده‌اند؛ حدس یا جایگزینی جدول ممنوع است.", "warning");
    return;
  }
  $("read-data").disabled = true;
  setStatus("در حال خواندن حداکثر ۲۵ ردیف از جدول‌های مجاز با نشست کاربر و RLS…");
  try {
    let results = [];
    if (op.key === "neighborhood_lookup") {
      const query = currentIntent.searchTerms.join(" ").trim();
      if (query.length < 2) throw new Error("برای جست‌وجوی محله، نام یا بخشی از نام لازم است.");
      const result = await api({ action: "neighborhood_search", module_key: op.module_key, query });
      results = [{ table: "taj_neighborhood_catalog", rows: result.results || [], total_count: result.count || 0 }];
    } else {
      results = await Promise.all(tables.map(async table => {
        const result = await api({ action: "read", module_key: op.module_key, table, limit: 25, offset: 0 });
        return { table, rows: Array.isArray(result.rows) ? result.rows : [], total_count: result.total_count ?? 0 };
      }));
    }
    const terms = currentIntent.searchTerms.map(normalizeSearch).filter(Boolean);
    const safeResults = results.map(result => {
      const rows = terms.length
        ? result.rows.filter(row => terms.some(term => extractSearchText(row).includes(term)))
        : result.rows;
      return { table: result.table, scope: "نمونه محدود از حداکثر ۲۵ ردیف قابل مشاهده؛ نبود نتیجه در این نمونه به معنی نبود رکورد در کل پایگاه داده نیست.", total_count_visible_to_user: result.total_count, returned: rows.length, rows: rows.slice(0, 15) };
    });
    showJson("data-results-json", safeResults);
    $("data-results").hidden = false;
    setStatus("نمونه خواندن زنده دریافت شد؛ حداکثر ۲۵ ردیف بررسی شده و نتیجه منفی، نبود رکورد در کل پایگاه داده را ثابت نمی‌کند. هیچ داده‌ای تغییر نکرد.", "success");
  } catch (error) {
    setStatus("خواندن داده ناموفق بود: " + error.message, "warning");
  } finally {
    $("read-data").disabled = false;
  }
}

function buildChatGPTPrompt() {
  const request = requestInput.value.trim();
  if (!request) { setStatus("ابتدا درخواست را بنویس.", "warning"); return ""; }
  const operation = currentIntent?.operation;
  const attachment = selectedFile
    ? "فایل انتخاب شده: " + selectedFile.name + " (" + selectedFile.size + " bytes). محتوای فایل را ندیده‌ای مگر اینکه کاربر آن را جداگانه در گفت‌وگو پیوست کند."
    : "فایل پیوست نشده است.";
  const prompt = [
    "تو دستیار تحلیل ALFA DRAGON هستی. فقط تحلیل و پیش‌نویس بساز؛ ادعای اتصال به دیتابیس یا اجرای عملیات نکن.",
    "ماژول: " + moduleSelect.value,
    "عملیات تشخیص‌داده‌شده: " + (operation ? operation.id + " — " + operation.title : "نامشخص"),
    "درخواست کاربر:", request, attachment,
    "داده اختراع نکن؛ ابهام‌ها را مشخص کن؛ حذف و overwrite ممنوع؛ هیچ رمز یا توکنی درخواست نکن. هر تغییر فقط پیش‌نویس است و نیازمند بررسی و تأیید کاربر است."
  ].join("\n\n");
  promptOutput.value = prompt;
  return prompt;
}

$("load-model").addEventListener("click", async () => {
  try { await prepareStorageAndLoad(); }
  catch (error) { $("load-model").disabled = false; setStatus(error.message, "warning"); }
});
$("run-local").addEventListener("click", () => {
  const request = requestInput.value.trim();
  if (!request) { setStatus("درخواست خالی است.", "warning"); return; }
  if (!modelReady) { setStatus("ابتدا مدل محلی را دانلود و آماده کن.", "warning"); return; }
  const root = moduleSelect.value;
  if (bootstrap?.ready === true) {
    const allowedRoot = bootstrap.modules.some(item => item.module_key === root && item.parent_key === null && item.is_enabled);
    if (!allowedRoot) { setStatus("این ماژول برای نشست فعلی مجاز نیست.", "warning"); return; }
  }
  lastRequest = request;
  pendingClassify = true;
  $("run-local").disabled = true;
  hide("operation-preview");
  hide("data-results");
  setStatus("مدل محلی در حال تبدیل درخواست به یک عملیات محدود است…");
  worker.postMessage({ type: "classify", payload: {
    moduleKey: root, request, operations: getOperationsForModule(root)
  }});
});
$("read-data").addEventListener("click", readAuthorizedData);
$("module").addEventListener("change", renderOperationList);
$("copy-prompt").addEventListener("click", async () => {
  if (!promptOutput.value && !buildChatGPTPrompt()) return;
  try { await navigator.clipboard.writeText(promptOutput.value); setStatus("متن کپی شد؛ انتقال به ChatGPT فقط با اقدام دستی انجام می‌شود.", "success"); }
  catch { promptOutput.focus(); promptOutput.select(); setStatus("کپی خودکار پشتیبانی نشد؛ متن انتخاب شد.", "warning"); }
});
$("open-chatgpt").addEventListener("click", () => {
  if (!promptOutput.value && !buildChatGPTPrompt()) return;
  window.open("https://chatgpt.com/", "_blank", "noopener,noreferrer");
});
$("save-response").addEventListener("click", () => {
  const value = resultInput.value.trim();
  if (!value) { setStatus("پاسخ ChatGPT را وارد کن.", "warning"); return; }
  $("response-preview").textContent = value;
  $("response-preview").hidden = false;
  setStatus("پاسخ فقط در همین صفحه نمایش داده شد و ذخیره نشد.", "success");
});
fileInput.addEventListener("change", () => {
  selectedFile = fileInput.files?.[0] || null;
  if (previewUrl) URL.revokeObjectURL(previewUrl);
  previewUrl = null;
  $("image-preview").hidden = true;
  $("image-preview").removeAttribute("src");
  if (!selectedFile) { fileInfo.textContent = "فایلی انتخاب نشده است."; return; }
  fileInfo.textContent = selectedFile.name + " · " + (selectedFile.size / 1048576).toFixed(2) + " MB · فایل فقط محلی انتخاب شده است.";
  if (selectedFile.type.startsWith("image/") && selectedFile.size <= MAX_LOCAL_PREVIEW_BYTES) {
    previewUrl = URL.createObjectURL(selectedFile);
    $("image-preview").src = previewUrl;
    $("image-preview").hidden = false;
  }
});
$("clear-file").addEventListener("click", () => {
  fileInput.value = "";
  selectedFile = null;
  if (previewUrl) URL.revokeObjectURL(previewUrl);
  previewUrl = null;
  $("image-preview").hidden = true;
  $("image-preview").removeAttribute("src");
  fileInfo.textContent = "فایلی انتخاب نشده است.";
});
$("clear-all").addEventListener("click", () => {
  requestInput.value = "";
  resultInput.value = "";
  promptOutput.value = "";
  $("response-preview").textContent = "";
  hide("response-preview");
  hide("operation-preview");
  hide("data-results");
  $("clear-file").click();
  currentIntent = null;
  setStatus("محتوای موقت صفحه پاک شد؛ cache مدل محلی دست‌نخورده باقی ماند.", "info");
});
$("unload-model").addEventListener("click", () => {
  worker.postMessage({ type: "unload" });
  modelReady = false;
  $("load-model").disabled = false;
  $("run-local").disabled = true;
  $("model-status").textContent = "مدل از حافظه اجرایی آزاد شد؛ وزن‌های cache شده حذف نشدند.";
});

worker.addEventListener("error", event => { modelReady = false; $("load-model").disabled = false; $("run-local").disabled = true; setStatus("بارگذاری Worker مدل ناموفق بود: " + (event.message || "خطای ماژول یا مرورگر"), "warning"); });

worker.addEventListener("message", event => {
  const message = event.data || {};
  if (message.type === "progress") {
    const p = message.progress || {};
    const percent = Number.isFinite(p.progress) ? Math.round(p.progress <= 1 ? p.progress * 100 : p.progress) + "%" : "";
    $("model-progress").textContent = [p.status, p.file, percent].filter(Boolean).join(" · ") || "در حال دریافت فایل‌های مدل…";
  } else if (message.type === "fallback-confirm") {
    const approved = window.confirm(message.message || "برای دانلود نسخه جایگزین Q4 تأیید می‌دهی؟");
    worker.postMessage({ type: "fallback-approval", approved });
  } else if (message.type === "status") {
    $("model-status").textContent = message.message || "";
    setStatus(message.message || "مدل در حال آماده‌سازی است.");
  } else if (message.type === "backend") {
    $("model-backend").textContent = message.backend === "webgpu" ? "شتاب‌دهی WebGPU فعال شد." : "حالت سازگار WASM/CPU فعال شد.";
  } else if (message.type === "ready") {
    modelReady = true;
    $("load-model").disabled = true;
    $("run-local").disabled = false;
    $("model-status").textContent = "مدل محلی آماده است و در Cache Storage مرورگر نگهداری می‌شود.";
    $("model-progress").textContent = "مدل آماده شد.";
    setStatus("مدل محلی آماده است. می‌توانی درخواست را تحلیل کنی.", "success");
  } else if (message.type === "classified") {
    pendingClassify = false;
    $("run-local").disabled = false;
    try {
      const validation = validateModelIntent(message.intent, moduleSelect.value);
      if (!validation.valid) {
        setStatus(validation.reason + " متن خام مدل به‌عنوان دستور اجرا نمی‌شود.", "warning");
        return;
      }
      renderOperationPreview(message.intent, validation);
    } catch (error) {
      setStatus("اعتبارسنجی خروجی مدل ناموفق بود: " + error.message, "warning");
    }
  } else if (message.type === "unloaded") {
    modelReady = false;
    $("load-model").disabled = false;
    $("run-local").disabled = true;
    $("model-status").textContent = "مدل از RAM آزاد شد؛ نسخه cache شده برای اجرای بعدی باقی است.";
  } else if (message.type === "error") {
    pendingClassify = false;
    $("load-model").disabled = false;
    $("run-local").disabled = !modelReady;
    setStatus("خطای مدل محلی: " + message.message, "warning");
  }
});

for (const item of OPERATIONS) {
  if (!MODULES.includes(item.root)) throw new Error("Unknown module operation");
}
renderOperationList();
connectDatabase();
setStatus("در انتظار بررسی نشست کاربر و رجیستری زنده…");
