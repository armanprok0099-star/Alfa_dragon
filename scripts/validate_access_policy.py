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
assert 'text:"In the name of God"' in pdf_worker or 'text: "In the name of God"' in pdf_worker
assert "جناب آقای مهندس آرمان علیزاده" in pdf_worker
assert "شماره سند:" not in pdf_worker and "سامانه مدیریت ارتباط با مشتری و فروش" not in pdf_worker
assert 'payload.report_date||payload.to_date||payload.from_date||new Date().toISOString().slice(0,10)' in pdf_worker
assert 'data.invoice_number' in pdf_worker and 'data.customer_name_snapshot' in pdf_worker and 'invoiceCurrency' in pdf_worker
assert 'if (req.method === "OPTIONS") return new Response(null, { status: 204, headers: corsHeaders });' in pdf_worker

print("PASS: TAJ operators are isolated to TAJ reads and confirmation-gated CRM RPC writes.")

# Manager-only historical daily-form edits preserve the immutable date for all ordinary writes.
manager_daily_migration = (ROOT / "supabase/migrations/20261230130000_taj_crm_manager_historical_daily_forms.sql").read_text(encoding="utf-8")
daily_form_migration = (ROOT / "supabase/migrations/20261230120000_taj_crm_daily_form_atomic_commit.sql").read_text(encoding="utf-8")
manager_start = manager_daily_migration.index("create or replace function public.taj_crm_manager_daily_form_commit")
manager_body_start = manager_daily_migration.index("as $function$", manager_start)
manager_signature = manager_daily_migration[manager_start:manager_body_start]
assert "security invoker" in manager_signature.lower()
assert "private.can_manage_org(p_organization_id)" in manager_daily_migration
assert "app.taj_crm_historical_daily_form" in manager_daily_migration
assert "p_report_date < date '2026-03-21' or p_report_date > v_today" in manager_daily_migration
assert "organization_id,\n  ((payload->>'report_date'))" in daily_form_migration
assert "hashtextextended(p_organization_id::text || ':' || p_report_date::text,0)" in daily_form_migration
assert "DAILY_FORM_ALREADY_FINAL" in daily_form_migration
assert "MANAGER_REQUIRED_FOR_HISTORICAL_DAILY_FORM" in manager_daily_migration
assert "HISTORICAL_VISIT_DATE_REQUIRED" in manager_daily_migration

# A next-visit date entered in the TAJ daily CRM form must create a real daily mission stop.
daily_mission_handoff_path = ROOT / "supabase/migrations/20261231121000_taj_crm_daily_form_mission_handoff.sql"
assert daily_mission_handoff_path.is_file(), "TAJ CRM daily mission handoff migration is missing"
daily_mission_handoff = daily_mission_handoff_path.read_text(encoding="utf-8")
for required in (
    "private.taj_crm_create_daily_mission_for_visit",
    "security invoker",
    "app.taj_crm_daily_form",
    "app.taj_crm_write",
    "private.can_write_taj_crm_org",
    "daily_missions_org_insert",
    "mission_stops_org_insert",
    "taj_crm_followup_mission_created",
    "mission_stop_id",
    "MISSION_DATE_CANNOT_BE_IN_PAST",
    "nullif(btrim(p_territory->>'north_boundary'),'') is null",
    "nullif(btrim(p_territory->>'south_boundary'),'') is null",
    "nullif(btrim(p_territory->>'east_boundary'),'') is null",
    "nullif(btrim(p_territory->>'west_boundary'),'') is null",
):
    assert required in daily_mission_handoff, f"TAJ CRM mission handoff is missing: {required}"
helper_start = daily_mission_handoff.index("create or replace function private.taj_crm_create_daily_mission_for_visit")
helper_body = daily_mission_handoff.index("as $function$", helper_start)
assert "security invoker" in daily_mission_handoff[helper_start:helper_body].lower()
assert "security definer" not in daily_mission_handoff[helper_start:helper_body].lower()
link_helper_start = daily_mission_handoff.index("create or replace function private.taj_crm_link_visit_report_mission")
link_helper_body = daily_mission_handoff.index("as $function$", link_helper_start)
link_helper_signature = daily_mission_handoff[link_helper_start:link_helper_body].lower()
assert "security definer" in link_helper_signature
for required in (
    "app.taj_crm_daily_form",
    "app.taj_crm_write",
    "private.can_write_taj_crm_org",
    "status='final'",
    "updated_by=v_actor",
    "mission_id is null",
    "mission_stop_id is null",
):
    assert required in daily_mission_handoff[link_helper_start:], f"Narrow CRM mission-link helper is missing: {required}"
assert "revoke all on function private.taj_crm_link_visit_report_mission" in daily_mission_handoff.lower()
assert "grant execute on function private.taj_crm_link_visit_report_mission" in daily_mission_handoff.lower()
assert "drop table" not in daily_mission_handoff.lower() and "delete from" not in daily_mission_handoff.lower()
daily_form_smoke = (ROOT / "tests/sql/taj-daily-form-smoke.sql").read_text(encoding="utf-8")
assert "TAJ_DAILY_FORM_NEXT_VISIT_DID_NOT_CREATE_MISSION" in daily_form_smoke
assert "TAJ_DAILY_FORM_FOLLOWUP_MISSION_STOP_NOT_SAVED" in daily_form_smoke
assert "TAJ_DAILY_FORM_REPORT_MISSION_LINK_NOT_SAVED" in daily_form_smoke

# Native mission planning must use one caller-scoped, confirmation-gated transaction.
mission_plan_path = ROOT / "supabase/migrations/20261231123000_taj_mission_plan_atomic_commit.sql"
assert mission_plan_path.is_file(), "Atomic TAJ mission planning migration is missing"
mission_plan_migration = mission_plan_path.read_text(encoding="utf-8")
plan_start = mission_plan_migration.index("create or replace function public.taj_mission_plan_commit")
plan_body = mission_plan_migration.index("as $function$", plan_start)
plan_signature = mission_plan_migration[plan_start:plan_body].lower()
assert "security invoker" in plan_signature
assert "security definer" not in plan_signature
for required in (
    "p_confirm is distinct from true",
    "app.taj_crm_write",
    "private.can_write_taj_crm_org",
    "MISSION_STOP_COUNT_INVALID",
    "MISSION_STOP_IDS_AND_CUSTOMERS_MUST_BE_UNIQUE",
):
    assert required in mission_plan_migration, f"Atomic TAJ mission planning is missing: {required}"
assert "drop table" not in mission_plan_migration.lower() and "delete from" not in mission_plan_migration.lower()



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


# Mission handoff, member-scoped push, and completion workflow guardrails.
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

assert "ACTIVE_ORG_MEMBERSHIP_REQUIRED" in api
assert 'membership?.status !== "active"' in api, "Only active organization members may register a device-scoped push subscription"
assert '["owner","admin","manager"].includes(String(membership?.role || ""))' not in api, "Push registration must not depend on an unsupported manager membership role"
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
assert "get_taj_sales_target_progress" in app
assert "dashboard-sales-target-card" in app
assert "renderTajActionsWorkspace" in app and 'module.module_key === "taj.actions"' in app
assert "crm-customer-search" in app and "crm-customer-invoice-detail" in app
assert "taj-sales-invoice-pdf" in app and "generateInvoicePdf(module,invoice,pdfButton,pdfMessage)" in app
on_demand_pdf_migration_path=ROOT / "supabase/migrations/20261228211836_taj_pdf_on_demand_claim.sql"
assert on_demand_pdf_migration_path.is_file(), "On-demand PDF claim migration is missing"
on_demand_pdf_migration=on_demand_pdf_migration_path.read_text(encoding="utf-8")
assert "processing_token" in on_demand_pdf_migration and "processing_started_at" in on_demand_pdf_migration
assert "cron.schedule" not in on_demand_pdf_migration.lower()
assert 'body.action === "process_one"' in pdf_worker
assert 'is("processing_token", null)' in pdf_worker
assert 'processing_token: null, processing_started_at: null' in pdf_worker
assert 'action:"process_one",document_id:documentId' in app
assert 'openPdfScopeConfirmation("پیش‌نمایش PDF بخش"' in app and 'openPdfScopeConfirmation("پیش‌نمایش PDF فاکتور"' in app
assert "created_by !== authData.user.id" in pdf_worker and '["owner","admin"]' in pdf_worker
assert "openPdfScopeConfirmation" in app and "ad-pdf-confirm-dialog" in app
assert "window.confirm(" not in app[app.find("async function generateInvoicePdf"):app.find("function openPdfScopeConfirmation")]
assert "ALFA DRAGON  |" not in pdf_worker and "TAJ  |" not in pdf_worker
assert "TAJ customer card photo upload persists locally across CRM reload" in navigation_tests
assert "TAJ customer profile opens a prefilled new invoice" in navigation_tests
assert "on-demand" in pdf_worker.lower()
assert pdf_worker.count('reportModule === "taj" || String(reportModule).startsWith("taj.")') == 2
scoped_pdf_migration_path=ROOT / "supabase/migrations/20261228211838_taj_scoped_crm_sales_pdf_rpcs.sql"
assert scoped_pdf_migration_path.is_file(), "Scoped TAJ CRM/sales PDF RPC migration is missing"
scoped_pdf_migration=scoped_pdf_migration_path.read_text(encoding="utf-8").lower()
assert "request_taj_crm_report_pdf" in scoped_pdf_migration and "request_taj_sales_report_pdf" in scoped_pdf_migration
assert scoped_pdf_migration.count("security invoker") == 2
assert "p_confirm is distinct from true" in scoped_pdf_migration
assert "private.is_org_member" in scoped_pdf_migration and "private.can_manage_org" in scoped_pdf_migration
assert scoped_pdf_migration.count("private.can_export_module_table") == 2
assert "'from_date'" in scoped_pdf_migration and "'to_date'" in scoped_pdf_migration
assert "'items',v_items" in scoped_pdf_migration
assert "cron.schedule" not in scoped_pdf_migration
assert "reportItems" in pdf_worker and "اقلام فاکتورها" in pdf_worker
assert "request_taj_crm_report_pdf" in app and "request_taj_sales_report_pdf" in app
assert "crm-history-pdf-scope-launch" in app and "history-day-pdf" in app
assert "taj-sales-month-pdf" in app and "taj-sales-day-pdf" in app and "taj-sales-customer-day-pdf" in app and "taj-sales-range-pdf" in app

assert "process_one" in navigation_tests and "__qaPdfProcesses" in navigation_tests
assert "TAJ CRM global PDF preview selects a Jalali month" in navigation_tests
assert "TAJ sales range PDF includes only the selected Jalali date interval" in navigation_tests
assert "request_taj_crm_report_pdf" in (ROOT / "tests/sql/rls-smoke.sql").read_text(encoding="utf-8")
assert "request_taj_sales_report_pdf" in (ROOT / "tests/sql/rls-smoke.sql").read_text(encoding="utf-8")
assert "request_taj_invoice_pdf" in app and 'openPdfScopeConfirmation("پیش‌نمایش PDF فاکتور"' in app
assert "سوابق فاکتور و خروجی PDF فقط برای حساب مدیر سازمان قابل‌دسترسی است." in app
assert "ابطال کنترل‌شده فاکتور" in app and "alfa_dragon_void_invoice" in app
invoice_workflow=(ROOT / "supabase/migrations/20261227132322_taj_sales_invoice_atomic_workflow.sql").read_text(encoding="utf-8")
assert "invoices_no_delete_guard" in invoice_workflow and "invoice_items_no_delete_guard" in invoice_workflow
assert "enqueueTajSalesTargetReminders" in push_worker
assert "currentTehranJalaliMonth" in push_worker and "dedupe_key" in push_worker
assert "appearanceAxis" in (ROOT / "public/visual-customization.js").read_text(encoding="utf-8")
assert "کم‌رنگی و محوشدگی (−)" in (ROOT / "public/visual-customization.js").read_text(encoding="utf-8")
assert "taj-products-card-actions" in (ROOT / "public/products-mobile.js").read_text(encoding="utf-8")
assert "rect.width*.07" in app and "rect.height*.07" in app, "Touch activation guard must reject accidental edge taps while preserving a generous center target"


# Dedicated customer registration must be an authenticated, atomic profile-only RPC.
customer_profile_migration_path=ROOT / "supabase/migrations/20261228211834_taj_customer_profile_registration_rpc.sql"
assert customer_profile_migration_path.is_file(), "Dedicated TAJ customer registration migration is missing"
customer_profile_migration=customer_profile_migration_path.read_text(encoding="utf-8")
assert "CREATE OR REPLACE FUNCTION public.alfa_dragon_create_customer_profile" in customer_profile_migration
assert "SECURITY INVOKER" in customer_profile_migration
assert "auth.uid()" in customer_profile_migration
assert "private.can_write_taj_crm_org(v_org)" in customer_profile_migration
assert "perform set_config('app.taj_crm_write','on',true);" in customer_profile_migration.lower()
assert "REVOKE ALL ON FUNCTION public.alfa_dragon_create_customer_profile" in customer_profile_migration
assert "GRANT EXECUTE ON FUNCTION public.alfa_dragon_create_customer_profile" in customer_profile_migration
assert "INSERT INTO public.visit_reports" not in customer_profile_migration, "Profile-only registration must not create a visit report"
assert "DROP TABLE" not in customer_profile_migration.upper() and "DELETE FROM" not in customer_profile_migration.upper()

pdf_acl_migration_path=ROOT / "supabase/migrations/20261228211936_restrict_pdf_section_report_execute.sql"
assert pdf_acl_migration_path.is_file(), "PDF RPC privilege hardening migration is missing"
pdf_acl_migration=pdf_acl_migration_path.read_text(encoding="utf-8")
assert "REVOKE ALL ON FUNCTION public.request_pdf_section_report" in pdf_acl_migration
assert "FROM PUBLIC, anon" in pdf_acl_migration
assert "GRANT EXECUTE ON FUNCTION public.request_pdf_section_report" in pdf_acl_migration
assert "crm-customer-register-launch" in app and "crm-customer-list-launch" in app
assert "crm-customer-register-dialog" in app and "crm-customer-list-dialog" in app
assert "crm-customer-photo-add" in app and "alfa-dragon-visual-customization" in app
assert "crm-customer-new-invoice" in app and "state.pendingSalesCafeId" in app
assert "TAJ customer card photo upload persists locally across CRM reload" in navigation_tests
assert "TAJ customer profile opens a prefilled new invoice" in navigation_tests
assert 'supabase.rpc("alfa_dragon_create_customer_profile"' in app
assert "customer registration uses a separate preview-confirm dialog" in navigation_tests

print("PASS: TAJ CRM, customer profiles, invoice history/PDF, Jalali target reminders, and action queue are present.")
