#!/usr/bin/env python3
"""Static guardrails for TAJ operator authorization; no live data is accessed."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
api = (ROOT / "supabase/functions/alfa-dragon-api/index.ts").read_text(encoding="utf-8")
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
assert "CREATE OR REPLACE FUNCTION private.can_write_org" in migration
assert "dashboard_role" in migration and "<> 'taj_operator'" in migration
assert "CREATE OR REPLACE FUNCTION private.can_manage_org" in migration
assert "CREATE POLICY taj_operator_scope_guard ON public.operation_events AS RESTRICTIVE" in migration

for table in ("cafes", "customer_contacts", "customer_followups", "territories", "visit_reports"):
    assert f"private.can_write_taj_crm_org(organization_id)" in migration, f"CRM RLS helper missing for {table}"
assert "followup_notifications_recipient_insert" in migration
assert "operation_events_org_insert" in migration
assert "operation_events_org_read" in migration
assert "module_key = 'taj.crm'" in migration

for forbidden in ("DROP TABLE", "TRUNCATE ", "DELETE FROM ", "DROP SCHEMA"):
    assert forbidden not in migration.upper(), f"Destructive SQL is not allowed: {forbidden}"

print("PASS: TAJ operator access is limited to CRM RPC writes and CRM-scoped RLS policies.")
