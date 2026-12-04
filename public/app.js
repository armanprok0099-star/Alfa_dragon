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
  $("recovery-view").classList.add("hidden");
  $("login-view").classList.remove("hidden");
  $("app-view").classList.add("hidden");
  $("login-view").classList.remove("hidden");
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

$("forgot-password").addEventListener("click", async () => {
  const email = $("email").value.trim();
  const message = $("login-message");
  if (!email) { message.textContent = "ابتدا ایمیل حساب را وارد کن."; $("email").focus(); return; }
  const button = $("forgot-password");
  button.disabled = true; message.textContent = "در حال ارسال لینک بازیابی…";
  try {
    const { error } = await supabase.auth.resetPasswordForEmail(email, {
      redirectTo: window.location.origin + "/"
    });
    if (error) throw error;
    message.textContent = "اگر این ایمیل در سامانه ثبت شده باشد، لینک بازیابی ارسال می‌شود. صندوق ورودی و پوشه هرزنامه را بررسی کن.";
  } catch (error) {
    message.textContent = "ارسال لینک ناموفق بود: " + (error.message || "خطای ناشناخته");
  } finally { button.disabled = false; }
});

$("recovery-form").addEventListener("submit", async (event) => {
  event.preventDefault();
  const password = $("new-password").value;
  const confirm = $("confirm-password").value;
  const message = $("recovery-message");
  if (password.length < 8) { message.textContent = "رمز باید حداقل ۸ نویسه باشد."; return; }
  if (password !== confirm) { message.textContent = "دو رمز واردشده یکسان نیستند."; return; }
  const button = $("recovery-form").querySelector('button[type="submit"]');
  button.disabled = true; message.textContent = "در حال ذخیره رمز جدید…";
  try {
    const { error } = await supabase.auth.updateUser({ password });
    if (error) throw error;
    message.textContent = "رمز جدید ذخیره شد. اکنون می‌توانی وارد شوی.";
    await supabase.auth.signOut();
    showLogin();
    $("login-message").textContent = "رمز جدید ثبت شد؛ با رمز تازه وارد شو.";
  } catch (error) {
    message.textContent = "ثبت رمز ناموفق بود: " + (error.message || "خطای ناشناخته");
  } finally { button.disabled = false; }
});

$("login-form").addEventListener("submit", async (event) => {
  event.preventDefault();
  const button = $("login-form").querySelector("button[type=submit]");
  const message = $("login-message");
  button.disabled = true; button.textContent = "در حال بررسی…"; message.textContent = "";
  try {
    const { data, error } = await supabase.auth.signInWithPassword({
      email: $("email").value.trim(),
      password: $("password").value
    });
    if (error) throw error;
    showApp(data.session);
    await loadModules();
  } catch (error) {
    message.textContent = "ورود یا دریافت اطلاعات ناموفق بود: " + (error.message || "خطای ناشناخته");
    setConnection("اتصال برقرار نیست");
  } finally {
    button.disabled = false; button.innerHTML = 'ورود امن <span>←</span>';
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
  if (event === "PASSWORD_RECOVERY" && session) {
    $("login-view").classList.add("hidden");
    $("app-view").classList.add("hidden");
    $("recovery-view").classList.remove("hidden");
    setConnection("بازیابی رمز");
    return;
  }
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

if ('serviceWorker' in navigator) {
  window.addEventListener('load', () => navigator.serviceWorker.register('/sw.js').catch(() => {}));
}
