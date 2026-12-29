-- Recreate the production TAJ-operator module boundary from a clean migration chain.
-- TAJ operators may access TAJ workflows only; ALFA and GROWTH data remains inaccessible.
-- This migration is idempotent and does not create any scheduler or background PDF job.

DO $restore_taj_module_guards$
DECLARE
  target record;
  deny_guard text := $policy$coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'$policy$;
BEGIN
  FOR target IN
    SELECT c.relname
    FROM pg_class c
    JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='public'
      AND c.relkind='r'
      AND c.relrowsecurity
      AND (left(c.relname,5)='alfa_' OR left(c.relname,7)='growth_')
    ORDER BY c.relname
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS taj_operator_scope_guard ON public.%I',target.relname);
    EXECUTE format(
      'CREATE POLICY taj_operator_scope_guard ON public.%I AS RESTRICTIVE FOR ALL TO authenticated USING (%s) WITH CHECK (%s)',
      target.relname,deny_guard,deny_guard
    );
  END LOOP;
END
$restore_taj_module_guards$;

-- Shared operational tables: deny unrelated operational data, but retain the
-- TAJ mission feed and the operator's own organization membership row.
DROP POLICY IF EXISTS taj_operator_scope_guard ON public.activity_logs;
CREATE POLICY taj_operator_scope_guard ON public.activity_logs
AS RESTRICTIVE FOR ALL TO authenticated
USING (coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator')
WITH CHECK (coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator');

DROP POLICY IF EXISTS taj_operator_scope_guard ON public.daily_tasks;
CREATE POLICY taj_operator_scope_guard ON public.daily_tasks
AS RESTRICTIVE FOR ALL TO authenticated
USING (coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator')
WITH CHECK (coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator');

DROP POLICY IF EXISTS taj_operator_scope_guard ON public.mission_requirements;
CREATE POLICY taj_operator_scope_guard ON public.mission_requirements
AS RESTRICTIVE FOR ALL TO authenticated
USING (coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator')
WITH CHECK (coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator');

DROP POLICY IF EXISTS taj_operator_scope_guard ON public.operational_missions;
CREATE POLICY taj_operator_scope_guard ON public.operational_missions
AS RESTRICTIVE FOR ALL TO authenticated
USING (
  coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR source_module = 'taj'
)
WITH CHECK (
  coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR source_module = 'taj'
);

DROP POLICY IF EXISTS taj_operator_scope_guard ON public.organization_members;
CREATE POLICY taj_operator_scope_guard ON public.organization_members
AS RESTRICTIVE FOR ALL TO authenticated
USING (
  coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR user_id = (select auth.uid())
)
WITH CHECK (
  coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR user_id = (select auth.uid())
);

COMMENT ON POLICY taj_operator_scope_guard ON public.operational_missions
IS 'TAJ operators can access only operational missions whose source_module is TAJ.';
COMMENT ON POLICY taj_operator_scope_guard ON public.organization_members
IS 'TAJ operators can access only their own organization membership row.';
