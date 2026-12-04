import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0/+esm";

const SUPABASE_URL = "https://lfzpyxfpktkpoemsivyj.supabase.co";
const SUPABASE_PUBLISHABLE_KEY = "sb_publishable_Fp0EjfWghuJWp9S_kbBrIA_czJOMBHZ";
const API_FUNCTION = "alfa-dragon-api";
const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, {
  auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true }
});

const $ = (id) => document.getElementById(id);
const state = { modules: [], session: null };
const roots = [
  { key: "taj", code: "TAJ", title: "تاج", description: "محصولات، مشتریان، فروش و مأموریت‌های روزانه" },
  { key: "alfa", code: "ALFA", title: "ALFA", description: "سازمان‌ها، فرصت‌ها، تأمین، پیشنهاد و پیگیری" },
  { key: "growth", code: "GROWTH", title: "رشد", description: "سلامت، آمادگی جسمانی، نظم، مالی و یادگیری" }
];

function setConnection(label, ok = false) {
  $("connection").lastChild.textContent = " " + label;
  $("connection").querySelector("i").style.background = ok ? "#65b88b" : "#b58b52";
}
function showMessage(message) { $("global-message").textContent = message || ""; }
function safeText(value) { return typeof value === "string" ? value : ""; }

async function api(body) {
  const { data: sessionData } = await supabase.auth.getSession();
  const token = sessionData.session?.access_token;
  if (!token) throw new Error("برای ادامه باید وارد حساب شوید.");
  const { data, error } = await supabase.functions.invoke(API_FUNCTION, { body });
  if (error) throw new Error(error.message || "خطا در ارتباط با API");
  if (data?.error) throw new Error(data.error);
  return data;
}

function showApp(session) {
  state.session = session;
  $("login-view").classList.add("hidden");
  $("app-view").classList.remove("hidden");
  $("logout").classList.remove("hidden");
  $("user-label").textContent = session.user?.email || "کاربر تأییدشده";
  setConnection("احراز هویت شد", true);
}
function showLogin() {
  state.session = null;
  $("login-view").classList.remove("hidden");
  $("app-view").classList.add("hidden");
  $("logout").classList.add("hidden");
  setConnection("در انتظار ورود");
}

function renderRoots() {
  const grid = $("root-grid");
  grid.replaceChildren();
  for (const root of roots) {
    const count = state.modules.filter(m => m.parent_key === root.key).length;
    const button = document.createElement("button");
    button.type = "button";
    button.className = "root-card";
    const code = document.createElement("span"); code.className = "code"; code.textContent = root.code;
    const title = document.createElement("h2"); title.textContent = root.title;
    const desc = document.createElement("p"); desc.textContent = root.description + " • " + count + " ماژول";
    button.append(code, title, desc);
    button.addEventListener("click", () => renderModules(root));
    grid.append(button);
  }
}

function renderModules(root) {
  $("module-panel").classList.remove("hidden");
  $("module-title").textContent = root.title;
  $("module-subtitle").textContent = "ماژول موردنظر را انتخاب کن.";
  const content = $("module-content");
  content.replaceChildren();
  const children = state.modules.filter(m => m.parent_key === root.key);
  for (const module of children) {
    const button = document.createElement("button");
    button.type = "button"; button.className = "module-card";
    const code = document.createElement("small"); code.textContent = module.module_key;
    const title = document.createElement("b"); title.textContent = safeText(module.title) || module.module_key;
    button.append(code, title);
    button.addEventListener("click", () => openModule(module));
    content.append(button);
  }
  $("module-panel").scrollIntoView({ behavior: "smooth", block: "start" });
}

async function openModule(module) {
  const content = $("module-content");
  content.replaceChildren();
  const loading = document.createElement("div"); loading.className = "loading"; loading.textContent = "در حال دریافت گردش‌کار از Supabase…"; content.append(loading);
  $("module-title").textContent = safeText(module.title) || module.module_key;
  $("module-subtitle").textContent = module.module_key;
  try {
    const result = await api({ action: "workflow", module_key: module.module_key });
    content.replaceChildren();
    const box = document.createElement("div"); box.className = "workflow-box";
    const heading = document.createElement("h3"); heading.textContent = "گردش‌کار ثبت‌شده";
    const pre = document.createElement("pre");
    pre.textContent = JSON.stringify(result.workflow, null, 2);
    box.append(heading, pre); content.append(box);
  } catch (error) {
    content.replaceChildren();
    const message = document.createElement("p"); message.className = "message"; message.textContent = "دریافت گردش‌کار ناموفق بود: " + error.message;
    content.append(message);
  }
}

async function loadModules() {
  setConnection("در حال اتصال به Supabase");
  const result = await api({ action: "modules" });
  if (!Array.isArray(result.modules)) throw new Error("ساختار فهرست ماژول‌ها معتبر نیست.");
  state.modules = result.modules;
  renderRoots();
  setConnection("اتصال زنده برقرار", true);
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
      options: {
        emailRedirectTo: window.location.origin + "/",
        shouldCreateUser: false
      }
    });
    if (error) throw error;
    message.textContent = "لینک ورود به ایمیل ارسال شد. صندوق ورودی و پوشه هرزنامه را بررسی کن؛ لینک فقط برای ورود به حساب موجود است.";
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
  $("module-panel").classList.add("hidden");
  $("root-grid").scrollIntoView({ behavior: "smooth", block: "start" });
});

supabase.auth.onAuthStateChange((event, session) => {
  if (!session) { showLogin(); return; }
  showApp(session);
});

const { data: initial } = await supabase.auth.getSession();
if (initial.session) {
  showApp(initial.session);
  try { await loadModules(); } catch (error) { showMessage("اتصال به API: " + error.message); setConnection("خطای API"); }
} else {
  showLogin();
}

if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => navigator.serviceWorker.register("/sw.js").catch(() => {}));
}
