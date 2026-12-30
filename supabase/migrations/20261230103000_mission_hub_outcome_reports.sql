-- Auditable success/failure reporting for Native and Web mission clients.
-- This narrow RPC supports owner/admin/manager roles whose direct mission-table
-- UPDATE policy is intentionally narrower. It checks active same-org membership,
-- mission due state and final state before updating one mission and its audit event.

create or replace function public.mission_hub_record_outcome(
  p_mission_id uuid,
  p_outcome text,
  p_explanation text,
  p_confirm boolean default false
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_actor uuid := auth.uid();
  v_mission public.operational_missions%rowtype;
  v_event_id uuid;
  v_report text := btrim(coalesce(p_explanation, ''));
  v_module_key text;
  v_next_status text;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_confirm is distinct from true then raise exception 'FINAL_CONFIRMATION_REQUIRED' using errcode='22023'; end if;
  if p_outcome not in ('success','failure') then raise exception 'INVALID_COMPLETION_OUTCOME' using errcode='22023'; end if;
  if length(v_report) < 3 then raise exception 'MISSION_REPORT_REQUIRED' using errcode='22023'; end if;

  select * into v_mission
  from public.operational_missions
  where id = p_mission_id
  for update;

  if not found then raise exception 'MISSION_NOT_FOUND' using errcode='P0002'; end if;
  if not exists (
    select 1
    from public.organization_members om
    where om.organization_id = v_mission.organization_id
      and om.user_id = v_actor
      and om.status = 'active'
      and om.role in ('owner','admin','manager')
  ) then raise exception 'MANAGER_PERMISSION_REQUIRED' using errcode='42501'; end if;

  if v_mission.deadline_at is not null and v_mission.deadline_at > pg_catalog.now() then
    raise exception 'MISSION_NOT_DUE_YET' using errcode='22023';
  end if;
  if v_mission.status in ('completed','cancelled','closed') then
    raise exception 'MISSION_ALREADY_FINAL' using errcode='22023';
  end if;

  v_module_key := coalesce(nullif(v_mission.source_submodule,''),nullif(v_mission.source_module,''),'smart');
  v_next_status := case when p_outcome = 'success' then 'completed' else 'needs_followup' end;

  update public.operational_missions
  set status = v_next_status,
      finished_at = pg_catalog.now(),
      actual_duration_seconds = case
        when started_at is not null
        then greatest(0, floor(extract(epoch from (pg_catalog.now() - started_at)))::integer)
        else null
      end,
      result_text = v_report,
      achieved_items = case when p_outcome = 'success' then v_report else achieved_items end,
      remaining_items = case when p_outcome = 'failure' then v_report else remaining_items end,
      completion_outcome = p_outcome,
      completion_confirmed_by = v_actor,
      completion_confirmed_at = pg_catalog.now(),
      updated_by = v_actor
  where id = v_mission.id;

  insert into public.operation_events(
    operation_id, organization_id, actor_id, module_key, entity_table, entity_id,
    stage_key, event_type, result_status, payload, timezone
  ) values (
    v_mission.id, v_mission.organization_id, v_actor, v_module_key,
    'operational_missions', v_mission.id, 'execution',
    case when p_outcome = 'success' then 'mission_completion_report' else 'mission_non_execution_report' end,
    case when p_outcome = 'success' then 'succeeded' else 'failed' end,
    jsonb_build_object(
      'outcome', p_outcome,
      'report_text', v_report,
      'reported_by', v_actor,
      'reported_by_email', (select auth.jwt() ->> 'email'),
      'reported_at', pg_catalog.now(),
      'previous_status', v_mission.status,
      'new_status', v_next_status
    ),
    'Asia/Tehran'
  ) returning id into v_event_id;

  return jsonb_build_object(
    'saved', true,
    'mission_id', v_mission.id,
    'event_id', v_event_id,
    'status', v_next_status,
    'completion_outcome', p_outcome,
    'reported_by', v_actor
  );
end;
$function$;

revoke all on function public.mission_hub_record_outcome(uuid,text,text,boolean) from public, anon;
grant execute on function public.mission_hub_record_outcome(uuid,text,text,boolean) to authenticated;
