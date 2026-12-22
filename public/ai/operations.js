export const MODULES = Object.freeze(["taj", "alfa", "growth", "smart"]);

const op = (id, root, module_key, key, title, mode, tables = []) =>
  Object.freeze({ id, root, module_key, key, title, mode, tables: Object.freeze(tables) });

export const OPERATIONS = Object.freeze([
  // TAJ — 12 bounded operations
  op("TAJ-01","taj","taj.crm","cafe_search","جست‌وجوی کافه و مشتری","read",["cafes"]),
  op("TAJ-02","taj","taj.crm","customer_contacts","مشاهده مخاطبان و اطلاعات تماس","read",["customer_contacts"]),
  op("TAJ-03","taj","taj.crm","visit_history","تاریخچه بازدید مشتری","read",["visit_reports"]),
  op("TAJ-04","taj","taj.crm","visit_report_draft","ساخت پیش‌نویس گزارش بازدید","draft"),
  op("TAJ-05","taj","taj.crm","visit_commit_preview","آماده‌سازی ثبت بازدید برای تأیید","draft"),
  op("TAJ-06","taj","taj.crm","followup_list","فهرست پیگیری‌های مشتریان","read",["customer_followups"]),
  op("TAJ-07","taj","taj.products","product_catalog","جست‌وجوی محصولات و ترکیب‌ها","read",["products"]),
  op("TAJ-08","taj","taj.products","price_history","تاریخچه قیمت محصولات","read",["product_price_versions"]),
  op("TAJ-09","taj","taj.sales","invoice_lookup","فاکتورها و سفارش‌های فروش","read",["invoices","invoice_items"]),
  op("TAJ-10","taj","taj.missions","mission_board","مأموریت‌ها و توقف‌های میدانی","read",["daily_missions","mission_stops"]),
  op("TAJ-11","taj","taj.crm","neighborhood_lookup","جست‌وجوی محله و محدوده","read",["taj_neighborhood_catalog"]),
  op("TAJ-12","taj","taj.reports","sales_visit_summary","خلاصه عملکرد فروش و بازدید","analysis",["visit_reports","invoices","daily_missions"]),

  // ALFA — 12 bounded operations
  op("ALFA-01","alfa","alfa.accounts","account_search","جست‌وجوی سازمان‌ها و حساب‌ها","read",["alfa_accounts"]),
  op("ALFA-02","alfa","alfa.opportunities","opportunity_pipeline","فرصت‌ها و وضعیت قیف قرارداد","read",["alfa_opportunities"]),
  op("ALFA-03","alfa","alfa.requirements","requirements_review","نیازها و برآورد مصرف","read",["alfa_requirements"]),
  op("ALFA-04","alfa","alfa.evidence","evidence_history","سوابق خرید و مستندات","read",["alfa_evidence"]),
  op("ALFA-05","alfa","alfa.suppliers","supplier_directory","فهرست تأمین‌کنندگان","read",["alfa_suppliers"]),
  op("ALFA-06","alfa","alfa.quotes","supplier_quotes","استعلام‌ها و پیشنهاد قیمت","read",["alfa_supplier_quotes"]),
  op("ALFA-07","alfa","alfa.proposals","proposal_review","پیشنهادهای تجاری و قراردادها","read",["alfa_proposals","alfa_contracts"]),
  op("ALFA-08","alfa","alfa.followups","negotiation_followups","پیگیری مذاکره‌ها","read",["alfa_followups"]),
  op("ALFA-09","alfa","alfa.opportunities","opportunity_draft","پیش‌نویس فرصت تجاری جدید","draft"),
  op("ALFA-10","alfa","alfa.quotes","quote_comparison","مقایسه قیمت تأمین‌کنندگان","analysis",["alfa_supplier_quotes"]),
  op("ALFA-11","alfa","alfa.analytics","pipeline_analysis","تحلیل قیف فروش و تبدیل","analysis",["alfa_opportunities","alfa_followups"]),
  op("ALFA-12","alfa","alfa.proposals","proposal_draft","پیش‌نویس پیشنهاد تجاری","draft"),

  // GROWTH — 12 bounded operations
  op("GROWTH-01","growth","growth.health","health_log_review","مرور ثبت‌های سلامت و انرژی","read",["growth_health_logs"]),
  op("GROWTH-02","growth","growth.fitness","workout_history","سوابق تمرین و فعالیت بدنی","read",["growth_workouts"]),
  op("GROWTH-03","growth","growth.routine","daily_task_board","وظایف و برنامه روزانه","read",["daily_tasks"]),
  op("GROWTH-04","growth","growth.finance","finance_entries","تراکنش‌ها و وضعیت مالی","read",["growth_finance_entries"]),
  op("GROWTH-05","growth","growth.learning","learning_sessions","جلسات یادگیری","read",["growth_learning_sessions"]),
  op("GROWTH-06","growth","growth.learning","learning_mission_draft","پیش‌نویس مأموریت یادگیری","draft"),
  op("GROWTH-07","growth","growth.learning","learning_step_review","مرور و آماده‌سازی اقدام مرحله یادگیری","draft"),
  op("GROWTH-08","growth","growth.habits","habit_catalog","فهرست عادت‌ها","read",["growth_habits"]),
  op("GROWTH-09","growth","growth.habits","habit_logs","سوابق اجرای عادت‌ها","read",["growth_habit_logs"]),
  op("GROWTH-10","growth","growth.routine","goal_progress","اهداف و میزان پیشرفت","read",["growth_goals"]),
  op("GROWTH-11","growth","growth.fitness","fitness_plan_draft","پیش‌نویس برنامه تمرینی","draft"),
  op("GROWTH-12","growth","growth.finance","personal_finance_summary","خلاصه دخل‌وخرج و پس‌انداز","analysis",["growth_finance_entries"]),

  // SMART — 12 read-only cross-module analyses
  op("SMART-01","smart","smart","cross_module_overview","نمای کلی چهار ماژول","analysis",["cafes","invoices","alfa_opportunities","growth_goals"]),
  op("SMART-02","smart","smart","kpi_snapshot","شاخص‌های کلیدی عملکرد","analysis",["invoices","visit_reports","alfa_opportunities","daily_tasks"]),
  op("SMART-03","smart","smart","risk_scan","شناسایی ریسک‌ها و عقب‌ماندگی‌ها","analysis",["customer_followups","alfa_followups","daily_tasks"]),
  op("SMART-04","smart","smart","opportunity_scan","فرصت‌های قابل پیگیری","analysis",["cafes","alfa_opportunities","alfa_followups"]),
  op("SMART-05","smart","smart","priority_queue","اولویت‌بندی کارهای بعدی","analysis",["daily_missions","daily_tasks","customer_followups","alfa_followups"]),
  op("SMART-06","smart","smart","next_best_action","پیشنهاد اقدام بعدی بر اساس داده","analysis",["visit_reports","invoices","alfa_opportunities","growth_goals"]),
  op("SMART-07","smart","smart","trend_review","تحلیل روندها","analysis",["invoices","visit_reports","growth_finance_entries","growth_habit_logs"]),
  op("SMART-08","smart","smart","module_comparison","مقایسه عملکرد ماژول‌ها","analysis",["invoices","alfa_opportunities","growth_goals"]),
  op("SMART-09","smart","smart","pipeline_forecast","برآورد وضعیت قیف فرصت‌ها","analysis",["alfa_opportunities","alfa_supplier_quotes"]),
  op("SMART-10","smart","smart","goal_gap_analysis","تحلیل فاصله هدف تا نتیجه","analysis",["growth_goals","growth_habit_logs","invoices"]),
  op("SMART-11","smart","smart","data_quality_scan","بررسی کیفیت و نواقص داده","analysis",["cafes","visit_reports","alfa_accounts","growth_goals"]),
  op("SMART-12","smart","smart","executive_report","گزارش مدیریتی ترکیبی","analysis",["invoices","visit_reports","alfa_opportunities","growth_goals"])
]);

export function getOperationsForModule(moduleKey) {
  return OPERATIONS.filter(item => item.root === moduleKey);
}

export function validateModelIntent(payload, moduleKey) {
  if (!payload || typeof payload !== "object" || Array.isArray(payload)) {
    return { valid: false, reason: "خروجی مدل ساختار معتبر ندارد." };
  }
  const allowed = getOperationsForModule(moduleKey);
  const operation = allowed.find(item => item.id === payload.operation_id);
  const confidence = Number(payload.confidence);
  if (!operation) return { valid: false, reason: "مدل عملیاتی خارج از فهرست مجاز انتخاب کرده است." };
  if (!Number.isFinite(confidence) || confidence < 0.55) {
    return { valid: false, reason: "اطمینان مدل کافی نیست؛ باید ابهام روشن شود." };
  }
  const terms = Array.isArray(payload.search_terms)
    ? payload.search_terms.filter(x => typeof x === "string").slice(0, 6).map(x => x.trim().slice(0, 80)).filter(Boolean)
    : [];
  const allowedFields = new Set(["name","phone","address","date","amount","quantity","notes","next_step","status","product","supplier","area","contact_name","email","customer_type","line","price","unit","goal","deadline","priority"]);
  const fields = {};
  if (payload.fields && typeof payload.fields === "object" && !Array.isArray(payload.fields)) {
    for (const [key, value] of Object.entries(payload.fields).slice(0, 20)) {
      if (!allowedFields.has(key) || !["string","number","boolean"].includes(typeof value)) continue;
      fields[key] = typeof value === "string" ? value.slice(0, 300) : value;
    }
  }
  const clarification = typeof payload.clarification === "string" ? payload.clarification.slice(0, 400) : "";
  return { valid: true, operation, confidence, searchTerms: terms, fields, clarification };
}
