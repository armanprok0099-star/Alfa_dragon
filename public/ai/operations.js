export const MODULES = ["taj", "alfa", "growth", "smart"];

export const OPERATIONS = Object.freeze([
  { id:"OP-01", key:"search_records", title:"جست‌وجو و بازیابی", modules:MODULES, mode:"read", keywords:["جستجو","پیدا کن","بگرد","نمایش بده","search"] },
  { id:"OP-02", key:"customer_profile", title:"پروفایل مشتری", modules:["taj"], mode:"draft", keywords:["مشتری","کافه","اطلاعات تماس","پروفایل"] },
  { id:"OP-03", key:"visit_report", title:"گزارش بازدید", modules:["taj"], mode:"draft", keywords:["گزارش بازدید","ویزیت","ملاقات","بازدید"] },
  { id:"OP-04", key:"followup", title:"پیگیری", modules:["taj","alfa"], mode:"draft", keywords:["پیگیری","تماس بعدی","یادآوری","follow up"] },
  { id:"OP-05", key:"quote_order", title:"پیش‌فاکتور و سفارش", modules:["taj","alfa"], mode:"draft", keywords:["پیش فاکتور","پیش‌فاکتور","قیمت","سفارش","quotation"] },
  { id:"OP-06", key:"missions_tasks", title:"مأموریت و وظیفه", modules:MODULES, mode:"draft", keywords:["ماموریت","مأموریت","وظیفه","تسک","task"] },
  { id:"OP-07", key:"document_extract", title:"استخراج از تصویر و سند", modules:MODULES, mode:"analysis", keywords:["استخراج","عکس","تصویر","فاکتور","سند","ocr"] },
  { id:"OP-08", key:"sales_analysis", title:"تحلیل فروش", modules:["taj","alfa","smart"], mode:"read", keywords:["فروش","درآمد","مشتری فعال","عملکرد فروش"] },
  { id:"OP-09", key:"goals_analysis", title:"تحلیل هدف و پیشرفت", modules:["growth","smart"], mode:"read", keywords:["هدف","پیشرفت","عادت","رشد","برنامه"] },
  { id:"OP-10", key:"report_export", title:"گزارش و خروجی", modules:MODULES, mode:"draft", keywords:["گزارش","خروجی","pdf","پی دی اف","خلاصه مدیریتی"] }
]);

export function classifyRequest(text, moduleKey) {
  const value = String(text || "").trim().toLocaleLowerCase("fa");
  if (!value) return { status:"empty", operation:null, candidates:[] };
  const candidates = OPERATIONS
    .filter(op => op.modules.includes(moduleKey))
    .map(op => ({ op, score: op.keywords.reduce((n, word) => n + (value.includes(word) ? Math.max(1, word.length) : 0), 0) }))
    .filter(x => x.score > 0)
    .sort((a,b) => b.score-a.score);
  if (!candidates.length || (candidates[1] && candidates[0].score === candidates[1].score)) {
    return { status:"needs_clarification", operation:null, candidates:candidates.slice(0,3).map(x=>x.op) };
  }
  return { status:"matched", operation:candidates[0].op, candidates:candidates.slice(0,3).map(x=>x.op) };
}
