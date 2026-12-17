import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0/+esm";

const SUPABASE_URL = "https://lfzpyxfpktkpoemsivyj.supabase.co";
const SUPABASE_PUBLISHABLE_KEY = "sb_publishable_Fp0EjfWghuJWp9S_kbBrIA_czJOMBHZ";
const CHAT_FUNCTION_URL = SUPABASE_URL + "/functions/v1/alfa-dragon-chat";
const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, {
  auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true },
});

const $ = (id) => document.getElementById(id);
const state = { session: null, messages: [], pending: null, busy: false };

function setStatus(text, kind = "") {
  const el = $("chat-status");
  el.textContent = text;
  el.className = "status-pill" + (kind ? " " + kind : "");
}
function addMessage(role, content) {
  const article = document.createElement("article");
  article.className = "message " + role;
  const label = document.createElement("div");
  label.className = "message-label";
  label.textContent = role === "user" ? "شما" : "ALFA DRAGON";
  const body = document.createElement("div");
  body.className = "message-body";
  body.textContent = content;
  article.append(label, body);
  $("chat-messages").append(article);
  $("chat-messages").scrollTop = $("chat-messages").scrollHeight;
}
function setComposerEnabled(enabled) {
  $("chat-input").disabled = !enabled || state.busy;
  $("send-button").disabled = !enabled || state.busy;
}
async function getToken() {
  const { data, error } = await supabase.auth.getSession();
  if (error) throw error;
  const token = data.session?.access_token;
  if (!token) throw new Error("نشست معتبر پیدا نشد.");
  return token;
}
async function request(payload) {
  const token = await getToken();
  const response = await fetch(CHAT_FUNCTION_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "apikey": SUPABASE_PUBLISHABLE_KEY,
      "Authorization": "Bearer " + token,
    },
    body: JSON.stringify(payload),
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(data.message || data.error || "ارتباط با چت ناموفق بود.");
  return data;
}
function addPreviewField(grid, label, value) {
  const item = document.createElement("div");
  item.className = "preview-item";
  const small = document.createElement("small");
  small.textContent = label;
  const strong = document.createElement("b");
  strong.textContent = value === null || value === undefined || value === "" ? "—" : String(value);
  item.append(small, strong);
  grid.append(item);
}
function renderPendingPreview(pending) {
  state.pending = pending;
  const section = $("pending-preview");
  section.replaceChildren();
  if (!pending?.draft || !pending?.preview_token) {
    section.classList.add("hidden");
    return;
  }
  const draft = pending.draft;
  const cafe = draft.cafe || {};
  const contact = draft.contact || {};
  const visit = draft.visit || {};
  const territory = draft.territory || {};
  const heading = document.createElement("h3");
  heading.textContent = "پیش‌نمایش گزارش ویزیت — هنوز ثبت نشده";
  const grid = document.createElement("div");
  grid.className = "preview-grid";
  addPreviewField(grid, "نام کافه", cafe.name);
  addPreviewField(grid, "نوع ویزیت", visit.visit_type === "new" ? "مشتری جدید" : "مشتری قبلی");
  addPreviewField(grid, "منطقه", territory.name || draft.territory_id);
  addPreviewField(grid, "محله", cafe.neighborhood);
  addPreviewField(grid, "نشانی", cafe.address);
  addPreviewField(grid, "تلفن", contact.phone || cafe.phone);
  addPreviewField(grid, "مخاطب", contact.full_name);
  addPreviewField(grid, "سمت مخاطب", contact.role_title);
  addPreviewField(grid, "مصرف ماهانه (کیلو)", cafe.monthly_consumption_kg);
  addPreviewField(grid, "تأمین‌کننده فعلی", cafe.current_supplier);
  addPreviewField(grid, "نیاز / لاین محصول", cafe.needs_summary);
  addPreviewField(grid, "وضعیت همکاری", visit.cooperation_status);
  addPreviewField(grid, "به‌روزرسانی پروفایل مشتری", draft.update_profile ? "بله" : "خیر");
  addPreviewField(grid, "مرز شمالی", territory.north_boundary);
  addPreviewField(grid, "مرز جنوبی", territory.south_boundary);
  addPreviewField(grid, "مرز شرقی", territory.east_boundary);
  addPreviewField(grid, "مرز غربی", territory.west_boundary);
  addPreviewField(grid, "شرح بازدید", visit.report_text);
  addPreviewField(grid, "زمان پیگیری", draft.followup?.due_at || visit.follow_up_at);
  addPreviewField(grid, "عنوان پیگیری", draft.followup?.title);
  addPreviewField(grid, "جزئیات پیگیری", draft.followup?.details);
  const warning = document.createElement("div");
  warning.className = "preview-warning";
  warning.textContent = "با زدن دکمه زیر، همین پیش‌نویس برای ثبت به CRM ارسال می‌شود. تا قبل از این کلیک، هیچ رکوردی در دیتابیس ایجاد یا تغییر نمی‌کند.";
  const actions = document.createElement("div");
  actions.className = "preview-actions";
  const expiry = document.createElement("span");
  expiry.className = "preview-warning";
  expiry.textContent = "اعتبار پیش‌نمایش: ۱۰ دقیقه";
  const button = document.createElement("button");
  button.type = "button";
  button.className = "confirm-button";
  button.textContent = "تأیید نهایی و ثبت گزارش";
  button.addEventListener("click", confirmPending);
  actions.append(expiry, button);
  section.append(heading, grid, warning, actions);
  section.classList.remove("hidden");
}
async function confirmPending(event) {
  if (!state.pending || state.busy) return;
  const button = event.currentTarget;
  button.disabled = true;
  button.textContent = "در حال ثبت و بازخوانی…";
  state.busy = true;
  setComposerEnabled(false);
  setStatus("در حال ثبت نهایی…");
  try {
    const result = await request({
      action: "confirm_crm_visit",
      confirm_final_write: true,
      draft: state.pending.draft,
      preview_token: state.pending.preview_token,
    });
    if (result.saved && result.verified) {
      const name = result.cafe?.name || state.pending.draft.cafe?.name || "مشتری";
      addMessage("assistant", "گزارش ویزیت «" + name + "» ثبت شد و با خواندن تازه از دیتابیس تأیید شد. شناسه گزارش: " + (result.result?.visit_report_id || "—"));
    } else if (result.saved) {
      addMessage("assistant", "عملیات ثبت پاسخ موفق داد، اما بازخوانی تأییدی کامل نشد. وضعیت را ذخیره‌شده و تأییدنشده در نظر بگیر؛ دوباره ثبت نکن.");
    } else {
      throw new Error("نتیجه ثبت تأیید نشد.");
    }
    state.pending = null;
    $("pending-preview").classList.add("hidden");
    setStatus("ثبت انجام شد", "ok");
  } catch (error) {
    button.disabled = true;
    button.textContent = "ثبت مجدد متوقف شد";
    state.pending = null;
    $("pending-preview").classList.add("hidden");
    addMessage("assistant", "پاسخ ثبت قطعی دریافت نشد: " + error.message + " برای جلوگیری از ثبت تکراری، این پیش‌نمایش دوباره قابل ارسال نیست. ابتدا تاریخچه CRM را تازه‌خوانی کن؛ اگر گزارشی ثبت نشده بود، پیش‌نمایش جدید بساز.");
    setStatus("نیازمند بررسی تاریخچه", "error");
  } finally {
    state.busy = false;
    setComposerEnabled(Boolean(state.session));
  }
}
async function sendMessage(event) {
  event?.preventDefault();
  if (state.busy || !state.session) return;
  const input = $("chat-input");
  const text = input.value.trim();
  if (!text) return;
  input.value = "";
  state.pending = null;
  $("pending-preview").classList.add("hidden");
  state.messages.push({ role: "user", content: text });
  addMessage("user", text);
  state.busy = true;
  setComposerEnabled(true);
  setStatus("در حال بررسی و پاسخ…");
  try {
    const result = await request({ messages: state.messages.slice(-24) });
    const reply = typeof result.reply === "string" && result.reply.trim() ? result.reply : "پاسخ متنی دریافت نشد.";
    state.messages.push({ role: "assistant", content: reply });
    addMessage("assistant", reply);
    if (result.pending_confirmation) renderPendingPreview(result.pending_confirmation);
    setStatus(result.pending_confirmation ? "پیش‌نمایش آماده؛ منتظر تأیید" : "متصل و احراز هویت‌شده", "ok");
  } catch (error) {
    addMessage("assistant", "خطا: " + error.message);
    setStatus("خطای ارتباط", "error");
  } finally {
    state.busy = false;
    setComposerEnabled(Boolean(state.session));
    input.focus();
  }
}
$("chat-form").addEventListener("submit", sendMessage);
$("chat-input").addEventListener("keydown", (event) => {
  if (event.key === "Enter" && !event.shiftKey) {
    event.preventDefault();
    sendMessage(event);
  }
});

function showSignedOut() {
  state.session = null;
  setComposerEnabled(false);
  setStatus("ابتدا وارد داشبورد شو", "error");
  addMessage("assistant", "برای استفاده از چت، ابتدا از صفحه داشبورد با حساب موجود وارد شو؛ سپس دوباره چت را باز کن.");
}
supabase.auth.onAuthStateChange((_event, session) => {
  if (session) {
    state.session = session;
    setStatus("نشست احراز هویت‌شده", "ok");
    setComposerEnabled(true);
  } else {
    showSignedOut();
  }
});
const { data: initial, error } = await supabase.auth.getSession();
if (error || !initial.session) {
  showSignedOut();
} else {
  state.session = initial.session;
  setStatus("نشست احراز هویت‌شده", "ok");
  setComposerEnabled(true);
}
if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => navigator.serviceWorker.register("/sw.js").catch(() => {}));
}
