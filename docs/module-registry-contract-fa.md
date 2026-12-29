# قرارداد یکپارچهٔ ماژول‌ها — ALFA DRAGON

آخرین ممیزی ساختار زنده: 2026-12-18

## مرجع قطعی ساختار
- فهرست ماژول‌ها: `public.dashboard_modules`
- گردش‌کار هر ماژول: `public.dashboard_workflows`
- تنظیمات پوسته و ناوبری: `public.dashboard_config`
- API باید فقط کلیدهای موجود در registry را بپذیرد؛ رابط نباید ماژول ریشه یا زیرماژول مستقل از دیتابیس جعل کند.
- ترتیب ریشه‌ها: `taj`, `alfa`, `growth`, `smart`.
- `smart_command` ماژول یا کلید جایگزین نیست؛ نام رسمی و یگانه `smart` است.

## ساختار زندهٔ ثبت‌شده
| ریشه | زیرماژول‌ها |
|---|---|
| TAJ | `taj.products`, `taj.crm`, `taj.sales`, `taj.missions`, `taj.reports`, `taj.actions` |
| ALFA | `alfa.accounts`, `alfa.opportunities`, `alfa.requirements`, `alfa.evidence`, `alfa.suppliers`, `alfa.quotes`, `alfa.proposals`, `alfa.followups`, `alfa.analytics` |
| GROWTH | `growth.health`, `growth.fitness`, `growth.routine`, `growth.finance`, `growth.learning`, `growth.habits` |
| SMART | `smart.overview`, `smart.cross_analysis`, `smart.risks`, `smart.priorities` |

شمار snapshot جدیدتر شاخه: ۲۹ ماژول فعال = ۴ ریشه + ۲۵ زیرماژول؛ ۲۹ گردش‌کار فعال. زیرماژول `taj.actions` در migration بعدی اضافه شده است.

## سیاست دسترسی و نوشتن
- ۱۸ گردش‌کار زیرماژول با سیاست `confirm`: عملیات فقط با پیش‌نمایش، تأیید نهایی صریح، JWT کاربر و RLS موجود مجاز است.
- ۷ گردش‌کار زیرماژول فقط‌خواندنی‌اند: `alfa.analytics`, چهار زیرماژول SMART، `taj.reports` و `taj.actions`.
- چهار گردش‌کار ریشه صرفاً پوسته/نمای کلی هستند و مجوز نوشتن مستقل ایجاد نمی‌کنند.
- حذف در همهٔ ماژول‌ها غیرفعال است.
- SMART فقط داده‌های TAJ، ALFA و GROWTH را تحلیل می‌کند؛ جدول عملیاتی مستقل یا نسخهٔ تکراری از داده‌های این سه ماژول ندارد.
- خالی بودن جدول از خطای RLS یا خطای دسترسی جدا نمایش داده می‌شود؛ دادهٔ آزمایشی یا ردیف ساختگی وارد نمی‌شود.

## قرارداد API
- `bootstrap`: دریافت registry و تنظیمات، اعتبارسنجی چهار ریشه، مراحل workflow و جداول منبع.
- `workflow`: دریافت قرارداد یک ماژول از registry.
- `read`: فقط جدول/ویوی اعلام‌شده در `source_tables` با JWT فراخواننده و RLS.
- `write`: فقط وقتی `write_policy=confirm`، با `confirm_final_write=true` و بدون امکان delete.
- عملیات تخصصی CRM: `neighborhood_search`, `crm_candidates`, `crm_profile_history`, `crm_finalize_draft`, `crm_commit`.
- ثبت رویداد: `event`.
- کلید `smart_command` در API پذیرفته نمی‌شود؛ کلید canonical برای مرکز فرماندهی `smart` است.

## وضعیت اجرای رابط
رابط فعلی هنگام ورود به هر زیرماژول، جداول اعلام‌شده در workflow را زنده می‌خواند. محیط تخصصی CRM در رابط پیاده‌سازی شده است؛ برای سایر زیرماژول‌ها نمایش عمومی داده‌های زنده و API عمومی `write` موجود است، اما فرم‌ها و فرایندهای تخصصی هر زیرماژول هنوز باید به‌صورت مرحله‌ای پیاده‌سازی و آزمون شوند. وجود workflow در دیتابیس به‌تنهایی به معنی تکمیل رابط عملیاتی آن نیست.

## بکاپ و بازیابی
- snapshot دیتابیس همهٔ جدول‌های پایهٔ عمومی و جدول‌های آرشیو منتخب private را ذخیره می‌کند و تعریف viewها، functionها، policyها، constraintها، indexها و triggerها را نیز در snapshot می‌آورد.
- جداول `dashboard_config`, `dashboard_modules`, `dashboard_workflows` دادهٔ ساختاری‌اند و باید جداگانه در manifest به‌عنوان registry coverage شمارش شوند.
- SMART به‌صورت مشتق‌شده پوشش داده می‌شود؛ دادهٔ مستقل برای آن ساخته نمی‌شود.
- بکاپ Storage جدا از snapshot دیتابیس است؛ Dropbox copy پس از تطبیق content hash ثبت می‌شود.
- بازیابی خودکار ممنوع است؛ فقط پس از اعتبارسنجی manifest/hash، پیش‌نمایش دامنهٔ بازیابی و تأیید صریح.

## مرز انتشار
migration رجیستری با نسخهٔ `20261218194122` و migration گردش‌کار تخصصی با نسخهٔ `20261218194126` در دیتابیس زنده اعمال شده‌اند؛ snapshot جدیدتر شاخه ۲۹ ماژول فعال و ۲۹ گردش‌کار فعال را نشان می‌دهد؛ پیش از انتشار باید با رجیستری زندهٔ Production دوباره تطبیق شود. این قرارداد، نگاشت چهار ریشه canonical و محدودیت‌های دسترسی/نوشتن را مستند می‌کند. هر migration جدید، تغییر RLS یا جایگزینی Edge Function فعال، تغییر production محسوب می‌شود و فقط پس از پیش‌نمایش و تأیید مستقل انجام خواهد شد.
