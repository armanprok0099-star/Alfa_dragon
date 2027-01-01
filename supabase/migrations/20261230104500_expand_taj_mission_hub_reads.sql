-- Expose the linked mission/customer records required by the native mission and reminder centers.
-- Metadata only: no user records are created, updated, or deleted.
-- Apply only after the user separately approves the production release.

do $migration$
declare
  v_tables text[] := array[
    'operational_missions',
    'mission_requirements',
    'daily_missions',
    'mission_stops',
    'visit_reports',
    'customer_followups',
    'cafes',
    'customer_contacts',
    'notifications',
    'operation_events',
    'territories',
    'territory_neighborhoods',
    'followup_notifications'
  ];
  v_module text;
begin
  foreach v_module in array array['taj.missions','taj.actions'] loop
    update public.dashboard_workflows w
    set source_tables = (
          select array_agg(distinct t order by t)
          from unnest(coalesce(w.source_tables, array[]::text[]) || v_tables) as t
        ),
        workflow = jsonb_set(
          w.workflow,
          '{operational_contract,read_tables}',
          (
            select coalesce(jsonb_agg(to_jsonb(x.t) order by x.t), '[]'::jsonb)
            from (
              select distinct value as t
              from jsonb_array_elements_text(coalesce(w.workflow#>'{operational_contract,read_tables}', '[]'::jsonb))
              union
              select unnest(v_tables)
            ) x
          ),
          true
        ),
        workflow_version = w.workflow_version + 1,
        updated_at = now()
    where w.module_key = v_module and w.is_enabled = true;
  end loop;
end;
$migration$;
