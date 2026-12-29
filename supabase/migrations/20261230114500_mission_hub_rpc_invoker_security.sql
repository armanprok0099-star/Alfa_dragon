-- Replace the exposed SECURITY DEFINER mission-completion RPC with a
-- SECURITY INVOKER implementation. Keep the same web API and explicit
-- manager/final-confirmation checks while granting narrowly scoped event
-- insertion and mission update only inside this transaction.
-- Branch-only until a separately approved production release.

alter policy operational_missions_org_update
on public.operational_missions
using (
  private.can_write_org(organization_id)
  or (
    coalesce((select current_setting('app.mission_hub_write', true)), '') = 'on'
    and exists (
      select 1
      from public.organization_members om
      where om.organization_id = operational_missions.organization_id
        and om.user_id = (select auth.uid())
        and om.status = 'active'
        and om.role in ('owner','admin','manager')
    )
  )
)
with check (
  private.can_write_org(organization_id)
  or (
    coalesce((select current_setting('app.mission_hub_write', true)), '') = 'on'
    and exists (
      select 1
      from public.organization_members om
      where om.organization_id = operational_missions.organization_id
        and om.user_id = (select auth.uid())
        and om.status = 'active'
        and om.role in ('owner','admin','manager')
    )
  )
);

alter policy operation_events_org_insert
on public.operation_events
with check (
  actor_id = (select auth.uid())
  and (
    private.can_write_taj_crm_org(organization_id)
    or (
      coalesce((select current_setting('app.mission_hub_write', true)), '') = 'on'
      and exists (
        select 1
        from public.organization_members om
        where om.organization_id = operation_events.organization_id
          and om.user_id = (select auth.uid())
          and om.status = 'active'
          and om.role in ('owner','admin','manager')
      )
    )
  )
);

create or replace function public.mission_hub_complete_with_report(
  p_mission_id uuid,
  p_report_text text,
  p_confirm boolean default false
)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $function$
declare
  v_actor uuid := auth.uid();
  v_mission public.operational_missions%rowtype;
  v_event_id uuid;
  v_report text := btrim(coalesce(p_report_text,''));
  v_module_key text;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_confirm is distinct from true then raise exception 'FINAL_CONFIRMATION_REQUIRED' using errcode='22023'; end if;
  if length(v_report)<3 then raise exception 'MISSION_REPORT_REQUIRED' using errcode='22023'; end if;

  select * into v_mission
  from public.operational_missions
  where id=p_mission_id
  for update;

  if not found then raise exception 'MISSION_NOT_FOUND' using errcode='P0002'; end if;

  if not exists (
    select 1 from public.organization_members om
    where om.organization_id=v_mission.organization_id
      and om.user_id=v_actor and om.status='active'
      and om.role in ('owner','admin','manager')
  ) then raise exception 'MANAGER_PERMISSION_REQUIRED' using errcode='42501'; end if;

  if v_mission.deadline_at is not null
     and (v_mission.deadline_at at time zone 'Asia/Tehran')::date >
         (pg_catalog.now() at time zone 'Asia/Tehran')::date then
    raise exception 'MISSION_NOT_DUE_YET' using errcode='22023';
  end if;
  if v_mission.status in ('completed','cancelled','closed') then
    raise exception 'MISSION_ALREADY_FINAL' using errcode='22023';
  end if;

  v_module_key := coalesce(nullif(v_mission.source_submodule,''),nullif(v_mission.source_module,''),'smart');
  perform pg_catalog.set_config('app.mission_hub_write','on',true);

  update public.operational_missions
  set status='completed',
      finished_at=pg_catalog.now(),
      actual_duration_seconds=case
        when started_at is not null
        then greatest(0,floor(extract(epoch from (pg_catalog.now()-started_at)))::integer)
        else null
      end,
      result_text=v_report,
      achieved_items=v_report,
      completion_outcome='success',
      completion_confirmed_by=v_actor,
      completion_confirmed_at=pg_catalog.now(),
      updated_by=v_actor
  where id=v_mission.id;

  insert into public.operation_events(
    operation_id,organization_id,actor_id,module_key,entity_table,entity_id,
    stage_key,event_type,result_status,payload,timezone
  ) values (
    v_mission.id,v_mission.organization_id,v_actor,v_module_key,
    'operational_missions',v_mission.id,'execution','mission_completion_report','succeeded',
    jsonb_build_object(
      'report_text',v_report,
      'reported_by',v_actor,
      'reported_by_email',(select auth.jwt() ->> 'email'),
      'reported_at',pg_catalog.now()
    ),
    'Asia/Tehran'
  ) returning id into v_event_id;

  return jsonb_build_object(
    'saved',true,
    'mission_id',v_mission.id,
    'event_id',v_event_id,
    'status','completed',
    'reported_by',v_actor
  );
end;
$function$;

revoke all on function public.mission_hub_complete_with_report(uuid,text,boolean) from public, anon;
grant execute on function public.mission_hub_complete_with_report(uuid,text,boolean) to authenticated;
