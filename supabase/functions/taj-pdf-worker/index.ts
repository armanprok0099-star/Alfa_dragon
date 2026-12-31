import pdfMakeModule from "npm:pdfmake-rtl@2.1.2";
import CairoModule from "npm:pdfmake-rtl@2.1.2/fonts/Cairo.js";
import { createClient } from "npm:@supabase/supabase-js@2.95.0";

const pdfMake: any = (pdfMakeModule as any).default ?? pdfMakeModule;
const Cairo: any = (CairoModule as any).default ?? CairoModule;
pdfMake.addFonts(Cairo);

const corsHeaders = {
  "Access-Control-Allow-Origin": "https://armanprok0099-star.github.io",
  "Vary": "Origin",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info, x-worker-token",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Cache-Control": "no-store",
  "X-Content-Type-Options": "nosniff",
};

const TYPE_LABELS: Record<string, string> = {
  cafe: "پرونده مشتری",
  customer_contact: "اطلاعات رابط مشتری",
  customer_followup: "برگه پیگیری مشتری",
  territory: "محدوده جغرافیایی",
  product: "شناسنامه محصول",
  product_price: "برگه قیمت محصول",
  daily_mission: "گزارش مأموریت روزانه",
  invoice: "فاکتور فروش",
  visit_report: "گزارش ویزیت",
  operational_mission: "گزارش مأموریت عملیاتی",
  growth_day: "گزارش روز رشد فردی",
  growth_action: "گزارش اقدام رشد فردی",
  daily_task: "گزارش وظیفه روزانه",
  section_report: "گزارش بخش عملیاتی",
};

const FIELD_LABELS: Record<string, string> = {
  name: "نام", address: "نشانی", neighborhood: "محله", city: "شهر",
  phone: "تلفن", email: "ایمیل", status: "وضعیت", notes: "یادداشت",
  full_name: "نام و نام خانوادگی", role_title: "سمت", contact_role: "نقش ارتباطی",
  is_primary: "رابط اصلی", is_decision_maker: "تصمیم‌گیرنده",
  group_code: "گروه محصول", product_type: "نوع محصول", sku: "کد محصول",
  species: "گونه", origin_name: "خاستگاه", origin_country: "کشور مبدأ",
  arabica_percent: "درصد عربیکا", robusta_percent: "درصد روبوستا",
  grade: "گرید", default_unit: "واحد پیش‌فرض", description: "شرح",
  price_label: "عنوان قیمت", unit: "واحد", currency: "واحد پول",
  price: "مبلغ", effective_from: "تاریخ شروع اعتبار", effective_to: "تاریخ پایان اعتبار",
  is_current: "قیمت جاری", mission_date: "تاریخ مأموریت",
  territory_name_snapshot: "محدوده مأموریت", north_boundary: "مرز شمالی",
  south_boundary: "مرز جنوبی", east_boundary: "مرز شرقی", west_boundary: "مرز غربی",
  route_notes: "یادداشت مسیر", stop_number: "شماره توقف", stop_type: "نوع توقف",
  cafe_name_snapshot: "نام مشتری", manager_name_snapshot: "نام مدیر",
  phone_snapshot: "تلفن ثبت‌شده", mobile_phone_snapshot: "شماره موبایل", landline_phone_snapshot: "شماره ثابت",
  address_snapshot: "نشانی ثبت‌شده",
  needs_snapshot: "لاین / محصولات مصرفی", report_text: "خلاصه مذاکره و نتیجه ویزیت",
  conversion_probability: "احتمال تبدیل مشتری",
  visit_number: "شماره ویزیت", visit_date: "تاریخ ویزیت (شمسی تهران)", follow_up_at: "تاریخ مراجعه بعدی",
  customer_name_snapshot: "نام مشتری", invoice_number: "شماره فاکتور",
  issue_date: "تاریخ صدور", delivery_date: "تاریخ تحویل",
  subtotal: "جمع جزء", discount: "تخفیف", tax: "مالیات", total: "مبلغ نهایی",
  quantity: "تعداد / مقدار", unit_price: "قیمت واحد", line_total: "جمع ردیف",
  title: "عنوان", allocated_minutes: "زمان اختصاص‌یافته (دقیقه)",
  required_items: "موارد موردنیاز", expected_achievements: "دستاوردهای مورد انتظار",
  started_at: "زمان شروع", deadline_at: "مهلت", finished_at: "زمان پایان",
  actual_duration_seconds: "مدت واقعی (ثانیه)", result_text: "نتیجه",
  achieved_items: "موارد انجام‌شده", remaining_items: "موارد باقی‌مانده",
  needs_followup: "نیازمند پیگیری", growth_date: "تاریخ رشد",
  jalali_date: "تاریخ شمسی", challenge_day: "روز چالش",
  daily_progress_percent: "درصد پیشرفت روزانه", reflection: "بازتاب روزانه",
  details: "جزئیات", category: "دسته‌بندی", is_completed: "انجام شده",
  scheduled_at: "زمان برنامه‌ریزی‌شده", completed_at: "زمان تکمیل",
  due_at: "موعد پیگیری", created_at: "زمان ثبت", updated_at: "آخرین ویرایش",
  finalized_at: "زمان نهایی‌سازی",
  source_module: "ماژول مبدأ", source_submodule: "زیرماژول مبدأ",
  source_record_type: "نوع رکورد مبدأ", completion_outcome: "نتیجه تأییدشده",
  completion_confirmed_at: "زمان تأیید نتیجه", assigned_to: "مسئول مأموریت",
  planned_start_at: "زمان شروع برنامه‌ریزی‌شده", start_reminder_sent_at: "زمان ارسال یادآوری شروع",
  expected_decision_date: "تاریخ تصمیم مورد انتظار", next_action_at: "زمان اقدام بعدی",
  quote_valid_until: "اعتبار استعلام تا", validity_until: "اعتبار پیشنهاد تا",
  primary_contact_name: "نام مخاطب اصلی", primary_contact_role: "سمت مخاطب اصلی",
  primary_contact_phone: "تلفن مخاطب اصلی", primary_contact_email: "ایمیل مخاطب اصلی",
};

const TABLES: Record<string, string> = {
  cafe: "cafes", customer_contact: "customer_contacts", territory: "territories",
  product: "products", product_price: "product_price_versions",
  daily_mission: "daily_missions", invoice: "invoices",
  visit_report: "visit_reports", operational_mission: "operational_missions",
  growth_day: "growth_days", growth_action: "growth_actions", daily_task: "daily_tasks",
  customer_followup: "customer_followups",
  section_report: "generated_documents",
};

function fa(value: unknown): string {
  if (value === null || value === undefined || value === "") return "—";
  if (typeof value === "boolean") return value ? "بله" : "خیر";
  if (Array.isArray(value)) return value.map((v) => String(v)).join("، ");
  if (typeof value === "object") return JSON.stringify(value);
  const raw=String(value);
  if (/^\d{4}-\d{2}-\d{2}(?:T.*)?$/.test(raw)) {
    const date=new Date(raw.length===10 ? raw+"T12:00:00+03:30" : raw);
    if(!Number.isNaN(date.getTime())) {
      const options: Intl.DateTimeFormatOptions={timeZone:"Asia/Tehran",calendar:"persian",numberingSystem:"arabext",year:"numeric",month:"2-digit",day:"2-digit"};
      if(raw.includes("T")){options.hour="2-digit";options.minute="2-digit";options.hourCycle="h23";}
      return new Intl.DateTimeFormat("fa-IR-u-ca-persian",options).format(date);
    }
  }
  return raw.replace(/\d/g, (d) => "۰۱۲۳۴۵۶۷۸۹"[Number(d)]);
}

function displayRows(obj: Record<string, unknown>, omit: string[] = []) {
  return Object.entries(obj)
    .filter(([key, value]) => !omit.includes(key) && value !== null && value !== "" &&
      !["id", "cafe_id", "territory_id", "product_id", "mission_id", "mission_stop_id",
        "growth_day_id", "operational_mission_id", "visit_report_id"].includes(key) &&
      !key.endsWith("_id"))
    .map(([key, value]) => ([
      { text: FIELD_LABELS[key] || key, bold: true, alignment: "right" },
      { text: key === "conversion_probability"
          ? ({ near_purchase: "نزدیک به خرید", low_interest: "تمایل کم", unknown: "نامشخص" } as Record<string, string>)[String(value)] || "نامشخص"
          : fa(value), alignment: "right" },
    ]));
}

async function loadRecord(supabase: any, type: string, id: string) {
  const table = TABLES[type];
  if (!table) throw new Error("نوع سند در موتور PDF پشتیبانی نمی‌شود: " + type);
  const { data, error } = await supabase.from(table).select("*").eq("id", id).maybeSingle();
  if (error) throw error;
  if (!data) throw new Error("رکورد اصلی برای تولید PDF پیدا نشد");
  if (type === "invoice" && data.status !== "final") {
    throw new Error("فقط فاکتور نهایی و تأییدشده امکان تولید PDF دارد.");
  }

  const extra: Record<string, unknown> = {};
  if (type === "product_price") {
    const { data: product, error: pErr } = await supabase.from("products")
      .select("name, sku, group_code, default_unit").eq("id", data.product_id).maybeSingle();
    if (pErr) throw pErr;
    extra["نام محصول"] = product?.name ?? "—";
    extra["کد محصول"] = product?.sku ?? "—";
    extra["گروه"] = product?.group_code ?? "—";
  }
  if (type === "invoice") {
    const { data: items, error: iErr } = await supabase.from("invoice_items")
      .select("product_name_snapshot, quantity, unit, unit_price, line_total")
      .eq("invoice_id", id).order("sort_order");
    if (iErr) throw iErr;
    extra["__items"] = items ?? [];
  }
  if (type === "daily_mission") {
    const { data: stops, error: sErr } = await supabase.from("mission_stops")
      .select("stop_number, stop_type, status, notes, cafe_id")
      .eq("mission_id", id).order("stop_number");
    if (sErr) throw sErr;
    extra["__stops"] = stops ?? [];
  }
  if (type === "operational_mission") {
    const { data: reqs, error: rErr } = await supabase.from("mission_requirements")
      .select("requirement_text, is_completed, sort_order")
      .eq("operational_mission_id", id).order("sort_order");
    if (rErr) throw rErr;
    extra["__requirements"] = reqs ?? [];
  }
  return { data, extra };
}

function makeDefinition(type: string, doc: any, data: Record<string, unknown>, extra: Record<string, unknown>) {
  if(type==="section_report") {
    const payload=(data.report_payload||{}) as Record<string,any>;
    const reportRows=Array.isArray(payload.rows)?payload.rows:[];
    const title=String(payload.title||"گزارش بخش عملیاتی");
    const isTajVisitTable=payload.table_name==="visit_reports"||(payload.module==="taj.crm"&&String(payload.title||"").includes("ویزیت"));
    if(isTajVisitTable){
      const byDay=new Map<string,any[]>();
      reportRows.forEach((row:any)=>{
        const date=String(row.visit_date||payload.report_date||payload.to_date||payload.from_date||"").slice(0,10);
        if(!byDay.has(date))byDay.set(date,[]);
        byDay.get(date)!.push(row);
      });
      const dayEntries=[...byDay.entries()].sort((a,b)=>a[0].localeCompare(b[0]));
      const content:any[]=[];
      dayEntries.forEach(([date,dayRows],dayIndex)=>{
        const ordered=dayRows.slice().sort((a:any,b:any)=>Number(a.visit_number||0)-Number(b.visit_number||0));
        const first=ordered[0]||{};
        const territory=String(first.territory_name_snapshot||payload.territory_name||"");
        content.push({
          text:String(payload.title||"گزارش ویزیت روزانه TAJ")+" • "+fa(date),
          fontSize:15,bold:true,alignment:"right",color:"#244b70",
          margin:[0,dayIndex?0:0,0,4],
          ...(dayIndex?{pageBreak:"before"}:{})
        });
        if(territory)content.push({text:"محدوده: "+fa(territory),fontSize:10,alignment:"right",margin:[0,0,0,8]});
        const cell=(value:any)=>value===null||value===undefined?"":fa(value);
        content.push({
          table:{
            headerRows:1,
            widths:["16%","13%","18%","13%","13%","13%","14%"],
            body:[
              ["نام کافه","نام مدیر","آدرس","شماره موبایل","شماره ثابت","لاین‌های مصرفی","گزارش مذاکره"],
              ...ordered.map((row:any)=>[
                cell(row.cafe_name_snapshot),
                cell(row.manager_name_snapshot),
                cell(row.address_snapshot),
                cell(row.mobile_phone_snapshot||row.phone_snapshot),
                cell(row.landline_phone_snapshot),
                cell(row.needs_snapshot),
                cell(row.report_text)
              ])
            ]
          },
          layout:{
            fillColor:(n:number)=>n===0?"#DCEFF2":n%2?"#FFFFFF":"#F3F8F9",
            hLineColor:() => "#D8E1E8",vLineColor:() => "#D8E1E8",
            paddingLeft:()=>4,paddingRight:()=>4,paddingTop:()=>5,paddingBottom:()=>5
          }
        });
      });
      return {
        pageSize:"A4",pageMargins:[30,36,30,42],rtl:true,
        defaultStyle:{font:"Cairo",fontSize:8,lineHeight:1.25},
        content,
        footer:(currentPage:number,pageCount:number)=>({text:"صفحه "+fa(currentPage)+" از "+fa(pageCount),alignment:"center",fontSize:8,color:"#64748B",margin:[0,12,0,0]})
      };
    }
    const content:any[]=isTajVisitTable
      ? [{text:title,fontSize:16,bold:true,alignment:"right",color:"#244b70",margin:[0,0,0,10]}]
      : [
          {text:"In the name of God",fontSize:12,bold:true,alignment:"center",margin:[0,0,0,12]},
          {text:"جناب آقای مهندس آرمان علیزاده",fontSize:10,bold:true,alignment:"right",margin:[0,0,0,5]},
          {text:"تاریخ: "+fa(payload.report_date||payload.to_date||payload.from_date||new Date().toISOString().slice(0,10)),fontSize:9,alignment:"right",margin:[0,0,0,14]},
          {text:title,fontSize:16,bold:true,alignment:"right",color:"#244b70",margin:[0,0,0,10]}
        ];
    if(payload.from_date&&payload.to_date){
      content.push({text:"بازه گزارش: "+fa(payload.from_date)+" تا "+fa(payload.to_date),fontSize:9,alignment:"right",margin:[0,0,0,12]});
    }
    if(payload.table_name==="visit_reports"||(payload.module==="taj.crm"&&String(payload.title||"").includes("ویزیت"))) {
      const byDay=new Map<string,any[]>();
      reportRows.forEach((row:any)=>{
        const date=String(row.visit_date||payload.report_date||payload.to_date||payload.from_date||"").slice(0,10);
        if(!byDay.has(date))byDay.set(date,[]);
        byDay.get(date)!.push(row);
      });
      const dayEntries=[...byDay.entries()].sort((a,b)=>a[0].localeCompare(b[0]));
      dayEntries.forEach(([date,dayRows],dayIndex)=>{
        const ordered=dayRows.slice().sort((a:any,b:any)=>Number(a.visit_number||0)-Number(b.visit_number||0));
        const first=ordered[0]||{};
        content.push({
          text:"فرم گزارش ویزیت • "+fa(date),
          fontSize:12,bold:true,alignment:"right",color:"#244b70",
          margin:[0,dayIndex?0:8,0,6],
          ...(dayIndex?{pageBreak:"before"}:{})
        });
        const fixedRows=[
          ["تاریخ شمسی تهران",date],
          ["محدوده",first.territory_name_snapshot],
          ["مرز شمال",first.north_boundary_snapshot],
          ["مرز جنوب",first.south_boundary_snapshot],
          ["مرز شرق",first.east_boundary_snapshot],
          ["مرز غرب",first.west_boundary_snapshot]
        ].filter(([,value])=>value!==null&&value!==undefined&&value!=="")
          .map(([label,value])=>[{text:String(label),bold:true,alignment:"right"},{text:fa(value),alignment:"right"}]);
        if(fixedRows.length) content.push({
          table:{widths:["28%","72%"],body:fixedRows},
          layout:{fillColor:(n:number)=>n%2?"#FFFFFF":"#EAF5F7",hLineColor:() => "#D8E1E8",vLineColor:() => "#D8E1E8",paddingLeft:()=>7,paddingRight:()=>7,paddingTop:()=>5,paddingBottom:()=>5},
          margin:[0,0,0,10]
        });
        const actualRows=ordered.filter((row:any)=>row&&(
          row.id||row.cafe_name_snapshot||row.manager_name_snapshot||row.address_snapshot||
          row.phone_snapshot||row.needs_snapshot||row.report_text
        ));
        if(!actualRows.length)return;
        content.push({text:"ردیف‌های ثبت‌شده گزارش ویزیت • "+fa(actualRows.length)+" ردیف",fontSize:11,bold:true,alignment:"right",margin:[0,4,0,5]});
        content.push({
          table:{
            headerRows:1,
            widths:["7%","18%","14%","22%","14%","13%","12%"],
            body:[
              ["ردیف","نام کافه","نام مدیر","آدرس","شماره تماس","لاین مصرفی","گزارش مذاکره"],
              ...actualRows.map((row:any,index:number)=>[
                fa(index+1),
                row.cafe_name_snapshot?fa(row.cafe_name_snapshot):"",
                row.manager_name_snapshot?fa(row.manager_name_snapshot):"",
                row.address_snapshot?fa(row.address_snapshot):"",
                row.phone_snapshot?fa(row.phone_snapshot):"",
                row.needs_snapshot?fa(row.needs_snapshot):"",
                row.report_text?fa(row.report_text):""
              ])
            ]
          },
          layout:{fillColor:(n:number)=>n===0?"#DCEFF2":n%2?"#FFFFFF":"#F3F8F9",hLineColor:() => "#D8E1E8",vLineColor:() => "#D8E1E8",paddingLeft:()=>4,paddingRight:()=>4,paddingTop:()=>5,paddingBottom:()=>5}
        });
      });
    } else {
      reportRows.forEach((row:any,index:number)=>{
        const fields=displayRows(row,["created_at","updated_at","organization_id","created_by","updated_by","operation_id","status","finalized_at"]);
        if(!fields.length)return;
        content.push({text:"رکورد "+fa(index+1),fontSize:11,bold:true,alignment:"right",color:"#244b70",margin:[0,9,0,5]});
        content.push({table:{widths:["34%","66%"],body:fields},layout:{fillColor:(n:number)=>n%2?"#FFFFFF":"#F3F6F9",hLineColor:() => "#D8E1E8",vLineColor:() => "#D8E1E8",paddingLeft:()=>7,paddingRight:()=>7,paddingTop:()=>5,paddingBottom:()=>5}});
      });
    }
    const reportItems=Array.isArray(payload.items)?payload.items:[];
    if(reportItems.length){
      content.push({text:"اقلام فاکتورها",fontSize:12,bold:true,alignment:"right",color:"#244b70",margin:[0,14,0,6]});
      content.push({
        table:{
          headerRows:1,
          widths:["14%","16%","24%","9%","8%","14%","15%"],
          body:[
            ["شماره فاکتور","مشتری","محصول","مقدار","واحد","قیمت واحد","جمع ردیف"],
            ...reportItems.map((item:any)=>{
              const currency=item.currency==="IRR"?"ریال":item.currency==="TOMAN"||item.currency==="IRT"?"تومان":String(item.currency||"");
              return [fa(item.invoice_number),fa(item.customer_name_snapshot),fa(item.product_name_snapshot),fa(item.quantity),fa(item.unit),fa(item.unit_price)+" "+currency,fa(item.line_total)+" "+currency];
            })
          ]
        },
        layout:{fillColor:(n:number)=>n===0?"#E8F1F5":n%2?"#FFFFFF":"#F3F6F9",hLineColor:() => "#D8E1E8",vLineColor:() => "#D8E1E8",paddingLeft:()=>4,paddingRight:()=>4,paddingTop:()=>5,paddingBottom:()=>5},
        margin:[0,0,0,12]
      });
    }
    const relatedTables=(payload.related_tables||{}) as Record<string,any[]>;
    const relatedLabels:Record<string,string>={
      cafes:"پروفایل‌های مشتریان مرتبط",
      customer_contacts:"مخاطبان مشتریان",
      customer_followups:"پیگیری‌های مرتبط",
      territories:"محدوده‌ها و مرزهای ثبت‌شده",
      territory_neighborhoods:"محله‌های متصل به محدوده‌ها",
      daily_missions:"مأموریت‌های مرتبط",
      mission_stops:"توقف‌های مأموریت",
      operation_events:"رویدادها و سوابق اجرایی"
    };
    for(const [tableName,tableRows] of Object.entries(isTajVisitTable?{}:relatedTables)){
      if(!Array.isArray(tableRows)||!tableRows.length)continue;
      content.push({text:relatedLabels[tableName]||tableName,fontSize:13,bold:true,alignment:"right",color:"#244b70",margin:[0,14,0,6]});
      tableRows.forEach((row:any,index:number)=>{
        const fields=displayRows(row,["id","organization_id","created_by","updated_by","operation_id","created_at","updated_at"]);
        if(!fields.length)return;
        content.push({text:"رکورد مرتبط "+fa(index+1),fontSize:10,bold:true,alignment:"right",color:"#48647a",margin:[0,7,0,4]});
        content.push({table:{widths:["34%","66%"],body:fields},layout:{fillColor:(n:number)=>n%2?"#FFFFFF":"#F3F6F9",hLineColor:() => "#D8E1E8",vLineColor:() => "#D8E1E8",paddingLeft:()=>7,paddingRight:()=>7,paddingTop:()=>5,paddingBottom:()=>5}});
      });
    }
    return {
      pageSize:"A4",pageMargins:[42,42,42,48],rtl:true,
      defaultStyle:{font:"Cairo",fontSize:9,lineHeight:1.3},
      content,
      footer:(currentPage:number,pageCount:number)=>({text:"صفحه "+fa(currentPage)+" از "+fa(pageCount),alignment:"center",fontSize:8,color:"#64748B",margin:[0,16,0,0]})
    };
  }
  const title = TYPE_LABELS[type] || "سند TAJ";
  const invoiceCurrency = data.currency === "TOMAN" || data.currency === "IRT" ? "تومان" : data.currency === "IRR" ? "ریال" : String(data.currency || "");
  const rows = type === "invoice"
    ? [
        ["شماره فاکتور", data.invoice_number],
        ["نام مشتری", data.customer_name_snapshot],
        ["مدیر", data.manager_name_snapshot],
        ["شماره تماس", data.phone_snapshot],
        ["تاریخ صدور", data.issue_date],
        ["تاریخ تحویل", data.delivery_date],
        ["جمع جزء", String(fa(data.subtotal)) + " " + invoiceCurrency],
        ["تخفیف", String(fa(data.discount)) + " " + invoiceCurrency],
        ["مالیات", String(fa(data.tax)) + " " + invoiceCurrency],
        ["جمع نهایی", String(fa(data.total)) + " " + invoiceCurrency],
      ].filter(([, value]) => value !== null && value !== undefined && value !== "")
        .map(([label, value]) => [
          { text: String(label), bold: true, alignment: "right" },
          { text: fa(value), alignment: "right" },
        ])
    : type === "visit_report"
      ? [
          ["محدوده", data.territory_name_snapshot],
          ["شمال", data.north_boundary_snapshot],
          ["جنوب", data.south_boundary_snapshot],
          ["شرق", data.east_boundary_snapshot],
          ["غرب", data.west_boundary_snapshot],
          ["تاریخ گزارش (شمسی تهران)", data.visit_date],
          ["نام کافه", data.cafe_name_snapshot],
          ["نام مدیر", data.manager_name_snapshot],
          ["شماره موبایل", data.mobile_phone_snapshot],
          ["شماره ثابت", data.landline_phone_snapshot],
          ["نشانی", data.address_snapshot],
          ["لاین / محصولات مصرفی", data.needs_snapshot],
          ["خلاصه مذاکره و نتیجه ویزیت", data.report_text],
          ["تاریخ مراجعه بعدی", data.follow_up_at],
          ["احتمال تبدیل مشتری", ({ near_purchase: "نزدیک به خرید", low_interest: "تمایل کم", unknown: "نامشخص" } as Record<string, string>)[String(data.conversion_probability)] || null],
        ].filter(([, value]) => value !== null && value !== undefined && value !== "")
          .map(([label, value]) => [
            { text: String(label), bold: true, alignment: "right" },
            { text: label === "احتمال تبدیل مشتری" ? String(value) : fa(value), alignment: "right" },
          ])
      : displayRows(data, ["created_at", "updated_at"]);
  const content: any[] = [
    { text: "In the name of God", fontSize: 12, bold: true, alignment: "center", margin: [0, 0, 0, 12] },
    { text: "جناب آقای مهندس آرمان علیزاده", fontSize: 10, bold: true, alignment: "right", margin: [0, 0, 0, 5] },
    { text: "تاریخ: " + fa(type === "invoice" ? data.issue_date : new Date().toISOString().slice(0, 10)), fontSize: 9, alignment: "right", margin: [0, 0, 0, 14] },
    { text: title, fontSize: 16, bold: true, alignment: "right", color: "#183B56", margin: [0, 0, 0, 10] },
  ];
  const extraRows = Object.entries(extra).filter(([k]) => !k.startsWith("__"))
    .map(([k, v]) => [{ text: k, bold: true, alignment: "right" }, { text: fa(v), alignment: "right" }]);
  const allRows = [...extraRows, ...rows];
  if (allRows.length) {
    content.push({
      table: { widths: ["32%", "68%"], body: allRows },
      layout: {
        fillColor: (row: number) => row === 0 ? "#EEF4F8" : (row % 2 ? "#FFFFFF" : "#F8FAFC"),
        hLineColor: () => "#D8E1E8", vLineColor: () => "#D8E1E8",
        paddingLeft: () => 8, paddingRight: () => 8, paddingTop: () => 6, paddingBottom: () => 6,
      },
      margin: [0, 0, 0, 12],
    });
  }
  if (Array.isArray(extra["__items"])) {
    const items = extra["__items"] as any[];
    content.push({ text: "اقلام فاکتور", bold: true, fontSize: 12, alignment: "right", margin: [0, 8, 0, 6] });
    content.push({
      table: {
        headerRows: 1, widths: ["*", "15%", "15%", "20%", "20%"],
        body: [
          ["شرح کالا", "مقدار", "واحد", "قیمت واحد", "جمع"],
          ...items.map((it) => [fa(it.product_name_snapshot), fa(it.quantity), fa(it.unit), fa(it.unit_price) + " " + invoiceCurrency, fa(it.line_total) + " " + invoiceCurrency]),
        ],
      },
      layout: "lightHorizontalLines",
    });
  }
  if (Array.isArray(extra["__stops"])) {
    const stops = extra["__stops"] as any[];
    content.push({ text: "توقف‌های مأموریت", bold: true, fontSize: 12, alignment: "right", margin: [0, 8, 0, 6] });
    content.push({
      table: { headerRows: 1, widths: ["12%", "20%", "20%", "*"], body: [
        ["توقف", "نوع", "وضعیت", "یادداشت"],
        ...stops.map((s) => [fa(s.stop_number), fa(s.stop_type), fa(s.status), fa(s.notes)]),
      ] }, layout: "lightHorizontalLines",
    });
  }
  if (Array.isArray(extra["__requirements"])) {
    const reqs = extra["__requirements"] as any[];
    content.push({ text: "چک‌لیست مأموریت", bold: true, fontSize: 12, alignment: "right", margin: [0, 8, 0, 6] });
    content.push({ ul: reqs.map((r) => (r.is_completed ? "☑ " : "☐ ") + String(r.requirement_text)) });
  }
  return {
    pageSize: "A4", pageMargins: [42, 42, 42, 48], rtl: true,
    defaultStyle: { font: "Cairo", fontSize: 10, lineHeight: 1.35 },
    content,
    footer: (currentPage: number, pageCount: number) => ({
      text: "صفحه " + fa(currentPage) + " از " + fa(pageCount),
      alignment: "center", fontSize: 8, color: "#64748B", margin: [0, 16, 0, 0],
    }),
  };
}

async function processPdfJob(supabase: any, job: any, claimToken: string) {
  const { data, extra } = await loadRecord(supabase, job.record_type, job.record_id);
  const definition = makeDefinition(job.record_type, job, data, extra);
  const pdfBuffer = await pdfMake.createPdf(definition).getBuffer();
  const bytes = new Uint8Array(pdfBuffer);
  if (bytes.length < 1000 || bytes[0] !== 0x25 || bytes[1] !== 0x50 || bytes[2] !== 0x44 || bytes[3] !== 0x46) {
    throw new Error("خروجی تولیدشده PDF معتبر نیست");
  }
  const created = new Date(job.created_at || Date.now());
  const path = job.record_type + "/" + created.getUTCFullYear() + "/" +
    String(created.getUTCMonth() + 1).padStart(2, "0") + "/" + job.id + ".pdf";
  const { error: uploadError } = await supabase.storage.from(job.bucket_id || "alfa-dragon-documents")
    .upload(path, bytes, { contentType: "application/pdf", upsert: true, cacheControl: "3600" });
  if (uploadError) throw uploadError;
  const { error: updateError } = await supabase.from("generated_documents").update({
    object_path: path, file_name: job.file_name || (job.record_type + "-" + job.id + ".pdf"),
    mime_type: "application/pdf", status: "ready", error_message: null, generated_at: new Date().toISOString(),
    processing_token: null, processing_started_at: null,
  }).eq("id", job.id).eq("processing_token", claimToken);
  if (updateError) throw updateError;
  return { document_id: job.id, status: "ready", object_path: path, bytes: bytes.length };
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: corsHeaders });
  if (req.method !== "POST") return new Response("Method not allowed", { status: 405, headers: corsHeaders });

  try {
    const url = Deno.env.get("SUPABASE_URL");
    const secretMap = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") || "{}");
    const publishableMap = JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS") || "{}");
    const secret = secretMap["default"];
    const publishable = publishableMap["default"];
    if (!url || !secret || !publishable) throw new Error("Supabase server configuration is missing");
    if (req.headers.get("apikey") !== publishable) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } });
    }

    const supabase = createClient(url, secret, { auth: { persistSession: false, autoRefreshToken: false } });
    const body = await req.json().catch(() => ({}));

    // User-facing signed URLs require a verified Supabase user and active organization membership.
    if (body.action === "signed_url" && body.document_id) {
      const authorization = req.headers.get("authorization") || "";
      const bearer = authorization.match(/^Bearer\s+(.+)$/i)?.[1];
      if (!bearer) {
        return new Response(JSON.stringify({ error: "Unauthorized" }), { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } });
      }
      const userClient = createClient(url, publishable, {
        global: { headers: { Authorization: `Bearer ${bearer}` } },
        auth: { persistSession: false, autoRefreshToken: false },
      });
      const { data: authData, error: authError } = await userClient.auth.getUser(bearer);
      if (authError || !authData?.user) {
        return new Response(JSON.stringify({ error: "Unauthorized" }), { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } });
      }
      const { data: memberships, error: membershipError } = await supabase
        .from("organization_members")
        .select("organization_id,role")
        .eq("user_id", authData.user.id)
        .eq("status", "active");
      if (membershipError) throw membershipError;
      const allowedOrganizations = new Set((memberships || []).map((m: any) => m.organization_id));
      const { data: document, error: documentError } = await supabase
        .from("generated_documents")
        .select("id,organization_id,bucket_id,object_path,file_name,status,record_type,report_payload,created_by")
        .eq("id", body.document_id)
        .eq("status", "ready")
        .maybeSingle();
      if (documentError) throw documentError;
      const dashboardRole=authData.user.app_metadata?.dashboard_role||"";
      const reportModule=document?.report_payload?.module||"";
      if(dashboardRole==="taj_operator"&&document?.record_type==="section_report"&&!(reportModule === "taj" || String(reportModule).startsWith("taj."))){
        return new Response(JSON.stringify({error:"Module access denied"}),{status:403,headers:{...corsHeaders,"Content-Type":"application/json"}});
      }
      const membership = (memberships || []).find((m: any) => m.organization_id === document?.organization_id);
      const isManager = ["owner","admin"].includes(String(membership?.role || ""));
      if (!document || !document.object_path || !allowedOrganizations.has(document.organization_id) ||
          (document.created_by !== authData.user.id && !isManager) ||
          (document.record_type === "invoice" && !isManager)) {
        return new Response(JSON.stringify({ ok: false, error: "Document not found" }), {
          status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }
      const { data: signed, error: signedError } = await supabase.storage
        .from(document.bucket_id).createSignedUrl(document.object_path, 900);
      if (signedError) throw signedError;
      return new Response(JSON.stringify({
        ok: true, file_name: document.file_name, signed_url: signed.signedUrl, expires_in_seconds: 900,
      }), { headers: { ...corsHeaders, "Content-Type": "application/json", "Cache-Control": "no-store" } });
    }

    // One PDF is claimed and processed only on-demand in direct response to the authenticated user's click.
    if (body.action === "process_one" && body.document_id) {
      const authorization = req.headers.get("authorization") || "";
      const bearer = authorization.match(/^Bearer\s+(.+)$/i)?.[1];
      if (!bearer) {
        return new Response(JSON.stringify({ error: "Unauthorized" }), { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } });
      }
      const userClient = createClient(url, publishable, {
        global: { headers: { Authorization: `Bearer ${bearer}` } },
        auth: { persistSession: false, autoRefreshToken: false },
      });
      const { data: authData, error: authError } = await userClient.auth.getUser(bearer);
      if (authError || !authData?.user) {
        return new Response(JSON.stringify({ error: "Unauthorized" }), { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } });
      }
      const { data: document, error: documentError } = await supabase
        .from("generated_documents").select("*").eq("id", body.document_id).maybeSingle();
      if (documentError) throw documentError;
      if (!document) return new Response(JSON.stringify({ error: "Document not found" }), { status: 404, headers: { ...corsHeaders, "Content-Type": "application/json" } });
      const { data: memberships, error: membershipError } = await supabase
        .from("organization_members").select("organization_id,role")
        .eq("user_id", authData.user.id).eq("status", "active");
      if (membershipError) throw membershipError;
      const membership = (memberships || []).find((m: any) => m.organization_id === document.organization_id);
      const isManager = ["owner","admin"].includes(String(membership?.role || ""));
      if (!membership || (document.created_by !== authData.user.id && !isManager) ||
          (document.record_type === "invoice" && !isManager)) {
        return new Response(JSON.stringify({ error: "Document access denied" }), { status: 403, headers: { ...corsHeaders, "Content-Type": "application/json" } });
      }
      const dashboardRole = authData.user.app_metadata?.dashboard_role || "";
      const reportModule = document.report_payload?.module || "";
      if (dashboardRole === "taj_operator" && document.record_type === "section_report" && !(reportModule === "taj" || String(reportModule).startsWith("taj."))) {
        return new Response(JSON.stringify({ error: "Module access denied" }), { status: 403, headers: { ...corsHeaders, "Content-Type": "application/json" } });
      }
      if (document.status === "ready") {
        return new Response(JSON.stringify({ ok: true, status: "ready", document_id: document.id }), { headers: { ...corsHeaders, "Content-Type": "application/json", "Cache-Control": "no-store" } });
      }
      if (document.status === "failed") {
        return new Response(JSON.stringify({ ok: false, status: "failed", error: document.error_message || "PDF generation failed" }), { status: 409, headers: { ...corsHeaders, "Content-Type": "application/json" } });
      }
      if (document.status !== "pending") {
        return new Response(JSON.stringify({ ok: true, status: "processing", document_id: document.id }), { headers: { ...corsHeaders, "Content-Type": "application/json", "Cache-Control": "no-store" } });
      }
      const claimToken = crypto.randomUUID();
      const { data: job, error: claimError } = await supabase.from("generated_documents")
        .update({ processing_token: claimToken, processing_started_at: new Date().toISOString() })
        .eq("id", document.id).eq("status", "pending").is("processing_token", null)
        .select("*").maybeSingle();
      if (claimError) throw claimError;
      if (!job) {
        const { data: current, error: currentError } = await supabase.from("generated_documents")
          .select("status,processing_token").eq("id", document.id).maybeSingle();
        if (currentError) throw currentError;
        return new Response(JSON.stringify({ ok: true, status: current?.status === "ready" ? "ready" : current?.processing_token ? "processing" : current?.status || "missing", document_id: document.id }), { headers: { ...corsHeaders, "Content-Type": "application/json", "Cache-Control": "no-store" } });
      }
      try {
        const result = await processPdfJob(supabase, job, claimToken);
        return new Response(JSON.stringify({ ok: true, ...result }), { headers: { ...corsHeaders, "Content-Type": "application/json", "Cache-Control": "no-store" } });
      } catch (err) {
        const message = (err instanceof Error ? err.message : String(err)).slice(0, 1000);
        await supabase.from("generated_documents").update({
          status: "failed", error_message: message, processing_token: null, processing_started_at: null,
        }).eq("id", job.id).eq("processing_token", claimToken);
        return new Response(JSON.stringify({ ok: false, status: "failed", error: "PDF generation failed" }), { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } });
      }
    }

    // Internal processing remains available for explicitly authenticated server operators; it is not scheduled.
    const { data: workerConfig, error: workerConfigError } = await supabase
      .from("pdf_worker_config").select("worker_token").eq("singleton", true).maybeSingle();
    if (workerConfigError || !workerConfig || req.headers.get("x-worker-token") !== workerConfig.worker_token) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } });
    }
    const limit = Math.max(1, Math.min(Number(body.limit) || 5, 10));
    let query = supabase.from("generated_documents").select("*").eq("status", "pending").is("processing_token", null).order("created_at").limit(limit);
    if (body.document_id) query = supabase.from("generated_documents").select("*").eq("id", body.document_id).eq("status", "pending").is("processing_token", null).limit(1);
    const { data: jobs, error: jobsError } = await query;
    if (jobsError) throw jobsError;

    const results = [];
    for (const candidate of (jobs || [])) {
      const claimToken = crypto.randomUUID();
      const { data: job, error: claimError } = await supabase.from("generated_documents")
        .update({ processing_token: claimToken, processing_started_at: new Date().toISOString() })
        .eq("id", candidate.id).eq("status", "pending").is("processing_token", null)
        .select("*").maybeSingle();
      if (claimError) throw claimError;
      if (!job) continue;
      try {
        results.push(await processPdfJob(supabase, job, claimToken));
      } catch (err) {
        const message = (err instanceof Error ? err.message : String(err)).slice(0, 1000);
        await supabase.from("generated_documents").update({
          status: "failed", error_message: message, processing_token: null, processing_started_at: null,
        }).eq("id", job.id).eq("processing_token", claimToken);
        results.push({ document_id: job.id, status: "failed", error: "PDF generation failed" });
      }
    }
    return new Response(JSON.stringify({ ok: true, processed: results.length, results }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err) {
    return new Response(JSON.stringify({ ok: false, error: err instanceof Error ? err.message : String(err) }), {
      status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
