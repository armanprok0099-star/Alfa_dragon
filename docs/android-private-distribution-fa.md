# انتشار خصوصی APK اندروید ALFA DRAGON

این برنامه یک اپلیکیشن بومی Android با Jetpack Compose است؛ PWA یا میانبر وب‌سایت نیست.

## مسیر انتشار بدون Google Play

مسیر پیشنهادی برای استفاده شخصی و محدود به کاربران مشخص، **Android Developer Console — Limited distribution** است:

1. برنامه با یک کلید امضای ثابت (release keystore) امضا می‌شود.
2. نام بسته در Android Developer Console ثبت می‌شود.
3. دستگاه‌های مجاز از طریق لینک دعوت یا QR code تأیید می‌شوند.
4. فایل APK فقط از مسیر دعوت‌شده در اختیار دستگاه‌های مجاز قرار می‌گیرد؛ برنامه در Google Play منتشر یا فهرست عمومی نمی‌شود.
5. پیش از ثبت، باید واجدشرایط‌بودن نام بسته فعلی `com.alfadragon.app` بررسی شود؛ این روش برای نام بسته‌های جدیدی است که قبلاً در Android دیده/ثبت نشده‌اند. اگر نام فعلی واجدشرایط نباشد، قبل از اولین انتشار امضاشده آن را به شناسه یکتای دیگری تغییر می‌دهیم.
5. محدودیت فعلی این روش حداکثر ۵۰ دستگاه مجاز برای هر حساب است. این مسیر برای توزیع خارج از Google Play طراحی شده است.

مستندات رسمی:
- https://developer.android.com/developer-verification/limited-distribution
- https://support.google.com/android-developer-console/answer/16622972

## امضای امن نسخه نهایی

فایل debug فقط برای آزمون داخلی است و نباید نسخه پایدار توزیع باشد. برای نسخه نهایی باید یک release keystore ثابت و تحت مالکیت صاحب پروژه نگهداری شود. فایل کلید هرگز نباید وارد مخزن Git شود.

پس از آماده‌شدن کلید، این GitHub Actions secrets تنظیم می‌شوند:

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

Workflow به‌صورت خودکار APK امضاشده را می‌سازد و با نام `alfa-dragon-android-release-apk` به‌عنوان artifact کوتاه‌مدت ارائه می‌کند. در حال حاضر، تا وقتی کلید امن تنظیم نشده باشد، فقط artifact آزمایشی debug ساخته می‌شود.

**نکته:** برای به‌روزرسانی نصب‌های قبلی، همان release keystore باید حفظ شود. گم‌شدن یا تعویض کلید می‌تواند نصب نسخه‌های بعدی را روی نسخه قبلی ناممکن کند.
