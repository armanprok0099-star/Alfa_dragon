import { test, expect } from "@playwright/test";

const moduleRows = [
  ["taj","TAJ",null,1], ["alfa","ALFA",null,2], ["growth","GROWTH",null,3], ["smart","SMART",null,4],
  ["taj.products","محصولات","taj",1], ["taj.crm","مشتریان و CRM","taj",2], ["taj.sales","فروش و سفارش","taj",3], ["taj.missions","مأموریت و ویزیت روزانه","taj",4], ["taj.reports","گزارش مدیریتی","taj",5],
  ["alfa.accounts","سازمان‌ها و پیمانکاران","alfa",1], ["alfa.opportunities","فرصت‌های قرارداد","alfa",2], ["alfa.requirements","نیازسنجی و برآورد مصرف","alfa",3], ["alfa.evidence","سوابق خرید و اسناد تأمین","alfa",4], ["alfa.suppliers","تأمین‌کنندگان و شبکه تأمین","alfa",5], ["alfa.quotes","قیمت‌گیری و پیشنهاد تأمین","alfa",6], ["alfa.proposals","پیشنهادهای تجاری و قراردادها","alfa",7], ["alfa.followups","مذاکرات و پیگیری‌ها","alfa",8], ["alfa.analytics","تحلیل و اولویت‌بندی","alfa",9],
  ["growth.health","سلامت و انرژی روزانه","growth",1], ["growth.fitness","ورزش و آمادگی جسمانی","growth",2], ["growth.routine","برنامه روزانه و نظم شخصی","growth",3], ["growth.finance","امور مالی و پس‌انداز","growth",4], ["growth.learning","یادگیری و توسعه مهارت","growth",5], ["growth.habits","عادت‌ها و پیگیری پیشرفت","growth",6],
  ["smart.overview","نمای کلان مدیریتی","smart",1], ["smart.cross_analysis","تحلیل بین‌ماژولی","smart",2], ["smart.risks","ریسک‌ها و فرصت‌ها","smart",3], ["smart.priorities","مأموریت‌های اولویت‌دار","smart",4]
];
const modules = moduleRows.map(([module_key,title,parent_key,sort_order]) => ({
  module_key,title,parent_key,sort_order,is_enabled:true
}));
const workflowCatalog = {
  "alfa.accounts": {
    "source_tables": [
      "alfa_accounts",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "browse",
        "label": "بانک سازمان‌ها و پیمانکاران",
        "interaction": "in_place"
      },
      {
        "id": "detail",
        "label": "پرونده سازمان",
        "interaction": "in_place"
      },
      {
        "id": "draft",
        "label": "پیش‌نویس ثبت یا ویرایش",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق سازمان",
        "interaction": "in_place"
      }
    ],
    "purpose": "مدیریت پرونده سازمان‌ها، اشخاص کلیدی و وضعیت رابطه",
    "execution_sequence": [
      "جست‌وجوی سازمان",
      "تشخیص تکراری",
      "تکمیل مشخصات و ذی‌نفعان",
      "ارزیابی وضعیت و تناسب",
      "پیوست شواهد",
      "پیش‌نمایش",
      "تأیید",
      "بازخوانی پرونده"
    ],
    "required_source_tables": [
      "alfa_accounts",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "alfa_accounts",
      "write_tables": [
        "alfa_accounts",
        "operational_missions"
      ]
    }
  },
  "alfa.analytics": {
    "source_tables": [
      "alfa_contracts",
      "alfa_followups",
      "alfa_opportunities",
      "alfa_pipeline_summary",
      "alfa_priority_accounts"
    ],
    "write_policy": "read_only",
    "stages": [
      {
        "id": "filters",
        "label": "فیلتر تحلیل",
        "interaction": "in_place"
      },
      {
        "id": "dashboard",
        "label": "نمای کلی و شاخص‌ها",
        "interaction": "in_place"
      },
      {
        "id": "drilldown",
        "label": "تحلیل جزئیات",
        "interaction": "in_place"
      },
      {
        "id": "export",
        "label": "خروجی گزارش",
        "interaction": "in_place"
      }
    ],
    "purpose": "تحلیل قیف، نرخ تبدیل، ارزش و اولویت حساب‌ها",
    "execution_sequence": [
      "تعیین بازه/فیلتر",
      "محاسبه قیف و نرخ تبدیل",
      "تحلیل زمان ماندگاری مرحله",
      "رتبه‌بندی حساب‌ها با شواهد",
      "بررسی استثناها",
      "drill-down",
      "گزارش"
    ],
    "required_source_tables": [
      "alfa_pipeline_summary",
      "alfa_priority_accounts",
      "alfa_opportunities",
      "alfa_contracts",
      "alfa_followups"
    ],
    "operational_contract": {
      "entry_table": "alfa_pipeline_summary",
      "write_tables": []
    }
  },
  "alfa.evidence": {
    "source_tables": [
      "alfa_accounts",
      "alfa_evidence",
      "alfa_opportunities",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "browse",
        "label": "بانک اسناد و شواهد",
        "interaction": "in_place"
      },
      {
        "id": "attach",
        "label": "ثبت یا پیوست مدرک",
        "interaction": "in_place"
      },
      {
        "id": "link",
        "label": "اتصال به سازمان یا فرصت",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی سند",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق اسناد",
        "interaction": "in_place"
      }
    ],
    "purpose": "ثبت، طبقه‌بندی و اتصال اسناد خرید و شواهد",
    "execution_sequence": [
      "ورود به مخزن",
      "تعیین نوع/تاریخ/صادرکننده",
      "کنترل فایل و فراداده",
      "اتصال به سازمان/فرصت/نیاز",
      "ارزیابی اعتبار و تازگی",
      "پیش‌نمایش",
      "تأیید"
    ],
    "required_source_tables": [
      "alfa_evidence",
      "alfa_accounts",
      "alfa_opportunities",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "alfa_evidence",
      "write_tables": [
        "alfa_evidence",
        "operational_missions"
      ]
    }
  },
  "alfa.followups": {
    "source_tables": [
      "alfa_accounts",
      "alfa_followups",
      "alfa_opportunities",
      "alfa_proposals",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "browse",
        "label": "فهرست پیگیری‌ها",
        "interaction": "in_place"
      },
      {
        "id": "select_record",
        "label": "انتخاب سازمان یا فرصت",
        "interaction": "in_place"
      },
      {
        "id": "interaction",
        "label": "ثبت مذاکره و نتیجه",
        "interaction": "in_place"
      },
      {
        "id": "next_action",
        "label": "تعیین اقدام بعدی",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق تعاملات",
        "interaction": "in_place"
      }
    ],
    "purpose": "ثبت جلسات، مذاکرات، تعهدات و اقدام بعدی",
    "execution_sequence": [
      "فهرست کارهای موعددار",
      "انتخاب سازمان/فرصت",
      "ثبت کانال و خلاصه تعامل",
      "نتیجه و تعهدات دوطرف",
      "تعیین مسئول/موعد/اولویت",
      "بازبینی",
      "تأیید"
    ],
    "required_source_tables": [
      "alfa_followups",
      "alfa_accounts",
      "alfa_opportunities",
      "alfa_proposals",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "alfa_followups",
      "write_tables": [
        "alfa_followups",
        "operational_missions"
      ]
    }
  },
  "alfa.opportunities": {
    "source_tables": [
      "alfa_accounts",
      "alfa_opportunities",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "pipeline",
        "label": "قیف فرصت‌ها",
        "interaction": "in_place"
      },
      {
        "id": "account",
        "label": "انتخاب سازمان",
        "interaction": "in_place"
      },
      {
        "id": "qualification",
        "label": "ارزیابی صلاحیت فرصت",
        "interaction": "in_place"
      },
      {
        "id": "draft",
        "label": "پیش‌نویس فرصت",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق فرصت",
        "interaction": "in_place"
      }
    ],
    "purpose": "مدیریت قیف فرصت از شناسایی تا صلاحیت و نتیجه",
    "execution_sequence": [
      "ثبت/انتخاب سازمان",
      "تعریف مسئله و منبع فرصت",
      "امتیازدهی صلاحیت",
      "تعیین ارزش/احتمال/زمان",
      "اتصال نیازسنجی",
      "تعیین گام بعدی",
      "پیش‌نمایش",
      "تأیید"
    ],
    "required_source_tables": [
      "alfa_accounts",
      "alfa_opportunities",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "alfa_opportunities",
      "write_tables": [
        "alfa_opportunities",
        "operational_missions"
      ]
    }
  },
  "alfa.proposals": {
    "source_tables": [
      "alfa_contracts",
      "alfa_evidence",
      "alfa_opportunities",
      "alfa_proposals",
      "alfa_supplier_quotes",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "draft",
        "label": "پیش‌نویس پیشنهاد",
        "interaction": "in_place"
      },
      {
        "id": "terms",
        "label": "شرایط تجاری و قراردادی",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی",
        "interaction": "in_place"
      },
      {
        "id": "approval",
        "label": "تأیید داخلی",
        "interaction": "in_place"
      },
      {
        "id": "confirm_submit",
        "label": "تأیید نهایی و ارسال/ثبت",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق پیشنهاد و قرارداد",
        "interaction": "in_place"
      }
    ],
    "purpose": "تدوین پیشنهاد تجاری، مذاکره شرایط و قرارداد",
    "execution_sequence": [
      "انتخاب فرصت واجد صلاحیت",
      "تدوین راهکار و دامنه",
      "اتصال قیمت و هزینه",
      "تعریف تعهدات/استثناها/زمان‌بندی",
      "کنترل حاشیه و ریسک",
      "بازبینی داخلی",
      "تأیید ارسال",
      "پیگیری نتیجه"
    ],
    "required_source_tables": [
      "alfa_proposals",
      "alfa_contracts",
      "alfa_opportunities",
      "alfa_supplier_quotes",
      "alfa_evidence",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "alfa_proposals",
      "write_tables": [
        "alfa_contracts",
        "alfa_proposals",
        "operational_missions"
      ]
    }
  },
  "alfa.quotes": {
    "source_tables": [
      "alfa_opportunities",
      "alfa_requirements",
      "alfa_supplier_quotes",
      "alfa_suppliers",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "opportunity",
        "label": "انتخاب فرصت",
        "interaction": "in_place"
      },
      {
        "id": "supplier",
        "label": "انتخاب تأمین‌کننده",
        "interaction": "in_place"
      },
      {
        "id": "quote_lines",
        "label": "ثبت اقلام و قیمت‌ها",
        "interaction": "in_place"
      },
      {
        "id": "compare",
        "label": "مقایسه پیشنهادها",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی نهایی",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق قیمت‌گیری",
        "interaction": "in_place"
      }
    ],
    "purpose": "استعلام، دریافت و مقایسه پیشنهادهای تأمین",
    "execution_sequence": [
      "انتخاب نیاز/فرصت",
      "انتخاب تأمین‌کنندگان واجد شرایط",
      "ارسال اقلام استاندارد استعلام",
      "ثبت پیشنهاد هر تأمین‌کننده",
      "نرمال‌سازی ارز/واحد/زمان",
      "مقایسه هزینه کل و ریسک",
      "بازبینی",
      "تأیید"
    ],
    "required_source_tables": [
      "alfa_supplier_quotes",
      "alfa_suppliers",
      "alfa_opportunities",
      "alfa_requirements",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "alfa_supplier_quotes",
      "write_tables": [
        "alfa_supplier_quotes",
        "operational_missions"
      ]
    }
  },
  "alfa.requirements": {
    "source_tables": [
      "alfa_evidence",
      "alfa_opportunities",
      "alfa_requirements",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "opportunity",
        "label": "انتخاب فرصت",
        "interaction": "in_place"
      },
      {
        "id": "need_capture",
        "label": "ثبت نیاز و مصرف",
        "interaction": "in_place"
      },
      {
        "id": "evidence_check",
        "label": "بررسی شواهد",
        "interaction": "in_place"
      },
      {
        "id": "estimate",
        "label": "برآورد مقدار و ارزش",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق نیازسنجی",
        "interaction": "in_place"
      }
    ],
    "purpose": "نیازسنجی فنی/تجاری و برآورد مصرف و منابع",
    "execution_sequence": [
      "انتخاب فرصت",
      "مصاحبه و ثبت نیاز",
      "تفکیک نیاز قطعی/فرضیه",
      "ثبت حجم/تناوب/استاندارد/محدودیت",
      "پیوست مدرک",
      "محاسبه سناریو",
      "بازبینی",
      "تأیید"
    ],
    "required_source_tables": [
      "alfa_opportunities",
      "alfa_requirements",
      "alfa_evidence",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "alfa_requirements",
      "write_tables": [
        "alfa_requirements",
        "operational_missions"
      ]
    }
  },
  "alfa.suppliers": {
    "source_tables": [
      "alfa_evidence",
      "alfa_suppliers",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "browse",
        "label": "شبکه تأمین‌کنندگان",
        "interaction": "in_place"
      },
      {
        "id": "due_diligence",
        "label": "ارزیابی و احراز تأمین‌کننده",
        "interaction": "in_place"
      },
      {
        "id": "draft",
        "label": "پیش‌نویس ثبت یا ویرایش",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق تأمین‌کننده",
        "interaction": "in_place"
      }
    ],
    "purpose": "ارزیابی و مدیریت شبکه تأمین‌کنندگان",
    "execution_sequence": [
      "جست‌وجوی تأمین‌کننده",
      "احراز هویت/حوزه/ظرفیت",
      "بررسی اسناد و سابقه",
      "ارزیابی ریسک و قابلیت",
      "پیش‌نویس مشخصات",
      "بازبینی",
      "تأیید"
    ],
    "required_source_tables": [
      "alfa_suppliers",
      "alfa_evidence",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "alfa_suppliers",
      "write_tables": [
        "alfa_suppliers",
        "operational_missions"
      ]
    }
  },
  "growth.finance": {
    "source_tables": [
      "daily_missions",
      "growth_finance_entries",
      "growth_goals",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "mission_requirements",
      "mission_stops",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "overview",
        "label": "نمای کلی مالی",
        "interaction": "in_place"
      },
      {
        "id": "income_expense",
        "label": "ثبت درآمد و هزینه",
        "interaction": "in_place"
      },
      {
        "id": "budget",
        "label": "بودجه‌بندی",
        "interaction": "in_place"
      },
      {
        "id": "savings",
        "label": "هدف پس‌انداز",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق مالی",
        "interaction": "in_place"
      }
    ],
    "purpose": "ثبت جریان نقدی، بودجه و هدف پس‌انداز",
    "execution_sequence": [
      "نمای مانده و دوره",
      "ثبت درآمد/هزینه با دسته و تاریخ",
      "تطبیق با اقساط/تعهدات",
      "بودجه‌بندی",
      "محاسبه مازاد واقعی",
      "هدف پس‌انداز",
      "مرور",
      "تأیید"
    ],
    "required_source_tables": [
      "growth_finance_entries",
      "growth_goals",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "growth_finance_entries",
      "write_tables": [
        "growth_finance_entries",
        "growth_goals",
        "operational_missions"
      ]
    }
  },
  "growth.fitness": {
    "source_tables": [
      "daily_missions",
      "growth_goals",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "growth_workouts",
      "mission_requirements",
      "mission_stops",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "plan",
        "label": "برنامه تمرین",
        "interaction": "in_place"
      },
      {
        "id": "session",
        "label": "اجرای جلسه تمرینی",
        "interaction": "in_place"
      },
      {
        "id": "log",
        "label": "ثبت عملکرد",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق تمرین",
        "interaction": "in_place"
      }
    ],
    "purpose": "برنامه‌ریزی تمرین و ثبت عملکرد ورزشی",
    "execution_sequence": [
      "انتخاب هدف",
      "انتخاب برنامه/جلسه",
      "ثبت حرکات/مدت/شدت",
      "ثبت عملکرد واقعی",
      "مقایسه با برنامه",
      "بررسی ریکاوری",
      "پیش‌نمایش",
      "تأیید"
    ],
    "required_source_tables": [
      "growth_workouts",
      "growth_goals",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "growth_workouts",
      "write_tables": [
        "growth_goals",
        "growth_workouts",
        "operational_missions"
      ]
    }
  },
  "growth.habits": {
    "source_tables": [
      "daily_missions",
      "growth_goals",
      "growth_habit_logs",
      "growth_habits",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "mission_requirements",
      "mission_stops",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "today",
        "label": "نمای امروز",
        "interaction": "in_place"
      },
      {
        "id": "habit_list",
        "label": "فهرست عادت‌ها",
        "interaction": "in_place"
      },
      {
        "id": "checkin",
        "label": "ثبت انجام عادت",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق عادت‌ها",
        "interaction": "in_place"
      }
    ],
    "purpose": "تعریف عادت، ثبت روزانه و تحلیل استمرار",
    "execution_sequence": [
      "انتخاب عادت",
      "تعیین محرک/زمان/معیار",
      "ثبت انجام/عدم انجام",
      "ثبت مانع",
      "محاسبه استمرار و روند",
      "بازبینی هدف",
      "تأیید"
    ],
    "required_source_tables": [
      "growth_habits",
      "growth_habit_logs",
      "growth_goals",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "growth_habits",
      "write_tables": [
        "growth_habit_logs",
        "growth_habits",
        "operational_missions"
      ]
    }
  },
  "growth.health": {
    "source_tables": [
      "daily_missions",
      "growth_goals",
      "growth_health_logs",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "mission_requirements",
      "mission_stops",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "today",
        "label": "نمای امروز",
        "interaction": "in_place"
      },
      {
        "id": "daily_metrics",
        "label": "ثبت انرژی و وضعیت روزانه",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی ثبت روز",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق سلامت",
        "interaction": "in_place"
      }
    ],
    "purpose": "ثبت روند سلامت، انرژی و بازیابی روزانه",
    "execution_sequence": [
      "نمای امروز",
      "ثبت شاخص‌های شخصی و انرژی",
      "یادداشت عوامل مؤثر",
      "بررسی روند نسبت به خط پایه",
      "هشدار داده ناقص",
      "مرور",
      "تأیید ثبت"
    ],
    "required_source_tables": [
      "growth_health_logs",
      "growth_goals",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "growth_health_logs",
      "write_tables": [
        "growth_health_logs",
        "operational_missions"
      ]
    }
  },
  "growth.learning": {
    "source_tables": [
      "daily_missions",
      "growth_goals",
      "growth_learning_mission_progress",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "growth_learning_sessions",
      "mission_requirements",
      "mission_stops",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "goals",
        "label": "هدف‌های یادگیری",
        "interaction": "in_place"
      },
      {
        "id": "content",
        "label": "انتخاب محتوا و مهارت",
        "interaction": "in_place"
      },
      {
        "id": "study_session",
        "label": "ثبت جلسه یادگیری",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق یادگیری",
        "interaction": "in_place"
      }
    ],
    "purpose": "مدیریت هدف مهارتی، برنامه مطالعه و ارزیابی",
    "execution_sequence": [
      "انتخاب مهارت",
      "تعیین سطح/هدف",
      "شکستن به مسیر یادگیری",
      "انتخاب منبع",
      "ثبت جلسه و زمان",
      "آزمون/خروجی",
      "مرور",
      "تأیید"
    ],
    "required_source_tables": [
      "growth_learning_sessions",
      "growth_goals",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "growth_learning_sessions",
      "write_tables": [
        "growth_goals",
        "growth_learning_sessions",
        "operational_missions"
      ]
    }
  },
  "growth.routine": {
    "source_tables": [
      "daily_missions",
      "daily_tasks",
      "growth_actions",
      "growth_days",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "mission_requirements",
      "mission_stops",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "today",
        "label": "برنامه امروز",
        "interaction": "in_place"
      },
      {
        "id": "tasks",
        "label": "چک‌لیست کارها",
        "interaction": "in_place"
      },
      {
        "id": "schedule",
        "label": "زمان‌بندی",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق روزانه",
        "interaction": "in_place"
      }
    ],
    "purpose": "برنامه روزانه، زمان‌بندی و اجرای وظایف",
    "execution_sequence": [
      "نمای روز",
      "دریافت اهداف و تعهدات",
      "اولویت‌بندی بر اساس زمان/اثر",
      "زمان‌بندی بلوک‌ها",
      "اجرای چک‌لیست",
      "مرور پایان روز",
      "تأیید تغییرات"
    ],
    "required_source_tables": [
      "daily_tasks",
      "growth_actions",
      "growth_days",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "growth_days",
      "write_tables": [
        "daily_tasks",
        "growth_actions",
        "growth_days",
        "operational_missions"
      ]
    }
  },
  "smart.cross_analysis": {
    "source_tables": [
      "alfa_opportunities",
      "cafes",
      "daily_missions",
      "growth_actions",
      "growth_goals",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "mission_requirements",
      "mission_stops",
      "operation_events",
      "operational_missions",
      "visit_reports"
    ],
    "write_policy": "read_only",
    "stages": [
      {
        "id": "cross_analysis",
        "label": "تحلیل بین‌ماژولی",
        "interaction": "in_place"
      }
    ],
    "purpose": "تحلیل رابطه شاخص‌ها و اثر متقابل TAJ/ALFA/GROWTH",
    "execution_sequence": [
      "انتخاب پرسش تحلیلی",
      "انتخاب بازه",
      "هم‌ترازسازی زمان/واحد/شناسه",
      "محاسبه رابطه‌ها",
      "آزمون کیفیت/کفایت داده",
      "نمایش شواهد",
      "نتیجه محدود به شواهد"
    ],
    "required_source_tables": [
      "cafes",
      "visit_reports",
      "daily_missions",
      "alfa_opportunities",
      "growth_goals",
      "growth_actions",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": null,
      "write_tables": []
    }
  },
  "smart.overview": {
    "source_tables": [
      "alfa_accounts",
      "alfa_pipeline_summary",
      "cafes",
      "daily_missions",
      "growth_days",
      "growth_goals",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "invoices",
      "mission_requirements",
      "mission_stops",
      "operation_events",
      "operational_missions",
      "visit_reports"
    ],
    "write_policy": "read_only",
    "stages": [
      {
        "id": "overview",
        "label": "نمای کلان مدیریتی",
        "interaction": "in_place"
      }
    ],
    "purpose": "داشبورد کلان عملکرد چهار ماژول با داده مستند",
    "execution_sequence": [
      "خواندن snapshot زنده",
      "کنترل تازگی و دسترسی",
      "نمایش KPI هر حوزه",
      "تشخیص تغییر معنادار",
      "پیوند به منبع",
      "جمع‌بندی اجرایی"
    ],
    "required_source_tables": [
      "alfa_pipeline_summary",
      "cafes",
      "daily_missions",
      "growth_days",
      "alfa_accounts",
      "visit_reports",
      "invoices",
      "growth_goals",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": null,
      "write_tables": []
    }
  },
  "smart.priorities": {
    "source_tables": [
      "alfa_opportunities",
      "alfa_priority_accounts",
      "customer_followups",
      "daily_missions",
      "growth_actions",
      "growth_goals",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "mission_requirements",
      "mission_stops",
      "operation_events",
      "operational_missions"
    ],
    "write_policy": "read_only",
    "stages": [
      {
        "id": "priorities",
        "label": "مأموریت‌های اولویت‌دار",
        "interaction": "in_place"
      }
    ],
    "purpose": "تبدیل داده‌های عملیاتی به صف اقدام اولویت‌دار",
    "execution_sequence": [
      "دریافت فرصت‌ها/موعدها",
      "حذف موارد فاقد داده کافی",
      "امتیازدهی شفاف اثر/فوریت/هزینه/اعتماد",
      "محدودیت ظرفیت",
      "مرتب‌سازی",
      "نمایش دلیل و منبع",
      "ارجاع برای اجرا"
    ],
    "required_source_tables": [
      "customer_followups",
      "daily_missions",
      "alfa_priority_accounts",
      "alfa_opportunities",
      "growth_goals",
      "growth_actions",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": null,
      "write_tables": []
    }
  },
  "smart.risks": {
    "source_tables": [
      "alfa_followups",
      "alfa_opportunities",
      "customer_followups",
      "daily_missions",
      "followup_notifications",
      "growth_habit_logs",
      "growth_health_logs",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "mission_requirements",
      "mission_stops",
      "operation_events",
      "operational_missions"
    ],
    "write_policy": "read_only",
    "stages": [
      {
        "id": "risk_review",
        "label": "ریسک‌ها و فرصت‌ها",
        "interaction": "in_place"
      }
    ],
    "purpose": "کشف موعدهای ازدست‌رفته، توقف قیف و ریسک‌های عملیاتی",
    "execution_sequence": [
      "خواندن موعدها و وضعیت‌ها",
      "تعیین آستانه بر اساس قرارداد",
      "تشخیص تأخیر/رکود/افت روند",
      "سنجش شدت و شواهد",
      "تفکیک هشدار قطعی/احتمالی",
      "پیشنهاد بررسی",
      "ارجاع به ماژول مالک"
    ],
    "required_source_tables": [
      "customer_followups",
      "followup_notifications",
      "daily_missions",
      "alfa_followups",
      "alfa_opportunities",
      "growth_habit_logs",
      "growth_health_logs",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": null,
      "write_tables": []
    }
  },
  "taj.crm": {
    "source_tables": [
      "cafes",
      "customer_contacts",
      "customer_followups",
      "daily_operation_reports",
      "followup_notifications",
      "invoice_items",
      "invoices",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations",
      "taj_crm_visit_reports_default",
      "taj_neighborhood_aliases",
      "taj_neighborhood_catalog",
      "territories",
      "territory_neighborhoods",
      "visit_reports"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "history",
        "label": "سابقه گزارش",
        "default": true,
        "interaction": "in_place"
      },
      {
        "id": "new_visit",
        "label": "ثبت گزارش جدید",
        "sections": [
          "area",
          "customer_type",
          "customer_profile_and_visit_report",
          "review",
          "confirm"
        ],
        "interaction": "in_place"
      }
    ],
    "purpose": "پرونده مشتری، تماس‌ها، گزارش ویزیت و پیگیری",
    "execution_sequence": [
      "جست‌وجوی مشتری و تشخیص مشابه",
      "انتخاب جدید/قبلی",
      "تکمیل پروفایل و تماس تصمیم‌گیر",
      "ثبت گزارش ویزیت",
      "بررسی نیاز/مصرف/تأمین‌کننده/شرایط",
      "تعیین گام بعدی",
      "پیش‌نمایش",
      "تأیید نهایی"
    ],
    "required_source_tables": [
      "cafes",
      "customer_contacts",
      "customer_followups",
      "visit_reports",
      "taj_neighborhood_catalog",
      "taj_neighborhood_aliases",
      "territories",
      "territory_neighborhoods",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "cafes",
      "write_tables": [
        "cafes",
        "customer_contacts",
        "customer_followups",
        "operational_missions",
        "territory_neighborhoods",
        "visit_reports"
      ]
    }
  },
  "taj.missions": {
    "source_tables": [
      "customer_followups",
      "daily_missions",
      "daily_operation_reports",
      "followup_notifications",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "invoice_items",
      "invoices",
      "mission_requirements",
      "mission_stops",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations",
      "product_price_versions",
      "territories",
      "territory_neighborhoods",
      "visit_reports"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "date_area",
        "label": "انتخاب تاریخ و محدوده",
        "interaction": "in_place"
      },
      {
        "id": "route",
        "label": "مسیر و ترتیب نقاط",
        "interaction": "in_place"
      },
      {
        "id": "stop",
        "label": "انتخاب نقطه بازدید",
        "interaction": "in_place"
      },
      {
        "id": "visit_report",
        "label": "ثبت گزارش بازدید",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی گزارش‌ها",
        "interaction": "in_place"
      },
      {
        "id": "finalize",
        "label": "نهایی‌سازی مأموریت",
        "interaction": "final_confirmation"
      },
      {
        "id": "followup",
        "label": "تنظیم پیگیری",
        "interaction": "in_place"
      },
      {
        "id": "history",
        "label": "سوابق مأموریت",
        "interaction": "in_place"
      }
    ],
    "purpose": "برنامه‌ریزی تور فروش، مسیر، توقف‌ها و پیگیری پس از ویزیت",
    "execution_sequence": [
      "انتخاب تاریخ و محدوده",
      "تعیین هدف روز",
      "چیدن مسیر و توقف‌ها",
      "اتصال هر توقف به مشتری واقعی",
      "اجرای بازدید و پیش‌نویس گزارش",
      "تعیین پیگیری",
      "مرور مأموریت",
      "پیش‌نمایش و تأیید"
    ],
    "required_source_tables": [
      "daily_missions",
      "mission_stops",
      "visit_reports",
      "customer_followups",
      "territories",
      "territory_neighborhoods",
      "followup_notifications",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "daily_missions",
      "write_tables": [
        "customer_followups",
        "daily_missions",
        "mission_stops",
        "operational_missions",
        "visit_reports"
      ]
    }
  },
  "taj.products": {
    "source_tables": [
      "operation_events",
      "operational_missions",
      "organizations",
      "product_price_versions",
      "products"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "browse",
        "label": "فهرست محصولات",
        "interaction": "in_place"
      },
      {
        "id": "detail",
        "label": "جزئیات محصول و قیمت",
        "interaction": "in_place"
      },
      {
        "id": "draft",
        "label": "پیش‌نویس ایجاد یا ویرایش",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی اطلاعات",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی و ذخیره",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق و نسخه‌های قیمت",
        "interaction": "in_place"
      }
    ],
    "purpose": "کاتالوگ محصول، مشخصات ترکیب و نسخه‌بندی قیمت",
    "execution_sequence": [
      "فهرست و جست‌وجوی محصول",
      "بررسی ترکیب/بسته‌بندی/نوع آسیاب",
      "مشاهده قیمت جاری و تاریخچه",
      "پیش‌نویس تغییر",
      "کنترل سازگاری",
      "پیش‌نمایش",
      "تأیید نهایی"
    ],
    "required_source_tables": [
      "products",
      "product_price_versions",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "products",
      "write_tables": [
        "operational_missions",
        "product_price_versions",
        "products"
      ]
    }
  },
  "taj.reports": {
    "source_tables": [
      "cafes",
      "customer_followups",
      "daily_missions",
      "daily_operation_reports",
      "followup_notifications",
      "invoices",
      "operation_events",
      "organizations",
      "visit_reports"
    ],
    "write_policy": "read_only",
    "stages": [
      {
        "id": "filters",
        "label": "فیلتر گزارش",
        "interaction": "in_place"
      },
      {
        "id": "report",
        "label": "نمایش گزارش خواندنی",
        "interaction": "in_place"
      },
      {
        "id": "drilldown",
        "label": "جزئیات رکورد",
        "interaction": "in_place"
      },
      {
        "id": "export",
        "label": "خروجی گزارش",
        "interaction": "in_place"
      },
      {
        "id": "history",
        "label": "سوابق گزارش‌ها",
        "interaction": "in_place"
      }
    ],
    "purpose": "تحلیل فروش، ویزیت، پیگیری و عملکرد منطقه‌ای",
    "execution_sequence": [
      "انتخاب بازه و فیلتر",
      "تجمیع شاخص‌ها از جداول منبع",
      "مقایسه دوره/منطقه/وضعیت مشتری",
      "drill-down تا رکورد مبنا",
      "کنترل کامل بودن داده",
      "خروجی گزارش"
    ],
    "required_source_tables": [
      "visit_reports",
      "cafes",
      "customer_followups",
      "daily_missions",
      "invoices",
      "daily_operation_reports",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "visit_reports",
      "write_tables": []
    }
  },
  "taj.sales": {
    "source_tables": [
      "cafes",
      "invoice_items",
      "invoices",
      "operation_events",
      "operational_missions",
      "organizations",
      "product_price_versions",
      "products"
    ],
    "write_policy": "confirm",
    "stages": [
      {
        "id": "browse",
        "label": "فهرست فروش و سفارش‌ها",
        "interaction": "in_place"
      },
      {
        "id": "customer",
        "label": "انتخاب مشتری",
        "interaction": "in_place"
      },
      {
        "id": "items",
        "label": "اقلام و مقادیر سفارش",
        "interaction": "in_place"
      },
      {
        "id": "review",
        "label": "بازبینی جمع و شرایط",
        "interaction": "in_place"
      },
      {
        "id": "confirm",
        "label": "تأیید نهایی سفارش",
        "interaction": "final_confirmation"
      },
      {
        "id": "history",
        "label": "سوابق فروش",
        "interaction": "in_place"
      }
    ],
    "purpose": "تبدیل نیاز مشتری به سفارش و فاکتور قابل پیگیری",
    "execution_sequence": [
      "انتخاب مشتری تأییدشده",
      "بررسی وضعیت همکاری و اعتبار قیمت",
      "ساخت اقلام سفارش",
      "محاسبه مقدار/جمع/شرایط",
      "کنترل موجودی داده‌ای در صورت وجود",
      "پیش‌نمایش فاکتور",
      "تأیید نهایی",
      "بازخوانی"
    ],
    "required_source_tables": [
      "cafes",
      "products",
      "product_price_versions",
      "invoices",
      "invoice_items",
      "operation_events"
    ],
    "operational_contract": {
      "entry_table": "invoices",
      "write_tables": [
        "invoice_items",
        "invoices",
        "operational_missions"
      ]
    }
  }
};
const workflows = modules.filter(module => module.parent_key).map(module => {
  const config = workflowCatalog[module.module_key];
  return {
    module_key:module.module_key,
    is_enabled:true,
    workflow_version:1,
    write_policy:config.write_policy,
    source_tables:config.source_tables,
    workflow:{
      stages:config.stages,
      specialized_flow:{
        contract_version:"1.0.0",
        purpose:config.purpose,
        execution_sequence:config.execution_sequence,
        required_source_tables:config.required_source_tables,
        validation_rules:[],
        outputs:[]
      },
      operational_contract:config.operational_contract
    }
  };
});

async function installSupabaseMock(page, authenticated = false, dashboardRole = "") {
  await page.route("https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0/+esm", route =>
    route.fulfill({
      status: 200,
      contentType: "text/javascript",
      headers: { "access-control-allow-origin": "*" },
      body: `
        export function createClient() {
          const session = ${JSON.stringify(authenticated ? {
            user: { id: "test-user", email: "qa@example.invalid", app_metadata: dashboardRole === "taj_operator" ? { dashboard_role: dashboardRole } : {} },
            access_token: "test-access-token"
          } : null)};
          return {
            auth: {
              getSession: async () => ({ data: { session }, error: null }),
              onAuthStateChange: () => ({ data: { subscription: { unsubscribe() {} } } }),
              signOut: async () => ({ error: null }),
              signInWithOtp: async () => ({ error: null }),
              signInWithPassword: async () => ({ data: { session }, error: null }),
              resetPasswordForEmail: async () => ({ error: null }),
              updateUser: async () => ({ error: null })
            },
            functions: {
              invoke: async (_name, options = {}) => {
                const action = options.body?.action;
                if (action === "bootstrap") {
                  return { data: { modules: ${JSON.stringify(modules)}, workflows: ${JSON.stringify(workflows)}, ready: true, table_checks: [] }, error: null };
                }
                if (action === "device_register") return { data: { registered: false, count: 0 }, error: null };
                if (action === "read") {\n                  const table = options.body?.table;\n                  const rows = table === "organizations" ? [{ id: "test-org", name: "سازمان آزمایشی" }] : [];\n                  return { data: { rows, total_count: rows.length }, error: null };\n                }
                return { data: {}, error: null };
              }
            },
            from: () => {
              const query = {
                select() { return this; },
                eq() { return this; },
                limit: async () => ({ data: [], error: null })
              };
              return query;
            },
            rpc: async () => ({ data: {}, error: null })
          };
        }
      `
    })
  );
}


async function revealHiddenByDetails(page, target) {
  await target.evaluate(element => {
    let parent = element.parentElement;
    while (parent) {
      if (parent.tagName === "DETAILS") parent.open = true;
      parent = parent.parentElement;
    }
  });
  await expect(target).toBeVisible();
}

async function expectNoHorizontalOverflow(page) {
  const dimensions = await page.evaluate(() => ({
    viewport: document.documentElement.clientWidth,
    document: document.documentElement.scrollWidth,
    body: document.body.scrollWidth
  }));
  expect(dimensions.document, JSON.stringify(dimensions)).toBeLessThanOrEqual(dimensions.viewport + 1);
  expect(dimensions.body, JSON.stringify(dimensions)).toBeLessThanOrEqual(dimensions.viewport + 1);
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

test("TAJ operator is restricted to TAJ and can navigate its workflow", async ({ page }) => {
  await installSupabaseMock(page, true, "taj_operator");
  await page.setViewportSize({ width: 1440, height: 1000 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();
  await expect(page.locator('.dashboard-root-card[data-module-key="taj"]')).toBeEnabled();
  for (const key of ["alfa","growth","smart"]) {
    await expect(page.locator('.dashboard-root-card[data-module-key="' + key + '"]')).toBeDisabled();
  }
  await expect(page.locator(".dashboard-root-card")).toHaveCount(4);
  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await expect(page.locator(".dashboard-child-card")).toHaveCount(5);
  await expect(page.locator('.dashboard-child-card[data-module-key="taj.crm"]')).toBeVisible();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  await expect(page.locator("#module-panel")).toBeVisible();
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM");

  const stageNavigator = page.locator(".workflow-stage-navigator");
  await revealHiddenByDetails(page, stageNavigator);
  const stages = page.locator(".workflow-stage-chip");
  await expect(stages).toHaveCount(2);
  await stages.nth(1).click();
  await expect(page.locator(".workflow-stage-detail > b")).toHaveText("ثبت گزارش جدید");

  await page.locator("#module-content > .orbit-back").click();
  await expect(page.locator("#module-panel")).toBeHidden();
  await expect(page.locator('.dashboard-child-card[data-module-key="taj.crm"]')).toBeVisible();

  await page.locator(".dashboard-level-back").click();
  await expect(page.locator('.dashboard-root-card[data-module-key="taj"]')).toBeVisible();
  for (const key of ["alfa","growth","smart"]) {
    await expect(page.locator('.dashboard-root-card[data-module-key="' + key + '"]')).toBeDisabled();
  }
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


test("all 24 enabled submodules open, expand, navigate stages, and return correctly on mobile", async ({ page }) => {
  test.setTimeout(180000);
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();

  const roots = modules.filter(module => !module.parent_key);
  const childrenByRoot = new Map(roots.map(root => [
    root.module_key,
    modules.filter(module => module.parent_key === root.module_key)
  ]));
  expect(roots).toHaveLength(4);
  expect(modules.filter(module => module.parent_key)).toHaveLength(24);

  for (const root of roots) {
    await page.locator('.dashboard-root-card[data-module-key="' + root.module_key + '"]').click();
    const children = childrenByRoot.get(root.module_key);
    await expect(page.locator(".dashboard-grid-heading h2")).toHaveText(root.title);
    await expect(page.locator(".dashboard-root-card")).toHaveCount(0);
    await expect(page.locator(".dashboard-child-card")).toHaveCount(children.length);

    for (const child of children) {
      await page.locator('.dashboard-child-card[data-module-key="' + child.module_key + '"]').click();
      await expect(page.locator("#module-panel")).toBeVisible();
      await expect(page.locator("#module-title")).toHaveText(child.title);

      const stageNavigator = page.locator(".workflow-stage-navigator");
      await revealHiddenByDetails(page, stageNavigator);
      const nestedStagePanel = stageNavigator.locator("xpath=ancestor::details[1]");
      await expect(nestedStagePanel).toHaveAttribute("open", "");
      await nestedStagePanel.locator(":scope > summary").click();
      await expect(stageNavigator).toBeHidden();
      await nestedStagePanel.locator(":scope > summary").click();
      await expect(stageNavigator).toBeVisible();
      const stages = page.locator(".workflow-stage-chip");
      const workflow = workflows.find(item => item.module_key === child.module_key);
      const expectedStageLabels = workflow.workflow.stages.length > 1
        ? workflow.workflow.stages.map(stage => stage.label)
        : workflow.workflow.specialized_flow.execution_sequence.length
          ? workflow.workflow.specialized_flow.execution_sequence
          : workflow.workflow.stages.map(stage => stage.label);
      await expect(stages).toHaveCount(expectedStageLabels.length);
      const lastStage = expectedStageLabels.length - 1;
      await stages.nth(lastStage).click();
      await expect(page.locator(".workflow-stage-detail > b")).toHaveText(expectedStageLabels[lastStage]);

      const categories = page.locator("#module-content > details.workspace-category");
      for (let categoryIndex = 0; categoryIndex < await categories.count(); categoryIndex++) {
        const category = categories.nth(categoryIndex);
        const summary = category.locator(":scope > summary");
        const wasOpen = await category.getAttribute("open") !== null;
        await summary.click();
        if (wasOpen) await expect(category).not.toHaveAttribute("open", "");
        else await expect(category).toHaveAttribute("open", "");
        await summary.click();
        if (wasOpen) await expect(category).toHaveAttribute("open", "");
        else await expect(category).not.toHaveAttribute("open", "");
      }

      await expectNoHorizontalOverflow(page);
      await page.locator("#module-content > .orbit-back").click();
      await expect(page.locator('.dashboard-child-card[data-module-key="' + child.module_key + '"]')).toBeVisible();
    }

    await page.locator(".dashboard-level-back").click();
    await expect(page.locator(".dashboard-root-card")).toHaveCount(4);
    await expect(page.locator('.dashboard-root-card[data-module-key="' + root.module_key + '"]')).toBeVisible();
  }
});


test("operational form fields use stacked RTL labels and padded controls", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="alfa"]').click();
  await page.locator('.dashboard-child-card[data-module-key="alfa.accounts"]').click();

  const forms = page.locator("#module-content .operational-form");
  await expect(forms).toHaveCount(2);
  for (let index = 0; index < await forms.count(); index++) {
    const form = forms.nth(index);
    await revealHiddenByDetails(page, form);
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
  }
});
