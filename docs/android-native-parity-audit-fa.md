# ممیزی تبدیل کامل ALFA DRAGON به اپلیکیشن Native Android

تاریخ ممیزی: 2026-12-29
شاخه مبنا: feature/taj-crm-qa-complete-20261228-v3
SHA مبنا: a66bcac7d3e134436ebaf6c3c7f8a1163e9271a3

## تصمیم معماری
- اجرای APK باید کاملاً Native با Kotlin و Jetpack Compose باشد.
- WebView، PWA، Shortcut و بازکردن مرورگر برای ماژول‌های داخلی ممنوع است.
- نسخه وب فقط مرجع رفتار، داده، اعتبارسنجی و گردش‌کار است.
- همان Supabase API، JWT نشست کاربر و RLS حفظ می‌شود.
- هیچ تغییری در main، انتشار یا دیتابیس عملیاتی در این شاخه انجام نمی‌شود.

## وضعیت مشاهده‌شده
- رجیستری زنده: ۴ ریشه فعال و ۲۵ زیرماژول فعال؛ برای همه Workflow فعال وجود دارد.
- Native فعلی: احراز هویت Magic Link و رمز اختصاصی، نشست رمزگذاری‌شده با Android Keystore و زیرساخت اولیه WorkManager دارد.
- Native فعلی: فقط چند صفحه تخصصی TAJ دارد؛ سه ریشه ALFA/GROWTH/SMART به وب هدایت می‌شوند.
- Native فعلی: پاسخ bootstrap را برای فهرست ماژول‌ها مصرف می‌کند اما Workflowهای bootstrap را وارد موتور اجرایی نمی‌کند.
- Native فعلی: برای بسیاری از زیرماژول‌ها NativeDataScreen صرفاً شمار رکورد و چند عنوان را نشان می‌دهد؛ این معادل Workflow وب نیست.
- وب: هر Workflow شامل نسخه، سیاست نوشتن، مراحل، جداول منبع، قرارداد عملیاتی، منابع ضروری و قواعد تخصصی است؛ اجرای Native باید همین قراردادها را رعایت کند.

## فهرست ریشه‌ها و زیرماژول‌های فعال

### TAJ
- taj.crm
- taj.products
- taj.sales
- taj.missions
- taj.reports
- taj.actions

### ALFA
- alfa.accounts
- alfa.opportunities
- alfa.requirements
- alfa.evidence
- alfa.suppliers
- alfa.quotes
- alfa.proposals
- alfa.followups
- alfa.analytics

### GROWTH
- growth.routine
- growth.habits
- growth.health
- growth.fitness
- growth.finance
- growth.learning

### SMART
- smart.overview
- smart.priorities
- smart.risks
- smart.cross_analysis

## قواعد غیرقابل‌چشم‌پوشی
1. نقش taj_operator فقط به TAJ و زیرماژول‌هایش دسترسی دارد؛ نقش مدیر/مالک مطابق پاسخ سرور.
2. همه خواندن‌ها با نشست کاربر و RLS انجام می‌شود؛ هیچ کلید service-role در APK قرار نمی‌گیرد.
3. هر عملیات نوشتن باید از RPC/Action مجاز همان Workflow عبور کند؛ پیش‌نمایش و تأیید نهایی الزامی است.
4. حذف عمومی و بازنویسی بی‌ردپا ممنوع؛ تاریخچه باید حفظ شود.
5. پس از نوشتن، همان رکورد و داده‌های مرتبط مجدداً خوانده و تأیید می‌شوند.
6. تاریخ و ساعت رابط بر مبنای تقویم شمسی و Asia/Tehran است.
7. پیش‌نویس محلی و فایل‌ها باید با ذخیره‌سازی امن Native مدیریت شوند.
8. هیچ صفحه‌ای نباید با داده ساختگی یا فرم عمومیِ بی‌ارتباط پر شود.

## نقشه اجرای مرحله‌ای
1. Native shell و ناوبری چهار ریشه، رجیستری و Workflow runtime.
2. قرارداد احراز هویت، نشست و ثبت رضایت دستگاه؛ رفع خطای تطبیق پاسخ API.
3. تکمیل و آزمون TAJ بدون حذف قابلیت‌های موجود.
4. پیاده‌سازی تخصصی ALFA بر اساس ۹ Workflow فعال.
5. پیاده‌سازی تخصصی GROWTH بر اساس ۶ Workflow فعال.
6. پیاده‌سازی تخصصی SMART بر اساس ۴ Workflow فعال و منابع چندماژولی.
7. فایل/PDF، اعلان‌ها، ذخیره پیش‌نویس، دسترس‌پذیری و بهینه‌سازی Android.
8. آزمون کامل نقش‌ها، RLS، جریان‌های خواندن/نوشتن، عدم تکرار، آفلاین و ساخت APK.

## دروازه انتشار
هر مرحله باید build و آزمون‌های خود را بگذراند. APK آزمایشی فقط برای تست ارائه می‌شود. ادغام PR، تغییر main، انتشار و تغییر Edge Function/DB عملیاتی نیازمند تأیید جداگانه است.
