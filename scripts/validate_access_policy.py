#!/usr/bin/env python3
"""Static guardrails for TAJ operator authorization; no live data is accessed."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
api = (ROOT / "supabase/functions/alfa-dragon-api/index.ts").read_text(encoding="utf-8")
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
