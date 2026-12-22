// Local response flow: operation routing, RLS-bound reads, Persian summaries, and safe draft previews stay on-device.
import { getOperationsForModule, validateModelIntent } from "./operations.js";

let worker = null;
let workerReady = false;
let activeView = null;
let pendingRequest = null;
let activeRequest = null;
let requestSequence = 0;

function getWorker() {
  if (worker) return worker;
  worker = new Worker(new URL("./model-worker.js", import.meta.url), { type: "module" });
  worker.addEventListener("message", event => {
    const message = event.data || {};
    const view = activeView;
    if (!view) return;
    if (message.type === "progress") {
      const p = message.progress || {};
      const percent = Number.isFinite(p.progress) ? Math.round(p.progress <= 1 ? p.progress * 100 : p.progress) + "%" : "";
      view.status.textContent = [p.status, p.file, percent].filter(Boolean).join(" · ") || "در حال دریافت فایل‌های مدل از حافظه مرورگر…";
    } else if (message.type === "fallback-confirm") {
      const approved = window.confirm(message.message || "برای دانلود نسخه جایگزین Q4 تأیید می‌دهی؟");
      getWorker().postMessage({ type: "fallback-approval", approved });
    } else if (message.type === "status") {
      view.status.textContent = message.message || "مدل در حال آماده‌سازی است.";
    } else if (message.type === "backend") {
      view.backend.textContent = message.backend === "webgpu" ? "شتاب‌دهی WebGPU فعال" : "حالت سازگار WASM/CPU";
    } else if (message.type === "ready") {
      workerReady = true;
      view.status.textContent = "مدل محلی آماده است.";
      if (pendingRequest) {
        const task = pendingRequest;
        pendingRequest = null;
        classify(task.view, task.request);
      }
    } else if (message.type === "classified") {
      const task = activeRequest;
      if (!task || message.requestId !== task.id || task.view !== activeView) return;
      const responseView = task.view;
      responseView.run.disabled = false;
      const validation = validateModelIntent(message.intent, responseView.rootKey);
      if (!validation.valid || !responseView.operations.some(item => item.id === validation.operation?.id)) {
        responseView.status.textContent = (validation.reason || "عملیات خارج از محدوده این بخش است.") + " هیچ داده‌ای اجرا نشد.";
        return;
      }
      responseView.currentIntent = { ...validation, originalRequest: task.request };
      responseView.result.replaceChildren();
      const summary = document.createElement("div");
      summary.className = "embedded-ai-operation";
      const title = document.createElement("strong");
      title.textContent = validation.operation.title + " · " + validation.operation.id;
      const detail = document.createElement("p");
      detail.textContent = "اطمینان مدل: " + Math.round(validation.confidence * 100) + "%";
      const terms = document.createElement("p");
      terms.textContent = validation.searchTerms.length ? "عبارت‌های جست‌وجو: " + validation.searchTerms.join("، ") : "عبارت جست‌وجوی مشخصی استخراج نشد.";
      summary.append(title, detail, terms);
      if (validation.clarification) {
        const clarification = document.createElement("p");
        clarification.textContent = "ابهام: " + validation.clarification;
        summary.append(clarification);
      }
      responseView.result.append(summary);
      const op = validation.operation;
      if (op.mode === "draft") {
        const draft = document.createElement("details");
        draft.className = "embedded-ai-draft-preview";
        const draftTitle = document.createElement("summary");
        draftTitle.textContent = "پیش‌نمایش فیلدهای استخراج‌شده";
        const draftBody = document.createElement("pre");
        draftBody.textContent = JSON.stringify(validation.fields, null, 2);
        draft.append(draftTitle, draftBody);
        responseView.result.append(draft);
        const safety = document.createElement("p");
        safety.className = "embedded-ai-note";
        safety.textContent = "این فقط پیش‌نویس است؛ هیچ چیزی در پایگاه داده ثبت یا ویرایش نمی‌شود.";
        responseView.result.append(safety);
      }
      if (op.mode === "read" || op.mode === "analysis") {
        const read = document.createElement("button");
        read.type = "button";
        read.className = "primary embedded-ai-read";
        read.textContent = op.mode === "analysis" ? "خواندن داده‌های مجاز برای تحلیل" : "خواندن داده‌های مجاز";
        read.addEventListener("click", () => readAuthorizedData(responseView));
        responseView.result.append(read);
      } else {
        const note = document.createElement("p");
        note.className = "embedded-ai-note";
        note.textContent = "این عملیات فقط پیش‌نویس است؛ از این مسیر هیچ ثبت یا تغییری در پایگاه داده انجام نمی‌شود.";
        responseView.result.append(note);
      }
      responseView.status.textContent = "عملیات متناسب با این بخش تشخیص داده شد؛ برای خواندن اطلاعات، دکمه مربوط را جداگانه بزن.";
    } else if (message.type === "summarized") {
      const task = activeRequest;
      if (!task || message.requestId !== task.id || task.view !== activeView) return;
      const answer = document.createElement("section");
      answer.className = "embedded-ai-answer";
      const heading = document.createElement("strong");
      heading.textContent = "پاسخ دستیار";
      const body = document.createElement("p");
      body.textContent = message.text || "پاسخی تولید نشد.";
      answer.append(heading, body);
      task.view.result.prepend(answer);
      task.view.status.textContent = "تحلیل فارسی بر اساس داده‌های مجاز انجام شد؛ هیچ داده‌ای تغییر نکرد.";
    } else if (message.type === "error") {
      const task = activeRequest;
      if (message.requestId && (!task || message.requestId !== task.id || task.view !== activeView)) return;
      const errorView = task?.view === activeView ? task.view : (pendingRequest?.view === activeView ? pendingRequest.view : activeView);
      if (!errorView) return;
      errorView.run.disabled = false;
      pendingRequest = null;
      activeRequest = null;
      errorView.status.textContent = "خطای مدل محلی: " + (message.message || "خطای نامشخص");
    } else if (message.type === "unloaded") {
      workerReady = false;
      view.status.textContent = "مدل از RAM آزاد شده؛ فایل‌های ذخیره‌شده در حافظه مرورگر باقی هستند.";
    }
  });
  worker.addEventListener("error", event => {
    workerReady = false;
    if (activeView) activeView.status.textContent = "خطای Worker مدل: " + (event.message || "اجرای Worker ناموفق بود.");
  });
  return worker;
}

function classify(view, request) {
  const requestId = ++requestSequence;
  activeRequest = { id: requestId, view };
  view.currentIntent = null;
  view.result.replaceChildren();
  view.run.disabled = true;
  view.status.textContent = "مدل محلی در حال تشخیص عملیات است…";
  getWorker().postMessage({ type: "classify", payload: {
    moduleKey: view.rootKey,
    request,
    requestId,
    operations: view.operations
  }});
}

async function readAuthorizedData(view) {
  const intent = view.currentIntent;
  if (!intent || !view.bootstrap || view.bootstrap.ready !== true || !view.session) {
    view.status.textContent = "برای خواندن داده، نشست معتبر و رجیستری آماده لازم است. طبقه‌بندی محلی همچنان مستقل است.";
    return;
  }
  const op = intent.operation;
  const targetModule = view.modules.find(item => item.module_key === op.module_key && item.is_enabled);
  if (!targetModule || (view.accessProfile === "taj_operator" && !op.module_key.startsWith("taj."))) {
    view.status.textContent = "این زیرماژول برای حساب فعلی مجاز نیست؛ خواندن متوقف شد.";
    return;
  }
  const workflow = view.workflows.find(item => item.module_key === op.module_key && item.is_enabled);
  if (!workflow) {
    view.status.textContent = "Workflow فعال این عملیات در رجیستری پیدا نشد؛ هیچ درخواستی ارسال نشد.";
    return;
  }
  const allowedTables = Array.isArray(workflow.source_tables) ? workflow.source_tables : [];
  const tables = op.tables.filter(table => allowedTables.includes(table));
  if (!tables.length && op.key !== "neighborhood_lookup") {
    view.status.textContent = "جدول مجاز این عملیات در Workflow ثبت نشده است؛ حدس یا جایگزینی جدول ممنوع است.";
    return;
  }
  const button = view.result.querySelector(".embedded-ai-read");
  if (button) button.disabled = true;
  view.status.textContent = "در حال خواندن نمونه محدود داده با نشست کاربر و RLS…";
  try {
    let results;
    if (op.key === "neighborhood_lookup") {
      const query = intent.searchTerms.join(" ").trim();
      if (query.length < 2) throw new Error("برای جست‌وجوی محله نام یا بخشی از نام لازم است.");
      const result = await view.api({ action: "neighborhood_search", module_key: op.module_key, query });
      results = [{ table: "taj_neighborhood_catalog", rows: result.results || [], total_count: result.count || 0 }];
    } else {
      results = await Promise.all(tables.map(async table => {
        const result = await view.api({ action: "read", module_key: op.module_key, table, limit: 25, offset: 0 });
        return { table, rows: Array.isArray(result.rows) ? result.rows : [], total_count: result.total_count ?? 0 };
      }));
    }
    const terms = intent.searchTerms.map(value => String(value).replace(/[يى]/g,"ی").replace(/ك/g,"ک").trim().toLocaleLowerCase("fa")).filter(Boolean);
    const safe = results.map(result => {
      const rows = terms.length ? result.rows.filter(row => terms.some(term => JSON.stringify(row).toLocaleLowerCase("fa").includes(term))) : result.rows;
      return { table: result.table, scope: "نمونه حداکثر ۲۵ ردیفی؛ نبود نتیجه در این نمونه به معنی نبود رکورد در کل پایگاه داده نیست.", visible_total: result.total_count, returned: rows.length, rows: rows.slice(0,15) };
    });
    const details = document.createElement("details");
    details.className = "embedded-ai-data-details";
    const summary = document.createElement("summary");
    summary.textContent = "نمایش جزئیات داده‌های خوانده‌شده";
    const output = document.createElement("pre");
    output.className = "embedded-ai-data";
    output.textContent = JSON.stringify(safe, null, 2);
    details.append(summary, output);
    view.result.append(details);
    view.status.textContent = "داده‌های مجاز خوانده شد؛ در حال تهیه پاسخ فارسی روی همین دستگاه…";
    const task = activeRequest;
    if (!task || task.view !== view) throw new Error("درخواست فعال برای ساخت پاسخ پیدا نشد.");
    getWorker().postMessage({ type: "summarize", payload: {
      moduleKey: view.rootKey,
      request: intent.originalRequest || "",
      operationTitle: op.title,
      results: safe,
      requestId: task.id
    }});
  } catch (error) {
    view.status.textContent = "خواندن داده ناموفق بود: " + error.message;
  } finally {
    if (button) button.disabled = false;
  }
}

export function mountEmbeddedAssistant(container, {
  moduleKey,
  title = "دستیار هوشمند همین بخش",
  modules = [],
  workflows = [],
  bootstrap = null,
  session = null,
  accessProfile = "full",
  api
}) {
  const rootKey = String(moduleKey || "smart").split(".")[0];
  const scoped = getOperationsForModule(rootKey).filter(item =>
    moduleKey === rootKey || item.module_key === moduleKey
  );
  if (!scoped.length) return null;
  const section = document.createElement("section");
  section.className = "embedded-ai-card";
  section.dataset.moduleKey = moduleKey;
  const heading = document.createElement("div");
  heading.className = "embedded-ai-heading";
  const h = document.createElement("h3");
  h.textContent = title;
  const sub = document.createElement("p");
  sub.textContent = "مدل محلی درخواست را به عملیات مجاز همین بخش تبدیل می‌کند؛ خواندن اطلاعات فقط با نشست کاربر و RLS انجام می‌شود.";
  heading.append(h, sub);
  const input = document.createElement("textarea");
  input.className = "embedded-ai-input";
  input.rows = 2;
  input.placeholder = "مثلاً: تاریخچه بازدید این مشتری را بررسی کن…";
  const shortcuts = document.createElement("div");
  shortcuts.className = "embedded-ai-shortcuts";
  const controls = document.createElement("div");
  controls.className = "embedded-ai-controls";
  const run = document.createElement("button");
  run.type = "button";
  run.className = "primary";
  run.textContent = "تحلیل درخواست با مدل محلی";
  const backend = document.createElement("small");
  backend.className = "embedded-ai-backend";
  const status = document.createElement("p");
  status.className = "embedded-ai-status";
  status.setAttribute("role","status");
  status.setAttribute("aria-live","polite");
  const result = document.createElement("div");
  result.className = "embedded-ai-result";
  controls.append(run, backend);
  section.append(heading, input, shortcuts, controls, status, result);
  container.append(section);
  const view = { rootKey, moduleKey, operations: scoped, modules, workflows, bootstrap, session, accessProfile, api, input, run, backend, status, result, currentIntent: null };
  pendingRequest = null;
  activeRequest = null;
  activeView = view;
  function startRequest(request) {
    if (!request) { status.textContent = "ابتدا درخواست را بنویس."; return; }
    view.currentIntent = null;
    result.replaceChildren();
    if (!workerReady) {
      const approved = window.confirm("برای اجرای درخواست، مدل از حافظه مرورگر آماده می‌شود. نسخه قبلی Q4F16 در صورت سازگاری WebGPU از cache استفاده می‌کند؛ اگر مرورگر به WASM/CPU برود، نسخه Q4 ممکن است جداگانه و با دانلود چندصد مگابایتی دریافت شود. ادامه می‌دهی؟");
      if (!approved) { status.textContent = "بارگذاری مدل انجام نشد؛ هیچ دانلودی آغاز نشد."; return; }
      pendingRequest = { view, request };
      status.textContent = "مدل در حال آماده‌سازی از حافظه مرورگر است؛ در صورت موجودبودن cache، دانلود مجدد کامل لازم نیست.";
      getWorker().postMessage({ type: "load" });
      return;
    }
    classify(view, request);
  }
  for (const operation of scoped) {
    const shortcut = document.createElement("button");
    shortcut.type = "button";
    shortcut.className = "embedded-ai-shortcut";
    shortcut.textContent = operation.title;
    shortcut.title = operation.id + " · " + operation.mode;
    shortcut.addEventListener("click", () => { input.value = operation.title; startRequest(operation.title); });
    shortcuts.append(shortcut);
  }
  run.addEventListener("click", () => startRequest(input.value.trim()));
  return section;
}
