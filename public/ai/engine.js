import { MODULES, OPERATIONS, classifyRequest } from "./operations.js";

const $ = (id) => document.getElementById(id);
const moduleSelect = $("module");
const requestInput = $("request");
const resultInput = $("chatgpt-result");
const fileInput = $("evidence");
const fileInfo = $("file-info");
const promptOutput = $("prompt-output");
const status = $("status");
let selectedFile = null;
let previewUrl = null;
const MAX_LOCAL_PREVIEW_BYTES = 8 * 1024 * 1024;

const moduleNames = {taj:"TAJ",alfa:"ALFA",growth:"GROWTH",smart:"SMART"};
const escapeText = (value) => String(value).replace(/[&<>"']/g, ch => ({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[ch]));

function setStatus(message, kind="info") {
  status.textContent = message;
  status.dataset.kind = kind;
}

function buildPrompt() {
  const moduleKey = moduleSelect.value;
  const request = requestInput.value.trim();
  if (!request) {
    setStatus("ابتدا درخواست را بنویس.", "warning");
    return "";
  }
  const match = classifyRequest(request, moduleKey);
  const operation = match.operation;
  const registry = operation
    ? `${operation.id} — ${operation.title} (${operation.key})`
    : "نامشخص؛ ابتدا ابهام را برطرف کن.";
  const attachment = selectedFile
    ? `کاربر یک فایل را جداگانه و با اقدام دستی خودش به ChatGPT پیوست می‌کند. نام فایل: ${selectedFile.name}؛ نوع: ${selectedFile.type || "نامشخص"}؛ حجم: ${selectedFile.size} بایت. فرض نکن محتوای فایل را دیده‌ای مگر آنکه فایل واقعاً در همین گفت‌وگو پیوست شده باشد.`
    : "هیچ فایل پیوستی وجود ندارد.";
  const prompt = [
    "تو دستیار تحلیل ALFA DRAGON هستی. فقط تحلیل و پیش‌نویس تولید کن؛ هیچ ادعای اتصال به دیتابیس، ثبت، ویرایش یا اجرای عملیات نکن.",
    `ماژول انتخابی: ${moduleNames[moduleKey]}.`,
    `عملیات احتمالی از رجیستری محدود: ${registry}.`,
    "درخواست کاربر:",
    request,
    attachment,
    "قواعد: داده‌ای اختراع نکن؛ موارد نامشخص را سؤال کن؛ خروجی را ساختاریافته و فارسی ارائه بده؛ هر تغییر داده را فقط به‌صورت پیش‌نویس قابل بازبینی پیشنهاد کن؛ حذف و overwrite ممنوع؛ هیچ رمز، توکن یا کلید محرمانه‌ای درخواست نکن.",
    "خروجی را با بخش‌های «برداشت از درخواست»، «اطلاعات استخراج‌شده»، «موارد نامشخص»، «پیش‌نویس پیشنهادی» و «نیاز به تأیید نهایی» تنظیم کن."
  ].join("\n\n");
  promptOutput.value = prompt;
  if (match.status === "needs_clarification") {
    setStatus("نوع عملیات قطعی نیست؛ ChatGPT باید ابتدا ابهام را روشن کند.", "warning");
  } else {
    setStatus("پیش‌نویس درخواست آماده شد. هنوز هیچ عملیاتی اجرا یا ذخیره نشده است.", "success");
  }
  return prompt;
}

$("prepare").addEventListener("click", buildPrompt);
$("copy-prompt").addEventListener("click", async () => {
  if (!promptOutput.value && !buildPrompt()) return;
  try {
    await navigator.clipboard.writeText(promptOutput.value);
    setStatus("متن درخواست کپی شد. آن را خودت در ChatGPT وارد کن.", "success");
  } catch {
    promptOutput.focus(); promptOutput.select();
    setStatus("کپی خودکار در این مرورگر در دسترس نیست؛ متن انتخاب شد.", "warning");
  }
});
$("open-chatgpt").addEventListener("click", () => {
  if (!promptOutput.value && !buildPrompt()) return;
  window.open("https://chatgpt.com/", "_blank", "noopener,noreferrer");
  setStatus("ChatGPT باز شد؛ متن را دستی وارد و در صورت نیاز فایل را جداگانه پیوست کن.", "info");
});
fileInput.addEventListener("change", () => {
  selectedFile = fileInput.files?.[0] || null;
  if (previewUrl) URL.revokeObjectURL(previewUrl);
  previewUrl = null;
  $("image-preview").hidden = true;
  $("image-preview").removeAttribute("src");
  if (!selectedFile) { fileInfo.textContent = "فایلی انتخاب نشده است."; return; }
  const size = (selectedFile.size / 1024 / 1024).toFixed(2);
  fileInfo.textContent = `${selectedFile.name} — ${size} MB. فایل فقط در همین مرورگر انتخاب شده؛ هنوز جایی ارسال نشده است.`;
  if (selectedFile.type.startsWith("image/") && selectedFile.size <= MAX_LOCAL_PREVIEW_BYTES) {
    previewUrl = URL.createObjectURL(selectedFile);
    $("image-preview").src = previewUrl;
    $("image-preview").hidden = false;
  } else if (selectedFile.type.startsWith("image/")) {
    fileInfo.textContent += " پیش‌نمایش محلی به‌دلیل حجم بیش از ۸ مگابایت غیرفعال است؛ برای تحلیل، فایل را در صورت تمایل دستی به ChatGPT پیوست کن.";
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
$("save-response").addEventListener("click", () => {
  const value = resultInput.value.trim();
  if (!value) { setStatus("پاسخ ChatGPT را وارد کن.", "warning"); return; }
  $("response-preview").textContent = value;
  $("response-preview").hidden = false;
  setStatus("پاسخ فقط در همین صفحه نمایش داده شد؛ هیچ داده‌ای ذخیره یا به عملیات تبدیل نشد.", "success");
});
$("clear-all").addEventListener("click", () => {
  requestInput.value = "";
  resultInput.value = "";
  promptOutput.value = "";
  $("response-preview").textContent = "";
  $("response-preview").hidden = true;
  $("clear-file").click();
  setStatus("محتوای موقت صفحه پاک شد.", "info");
});

$("operation-list").innerHTML = OPERATIONS.map(op =>
  `<li><strong>${escapeText(op.id)} · ${escapeText(op.title)}</strong><small>${escapeText(op.modules.join(" / "))} · ${op.mode === "read" ? "خواندنی" : "پیش‌نویس"}</small></li>`
).join("");

if (!MODULES.includes(moduleSelect.value)) moduleSelect.value = "taj";
setStatus("موتور سبک آماده است. پردازش مدل زبانی روی دستگاه اجرا نمی‌شود.");
