import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0/+esm";

const SUPABASE_URL = "https://lfzpyxfpktkpoemsivyj.supabase.co";
const SUPABASE_PUBLISHABLE_KEY = "sb_publishable_Fp0EjfWghuJWp9S_kbBrIA_czJOMBHZ";
const API_FUNCTION = "alfa-dragon-api";
const EXPECTED_ROOTS = ["taj", "alfa", "growth", "smart"];
const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, {
  auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true }
});

const $ = (id) => document.getElementById(id);
const state = { modules: [], workflows: [], session: null, bootstrap: null, requestId: 0 };

function setConnection(label, ok = false) {
  $("connection").lastChild.textContent = " " + label;
  $("connection").querySelector("i").style.background = ok ? "#65b88b" : "#b58b52";
}
function showMessage(message) { $("global-message").textContent = message || ""; }
function safeText(value) { return typeof value === "string" ? value : ""; }
function make(tag, className, text) {
  const el = document.createElement(tag);
  if (className) el.className = className;
  if (text !== undefined) el.textContent = String(text);
  return el;
}

async function api(body) {
  const { data: sessionData, error: sessionError } = await supabase.auth.getSession();
  if (sessionError) throw new Error(sessionError.message);
  const token = sessionData.session?.access_token;
  if (!token) throw new Error("نشست معتبر پیدا نشد؛ دوباره وارد شو.");
  const { data, error } = await supabase.functions.invoke(API_FUNCTION, { body });
  if (error) throw new Error(error.message || "خطا در ارتباط با API");
  if (data?.error) {
    const err = new Error(data.error);
    err.code = data.code || data.error;
    throw err;
  }
  return data;
}

function showApp(session) {
  state.session = session;
  $("login-view").classList.add("hidden");
  $("app-view").classList.remove("hidden");
  $("logout").classList.remove("hidden");
  $("user-label").textContent = session.user?.email || "کاربر تأییدشده";
  setConnection("نشست احراز هویت‌شده", true);
}
function showLogin() {
  state.session = null;
  state.modules = [];
  state.workflows = [];
  state.bootstrap = null;
  $("login-view").classList.remove("hidden");
  $("app-view").classList.add("hidden");
  $("logout").classList.add("hidden");
  setConnection("در انتظار ورود");
}

function rootModules() {
  return state.modules
    .filter(m => EXPECTED_ROOTS.includes(m.module_key) && m.is_enabled && !m.parent_key)
    .sort((a, b) => a.sort_order - b.sort_order);
}
function renderRoots() {
  const roots = rootModules();
  const grid = $("root-grid");
  grid.replaceChildren();
  for (const root of roots) {
    const count = state.modules.filter(m => m.parent_key === root.module_key && m.is_enabled).length;
    const button = make("button", "root-card");
    button.type = "button";
    const code = make("span", "code", root.module_key.toUpperCase());
    const title = make("h2", "", root.title || root.module_key);
    const descText = {
      taj: "محصولات، مشتریان، فروش و مأموریت‌های روزانه",
      alfa: "سازمان‌ها، فرصت‌ها، تأمین و قراردادها",
      growth: "سلامت، آمادگی جسمانی و توسعه فردی",
      smart: "تحلیل یکپارچه KPI، ریسک‌ها، فرصت‌ها و اولویت‌های سه ماژول اصلی"
    }[root.module_key];
    const desc = make("p", "", root.module_key === "smart" ? descText + " • فقط خواندنی" : descText + " • " + count + " زیرپنل");
    button.append(code, title, desc);
    button.addEventListener("click", () => renderModules(root));
    grid.append(button);
  }
}

function renderModules(root) {
  state.requestId++;
  $("module-panel").classList.remove("hidden");
  $("module-title").textContent = root.title || root.module_key;
  $("module-subtitle").textContent = "زیرپنل را انتخاب کن؛ داده‌ها هنگام ورود دوباره از API خوانده می‌شوند.";
  const content = $("module-content");
  content.replaceChildren();
  const children = state.modules
    .filter(m => m.parent_key === root.module_key && m.is_enabled)
    .sort((a, b) => a.sort_order - b.sort_order);
  if (children.length === 0) {
    openModule(root);
    return;
  }
  for (const module of children) {
    const button = make("button", "module-card");
    button.type = "button";
    const code = make("small", "", module.module_key);
    const title = make("b", "", module.title || module.module_key);
    const wf = state.workflows.find(w => w.module_key === module.module_key);
    const meta = make("small", "module-meta", wf ? "گردش‌کار نسخه " + wf.workflow_version : "گردش‌کار در دسترس نیست");
    button.append(code, title, meta);
    button.addEventListener("click", () => openModule(module));
    content.append(button);
  }
  $("module-panel").scrollIntoView({ behavior: "smooth", block: "start" });
}

function renderReadTable(tableName, result) {
  const card = make("section", "data-table-card");
  const head = make("div", "data-table-head");
  head.append(make("h3", "", tableName));
  if (result.error) {
    head.append(make("span", "data-status status-error", "خطای دسترسی/خواندن"));
    card.append(head, make("p", "message", result.error + (result.code ? " • " + result.code : "")));
    return card;
  }
  const rows = Array.isArray(result.rows) ? result.rows : [];
  const accessCheck = (state.bootstrap?.table_checks || []).find(item => item.table === tableName);
  const status = rows.length === 0
    ? accessCheck?.status === "rls_filtered_empty"
      ? make("span", "data-status status-empty", "بدون ردیف قابل‌دسترسی با RLS")
      : accessCheck?.status === "empty"
        ? make("span", "data-status status-empty", "جدول واقعاً خالی")
        : make("span", "data-status status-empty", "بدون ردیف قابل‌نمایش")
    : accessCheck?.status === "rls_filtered"
      ? make("span", "data-status status-ok", "خواندن موفق؛ بخشی از داده‌ها با RLS محدود است")
      : make("span", "data-status status-ok", "خواندن موفق");
  head.append(status);
  const meta = make("p", "data-meta", "تعداد کل: " + (result.total_count ?? rows.length) + " • دریافت‌شده: " + rows.length + " • زمان: " + new Date().toLocaleString("fa-IR"));
  card.append(head, meta);
  if (!rows.length) {
    card.append(make("p", "empty-state", "در این جدول رکوردی برای نمایش وجود ندارد."));
    return card;
  }
  const keys = [...new Set(rows.flatMap(row => Object.keys(row)))].slice(0, 8);
  const wrap = make("div", "table-scroll");
  const table = make("table", "live-table");
  const thead = document.createElement("thead");
  const trh = document.createElement("tr");
  for (const key of keys) trh.append(make("th", "", key));
  thead.append(trh);
  const tbody = document.createElement("tbody");
  for (const row of rows.slice(0, 20)) {
    const tr = document.createElement("tr");
    for (const key of keys) {
      let value = row[key];
      if (value && typeof value === "object") value = JSON.stringify(value);
      if (typeof value === "string" && value.length > 180) value = value.slice(0, 177) + "…";
      tr.append(make("td", "", value === null || value === undefined ? "—" : String(value)));
    }
    tbody.append(tr);
  }
  table.append(thead, tbody);
  wrap.append(table);
  card.append(wrap);
  if ((result.total_count ?? rows.length) > rows.length) {
    card.append(make("p", "data-meta", "برای جلوگیری از بارگذاری حجیم، فعلاً ۵۰ رکورد اول خوانده شده‌اند."));
  }
  return card;
}

async function openModule(module) {
  const content = $("module-content");
  content.replaceChildren();
  const loading = make("div", "loading", "در حال خواندن جداول منبع با نشست کاربر…");
  content.append(loading);
  $("module-title").textContent = module.title || module.module_key;
  const parent = state.modules.find(m => m.module_key === module.parent_key);
  const backButton = make("button", "ghost", parent ? "بازگشت به زیرپنل‌ها" : "بازگشت به ماژول‌ها");
  backButton.type = "button";
  backButton.addEventListener("click", () => {
    state.requestId++;
    if (parent) renderModules(parent);
    else {
      $("module-panel").classList.add("hidden");
      $("root-grid").scrollIntoView({ behavior: "smooth", block: "start" });
    }
  });
  content.append(backButton);
  const workflow = state.workflows.find(w => w.module_key === module.module_key);
  if (!workflow) {
    content.append(make("p", "message", "برای این زیرپنل Workflow فعال پیدا نشد."));
    return;
  }
  $("module-subtitle").textContent = "Workflow v" + workflow.workflow_version + " • سیاست نوشتن: " + workflow.write_policy + " • فقط خواندن";
  const sourceTables = Array.isArray(workflow.source_tables) ? workflow.source_tables : [];
  if (!sourceTables.length) {
    content.append(make("p", "empty-state", "برای این Workflow جدول منبع ثبت نشده است."));
    return;
  }
  const requestId = ++state.requestId;
  const results = [];
  for (let offset = 0; offset < sourceTables.length; offset += 6) {
    const batch = await Promise.all(sourceTables.slice(offset, offset + 6).map(async table => {
      try {
        const result = await api({ action: "read", module_key: module.module_key, table, limit: 50, offset: 0 });
        return { table, result };
      } catch (error) {
        return { table, result: { error: error.message, code: error.code || "" } };
      }
    }));
    results.push(...batch);
  }
  if (requestId !== state.requestId) return;
  content.replaceChildren(backButton);
  const summary = make("div", "read-summary");
  const okCount = results.filter(x => !x.result.error).length;
  const emptyCount = results.filter(x => !x.result.error && (x.result.total_count ?? 0) === 0).length;
  const errorCount = results.filter(x => x.result.error).length;
  summary.append(
    make("b", "", "نتیجه خواندن زنده"),
    make("span", "", "موفق: " + okCount + " • خالی: " + emptyCount + " • خطا: " + errorCount),
    make("small", "", "زمان دریافت: " + new Date().toLocaleString("fa-IR"))
  );
  content.append(summary);
  for (const item of results) content.append(renderReadTable(item.table, item.result));
  if (errorCount) showMessage("برخی جداول با محدودیت دسترسی یا خطای خواندن مواجه شدند؛ خطاها جداگانه مشخص شده‌اند.");
  else showMessage("");
}

async function loadDashboard() {
  setConnection("در حال بررسی نشست و ساختار");
  showMessage("");
  const result = await api({ action: "bootstrap" });
  if (!Array.isArray(result.modules) || !Array.isArray(result.workflows)) {
    throw new Error("پاسخ bootstrap ناقص است.");
  }
  state.bootstrap = result;
  state.modules = result.modules.filter(m => m.is_enabled);
  state.workflows = result.workflows.filter(w => w.is_enabled);
  const roots = rootModules().map(m => m.module_key);
  const validRoots = roots.length === 4 && EXPECTED_ROOTS.every(k => roots.includes(k));
  if (!validRoots) throw new Error("ساختار ریشه با چهار ماژول TAJ، ALFA، GROWTH و ANALYSIS تطبیق ندارد.");
  renderRoots();
  const checks = result.table_checks || [];
  const knownStatuses = new Set(["ok", "empty", "rls_filtered", "rls_filtered_empty"]);
  const tableErrors = checks.filter(t => !knownStatuses.has(t.status));
  const emptyCount = checks.filter(t => t.status === "empty").length;
  const rlsLimitedCount = checks.filter(t => t.status === "rls_filtered" || t.status === "rls_filtered_empty").length;
  if (result.ready === true && tableErrors.length === 0) {
    setConnection("Bootstrap و بررسی جداول موفق", true);
    showMessage("ساختار معتبر است. جداول خالی: " + emptyCount + " • جداول دارای محدودیت نمای RLS: " + rlsLimitedCount + ". خالی بودن از خطای دسترسی تفکیک شده است.");
  } else {
    setConnection("اتصال برقرار؛ ساختار/دسترسی ناقص", false);
    showMessage("Bootstrap دریافت شد، اما " + (result.validation_errors || []).length + " خطای اعتبارسنجی و " + tableErrors.length + " خطای واقعی جدول وجود دارد. وضعیت هر جدول جداگانه مشخص شده است.");
  }
}

$("login-form").addEventListener("submit", async (event) => {
  event.preventDefault();
  const button = $("login-form").querySelector("button[type=submit]");
  const message = $("login-message");
  const email = $("email").value.trim();
  if (!email) { message.textContent = "ایمیل حساب را وارد کن."; $("email").focus(); return; }
  button.disabled = true;
  button.textContent = "در حال ارسال لینک…";
  message.textContent = "";
  try {
    const { error } = await supabase.auth.signInWithOtp({
      email,
      options: { emailRedirectTo: window.location.origin + "/", shouldCreateUser: false }
    });
    if (error) throw error;
    message.textContent = "لینک ورود به ایمیل ارسال شد. صندوق ورودی و پوشه هرزنامه را بررسی کن؛ لینک فقط برای حساب موجود است.";
  } catch (error) {
    message.textContent = "ارسال لینک ورود ناموفق بود: " + (error.message || "خطای ناشناخته");
    setConnection("ارسال لینک ناموفق");
  } finally {
    button.disabled = false;
    button.innerHTML = 'ارسال لینک ورود <span>←</span>';
  }
});

$("logout").addEventListener("click", async () => {
  await supabase.auth.signOut();
  showLogin();
});
$("back-home").addEventListener("click", () => {
  state.requestId++;
  $("module-panel").classList.add("hidden");
  $("root-grid").scrollIntoView({ behavior: "smooth", block: "start" });
});

supabase.auth.onAuthStateChange((event, session) => {
  if (!session) { showLogin(); return; }
  showApp(session);
});

const { data: initial, error: initialError } = await supabase.auth.getSession();
if (initialError) {
  showLogin();
  showMessage("خواندن نشست ناموفق بود: " + initialError.message);
} else if (initial.session) {
  showApp(initial.session);
  try { await loadDashboard(); }
  catch (error) { showMessage("بارگذاری داشبورد ناموفق بود: " + error.message); setConnection("خطای API / Bootstrap"); }
} else {
  showLogin();
}

if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => navigator.serviceWorker.register("/sw.js").catch(() => {}));
}
