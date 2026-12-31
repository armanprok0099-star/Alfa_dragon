-- Atomically create/recover a TAJ daily mission and all of its stops.
-- The source-to-central-mission trigger runs with the caller's RLS context.
-- Permit only the transaction-local, authorized TAJ RPC path for taj_operator.
drop policy if exists operational_missions_org_insert on public.operational_missions;
create policy operational_missions_org_insert on public.operational_missions for insert to authenticated
with check (private.can_write_taj_crm_org(organization_id));

drop policy if exists operational_missions_org_update on public.operational_missions;
create policy operational_missions_org_update on public.operational_missions for update to authenticated
using (private.can_write_taj_crm_org(organization_id))
with check (private.can_write_taj_crm_org(organization_id));

-- Uses caller JWT and SECURITY INVOKER. The transaction-local CRM write context
-- is required for taj_operator and does not open generic table-write access.

create or replace function public.taj_mission_plan_commit(
  p_organization_id uuid,
  p_mission_id uuid,
  p_mission_date date,
  p_territory_id uuid,
  p_territory jsonb,
  p_route_notes text,
  p_stops jsonb,
  p_confirm boolean default false
)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $function$
declare
  v_actor uuid := auth.uid();
  v_existing_mission public.daily_missions%rowtype;
  v_existing_stop public.mission_stops%rowtype;
  v_stop jsonb;
  v_stop_id uuid;
  v_cafe_id uuid;
  v_stop_number integer;
  v_stop_count integer;
  v_index integer := 0;
  v_stops_out jsonb := '[]'::jsonb;
  v_event_id uuid;
  v_idempotent boolean := false;
  v_territory_name text := nullif(pg_catalog.btrim(p_territory->>'name'),'');
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_confirm is distinct from true then raise exception 'FINAL_CONFIRMATION_REQUIRED' using errcode='22023'; end if;
  if p_organization_id is null or p_mission_id is null or p_mission_date is null then
    raise exception 'MISSION_PLAN_IDENTIFIERS_REQUIRED' using errcode='22023';
  end if;
  if p_mission_date < (pg_catalog.now() at time zone 'Asia/Tehran')::date then
    raise exception 'MISSION_DATE_CANNOT_BE_IN_PAST' using errcode='22023';
  end if;
  if p_territory is null or pg_catalog.jsonb_typeof(p_territory) <> 'object' or v_territory_name is null then
    raise exception 'MISSION_TERRITORY_REQUIRED' using errcode='22023';
  end if;
  if p_stops is null or pg_catalog.jsonb_typeof(p_stops) <> 'array' then
    raise exception 'MISSION_STOPS_REQUIRED' using errcode='22023';
  end if;

  v_stop_count := pg_catalog.jsonb_array_length(p_stops);
  if v_stop_count < 1 or v_stop_count > 20 then
    raise exception 'MISSION_STOP_COUNT_INVALID' using errcode='22023';
  end if;
  if (
    select count(distinct value->>'id') from pg_catalog.jsonb_array_elements(p_stops)
  ) <> v_stop_count or (
    select count(distinct value->>'cafe_id') from pg_catalog.jsonb_array_elements(p_stops)
  ) <> v_stop_count then
    raise exception 'MISSION_STOP_IDS_AND_CUSTOMERS_MUST_BE_UNIQUE' using errcode='22023';
  end if;

  perform pg_catalog.set_config('app.taj_crm_write','on',true);
  if not private.can_write_taj_crm_org(p_organization_id) then
    raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501';
  end if;
  if p_territory_id is not null and not exists (
    select 1 from public.territories t
    where t.id=p_territory_id and t.organization_id=p_organization_id
  ) then
    raise exception 'MISSION_TERRITORY_NOT_FOUND' using errcode='P0002';
  end if;

  -- The advisory lock serializes retries for this exact mission ID; SELECT FOR UPDATE would require broader UPDATE RLS access.
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(p_organization_id::text || ':' || p_mission_date::text || ':' || p_mission_id::text,0)
  );

  select * into v_existing_mission
  from public.daily_missions
  where id=p_mission_id and organization_id=p_organization_id;

  if found then
    if v_existing_mission.mission_date is distinct from p_mission_date
       or v_existing_mission.territory_id is distinct from p_territory_id
       or v_existing_mission.territory_name_snapshot is distinct from v_territory_name
       or coalesce(v_existing_mission.north_boundary,'') <> coalesce(p_territory->>'north_boundary','')
       or coalesce(v_existing_mission.south_boundary,'') <> coalesce(p_territory->>'south_boundary','')
       or coalesce(v_existing_mission.east_boundary,'') <> coalesce(p_territory->>'east_boundary','')
       or coalesce(v_existing_mission.west_boundary,'') <> coalesce(p_territory->>'west_boundary','')
       or coalesce(v_existing_mission.route_notes,'') <> coalesce(p_route_notes,'') then
      raise exception 'MISSION_ID_ALREADY_USED_WITH_DIFFERENT_DATA' using errcode='23505';
    end if;
  else
    insert into public.daily_missions(
      id,mission_date,territory_id,territory_name_snapshot,
      north_boundary,south_boundary,east_boundary,west_boundary,
      route_notes,status,organization_id,created_by,updated_by
    ) values (
      p_mission_id,p_mission_date,p_territory_id,v_territory_name,
      nullif(p_territory->>'north_boundary',''),
      nullif(p_territory->>'south_boundary',''),
      nullif(p_territory->>'east_boundary',''),
      nullif(p_territory->>'west_boundary',''),
      nullif(p_route_notes,''),'planned',p_organization_id,v_actor,v_actor
    );
  end if;

  for v_stop in select value from pg_catalog.jsonb_array_elements(p_stops) loop
    v_index := v_index + 1;
    if pg_catalog.jsonb_typeof(v_stop) <> 'object'
       or nullif(v_stop->>'id','') is null
       or nullif(v_stop->>'cafe_id','') is null
       or nullif(v_stop->>'stop_number','') is null
       or coalesce(v_stop->>'stop_type','') not in ('new','existing') then
      raise exception 'MISSION_STOP_INVALID:%',v_index using errcode='22023';
    end if;

    v_stop_id := (v_stop->>'id')::uuid;
    v_cafe_id := (v_stop->>'cafe_id')::uuid;
    v_stop_number := (v_stop->>'stop_number')::integer;
    if v_stop_number <> v_index or v_stop_number < 1 or v_stop_number > 20 then
      raise exception 'MISSION_STOP_ORDER_INVALID:%',v_index using errcode='22023';
    end if;
    if not exists (
      select 1 from public.cafes c
      where c.id=v_cafe_id and c.organization_id=p_organization_id
    ) then
      raise exception 'MISSION_STOP_CAFE_NOT_FOUND:%',v_index using errcode='P0002';
    end if;

    select * into v_existing_stop
    from public.mission_stops
    where id=v_stop_id and organization_id=p_organization_id
    for update;

    if found then
      if v_existing_stop.mission_id is distinct from p_mission_id
         or v_existing_stop.stop_number is distinct from v_stop_number
         or v_existing_stop.cafe_id is distinct from v_cafe_id
         or v_existing_stop.stop_type is distinct from v_stop->>'stop_type'
         or coalesce(v_existing_stop.notes,'') <> coalesce(v_stop->>'notes','') then
        raise exception 'MISSION_STOP_ID_ALREADY_USED_WITH_DIFFERENT_DATA:%',v_index using errcode='23505';
      end if;
    else
      if exists (
        select 1 from public.mission_stops
        where mission_id=p_mission_id and stop_number=v_stop_number
      ) then
        raise exception 'MISSION_STOP_SLOT_ALREADY_OCCUPIED:%',v_index using errcode='23505';
      end if;
      insert into public.mission_stops(
        id,mission_id,stop_number,cafe_id,stop_type,status,notes,
        organization_id,created_by,updated_by
      ) values (
        v_stop_id,p_mission_id,v_stop_number,v_cafe_id,v_stop->>'stop_type','pending',
        nullif(v_stop->>'notes',''),p_organization_id,v_actor,v_actor
      );
    end if;

    v_stops_out := v_stops_out || pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object(
      'id',v_stop_id,'mission_id',p_mission_id,'stop_number',v_stop_number,
      'cafe_id',v_cafe_id,'stop_type',v_stop->>'stop_type'
    ));
  end loop;

  if (
    select count(*) from public.mission_stops
    where mission_id=p_mission_id and organization_id=p_organization_id
  ) <> v_stop_count then
    raise exception 'MISSION_STOP_COUNT_MISMATCH' using errcode='23514';
  end if;

  select id into v_event_id
  from public.operation_events
  where organization_id=p_organization_id
    and entity_table='daily_missions'
    and entity_id=p_mission_id
    and event_type='taj_mission_plan_committed'
  limit 1;

  if v_event_id is not null then
    v_idempotent := true;
  else
    insert into public.operation_events(
      operation_id,organization_id,actor_id,module_key,entity_table,entity_id,
      stage_key,event_type,result_status,payload,timezone
    ) values (
      p_mission_id,p_organization_id,v_actor,'taj.missions','daily_missions',p_mission_id,
      'final','taj_mission_plan_committed','succeeded',
      pg_catalog.jsonb_build_object(
        'mission_id',p_mission_id,'mission_date',p_mission_date,
        'territory_id',p_territory_id,'territory_name',v_territory_name,
        'stop_count',v_stop_count,'stops',v_stops_out
      ),
      'Asia/Tehran'
    ) returning id into v_event_id;
  end if;

  return pg_catalog.jsonb_build_object(
    'saved',true,'idempotent_replay',v_idempotent,
    'mission_id',p_mission_id,'mission_date',p_mission_date,
    'event_id',v_event_id,'stop_count',v_stop_count,'stops',v_stops_out
  );
end;
$function$;

revoke all on function public.taj_mission_plan_commit(uuid,uuid,date,uuid,jsonb,text,jsonb,boolean) from public, anon;
grant execute on function public.taj_mission_plan_commit(uuid,uuid,date,uuid,jsonb,text,jsonb,boolean) to authenticated;
