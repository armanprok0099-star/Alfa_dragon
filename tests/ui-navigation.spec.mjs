import { test, expect } from "@playwright/test";
import { modules, workflows } from "./fixtures/registry-snapshot.mjs";

async function installSupabaseMock(page, authenticated = false, dashboardRole = null, seedProducts = false, seedKnownCustomer = false, seedStandaloneHistory = false) {
  const session = authenticated ? {
    user: {
      id: "test-user",
      email: "qa@example.invalid",
      app_metadata: dashboardRole ? { dashboard_role: dashboardRole } : {}
    },
    access_token: "test-access-token"
  } : null;
  await page.route("https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0/+esm", route =>
    route.fulfill({
      status: 200,
      contentType: "text/javascript",
      headers: { "access-control-allow-origin": "*" },
      body: `
        export function createClient() {
          const session = ${JSON.stringify(session)};
          const seedProductRows = ${JSON.stringify(seedProducts ? [{id:"test-product",organization_id:"test-org",name:"قهوه ترکیبی تست",sku:"TAJ-5050",group_code:"coffee",product_type:"blend",species:"arabica",origin_name:"ترکیبی",origin_country:"ایران",arabica_percent:50,robusta_percent:50,grade:"A",default_unit:"kg",description:"محصول نمونه برای آزمون رابط",is_active:true}] : [])};
          const seedPriceRows = ${JSON.stringify(seedProducts ? [{id:"test-price",organization_id:"test-org",product_id:"test-product",price_label:"قیمت عمده",unit:"kg",currency:"TOMAN",price:1250000,effective_from:"2026-12-01",is_current:true}] : [])};
          const seedCafeRows = ${JSON.stringify(seedKnownCustomer ? [
            {id:"taste-cafe",organization_id:"test-org",name:"Taste",phone:"02177000000",neighborhood:"نارمک",address:"تهران، نارمک، خیابان نمونه",needs_summary:"اسپرسو و قهوه ترکیبی",status:"active",cooperation_status:"active"},
            {id:"taste-yeh-cafe",organization_id:"test-org",name:"کافه ياس",phone:"02177000001",neighborhood:"نارمک",address:"تهران، نارمک",needs_summary:"قهوه اسپرسو",status:"prospect",cooperation_status:"negotiation"},
            {id:"test-cafe",organization_id:"test-org",name:"کافه آزمایشی",phone:"09123456789",address:"تهران، یوسف‌آباد، خیابان نمونه",monthly_consumption_kg:35,current_supplier:"تأمین‌کننده آزمایشی",needs_summary:"اسپرسو، قهوه دمی و ترکیب ۵۰/۵۰",territory_id:"test-territory",neighborhood:"یوسف‌آباد",status:"active",cooperation_status:"temporarily_paused"}
          ] : [])};
          const seedContactRows = ${JSON.stringify(seedKnownCustomer ? [
            {id:"taste-contact",organization_id:"test-org",cafe_id:"taste-cafe",full_name:"آقای مدیر تست",role_title:"مدیر",phone:"09120000000",email:"taste@example.invalid",is_primary:true},
            {id:"taste-yeh-contact",organization_id:"test-org",cafe_id:"taste-yeh-cafe",full_name:"مدیر یاس",phone:"09120000001",is_primary:true},
            {id:"test-contact",organization_id:"test-org",cafe_id:"test-cafe",full_name:"مدیر آزمایشی",phone:"09120000000",is_primary:true},
            {id:"test-contact-secondary",organization_id:"test-org",cafe_id:"test-cafe",full_name:"دفتر کافه آزمایشی",phone:"02144000000",is_primary:false}
          ] : [])};
          const seedInvoiceRows = ${JSON.stringify(seedKnownCustomer ? [
            {id:"taste-invoice-1",invoice_number:14051,organization_id:"test-org",cafe_id:"taste-cafe",customer_name_snapshot:"Taste",manager_name_snapshot:"آقای مدیر تست",phone_snapshot:"09120000000",issue_date:"2026-09-04",status:"final",currency:"TOMAN",subtotal:2500000,discount:0,tax:0,total:2500000},
            {id:"taste-invoice-2",invoice_number:14052,organization_id:"test-org",cafe_id:"taste-cafe",customer_name_snapshot:"Taste",manager_name_snapshot:"آقای مدیر تست",phone_snapshot:"09120000000",issue_date:"2026-09-11",status:"final",currency:"TOMAN",subtotal:1250000,discount:0,tax:0,total:1250000}
          ] : [])};
          const seedInvoiceItemRows = ${JSON.stringify(seedKnownCustomer ? [
            {id:"taste-item-1",invoice_id:"taste-invoice-1",product_name_snapshot:"قهوه ۵۰/۵۰",quantity:2,unit:"kg",unit_price:1250000,line_total:2500000,sort_order:1},
            {id:"taste-item-2",invoice_id:"taste-invoice-2",product_name_snapshot:"قهوه عربیکا",quantity:1,unit:"kg",unit_price:1250000,line_total:1250000,sort_order:1}
          ] : [])};
          const seedVisitReports = ${JSON.stringify(seedKnownCustomer ? [{id:"test-known-report",organization_id:"test-org",cafe_id:seedStandaloneHistory?null:"test-cafe",cafe_name_snapshot:seedStandaloneHistory?"کافه دارای سابقه":"کافه آزمایشی",phone_snapshot:seedStandaloneHistory?null:"09123456789",status:"final",visit_date:seedStandaloneHistory?"2026-12-27":"2026-12-20",visit_type:"new",needs_snapshot:"50/50",report_text:"مراجعه جدید با نیاز 50/50 برای تست محصول",goal_snapshot:"تست محصول",cafe_grade_snapshot:"B",conversion_probability:"unknown",mobile_phone_snapshot:"09123456789",landline_phone_snapshot:"09120000000",territory_name_snapshot:"یوسف‌آباد",north_boundary_snapshot:"خیابان شمالی",south_boundary_snapshot:"خیابان جنوبی",east_boundary_snapshot:"خیابان شرقی",west_boundary_snapshot:"خیابان غربی",no_cooperation_followup_days:null,created_at:seedStandaloneHistory?"2026-12-27T08:30:00Z":"2026-12-20T08:30:00Z",finalized_at:seedStandaloneHistory?"2026-12-27T08:30:00Z":"2026-12-20T08:30:00Z"}] : [])};
          const qaWrites = [];
          const qaPasswordResetRequests = [];
          const qaPasswordUpdates = [];
          const qaSignOuts = [];
          const qaPdfRequests = [];
          const qaPdfProcesses = [];
          const qaInvoiceVoids = [];
          const qaCrmCommits = [];
          const qaMissionCompletions = [];
          const qaSalesCommits = [];
          const qaCustomerProfiles = [];
          const qaTargetWrites = [];
          window.__qaWrites = qaWrites;
          window.__qaPasswordResetRequests = qaPasswordResetRequests;
          window.__qaPasswordUpdates = qaPasswordUpdates;
          window.__qaSignOuts = qaSignOuts;
          window.__qaPdfRequests = qaPdfRequests;
          window.__qaPdfProcesses = qaPdfProcesses;
          window.__qaInvoiceVoids = qaInvoiceVoids;
          window.__qaCrmCommits = qaCrmCommits;
          window.__qaMissionCompletions = qaMissionCompletions;
          window.__qaSalesCommits = qaSalesCommits;
          window.__qaCustomerProfiles = qaCustomerProfiles;
          window.__qaTargetWrites = qaTargetWrites;
          return {
            auth: {
              getSession: async () => ({ data: { session }, error: null }),
              onAuthStateChange: (callback) => {
                if (session && window.location.hash.includes("type=recovery")) {
                  queueMicrotask(() => callback("PASSWORD_RECOVERY", session));
                }
                return { data: { subscription: { unsubscribe() {} } } };
              },
              signOut: async (options = {}) => { qaSignOuts.push(options); return { error: null }; },
              signInWithOtp: async () => ({ error: null }),
              signInWithPassword: async () => ({ data: { session }, error: null }),
              resetPasswordForEmail: async (email, options = {}) => { qaPasswordResetRequests.push({email,options}); return { error: null }; },
              updateUser: async (payload = {}) => { qaPasswordUpdates.push(payload); return { error: null }; }
            },
            functions: {
              invoke: async (_name, options = {}) => {
                if (_name === "taj-pdf-worker") {
                  if (options.body?.action === "process_one") { qaPdfProcesses.push(options.body); return { data: { ok: true, status: "ready", document_id: options.body.document_id }, error: null }; }
                  return { data: { signed_url: "http://127.0.0.1:4173/qa-report.pdf" }, error: null };
                }
                const action = options.body?.action;
                if (action === "bootstrap") {
                  return { data: { modules: ${JSON.stringify(modules)}, workflows: ${JSON.stringify(workflows)}, ready: true, table_checks: [] }, error: null };
                }
                if (action === "server_time") return { data: { server_now: "2026-12-27T08:30:00.000Z", time_zone: "Asia/Tehran" }, error: null };
                if (action === "device_register") return { data: { registered: false, count: 0 }, error: null };
                if (action === "crm_daily_form_commit") {
                  qaCrmCommits.push(options.body);
                  const rows = options.body?.rows || [];
                  return { data: { saved: true, data: { saved: true, idempotent_replay: false, form_id: options.body?.form_id, report_date: options.body?.report_date, row_count: rows.length, rows: rows.map((row,index) => ({ row_index:index+1, operation_id:row.operation_id, cafe_id:row.cafe_id || (row.create_profile ? "test-new-cafe" : null), visit_report_id:"test-new-report", followup_id:row.followup ? "test-followup" : null })) } }, error: null };
                }
                if (action === "crm_commit") {
                  qaCrmCommits.push(options.body);
                  return { data: { saved: true, data: { territory_id: "test-territory", cafe_id: options.body?.cafe_id || (options.body?.create_profile ? "test-new-cafe" : null), visit_report_id: "test-new-report", followup_id: options.body?.followup ? "test-followup" : null } }, error: null };
                }
                if (action === "sales_commit_invoice") {
                  qaSalesCommits.push(options.body);
                  const subtotal = (options.body?.items || []).reduce((sum,item)=>sum + Number(item.quantity||0) * 1250000,0);
                  const total = subtotal - Number(options.body?.discount||0) + Number(options.body?.tax||0);
                  return { data: { saved: true, data: { saved: true, idempotent_replay: false, invoice: { id:"test-invoice", invoice_number:1, organization_id:"test-org", cafe_id:"test-cafe", status:"final", currency:"TOMAN", subtotal, discount:Number(options.body?.discount||0), tax:Number(options.body?.tax||0), total }, items:(options.body?.items||[]).map((item,index)=>({id:"test-invoice-item-"+(index+1),invoice_id:"test-invoice",product_id:item.product_id,price_version_id:item.price_version_id,product_name_snapshot:"قهوه ترکیبی تست",quantity:item.quantity,unit:"kg",unit_price:1250000,line_total:Number(item.quantity)*1250000,sort_order:index+1})) } }, error: null };
                }

                if (action === "write") {
                  qaWrites.push(options.body);
                  return { data: { data: { id: "test-write-id" } }, error: null };
                }
                if (action === "read") {\n                  const table = options.body?.table;\n                  const moduleKey = options.body?.module_key || "taj";\n                  const filterId = options.body?.filters?.id;\n                  const rows = table === "invoices" && qaSalesCommits.length && (!filterId || filterId === "test-invoice")\n                    ? [{ id:"test-invoice", invoice_number:1, organization_id:"test-org", cafe_id:"test-cafe", customer_name_snapshot:"کافه آزمایشی", issue_date:"2026-12-27", delivery_date:"2026-12-27", status:"final", currency:"TOMAN", subtotal:qaSalesCommits.at(-1).items.reduce((sum,item)=>sum+Number(item.quantity)*1250000,0), discount:Number(qaSalesCommits.at(-1).discount||0), tax:Number(qaSalesCommits.at(-1).tax||0), total:qaSalesCommits.at(-1).items.reduce((sum,item)=>sum+Number(item.quantity)*1250000,0)-Number(qaSalesCommits.at(-1).discount||0)+Number(qaSalesCommits.at(-1).tax||0) }]\n                    : table === "invoice_items" && qaSalesCommits.length && (!options.body?.filters?.invoice_id || options.body?.filters?.invoice_id === "test-invoice")\n                      ? qaSalesCommits.at(-1).items.map((item,index)=>({id:"test-invoice-item-"+(index+1),invoice_id:"test-invoice",product_id:item.product_id,price_version_id:item.price_version_id,product_name_snapshot:"قهوه ترکیبی تست",quantity:item.quantity,unit:"kg",unit_price:1250000,line_total:Number(item.quantity)*1250000,sort_order:index+1}))\n                    : table === "operational_missions" && moduleKey === "taj.actions"
                      ? [{id:"overdue-taj-action",organization_id:"test-org",source_module:"taj",source_submodule:"taj.crm",title:"پیگیری موعدگذشته تست",description:"تماس با مدیر کافه برای نتیجه نمونه",status:"planned",deadline_at:"2020-01-01T10:00:00Z",source_record_id:"test-cafe"}]
                    : table === "operational_missions" && filterId === "00000000-0000-4000-8000-000000000001" && qaMissionCompletions.length\n                    ? [{ id: filterId, organization_id: "test-org", source_module: "taj", source_submodule: "taj.crm", title: "مأموریت آزمایشی", description: "مأموریت امروز برای ثبت گزارش", status: "completed", deadline_at: "2026-12-27T10:00:00+03:30" }]\n                    : table === "operational_missions"\n                      ? [\n                          { id: "00000000-0000-4000-8000-000000000001", organization_id: "test-org", source_module: "taj", source_submodule: "taj.crm", title: "مأموریت آزمایشی", description: "مأموریت امروز برای ثبت گزارش", status: "planned", deadline_at: "2026-12-27T10:00:00+03:30" },\n                          { id: "00000000-0000-4000-8000-000000000002", organization_id: "test-org", source_module: "taj", source_submodule: "taj.crm", title: "مأموریت آینده آزمایشی", description: "مراجعه بعدی و پیگیری مشتری", status: "planned", deadline_at: "2026-12-28T10:00:00+03:30" }\n                        ]\n                    : table === "operation_events" && options.body?.filters?.entity_table === "taj_crm_daily_forms"
                      ? (window.__qaDailyFormHeaders || [])
                    : table === "operation_events" && filterId === "test-mission-event"\n                      ? [{ id: "test-mission-event", operation_id: "00000000-0000-4000-8000-000000000001", event_type: "mission_completion_report" }]\n                    : filterId === "test-write-id"
                    ? [{ id: "test-write-id", organization_id: "test-org", account_name: "حساب ثبت‌شده آزمایشی", account_type: "company", contact_status: "uncontacted" }]
                    : table === "visit_reports" && filterId === "test-new-report"
                      ? [{ id: "test-new-report", organization_id: "test-org", cafe_id: qaCrmCommits.at(-1)?.rows?.[0]?.cafe_id || (qaCrmCommits.at(-1)?.rows?.[0]?.create_profile ? "test-new-cafe" : null), territory_id: "test-territory", territory_name_snapshot: "یوسف‌آباد", north_boundary_snapshot: "شمال", south_boundary_snapshot: "جنوب", east_boundary_snapshot: "شرق", west_boundary_snapshot: "غرب", cafe_grade_snapshot: "B", conversion_probability: qaCrmCommits.at(-1)?.rows?.[0]?.visit?.conversion_probability || "unknown", mobile_phone_snapshot: qaCrmCommits.at(-1)?.rows?.[0]?.cafe?.phone || null, landline_phone_snapshot: qaCrmCommits.at(-1)?.rows?.[0]?.contact?.phone || null, no_cooperation_followup_days: null, cafe_name_snapshot: qaCrmCommits.at(-1)?.rows?.[0]?.cafe?.name || "کافه مستقل آزمایشی", status: "final", visit_date: "2026-12-27", created_at: "2026-12-27T08:30:00Z", finalized_at: "2026-12-27T08:30:00Z" }]
                    : table === "visit_reports" && seedVisitReports.length
                      ? seedVisitReports
                    : table === "customer_followups"
                      ? [{ id: "test-followup", organization_id: "test-org", visit_report_id: options.body?.filters?.visit_report_id || "test-new-report", cafe_id: qaCrmCommits.at(-1)?.rows?.[0]?.create_profile ? "test-new-cafe" : qaCrmCommits.at(-1)?.rows?.[0]?.cafe_id || null, due_at: "2026-12-28T06:30:00Z", status: "open" }]
                    : table === "organizations"
                      ? [{ id: "test-org", name: "سازمان آزمایشی" }]
                      : table === "products" && seedProductRows.length
                        ? seedProductRows
                        : table === "product_price_versions" && seedPriceRows.length
                          ? seedPriceRows
                          : table === "alfa_accounts"
                        ? [{ id: "test-account", organization_id: "test-org", account_name: "حساب آزمایشی", industry: "کافه", contact_status: "qualified", city: "تهران", primary_contact_name: "مدیر آزمایشی" }]
                        : table === "visit_reports"
                          ? qaCrmCommits.length
                            ? [{ id: "test-new-report", organization_id: "test-org", cafe_id: qaCrmCommits.at(-1)?.rows?.[0]?.cafe_id || (qaCrmCommits.at(-1)?.rows?.[0]?.create_profile ? "test-new-cafe" : null), territory_id: "test-territory", territory_name_snapshot: "یوسف‌آباد", cafe_name_snapshot: qaCrmCommits.at(-1)?.rows?.[0]?.cafe?.name || "کافه مستقل آزمایشی", manager_name_snapshot: "مدیر آزمایشی", phone_snapshot: "09120000000", address_snapshot: "تهران، یوسف‌آباد", needs_snapshot: "قهوه اسپرسو", visit_type: "new", status: "final", report_text: "گزارش مستقل برای آزمون مسیر بدون پرونده مشتری", cooperation_status: "negotiation", visit_date: "2026-12-27", cafe_grade_snapshot: "B", north_boundary_snapshot: "شمال آزمایشی", south_boundary_snapshot: "جنوب آزمایشی", east_boundary_snapshot: "شرق آزمایشی", west_boundary_snapshot: "غرب آزمایشی", no_cooperation_followup_days: null, created_at: "2026-12-27T08:30:00Z", finalized_at: "2026-12-27T08:30:00Z" }]
                            : [{ id: "test-visit", organization_id: "test-org", cafe_id: "test-cafe", territory_id: "test-territory", territory_name_snapshot: "یوسف‌آباد", cafe_name_snapshot: "کافه آزمایشی", manager_name_snapshot: "مدیر آزمایشی", visit_type: "new", status: "final", product_snapshot: "50/50 روبوستا عربیکا", needs_snapshot: "تست محصول", goal_snapshot: "تست محصول", report_text: "درخواست تست ترکیب ۵۰/۵۰", cooperation_status: "interested", visit_date: "2026-12-24", cafe_grade_snapshot: "B", conversion_probability: "unknown", mobile_phone_snapshot: "09123456789", landline_phone_snapshot: "09120000000", north_boundary_snapshot: "خیابان شمالی", south_boundary_snapshot: "خیابان جنوبی", east_boundary_snapshot: "خیابان شرقی", west_boundary_snapshot: "خیابان غربی", no_cooperation_followup_days: null, created_at: "2026-12-24T10:00:00+03:30", finalized_at: "2026-12-24T10:00:00+03:30", visit_number: 1 }]
                          : table === "cafes" && seedCafeRows.length
                            ? seedCafeRows
                            : table === "customer_contacts" && seedContactRows.length
                              ? seedContactRows
                              : table === "invoices" && seedInvoiceRows.length
                                ? seedInvoiceRows
                                : table === "invoice_items" && seedInvoiceItemRows.length
                                  ? seedInvoiceItemRows
                    : table === "cafes"
                            ? filterId === "test-new-cafe"
                              ? [{ id: "test-new-cafe", organization_id: "test-org", name: "کافه تازه آزمایشی", territory_id: "test-territory", neighborhood: "یوسف‌آباد", status: "active" }]
                              : [{ id: "test-cafe", organization_id: "test-org", name: "کافه آزمایشی", phone: "09123456789", territory_id: "test-territory", neighborhood: "یوسف‌آباد", status: "active" }]
                            : table === "territories"
                              ? [{ id: "test-territory", organization_id: "test-org", name: "یوسف‌آباد", north_boundary: "خیابان شمالی", south_boundary: "خیابان جنوبی", east_boundary: "خیابان شرقی", west_boundary: "خیابان غربی" }]
                              : table === "customer_contacts"
                                ? [{ id: "test-contact", organization_id: "test-org", cafe_id: "test-cafe", full_name: "مدیر آزمایشی", is_primary: true }]
                                : table === "operational_missions"
                                  ? [{ id: "00000000-0000-4000-8000-000000000001", organization_id: "test-org", source_module: "taj", source_submodule: "taj.crm", title: "مأموریت آزمایشی", description: "مراجعه بعدی و پیگیری مشتری", status: qaMissionCompletions.length ? "completed" : "planned", allocated_minutes: 60, planned_start_at: "2026-12-28T09:00:00+03:30", deadline_at: "2026-12-28T10:00:00+03:30" }]
                                  : table === "operation_events" && filterId === "test-mission-event"
                                    ? [{ id: "test-mission-event", organization_id: "test-org", operation_id: "00000000-0000-4000-8000-000000000001", module_key: "taj.crm", event_type: "mission_completion_report", result_status: "succeeded" }]
                                  : table === "notifications"
                                    ? [{ id: "test-notification", organization_id: "test-org", source_module: moduleKey.split(".")[0], record_type: "operational_mission_hourly", record_id: "00000000-0000-4000-8000-000000000001", title: "یادآور آزمایشی", body: "آزمون نمایش اعلان", notification_type: "reminder", scheduled_at: "2026-12-27T09:00:00+03:30", delivery_status: "queued", is_read: false, is_dismissed: false }]
                                    : [];\n                  return { data: { rows, total_count: rows.length }, error: null };\n                }
                return { data: {}, error: null };
              }
            },
            from: table => {
              const query = {
                pendingUpsert: null,
                select() { return this; },
                upsert(payload) { this.pendingUpsert=payload; if(table==="taj_sales_targets")qaTargetWrites.push(payload); return this; },
                single: async function() { return { data: table==="taj_sales_targets" ? {id:"qa-target",...this.pendingUpsert} : null, error: null }; },
                eq() { return this; },
                not() { return this; },
                gte() { return this; },
                lt() { return this; },
                limit: async () => ({
                  data: table === "organization_members"
                    ? [{organization_id:"test-org",role:"owner"}]
                    : table === "invoices"
                      ? [{id:"home-invoice",total:130000000,currency:"TOMAN",issue_date:"2026-12-27"}]
                      : [],
                  error: null
                }),
                maybeSingle: async () => ({
                  data: table === "generated_documents"
                    ? { id: "qa-pdf-document", status: "ready", file_name: "qa-report.pdf" }
                    : table === "taj_sales_targets"
                      ? { target_amount_toman: 500000000, is_enabled: true }
                      : table === "organization_members"
                        ? { role: "owner" }
                        : null,
                  error: null
                })
              };
              return query;
            },
            rpc: async (name, args) => {
              if (name === "alfa_dragon_create_customer_profile") {
                qaCustomerProfiles.push({name,args});
                return {data:{saved:true,cafe_id:"created-cafe",contact_id:args?.p_contact?"created-contact":null},error:null};
              }
              if (name.startsWith("request_pdf_") || name === "request_taj_invoice_pdf" || name === "request_taj_crm_report_pdf" || name === "request_taj_sales_report_pdf") qaPdfRequests.push({ name, args });
              if (name === "get_taj_sales_target_progress") return { data: { month_total_toman: 130000000, today_total_toman: 130000000, unsupported_currency_count: 0 }, error: null };
              if (name === "alfa_dragon_void_invoice") {
                qaInvoiceVoids.push({name,args});
                return {data:{voided:true,status:"void",voided_at:"2026-12-27T12:00:00+03:30",void_reason:args?.p_reason},error:null};
              }
              if (name === "mission_hub_complete_with_report") {
                qaMissionCompletions.push({ name, args });
                return { data: { saved: true, event_id: "test-mission-event", status: "completed" }, error: null };
              }
              return { data: { document_id: "qa-pdf-document" }, error: null };
            }
          };
        }
      `
    })
  );
}

async function freezeTehranClock(page) {
  await page.addInitScript(() => {
    const NativeDate = Date;
    const fixedNow = NativeDate.parse("2026-12-27T08:30:00.000Z");
    class FixedDate extends NativeDate {
      constructor(...args) { super(...(args.length ? args : [fixedNow])); }
      static now() { return fixedNow; }
      static parse(value) { return NativeDate.parse(value); }
      static UTC(...args) { return NativeDate.UTC(...args); }
    }
    Object.defineProperty(window, "Date", { value: FixedDate });
  });
}

async function revealAncestors(locator) {
  await locator.evaluate(el => {
    const ancestors = [];
    for (let parent = el.parentElement; parent; parent = parent.parentElement) {
      if (parent.tagName === "DETAILS") ancestors.push(parent);
    }
    for (const details of ancestors.reverse()) {
      if (!details.open) details.querySelector(":scope > summary")?.click();
    }
  });
}

async function expectNoHorizontalOverflow(page) {
  const dimensions = await page.evaluate(() => ({
    viewport: document.documentElement.clientWidth,
    document: document.documentElement.scrollWidth,
    body: document.body.scrollWidth,
    bodyClient: document.body.clientWidth,
    bodyRect: document.body.getBoundingClientRect().width,
    offenders: Array.from(document.querySelectorAll("body *")).map(el => {
      const r = el.getBoundingClientRect();
      return {tag:el.tagName,id:el.id,cls:typeof el.className==="string"?el.className:"",left:Math.round(r.left*10)/10,right:Math.round(r.right*10)/10,width:Math.round(r.width*10)/10,overflow:getComputedStyle(el).overflowX};
    }).filter(el => el.right > document.documentElement.clientWidth + 1 || el.left < -1).slice(0,12)
  }));
  expect(dimensions.document, JSON.stringify(dimensions)).toBeLessThanOrEqual(dimensions.viewport + 1);
  expect(dimensions.bodyClient, JSON.stringify(dimensions)).toBeLessThanOrEqual(dimensions.viewport + 1);
  expect(dimensions.bodyRect, JSON.stringify(dimensions)).toBeLessThanOrEqual(dimensions.viewport + 1);
}

async function openTopLevelAction(page, text) {
  await expect(page.locator("#module-content .loading")).toHaveCount(0,{timeout:15000});
  const menu=page.locator("#module-content .workspace-module-action-grid").first();
  await expect(menu).toBeVisible({timeout:15000});
  const card=menu.locator(":scope > .workspace-action-card").filter({hasText:text}).first();
  await expect(card).toBeVisible();
  await card.click();
  const stage=page.locator("#module-content .workspace-action-stage:visible").first();
  await expect(stage).toBeVisible();
  return stage;
}

async function waitForCrmClock(workspace,openReport=false) {
  await expect(workspace.locator(".crm-area-panel .crm-live-meta")).toContainText("تاریخ گزارش: ۱۴۰۵/۱۰/۰۶", { timeout: 15000 });
  if(openReport){
    await expect(workspace.locator(".crm-new-report-launch")).toBeVisible();
    await expect(workspace.locator(".crm-new-report-launch")).toBeEnabled({timeout:15000});
    await workspace.locator(".crm-new-report-launch").click();
    await expect(workspace.locator(".crm-new-report-window")).toBeVisible();
  }
}

async function openInnerAction(container, text) {
  const hub=container.locator(".workspace-internal-hub").first();
  await expect(hub).toBeVisible();
  const card=hub.locator(":scope > .workspace-action-grid > .workspace-action-card").filter({hasText:text}).first();
  await expect(card).toBeVisible();
  await card.click();
  const stage=hub.locator(":scope > .workspace-action-stage");
  await expect(stage).toBeVisible();
  return stage;
}

async function closeInnerAction(container) {
  const hub=container.locator(".workspace-internal-hub").first();
  await hub.locator(":scope > .workspace-action-stage > .workspace-inline-back").click();
  await expect(hub.locator(":scope > .workspace-action-grid")).toBeVisible();
}

async function closeTopLevelAction(page) {
  const reportClose=page.locator(".crm-new-report-window:visible .crm-new-report-window-close").first();
  if(await reportClose.count())await reportClose.click();
  await page.locator("#module-content > .workspace-action-stage > .workspace-inline-back").click();
  await expect(page.locator("#module-content > .workspace-module-action-grid")).toBeVisible();
}

async function findWorkspaceElement(page, selector) {
  async function searchNested(container, depth=0) {
    if(depth>8)return null;
    const direct=container.locator(selector).first();
    if(await direct.count() && await direct.isVisible().catch(()=>false))return direct;
    const hubs=container.locator(".workspace-internal-hub");
    const hubCount=await hubs.count();
    for(let h=hubCount-1;h>=0;h--){
      const hub=hubs.nth(h);
      const grid=hub.locator(":scope > .workspace-action-grid");
      const cards=grid.locator(":scope > .workspace-action-card");
      const count=await cards.count();
      for(let i=0;i<count;i++){
        if(!(await cards.nth(i).isVisible().catch(()=>false)))continue;
        await cards.nth(i).click();
        const stage=hub.locator(":scope > .workspace-action-stage");
        const found=await searchNested(stage,depth+1);
        if(found)return found;
        const back=stage.locator(":scope > .workspace-inline-back");
        if(await back.isVisible().catch(()=>false))await back.click();
      }
    }
    return null;
  }
  const menu=page.locator("#module-content .workspace-module-action-grid").first();
  const cards=menu.locator(":scope > .workspace-action-card");
  const count=await cards.count();
  for(let i=0;i<count;i++){
    await cards.nth(i).click();
    const stage=page.locator("#module-content > .workspace-action-stage");
    const found=await searchNested(stage);
    if(found)return found;
    await closeTopLevelAction(page);
  }
  throw new Error("Workspace element was not reachable through visible action cards: "+selector);
}

async function exerciseWorkspaceActions(page) {
  const menu=page.locator("#module-content > .workspace-module-action-grid");
  const cards=menu.locator(":scope > .workspace-action-card");
  const count=await cards.count();
  for(let i=0;i<count;i++)await expect(cards.nth(i)).toBeVisible();
  const topIndices=[...new Set([0,Math.floor((count-1)/2),count-1].filter(index=>index>=0))];
  for(const i of topIndices){
    await cards.nth(i).click();
    const stage=page.locator("#module-content > .workspace-action-stage");
    await expect(stage).toBeVisible();
    const hub=stage.locator(".workspace-internal-hub").first();
    if(await hub.count()){
      const innerCards=hub.locator(":scope > .workspace-action-grid > .workspace-action-card");
      const innerCount=await innerCards.count();
      for(let j=0;j<innerCount;j++)await expect(innerCards.nth(j)).toBeVisible();
      const innerIndices=[...new Set([0,Math.floor((innerCount-1)/2),innerCount-1].filter(index=>index>=0))];
      for(const j of innerIndices){
        await innerCards.nth(j).click();
        await expect(hub.locator(":scope > .workspace-action-stage")).toBeVisible();
        await hub.locator(":scope > .workspace-action-stage > .workspace-inline-back").click();
        await expect(hub.locator(":scope > .workspace-action-grid")).toBeVisible();
      }
    }
    await closeTopLevelAction(page);
  }
}

test("signed-out desktop login preserves RTL and contained controls", async ({ page }) => {
  await installSupabaseMock(page, false);
  await page.setViewportSize({ width: 1440, height: 1000 });
  await page.goto("/");
  await expect(page.locator("#login-view")).toBeVisible();
  await expect(page.locator("#login-form")).toBeVisible();
  expect(await page.locator("html").getAttribute("dir")).toBe("rtl");
  const card = await page.locator("#login-form").boundingBox();
  const email = await page.locator("#email").boundingBox();
  const submit = await page.locator('#login-form button[type="submit"]').boundingBox();
  expect(card).not.toBeNull();
  expect(email).not.toBeNull();
  expect(submit).not.toBeNull();
  expect(email.x).toBeGreaterThanOrEqual(card.x);
  expect(email.x + email.width).toBeLessThanOrEqual(card.x + card.width + 1);
  expect(submit.x).toBeGreaterThanOrEqual(card.x);
  expect(submit.x + submit.width).toBeLessThanOrEqual(card.x + card.width + 1);
  await expectNoHorizontalOverflow(page);
});

test("authenticated TAJ navigation opens in-place action cards and returns one level", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 1440, height: 1000 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();
  await expect(page.locator(".dashboard-push-setup")).toContainText("فعال‌سازی اعلان این دستگاه");
  const photoAssets = [
    "photos/products.jpg",
    "photos/reports.jpg",
    "photos/health.jpg",
    "photos/fitness.jpg"
  ];
  for (const asset of photoAssets) {
    const response = await page.request.get(new URL("./assets/" + asset, page.url()).toString());
    expect(response.ok()).toBe(true);
    expect(response.headers()["content-type"]).toContain("image/jpeg");
  }
  const rootImages = page.locator(".dashboard-root-card .orbit-photo");
  await expect(rootImages).toHaveCount(4);
  await expect.poll(async () => rootImages.evaluateAll(images =>
    images.every(image => image.complete && image.naturalWidth > 0 && image.parentElement.classList.contains("has-photo"))
  ), { timeout: 10000 }).toBe(true);
  const rootImageSources = await rootImages.evaluateAll(images => images.map(image => image.getAttribute("src")));
  expect(rootImageSources.every(source => source?.startsWith("./assets/photos/") && /\.jpg$/.test(source))).toBe(true);
  const rootPhotoStyles = await rootImages.evaluateAll(images => images.map(image => ({
    source: image.getAttribute("src"),
    hasPhoto: image.parentElement.classList.contains("has-photo"),
    layerOpacity: Number(getComputedStyle(image.parentElement, "::before").opacity),
    photoLayer: getComputedStyle(image.parentElement, "::before").backgroundImage
  })));
  expect(rootPhotoStyles.every(item =>
    item.source?.includes("./assets/photos/") &&
    item.hasPhoto &&
    item.photoLayer.includes("/assets/photos/") &&
    item.layerOpacity >= 0.81 &&
    item.layerOpacity <= 0.83
  )).toBe(true);
  await page.locator('.dashboard-module-card[data-module-key="taj"]').click();
  await expect(page.locator('.dashboard-child-card[data-module-key="taj.crm"]')).toBeVisible();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  await expect(page.locator("#module-panel")).toBeVisible();
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM");

  const crmStage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  const crmWorkspace=crmStage.locator(".crm-workspace");
  await waitForCrmClock(crmWorkspace,true);
  await expect(crmWorkspace).toBeVisible();
  await expect(crmWorkspace.locator(".crm-history-panel")).toBeVisible();
  await expect(crmWorkspace.locator(".crm-new-report-panel")).toBeVisible();
  await expect(crmWorkspace.locator(".crm-row-body:not(.hidden)")).toHaveCount(1);
  await expect(crmWorkspace.locator(".crm-history-toggle")).toBeVisible();
  await expect(crmWorkspace.locator(".crm-new-report-window")).toBeVisible();
  await crmWorkspace.locator(".crm-new-report-window-close").click();
  await expect(crmWorkspace.locator(".crm-new-report-window")).toBeHidden();
  await expect(crmWorkspace).toBeVisible();
  await closeTopLevelAction(page);

  await page.locator(".orbit-back").click();
  await expect(page.locator("#module-panel")).toBeHidden();
  await expect(page.locator('.dashboard-child-card[data-module-key="taj.crm"]')).toBeVisible();

  await page.locator(".dashboard-level-back").click();
  await expect(page.locator('.dashboard-root-card[data-module-key="taj"]')).toBeVisible();
  await expectNoHorizontalOverflow(page);
});

test("authenticated workspace fits a 390px mobile viewport", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();
  await expect(page.locator('.dashboard-root-card[data-module-key="taj"]')).toBeVisible();
  await expectNoHorizontalOverflow(page);

  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  await expect(page.locator("#module-panel")).toBeVisible();
  await expectNoHorizontalOverflow(page);
});


test("all 25 enabled submodules open, expand, navigate stages, and return correctly on mobile", async ({ page }) => {
  test.setTimeout(300000);
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();
  const rootImages = page.locator(".dashboard-root-card .orbit-photo");
  await expect(rootImages).toHaveCount(4);
  const rootImageSources = await rootImages.evaluateAll(images => images.map(image => image.getAttribute("src")));
  expect(rootImageSources.every(source => source?.startsWith("./assets/"))).toBe(true);

  const roots = modules.filter(module => !module.parent_key);
  const childrenByRoot = new Map(roots.map(root => [
    root.module_key,
    modules.filter(module => module.parent_key === root.module_key).sort((a,b)=>a.sort_order-b.sort_order)
  ]));
  expect(roots).toHaveLength(4);
  expect(modules.filter(module => module.parent_key)).toHaveLength(25);
  const sharedOperationalPairs={taj:["taj.missions","taj.reports"],alfa:["alfa.followups","alfa.analytics"],growth:["growth.routine","growth.habits"],smart:["smart.priorities","smart.overview"]};
  for(const root of roots)expect(childrenByRoot.get(root.module_key).slice(0,2).map(item=>item.module_key)).toEqual(sharedOperationalPairs[root.module_key]);
  
  for (const root of roots) {
    await page.locator('.dashboard-root-card[data-module-key="' + root.module_key + '"]').click();
    const children = childrenByRoot.get(root.module_key);
    await expect(page.locator(".dashboard-child-card")).toHaveCount(children.length);
    const rootSteps=page.locator(".root-module-workflow-step");
    if(root.module_key==="taj"){
      await expect(rootSteps).toHaveCount(0);
      await expect(page.locator(".root-module-workflow")).toHaveCount(0);
    }else{
      await expect(rootSteps).toHaveCount(children.length);
      await expect(page.locator(".root-module-workflow h3")).toContainText(root.title||root.module_key);
      await rootSteps.first().click();
      await expect(page.locator("#module-panel")).toBeVisible();
      await page.locator(".orbit-back").click();
      await expect(page.locator(".root-module-workflow")).toBeVisible();
    }

      for (const child of children) {
      await page.locator('.dashboard-child-card[data-module-key="' + child.module_key + '"]').click();
      await expect(page.locator("#module-panel")).toBeVisible();
      await expect(page.locator("#module-title")).toHaveText(child.title);
       await expect(page.locator("#module-content .loading")).toHaveCount(0);
       const specialistSelectors={
         "taj.missions":".domain-operational-cockpit",
         "taj.reports":".taj-reports-workspace",
         "taj.crm":".crm-workspace",
         "taj.actions":".taj-actions-workspace",
         "taj.sales":".domain-operational-cockpit",
         "alfa.accounts":".alfa-accounts-workspace",
         "alfa.opportunities":".alfa-opportunities-workspace",
         "alfa.requirements":".alfa-module-workspace",
         "alfa.evidence":".alfa-module-workspace",
         "alfa.suppliers":".alfa-module-workspace",
         "alfa.quotes":".alfa-module-workspace",
         "alfa.proposals":".alfa-module-workspace",
         "alfa.followups":".alfa-module-workspace",
         "alfa.analytics":".alfa-module-workspace",
         "growth.routine":".growth-domain-workspace",
         "growth.habits":".growth-domain-workspace",
         "growth.health":".growth-domain-workspace",
         "growth.fitness":".growth-domain-workspace",
         "growth.finance":".growth-domain-workspace",
         "growth.learning":".learning-command-center",
         "smart.priorities":".smart-insights-workspace",
         "smart.overview":".smart-insights-workspace",
         "smart.cross_analysis":".smart-insights-workspace",
         "smart.risks":".smart-insights-workspace"
       };
       if(child.module_key!=="taj.products"){
         const specialist=await findWorkspaceElement(page,specialistSelectors[child.module_key]);
         await expect(specialist).toBeVisible();
         await closeTopLevelAction(page);
       }
        if(child.module_key==="taj.crm"){
        const crmStage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
        const crm=crmStage.locator(".crm-workspace");
        await expect(crm).toBeVisible();
        await expect(crm.locator(".crm-history-panel")).toBeVisible();
        await expect(crm.locator(".crm-new-report-panel")).toBeVisible();
        await expect(crm.locator(".crm-new-report-launch")).toBeVisible();
        await crm.locator(".crm-new-report-launch").click();
        await expect(crm.locator(".crm-new-report-window")).toBeVisible();
        await expect(crm.locator("[name='crm_area_name']")).toBeVisible();
        for(const boundary of ["[name='north_boundary']","[name='south_boundary']","[name='east_boundary']","[name='west_boundary']"]){
          await expect(crm.locator(boundary)).toBeVisible();
        }
        await expect(crm.locator(".crm-rows-panel .crm-form")).toBeVisible();
        await expect(crm.locator(".crm-row-body:not(.hidden)")).toHaveCount(1);
        const firstReport=crm.locator(".crm-row-body:not(.hidden)");
        for(const field of ["[name='cafe_name_0']","[name='address_0']","[name='phone_0']","[name='needs_0']","[name='manager_0']","[name='manager_phone_0']","[name='report_0']","[name='conversion_probability_0']","[name='followup_0']"]){
          await expect(firstReport.locator(field)).toBeVisible();
        }
        for(const field of ["[name='consumption_0']","[name='supplier_0']","[name='cooperation_0']","[name='cafe_grade_0']","[name='no_cooperation_delay_0']","[name='followup_details_0']"]){
          await expect(firstReport.locator(field)).toBeHidden();
        }
        await expect(crm.locator(".crm-row-card").first().locator(".crm-row-profile-action")).toBeVisible();
        await expect(crm.locator(".crm-form button[type='submit']")).toBeVisible();
        expect(await firstReport.locator(".crm-field:visible").count()).toBeGreaterThan(6);
        await expect(crm.locator(".crm-history-toggle")).toBeVisible();
        await closeTopLevelAction(page);
        await expectNoHorizontalOverflow(page);
        await page.locator(".orbit-back").click();
        await expect(page.locator('.dashboard-child-card[data-module-key="' + child.module_key + '"]')).toBeVisible();
        continue;
      }
      if(child.module_key==="taj.products"){
        // Product forms are intentionally hidden until their dedicated action card is opened.
        const productMenu=page.locator(".taj-products-action-grid");
        await expect(productMenu).toBeVisible();
        const productActions=productMenu.locator(":scope > .taj-products-action-card");
        await expect(productActions).toHaveCount(8);
        for(let actionIndex=0;actionIndex<8;actionIndex++){
          await productActions.nth(actionIndex).click();
          await expect(page.locator(".taj-products-active-view")).toBeVisible();
          await expect(productMenu).toBeHidden();
          await page.locator(".taj-products-back").click();
          await expect(productMenu).toBeVisible();
        }
        await expectNoHorizontalOverflow(page);
        await page.locator(".orbit-back").click();
        await expect(page.locator('.dashboard-child-card[data-module-key="' + child.module_key + '"]')).toBeVisible();
        continue;
      }
      const menu=page.locator("#module-content > .workspace-module-action-grid");
      await expect(menu).toBeVisible();
      const guideStage=await openTopLevelAction(page,"گردش کار اختصاصی");
      const flowCard=guideStage.locator(".specialized-flow");
      await expect(flowCard).toBeVisible();
      const appearance=await page.locator("#module-panel").evaluate(el=>{
        const card=el.querySelector(".specialized-flow");
        const backdrop=getComputedStyle(el,"::before");return {panelColor:getComputedStyle(el).color,panelBackground:backdrop.backgroundImage,backdropFilter:backdrop.filter,contentColor:getComputedStyle(el.querySelector(".module-content")).color,cardColor:card?getComputedStyle(card).color:null,cardBackground:card?getComputedStyle(card).backgroundImage:null};
      });
      expect(["rgb(23, 35, 44)","rgb(23, 43, 56)"]).toContain(appearance.panelColor);
      expect(appearance.panelBackground).toContain("url(");
      expect(appearance.backdropFilter).toContain("blur");
      expect(appearance.contentColor).toBe("rgb(24, 53, 66)");
      if(appearance.cardColor)expect(appearance.cardBackground).not.toBe("none");
      await openInnerAction(guideStage,"مسیر عملیاتی و مراحل اجرا");
      await expect(page.locator(".workflow-stage-navigator")).toBeVisible();
      const stages=page.locator(".workflow-stage-chip");
      const workflowRecord=workflows.find(item=>item.module_key===child.module_key);
      const workflow=workflowRecord.workflow;
      const expectedStages=workflow.stages.length>1?workflow.stages:(workflow.specialized_flow.execution_sequence||[]).map(label=>({label}));
      await expect(stages).toHaveCount(expectedStages.length||workflow.stages.length);
      await expect(stages.locator(".workflow-stage-icon")).toHaveCount(expectedStages.length||workflow.stages.length);
      await expect(page.locator(".workflow-stage-progress-meta")).toContainText("مرحله 1 از");
      await expect(page.locator(".workflow-stage-previous")).toBeDisabled();
      await expect(page.locator(".workflow-stage-detail > small")).toContainText("منبع داده:");
      await expect(page.locator(".workflow-stage-detail > p")).toContainText("راهنمای عملیات");
      await stages.last().click();
      await expect(page.locator(".workflow-stage-detail > b")).toHaveText((expectedStages.at(-1)||workflow.stages.at(-1)).label);
      await expect(page.locator(".workflow-stage-progress-meta")).toContainText("از "+String(expectedStages.length||workflow.stages.length));
      await expect(page.locator(".workflow-stage-next")).toBeDisabled();
      if((expectedStages.length||workflow.stages.length)>1)await expect(page.locator(".workflow-stage-previous")).toBeEnabled();
      await closeInnerAction(guideStage);
      await closeTopLevelAction(page);
      if(["taj.missions","alfa.accounts","growth.routine","smart.priorities"].includes(child.module_key)) await exerciseWorkspaceActions(page);
      await expectNoHorizontalOverflow(page);
      await page.locator(".orbit-back").click();
      await expect(page.locator('.dashboard-child-card[data-module-key="' + child.module_key + '"]')).toBeVisible();
    }

    await page.locator(".dashboard-level-back").click();
    await expect(page.locator('.dashboard-root-card[data-module-key="' + root.module_key + '"]')).toBeVisible();
  }
 });


test("operational form fields use stacked RTL labels and padded controls", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="alfa"]').click();
  await page.locator('.dashboard-child-card[data-module-key="alfa.accounts"]').click();

  const form=await findWorkspaceElement(page,".operational-form");
  await expect(form).toBeVisible();
  const field = form.locator(".form-field").first();
  const control = field.locator("input,select,textarea").first();
  await expect(field).toBeVisible();
  await expect(control).toBeVisible();

  const layout = await field.evaluate(el => {
    const control = el.querySelector("input,select,textarea");
    const style = getComputedStyle(el);
    const inputStyle = getComputedStyle(control);
    const fieldBox = el.getBoundingClientRect();
    const controlBox = control.getBoundingClientRect();
    return {
      display: style.display,
      direction: style.direction,
      flexDirection: style.flexDirection,
      inputDirection: inputStyle.direction,
      paddingLeft: parseFloat(inputStyle.paddingLeft),
      paddingRight: parseFloat(inputStyle.paddingRight),
      inputInsideField: controlBox.left >= fieldBox.left - 1 && controlBox.right <= fieldBox.right + 1
    };
  });
  expect(layout.display).toBe("flex");
  expect(layout.direction).toBe("rtl");
  expect(layout.flexDirection).toBe("column");
  expect(layout.inputDirection).toBe("rtl");
  expect(layout.paddingLeft).toBeGreaterThanOrEqual(10);
  expect(layout.paddingRight).toBeGreaterThanOrEqual(10);
  expect(layout.inputInsideField).toBe(true);
  await expectNoHorizontalOverflow(page);
});

test("operational writes require preview and explicit final confirmation", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="alfa"]').click();
  await page.locator('.dashboard-child-card[data-module-key="alfa.accounts"]').click();
  const form=await findWorkspaceElement(page,'.operational-workspace[data-entry-table="alfa_accounts"] form.operational-form');
  await expect(form).toBeVisible();
  await form.locator('[name="account_name"]').fill("حساب آزمایشی تأیید مرحله‌ای");
  await form.locator('[name="account_type"]').selectOption("company");
  await form.locator('[name="contact_status"]').selectOption("uncontacted");

  const confirm = form.locator('button[type="button"]');
  await expect(confirm).toBeDisabled();
  expect(await page.evaluate(() => window.__qaWrites.length)).toBe(0);

  await form.locator('button[type="submit"]').click();
  await expect(form.locator(".operational-preview")).toBeVisible();
  await expect(form.locator(".message").last()).toContainText("پیش‌نمایش آماده است");
  await expect(confirm).toBeEnabled();
  expect(await page.evaluate(() => window.__qaWrites.length)).toBe(0);

  await confirm.click();
  await expect.poll(() => page.evaluate(() => window.__qaWrites.length)).toBe(1);
  const write = await page.evaluate(() => window.__qaWrites[0]);
  expect(write.action).toBe("write");
  expect(write.module_key).toBe("alfa.accounts");
  expect(write.table).toBe("alfa_accounts");
  expect(write.operation).toBe("insert");
  expect(write.confirm_final_write).toBe(true);
  await expect(page.locator("#module-content > .workspace-module-action-grid")).toBeVisible();
});

test("TAJ CRM history filters by Jalali month, territory, and product before timeline navigation", async ({ page }) => {
  page.on("pageerror", error => console.log("TAJ_CRM_PAGE_ERROR", error.stack || error.message));
  await installSupabaseMock(page, true, null, false, true);
  await page.setViewportSize({ width: 390, height: 844 });
  const timezoneSession=await page.context().newCDPSession(page);
  await timezoneSession.send("Emulation.setTimezoneOverride",{timezoneId:"Europe/Berlin"});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const crmStage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  const crmWorkspace=crmStage.locator(".crm-workspace");
  await waitForCrmClock(crmWorkspace,true);
  await expect(crmWorkspace).toBeVisible({timeout:15000});
  const reportDate=crmWorkspace.locator(".crm-area-panel .crm-live-meta");
  await expect(reportDate).toContainText("تاریخ گزارش: ۱۴۰۵/۱۰/۰۶");
  await expect(reportDate.locator("input,textarea,select")).toHaveCount(0);
  await expect(reportDate).toContainText("فقط خواندنی");
  await crmWorkspace.locator(".crm-new-report-window-close").click();
  const historyLaunch=crmWorkspace.locator(".crm-history-launch");
  await expect(historyLaunch).toBeVisible();
  await historyLaunch.click();
  await expect(crmWorkspace.locator(".crm-history-dialog")).toBeVisible();
  const history = crmWorkspace.locator(".crm-history-body");
  const month = history.locator('[name="history_filter_date"]');
  const territory = history.locator('[name="history_filter_territory"]');
  const product = history.locator('[name="history_filter_product"]');
  const activity = history.locator('[name="history_filter_activity"]');
  const goal = history.locator('[name="history_filter_goal"]');
  await expect(month.locator("option")).toHaveCount(14);
  await expect(territory.locator("option")).toHaveCount(3);
  await expect(month).toHaveValue("all");
  await expect(territory).toHaveValue("all");
  await expect(month.locator('option[value="۱۴۰۵-آذر"]')).toHaveCount(1);
  await month.selectOption("۱۴۰۵-آذر");
  await territory.selectOption("یوسف‌آباد");
  await product.fill("50/50");
  await activity.fill("new");
  await goal.fill("تست محصول");
  await expect(history.locator(".history-choice-grid .history-choice")).toHaveCount(1);
  await activity.fill("تماس");
  await expect(history.locator(".history-choice-grid .history-choice")).toHaveCount(0);
  await activity.fill("new");
  await product.fill("لاته");
  await expect(history.locator(".history-choice-grid .history-choice")).toHaveCount(0);
  await product.fill("50/50");

  await history.locator(".history-choice-grid .history-choice").filter({hasText:"آذر"}).click();
  await expect(history.locator(".history-day-choice")).toHaveCount(30);
  await history.locator(".history-day-choice").filter({hasText:/^۱ آذر\s/}).click();
  await expect(history).toContainText("هیچ موردی برای تاریخ انتخابی ثبت نشده است");
  await history.getByRole("button",{name:"بازگشت به روزها"}).click();
  await history.locator(".history-day-choice").filter({hasText:/^۲۹ آذر\s/}).click();
  await expect(history.locator(".history-cafe-choice")).toHaveCount(20);
  await expect(history.locator(".history-cafe-choice").first()).toContainText("کافه آزمایشی");
  await expect(history.locator(".history-cafe-choice").first()).toContainText("گزارش مذاکره");
  await crmWorkspace.locator(".crm-history-dialog").getByRole("button",{name:"بستن آرشیو"}).click();
  await expect(crmWorkspace.locator(".crm-history-dialog")).toBeHidden();
});

test("TAJ CRM PDF export opens a signed preview and downloads on request", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.addInitScript(() => {
    Object.defineProperty(window, "showSaveFilePicker", { value: undefined, configurable: true });
    Object.defineProperty(window, "showDirectoryPicker", { value: undefined, configurable: true });
  });
  await page.route("http://127.0.0.1:4173/qa-report.pdf", route => {
    return route.fulfill({
      status: 200,
      contentType: "application/pdf",
      body: "%PDF-1.4\n1 0 obj<</Type/Catalog>>endobj\ntrailer<</Root 1 0 R>>\n%%EOF"
    });
  });
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  page.on("pageerror", error => console.log("TAJ_CRM_PDF_PAGE_ERROR", error.stack || error.message));
  const crmStage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  const crmWorkspace=crmStage.locator(".crm-workspace");
  await waitForCrmClock(crmWorkspace,true);
  await expect(crmWorkspace).toBeVisible({timeout:15000});
  await crmWorkspace.locator(".crm-new-report-window-close").click();
  const historyLaunch=crmWorkspace.locator(".crm-history-launch");
  await expect(historyLaunch).toBeVisible();
  await historyLaunch.click();
  await expect(crmWorkspace.locator(".crm-history-dialog")).toBeVisible();
  const exports = crmWorkspace.locator(".crm-pdf-exports");
  await revealAncestors(exports);
  const dialog = page.locator("#ad-pdf-dialog");
  page.on("dialog", async prompt => { expect(prompt.type()).toBe("confirm"); await prompt.accept(); });
  const reportActions = [
    ["visit_reports", "گزارش‌های ویزیت"],
    ["cafes", "پرونده مشتریان"],
    ["customer_contacts", "مخاطبان مشتریان"],
    ["customer_followups", "پیگیری‌های مشتریان"]
  ];
  for (let index = 0; index < reportActions.length; index++) {
    const [tableName, label] = reportActions[index];
    const button = exports.getByRole("button", { name: "ساخت PDF: " + label });
    await expect(button).toBeVisible();
    await button.click();
    const confirmDialog=page.locator(".ad-pdf-confirm-dialog");
    await expect(confirmDialog).toBeVisible();
    await confirmDialog.getByRole("button",{name:"تأیید نهایی و ساخت PDF"}).click();
    await expect(dialog).toBeVisible({ timeout: 15000 });
    await expect(dialog.locator("#ad-pdf-filename")).toContainText("qa-report.pdf");
    await expect(dialog.locator("#ad-pdf-open")).toBeVisible();
    await expect(dialog.locator("#ad-pdf-open")).toHaveAttribute("href", "http://127.0.0.1:4173/qa-report.pdf");
    await expect(dialog.locator("#ad-pdf-preview")).toHaveAttribute("src", "http://127.0.0.1:4173/qa-report.pdf");
    expect(await page.evaluate(() => window.__qaPdfRequests.length)).toBe(index + 1);
    expect(await page.evaluate(() => window.__qaPdfProcesses.length)).toBe(index + 1);
    const request = await page.evaluate((requestIndex) => window.__qaPdfRequests[requestIndex], index);
    expect(request.name).toBe("request_pdf_section_report");
    expect(request.args.p_table_name).toBe(tableName);
    expect(request.args.p_confirm).toBe(true);
    const [pdfViewer] = await Promise.all([
      page.waitForEvent("popup"),
      dialog.locator("#ad-pdf-save").click()
    ]);
    await expect.poll(() => pdfViewer.url()).toBe("http://127.0.0.1:4173/qa-report.pdf");
    await pdfViewer.close();
    await dialog.locator("[data-pdf-cancel]").first().click();
    await expect(dialog).not.toBeVisible();
  }
  await expect.poll(() => page.evaluate(() => window.__qaPdfRequests.length)).toBe(4);
  await expect.poll(() => page.evaluate(() => window.__qaPdfProcesses.length)).toBe(4);
});

test("TAJ CRM PDF exposes a manual save link when the browser blocks a new tab", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.addInitScript(() => {
    Object.defineProperty(window, "showSaveFilePicker", { value: undefined, configurable: true });
    Object.defineProperty(window, "showDirectoryPicker", { value: undefined, configurable: true });
  });
  await page.route("http://127.0.0.1:4173/qa-report.pdf", route => route.fulfill({
    status: 200,
    contentType: "application/pdf",
    body: "%PDF-1.4\n1 0 obj<</Type/Catalog>>endobj\\ntrailer<</Root 1 0 R>>\\n%%EOF"
  }));
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const crmStage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  const crmWorkspace=crmStage.locator(".crm-workspace");
  await waitForCrmClock(crmWorkspace);
  await expect(crmWorkspace).toBeVisible({timeout:15000});
  await crmWorkspace.locator(".crm-history-launch").click();
  const exports=crmWorkspace.locator(".crm-pdf-exports");
  await revealAncestors(exports);
  const button=exports.getByRole("button",{name:"ساخت PDF: گزارش‌های ویزیت"});
  await button.click();
  const confirmDialog=page.locator(".ad-pdf-confirm-dialog");
  await expect(confirmDialog).toBeVisible();
  await confirmDialog.getByRole("button",{name:"تأیید نهایی و ساخت PDF"}).click();
  const dialog=page.locator("#ad-pdf-dialog");
  await expect(dialog).toBeVisible({timeout:15000});
  page.on("dialog", async prompt => { expect(prompt.type()).toBe("confirm"); await prompt.accept(); });
  await dialog.locator("#ad-pdf-set-folder").click();
  await expect(dialog.locator("#ad-pdf-permission-status")).toContainText("این مرورگر دسترسی یک‌باره به پوشه را پشتیبانی نمی‌کند");
  await page.evaluate(() => { window.open = () => null; });
  await dialog.locator("#ad-pdf-save").click();
  await expect(dialog.locator("#ad-pdf-open")).toBeVisible();
  await expect(dialog.locator("#ad-pdf-status")).toContainText("اجازه باز کردن برگه");
  await expect(dialog.locator("#ad-pdf-open")).toHaveAttribute("href","http://127.0.0.1:4173/qa-report.pdf");
  await dialog.locator("[data-pdf-cancel]").first().click();
  await expect(dialog).not.toBeVisible();
});

test("TAJ Sales creates a complete kg invoice from an active customer and current price", async ({ page }) => {
  await installSupabaseMock(page,true,null,true,true);
  await freezeTehranClock(page);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.sales"]').click();
  const sales=page.locator(".taj-sales-workspace");
  await expect(sales).toBeVisible({timeout:15000});
  await sales.getByRole("button",{name:"ثبت فاکتور جدید"}).click();
  await expect(sales.locator(".taj-sales-invoice-dialog")).toBeVisible();
  const form=sales.locator(".taj-sales-form");
  await expect(form.locator('[name="sales_issue_date"]')).toHaveValue("۱۴۰۵/۱۰/۰۶");
  await expect(form.locator('[name="sales_delivery_date"]')).toHaveValue("۱۴۰۵/۱۰/۰۶");
  await form.locator('[name="sales_cafe_id"]').selectOption("test-cafe");
  const line=form.locator(".taj-sales-line").first();
  await line.locator("select").nth(0).selectOption("test-product");
  await expect(line.locator("select").nth(1)).toHaveValue("test-price");
  await line.locator('input[type="number"]').fill("2");
  await form.locator('[name="sales_discount"]').fill("0");
  await form.locator('[name="sales_tax"]').fill("0");
  await form.locator('button[type="submit"]').click();
  await expect(form.locator(".operational-preview")).toContainText("2 kg");
  await expect(form.locator(".operational-preview")).toContainText("۲٬۵۰۰٬۰۰۰");
  await expect(form.locator(".operational-preview")).toContainText("تخصیص خودکار و یکتا");
  expect(await page.evaluate(()=>window.__qaSalesCommits.length)).toBe(0);
  expect(await page.evaluate(()=>window.__qaWrites.length)).toBe(0);
  const confirm=form.locator('button[type="button"]').filter({hasText:"تأیید نهایی و ثبت فاکتور"});
  await expect(confirm).toBeEnabled();
  await confirm.click();
  await expect.poll(()=>page.evaluate(()=>window.__qaSalesCommits.length),{timeout:10000}).toBe(1);
  const commit=await page.evaluate(()=>window.__qaSalesCommits[0]);
  expect(commit.action).toBe("sales_commit_invoice");
  expect(commit.confirm_final_write).toBe(true);
  expect(commit.items).toHaveLength(1);
  expect(commit.items[0]).toMatchObject({product_id:"test-product",price_version_id:"test-price",quantity:2});
  expect(commit.issue_date).toMatch(/^\d{4}-\d{2}-\d{2}$/);
  await expect(page.locator('.data-table-card[data-table-name="invoices"]')).toBeVisible({timeout:15000});
  await expect(page.locator('.data-table-card[data-table-name="invoices"] .record-profile-card')).toContainText("کافه آزمایشی");
});

test("TAJ sales report requires a Jalali date range and aggregates only real final invoices", async ({ page }) => {
  await installSupabaseMock(page,true,null,true,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.sales"]').click();
  const sales=page.locator(".taj-sales-workspace");
  await expect(sales).toBeVisible({timeout:15000});
  await sales.getByRole("button",{name:"مشاهده گزارش فروش"}).click();
  const dialog=sales.locator(".taj-sales-report-dialog");
  await expect(dialog).toBeVisible();
  const form=dialog.locator(".taj-sales-report-range");
  await form.locator('[name="sales_report_from"]').fill("۱۴۰۵/۰۶/۰۱");
  await form.locator('[name="sales_report_to"]').fill("۱۴۰۵/۰۶/۳۰");
  await form.locator('button[type="submit"]').click();
  await expect(dialog.locator(".taj-sales-report-results")).toContainText("تعداد فاکتور: ۲");
  await expect(dialog.locator(".taj-sales-report-results")).toContainText("Taste");
  await expect(dialog.locator(".taj-sales-report-day")).toHaveCount(2);
  await dialog.locator(".taj-sales-history-month").filter({hasText:"شهریور"}).click();
  await expect(dialog.locator(".taj-sales-history-day")).toHaveCount(31);
  await dialog.locator(".taj-sales-history-day").nth(0).click();
  await expect(dialog.locator(".taj-sales-history-detail")).toContainText("هیچ سفارشی ثبت نشده");
  await dialog.getByRole("button",{name:"بازگشت به روزهای ماه"}).click();
  await dialog.locator(".taj-sales-history-day").nth(12).click();
  const customerButton=dialog.locator(".taj-sales-day-customer").filter({hasText:"Taste"});
  await expect(customerButton).toBeVisible();
  await customerButton.click();
  const customerDialog=sales.locator(".taj-sales-customer-invoice-dialog");
  await expect(customerDialog).toBeVisible();
  await expect(customerDialog).toContainText("قهوه ۵۰/۵۰");
  await expect(customerDialog).toContainText("جمع فاکتور");
  await expect(customerDialog.getByRole("button",{name:"ساخت PDF و دانلود همین فاکتور"})).toBeVisible();
});

test("TAJ Products exposes eight in-place actions and working pencil/deactivation controls", async ({ page }) => {
  await installSupabaseMock(page,true,null,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.products"]').click();
  const menu=page.locator(".taj-products-action-grid");
  await expect(menu).toBeVisible({timeout:15000});
  await expect(page.locator(".taj-products-related .workflow-link")).toHaveCount(3);
  await expect(page.locator("#module-content > .specialized-flow")).toBeHidden();
  await expect(page.locator("#module-content > .read-summary")).toBeHidden();
  const actions=menu.locator(":scope > .taj-products-action-card");
  await expect(actions).toHaveCount(8);
  const labels=["کاتالوگ محصولات","پرونده محصول","مشخصات فنی","تاریخچه قیمت","ثبت محصول جدید","ویرایش مشخصات محصول","تنوع‌ساز محصول","ثبت نسخه قیمت"];
  for(let i=0;i<labels.length;i++){
    await expect(actions.nth(i)).toContainText(labels[i]);
    await actions.nth(i).click();
    await expect(page.locator(".taj-products-active-view")).toBeVisible();
    await expect(menu).toBeHidden();
    await expect(page.locator(".taj-products-panel:not(.hidden)")).toHaveCount(1);
    await expect(page.locator("#module-panel")).toBeVisible();
    await page.locator(".taj-products-back").click();
    await expect(menu).toBeVisible();
  }

  await actions.nth(3).click();
  await expect(page.locator(".taj-products-panel:not(.hidden) .taj-products-price-row")).toHaveCount(1);
  await expect(page.locator(".taj-products-panel:not(.hidden) .taj-products-price-row")).toContainText("۱۴۰۵");
  await page.locator(".taj-products-back").click();

  await actions.nth(5).click();
  await expect(page.locator(".taj-products-panel:not(.hidden) .taj-products-edit-item")).toHaveCount(1);
  await page.locator(".taj-products-edit-item button").click();
  await expect(page.locator(".taj-products-active-view .operational-editor form")).toBeVisible();
  await page.locator(".taj-products-back").click();
  await expect(menu).toBeVisible();

  await actions.nth(4).click();
  const createForm=page.locator('.taj-products-panel:not(.hidden) .operational-workspace[data-entry-table="products"] form');
  await expect(createForm).toBeVisible();
  await createForm.locator('[name="name"]').fill("محصول ترکیبی آزمایشی");
  await createForm.locator('[name="group_code"]').selectOption("coffee");
  await createForm.locator('[name="product_type"]').selectOption("blend");
  await createForm.locator('[name="arabica_percent"]').fill("50");
  await createForm.locator('[name="robusta_percent"]').fill("50");
  await createForm.locator('[name="default_unit"]').selectOption("kg");
  const createConfirm=createForm.locator('button[type="button"]');
  await expect(createConfirm).toBeDisabled();
  await createForm.locator('button[type="submit"]').click();
  await expect(createForm.locator(".operational-preview")).toBeVisible();
  await expect(createConfirm).toBeEnabled();
  expect(await page.evaluate(()=>window.__qaWrites.length)).toBe(0);
  await page.locator(".taj-products-back").click();

  await actions.nth(6).click();
  const variantForm=page.locator(".taj-products-panel:not(.hidden) .taj-products-variant-form");
  await variantForm.locator("select").nth(0).selectOption("test-product");
  await variantForm.locator("select").nth(1).selectOption("special");
  await variantForm.locator("select").nth(2).selectOption("moka");
  await variantForm.locator("select").nth(3).selectOption("whole");
  await variantForm.locator("input").fill("250g");
  await page.locator(".taj-products-panel:not(.hidden) button").filter({hasText:"پیش‌نمایش تنوع"}).click();
  await expect(page.locator(".taj-products-panel:not(.hidden) .operational-preview")).toContainText("preview_only");
  expect(await page.evaluate(()=>window.__qaWrites.length)).toBe(0);
  await page.locator(".taj-products-back").click();

  await actions.nth(7).click();
  await expect(page.locator('.taj-products-panel:not(.hidden) .operational-workspace[data-entry-table="product_price_versions"]')).toBeVisible();
  const priceUnit=page.locator('.taj-products-panel:not(.hidden) [data-entry-table="product_price_versions"] [name="unit"]');
  await expect(priceUnit).toHaveValue("kg");
  await expect(priceUnit.locator("option")).toHaveCount(2);
  expect(await priceUnit.locator("option").evaluateAll(options=>options.map(option=>option.value))).toEqual(["","kg"]);
  await page.locator(".taj-products-back").click();

  await expect(page.locator(".taj-products-panel [data-entry-table='operational_missions']")).toHaveCount(0);
  await expect(page.locator(".taj-products-panel .module-notification-center")).toHaveCount(0);
  await expect(page.locator(".taj-products-panel .operation-event-form")).toHaveCount(0);

  await actions.nth(0).click();
  const productCard=page.locator(".taj-products-card").filter({hasText:"قهوه ترکیبی تست"});
  await expect(productCard).toBeVisible();
  const productPhoto=productCard.locator(".taj-products-card-photo");
  await expect(productPhoto).toBeVisible();
  await expect.poll(()=>productPhoto.evaluate(img=>img.complete&&img.naturalWidth>0),{timeout:20000}).toBe(true);
  expect(await productPhoto.getAttribute("src")).toContain("./assets/products.svg");
  const catalogGrid=page.locator(".taj-products-panel:not(.hidden) .taj-products-grid");
  await page.setViewportSize({width:853,height:384});
  const tabletLayout=await catalogGrid.evaluate(el=>{
    const first=el.firstElementChild;
    for(let i=0;i<3;i++)el.append(first.cloneNode(true));
    const grid=el.getBoundingClientRect();
    const cards=[...el.querySelectorAll(".taj-products-card")].map(card=>{
      const r=card.getBoundingClientRect();
      return {left:r.left,right:r.right,top:r.top,bottom:r.bottom,width:r.width};
    });
    let overlaps=0;
    for(let i=0;i<cards.length;i++)for(let j=i+1;j<cards.length;j++){
      const a=cards[i],b=cards[j];
      if(Math.min(a.right,b.right)-Math.max(a.left,b.left)>1&&Math.min(a.bottom,b.bottom)-Math.max(a.top,b.top)>1)overlaps++;
    }
    return {columns:getComputedStyle(el).gridTemplateColumns.split(" ").length,overlaps,gridLeft:grid.left,gridRight:grid.right,cards};
  });
  expect(tabletLayout.columns).toBe(2);
  expect(tabletLayout.overlaps).toBe(0);
  expect(tabletLayout.cards.every(card=>card.width>0&&card.left>=tabletLayout.gridLeft-1&&card.right<=tabletLayout.gridRight+1)).toBe(true);
  await catalogGrid.evaluate(el=>[...el.querySelectorAll(".taj-products-card")].slice(1).forEach(card=>card.remove()));
  await page.setViewportSize({width:390,height:844});
  const phoneLayout=await catalogGrid.evaluate(el=>{
    const first=el.firstElementChild;
    for(let i=0;i<3;i++)el.append(first.cloneNode(true));
    const grid=el.getBoundingClientRect();
    const cards=[...el.querySelectorAll(".taj-products-card")].map(card=>{
      const r=card.getBoundingClientRect();
      return {left:r.left,right:r.right,top:r.top,bottom:r.bottom,width:r.width};
    });
    let overlaps=0;
    for(let i=0;i<cards.length;i++)for(let j=i+1;j<cards.length;j++){
      const a=cards[i],b=cards[j];
      if(Math.min(a.right,b.right)-Math.max(a.left,b.left)>1&&Math.min(a.bottom,b.bottom)-Math.max(a.top,b.top)>1)overlaps++;
    }
    return {columns:getComputedStyle(el).gridTemplateColumns.split(" ").length,overlaps,gridLeft:grid.left,gridRight:grid.right,cards};
  });
  expect(phoneLayout.columns).toBe(2);
  expect(phoneLayout.overlaps).toBe(0);
  expect(phoneLayout.cards.every(card=>card.width>0&&card.left>=phoneLayout.gridLeft-1&&card.right<=phoneLayout.gridRight+1)).toBe(true);
  await catalogGrid.evaluate(el=>[...el.querySelectorAll(".taj-products-card")].slice(1).forEach(card=>card.remove()));

  const cardLayout=await productCard.evaluate(card=>{
    const open=card.querySelector(".taj-products-card-open");
    const specs=open?.querySelector(".taj-products-card-specs");
    const price=open?.querySelector(".taj-products-card-price");
    return {
      children:Array.from(open?.children||[]).map(el=>el.className),
      aspectRatio:getComputedStyle(card).aspectRatio,
      specsAlign:specs?getComputedStyle(specs).textAlign:null,
      specsDirection:specs?getComputedStyle(specs).direction:null,
      priceAlign:price?getComputedStyle(price).textAlign:null
    };
  });
  expect(cardLayout.children[0]).toContain("taj-products-card-name");
  expect(cardLayout.children[1]).toContain("taj-products-card-image");
  expect(cardLayout.children[2]).toContain("taj-products-card-specs");
  expect(cardLayout.children[3]).toContain("taj-products-card-price");
  expect(cardLayout.aspectRatio).toBe("auto");
  expect(cardLayout.specsAlign).toBe("right");
  expect(cardLayout.specsDirection).toBe("rtl");
  expect(cardLayout.priceAlign).toBe("center");
  const pencil=productCard.locator(".taj-products-icon-button:not(.ad-visual-image-edit):not(.ad-visual-background-edit):not(.taj-products-disable)");
  const disable=productCard.locator(".taj-products-disable");
  await expect(pencil).toBeVisible();
  await expect(disable).toHaveCount(0);
  await pencil.click();
  const editForm=page.locator(".taj-products-active-view .operational-editor form");
  await expect(editForm).toBeVisible();
  await editForm.locator('[name="name"]').fill("قهوه ترکیبی ویرایش‌شده");
  const confirm=editForm.locator('button[type="button"]');
  await expect(confirm).toBeDisabled();
  expect(await page.evaluate(()=>window.__qaWrites.length)).toBe(0);
  await editForm.locator('button[type="submit"]').click();
  await expect(editForm.locator(".operational-preview")).toBeVisible();
  await expect(confirm).toBeEnabled();
  expect(await page.evaluate(()=>window.__qaWrites.length)).toBe(0);
  await confirm.click();
  await expect.poll(()=>page.evaluate(()=>window.__qaWrites.length)).toBe(1);
  let write=await page.evaluate(()=>window.__qaWrites[0]);
  expect(write.table).toBe("products");
  expect(write.operation).toBe("update");
  expect(write.record.name).toBe("قهوه ترکیبی ویرایش‌شده");

  await expect(page.locator(".taj-products-action-grid")).toBeVisible({timeout:15000});
  await page.locator(".taj-products-action-card").filter({hasText:"کاتالوگ محصولات"}).click();
  const refreshedCard=page.locator(".taj-products-card").filter({hasText:"قهوه ترکیبی تست"});
  await expect(refreshedCard).toBeVisible();
  await refreshedCard.locator(".taj-products-card-actions button").click();
  // Scope the editor to the selected product card, not hidden editors from other records.
  const disableForm=page.locator(".taj-products-active-view .operational-editor form:visible").last();
  await expect(disableForm).toBeVisible();
  const activeCheckbox=disableForm.locator('input[name="is_active"]:visible');
  await expect(activeCheckbox).toBeVisible();
  await expect(activeCheckbox).toBeChecked();
  const activeField=activeCheckbox.locator("xpath=..");
  await expect(activeField).toBeVisible();
  await activeField.click();
  await expect(activeCheckbox).not.toBeChecked();
  const visibleFields=await disableForm.locator(".form-field:visible").count();
  expect(visibleFields).toBeGreaterThan(1);
  const disableConfirm=disableForm.locator('button[type="button"]');
  await disableForm.locator('button[type="submit"]').click();
  await expect(disableForm.locator(".operational-preview")).toBeVisible();
  await expect(disableConfirm).toBeEnabled();
  await disableConfirm.click();
  await expect.poll(()=>page.evaluate(()=>window.__qaWrites.length)).toBe(2);
  write=await page.evaluate(()=>window.__qaWrites[1]);
  expect(write.table).toBe("products");
  expect(write.operation).toBe("update");
  expect(write.record.is_active).toBe(false);
  await expectNoHorizontalOverflow(page);
});

test("TAJ operator sees only TAJ and cannot enter other root modules", async ({ page }) => {
  await installSupabaseMock(page, true, "taj_operator");
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();

  for (const key of ["alfa", "growth", "smart"]) {
    const locked = page.locator('.dashboard-root-card[data-module-key="' + key + '"]');
    await expect(locked).toBeDisabled();
    await expect(locked).toHaveClass(/dashboard-card-locked/);
  }

  await expect(page.locator("#module-panel")).toBeHidden();
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await expect(page.locator(".dashboard-child-card")).toHaveCount(6);
  await expect(page.locator('.dashboard-child-card[data-module-key="taj.crm"]')).toBeVisible();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  await expect(page.locator("#module-panel")).toBeVisible();
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM");
  await expectNoHorizontalOverflow(page);
});



test("mission notification opens the exact completion report dialog", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator(".dashboard-quick-actions").getByRole("button", { name: /مرکز اعلان‌ها/ }).click();
  const alertsStage=await openTopLevelAction(page,"یادآورها و اعلان‌های عملیاتی");
  const notice=alertsStage.locator(".module-notification-center");
  await expect(notice).toContainText("یادآور آزمایشی");
  await notice.locator(".notification-card-action").click();
  await expect(page.locator("#module-title")).toHaveText("مأموریت‌های اولویت‌دار");
  const dialog=page.locator("#ad-mission-completion-dialog");
  await expect(dialog).toBeVisible();
  await expect(dialog).toContainText("مأموریت آزمایشی");
  await expect(dialog).toContainText("ثبت‌کننده:");
  const report=dialog.locator("textarea").first();
  await report.fill("مأموریت را شخصاً انجام دادم و نتیجه را ثبت کردم.");
  await dialog.getByRole("button", { name: "پیش‌نمایش گزارش" }).click();
  await expect(dialog.locator(".mission-completion-preview")).toContainText("گزارش: مأموریت را شخصاً انجام دادم");
  const confirm=dialog.getByRole("button", { name: "تأیید نهایی و ثبت گزارش" });
  await expect(confirm).toBeEnabled();
  await confirm.click();
  await expect.poll(() => page.evaluate(() => window.__qaMissionCompletions.length)).toBe(1);
  const saved=await page.evaluate(() => window.__qaMissionCompletions[0]);
  expect(saved.args.p_mission_id).toBe("00000000-0000-4000-8000-000000000001");
  expect(saved.args.p_report_text).toContain("مأموریت را شخصاً انجام دادم");
  await expect(dialog).toHaveCount(0);

});


test("TAJ field mission hands off visit reporting to the CRM workspace", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 1440, height: 1000 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.missions"]').click();
  await expect(page.locator("#module-title")).toHaveText("مأموریت و ویزیت روزانه");
  const cockpit=await findWorkspaceElement(page,".domain-operational-cockpit");
  await openInnerAction(cockpit,"عملیات و انتقال سریع");
  const crmLink=cockpit.locator(".domain-cockpit-link").filter({hasText:"مشتریان و CRM"}).first();
  await expect(crmLink).toBeVisible();
  await crmLink.click();
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM");
  const crmStage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await expect(crmStage.locator(".crm-workspace")).toBeVisible();
  await expect(crmStage.locator(".crm-new-report-panel")).toBeVisible();
});


test("ALFA account profile modal supports search, filters, Escape, close, and outside click", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();
  await page.locator('.dashboard-root-card[data-module-key="alfa"]').click();
  await page.locator('.dashboard-child-card[data-module-key="alfa.accounts"]').click();
  const card=await findWorkspaceElement(page,'.alfa-account-card[data-account-id="test-account"]');
  await expect(card).toBeVisible();
  await card.click();
  let dialog = page.locator(".alfa-profile-dialog");
  await expect(dialog).toBeVisible();
  await expect(dialog.locator("#alfa-profile-title")).toHaveText("حساب آزمایشی");
  await page.keyboard.press("Escape");
  await expect(dialog).toHaveCount(0);

  await card.click();
  await page.locator(".alfa-profile-close").click();
  await expect(dialog).toHaveCount(0);

  await card.click();
  await page.locator(".alfa-profile-overlay").click({ position: { x: 2, y: 2 } });
  await expect(dialog).toHaveCount(0);

  const accountWorkspace=page.locator("#module-content .alfa-accounts-workspace").first();
  const accountHub=accountWorkspace.locator(".workspace-internal-hub").first();
  const accountInnerBack=accountHub.locator(":scope > .workspace-action-stage > .workspace-inline-back");
  if(await accountInnerBack.isVisible())await accountInnerBack.click();
  const search=page.locator(".alfa-account-controls input[type='search']");
  if(!(await search.isVisible()))await openInnerAction(accountWorkspace,"جست‌وجو و فیلتر سازمان‌ها");
  await expect(search).toBeVisible();
  await search.fill("موجود نیست");
  await expect(page.locator(".alfa-account-card")).toHaveCount(0);
  await search.fill("حساب آزمایشی");
  const filteredCard=page.locator('.alfa-account-card[data-account-id="test-account"]');
  await expect(filteredCard).toBeVisible();

  const status = page.locator(".alfa-account-controls select");
  await status.selectOption("qualified");
  await expect(card).toBeVisible();
  await status.selectOption("inactive");
  await expect(card).toHaveCount(0);
  await expectNoHorizontalOverflow(page);
});

test("mobile dashboard scrolls vertically by touch without zooming or nested clipping", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await expect(page.locator('.dashboard-root-card[data-module-key="taj"]')).toBeVisible();
  const before = await page.evaluate(() => ({
    viewport: document.documentElement.clientHeight,
    page: document.scrollingElement.scrollHeight,
    htmlOverflowY: getComputedStyle(document.documentElement).overflowY,
    bodyOverflowY: getComputedStyle(document.body).overflowY,
    rootOverflowY: getComputedStyle(document.querySelector("#root-grid")).overflowY
  }));
  expect(before.page).toBeGreaterThan(before.viewport);
  expect(before.htmlOverflowY).toBe("auto");
  expect(before.bodyOverflowY).toBe("auto");
  expect(["visible","clip"]).toContain(before.rootOverflowY);
  await page.mouse.wheel(0, 650);
  await expect.poll(() => page.evaluate(() => window.scrollY)).toBeGreaterThan(0);
  await page.evaluate(() => { document.scrollingElement.scrollTop = document.scrollingElement.scrollHeight; });
  await expect(page.locator(".dashboard-quick-actions")).toBeInViewport();
  await expectNoHorizontalOverflow(page);
});

test("luminous image treatment keeps card labels crisp and backgrounds subdued", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  const treatment = await page.locator('.dashboard-root-card[data-module-key="taj"] .orbit-photo').evaluate(img => ({
    opacity: getComputedStyle(img).opacity,
    filter: getComputedStyle(img).filter,
    titleOpacity: getComputedStyle(img.parentElement.querySelector(".orbit-title")).opacity
  }));
  expect(Number(treatment.opacity)).toBeLessThanOrEqual(0.3);
  expect(treatment.filter).toContain("blur");
  expect(Number(treatment.titleOpacity)).toBe(1);
  await expectNoHorizontalOverflow(page);
});


test("all dashboard controls provide press feedback and a shared optional click sound", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  const soundToggle = page.locator(".ui-sound-toggle");
  await expect(soundToggle).toBeVisible();
  await expect(soundToggle).toHaveAttribute("aria-pressed", "true");
  const rootCard = page.locator('.dashboard-root-card[data-module-key="taj"]');
  await rootCard.dispatchEvent("pointerdown", { pointerType: "touch", button: 0 });
  await expect(rootCard).toHaveClass(/ui-press-feedback/);
  await soundToggle.click();
  await expect(soundToggle).toHaveAttribute("aria-pressed", "false");
  await expect(soundToggle).toContainText("صدا خاموش");
  await soundToggle.click();
  await expect(soundToggle).toHaveAttribute("aria-pressed", "true");
  await expectNoHorizontalOverflow(page);
});


test("specialist ALFA, GROWTH, and SMART workspaces expose their real entry points", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="alfa"]').click();
  await page.locator('.dashboard-child-card[data-module-key="alfa.proposals"]').click();
  await expect(page.locator("#module-content .loading")).toHaveCount(0,{timeout:15000});
  const contractForm=await findWorkspaceElement(page,'[data-entry-table="alfa_contracts"] .operational-form');
  await expect(contractForm).toBeVisible();
  await expect(contractForm.locator('[name="contract_title"]')).toBeVisible();
  await expect(contractForm.locator('[name="opportunity_id"]')).toBeVisible();
  const proposalForm=await findWorkspaceElement(page,'[data-entry-table="alfa_proposals"] .operational-form');
  await expect(proposalForm).toBeVisible();
  await page.locator(".orbit-back").click();
  await page.locator(".dashboard-level-back").click();

  await page.locator('.dashboard-root-card[data-module-key="growth"]').click();
  await page.locator('.dashboard-child-card[data-module-key="growth.health"]').click();
  await expect(page.locator("#module-content .loading")).toHaveCount(0,{timeout:15000});
  const growthWorkspace=await findWorkspaceElement(page,".growth-domain-workspace");
  await expect(growthWorkspace.locator(".growth-domain-metrics")).toBeVisible();
  await page.locator(".orbit-back").click();
  await page.locator(".dashboard-level-back").click();

  await page.locator('.dashboard-root-card[data-module-key="smart"]').click();
  await page.locator('.dashboard-child-card[data-module-key="smart.risks"]').click();
  await expect(page.locator("#module-content .loading")).toHaveCount(0,{timeout:15000});
  const smartWorkspace=await findWorkspaceElement(page,".smart-insights-workspace");
  await expect(smartWorkspace.locator(".smart-insights-risk-list")).toBeVisible();
  await expectNoHorizontalOverflow(page);
});


test("TAJ CRM reveals visit rows one at a time using only the final row-local add control", async ({ page }) => {
  await installSupabaseMock(page,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  const workspace=stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,true);
  const rows=workspace.locator(".crm-row-card");
  await expect(rows.first()).toBeVisible();
  await expect(rows.nth(1)).toBeHidden();
  await expect(workspace.locator(".crm-add-row-global")).toHaveCount(0);
  for(let index=0;index<19;index++){
    await rows.nth(index).getByRole("button",{name:/افزودن ردیف بعدی/}).click();
    await expect(rows.nth(index+1)).toBeVisible();
    await expect(rows.nth(index+1).locator(".crm-row-body")).toBeVisible();
  }
  await expect(rows.nth(19)).toBeVisible();
  await expect(rows.nth(19).getByRole("button",{name:/حداکثر ۲۰ ردیف/})).toBeDisabled();
});

test("TAJ CRM locks a second daily form after the current day is finalized", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.addInitScript(() => {
    window.__qaDailyFormHeaders = [{
      id: "test-daily-form-event",
      actor_id: "test-user",
      organization_id: "test-org",
      entity_table: "taj_crm_daily_forms",
      event_type: "taj_crm_daily_form_finalized",
      payload: { report_date: "2026-12-27", row_count: 2, rows: [] }
    }];
  });
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  const workspace = stage.locator(".crm-workspace");
  await waitForCrmClock(workspace, false);
  await expect(workspace.locator(".crm-daily-form-status")).toContainText("فرم روزانه امروز با 2 ردیف نهایی شده", { timeout: 15000 });
  await expect(workspace.locator(".crm-new-report-launch")).toBeDisabled();
  await expect(workspace.locator(".crm-history-launch")).toBeEnabled();
});

test("TAJ CRM captures separate conversion probability and creates a new customer profile", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  const workspace = stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,true);
  const row = workspace.locator(".crm-row-body:not(.hidden)").first();
  await workspace.locator('[name="crm_area_name"]').fill("یوسف‌آباد");
  await workspace.locator('[name="north_boundary"]').fill("شمال آزمایشی");
  await workspace.locator('[name="south_boundary"]').fill("جنوب آزمایشی");
  await workspace.locator('[name="east_boundary"]').fill("شرق آزمایشی");
  await workspace.locator('[name="west_boundary"]').fill("غرب آزمایشی");
  await row.locator('[name="cafe_name_0"]').fill("کافه مستقل آزمایشی");
  await row.locator('[name="phone_0"]').fill("09120000000");
  await row.locator('[name="manager_0"]').fill("مدیر آزمون");
  await row.locator('[name="manager_phone_0"]').fill("02112345678");
  await row.locator('[name="report_0"]').fill("خلاصه مذاکره برای آزمون احتمال تبدیل مشتری");
  await row.locator('[name="conversion_probability_0"]').selectOption("near_purchase");
  await expect(row.locator('[name="conversion_probability_0"]')).toHaveValue("near_purchase");
  await expect(row.locator('[name="cooperation_0"]')).toBeHidden();
  await expect(row.locator('[name="cafe_grade_0"]')).toBeHidden();
  await expect(row.locator('.crm-profile-link-toggle')).toBeHidden();
  await workspace.locator(".crm-form button[type=submit]").click();
  await expect(workspace.locator(".crm-review")).toBeVisible();
  await expect(workspace.locator(".crm-review")).toContainText("ساخت پرونده جدید");
  await expect(workspace.locator(".crm-review button.primary")).toBeEnabled();
  await workspace.locator(".crm-review button.primary").click();
  await expect.poll(() => page.evaluate(() => window.__qaCrmCommits.length)).toBe(1);
  const commit = await page.evaluate(() => window.__qaCrmCommits[0]);
  expect(commit.action).toBe("crm_daily_form_commit");
  expect(commit.report_date).toBe("2026-12-27");
  expect(commit.rows).toHaveLength(1);
  expect(commit.rows[0].cafe_id).toBeNull();
  expect(commit.rows[0].create_profile).toBe(true);
  expect(commit.rows[0].cafe.name).toBe("کافه مستقل آزمایشی");
  expect(commit.rows[0].cafe.phone).toBe("09120000000");
  expect(commit.rows[0].contact.phone).toBe("02112345678");
  expect(commit.rows[0].visit.report_text).toContain("خلاصه مذاکره");
  expect(commit.rows[0].visit.conversion_probability).toBe("near_purchase");
  expect(commit.territory.north_boundary).toBe("شمال آزمایشی");
  expect(commit.territory.south_boundary).toBe("جنوب آزمایشی");
  expect(commit.territory.east_boundary).toBe("شرق آزمایشی");
  expect(commit.territory.west_boundary).toBe("غرب آزمایشی");
  await expect(page.locator("#global-message")).toContainText("فرم روزانه به‌صورت اتمیک نهایی", { timeout: 15000 });
});


test("TAJ CRM prior standalone history remains visible without creating a duplicate customer", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  const workspace = stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,true);
  const row = workspace.locator(".crm-row-body:not(.hidden)").first();
  await workspace.locator('[name="crm_area_name"]').fill("یوسف‌آباد");
  await row.locator('[name="cafe_name_0"]').fill("کافه دارای سابقه");
  await row.locator('[name="report_0"]').fill("گزارش جدید برای مشتری دارای سابقه مستقل");
  await row.locator('[name="conversion_probability_0"]').selectOption("unknown");
  await workspace.locator(".crm-form button[type=submit]").click();
  await expect(workspace.locator(".crm-review button.primary")).toBeEnabled();
  await workspace.locator(".crm-review button.primary").click();
  await expect(page.locator("#global-message")).toContainText("فرم روزانه به‌صورت اتمیک نهایی", { timeout: 15000 });
  const historyStage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  const historyWorkspace=historyStage.locator(".crm-workspace");
  await historyWorkspace.locator(".crm-history-launch").click();
  await expect(historyWorkspace.locator(".crm-history-dialog")).toBeVisible();
  await historyWorkspace.locator('[name="history_filter_date"]').selectOption("۱۴۰۵-دی");
  await historyWorkspace.locator(".history-choice").filter({hasText:"دی"}).click();
  await historyWorkspace.locator(".history-day-choice").filter({hasText:/^۶ دی\s/}).click();
  await expect(historyWorkspace.locator(".history-cafe-choice")).toHaveCount(20);
  const standaloneRow=historyWorkspace.locator(".history-cafe-choice").filter({hasText:"مراجعه جدید با نیاز 50/50 برای تست محصول"}).first();
  await expect(standaloneRow).toContainText("کافه دارای سابقه");
  await expect(standaloneRow).toContainText("مراجعه جدید با نیاز 50/50 برای تست محصول");
});

test("SMART future mission stays scheduled until its Tehran due day", async ({ page }) => {
  await installSupabaseMock(page, true);
  await freezeTehranClock(page);
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="smart"]').click();
  await page.locator('.dashboard-child-card[data-module-key="smart.priorities"]').click();
  const prioritiesStage=await openTopLevelAction(page,"صف اقدام‌های اولویت‌دار");
  const missionCard=prioritiesStage.locator(".smart-insights-priority-card").filter({hasText:"مأموریت آینده آزمایشی"}).first();
  await expect(missionCard).toBeVisible();
  await expect(missionCard).toContainText("موعد آینده");
  await expect(missionCard).toContainText("مراجعه بعدی و پیگیری مشتری");
  const scheduledButton=missionCard.locator("button").filter({hasText:"برنامه‌ریزی‌شده"});
  await expect(scheduledButton).toBeDisabled();
  await expect(page.locator("#ad-mission-completion-dialog")).toHaveCount(0);
  await expect.poll(() => page.evaluate(() => window.__qaMissionCompletions.length)).toBe(0);
});

test("TAJ CRM next-visit registration schedules a mission for a new customer", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  const workspace = stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,true);
  const row = workspace.locator(".crm-row-body:not(.hidden)").first();
  await workspace.locator('[name="crm_area_name"]').fill("یوسف‌آباد");
  await row.locator('[name="cafe_name_0"]').fill("کافه مستقل دارای پیگیری");
  await row.locator('[name="phone_0"]').fill("09120000000");
  await row.locator('[name="manager_0"]').fill("مدیر پیگیری");
  await row.locator('[name="manager_phone_0"]').fill("02112345678");
  await row.locator('[name="report_0"]').fill("خلاصه مذاکره با پیگیری آینده");
  await row.locator('[name="conversion_probability_0"]').selectOption("unknown");
  await expect(row.locator('[name="followup_0"]')).toHaveAttribute("data-date-kind","date");
  await expect(row.locator(".jalali-calendar-trigger")).toBeVisible();
  await row.locator(".jalali-calendar-trigger").click();
  await expect(row.locator(".jalali-calendar-popover")).toBeVisible();
  await row.locator('[name="followup_0"]').fill("۱۴۰۵/۱۰/۰۷");
  await row.locator(".jalali-calendar-trigger").click();
  await row.locator(".crm-register-followup").click();
  await workspace.locator(".crm-form button[type=submit]").click();
  await expect(workspace.locator(".crm-review")).toContainText("ساخت پرونده جدید");
  await expect(workspace.locator(".crm-review button.primary")).toBeEnabled();
  await workspace.locator(".crm-review button.primary").click();
  await expect.poll(() => page.evaluate(() => window.__qaCrmCommits.length)).toBe(1);
  const commit = await page.evaluate(() => window.__qaCrmCommits[0]);
  expect(commit.action).toBe("crm_daily_form_commit");
  expect(commit.rows[0].cafe_id).toBeNull();
  expect(commit.rows[0].create_profile).toBe(true);
  expect(commit.rows[0].visit.conversion_probability).toBe("unknown");
  expect(commit.rows[0].followup).toBeTruthy();
  expect(commit.rows[0].followup.due_at).toContain("2026-12-28");
  await expect(page.locator("#global-message")).toContainText("فرم روزانه به‌صورت اتمیک نهایی", { timeout: 15000 });
});

test("TAJ CRM creates a profile when prior standalone history has no customer identity", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  const workspace = stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,true);
  const row = workspace.locator(".crm-row-body:not(.hidden)").first();
  await workspace.locator('[name="crm_area_name"]').fill("یوسف‌آباد");
  await row.locator('[name="cafe_name_0"]').fill("کافه دارای سابقه");
  // A historical report with no cafe_id is not a profile; create one new identity for this cafe.
  await row.locator('[name="report_0"]').fill("گزارش جدید برای مشتری دارای سابقه مستقل");
  await row.locator('[name="conversion_probability_0"]').selectOption("unknown");
  await workspace.locator(".crm-form button[type=submit]").click();
  await expect(workspace.locator(".crm-review")).toContainText("ساخت پرونده جدید");
  await expect(workspace.locator(".crm-review button.primary")).toBeEnabled();
  await workspace.locator(".crm-review button.primary").click();
  await expect.poll(() => page.evaluate(() => window.__qaCrmCommits.length)).toBe(1);
  const commit = await page.evaluate(() => window.__qaCrmCommits[0]);
  expect(commit.rows[0].create_profile).toBe(true);
  expect(commit.rows[0].cafe_id).toBeNull();
});

test("TAJ CRM automatically creates a profile for an unmatched new customer", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  const workspace = stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,true);
  const row = workspace.locator(".crm-row-body:not(.hidden)").first();
  await workspace.locator('[name="crm_area_name"]').fill("یوسف‌آباد");
  await row.locator('[name="cafe_name_0"]').fill("کافه تازه آزمایشی");
  await row.locator('[name="report_0"]').fill("گزارش با ساخت خودکار پرونده مشتری جدید");
  await row.locator('[name="conversion_probability_0"]').selectOption("unknown");
  await workspace.locator(".crm-form button[type=submit]").click();
  await expect(workspace.locator(".crm-review")).toContainText("ساخت پرونده جدید");
  await expect(workspace.locator(".crm-review button.primary")).toBeEnabled();
  await workspace.locator(".crm-review button.primary").click();
  await expect.poll(() => page.evaluate(() => window.__qaCrmCommits.length)).toBe(1);
  const commit = await page.evaluate(() => window.__qaCrmCommits[0]);
  expect(commit.rows[0].create_profile).toBe(true);
  expect(commit.rows[0].cafe_id).toBeNull();
  await expect(page.locator("#global-message")).toContainText("فرم روزانه به‌صورت اتمیک نهایی", { timeout: 15000 });
});


test("TAJ CRM matches an existing customer by Persian phone digits", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  const workspace=stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,true);
  await workspace.locator('[name="crm_area_name"]').fill("یوسف‌آباد");
  const row=workspace.locator(".crm-row-body:not(.hidden)").first();
  await row.locator('[name="cafe_name_0"]').fill("مشتری با شماره موجود");
  const phoneInput=row.locator('[name="phone_0"]');
  await phoneInput.fill("۰۹۱۲۳۴۵۶۷۸۹");
  await phoneInput.dispatchEvent("change");
  const identityDialog=workspace.locator('.crm-row-profile-chooser[aria-label="تأیید هویت کافه مشابه"]');
  await expect(identityDialog).toBeVisible();
  await expect(identityDialog).toContainText("کافه آزمایشی");
  await identityDialog.getByRole("button",{name:"تأیید؛ همین کافه است"}).click();
  await expect(row.locator('[name="cafe_name_0"]')).toHaveValue("کافه آزمایشی");
  await expect(workspace.locator(".crm-row-card").first().locator(".crm-row-profile-action")).toBeVisible();
  await expect(row.locator(".crm-profile-preview")).toContainText("test-cafe");
});

test("TAJ CRM profile selection uses the row-local two-option chooser", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  const workspace = stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,true);
  const row = workspace.locator(".crm-row-body:not(.hidden)").first();
  await workspace.locator(".crm-row-card").first().locator(".crm-row-profile-action").click();
  const chooser = workspace.locator(".crm-row-profile-chooser[open]");
  await expect(chooser).toBeVisible();
  await expect(chooser.locator(".crm-row-choose-existing")).toBeVisible();
  await expect(chooser.locator(".crm-row-create-new")).toBeVisible();
  await expect(chooser.locator(".crm-customer-profile-close")).toBeVisible();
  await chooser.locator(".crm-customer-profile-close").click();
  await expect(chooser).toBeHidden();
});




test("TAJ customer registration uses a separate preview-confirm dialog and atomic profile RPC", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-customer-register-launch").click();
  const dialog=stage.locator(".crm-customer-register-dialog");
  await expect(dialog).toBeVisible();
  await dialog.locator('[name="name"]').fill("کافه ثبت مستقل آزمون");
  await dialog.locator('[name="phone"]').fill("09121112233");
  await dialog.locator('[name="neighborhood"]').fill("یوسف‌آباد");
  await dialog.locator('[name="address"]').fill("تهران، یوسف‌آباد، خیابان نمونه");
  await dialog.locator('[name="needs_summary"]').fill("اسپرسو ۵۰/۵۰");
  await dialog.locator('[name="manager_name"]').fill("مدیر آزمون");
  await dialog.locator('[name="manager_phone"]').fill("09124445566");
  await dialog.locator(".crm-customer-register-form button[type=submit]").click();
  await expect(dialog.locator(".crm-customer-register-preview")).toContainText("کافه ثبت مستقل آزمون");
  const confirm=dialog.getByRole("button",{name:"تأیید نهایی و ثبت پروفایل"});
  await expect(confirm).toBeEnabled();
  await confirm.click();
  await expect.poll(()=>page.evaluate(()=>window.__qaCustomerProfiles.length)).toBe(1);
  const request=await page.evaluate(()=>window.__qaCustomerProfiles[0]);
  expect(request.name).toBe("alfa_dragon_create_customer_profile");
  expect(request.args.p_organization_id).toBe("test-org");
  expect(request.args.p_cafe).toMatchObject({name:"کافه ثبت مستقل آزمون",neighborhood:"یوسف‌آباد",cooperation_status:"negotiation"});
  expect(request.args.p_contact).toMatchObject({full_name:"مدیر آزمون",phone:"09124445566"});
  await expect.poll(()=>page.evaluate(()=>window.__qaCrmCommits.length)).toBe(0);
  await expect(dialog).not.toBeVisible();
  await expect(stage.locator(".crm-customer-list-dialog")).toBeVisible();
});

test("TAJ manual customer registration confirms an existing cafe identity before creating a profile", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true, false);
  await page.setViewportSize({ width:390,height:844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-customer-register-launch").click();
  const dialog=stage.locator(".crm-customer-register-dialog");
  await dialog.locator('[name="name"]').fill("کافه آزمایشی");
  await dialog.locator(".crm-customer-register-form button[type=submit]").click();
  const identity=dialog.locator(".crm-manual-identity-dialog");
  await expect(identity).toBeVisible();
  await expect(identity).toContainText("test-cafe");
  await expect(identity).toContainText("شماره‌های تماس");
  await identity.getByRole("button",{name:"تأیید؛ همین کافه است"}).click();
  await expect(dialog).not.toBeVisible();
  await expect.poll(()=>page.evaluate(()=>window.__qaCustomerProfiles.length)).toBe(0);
});

test("TAJ manual customer registration creates a separate cafe only after rejecting a similar profile", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true, false);
  await page.setViewportSize({ width:390,height:844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-customer-register-launch").click();
  const dialog=stage.locator(".crm-customer-register-dialog");
  await dialog.locator('[name="name"]').fill("کافه آزمایشی");
  await dialog.locator('[name="phone"]').fill("09121112233");
  await dialog.locator(".crm-customer-register-form button[type=submit]").click();
  const identity=dialog.locator(".crm-manual-identity-dialog");
  await expect(identity).toBeVisible();
  await identity.getByRole("button",{name:"عدم تأیید؛ کافه جدید است"}).click();
  await expect(dialog.locator(".crm-customer-register-preview")).toContainText("کافه آزمایشی");
  await dialog.getByRole("button",{name:"تأیید نهایی و ثبت پروفایل"}).click();
  await expect.poll(()=>page.evaluate(()=>window.__qaCustomerProfiles.length)).toBe(1);
  const request=await page.evaluate(()=>window.__qaCustomerProfiles[0]);
  expect(request.args.p_cafe.name).toBe("کافه آزمایشی");
});

test("TAJ customer registration restores an interrupted local draft without writing to Supabase", async ({ page }) => {
  await installSupabaseMock(page,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  let stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-customer-register-launch").click();
  let dialog=stage.locator(".crm-customer-register-dialog");
  await expect(dialog).toBeVisible();
  await dialog.locator('[name="name"]').fill("کافه پیش‌نویس ثبت");
  await dialog.locator('[name="city"]').fill("تهران");
  await dialog.locator('[name="monthly_consumption_kg"]').fill("4.5");
  await dialog.locator('[name="manager_name"]').fill("مدیر پیش‌نویس");
  await expect(dialog.locator(".crm-customer-register-draft-status")).toContainText("پیش‌نویس خودکار ذخیره شد",{timeout:15000});
  await page.waitForTimeout(300);
  await page.reload();
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM",{timeout:15000});
  stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-customer-register-launch").click();
  dialog=stage.locator(".crm-customer-register-dialog");
  await expect(dialog.locator('[name="name"]')).toHaveValue("کافه پیش‌نویس ثبت",{timeout:15000});
  await expect(dialog.locator('[name="monthly_consumption_kg"]')).toHaveValue("4.5");
  await expect(dialog.locator('[name="manager_name"]')).toHaveValue("مدیر پیش‌نویس");
  await expect.poll(()=>page.evaluate(()=>window.__qaCustomerProfiles.length)).toBe(0);
});

test("TAJ CRM global PDF preview selects a Jalali month and sends an exact date scope", async ({ page }) => {
  await installSupabaseMock(page,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-history-launch").click();
  await stage.locator(".crm-history-pdf-scope-launch").click();
  const scope=page.locator(".crm-history-pdf-scope-dialog");
  await expect(scope).toBeVisible();
  await scope.locator(".crm-history-pdf-scope-month").selectOption("10");
  await scope.getByRole("button",{name:"پیش‌نمایش محدوده"}).click();
  await expect(scope.locator(".crm-history-pdf-scope-preview")).toContainText("تا");
  await scope.getByRole("button",{name:"تأیید نهایی و ساخت PDF"}).click();
  await expect.poll(()=>page.evaluate(()=>window.__qaPdfRequests.some(request=>request.name==="request_taj_crm_report_pdf"))).toBe(true);
  const request=await page.evaluate(()=>window.__qaPdfRequests.find(item=>item.name==="request_taj_crm_report_pdf"));
  expect(request.args.p_organization_id).toBe("test-org");
  expect(request.args.p_confirm).toBe(true);
  expect(request.args.p_from_date).toMatch(/^2026-/);
  expect(request.args.p_to_date).toMatch(/^2026-|^2027-/);
  expect(request.args.p_to_date>request.args.p_from_date).toBe(true);
  await expect.poll(()=>page.evaluate(()=>window.__qaPdfProcesses.length)).toBe(1);
  await expect(page.locator("#ad-pdf-dialog")).toBeVisible({timeout:15000});
});

test("TAJ sales range PDF includes only the selected Jalali date interval", async ({ page }) => {
  await installSupabaseMock(page,true,null,false,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.sales"]').click();
  const workspace=page.locator(".taj-sales-workspace");
  await workspace.locator(".taj-sales-open-report").click();
  await expect(workspace.locator(".taj-sales-report-range")).toBeVisible({timeout:15000});
  await workspace.locator('[name="sales_report_from"]').fill("1405/06/01");
  await workspace.locator('[name="sales_report_to"]').fill("1405/06/31");
  await workspace.locator(".taj-sales-report-range button[type=submit]").click();
  const pdfButton=workspace.locator(".taj-sales-range-pdf");
  await expect(pdfButton).toBeVisible({timeout:15000});
  await pdfButton.click();
  const confirm=page.locator(".ad-pdf-confirm-dialog");
  await expect(confirm).toBeVisible();
  await confirm.getByRole("button",{name:"تأیید نهایی و ساخت PDF"}).click();
  await expect.poll(()=>page.evaluate(()=>window.__qaPdfRequests.some(request=>request.name==="request_taj_sales_report_pdf"))).toBe(true);
  const request=await page.evaluate(()=>window.__qaPdfRequests.find(item=>item.name==="request_taj_sales_report_pdf"));
  expect(request.args.p_organization_id).toBe("test-org");
  expect(request.args.p_from_date).toMatch(/^2026-/);
  expect(request.args.p_to_date).toMatch(/^2026-|^2027-/);
  expect(request.args.p_cafe_id).toBeNull();
  expect(request.args.p_confirm).toBe(true);
  await expect.poll(()=>page.evaluate(()=>window.__qaPdfProcesses.length)).toBe(1);
  await expect(page.locator("#ad-pdf-dialog")).toBeVisible({timeout:15000});
});

test("TAJ customer card photo upload persists locally across CRM reload", async ({ page }) => {
  await page.setViewportSize({width:390,height:844});
  await installSupabaseMock(page,true,false,false,true);
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-customer-list-launch").click();
  const card=stage.locator(".crm-customer-card").filter({hasText:"Taste"}).first();
  await expect(card).toBeVisible({timeout:15000});
  await expect(card.locator(".crm-customer-photo-add")).toBeVisible();
  await card.locator(".crm-customer-photo-input").setInputFiles({
    name:"customer-profile.png",
    mimeType:"image/png",
    buffer:Buffer.from("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/r4sAAAAASUVORK5CYII=","base64")
  });
  await expect(page.locator("#global-message")).toContainText("تصویر Taste روی همین دستگاه ذخیره شد.",{timeout:10000});
  await expect(card.locator(".crm-customer-avatar img")).toBeVisible({timeout:10000});
  await page.reload();
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM",{timeout:15000});
  const restoredStage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await restoredStage.locator(".crm-customer-list-launch").click();
  const restoredCard=restoredStage.locator(".crm-customer-card").filter({hasText:"Taste"}).first();
  await expect(restoredCard.locator(".crm-customer-avatar img")).toBeVisible({timeout:10000});
});

test("TAJ customer profile opens a prefilled new invoice for the selected customer", async ({ page }) => {
  await installSupabaseMock(page,true,null,false,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-customer-list-launch").click();
  const customer=stage.locator(".crm-customer-card").filter({hasText:"Taste"}).first();
  await expect(customer).toBeVisible({timeout:15000});
  const customerId=await customer.getAttribute("data-customer-id");
  await customer.click();
  const profile=page.locator(".crm-customer-profile-dialog");
  await expect(profile.getByRole("button",{name:/فاکتور جدید/})).toBeVisible({timeout:15000});
  await profile.getByRole("button",{name:/فاکتور جدید/}).click();
  await expect(page.locator(".taj-sales-workspace")).toBeVisible({timeout:15000});
  await expect(page.locator('select[name="sales_cafe_id"]')).toHaveValue(customerId);
});

test("TAJ customer directory searches normalized Persian names and opens Taste invoice details", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-customer-list-launch").click();
  const directory=stage.locator(".crm-customer-directory");
  await expect(directory).toBeVisible();
  await expect(directory).toContainText("Taste");
  const search=directory.locator(".crm-customer-search");
  await search.fill("کافه یاس");
  await expect(directory.locator(".crm-customer-card")).toHaveCount(1);
  await expect(directory.locator(".crm-customer-card")).toContainText("کافه ياس");
  await search.fill("");
  await directory.locator(".crm-customer-status-filter").selectOption("semi");
  await expect(directory.locator(".crm-customer-card")).toHaveCount(1);
  await directory.locator(".crm-customer-status-filter").selectOption("all");
  for (const [name,expected] of [["Taste","active"],["کافه ياس","semi"],["کافه آزمایشی","inactive"]]) {
    const card=directory.locator(".crm-customer-card").filter({hasText:name});
    const strip=card.locator(".crm-customer-status-strip");
    await expect(strip.locator(".crm-customer-status-option")).toHaveCount(3);
    await expect(strip.locator(".crm-customer-status-option").first()).toHaveCSS("white-space","nowrap");
    await expect(strip.locator(".crm-customer-status-option").first()).toHaveCSS("display","flex");
    await expect(strip.evaluate(el=>getComputedStyle(el).gridTemplateColumns.split(" ").length)).resolves.toBe(3);
    await expect(strip.locator(".crm-customer-status-option.is-selected.is-"+expected)).toHaveCount(1);
  }
  await search.fill("tASTE");
  await expect(directory.locator(".crm-customer-card")).toHaveCount(1);
  const taste=directory.locator(".crm-customer-card").filter({hasText:"Taste"});
  await expect(taste).toContainText("آقای مدیر تست");
  const statusStrip=taste.locator(".crm-customer-status-strip");
  await expect(statusStrip.locator(".crm-customer-status-option")).toHaveCount(3);
  await expect(statusStrip.locator(".crm-customer-status-option.is-selected")).toHaveCount(1);
  await expect(statusStrip).toContainText("فعال");
  await expect(statusStrip).toContainText("نیمه‌فعال");
  await expect(statusStrip).toContainText("غیرفعال");
  await expect(taste.locator(".crm-customer-edit")).toBeVisible();
  await expect(taste.locator(".crm-customer-edit")).toHaveAttribute("aria-label",/ویرایش اطلاعات/);
  await taste.click();
  const profile=directory.locator(".crm-customer-profile-panel");
  await expect(profile).toContainText("محدوده نارمک");
  await expect(profile).toContainText("شماره تماس: 09120000000");
  await expect(profile).not.toContainText("taste@example.invalid");
  await expect(profile).toContainText("نیازها: اسپرسو و قهوه ترکیبی");
  await expect(profile).not.toContainText("مشاهده سوابق گزارشات");
  await expect(profile.locator(".crm-customer-invoice-row")).toHaveCount(2);
  await expect(profile.locator(".crm-customer-profile-content")).toContainText("سوابق سفارشات و فاکتورها");
  const firstInvoice=profile.locator(".crm-customer-invoice-row").filter({hasText:"14051"}).first();
  await firstInvoice.locator("button").click();
  const detail=firstInvoice.locator("xpath=following-sibling::div[contains(@class,'crm-customer-invoice-detail')][1]");
  await expect(detail).toBeVisible();
  await expect(detail).toContainText("قهوه ۵۰/۵۰");
  await expect(detail).toContainText("مدیر: آقای مدیر تست");
  await expect(detail).toContainText("تماس: 09120000000");
  await expect(detail).toContainText("۲٬۵۰۰٬۰۰۰");
  const pdfButton=detail.getByRole("button",{name:"ساخت PDF و دانلود همین فاکتور"});
  await expect(pdfButton).toBeVisible();
  await pdfButton.click();
  const invoicePdfConfirm=page.locator(".ad-pdf-confirm-dialog");
  await expect(invoicePdfConfirm).toBeVisible();
  await invoicePdfConfirm.getByRole("button",{name:"تأیید نهایی و ساخت PDF"}).click();
  await expect.poll(()=>page.evaluate(()=>window.__qaPdfRequests.some(request=>request.name==="request_taj_invoice_pdf"))).toBe(true);
  await expect.poll(()=>page.evaluate(()=>window.__qaPdfProcesses.length)).toBe(1);
  const pdfDialog=page.locator("#ad-pdf-dialog");
  await expect(pdfDialog).toBeVisible();
  await pdfDialog.locator("[data-pdf-cancel]").first().click();
  await expect(pdfDialog).not.toBeVisible();
  page.on("dialog",async dialog=>{
    if(dialog.type()==="prompt")await dialog.accept("اصلاح با فاکتور جایگزین");
    else await dialog.accept();
  });
  await detail.getByRole("button",{name:"ابطال کنترل‌شده فاکتور"}).click();
  await expect.poll(()=>page.evaluate(()=>window.__qaInvoiceVoids.length)).toBe(1);
  const voidRequest=await page.evaluate(()=>window.__qaInvoiceVoids[0]);
  expect(voidRequest.name).toBe("alfa_dragon_void_invoice");
  expect(voidRequest.args).toMatchObject({p_invoice_id:"taste-invoice-1",p_reason:"اصلاح با فاکتور جایگزین",p_confirm:true});
  await expect(profile).toContainText("ابطال‌شده");
  await expect(profile).toContainText("علت ابطال: اصلاح با فاکتور جایگزین");
  const voidDetail=profile.locator(".crm-customer-invoice-detail").filter({hasText:"علت ابطال: اصلاح با فاکتور جایگزین"});
  await expect(voidDetail.getByRole("button",{name:"ساخت PDF و دانلود همین فاکتور"})).toHaveCount(0);
  await expectNoHorizontalOverflow(page);
});

test("TAJ actions submodule lists overdue real-source fixtures and opens a dismissible detail panel", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.actions"]').click();
  await expect(page.locator("#module-content .loading")).toHaveCount(0,{timeout:15000});
  const workspace=await findWorkspaceElement(page,".taj-actions-workspace");
  await expect(workspace).toBeVisible();
  await expect(workspace.locator(".crm-overdue-item").first()).toBeVisible();
  await workspace.locator(".crm-overdue-item").first().click();
  await expect(workspace.locator(".crm-overdue-panel")).toBeVisible();
  await workspace.locator(".crm-overdue-panel .crm-customer-profile-close").click();
  await expect(workspace.locator(".crm-overdue-dialog")).toBeHidden();
});


test("home dashboard displays live monthly and daily TAJ sales against the Jalali target", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  const summary=page.locator(".dashboard-sales-target-card");
  await expect(summary).toBeVisible();
  await expect(summary).toContainText("۲۶٪");
  await expect(summary).toContainText("۱۳۰٬۰۰۰٬۰۰۰ تومان");
  await expect(summary).toContainText("۵۰۰٬۰۰۰٬۰۰۰ تومان");
});


test("module navigation ignores edge taps and scroll-like touch movement", async ({ page }) => {
  await installSupabaseMock(page,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  const card=page.locator('.dashboard-root-card[data-module-key="taj"]');
  const rect=await card.boundingBox();
  expect(rect).toBeTruthy();
  const dispatchTouch = async (type, point) => card.evaluate((element, payload) => {
    const event = payload.type === "click"
      ? new MouseEvent("click", { bubbles: true, cancelable: true, detail: 1, clientX: payload.x, clientY: payload.y })
      : new PointerEvent(payload.type, { bubbles: true, cancelable: true, pointerType: "touch", pointerId: 17, isPrimary: true, button: 0, clientX: payload.x, clientY: payload.y });
    element.dispatchEvent(event);
  }, { type, x: point.x, y: point.y });
  const edge={x:rect.x+1,y:rect.y+rect.height/2};
  await dispatchTouch("pointerdown",edge);
  await dispatchTouch("pointerup",edge);
  await dispatchTouch("click",edge);
  await expect(page.locator("#module-panel")).toBeHidden();

  const center={x:rect.x+rect.width/2,y:rect.y+rect.height/2};
  await dispatchTouch("pointerdown",center);
  await dispatchTouch("pointermove",{x:center.x+18,y:center.y+18});
  await dispatchTouch("pointerup",{x:center.x+18,y:center.y+18});
  await dispatchTouch("click",{x:center.x+18,y:center.y+18});
  await expect(page.locator("#module-panel")).toBeHidden();

  await dispatchTouch("pointerdown",center);
  await dispatchTouch("pointerup",center);
  await dispatchTouch("click",center);
  await expect(page.locator('.dashboard-child-card[data-module-key="taj.crm"]')).toBeVisible();
  await expect(page.locator("#module-panel")).toBeHidden();
});


test("TAJ home target shortcut opens one editor and saves a verified target", async ({ page }) => {
  await installSupabaseMock(page,true);
  await page.goto("http://127.0.0.1:4173/");
  await expect(page.locator("#app-view")).toBeVisible();
  const homeCreate=page.locator(".dashboard-sales-target-card .dashboard-target-create");
  await expect(homeCreate).toBeVisible({timeout:15000});
  await homeCreate.click();
  const targetDialog=page.locator(".crm-target-dialog");
  await expect(targetDialog).toBeVisible({timeout:15000});
  await expect(page.locator('[role="dialog"][aria-modal="true"]:visible')).toHaveCount(1);
  const amount=targetDialog.locator(".crm-target-amount");
  await amount.fill("650000000");
  await targetDialog.getByRole("button",{name:"پیش‌نمایش تارگت"}).click();
  await expect(targetDialog.locator(".crm-target-preview")).toBeVisible();
  const confirm=targetDialog.getByRole("button",{name:"تأیید نهایی و ثبت تارگت"});
  await expect(confirm).toBeEnabled();
  await confirm.click();
  await expect(targetDialog).toBeHidden();
  const writes=await page.evaluate(()=>window.__qaTargetWrites);
  expect(writes).toHaveLength(1);
  expect(writes[0].target_amount_toman).toBe(650000000);
  expect(writes[0].organization_id).toBe("test-org");
  expect(writes[0].user_id).toBe("test-user");
});

test("TAJ active CRM workspace is restored after a full page reload", async ({ page }) => {
  await installSupabaseMock(page,true);
  await page.goto("http://127.0.0.1:4173/");
  await expect(page.locator("#app-view")).toBeVisible();
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM");
  await page.evaluate(()=>window.scrollTo(0,450));
  await page.waitForTimeout(350);
  const saved=await page.evaluate(()=>JSON.parse(localStorage.getItem("alfa-dragon-navigation-state-v1")||"null"));
  expect(saved.path).toEqual(["taj","taj.crm"]);
  expect(saved.scrollY).toBeGreaterThan(0);
  await page.reload();
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM",{timeout:15000});
  await expect(page.locator("#module-panel")).toBeVisible();
  await expect.poll(()=>page.evaluate(()=>window.scrollY)).toBeGreaterThan(0);
});


test("TAJ CRM local draft survives closing and a full page reload", async ({ page }) => {
  await installSupabaseMock(page,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  let stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  let workspace=stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,false);
  await workspace.locator(".crm-new-report-launch").click();
  let dialog=workspace.locator(".crm-new-report-window");
  await expect(dialog).toBeVisible();
  const row=dialog.locator(".crm-row-body:not(.hidden)").first();
  await dialog.locator('[name="crm_area_name"]').fill("یوسف‌آباد");
  await row.locator('[name="cafe_name_0"]').fill("کافه پیش‌نویس آزمایشی");
  await row.locator('[name="report_0"]').fill("پیش‌نویس برای آزمون بازیابی پس از خروج");
  await row.locator('[name="conversion_probability_0"]').selectOption("unknown");
  await dialog.locator(".crm-save-draft-button").click();
  await expect(dialog.locator(".crm-draft-status")).toContainText("پیش‌نویس ذخیره شد");
  const count=await page.evaluate(()=>new Promise(resolve=>{
    const req=indexedDB.open("alfa-dragon-local-workspace",2);
    req.onsuccess=()=>{const db=req.result;const tx=db.transaction("taj-crm-report-drafts","readonly");const q=tx.objectStore("taj-crm-report-drafts").getAll();q.onsuccess=()=>resolve(q.result.length);q.onerror=()=>resolve(-1);};
    req.onerror=()=>resolve(-1);
  }));
  expect(count).toBe(1);
  await dialog.locator(".crm-new-report-window-close").click();
  await expect(dialog).toBeHidden();
  await page.reload();
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM",{timeout:15000});
  stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  workspace=stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,false);
  await workspace.locator(".crm-new-report-launch").click();
  dialog=workspace.locator(".crm-new-report-window");
  await expect(dialog.locator(".crm-saved-drafts")).toContainText("یوسف‌آباد");
  await dialog.locator(".crm-resume-draft").click();
  await expect(dialog.locator('[name="cafe_name_0"]')).toHaveValue("کافه پیش‌نویس آزمایشی");
  await expect(dialog.locator('[name="report_0"]')).toHaveValue("پیش‌نویس برای آزمون بازیابی پس از خروج");
});


test("specialist module one-character draft persists locally without timeout and restores after reload", async ({ page }) => {
  await installSupabaseMock(page,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="alfa"]').click();
  await page.locator('.dashboard-child-card[data-module-key="alfa.proposals"]').click();
  await expect(page.locator("#module-content .loading")).toHaveCount(0,{timeout:15000});
  const field=await findWorkspaceElement(page,'[data-entry-table="alfa_contracts"] [name="contract_title"]');
  await field.fill("X");
  await expect(page.locator(".workspace-draft-button")).toContainText("پیش‌نویس",{timeout:10000});
  await page.waitForTimeout(500);
  const saved=await page.evaluate(()=>new Promise(resolve=>{
    const req=indexedDB.open("alfa-dragon-local-workspace",2);
    req.onsuccess=()=>{
      const tx=req.result.transaction("taj-crm-report-drafts","readonly");
      const get=tx.objectStore("taj-crm-report-drafts").getAll();
      get.onsuccess=()=>resolve((get.result||[]).find(item=>item.module_key==="alfa.proposals")||null);
      get.onerror=()=>resolve(null);
    };
    req.onerror=()=>resolve(null);
  }));
  expect(saved).toBeTruthy();
  expect(saved.fields.some(item=>item.value==="X")).toBe(true);
  expect(saved.expires_at).toBeUndefined();
  await page.reload();
  await expect(page.locator("#module-title")).toBeVisible({timeout:15000});
  const restored=await findWorkspaceElement(page,'[data-entry-table="alfa_contracts"] [name="contract_title"]');
  await expect(restored).toHaveValue("X");
  await expect(page.locator(".workspace-draft-button")).toContainText("پیش‌نویس");
});


test("TAJ CRM customer profile actions and three-state activity editor are visible and functional", async ({ page }) => {
  await installSupabaseMock(page,true,null,false,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await expect(stage.locator(".crm-customer-register-launch")).toBeVisible();
  await expect(stage.locator(".crm-customer-list-launch")).toBeVisible();
  await stage.locator(".crm-customer-list-launch").click();
  const card=stage.locator(".crm-customer-card").filter({hasText:"Taste"}).first();
  await expect(card).toBeVisible();
  const statusStrip=card.locator(".crm-customer-status-strip");
  await expect(statusStrip.locator(".crm-customer-status-option")).toHaveCount(3);
  await expect(statusStrip.locator(".crm-customer-status-option.is-selected")).toHaveCount(1);
  await expect(statusStrip.locator(".crm-customer-status-option")).toHaveCount(3);
  await statusStrip.getByRole("button",{name:/نیمه‌فعال/}).click();
  const statusEditor=stage.locator(".crm-customer-identity-editor .crm-customer-edit-form");
  await expect(statusEditor.locator('[name="cooperation_status"]')).toHaveValue("negotiation");
  await stage.locator(".crm-customer-identity-editor .crm-customer-profile-close").click();
  await card.locator(".crm-customer-edit").click();
  const form=stage.locator(".crm-customer-identity-editor .crm-customer-edit-form");
  const status=form.locator('[name="cooperation_status"]');
  await expect(status).toBeVisible();
  await expect(status.locator("option")).toHaveCount(3);
  await status.selectOption("temporarily_paused");
  await form.getByRole("button",{name:"پیش‌نمایش تغییرات"}).click();
  await expect(form.locator(".crm-customer-edit-preview")).toContainText("temporarily_paused");
});

test("TAJ customer identity profile keeps a one-character local draft when the editor is reopened", async ({ page }) => {
  await installSupabaseMock(page,true,null,false,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-customer-list-launch").click();
  const card=stage.locator(".crm-customer-card").filter({hasText:"Taste"}).first();
  await expect(card).toBeVisible({timeout:15000});
  await card.locator(".crm-customer-edit").click();
  let form=page.locator(".crm-customer-identity-editor .crm-customer-edit-form");
  await expect(form).toBeVisible();
  await form.locator('[name="name"]').fill("X");
  await form.locator('[name="city"]').fill("تهران");
  await form.locator('[name="monthly_consumption_kg"]').fill("3.5");
  await form.locator('[name="current_supplier"]').fill("تأمین‌کننده آزمون");
  await form.locator('[name="notes"]').fill("یادداشت پرونده");
  await expect(form.locator(".crm-customer-edit-draft")).toContainText("X",{timeout:15000});
  await page.waitForTimeout(300);
  await form.locator('button[type="submit"]').click();
  await expect(form.locator(".crm-customer-edit-preview")).toContainText('"monthly_consumption_kg": 3.5');
  await page.reload();
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM",{timeout:15000});
  await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  // The active profile editor is restored automatically; do not open it a second time.
  form=page.locator(".crm-customer-identity-editor .crm-customer-edit-form");
  await expect(form).toBeVisible({timeout:15000});
  await expect(form.locator('[name="name"]')).toHaveValue("X",{timeout:15000});
  await expect(form.locator('[name="monthly_consumption_kg"]')).toHaveValue("3.5");
  await expect(form.locator('[name="current_supplier"]')).toHaveValue("تأمین‌کننده آزمون");
  await expect(form.locator('[name="notes"]')).toHaveValue("یادداشت پرونده");
});


test("TAJ CRM reopens the exact interrupted report form and restores its latest values after reload", async ({ page }) => {
  await installSupabaseMock(page,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  const workspace=stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,false);
  await workspace.locator(".crm-new-report-launch").click();
  const dialog=workspace.locator(".crm-new-report-window");
  await dialog.locator('[name="crm_area_name"]').fill("یوسف‌آباد");
  const row=dialog.locator(".crm-row-body:not(.hidden)").first();
  await row.locator('[name="cafe_name_0"]').fill("X");
  await row.locator('[name="report_0"]').fill("یادداشت ناتمام");
  await page.waitForTimeout(600);
  await expect.poll(()=>page.evaluate(()=>{
    try{
      const marker=JSON.parse(localStorage.getItem("alfa-dragon-taj-crm-active-report-v1")||"null");
      return marker?.userId==="test-user"&&Boolean(marker?.draftId);
    }catch(_){return false;}
  }),{timeout:10000}).toBe(true);
  await page.reload();
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM",{timeout:15000});
  const restoredStage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  const restored=restoredStage.locator(".crm-new-report-window");
  await expect(restored).toBeVisible({timeout:15000});
  await expect(restored.locator('[name="crm_area_name"]')).toHaveValue("یوسف‌آباد");
  await expect(restored.locator('[name="cafe_name_0"]')).toHaveValue("X");
  await expect(restored.locator('[name="report_0"]')).toHaveValue("یادداشت ناتمام");
});


test("each PDF download opens a browser save picker while reusing the already generated document", async ({ page }) => {
  await installSupabaseMock(page,true);
  await page.addInitScript(() => {
    window.__qaSavePickerCalls=[];
    Object.defineProperty(window,"showSaveFilePicker",{configurable:true,value:async options=>{
      window.__qaSavePickerCalls.push(options);
      return {
        name:options.suggestedName,
        createWritable:async()=>({write:async()=>{},close:async()=>{}})
      };
    }});
    Object.defineProperty(window,"showDirectoryPicker",{configurable:true,value:undefined});
  });
  await page.route("http://127.0.0.1:4173/qa-report.pdf",route=>route.fulfill({
    status:200,contentType:"application/pdf",
    body:"%PDF-1.4\n1 0 obj<</Type/Catalog>>endobj\ntrailer<</Root 1 0 R>>\n%%EOF"
  }));
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  const workspace=stage.locator(".crm-workspace");
  await waitForCrmClock(workspace,true);
  await workspace.locator(".crm-new-report-window-close").click();
  await workspace.locator(".crm-history-launch").click();
  const exports=workspace.locator(".crm-pdf-exports");
  await revealAncestors(exports);
  const button=exports.getByRole("button",{name:"ساخت PDF: گزارش‌های ویزیت"});
  await button.click();
  const confirmDialog=page.locator(".ad-pdf-confirm-dialog");
  await confirmDialog.getByRole("button",{name:"تأیید نهایی و ساخت PDF"}).click();
  const dialog=page.locator("#ad-pdf-dialog");
  await expect(dialog).toBeVisible({timeout:15000});
  await dialog.locator("#ad-pdf-save").click();
  await expect.poll(()=>page.evaluate(()=>window.__qaSavePickerCalls.length)).toBe(1);
  await dialog.locator("#ad-pdf-save").click();
  await expect.poll(()=>page.evaluate(()=>window.__qaSavePickerCalls.length)).toBe(2);
  const names=await page.evaluate(()=>window.__qaSavePickerCalls.map(item=>item.suggestedName));
  expect(names[0]).toMatch(/\.pdf$/i);
  expect(names[1]).toMatch(/\.pdf$/i);
  expect(names[0]).not.toBe(names[1]);
  expect(await page.evaluate(()=>window.__qaPdfProcesses.length)).toBe(1);
  await dialog.locator("[data-pdf-cancel]").first().click();
});


test("owner password reset request uses Supabase Auth and does not reveal account existence", async ({ page }) => {
  await installSupabaseMock(page,false);
  await page.goto("/");
  await page.locator("#email").fill("qa@example.invalid");
  await page.locator("#forgot-owner-password").click();
  await expect(page.locator("#login-message")).toContainText("اگر حسابی با این ایمیل ثبت شده باشد");
  const requests=await page.evaluate(()=>window.__qaPasswordResetRequests);
  expect(requests).toHaveLength(1);
  expect(requests[0].email).toBe("qa@example.invalid");
  expect(requests[0].options.redirectTo).toContain("/"); 
});

test("Supabase PASSWORD_RECOVERY event validates and updates the new owner password", async ({ page }) => {
  await installSupabaseMock(page,true);
  await page.goto("/#access_token=qa-recovery&type=recovery");
  const recovery=page.locator("#password-recovery-view");
  await expect(recovery).toBeVisible();
  await page.locator("#recovery-password").fill("short");
  await page.locator("#recovery-password-confirm").fill("short");
  await page.locator("#password-recovery-form").locator('button[type="submit"]').click();
  await expect(page.locator("#password-recovery-message")).toContainText("حداقل ۱۲ نویسه");
  expect(await page.evaluate(()=>window.__qaPasswordUpdates.length)).toBe(0);
  await page.locator("#recovery-password").fill("AlfaDragon!2026");
  await page.locator("#recovery-password-confirm").fill("AlfaDragon!2025");
  await page.locator("#password-recovery-form").locator('button[type="submit"]').click();
  await expect(page.locator("#password-recovery-message")).toContainText("دو رمز یکسان نیستند");
  expect(await page.evaluate(()=>window.__qaPasswordUpdates.length)).toBe(0);
  await page.locator("#recovery-password").fill("AlfaDragon!2026");
  await page.locator("#recovery-password-confirm").fill("AlfaDragon!2026");
  await page.locator("#password-recovery-form").locator('button[type="submit"]').click();
  await expect(page.locator("#login-form")).toBeVisible();
  expect(await page.evaluate(()=>window.__qaPasswordUpdates)).toEqual([{password:"AlfaDragon!2026"}]);
  expect(await page.evaluate(()=>window.__qaSignOuts.length)).toBe(1);
});


test("TAJ CRM exposes the customer actions and all three lifecycle indicators visibly on cards", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  await expect(stage.locator(".crm-customer-register-launch")).toBeVisible();
  await expect(stage.locator(".crm-customer-list-launch")).toBeVisible();
  await stage.locator(".crm-customer-list-launch").click();
  const directory = stage.locator(".crm-customer-list-dialog");
  await expect(directory).toBeVisible();
  const card = directory.locator(".crm-customer-card").first();
  await expect(card).toBeVisible();
  const strip = card.locator(".crm-customer-status-strip");
  await expect(strip).toBeVisible();
  await expect(strip.locator(".crm-customer-status-option")).toHaveCount(3);
  for (const [status, expectedValue] of [["active", "active"], ["semi", "negotiation"], ["inactive", "temporarily_paused"]]) {
    const control = strip.locator(".crm-customer-status-option.is-" + status);
    await expect(control).toBeVisible();
    await control.click();
    const editor = stage.locator(".crm-customer-profile-dialog .crm-customer-identity-editor");
    await expect(editor).toBeVisible();
    await expect(editor.locator('[name="cooperation_status"]')).toHaveValue(expectedValue);
    await expect(editor.getByRole("button", { name: "تأیید نهایی و ذخیره" })).toBeDisabled();
    await editor.getByRole("button", { name: "پیش‌نمایش تغییرات" }).click();
    await expect(editor.getByRole("button", { name: "تأیید نهایی و ذخیره" })).toBeEnabled();
    await editor.locator(".crm-customer-profile-close").click();
  }
});


test("CRM visit form and archive are separate modal actions, not inline content", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  const formLaunch = stage.locator(".crm-new-report-launch");
  const historyLaunch = stage.locator(".crm-history-launch");
  await expect(formLaunch).toBeVisible();
  await expect(formLaunch).toContainText("ثبت گزارش ویزیت");
  await expect(historyLaunch).toBeVisible();
  await formLaunch.click();
  await expect(stage.locator(".crm-new-report-window")).toBeVisible();
  await stage.locator(".crm-new-report-window-close").click();
  await historyLaunch.click();
  await expect(stage.locator(".crm-history-dialog")).toBeVisible();
  await expect(stage.locator(".crm-history-dialog")).toContainText("انتخاب ماه");
});


test("manager can open the same 20-row historical daily form from a red archive day", async ({ page }) => {
  await installSupabaseMock(page, true, "admin", false, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-history-launch").click();
  await stage.locator(".history-month-choice").first().click();
  const plus = stage.locator(".history-day-add").first();
  await expect(plus).toBeVisible();
  await plus.click();
  await expect(stage.locator(".history-manager-row")).toHaveCount(20);
  await expect(stage.locator("text=ویرایش فرم روزانه")).toBeVisible();
  await expect(stage.locator("text=تأیید نهایی و ذخیره فرم روزانه")).toBeVisible();
});


test("visit form and archive actions are exclusive to CRM and customers", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true);
  await page.setViewportSize({ width: 390, height: 844 });
  // This test must begin at the root dashboard, independent of the last workspace persisted by prior tests.
  await page.addInitScript(() => localStorage.removeItem("alfa-dragon-navigation-state-v1"));
  await page.goto("/");
  for (const moduleKey of ["taj.sales", "taj.missions", "taj.reports", "taj.actions"]) {
    await page.goto("/");
    await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
    await page.locator('.dashboard-child-card[data-module-key="' + moduleKey + '"]').click();
    await expect(page.locator(".crm-new-report-launch")).toHaveCount(0);
    await expect(page.locator(".crm-history-launch")).toHaveCount(0);
    await expect(page.locator('[data-table-name="visit_reports"]')).toHaveCount(0);
  }
});


test("CRM visit row opens a centered two-choice profile dialog and returns the selected existing customer to that row", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-new-report-launch").click();
  const form = stage.locator(".crm-new-report-window");
  const row = form.locator(".crm-row-card").first();
  const profileAction = row.locator(".crm-row-profile-action");
  await expect(profileAction).toBeVisible();
  await profileAction.click();
  const chooser = stage.locator(".crm-row-profile-chooser[open]");
  await expect(chooser).toBeVisible();
  await expect(chooser.getByRole("button", { name: "انتخاب مشتری موجود" })).toBeVisible();
  await expect(chooser.getByRole("button", { name: "ثبت اطلاعات اولیه مشتری جدید" })).toBeVisible();
  await chooser.getByRole("button", { name: "انتخاب مشتری موجود" }).click();
  const directory = stage.locator(".crm-customer-list-dialog");
  await expect(directory).toBeVisible();
  await directory.locator(".crm-customer-card").filter({ hasText: "Taste" }).first().click();
  await expect(directory).toBeHidden();
  await expect(row.locator('[name="cafe_name_0"]')).toHaveValue("Taste");
  await expect(row.locator(".crm-profile-preview")).toContainText("taste-cafe");
});

test("CRM similar cafe name opens identity confirmation and fills the existing profile fields", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true, false);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-new-report-launch").click();
  const form = stage.locator(".crm-new-report-window");
  const row = form.locator(".crm-row-card").first();
  const name = row.locator('[name="cafe_name_0"]');
  await name.fill("کافه آزمایثی");
  const identityDialog=stage.locator('.crm-row-profile-chooser[aria-label="تأیید هویت کافه مشابه"]');
  await expect(identityDialog).toBeVisible({timeout:3000});
  await expect(identityDialog).toContainText("آیا منظورتان");
  await expect(identityDialog).toContainText("مدیر آزمایشی");
  await expect(identityDialog).toContainText("تهران، یوسف‌آباد، خیابان نمونه");
  await expect(identityDialog).toContainText("09123456789");
  await expect(identityDialog).toContainText("09120000000");
  await expect(identityDialog).toContainText("02144000000");
  await expect(identityDialog).toContainText("اسپرسو، قهوه دمی و ترکیب ۵۰/۵۰");
  await identityDialog.getByRole("button",{name:"تأیید؛ همین کافه است"}).click();
  await expect(name).toHaveValue("کافه آزمایشی");
  await expect(row.locator('[name="address_0"]')).toHaveValue("تهران، یوسف‌آباد، خیابان نمونه");
  await expect(row.locator('[name="phone_0"]')).toHaveValue("09123456789");
  await expect(row.locator('[name="manager_phone_0"]')).toHaveValue("09120000000");
  await expect(row.locator('[name="manager_0"]')).toHaveValue("مدیر آزمایشی");
  await expect(row.locator('[name="consumption_0"]')).toHaveValue("35");
  await expect(row.locator('[name="supplier_0"]')).toHaveValue("تأمین‌کننده آزمایشی");
  await expect(row.locator('[name="needs_0"]')).toHaveValue("اسپرسو، قهوه دمی و ترکیب ۵۰/۵۰");
  await expect(row.locator(".crm-profile-preview")).toContainText("test-cafe");
});

test("CRM rejecting a similar cafe keeps entered identity fields and creates a separate profile", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true, false);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-new-report-launch").click();
  const row=stage.locator(".crm-new-report-window .crm-row-card").first();
  await row.locator('[name="cafe_name_0"]').fill("کافه آزمایثی");
  await row.locator('[name="phone_0"]').fill("09129999999");
  await row.locator('[name="manager_0"]').fill("مدیر کافه جدید");
  const identityDialog=stage.locator('.crm-row-profile-chooser[aria-label="تأیید هویت کافه مشابه"]');
  await expect(identityDialog).toBeVisible({timeout:3000});
  await identityDialog.getByRole("button",{name:"عدم تأیید؛ کافه جدید است"}).click();
  await expect(row.locator('[name="cafe_name_0"]')).toHaveValue("کافه آزمایثی");
  await expect(row.locator('[name="phone_0"]')).toHaveValue("09129999999");
  await expect(row.locator('[name="manager_0"]')).toHaveValue("مدیر کافه جدید");
  await expect(row.locator(".crm-profile-preview")).toContainText("شناسه موقت پیش‌نویس");
  await expect(row.locator(".crm-profile-link-toggle input")).toBeChecked();
});

test("CRM exact cafe name also requires explicit identity confirmation", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true, false);
  await page.setViewportSize({ width:390,height:844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-new-report-launch").click();
  const row=stage.locator(".crm-new-report-window .crm-row-card").first();
  await row.locator('[name="cafe_name_0"]').fill("کافه آزمایشی");
  const identityDialog=stage.locator('.crm-row-profile-chooser[aria-label="تأیید هویت کافه مشابه"]');
  await expect(identityDialog).toBeVisible({timeout:3000});
  await expect(identityDialog).toContainText("شناسه مشتری");
  await page.keyboard.press("Escape");
  await expect(identityDialog).toBeVisible();
  await identityDialog.getByRole("button",{name:"تأیید؛ همین کافه است"}).click();
  await expect(row.locator(".crm-profile-preview")).toContainText("test-cafe");
});

test("CRM cafe-name prefix alone does not trigger an identity match", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true, false);
  await page.setViewportSize({ width:390,height:844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage=await openTopLevelAction(page,"مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-new-report-launch").click();
  const row=stage.locator(".crm-new-report-window .crm-row-card").first();
  await row.locator('[name="cafe_name_0"]').fill("کافه آز");
  const identityDialog=stage.locator('.crm-row-profile-chooser[aria-label="تأیید هویت کافه مشابه"]');
  await page.waitForTimeout(900);
  await expect(identityDialog).toBeHidden();
  await expect(row.locator(".crm-profile-link-toggle input")).toBeChecked();
});


test("TAJ new invoice recalculates row and final totals live from selected kg base price and quantity", async ({ page }) => {
  await installSupabaseMock(page,true,null,true,true);
  await page.setViewportSize({width:390,height:844});
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.sales"]').click();
  const workspace=page.locator(".taj-sales-workspace");
  await expect(workspace).toBeVisible({timeout:15000});
  await workspace.locator(".taj-sales-open-invoice").click();
  const dialog=workspace.locator(".taj-sales-invoice-dialog");
  await expect(dialog).toBeVisible();
  await dialog.locator('[name="sales_cafe_id"]').selectOption("taste-cafe");
  const row=dialog.locator(".taj-sales-line").first();
  await row.locator("select").nth(0).selectOption("test-product");
  await expect(row.locator("select").nth(1)).toHaveValue("test-price");
  await expect(row.locator(".taj-sales-price-meta")).toContainText("۱٬۲۵۰٬۰۰۰");
  const quantity=row.locator('input[type="number"]');
  await quantity.fill("2");
  await expect(row.locator(".taj-sales-line-total")).toContainText("۲٬۵۰۰٬۰۰۰");
  await expect(dialog.locator(".taj-sales-totals")).toContainText("جمع اقلام: ۲٬۵۰۰٬۰۰۰");
  await expect(dialog.locator(".taj-sales-totals strong")).toContainText("مبلغ نهایی: ۲٬۵۰۰٬۰۰۰");
  await quantity.fill("1.25");
  await expect(row.locator(".taj-sales-line-total")).toContainText("۱٬۵۶۲٬۵۰۰");
  await expect(dialog.locator(".taj-sales-totals strong")).toContainText("مبلغ نهایی: ۱٬۵۶۲٬۵۰۰");
  await quantity.fill("3");
  await expect(row.locator(".taj-sales-line-total")).toContainText("۳٬۷۵۰٬۰۰۰");
  await expect(dialog.locator(".taj-sales-totals strong")).toContainText("مبلغ نهایی: ۳٬۷۵۰٬۰۰۰");
  await dialog.locator('[name="sales_discount"]').fill("100000");
  await dialog.locator('[name="sales_tax"]').fill("50000");
  await expect(dialog.locator(".taj-sales-totals strong")).toContainText("مبلغ نهایی: ۳٬۷۰۰٬۰۰۰");
  await dialog.locator(".taj-sales-form button[type=submit]").click();
  await expect(dialog.locator(".operational-preview")).toContainText("مبلغ نهایی: ۳٬۷۰۰٬۰۰۰");
});


test("TAJ archive renders each Jalali day as one full-width right-aligned RTL row", async ({ page }) => {
  await installSupabaseMock(page, true, null, false, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const stage = await openTopLevelAction(page, "مشتریان و گزارش‌های ویزیت");
  await stage.locator(".crm-history-launch").click();
  const filters = stage.locator(".crm-history-filterbar");
  await filters.locator("select").first().selectOption("۱۴۰۵");
  await stage.locator(".history-month-choice").filter({ hasText: "آذر" }).first().click();
  const dayGrid = stage.locator(".history-day-grid");
  const days = stage.locator(".history-day-cell");
  await expect(dayGrid).toBeVisible();
  await expect(days).toHaveCount(30);
  const layout = await dayGrid.evaluate(element => {
    const style = getComputedStyle(element);
    const button = element.querySelector(".history-day-button");
    const buttonStyle = getComputedStyle(button);
    const boxes = [...element.querySelectorAll(".history-day-button")].map(node => {
      const rect = node.getBoundingClientRect();
      return { x: rect.x, width: rect.width };
    });
    return {
      display: style.display,
      flexDirection: style.flexDirection,
      direction: style.direction,
      textAlign: buttonStyle.textAlign,
      buttonDirection: buttonStyle.direction,
      sameColumn: Math.max(...boxes.map(box => box.x)) - Math.min(...boxes.map(box => box.x)) < 1,
      sameWidth: Math.max(...boxes.map(box => box.width)) - Math.min(...boxes.map(box => box.width)) < 1
    };
  });
  expect(layout).toMatchObject({
    display: "flex",
    flexDirection: "column",
    direction: "rtl",
    textAlign: "right",
    buttonDirection: "rtl",
    sameColumn: true,
    sameWidth: true
  });
  await expect(stage.locator(".history-day-final")).toHaveCount(1);
  await expect(stage.locator(".history-day-empty")).toHaveCount(29);
  const emptyDayText = await stage.locator(".history-day-empty .history-day-button small").first().textContent();
  expect(emptyDayText?.trim()).toBe("");
  await stage.locator(".history-day-final .history-day-button").click();
  const pdfButton = stage.locator(".history-day-pdf");
  await expect(pdfButton).toHaveText("PDF");
  await pdfButton.click();
  const confirmation = page.locator(".ad-pdf-confirm-dialog");
  await expect(confirmation).toBeVisible();
  await confirmation.getByRole("button", { name: "تأیید نهایی و ساخت PDF" }).click();
  await expect.poll(() => page.evaluate(() => window.__qaPdfRequests.filter(item => item.name === "request_taj_crm_report_pdf").length)).toBe(1);
  const pdfRequest = await page.evaluate(() => window.__qaPdfRequests.find(item => item.name === "request_taj_crm_report_pdf"));
  expect(pdfRequest.args).toMatchObject({
    p_from_date: "2026-12-20",
    p_to_date: "2026-12-20",
    p_confirm: true
  });
  await expect(page.locator("#ad-pdf-dialog")).toBeVisible({ timeout: 15000 });
});


test("TAJ visual identity customizer applies the approved palette and persists selections", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.goto("http://127.0.0.1:4173/");
  await expect(page.locator("#app-view")).toBeVisible();
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const trigger=page.locator(".taj-visual-settings-trigger");
  await expect(trigger).toBeVisible({timeout:15000});
  await trigger.click();
  const dialog=page.locator(".taj-visual-settings-dialog");
  await expect(dialog).toBeVisible();
  await expect(dialog.locator('select[name="background"]')).toHaveValue("#FF7417");
  await expect(dialog.locator('select[name="silver"]')).toHaveValue("#777F89");
  await expect(dialog.locator('select[name="pink"]')).toHaveValue("#FF168D");
  await expect(dialog.locator('select[name="font"]')).toHaveValue("condensed");
  await expect(dialog.locator('select[name="outline"]')).toHaveValue("thick");
  await expect(dialog.locator('select[name="glow"]')).toHaveValue("high");
  await expect(dialog.locator('select[name="mark"]')).toHaveValue("dragon");
  await dialog.locator('select[name="background"]').selectOption("#FFFFFF");
  await dialog.locator('select[name="font"]').selectOption("modern");
  await dialog.getByRole("button",{name:"ذخیره تنظیمات"}).click();
  await expect(dialog).toBeHidden();
  const saved=await page.evaluate(()=>({settings:JSON.parse(localStorage.getItem("alfa-dragon-taj-visual-v1")),background:getComputedStyle(document.documentElement).getPropertyValue("--taj-bg").trim(),font:document.documentElement.dataset.tajFont}));
  expect(saved.settings.background).toBe("#FFFFFF");
  expect(saved.settings.font).toBe("modern");
  expect(saved.background).toBe("#FFFFFF");
  expect(saved.font).toBe("modern");
  await page.reload();
  await expect(page.locator("#app-view")).toBeVisible();
  const restoredTrigger=page.locator(".taj-visual-settings-trigger");
  if(!(await restoredTrigger.isVisible())){
    const tajRoot=page.locator('.dashboard-root-card[data-module-key="taj"]');
    await expect(tajRoot).toBeVisible({timeout:15000});
    await tajRoot.click();
    await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  }
  await expect(restoredTrigger).toBeVisible({timeout:15000});
  const restored=await page.evaluate(()=>({settings:JSON.parse(localStorage.getItem("alfa-dragon-taj-visual-v1")),background:getComputedStyle(document.documentElement).getPropertyValue("--taj-bg").trim(),font:document.documentElement.dataset.tajFont}));
  expect(restored.settings.background).toBe("#FFFFFF");
  expect(restored.settings.font).toBe("modern");
  expect(restored.background).toBe("#FFFFFF");
  expect(restored.font).toBe("modern");
});


test("TAJ root removes the redundant module execution path and keeps all six submodules", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.goto("http://127.0.0.1:4173/");
  await expect(page.locator("#app-view")).toBeVisible();
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await expect(page.locator("#root-grid[data-parent-module-key='taj'] .root-module-workflow")).toHaveCount(0);
  await expect(page.locator("#root-grid[data-parent-module-key='taj'] .dashboard-child-card")).toHaveCount(6);
});

test("TAJ submodule workflow is compact and its quick links are real keys", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.goto("http://127.0.0.1:4173/");
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  const panel=page.locator('#module-panel[data-module-key="taj.crm"]');
  await expect(panel).toBeVisible();
  await openTopLevelAction(page,"گردش کار اختصاصی");
  const flow=panel.locator('.specialized-flow-taj');
  await expect(flow).toBeVisible();
  await expect(flow.locator('.specialized-flow-title')).toHaveText("گردش کار اختصاصی");
  await expect(flow.locator('.specialized-flow-purpose')).toBeHidden();
  await expect(flow.locator('.specialized-flow-policy')).toBeHidden();
  await expect(flow.locator('.specialized-flow-grid')).toBeHidden();
  const stageAction=await openInnerAction(flow,"مسیر عملیاتی و مراحل اجرا");
  await expect(stageAction.locator('.workflow-stage-navigator')).toBeVisible();
  await expect(stageAction.locator('.workflow-stage-chip')).toHaveCount(8);
  await closeInnerAction(flow);
  const linksAction=await openInnerAction(flow,"ارتباط با زیرماژول‌های مرتبط");
  const quickLinks=linksAction.locator('.workflow-link');
  await expect(quickLinks).toHaveCount(4);
  await expect(quickLinks.first()).toHaveCSS("border-top-style","solid");
  await expect(quickLinks.first()).toHaveCSS("border-top-width","2px");
  await expect(panel.locator('.orbit-back,.dashboard-level-back,#back-home')).toBeVisible();
});
