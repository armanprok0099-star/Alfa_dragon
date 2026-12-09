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
    err.details = data;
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


function addField(parent, labelText, name, type = "text", required = false, options = null) {
  const wrap = make("label", "crm-field");
  wrap.append(make("span", "", labelText));
  let input;
  if (type === "select") {
    input = document.createElement("select");
    input.append(new Option("انتخاب کن", ""));
    for (const option of (options || [])) input.append(new Option(option.label, option.value));
  } else if (type === "textarea") {
    input = document.createElement("textarea");
    input.rows = 3;
  } else {
    input = document.createElement("input");
    input.type = type;
  }
  input.name = name;
  input.required = required;
  wrap.append(input);
  parent.append(wrap);
  return input;
}

function createCrmWorkspace(content, module, results) {
  const tables = Object.fromEntries(results.map(x => [x.table, x.result.rows || []]));
  const orgIds = [...new Set([...cafes, ...territories].map(row => row.organization_id).filter(Boolean))];
  const orgs = orgIds.map(id => ({ id, name: "سازمان " + id.slice(0, 8) }));
  const cafes = tables.cafes || [];
  const territories = tables.territories || [];
  const contacts = tables.customer_contacts || [];
  if (!orgs.length) {
    content.append(make("section", "workflow-box", "برای حساب فعلی سازمان قابل‌دسترسی پیدا نشد؛ ثبت CRM تا زمان تأیید دسترسی سازمان فعال نمی‌شود."));
    return;
  }
  const section = make("section", "crm-workspace");
  section.append(make("div", "card-kicker", "TAJ CRM • CONTROLLED ENTRY"));
  section.append(make("h3", "", "ثبت گزارش بازدید"));
  section.append(make("p", "muted", "ابتدا سازمان و محدوده را انتخاب کن. اطلاعات مشتری قبلی فقط با انتخاب صریح ویرایش می‌شود؛ پیش‌فرض، عدم تغییر پرونده قبلی است."));
  const form = document.createElement("form");
  form.className = "crm-form";
  const org = addField(form, "سازمان", "organization_id", "select", true, orgs.map(x => ({value:x.id,label:x.name || x.title || x.id})));
  const territoryOptions = territories.map(x => ({value:x.id,label:x.name || x.id}));
  const territory = addField(form, "محدوده", "territory_id", "select", true, territoryOptions);
  const cafeMode = addField(form, "نوع مشتری", "customer_mode", "select", true, [
    {value:"new",label:"مشتری جدید"},{value:"existing",label:"مشتری قبلی"}
  ]);
  const existingCafe = addField(form, "مشتری قبلی", "cafe_id", "select", false, []);
  const existingContact = addField(form, "مخاطب ثبت‌شده (اختیاری)", "existing_contact_id", "select", false, []);
  const name = addField(form, "نام کافه", "cafe_name", "text", true);
  const address = addField(form, "نشانی", "cafe_address");
  const phone = addField(form, "تلفن", "cafe_phone", "tel");
  const consumption = addField(form, "مصرف ماهانه (کیلوگرم)", "monthly_consumption_kg", "number");
  consumption.min = "0";
  consumption.step = "0.1";
  const supplier = addField(form, "تأمین‌کننده فعلی", "current_supplier");
  const needs = addField(form, "نیاز و محصول موردنظر", "needs_summary", "textarea");
  const contactName = addField(form, "نام مدیر / مخاطب", "contact_name");
  const contactPhone = addField(form, "تلفن مخاطب", "contact_phone", "tel");
  const contactRole = addField(form, "سمت مخاطب", "contact_role");
  const report = addField(form, "شرح کامل بازدید و نتیجه", "report_text", "textarea", true);
  const status = addField(form, "وضعیت همکاری", "cooperation_status", "select", true, [
    {value:"negotiation",label:"در حال مذاکره"},{value:"near_purchase",label:"نزدیک به خرید"},
    {value:"active",label:"مشتری فعال"},{value:"temporarily_paused",label:"متوقف موقت"},{value:"unsuccessful",label:"ناموفق"}
  ]);
  const followupDate = addField(form, "زمان پیگیری (اختیاری)", "followup_at", "datetime-local");
  const followupTitle = addField(form, "عنوان پیگیری", "followup_title");
  const followupDetails = addField(form, "جزئیات پیگیری", "followup_details", "textarea");
  const updateProfileWrap = make("label", "crm-check");
  const updateProfile = document.createElement("input");
  updateProfile.type = "checkbox";
  updateProfile.name = "update_profile";
  updateProfileWrap.append(updateProfile, make("span", "", "در صورت انتخاب مشتری قبلی، تغییرات اطلاعات پرونده نیز ذخیره شود."));
  form.append(updateProfileWrap);
  const territoryDetails = make("div", "crm-territory hidden");
  territoryDetails.append(make("b", "", "تعریف محدوده جدید"));
  const territoryName = addField(territoryDetails, "نام محدوده جدید", "territory_name");
  const north = addField(territoryDetails, "مرز شمالی", "north_boundary");
  const south = addField(territoryDetails, "مرز جنوبی", "south_boundary");
  const east = addField(territoryDetails, "مرز شرقی", "east_boundary");
  const west = addField(territoryDetails, "مرز غربی", "west_boundary");
  const newTerritoryButton = make("button", "ghost", "تعریف محدوده جدید");
  newTerritoryButton.type = "button";
  newTerritoryButton.addEventListener("click", () => {
    territory.value = "__new__";
    territoryDetails.classList.remove("hidden");
    territoryName.required = true;
  });
  territory.addEventListener("change", () => {
    if (territory.value !== "__new__") {
      territoryDetails.classList.add("hidden");
      territoryName.required = false;
    }
  });
  territory.append(new Option("＋ تعریف محدوده جدید", "__new__"));
  form.append(newTerritoryButton, territoryDetails);
  const refreshCafes = () => {
    const orgId = org.value;
    const filtered = cafes.filter(c => c.organization_id === orgId);
    existingCafe.replaceChildren(new Option("انتخاب مشتری قبلی", ""));
    for (const c of filtered) existingCafe.append(new Option((c.name || "بدون نام") + (c.address ? " — " + c.address : ""), c.id));
    const scopedTerritories = territories.filter(t => t.organization_id === orgId);
    const selectedTerritory = territory.value;
    territory.replaceChildren(new Option("انتخاب محدوده", ""));
    for (const t of scopedTerritories) territory.append(new Option(t.name || t.id, t.id));
    territory.append(new Option("＋ تعریف محدوده جدید", "__new__"));
    if (scopedTerritories.some(t => t.id === selectedTerritory)) territory.value = selectedTerritory;
  };
  org.addEventListener("change", refreshCafes);
  cafeMode.addEventListener("change", () => {
    const isExisting = cafeMode.value === "existing";
    existingCafe.closest("label").classList.toggle("hidden", !isExisting);
    existingContact.closest("label").classList.toggle("hidden", !isExisting);
    name.readOnly = isExisting;
    if (!isExisting) { existingCafe.value = ""; existingContact.value = ""; }
  });
  existingCafe.addEventListener("change", () => {
    const c = cafes.find(x => x.id === existingCafe.value);
    if (!c) return;
    name.value = c.name || "";
    address.value = c.address || "";
    phone.value = c.phone || "";
    consumption.value = c.monthly_consumption_kg ?? "";
    supplier.value = c.current_supplier || "";
    needs.value = c.needs_summary || "";
    territory.value = c.territory_id || "";
    const cafeContacts = contacts.filter(x => x.cafe_id === c.id);
    existingContact.replaceChildren(new Option("مخاطب جدید / انتخاب نکن", ""));
    for (const person of cafeContacts) existingContact.append(new Option(person.full_name + (person.phone ? " — " + person.phone : ""), person.id));
  });
  existingContact.addEventListener("change", () => {
    const person = contacts.find(x => x.id === existingContact.value);
    if (!person) return;
    contactName.value = person.full_name || "";
    contactPhone.value = person.phone || "";
    contactRole.value = person.role_title || "";
  });
  cafeMode.value = "new";
  existingCafe.closest("label").classList.add("hidden");
  existingContact.closest("label").classList.add("hidden");
  name.readOnly = false;
  const draftBox = make("div", "crm-review hidden");
  const reviewText = make("pre", "", "");
  const confirm = make("button", "primary", "تأیید نهایی و ثبت در پایگاه داده");
  confirm.type = "button";
  confirm.disabled = true;
  const submit = make("button", "ghost", "بازبینی اطلاعات");
  submit.type = "submit";
  const formMessage = make("p", "message", "");
  form.append(submit, formMessage, draftBox);
  draftBox.append(make("h4", "", "پیش‌نمایش قبل از ثبت"), reviewText, confirm);
  let pending = null;
  form.addEventListener("submit", event => {
    event.preventDefault();
    if (!form.reportValidity()) return;
    const fd = new FormData(form);
    const orgId = String(fd.get("organization_id") || "");
    const cafeId = cafeMode.value === "existing" ? String(fd.get("cafe_id") || "") : "";
    if (cafeMode.value === "existing" && !cafeId) { formMessage.textContent = "یک مشتری قبلی انتخاب کن."; return; }
    if (territory.value === "__new__" && !String(fd.get("territory_name") || "").trim()) { formMessage.textContent = "نام محدوده جدید لازم است."; return; }
    const toIso = value => value ? new Date(value).toISOString() : null;
    pending = {
      action:"crm_commit", module_key:"taj.crm", confirm_final_write:true,
      organization_id:orgId, operation_id:crypto.randomUUID(),
      territory_id:territory.value && territory.value !== "__new__" ? territory.value : null,
      territory:territory.value === "__new__" ? {
        name:String(fd.get("territory_name") || "").trim(),
        north_boundary:String(fd.get("north_boundary") || "").trim(),
        south_boundary:String(fd.get("south_boundary") || "").trim(),
        east_boundary:String(fd.get("east_boundary") || "").trim(),
        west_boundary:String(fd.get("west_boundary") || "").trim()
      } : {},
      cafe_id:cafeId || null,
      cafe:{
        name:String(fd.get("cafe_name") || "").trim(),
        address:String(fd.get("cafe_address") || "").trim(),
        phone:String(fd.get("cafe_phone") || "").trim(),
        monthly_consumption_kg:String(fd.get("monthly_consumption_kg") || "").trim(),
        current_supplier:String(fd.get("current_supplier") || "").trim(),
        needs_summary:String(fd.get("needs_summary") || "").trim()
      },
      contact:String(fd.get("contact_name") || "").trim() ? {
        full_name:String(fd.get("contact_name") || "").trim(),
        phone:String(fd.get("contact_phone") || "").trim(),
        role_title:String(fd.get("contact_role") || "").trim(),
        contact_role:"purchasing"
      } : null,
      contact_id:existingContact.value || null,
      update_profile:updateProfile.checked,
      visit:{
        visit_type:cafeId ? "existing" : "new",
        report_text:String(fd.get("report_text") || "").trim(),
        cooperation_status:String(fd.get("cooperation_status") || "negotiation"),
        follow_up_at:toIso(String(fd.get("followup_at") || ""))
      },
      followup:String(fd.get("followup_at") || "") ? {
        due_at:toIso(String(fd.get("follow_up_at") || "")),
        title:String(fd.get("followup_title") || "").trim() || "پیگیری مشتری",
        details:String(fd.get("followup_details") || "").trim()
      } : null,
      events:[{stage_key:"confirm",event_type:"crm_visit_committed",result_status:"succeeded",payload:{source:"dashboard"}}]
    };
    const summary = [
      "سازمان: " + (orgs.find(x=>x.id===orgId)?.name || orgId),
      "نوع پرونده: " + (cafeId ? "مشتری قبلی" : "مشتری جدید"),
      "مشتری: " + pending.cafe.name,
      "محدوده: " + (territory.value === "__new__" ? pending.territory.name : (territories.find(x=>x.id===territory.value)?.name || "انتخاب‌شده")),
      "گزارش: " + pending.visit.report_text,
      "تغییر پروفایل قبلی: " + (updateProfile.checked ? "بله" : "خیر"),
      "ثبت گزارش نهایی و هر پیگیری واردشده"
    ].join("\n");
    reviewText.textContent = summary;
    draftBox.classList.remove("hidden");
    confirm.disabled = false;
    formMessage.textContent = "این پیش‌نمایش هنوز ذخیره نشده است.";
  });
  confirm.addEventListener("click", async () => {
    if (!pending || confirm.disabled) return;
    const payload = pending;
    pending = null;
    confirm.disabled = true;
    submit.disabled = true;
    formMessage.textContent = "در حال ثبت با JWT کاربر و RLS…";
    try {
      const result = await api(payload);
      const cafeId = result.data?.cafe_id;
      const visitId = result.data?.visit_report_id;
      if (!cafeId || !visitId) throw new Error("API درخواست را پذیرفت اما شناسه رکوردها برنگشت؛ نتیجه نیازمند بررسی است.");
      const [cafeCheck, visitCheck] = await Promise.all([
        api({action:"read",module_key:"taj.crm",table:"cafes",filters:{id:cafeId},limit:1}),
        api({action:"read",module_key:"taj.crm",table:"visit_reports",filters:{id:visitId},limit:1})
      ]);
      if (!cafeCheck.rows?.length || !visitCheck.rows?.length) throw new Error("پاسخ ثبت دریافت شد اما بازخوانی هر دو رکورد تأیید نشد.");
      await openModule(module);
      showMessage("CRM: ثبت نهایی و بازخوانی مجدد پرونده و گزارش با موفقیت تأیید شد.");
    } catch (error) {
      if (error.code === "CAFE_MATCH_REQUIRES_SELECTION" && Array.isArray(error.details?.candidates)) {
        pending = payload;
        const candidates = error.details.candidates;
        const chooser = make("section", "crm-review");
        chooser.append(make("h4", "", "احتمال ثبت تکراری؛ مشتری موجود را انتخاب کن"));
        const select = document.createElement("select");
        select.append(new Option("انتخاب مشتری موجود", ""));
        for (const candidate of candidates) {
          select.append(new Option(
            (candidate.cafe_name || "بدون نام") + (candidate.address ? " — " + candidate.address : "") + (candidate.phone ? " — " + candidate.phone : ""),
            candidate.cafe_id
          ));
        }
        const continueButton = make("button", "ghost", "بازبینی دوباره با مشتری انتخاب‌شده");
        continueButton.type = "button";
        continueButton.disabled = true;
        select.addEventListener("change", () => { continueButton.disabled = !select.value; });
        continueButton.addEventListener("click", () => {
          const selected = candidates.find(x => x.cafe_id === select.value);
          if (!selected) return;
          pending.cafe_id = selected.cafe_id;
          pending.cafe.name = selected.cafe_name || pending.cafe.name;
          pending.visit.visit_type = "existing";
          pending.contact_id = null;
          pending.update_profile = false;
          reviewText.textContent += "\n\nمشتری موجود انتخاب‌شده: " + pending.cafe.name + "\nشناسه: " + selected.cafe_id + "\nاطلاعات پروفایل تغییر نمی‌کند.";
          chooser.remove();
          draftBox.classList.remove("hidden");
          pending.confirm_final_write = true;
          pending.operation_id = crypto.randomUUID();
          confirm.disabled = false;
          formMessage.textContent = "مشتری موجود انتخاب شد؛ پیش‌نمایش را دوباره بررسی و تأیید نهایی کن.";
          submit.disabled = false;
        });
        chooser.append(select, continueButton);
        draftBox.append(chooser);
        formMessage.textContent = "هیچ رکوردی در این مرحله ثبت نشد. برای جلوگیری از مشتری تکراری، یک مورد موجود را انتخاب کن یا از ادامه صرف‌نظر کن.";
        submit.disabled = false;
        return;
      }
      formMessage.textContent = "نتیجه درخواست قطعی نیست: " + error.message + "؛ برای جلوگیری از ثبت تکراری، دوباره ارسال نکن. ابتدا فهرست را بازخوانی و وضعیت مشتری را بررسی کن.";
      showMessage("وضعیت ثبت CRM نیازمند بررسی مجدد است؛ درخواست را تکرار نکن.");
      await openModule(module).catch(() => {});
      showMessage("نتیجه ثبت CRM قطعی نیست؛ درخواست را تکرار نکن و ابتدا رکوردهای تازه‌خوانده‌شده را بررسی کن.");
    }
  });
  section.append(form);
  content.append(section);
  refreshCafes();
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
  if (module.module_key === "taj.crm" && results.every(x => !x.result.error)) createCrmWorkspace(content, module, results);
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

let authLoadInProgress = false;
supabase.auth.onAuthStateChange((event, session) => {
  if (!session) { showLogin(); return; }
  showApp(session);
  if (event === "SIGNED_IN" && !authLoadInProgress) {
    authLoadInProgress = true;
    queueMicrotask(() => loadDashboard().catch(error => {
      showMessage("بارگذاری داشبورد ناموفق بود: " + error.message);
      setConnection("خطای API / Bootstrap");
    }).finally(() => { authLoadInProgress = false; }));
  }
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
