#!/usr/bin/env python3
"""Static guardrails for TAJ operator authorization; no live data is accessed."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
playwright_config = (ROOT / "playwright.config.mjs").read_text(encoding="utf-8")
navigation_tests = (ROOT / "tests/ui-navigation.spec.mjs").read_text(encoding="utf-8")
assert "forbidOnly: Boolean(process.env.CI)" in playwright_config, "CI must reject focused Playwright tests"
assert "test.only(" not in navigation_tests, "Focused Playwright tests must not be committed"
api = (ROOT / "supabase/functions/alfa-dragon-api/index.ts").read_text(encoding="utf-8")
app = (ROOT / "public/app.js").read_text(encoding="utf-8")
pdf_worker = (ROOT / "supabase/functions/taj-pdf-worker/index.ts").read_text(encoding="utf-8")
migration_path = ROOT / "supabase/migrations/20261224120000_scope_taj_operator_writes_to_crm_rpc.sql"
assert migration_path.is_file(), "TAJ operator RLS migration is missing"
migration = migration_path.read_text(encoding="utf-8")

assert 'app_metadata?.dashboard_role === "taj_operator"' in api
assert 'if (isTajOperator && action === "write")' in api
assert 'TAJ_OPERATOR_CRM_RPC_REQUIRED' in api
assert 'if (isTajOperator && action === "event")' in api
assert 'TAJ_OPERATOR_EVENTS_REQUIRE_CRM_COMMIT' in api
assert 'if (moduleKey !== "taj.crm" || workflow.write_policy !== "confirm")' in api
assert 'action === "crm_commit"' in api
assert 'action === "crm_finalize_draft"' in api

assert "private.can_write_taj_crm_org" in migration
assert "current_setting('app.taj_crm_write', true) = 'on'" in migration
assert "perform set_config('app.taj_crm_write','on',true);" in migration
assert "not private.can_write_taj_crm_org(v_org)" in migration
assert "CREATE OR REPLACE FUNCTION public.alfa_dragon_finalize_crm_draft" in migration
assert "perform set_config('app.taj_crm_write','on',true);" in migration
assert "CREATE OR REPLACE FUNCTION private.can_write_org" in migration
assert "dashboard_role" in migration and "<> 'taj_operator'" in migration
assert "CREATE OR REPLACE FUNCTION private.can_manage_org" in migration
assert "CREATE POLICY taj_operator_scope_guard ON public.operation_events AS RESTRICTIVE" in migration

policy_map = {
    "cafes": ("cafes_org_insert", "cafes_org_update"),
    "customer_contacts": ("customer_contacts_org_insert", "customer_contacts_org_update"),
    "customer_followups": ("customer_followups_org_insert", "customer_followups_org_update"),
    "territories": ("territories_org_insert", "territories_org_update"),
    "visit_reports": ("visit_reports_org_insert", "visit_reports_org_update"),
}
for table, policy_names in policy_map.items():
    for policy_name in policy_names:
        assert f"CREATE POLICY {policy_name} ON public.{table}" in migration, f"Missing CRM RLS policy: {policy_name}"
assert "CREATE POLICY followup_notifications_recipient_insert ON public.followup_notifications" in migration
assert "CREATE POLICY operation_events_org_insert ON public.operation_events" in migration
assert "CREATE POLICY operation_events_org_read ON public.operation_events" in migration
assert "module_key LIKE 'taj.%'" in migration
assert "CREATE POLICY taj_operator_scope_guard ON public.notifications AS RESTRICTIVE" in migration
assert "source_module LIKE 'taj.%'" in migration

for forbidden in ("DROP TABLE", "TRUNCATE ", "DELETE FROM ", "DROP SCHEMA"):
    assert forbidden not in migration.upper(), f"Destructive SQL is not allowed: {forbidden}"

# The browser-invoked PDF worker must answer CORS preflight and allow only the production app origin.
assert '"Access-Control-Allow-Origin": "https://armanprok0099-star.github.io"' in pdf_worker
assert '"Access-Control-Allow-Methods": "POST, OPTIONS"' in pdf_worker
assert 'if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: corsHeaders });' in pdf_worker

print("PASS: TAJ operators are isolated to TAJ reads and confirmation-gated CRM RPC writes.")


# Both CRM write RPCs must remain invoker-security functions; the helper alone is definer-security.
for function_name in ("alfa_dragon_commit_crm_visit", "alfa_dragon_finalize_crm_draft"):
    start = migration.index(f"CREATE OR REPLACE FUNCTION public.{function_name}")
    body_start = migration.find("AS $function$", start)
    body_end = migration.find("$function$", body_start + len("AS $function$"))
    assert start >= 0 and body_start > start and body_end > body_start
    signature = migration[start:body_start]
    assert "SECURITY INVOKER" in signature
    assert "SECURITY DEFINER" not in signature
    assert migration[body_end + len("$function$"):].lstrip().startswith(";")


# Preserve the same RLS predicates while hoisting JWT reads into initplans.
assert "ALTER POLICY %I ON %I.%I" in migration
assert "replace(policy_row.qual, 'auth.jwt()', '(select auth.jwt())')" in migration
assert "replace(policy_row.with_check, 'auth.jwt()', '(select auth.jwt())')" in migration
assert "$policy_initplan$" in migration


# Preserve report-only member inserts while consolidating overlapping INSERT policies.
assert "DROP POLICY IF EXISTS generated_documents_member_report_insert ON public.generated_documents" in migration
assert "CREATE POLICY generated_documents_org_insert ON public.generated_documents FOR INSERT TO authenticated" in migration
assert "record_type = 'section_report'" in migration


# Mission handoff, manager push, and completion workflow guardrails.
# The final CRM migration must preserve caller-scoped RLS on both write RPCs.
crm_final_migration = (ROOT / "supabase/migrations/20261227132251_taj_crm_optional_profile_visit_date.sql").read_text(encoding="utf-8")
for function_name in ("alfa_dragon_commit_crm_visit", "alfa_dragon_finalize_crm_draft"):
    start = crm_final_migration.index(f"CREATE OR REPLACE FUNCTION public.{function_name}")
    body_start = crm_final_migration.find("AS $function$", start)
    signature = crm_final_migration[start:body_start]
    assert "SECURITY INVOKER" in signature, f"{function_name} must remain SECURITY INVOKER"

mission_migration_path = ROOT / "supabase/migrations/20261227132302_mission_followup_push_completion.sql"
assert mission_migration_path.is_file(), "Central mission workflow migration is missing"
mission_migration = mission_migration_path.read_text(encoding="utf-8")
push_worker = (ROOT / "supabase/functions/alfa-dragon-push/index.ts").read_text(encoding="utf-8")
app = (ROOT / "public/app.js").read_text(encoding="utf-8")
push_config = (ROOT / "supabase/config.toml").read_text(encoding="utf-8")

for required in (
    "operational_missions",
    "notifications",
    "notifications_hourly_mission_unique",
    "alfa_dragon_enqueue_hourly_mission_reminders",
    "extract(hour from v_local) not between 10 and 22",
    "Asia/Tehran",
    "cron.schedule",
    "mission_hub_complete_with_report",
    "om.role in ('owner','admin','manager')",
    "MISSION_NOT_DUE_YET",
    "mission_completion_report",
    "for v_manager_id in",
):
    assert required in mission_migration, f"Mission workflow migration is missing: {required}"

assert "ACTIVE_MANAGER_MEMBERSHIP_REQUIRED" in api
assert '["owner","admin","manager"].includes(String(membership?.role || ""))' in api, "Active managers must be allowed to register their own push subscription"
assert 'action === "push_public_config"' in api
assert 'action === "push_register"' in api
assert "public_key" in api and "private_key" not in api[api.index('if (action === "push_public_config")'):api.index('if (action === "set_owner_password")')]
assert 'missionUrl' in push_worker and 'encodeURIComponent(notice.record_id)' in push_worker
assert 'notificationclick' in (ROOT / "public/sw.js").read_text(encoding="utf-8")
assert '[functions.alfa-dragon-push]' in push_config and 'verify_jwt = false' in push_config
assert 'const followupDate = addField(reportBox, "تاریخ مراجعه بعدی — تقویم شمسی تهران", "followup_" + i, "date");' in app
assert 'parseJalaliDateInput(r.followupDate,"date")+"T10:00:00+03:30"' in app
assert 'function enablePushForCurrentDevice' in app
assert 'function openMissionCompletionDialog' in app
assert 'mission_hub_complete_with_report' in app
assert 'smart-insights-priority-detail' in app
assert 'const missionDeepLink=new URLSearchParams(window.location.search).get("mission")' in app

for forbidden in ("DROP TABLE", "TRUNCATE ", "DELETE FROM ", "DROP SCHEMA"):
    assert forbidden not in mission_migration.upper(), f"Destructive SQL is not allowed in mission migration: {forbidden}"

# Sales prices and invoice quantities are kg-only, enforced in UI and database.
sales_kg_migration = (ROOT / "supabase/migrations/20261227132311_taj_sales_kg_unit_guard.sql").read_text(encoding="utf-8")
for required in (
    "products_default_unit_kg_chk",
    "product_price_versions_unit_kg_chk",
    "invoice_items_unit_kg_chk",
    "validate constraint products_default_unit_kg_chk",
    "validate constraint product_price_versions_unit_kg_chk",
    "validate constraint invoice_items_unit_kg_chk",
):
    assert required in sales_kg_migration.lower(), f"kg unit migration is missing: {required}"
assert 'pfield("unit","مبنای قیمت","text",[["kg","کیلوگرم"]],true);' in app
assert '["unit","واحد","select",true,[["kg","کیلوگرم"]]]' in app
assert '["unit","واحد","text",true]' not in app, "Invoice item unit must not be free text"
invoice_migration = (ROOT / "supabase/migrations/20261227132322_taj_sales_invoice_atomic_workflow.sql").read_text(encoding="utf-8")
for required in ("alfa_dragon_commit_invoice", "security invoker", "price_version_id", "invoice_items", "final_confirmation_required"):
    assert required in invoice_migration.lower(), f"atomic invoice migration is missing: {required}"
assert 'if (action === "sales_commit_invoice")' in api, "Authenticated sales invoice API action is required"
assert "createTajSalesWorkspace(content,module,workflow,results" in app, "Custom atomic sales workspace is required"
for policy in (
    "invoices_atomic_insert_guard",
    "invoices_atomic_update_guard",
    "invoices_no_delete_guard",
    "invoice_items_atomic_insert_guard",
    "invoice_items_atomic_update_guard",
    "invoice_items_no_delete_guard",
):
    assert policy in invoice_migration, f"Sales RLS guard is missing: {policy}"
assert "set_config('app.taj_sales_write','on',true)" in invoice_migration

assert 'module.module_key === "taj.sales"' in app

assert 'addField("default_unit","واحد پیش‌فرض",null,[["kg","کیلوگرم"]],true);' in app
assert '[["kg","کیلوگرم"],["g","گرم"],["unit","عدد"]]' not in app
assert '[["kg","کیلوگرم"],["g","گرم"],["unit","عدد"],["bag","بسته"]]' not in app


# TAJ customer directory, invoice PDF confirmation, Jalali monthly target, and action queue.
taj_target_migration_path=ROOT / "supabase/migrations/20261228144629_taj_sales_targets_actions_and_invoice_pdf.sql"
assert taj_target_migration_path.is_file(), "TAJ target/action/invoice PDF migration is missing"
taj_target_migration=taj_target_migration_path.read_text(encoding="utf-8")
for required in (
    "create table if not exists public.taj_sales_targets",
    "revoke all on table public.taj_sales_targets from anon,authenticated",
    "month_start date not null",
    "next_month_start date not null",
    "unique (organization_id,user_id,jalali_year,jalali_month)",
    "get_taj_sales_target_progress",
    "private.can_manage_org(p_organization_id)",
    "security invoker",
    "request_taj_invoice_pdf",
    "alfa_dragon_void_invoice",
    "void_reason text",
    "INVOICE_VOID_REASON_REQUIRED",
    "FINAL_INVOICE_NOT_FOUND",
    "generated_documents_invoice_pdf_insert",
    "generated_documents_invoice_manager_select_scope",
    "invoices_manager_select_scope",
    "invoice_items_manager_select_scope",
    "private.can_manage_org(organization_id)",
    "notifications_dedupe_key_uidx",
    "alfa_dragon_normalize_cafe_identity",
    "'ئ','ی'",
    "'ؤ','و'",
    "taj.actions",
    "write_policy='read_only'",
):
    assert required.lower() in taj_target_migration.lower(), f"TAJ target/action migration missing: {required}"
assert "drop table" not in taj_target_migration.lower() and "delete from" not in taj_target_migration.lower()
pdf_dispatch_migration_path=ROOT / "supabase/migrations/20261228150000_schedule_taj_pdf_worker_dispatch.sql"
assert pdf_dispatch_migration_path.is_file(), "TAJ PDF worker dispatch migration is missing"
pdf_dispatch_migration=pdf_dispatch_migration_path.read_text(encoding="utf-8")
assert "taj-pdf-worker-dispatch" in pdf_dispatch_migration
assert "functions/v1/taj-pdf-worker" in pdf_dispatch_migration
assert "pdf_worker_config" in pdf_dispatch_migration and "x-worker-token" in pdf_dispatch_migration
assert """body := '{"limit":5}'::jsonb""" in pdf_dispatch_migration
hardened_invoice_policy_path=ROOT / "supabase/migrations/20261228144705_harden_generated_documents_invoice_insert_policy.sql"
assert hardened_invoice_policy_path.is_file(), "Invoice PDF manager-only insert policy migration is missing"
hardened_invoice_policy=hardened_invoice_policy_path.read_text(encoding="utf-8")
assert "drop policy if exists generated_documents_invoice_pdf_insert" in hardened_invoice_policy
assert "create policy generated_documents_org_insert" in hardened_invoice_policy
assert "private.can_manage_org(organization_id)" in hardened_invoice_policy
assert 'invoice: "invoices"' in pdf_worker
assert 'if (type === "invoice" && data.status !== "final")' in pdf_worker
assert "get_taj_sales_target_progress" in app
assert "dashboard-sales-target-card" in app
assert "renderTajActionsWorkspace" in app and 'module.module_key === "taj.actions"' in app
assert "crm-customer-search" in app and "crm-customer-invoice-detail" in app
assert "request_taj_invoice_pdf" in app and "درخواست ساخت PDF را تأیید می‌کنی؟" in app
assert "سوابق فاکتور و خروجی PDF فقط برای حساب مدیر سازمان قابل‌دسترسی است." in app
assert "ابطال کنترل‌شده فاکتور" in app and "alfa_dragon_void_invoice" in app
invoice_workflow=(ROOT / "supabase/migrations/20261227132322_taj_sales_invoice_atomic_workflow.sql").read_text(encoding="utf-8")
assert "invoices_no_delete_guard" in invoice_workflow and "invoice_items_no_delete_guard" in invoice_workflow
assert "enqueueTajSalesTargetReminders" in push_worker
assert "currentTehranJalaliMonth" in push_worker and "dedupe_key" in push_worker
assert "appearanceAxis" in (ROOT / "public/visual-customization.js").read_text(encoding="utf-8")
assert "کم‌رنگی و محوشدگی (−)" in (ROOT / "public/visual-customization.js").read_text(encoding="utf-8")
assert "taj-products-card-action-group" in (ROOT / "public/visual-customization.js").read_text(encoding="utf-8")
assert "rect.width*.07" in app and "rect.height*.07" in app, "Touch activation guard must reject accidental edge taps while preserving a generous center target"

print("PASS: TAJ CRM, customer profiles, invoice history/PDF, Jalali target reminders, and action queue are present.")

# Native Android installation and per-device background-consent contract.
android_device_migration_path = ROOT / "supabase/migrations/20261228150100_android_native_device_consent.sql"
assert android_device_migration_path.is_file(), "Native Android device-consent migration is missing"
android_device_migration = android_device_migration_path.read_text(encoding="utf-8")
for required in (
    "android_native",
    "permission_setup_completed",
    "background_sync_consent",
    "background_sync_consent_at",
    "background_sync_revoked_at",
    "background_sync_status",
    "background_sync_checked_at",
    "app_version",
    "os_version",
):
    assert required in android_device_migration, f"Native device-consent migration missing: {required}"
for required in (
    '"android_native"',
    "background_sync_consent",
    "permission_setup_completed",
    "background_sync_status",
    "background_sync_revoked_at",
    "DEVICE_STATE_LOOKUP_FAILED",
    "membership_role",
    "access_profile",
):
    assert required in api, f"Native device registration API missing: {required}"
assert "drop table" not in android_device_migration.lower()
assert "delete from" not in android_device_migration.lower()
assert "truncate" not in android_device_migration.lower()
territory_workflow_migration_path=ROOT / "supabase/migrations/20261228144952_complete_taj_sales_territory_workflows.sql"
assert territory_workflow_migration_path.is_file(), "TAJ territory workflow migration is missing"
territory_workflow_migration=territory_workflow_migration_path.read_text(encoding="utf-8")
assert "ARRAY['taj_sales_targets','generated_documents']" in territory_workflow_migration
assert "alfa_dragon_sync_territory_neighborhood_from_visit" in territory_workflow_migration
assert "territory_neighborhoods_org_insert" in territory_workflow_migration
assert "territory_neighborhoods" in (ROOT / "tests/sql/rls-smoke.sql").read_text(encoding="utf-8")

android_manifest = (ROOT / "app/src/main/AndroidManifest.xml").read_text(encoding="utf-8")
android_activity = (ROOT / "app/src/main/java/com/alfadragon/app/MainActivity.kt").read_text(encoding="utf-8")
android_worker = (ROOT / "app/src/main/java/com/alfadragon/app/BackgroundSyncWorker.kt").read_text(encoding="utf-8")
assert "android.permission.POST_NOTIFICATIONS" in android_manifest
assert "android.permission.SYSTEM_ALERT_WINDOW" not in android_manifest
assert "android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS" not in android_manifest
assert "setupCompleted(userId: String)" in (ROOT / "app/src/main/java/com/alfadragon/app/SecureSessionStore.kt").read_text(encoding="utf-8") and "backgroundConsent(userId: String)" in (ROOT / "app/src/main/java/com/alfadragon/app/SecureSessionStore.kt").read_text(encoding="utf-8")
assert "android_native" in (ROOT / "app/src/main/java/com/alfadragon/app/ApiClient.kt").read_text(encoding="utf-8")
assert "PeriodicWorkRequestBuilder<BackgroundSyncWorker>(15" in android_worker
assert "hasSeenNotification" in android_worker and "markSeenNotification" in android_worker
print("PASS: native Android device consent is per-device, persisted, and uses scheduled WorkManager without overlay/battery-exemption permissions.")
