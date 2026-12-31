// Data-free workflow registry snapshot from Supabase metadata, captured 2026-12-24.
// Contains module/workflow configuration only; no customer, user, or operational records.
export const modules = [
  {
    "module_key": "taj",
    "title": "تاج",
    "parent_key": null,
    "is_enabled": true,
    "sort_order": 1
  },
  {
    "module_key": "alfa",
    "title": "الفا",
    "parent_key": null,
    "is_enabled": true,
    "sort_order": 2
  },
  {
    "module_key": "growth",
    "title": "رشد فردی",
    "parent_key": null,
    "is_enabled": true,
    "sort_order": 3
  },
  {
    "module_key": "smart",
    "title": "مرکز فرماندهی هوشمند",
    "parent_key": null,
    "is_enabled": true,
    "sort_order": 4
  },
  {
    "module_key": "alfa.accounts",
    "title": "سازمان‌ها و پیمانکاران",
    "parent_key": "alfa",
    "is_enabled": true,
    "sort_order": 3
  },
  {
    "module_key": "alfa.opportunities",
    "title": "فرصت‌های قرارداد",
    "parent_key": "alfa",
    "is_enabled": true,
    "sort_order": 4
  },
  {
    "module_key": "alfa.requirements",
    "title": "نیازسنجی و برآورد مصرف",
    "parent_key": "alfa",
    "is_enabled": true,
    "sort_order": 5
  },
  {
    "module_key": "alfa.evidence",
    "title": "سوابق خرید و اسناد تأمین",
    "parent_key": "alfa",
    "is_enabled": true,
    "sort_order": 6
  },
  {
    "module_key": "alfa.suppliers",
    "title": "تأمین‌کنندگان و شبکه تأمین",
    "parent_key": "alfa",
    "is_enabled": true,
    "sort_order": 7
  },
  {
    "module_key": "alfa.quotes",
    "title": "قیمت‌گیری و پیشنهاد تأمین",
    "parent_key": "alfa",
    "is_enabled": true,
    "sort_order": 8
  },
  {
    "module_key": "alfa.proposals",
    "title": "پیشنهادهای تجاری و قراردادها",
    "parent_key": "alfa",
    "is_enabled": true,
    "sort_order": 9
  },
  {
    "module_key": "alfa.followups",
    "title": "مذاکرات و پیگیری‌ها",
    "parent_key": "alfa",
    "is_enabled": true,
    "sort_order": 1
  },
  {
    "module_key": "alfa.analytics",
    "title": "تحلیل و اولویت‌بندی",
    "parent_key": "alfa",
    "is_enabled": true,
    "sort_order": 2
  },
  {
    "module_key": "growth.health",
    "title": "سلامت و انرژی روزانه",
    "parent_key": "growth",
    "is_enabled": true,
    "sort_order": 3
  },
  {
    "module_key": "growth.fitness",
    "title": "ورزش و آمادگی جسمانی",
    "parent_key": "growth",
    "is_enabled": true,
    "sort_order": 4
  },
  {
    "module_key": "growth.routine",
    "title": "برنامه روزانه و نظم شخصی",
    "parent_key": "growth",
    "is_enabled": true,
    "sort_order": 1
  },
  {
    "module_key": "growth.finance",
    "title": "امور مالی و پس‌انداز",
    "parent_key": "growth",
    "is_enabled": true,
    "sort_order": 5
  },
  {
    "module_key": "growth.learning",
    "title": "یادگیری و توسعه مهارت",
    "parent_key": "growth",
    "is_enabled": true,
    "sort_order": 6
  },
  {
    "module_key": "growth.habits",
    "title": "عادت‌ها و پیگیری پیشرفت",
    "parent_key": "growth",
    "is_enabled": true,
    "sort_order": 2
  },
  {
    "module_key": "smart.overview",
    "title": "نمای کلان مدیریتی",
    "parent_key": "smart",
    "is_enabled": true,
    "sort_order": 2
  },
  {
    "module_key": "smart.cross_analysis",
    "title": "تحلیل بین‌ماژولی",
    "parent_key": "smart",
    "is_enabled": true,
    "sort_order": 3
  },
  {
    "module_key": "smart.risks",
    "title": "ریسک‌ها و فرصت‌ها",
    "parent_key": "smart",
    "is_enabled": true,
    "sort_order": 4
  },
  {
    "module_key": "smart.priorities",
    "title": "مأموریت‌های اولویت‌دار",
    "parent_key": "smart",
    "is_enabled": true,
    "sort_order": 1
  },
  {
    "module_key": "taj.products",
    "title": "محصولات",
    "parent_key": "taj",
    "is_enabled": true,
    "sort_order": 3
  },
  {
    "module_key": "taj.crm",
    "title": "مشتریان و CRM",
    "parent_key": "taj",
    "is_enabled": true,
    "sort_order": 4
  },
  {
    "module_key": "taj.sales",
    "title": "فروش و سفارش",
    "parent_key": "taj",
    "is_enabled": true,
    "sort_order": 5
  },
  {
    "module_key": "taj.missions",
    "title": "مأموریت و ویزیت روزانه",
    "parent_key": "taj",
    "is_enabled": true,
    "sort_order": 1
  },
  {
    "module_key": "taj.reports",
    "title": "گزارش مدیریتی",
    "parent_key": "taj",
    "is_enabled": true,
    "sort_order": 2
  },
  {
    "module_key": "taj.actions",
    "title": "اقدامات و پیگیری‌ها",
    "parent_key": "taj",
    "is_enabled": true,
    "sort_order": 6
  }
];
export const workflows = [
  {
    "module_key": "taj",
    "is_enabled": true,
    "workflow_version": 14,
    "write_policy": "read_only",
    "source_tables": [],
    "workflow": {
      "stages": [
        {
          "id": "overview",
          "label": "نمای کلی تاج",
          "interaction": "in_place"
        },
        {
          "id": "submodule_grid",
          "label": "انتخاب مستقیم زیرپنل",
          "interaction": "in_place"
        }
      ],
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://www.eilles.com/website/_default_upload_bucket/text-media/3695/image-thumb__3695__eilles-text-media-image/ChatGPT%20Image%203.%20M%C3%A4rz%202026%2C%2015_10_41.d4322e4e.png",
        "workspace_pattern": "coffee_roastery_command",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [],
        "purpose": null,
        "related_modules": [],
        "contract_version": null,
        "validation_rules": [],
        "execution_sequence": [],
        "required_source_tables": []
      },
      "operational_contract": {
        "entry_table": null,
        "write_tables": []
      }
    }
  },
  {
    "module_key": "alfa",
    "is_enabled": true,
    "workflow_version": 15,
    "write_policy": "read_only",
    "source_tables": [],
    "workflow": {
      "stages": [
        {
          "id": "overview",
          "label": "نمای کلی الفا",
          "interaction": "in_place"
        },
        {
          "id": "submodule_grid",
          "label": "انتخاب مستقیم زیرپنل",
          "interaction": "in_place"
        }
      ],
      "ui_presentation": {
        "accent": "#65d9e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://miro.medium.com/v2/resize%3Afit%3A1200/1%2APaPbtHkYCbWUqD6HqrTEfg.png",
        "workspace_pattern": "b2b_command_center",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [],
        "purpose": null,
        "related_modules": [],
        "contract_version": null,
        "validation_rules": [],
        "execution_sequence": [],
        "required_source_tables": []
      },
      "operational_contract": {
        "entry_table": null,
        "write_tables": []
      }
    }
  },
  {
    "module_key": "growth",
    "is_enabled": true,
    "workflow_version": 14,
    "write_policy": "read_only",
    "source_tables": [],
    "workflow": {
      "stages": [
        {
          "id": "overview",
          "label": "نمای کلی رشد فردی",
          "interaction": "in_place"
        },
        {
          "id": "submodule_grid",
          "label": "انتخاب مستقیم زیرپنل",
          "interaction": "in_place"
        }
      ],
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://www.engagedheadhunters.com/blog/pe-cfo-featured.webp",
        "workspace_pattern": "human_performance_lab",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [],
        "purpose": null,
        "related_modules": [],
        "contract_version": null,
        "validation_rules": [],
        "execution_sequence": [],
        "required_source_tables": []
      },
      "operational_contract": {
        "entry_table": null,
        "write_tables": []
      }
    }
  },
  {
    "module_key": "smart",
    "is_enabled": true,
    "workflow_version": 8,
    "write_policy": "read_only",
    "source_tables": [
      "activity_logs",
      "alfa_accounts",
      "alfa_contracts",
      "alfa_evidence",
      "alfa_followups",
      "alfa_opportunities",
      "alfa_pipeline_summary",
      "alfa_priority_accounts",
      "alfa_proposals",
      "alfa_requirements",
      "alfa_strategy_settings",
      "alfa_supplier_quotes",
      "alfa_suppliers",
      "cafes",
      "customer_contacts",
      "customer_followups",
      "daily_missions",
      "daily_operation_reports",
      "daily_tasks",
      "followup_notifications",
      "growth_actions",
      "growth_days",
      "growth_finance_entries",
      "growth_goals",
      "growth_habit_logs",
      "growth_habits",
      "growth_health_logs",
      "growth_learning_mission_progress",
      "growth_learning_missions",
      "growth_learning_sessions",
      "growth_workouts",
      "invoice_items",
      "invoices",
      "mission_stops",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations",
      "product_price_versions",
      "products",
      "taj_crm_visit_reports_default",
      "territories",
      "territory_neighborhoods",
      "visit_reports"
    ],
    "workflow": {
      "stages": [
        {
          "id": "overview",
          "label": "نمای کلی فرماندهی",
          "interaction": "in_place"
        },
        {
          "id": "cross_module_analysis",
          "label": "تحلیل بین‌ماژولی",
          "interaction": "in_place"
        },
        {
          "id": "risk_opportunity_review",
          "label": "ریسک‌ها و فرصت‌ها",
          "interaction": "in_place"
        },
        {
          "id": "priority_missions",
          "label": "مأموریت‌های اولویت‌دار",
          "interaction": "in_place"
        }
      ],
      "ui_presentation": {
        "accent": "#dce4e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://miro.medium.com/v2/resize%3Afit%3A1024/1%2Av5kxWz9a5zrNqrT0Tt_40g.jpeg",
        "workspace_pattern": "executive_intelligence",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [],
        "purpose": null,
        "related_modules": [],
        "contract_version": null,
        "validation_rules": [],
        "execution_sequence": [],
        "required_source_tables": []
      },
      "operational_contract": {
        "entry_table": null,
        "write_tables": []
      }
    }
  },
  {
    "module_key": "alfa.accounts",
    "is_enabled": true,
    "workflow_version": 8,
    "write_policy": "confirm",
    "source_tables": [
      "alfa_accounts",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#65d9e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1554224155-6726b3ff858f?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "organization_casefile",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "پرونده سازمان و نقشه ذی‌نفعان"
        ],
        "purpose": "مدیریت پرونده سازمان‌ها، اشخاص کلیدی و وضعیت رابطه",
        "related_modules": [
          "alfa.opportunities",
          "alfa.evidence",
          "alfa.followups",
          "alfa.analytics"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "شناسه یکتا",
          "نام/شناسه ثبتی/دامنه برای تشخیص مشابه",
          "تفکیک داده تأییدشده از ادعا",
          "حفظ سابقه تغییر"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "alfa_accounts",
        "write_tables": [
          "alfa_accounts",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "alfa.opportunities",
    "is_enabled": true,
    "workflow_version": 8,
    "write_policy": "confirm",
    "source_tables": [
      "alfa_accounts",
      "alfa_opportunities",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#65d9e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1520607162513-77705c0f0d4a?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "opportunity_pipeline",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "فرصت مرحله‌بندی‌شده",
          "امتیاز صلاحیت",
          "اقدام بعدی"
        ],
        "purpose": "مدیریت قیف فرصت از شناسایی تا صلاحیت و نتیجه",
        "related_modules": [
          "alfa.accounts",
          "alfa.requirements",
          "alfa.quotes",
          "alfa.proposals",
          "alfa.followups",
          "alfa.analytics"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "هر فرصت به سازمان معتبر وصل شود",
          "مرحله و احتمال هم‌خوان باشند",
          "ارزش بدون مبنای مستند تخمینی تلقی شود",
          "فرصت تکراری هشدار"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "alfa_opportunities",
        "write_tables": [
          "alfa_opportunities",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "alfa.requirements",
    "is_enabled": true,
    "workflow_version": 9,
    "write_policy": "confirm",
    "source_tables": [
      "alfa_evidence",
      "alfa_opportunities",
      "alfa_requirements",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#65d9e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "needs_matrix",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "ماتریس نیاز",
          "برآورد مصرف",
          "شکاف‌ها و فرضیات"
        ],
        "purpose": "نیازسنجی فنی/تجاری و برآورد مصرف و منابع",
        "related_modules": [
          "alfa.accounts",
          "alfa.opportunities",
          "alfa.evidence",
          "alfa.quotes"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "واحد و دوره زمانی اجباری",
          "برآورد از داده واقعی جدا",
          "منبع هر عدد ثبت شود",
          "موارد نامعلوم به‌عنوان نامعلوم باقی بماند"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "alfa_requirements",
        "write_tables": [
          "alfa_requirements",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "alfa.evidence",
    "is_enabled": true,
    "workflow_version": 8,
    "write_policy": "confirm",
    "source_tables": [
      "alfa_accounts",
      "alfa_evidence",
      "alfa_opportunities",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#65d9e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1455390582262-044cdead277a?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "evidence_chain",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "سند طبقه‌بندی‌شده",
          "پیوند شواهد و درجه اعتبار"
        ],
        "purpose": "ثبت، طبقه‌بندی و اتصال اسناد خرید و شواهد",
        "related_modules": [
          "alfa.accounts",
          "alfa.opportunities",
          "alfa.requirements",
          "alfa.proposals"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "سند بدون منبع/مالک مشخص برچسب ناقص",
          "عدم ادعای صحت محتوا بدون بررسی",
          "فایل تکراری هشدار",
          "حذف ممنوع"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "alfa_evidence",
        "write_tables": [
          "alfa_evidence",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "alfa.suppliers",
    "is_enabled": true,
    "workflow_version": 9,
    "write_policy": "confirm",
    "source_tables": [
      "alfa_evidence",
      "alfa_suppliers",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#65d9e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "supplier_due_diligence",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "پرونده تأمین‌کننده",
          "وضعیت احراز و ارزیابی ریسک"
        ],
        "purpose": "ارزیابی و مدیریت شبکه تأمین‌کنندگان",
        "related_modules": [
          "alfa.quotes",
          "alfa.evidence",
          "alfa.requirements"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "تفکیک اطلاعات اظهارشده از احراز‌شده",
          "اعتبار مدارک و تاریخ انقضا",
          "ریسک تأمین و وابستگی ثبت شود"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "alfa_suppliers",
        "write_tables": [
          "alfa_suppliers",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "alfa.quotes",
    "is_enabled": true,
    "workflow_version": 9,
    "write_policy": "confirm",
    "source_tables": [
      "alfa_opportunities",
      "alfa_requirements",
      "alfa_supplier_quotes",
      "alfa_suppliers",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#65d9e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1554224154-22dec7ec8818?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "quote_comparison",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "جدول مقایسه قابل ردیابی و پیشنهاد منتخب"
        ],
        "purpose": "استعلام، دریافت و مقایسه پیشنهادهای تأمین",
        "related_modules": [
          "alfa.opportunities",
          "alfa.requirements",
          "alfa.suppliers",
          "alfa.proposals"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "مقایسه فقط اقلام هم‌مبنا",
          "هزینه حمل/مالیات/اعتبار پیشنهاد مشخص",
          "قیمت منقضی علامت‌گذاری شود",
          "پیشنهاد فرضی ممنوع"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "alfa_supplier_quotes",
        "write_tables": [
          "alfa_supplier_quotes",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "alfa.proposals",
    "is_enabled": true,
    "workflow_version": 9,
    "write_policy": "confirm",
    "source_tables": [
      "alfa_contracts",
      "alfa_evidence",
      "alfa_opportunities",
      "alfa_proposals",
      "alfa_supplier_quotes",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#65d9e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "proposal_builder",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "نسخه پیشنهاد",
          "شرایط تجاری",
          "قرارداد و تاریخچه نسخه"
        ],
        "purpose": "تدوین پیشنهاد تجاری، مذاکره شرایط و قرارداد",
        "related_modules": [
          "alfa.opportunities",
          "alfa.requirements",
          "alfa.quotes",
          "alfa.evidence",
          "alfa.followups"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "هر ادعا/قیمت به منبع وصل",
          "نسخه‌گذاری پیشنهاد",
          "شروط و انقضا روشن",
          "ارسال بیرونی نیازمند تأیید جداگانه"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "alfa_proposals",
        "write_tables": [
          "alfa_contracts",
          "alfa_proposals",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "alfa.followups",
    "is_enabled": true,
    "workflow_version": 9,
    "write_policy": "confirm",
    "source_tables": [
      "alfa_accounts",
      "alfa_followups",
      "alfa_opportunities",
      "alfa_proposals",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#65d9e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1506784983877-45594efa4cbe?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "followup_queue",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "تاریخچه مذاکره",
          "تعهدات و صف اقدام بعدی"
        ],
        "purpose": "ثبت جلسات، مذاکرات، تعهدات و اقدام بعدی",
        "related_modules": [
          "alfa.accounts",
          "alfa.opportunities",
          "alfa.proposals",
          "alfa.analytics"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "هر پیگیری به سازمان یا فرصت معتبر",
          "موعد با منطقه زمانی مشخص",
          "اقدام بعدی قابل سنجش",
          "پیگیری بسته‌شده دوباره باز نشود مگر با تأیید"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "alfa_followups",
        "write_tables": [
          "alfa_followups",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "alfa.analytics",
    "is_enabled": true,
    "workflow_version": 8,
    "write_policy": "read_only",
    "source_tables": [
      "alfa_contracts",
      "alfa_followups",
      "alfa_opportunities",
      "alfa_pipeline_summary",
      "alfa_priority_accounts",
      "notifications"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#65d9e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "commercial_analytics",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "شاخص قیف",
          "فهرست اولویت‌ها",
          "هشدارهای رکود و گزارش"
        ],
        "purpose": "تحلیل قیف، نرخ تبدیل، ارزش و اولویت حساب‌ها",
        "related_modules": [
          "alfa.accounts",
          "alfa.opportunities",
          "alfa.followups",
          "alfa.quotes",
          "alfa.proposals",
          "smart.cross_analysis"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "فقط خواندنی",
          "معیار امتیازدهی شفاف",
          "داده ناکافی = عدم رتبه‌بندی",
          "هر اولویت با ردیف منبع و دلیل"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "alfa_pipeline_summary",
        "write_tables": []
      }
    }
  },
  {
    "module_key": "growth.health",
    "is_enabled": true,
    "workflow_version": 10,
    "write_policy": "confirm",
    "source_tables": [
      "daily_missions",
      "growth_goals",
      "growth_health_logs",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "mission_requirements",
      "mission_stops",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1505751172876-fa1923c5c528?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "daily_wellbeing",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "گزارش روزانه و روند شخصی سلامت/انرژی"
        ],
        "purpose": "ثبت روند سلامت، انرژی و بازیابی روزانه",
        "related_modules": [
          "growth.habits",
          "growth.routine"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "فقط ثبت داده‌ای که کاربر ارائه کرده",
          "عدم تشخیص پزشکی",
          "واحد و زمان مشخص",
          "داده حساس با دسترسی محدود"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "growth_health_logs",
        "write_tables": [
          "growth_health_logs",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "growth.fitness",
    "is_enabled": true,
    "workflow_version": 10,
    "write_policy": "confirm",
    "source_tables": [
      "daily_missions",
      "growth_goals",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "growth_workouts",
      "mission_requirements",
      "mission_stops",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1517836357463-d25dfeac3438?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "training_log",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "برنامه تمرین",
          "لاگ جلسه",
          "روند پیشرفت"
        ],
        "purpose": "برنامه‌ریزی تمرین و ثبت عملکرد ورزشی",
        "related_modules": [
          "growth.health",
          "growth.habits"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "برنامه از عملکرد واقعی جدا",
          "بار تمرین ناگهانی هشدار",
          "توقف در صورت درد/علامت خطر و ارجاع به متخصص",
          "ثبت بدون حدس"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "growth_workouts",
        "write_tables": [
          "growth_goals",
          "growth_workouts",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "growth.routine",
    "is_enabled": true,
    "workflow_version": 10,
    "write_policy": "confirm",
    "source_tables": [
      "daily_missions",
      "daily_tasks",
      "growth_actions",
      "growth_days",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "mission_requirements",
      "mission_stops",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1506784983877-45594efa4cbe?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "daily_planner",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "برنامه روز",
          "فهرست کارها",
          "گزارش اجرا و موانع"
        ],
        "purpose": "برنامه روزانه، زمان‌بندی و اجرای وظایف",
        "related_modules": [
          "growth.habits",
          "growth.learning",
          "growth.finance",
          "taj.missions"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "تداخل زمان هشدار",
          "ظرفیت روزانه محدود",
          "کار انجام‌نشده خودکار تکمیل نشود",
          "برنامه و واقعیت جدا ثبت شوند"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "growth_days",
        "write_tables": [
          "daily_tasks",
          "growth_actions",
          "growth_days",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "growth.finance",
    "is_enabled": true,
    "workflow_version": 9,
    "write_policy": "confirm",
    "source_tables": [
      "daily_missions",
      "growth_finance_entries",
      "growth_goals",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "mission_requirements",
      "mission_stops",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1579621970563-ebec7560ff3e?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "finance_dashboard",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "دفتر جریان نقدی",
          "بودجه",
          "مازاد و پیشرفت پس‌انداز"
        ],
        "purpose": "ثبت جریان نقدی، بودجه و هدف پس‌انداز",
        "related_modules": [
          "growth.habits",
          "growth.routine",
          "smart.overview"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "واحد پول و بازه اجباری",
          "مانده فقط از داده‌های ثبت‌شده",
          "تراکنش تخمینی علامت‌گذاری",
          "هیچ تراکنش بانکی اجرا نمی‌شود"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "growth_finance_entries",
        "write_tables": [
          "growth_finance_entries",
          "growth_goals",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "growth.learning",
    "is_enabled": true,
    "workflow_version": 11,
    "write_policy": "confirm",
    "source_tables": [
      "daily_missions",
      "growth_goals",
      "growth_learning_mission_progress",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "growth_learning_sessions",
      "mission_requirements",
      "mission_stops",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1503676260728-1c00da094a0b?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "learning_path",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "نقشه یادگیری",
          "جلسات",
          "خروجی‌ها و شکاف مهارتی"
        ],
        "purpose": "مدیریت هدف مهارتی، برنامه مطالعه و ارزیابی",
        "related_modules": [
          "growth.habits",
          "growth.routine"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "زمان مطالعه از خروجی یادگیری جدا",
          "منبع و سطح دشواری ثبت",
          "پیشرفت بدون شواهد ادعا نشود"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "growth_learning_sessions",
        "write_tables": [
          "growth_goals",
          "growth_learning_sessions",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "growth.habits",
    "is_enabled": true,
    "workflow_version": 9,
    "write_policy": "confirm",
    "source_tables": [
      "daily_missions",
      "growth_goals",
      "growth_habit_logs",
      "growth_habits",
      "growth_learning_mission_steps",
      "growth_learning_missions",
      "mission_requirements",
      "mission_stops",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1499209974431-9dddcece7f88?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "habit_tracker",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "تعریف عادت",
          "گزارش پایبندی و موانع"
        ],
        "purpose": "تعریف عادت، ثبت روزانه و تحلیل استمرار",
        "related_modules": [
          "growth.routine",
          "growth.health"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "عدم انجام هم داده معتبر است",
          "streak بدون روزهای ثبت‌شده محاسبه نشود",
          "تغییر هدف تاریخچه‌دار باشد"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "growth_habits",
        "write_tables": [
          "growth_habit_logs",
          "growth_habits",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "smart.overview",
    "is_enabled": true,
    "workflow_version": 6,
    "write_policy": "read_only",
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
      "notifications",
      "operation_events",
      "operational_missions",
      "visit_reports"
    ],
    "workflow": {
      "stages": [
        {
          "id": "overview",
          "label": "نمای کلان مدیریتی",
          "interaction": "in_place"
        }
      ],
      "ui_presentation": {
        "accent": "#dce4e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "executive_overview",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "نمای کلان",
          "وضعیت تازگی داده",
          "استثناها و مسیر drill-down"
        ],
        "purpose": "داشبورد کلان عملکرد چهار ماژول با داده مستند",
        "related_modules": [
          "taj.crm",
          "taj.sales",
          "taj.missions",
          "taj.reports",
          "alfa.analytics",
          "growth.routine",
          "growth.finance",
          "smart.cross_analysis"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "فقط خواندنی",
          "هر KPI با timestamp و منبع",
          "داده ناقص جدا از صفر",
          "بدون ساختن امتیاز یا توصیه بی‌پشتوانه"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": null,
        "write_tables": []
      }
    }
  },
  {
    "module_key": "smart.cross_analysis",
    "is_enabled": true,
    "workflow_version": 7,
    "write_policy": "read_only",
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
      "notifications",
      "operation_events",
      "operational_missions",
      "visit_reports"
    ],
    "workflow": {
      "stages": [
        {
          "id": "cross_analysis",
          "label": "تحلیل بین‌ماژولی",
          "interaction": "in_place"
        }
      ],
      "ui_presentation": {
        "accent": "#dce4e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "cross_module_analysis",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "تحلیل بین‌ماژولی",
          "شواهد",
          "محدودیت‌ها و پرسش‌های باز"
        ],
        "purpose": "تحلیل رابطه شاخص‌ها و اثر متقابل TAJ/ALFA/GROWTH",
        "related_modules": [
          "taj.crm",
          "taj.missions",
          "taj.reports",
          "alfa.analytics",
          "alfa.followups",
          "growth.habits",
          "growth.routine",
          "growth.health"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "همبستگی علت تلقی نشود",
          "رکوردها فقط با شناسه معتبر پیوند بخورند",
          "نمونه کم هشدار",
          "فقط خواندنی"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": null,
        "write_tables": []
      }
    }
  },
  {
    "module_key": "smart.risks",
    "is_enabled": true,
    "workflow_version": 6,
    "write_policy": "read_only",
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
      "notifications",
      "operation_events",
      "operational_missions"
    ],
    "workflow": {
      "stages": [
        {
          "id": "risk_review",
          "label": "ریسک‌ها و فرصت‌ها",
          "interaction": "in_place"
        }
      ],
      "ui_presentation": {
        "accent": "#dce4e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "risk_opportunity_review",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "فهرست ریسک و فرصت با شدت",
          "دلیل",
          "منبع و مالک"
        ],
        "purpose": "کشف موعدهای ازدست‌رفته، توقف قیف و ریسک‌های عملیاتی",
        "related_modules": [
          "taj.crm",
          "taj.missions",
          "alfa.followups",
          "alfa.opportunities",
          "growth.habits",
          "growth.health"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "فقط خواندنی",
          "هشدار بدون منبع ممنوع",
          "سلامت فقط روند ثبت‌شده و غیرتشخیصی",
          "اقدام خودکار/ارسال اعلان بدون تأیید ممنوع"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": null,
        "write_tables": []
      }
    }
  },
  {
    "module_key": "smart.priorities",
    "is_enabled": true,
    "workflow_version": 8,
    "write_policy": "confirm",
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
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations"
    ],
    "workflow": {
      "stages": [
        {
          "id": "priorities",
          "label": "مأموریت‌های اولویت‌دار",
          "interaction": "in_place"
        }
      ],
      "ui_presentation": {
        "accent": "#dce4e8",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1484480974693-6ca0a78fb36b?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "prioritized_action_queue",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "صف اولویت",
          "دلیل رتبه",
          "اقدام پیشنهادی و ماژول مقصد"
        ],
        "purpose": "تبدیل داده‌های عملیاتی به صف اقدام اولویت‌دار",
        "related_modules": [
          "taj.crm",
          "taj.missions",
          "taj.reports",
          "alfa.analytics",
          "alfa.followups",
          "growth.habits",
          "growth.routine",
          "smart.risks"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "امتیاز و وزن‌ها آشکار",
          "ظرفیت و مهلت لحاظ شود",
          "فقط مأموریت‌های صف SMART در این بخش ساخته شوند",
          "داده‌های مبدأ در ماژول مالک بدون تغییر بمانند"
        ],
        "execution_sequence": [
          "دریافت فرصت‌ها و موعدها",
          "حذف موارد فاقد داده کافی",
          "امتیازدهی شفاف اثر، فوریت، هزینه و اعتماد",
          "محدودیت ظرفیت",
          "مرتب‌سازی و نمایش دلیل و منبع",
          "ساخت مأموریت SMART با موعد و مسئول",
          "ارجاع اقدام تخصصی به ماژول مالک"
        ],
        "required_source_tables": [
          "customer_followups",
          "daily_missions",
          "alfa_priority_accounts",
          "alfa_opportunities",
          "growth_goals",
          "growth_actions",
          "operation_events"
        ]
      },
      "operational_contract": {
        "entry_table": "operational_missions",
        "write_tables": [
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "taj.products",
    "is_enabled": true,
    "workflow_version": 8,
    "write_policy": "confirm",
    "source_tables": [
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations",
      "product_price_versions",
      "products"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1559056199-641a0ac8b55e?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "catalog_product_detail_price_history",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "کاتالوگ معتبر",
          "قیمت جاری",
          "تاریخچه قیمت",
          "تغییرات قابل ردیابی"
        ],
        "purpose": "کاتالوگ محصول، مشخصات ترکیب و نسخه‌بندی قیمت",
        "related_modules": [
          "taj.crm",
          "taj.sales",
          "taj.reports"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "کد یکتا",
          "درصد عربیکا و روبوستا جمعاً ۱۰۰",
          "تفکیک دانه و آسیاب",
          "حفظ نسخه‌های قیمت",
          "V60 فقط عربیکای ۱۰۰٪"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "products",
        "write_tables": [
          "operational_missions",
          "product_price_versions",
          "products"
        ]
      }
    }
  },
  {
    "module_key": "taj.crm",
    "is_enabled": true,
    "workflow_version": 21,
    "write_policy": "confirm",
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
    "workflow": {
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
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1556761175-b413da4baf72?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "customer_casefiles_visit_timeline",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "پرونده مشتری",
          "گزارش ویزیت",
          "تماس معتبر",
          "پیگیری زمان‌دار"
        ],
        "purpose": "پرونده مشتری، تماس‌ها، گزارش ویزیت و پیگیری",
        "related_modules": [
          "taj.missions",
          "taj.sales",
          "taj.reports",
          "taj.products"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "جلوگیری از مشتری تکراری",
          "عدم اتصال خودکار سوابق قدیمی",
          "منطقه از فهرست زنده",
          "تاریخ شمسی تهران",
          "حفظ تاریخچه",
          "عدم درخواست تعویض تأمین‌کننده در اولین ویزیت"
        ],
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
        ]
      },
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
    }
  },
  {
    "module_key": "taj.sales",
    "is_enabled": true,
    "workflow_version": 9,
    "write_policy": "confirm",
    "source_tables": [
      "cafes",
      "invoice_items",
      "invoices",
      "notifications",
      "operation_events",
      "operational_missions",
      "organizations",
      "product_price_versions",
      "products"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "customer_order_invoice_casefiles",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "سفارش/فاکتور ثبت‌شده",
          "اقلام",
          "گردش سوابق فروش"
        ],
        "purpose": "تبدیل نیاز مشتری به سفارش و فاکتور قابل پیگیری",
        "related_modules": [
          "taj.crm",
          "taj.products",
          "taj.missions",
          "taj.reports"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "مشتری باید شناسه معتبر داشته باشد",
          "قیمت باید نسخه جاری و تاریخ اعتبار داشته باشد",
          "جمع اقلام با جمع فاکتور تطبیق کند",
          "حذف و بازنویسی ممنوع"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "invoices",
        "write_tables": [
          "invoice_items",
          "invoices",
          "operational_missions"
        ]
      }
    }
  },
  {
    "module_key": "taj.missions",
    "is_enabled": true,
    "workflow_version": 9,
    "write_policy": "confirm",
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
    "workflow": {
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
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1484480974693-6ca0a78fb36b?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "route_mission_command",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "مأموریت روزانه",
          "ترتیب مسیر",
          "گزارش‌های بازدید",
          "پیگیری‌ها"
        ],
        "purpose": "برنامه‌ریزی تور فروش، مسیر، توقف‌ها و پیگیری پس از ویزیت",
        "related_modules": [
          "taj.crm",
          "taj.reports",
          "growth.routine"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "تاریخ Asia/Tehran",
          "توقف تکراری هشدار",
          "فقط مشتریان واقعی",
          "گزارش ویزیت به مشتری صحیح",
          "پیگیری دارای موعد",
          "عدم ثبت خودکار"
        ],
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
        ]
      },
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
    }
  },
  {
    "module_key": "taj.reports",
    "is_enabled": true,
    "workflow_version": 10,
    "write_policy": "read_only",
    "source_tables": [
      "cafes",
      "customer_followups",
      "daily_missions",
      "daily_operation_reports",
      "followup_notifications",
      "invoices",
      "notifications",
      "operation_events",
      "organizations",
      "visit_reports"
    ],
    "workflow": {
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
      "ui_presentation": {
        "accent": "#9dffcf",
        "profile_cards": "horizontal_casefile_with_collapsible_history",
        "background_image": "https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&w=480&h=480&q=78",
        "workspace_pattern": "analytics_drilldown",
        "workflow_navigation": "interactive_stage_rail",
        "background_treatment": "cinematic_overlay",
        "preserve_existing_data": true
      },
      "specialized_flow": {
        "outputs": [
          "KPI مستند",
          "روندها",
          "فهرست استثناها",
          "خروجی مدیریتی"
        ],
        "purpose": "تحلیل فروش، ویزیت، پیگیری و عملکرد منطقه‌ای",
        "related_modules": [
          "taj.crm",
          "taj.sales",
          "taj.missions",
          "smart.overview"
        ],
        "contract_version": "1.0.0",
        "validation_rules": [
          "فقط خواندنی",
          "شاخص بدون مخرج/منبع نمایش داده نشود",
          "رکوردهای خالی به‌عنوان صفر واقعی یا خطای دسترسی تفکیک شوند",
          "گزارش بدون دستکاری داده"
        ],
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
        ]
      },
      "operational_contract": {
        "entry_table": "visit_reports",
        "write_tables": []
      }
    }
  },
  {
    "module_key": "taj.actions",
    "is_enabled": true,
    "workflow_version": 1,
    "write_policy": "read_only",
    "source_tables": ["cafes","customer_followups","operational_missions","daily_missions","mission_stops","visit_reports","notifications","organizations"],
    "workflow": {
      "stages": [{"id":"overdue","label":"اقدامات و پیگیری‌های موعدگذشته","interaction":"in_place"}],
      "ui_presentation": {"accent":"#39D8E8","profile_cards":"horizontal_casefile_with_collapsible_history","workspace_pattern":"taj_overdue_action_queue","preserve_existing_data":true},
      "specialized_flow": {
        "outputs":["فهرست اقدامات باز و موعدگذشته","جزئیات اقدام و مشتری"],
        "purpose":"مرکز یکپارچه اقدامات، پیگیری‌ها و مأموریت‌های TAJ",
        "related_modules":["taj.crm","taj.missions","taj.sales"],
        "contract_version":"taj-actions-v1",
        "validation_rules":["فقط موارد باز با موعد گذشته نمایش داده شوند","منبع و مشتری واقعی حفظ شود","هیچ موردی بدون ثبت نتیجه بسته نشود"],
        "execution_sequence":["خواندن پیگیری‌ها و مأموریت‌های واقعی","گروه‌بندی بر اساس محدوده و مشتری","نمایش جزئیات در پنجره شناور","ارجاع تکمیل مأموریت به گردش‌کار اصلی"],
        "required_source_tables":["cafes","customer_followups","operational_missions","daily_missions","mission_stops","visit_reports"]
      },
      "operational_contract":{"entry_table":null,"read_tables":["cafes","customer_followups","operational_missions","daily_missions","mission_stops","visit_reports","notifications","organizations"],"write_tables":[]}
    }
  }  ,
  {
    "module_key": "taj.crm",
    "is_enabled": true,
    "workflow_version": 1,
    "write_policy": "confirm_before_write",
    "source_tables": ["cafes","customer_contacts","customer_followups","visit_reports","taj_neighborhood_catalog","taj_neighborhood_aliases","territories","territory_neighborhoods","operation_events"],
    "workflow": {
      "stages": [
        {"id":"customer_search","label":"جست‌وجوی مشتری و تشخیص مشابه","interaction":"in_place"},
        {"id":"customer_selection","label":"انتخاب جدید یا قبلی","interaction":"in_place"},
        {"id":"customer_profile","label":"تکمیل پروفایل و تماس تصمیم‌گیر","interaction":"in_place"},
        {"id":"visit_report","label":"ثبت گزارش ویزیت","interaction":"in_place"},
        {"id":"needs_review","label":"بررسی نیاز و شرایط تأمین","interaction":"in_place"},
        {"id":"next_step","label":"تعیین گام بعدی","interaction":"in_place"},
        {"id":"preview","label":"پیش‌نمایش","interaction":"in_place"},
        {"id":"confirm","label":"تأیید نهایی","interaction":"in_place"}
      ],
      "specialized_flow": {
        "contract_version": "1.0.0",
        "purpose": "پرونده مشتری، تماس‌ها، گزارش ویزیت و پیگیری",
        "related_modules": ["taj.missions","taj.sales","taj.reports","taj.products"],
        "execution_sequence": ["جست‌وجوی مشتری و تشخیص مشابه","انتخاب جدید/قبلی","تکمیل پروفایل و تماس تصمیم‌گیر","ثبت گزارش ویزیت","بررسی نیاز/مصرف/تأمین‌کننده/شرایط","تعیین گام بعدی","پیش‌نمایش","تأیید نهایی"],
        "required_source_tables": ["cafes","customer_contacts","customer_followups","visit_reports","taj_neighborhood_catalog","taj_neighborhood_aliases","territories","territory_neighborhoods","operation_events"],
        "validation_rules": ["جلوگیری از مشتری تکراری","عدم اتصال خودکار سوابق قدیمی","منطقه از فهرست زنده","تاریخ شمسی تهران","حفظ تاریخچه","عدم درخواست تعویض تأمین‌کننده در اولین ویزیت"],
        "outputs": ["پرونده مشتری","گزارش ویزیت","تماس معتبر","پیگیری زمان‌دار"]
      }
    }
  }
];
