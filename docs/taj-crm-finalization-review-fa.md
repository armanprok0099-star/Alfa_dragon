# TAJ CRM finalization — implementation and QA status

وضعیت فعلی: کد رابط و توابع روی شاخه بازبینی و PR #46 قرار دارد. چهار migration افزایشی این شاخه در پروژه Supabase اصلی اعمال و در فهرست migrationها ثبت شده‌اند؛ migration تاریخ، ستون visit_date را برای ۱۰ گزارش موجود از timestamp اصلی با منطقه زمانی تهران backfill کرده است. هیچ Edge Function جدیدی deploy نشده و PR هنوز merge نشده است. این تغییرات دیتابیس باید در ادامه QA و تطبیق نهایی تأیید شوند.

## Confirmed product decisions
- A visit report may be independent, linked to an existing customer profile, or create a new profile.
- Product and sales price basis is kilogram (kg).
- Final confirmation uses the in-app report preview; PDF export remains available from report history.
- New visit date is system-generated from the database clock in Asia/Tehran, displayed as Jalali, read-only, inside the area/boundaries card.
- Existing report history, profile snapshots, 20-row entry layout, RLS, explicit final confirmation, and read-after-write verification remain required.

## Live schema observations (read-only)
- `public.visit_reports.cafe_id` is nullable; reports already contain customer and territory snapshot columns.
- در زمان بررسی اولیه ستون اختصاصی `visit_date` وجود نداشت؛ migration `20261227132251` اکنون آن را اضافه و برای گزارش‌های قبلی backfill کرده است.
- Production counts at inspection: cafes=5, visit_reports=10, territories=0, taj_neighborhood_catalog=369.
- The original commit RPC created a cafe whenever `cafe_id` was null; nullable schema alone did not provide standalone reporting.
- Product unit inspection: all 29 `products.default_unit` rows and all 29 `product_price_versions.unit` rows were `kg`. No `invoice_items` rows existed to validate yet.
- چهار migration اعمال‌شده: `20261227132251`, `20261227132302`, `20261227132311`, `20261227132322`. هیچ جدول یا رکوردی حذف نشده؛ با این حال backfill تاریخ گزارش‌های موجود یک تغییر داده‌ای محدود و واقعی بوده است.

## Branch implementation (not deployed)
- Added authenticated database-time RPC `alfa_dragon_server_time`; the Edge Function reads it through the authenticated user client. The UI displays its timestamp as Jalali/Tehran and blocks preview/commit if it cannot be loaded.
- The commit path carries the date used in the preview; the database rejects finalization if Tehran's date crossed midnight before confirmation. The database trigger remains the authoritative source and prevents later date edits.
- Added `visit_reports.visit_date`, backfill from the original report creation timestamp in Asia/Tehran, immutable insert/update trigger, and an organization-scoped operation ID with a unique index for idempotent retries.
- Reworked both `alfa_dragon_commit_crm_visit` and `alfa_dragon_finalize_crm_draft`:
  - linked mode validates organization ownership; existing customer/contact records are not changed when `update_profile=false`;
  - optional profile creation is explicit;
  - standalone mode leaves `cafe_id` null and writes customer/contact details to report snapshots without inserting a cafe or contact;
  - follow-ups for standalone reports attach to `visit_report_id` with `cafe_id` null, so they do not create orphan customer references;
  - retries with the same organization + operation ID return the original report instead of duplicating it.
- CRM row UI now has an explicit profile-link/create checkbox. It defaults off for a new customer, turns on when an existing profile is selected, and can be turned off to save a standalone snapshot.
- History month grouping, filtering, timeline ordering, and latest-report selection now prefer `visit_date`.
- PDF worker labels `visit_date` as the Tehran Jalali visit date.
- Read-after-write verification checks the report's actual `cafe_id` and `visit_date`; it checks a cafe row only when the report was meant to link/create a profile.
- PWA cache versions and the static PWA validator were updated for the branch assets.

## QA status
- Latest complete pre-parity-fix CI run at head `0fcf63bf`: all six workflows passed, including 26 Playwright browser tests (desktop/mobile), isolated full Supabase migration reset, TAJ operator RLS boundaries, backend type-check, PWA/security validation, dashboard validation, and demo validation.
- A final authorization review found that the API push-registration role allowlist initially omitted `manager` while mission reminders and completion allow `owner/admin/manager`. The branch API now includes `manager`, and the static access-policy validator asserts the three-role parity.
- Sales review found that the generic invoice form did not provide an atomic header+line-item confirmation path. The branch now uses the dedicated atomic invoice RPC and a browser test for the full sales journey. The six-workflow run for the current candidate is in progress; release remains blocked until it completes.
- An earlier iteration of the migration passed the isolated Supabase migration reset and RLS smoke test. The later addition of draft-finalization support and the date-bound confirmation guard still requires a fresh isolated run.
- At commit `77d6481`, backend type-check, PWA validation, dashboard validation, demo validation, and isolated database validation completed successfully. The browser test run was cancelled because newer commits were pushed while it was running.
- A PWA validation failure on an earlier commit was traced to stale expected asset versions in `scripts/validate_pwa.py`; the validator was updated. The next run must confirm the fix on the latest head.
- The hourly reminder and atomic mission-completion migration are part of the branch migration set; CI initially exposed a duplicate timestamp caused by two migration files sharing `20261227133000`. The duplicate files were removed, leaving one migration at that version. A fresh complete run on the latest head is required before release.
- PDF export, desktop/Android journeys, midnight date guard, linked/standalone follow-up paths, and no-duplicate retry behavior still need final end-to-end evidence.

## Remaining QA gates
- Standalone report: cafe count unchanged; `cafe_id=NULL`; customer/contact/territory snapshots complete.
- Existing profile linked: correct cafe and organization; no cross-organization references.
- New profile checkbox: exactly one cafe and optional contact created only when explicitly selected.
- `update_profile=false`: no existing cafe/contact mutation.
- Standalone and linked follow-up paths: no orphan notification; standalone follow-up keeps `cafe_id=NULL` and a valid `visit_report_id`.
- Date: compare database RPC timestamp, `visit_date`, and Jalali UI at Tehran midnight; test device timezone Europe/Berlin and an intentionally offset device clock; verify date remains non-editable and stale preview date is rejected.
- History: 20-row layout, month grouping/filtering, timeline order, snapshots, and PDF export use `visit_date`.
- Units: keep kg defaults and historical price versions; validate invoice creation once invoice-item fixtures exist.
- Security: anon rejected; authenticated organization membership enforced; TAJ operator writes only through the controlled RPC; no service-role key exposed to the client.
- Failure/retry: partial multi-row commit stops safely, exact committed IDs are reported, reload recovers state, and same operation ID cannot duplicate.
- Desktop and Android browser journeys, PWA cache behavior, PDF worker and manual-save fallback.
- Run the full migration set against a disposable schema snapshot after the latest migration edit.

## Release gate
No production SQL, merge to `main`, or deployment until the latest migration, backend, PWA, browser, PDF, and visual QA results are reviewed and the user explicitly approves final integration and release.

## Added mission and notification workflow (branch only)
- Each CRM visit row now asks for a next-visit date with the existing Jalali calendar widget (Asia/Tehran) and a separate free-text next-visit note. The date is stored as a Tehran-local 10:00 due timestamp so it has a stable date boundary while the UI remains date-only.
- The existing `customer_followups` insert trigger already synchronizes each follow-up to `operational_missions`; the CRM path keeps the same report ID and customer linkage, including standalone reports.
- SMART priorities and risk workflows now include `operational_missions` and `notifications` in their authorized read contracts. The mission queue lists overdue, today, and future scheduled missions with their exact Jalali/Tehran due date; future missions remain visible but their completion action is disabled until the due date. Future-dated missions do not create premature notifications; the notification center provides a direct handoff when the due day arrives.
- Added a floating “انجام مأموریت” report dialog. Its final action calls an atomic, manager-authorized RPC that writes the manager's report to `operation_events` and closes the matching mission in one database transaction; the UI then reads both records back before reporting success.
- Hourly manager reminders are scheduled for each open mission due on the current Tehran date, once per local hour from 10:00 through 22:00. Duplicate prevention is enforced by a partial unique index. Message wording alternates between the two requested variants.
- Mission lifecycle notifications are addressed to active organization owners/admins/managers. The existing push worker dispatches each queued notification to every registered push subscription for that manager.
- Added an explicit per-device “فعال‌سازی اعلان این دستگاه” control. It requests browser permission only after a user click, registers the Web Push subscription, and restricts subscription registration to active owner/admin/manager accounts. The public VAPID key is returned by the API; private VAPID material remains server-side. Push clicks deep-link to the related mission.
- The push worker endpoint is configured for its internal worker-token authentication (`verify_jwt=false`); it still validates the private worker token before dispatch.

## Mission / push verification and limits
- Read-only production inspection confirmed the VAPID secret names and push worker configuration exist, but the live `push_subscriptions` table currently has zero subscriptions. Each manager device must opt in once after the approved release; a browser cannot be subscribed silently.
- Web Push supports active subscribed Android/desktop browsers and installed PWAs where the browser exposes Push API. The device must have internet access to receive the push; when the app is closed, the service worker can display it. A device with no network cannot receive a live notification until it reconnects.
- No production migration or Edge Function deployment has been run. The new cron job, RPCs, workflow registry changes, API push config route, and UI are branch-only until release approval.
