-- Allow TAJ CRM RPCs to create mission rows for authenticated TAJ operators.
-- Direct PostgREST table writes remain blocked because the helper requires the
-- transaction-local app.taj_crm_write flag set only by an authorized CRM RPC.
drop policy if exists daily_missions_org_insert on public.daily_missions;
create policy daily_missions_org_insert on public.daily_missions for insert to authenticated
with check (private.can_write_taj_crm_org(organization_id));

drop policy if exists mission_stops_org_insert on public.mission_stops;
create policy mission_stops_org_insert on public.mission_stops for insert to authenticated
with check (private.can_write_taj_crm_org(organization_id));

create or replace function private.taj_crm_create_daily_mission_for_visit(
  p_organization_id uuid,
  p_territory_id uuid,
  p_territory jsonb,
  p_cafe_id uuid,
  p_visit_report_id uuid,
  p_follow_up_at timestamptz,
  p_report_text text,
  p_visit_type text
)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $function$
declare
  v_actor uuid := auth.uid();
  v_mission_date date := (p_follow_up_at at time zone 'Asia/Tehran')::date;
  v_today date := (pg_catalog.now() at time zone 'Asia/Tehran')::date;
  v_mission_id uuid;
  v_stop_id uuid;
  v_stop_number integer;
  v_territory_name text := nullif(pg_catalog.btrim(p_territory->>'name'),'');
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if coalesce(pg_catalog.current_setting('app.taj_crm_daily_form',true),'') <> 'on'
     or coalesce(pg_catalog.current_setting('app.taj_crm_write',true),'') <> 'on' then
    raise exception 'DAILY_FORM_RPC_REQUIRED' using errcode='42501';
  end if;
  if not private.can_write_taj_crm_org(p_organization_id) then
    raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501';
  end if;
  if p_organization_id is null or p_visit_report_id is null or p_follow_up_at is null then
    raise exception 'MISSION_FOLLOWUP_ARGUMENTS_REQUIRED' using errcode='22023';
  end if;
  if v_territory_name is null then
    raise exception 'MISSION_TERRITORY_REQUIRED' using errcode='22023';
  end if;
  if v_mission_date < v_today then
    raise exception 'MISSION_DATE_CANNOT_BE_IN_PAST' using errcode='22023';
  end if;

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      p_organization_id::text || ':' || v_mission_date::text || ':' || coalesce(p_territory_id::text,'no-territory'),
      0
    )
  );

  select m.id into v_mission_id
  from public.daily_missions m
  where m.organization_id = p_organization_id
    and m.mission_date = v_mission_date
    and m.territory_id is not distinct from p_territory_id
    and m.status <> 'cancelled'
    and (select count(*) from public.mission_stops s where s.mission_id=m.id and s.organization_id=p_organization_id) < 20
  order by m.created_at desc
  limit 1
  for update;

  if v_mission_id is null then
    insert into public.daily_missions(
      mission_date,territory_id,territory_name_snapshot,
      north_boundary,south_boundary,east_boundary,west_boundary,
      route_notes,status,organization_id,created_by,updated_by
    ) values (
      v_mission_date,p_territory_id,v_territory_name,
      nullif(p_territory->>'north_boundary',''),
      nullif(p_territory->>'south_boundary',''),
      nullif(p_territory->>'east_boundary',''),
      nullif(p_territory->>'west_boundary',''),
      'مأموریت مراجعه مجدد ثبت‌شده از گزارش روزانه CRM',
      'planned',p_organization_id,v_actor,v_actor
    ) returning id into v_mission_id;
  end if;

  select coalesce(max(s.stop_number),0)+1 into v_stop_number
  from public.mission_stops s
  where s.mission_id=v_mission_id and s.organization_id=p_organization_id;

  if v_stop_number > 20 then
    insert into public.daily_missions(
      mission_date,territory_id,territory_name_snapshot,
      north_boundary,south_boundary,east_boundary,west_boundary,
      route_notes,status,organization_id,created_by,updated_by
    ) values (
      v_mission_date,p_territory_id,v_territory_name,
      nullif(p_territory->>'north_boundary',''),
      nullif(p_territory->>'south_boundary',''),
      nullif(p_territory->>'east_boundary',''),
      nullif(p_territory->>'west_boundary',''),
      'ادامه مأموریت مراجعه مجدد ثبت‌شده از گزارش روزانه CRM',
      'planned',p_organization_id,v_actor,v_actor
    ) returning id into v_mission_id;
    v_stop_number := 1;
  end if;

  insert into public.mission_stops(
    mission_id,stop_number,cafe_id,stop_type,status,notes,
    organization_id,created_by,updated_by
  ) values (
    v_mission_id,v_stop_number,p_cafe_id,
    case when p_visit_type='new' then 'new' else 'existing' end,
    'pending',
    left(coalesce(p_report_text,''),1000),
    p_organization_id,v_actor,v_actor
  ) returning id into v_stop_id;

  perform private.taj_crm_link_visit_report_mission(
    p_organization_id,p_visit_report_id,p_cafe_id,v_mission_id,v_stop_id
  );

  insert into public.operation_events(
    operation_id,organization_id,actor_id,module_key,entity_table,entity_id,
    stage_key,event_type,result_status,payload,timezone
  ) values (
    p_visit_report_id,p_organization_id,v_actor,'taj.crm','daily_missions',v_mission_id,
    'schedule_followup','taj_crm_followup_mission_created','succeeded',
    jsonb_build_object(
      'visit_report_id',p_visit_report_id,
      'cafe_id',p_cafe_id,
      'mission_stop_id',v_stop_id,
      'mission_date',v_mission_date,
      'territory_id',p_territory_id
    ),
    'Asia/Tehran'
  );

  return jsonb_build_object(
    'mission_id',v_mission_id,
    'mission_stop_id',v_stop_id,
    'mission_date',v_mission_date,
    'stop_number',v_stop_number
  );
end;
$function$;

revoke all on function private.taj_crm_create_daily_mission_for_visit(uuid,uuid,jsonb,uuid,uuid,timestamptz,text,text) from public, anon;
grant execute on function private.taj_crm_create_daily_mission_for_visit(uuid,uuid,jsonb,uuid,uuid,timestamptz,text,text) to authenticated;

-- The visit report is finalized before its follow-up mission is created. Link only
-- that exact actor-owned report to the mission/stop created in this same RPC
-- transaction. SECURITY DEFINER is narrowly scoped because the generic
-- visit_reports UPDATE RLS policy intentionally does not expose this linkage.
create or replace function private.taj_crm_link_visit_report_mission(
  p_organization_id uuid,
  p_visit_report_id uuid,
  p_cafe_id uuid,
  p_mission_id uuid,
  p_mission_stop_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_actor uuid := auth.uid();
begin
  if v_actor is null
     or coalesce(pg_catalog.current_setting('app.taj_crm_daily_form',true),'') <> 'on'
     or coalesce(pg_catalog.current_setting('app.taj_crm_write',true),'') <> 'on' then
    raise exception 'DAILY_FORM_RPC_REQUIRED' using errcode='42501';
  end if;
  if p_organization_id is null
     or p_visit_report_id is null
     or p_mission_id is null
     or p_mission_stop_id is null
     or not private.can_write_taj_crm_org(p_organization_id) then
    raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501';
  end if;
  if not exists (
    select 1 from public.daily_missions m
    where m.id=p_mission_id and m.organization_id=p_organization_id
  ) or not exists (
    select 1 from public.mission_stops s
    where s.id=p_mission_stop_id
      and s.mission_id=p_mission_id
      and s.cafe_id is not distinct from p_cafe_id
      and s.organization_id=p_organization_id
  ) then
    raise exception 'MISSION_LINK_TARGET_NOT_FOUND' using errcode='P0002';
  end if;

  update public.visit_reports
  set mission_id=p_mission_id,
      mission_stop_id=p_mission_stop_id,
      updated_at=pg_catalog.now(),
      updated_by=v_actor
  where id=p_visit_report_id
    and organization_id=p_organization_id
    and cafe_id is not distinct from p_cafe_id
    and status='final'
    and updated_by=v_actor
    and mission_id is null
    and mission_stop_id is null;

  if not found then
    raise exception 'VISIT_REPORT_MISSION_LINK_FAILED' using errcode='P0002';
  end if;
end;
$function$;

revoke all on function private.taj_crm_link_visit_report_mission(uuid,uuid,uuid,uuid,uuid) from public, anon;
grant execute on function private.taj_crm_link_visit_report_mission(uuid,uuid,uuid,uuid,uuid) to authenticated;

create or replace function public.taj_crm_daily_form_commit(
  p_organization_id uuid,
  p_form_id uuid,
  p_report_date date,
  p_territory_id uuid,
  p_territory jsonb,
  p_rows jsonb,
  p_confirm boolean default false
)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $function$
declare
  v_actor uuid := auth.uid();
  v_existing public.operation_events%rowtype;
  v_row jsonb;
  v_visit jsonb;
  v_result jsonb;
  v_territory_id uuid := p_territory_id;
  v_rows_out jsonb := '[]'::jsonb;
  v_row_count integer;
  v_row_index integer := 0;
  v_operation_id uuid;
  v_mission_result jsonb := '{}'::jsonb;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_confirm is distinct from true then raise exception 'FINAL_CONFIRMATION_REQUIRED' using errcode='22023'; end if;
  if p_organization_id is null or p_form_id is null then raise exception 'DAILY_FORM_ID_REQUIRED' using errcode='22023'; end if;
  if p_report_date is distinct from (pg_catalog.now() at time zone 'Asia/Tehran')::date then
    raise exception 'VISIT_DATE_CHANGED_REFRESH_REQUIRED' using errcode='22023';
  end if;
  if jsonb_typeof(p_rows) is distinct from 'array' then raise exception 'DAILY_FORM_ROWS_REQUIRED' using errcode='22023'; end if;

  v_row_count := jsonb_array_length(p_rows);
  if v_row_count < 1 or v_row_count > 20 then raise exception 'DAILY_FORM_ROW_COUNT_INVALID' using errcode='22023'; end if;
  if p_territory is null or jsonb_typeof(p_territory) <> 'object'
     or nullif(btrim(p_territory->>'name'),'') is null
     or nullif(btrim(p_territory->>'north_boundary'),'') is null
     or nullif(btrim(p_territory->>'south_boundary'),'') is null
     or nullif(btrim(p_territory->>'east_boundary'),'') is null
     or nullif(btrim(p_territory->>'west_boundary'),'') is null then
    raise exception 'DAILY_FORM_TERRITORY_REQUIRED' using errcode='22023';
  end if;

  perform pg_catalog.set_config('app.taj_crm_write','on',true);
  perform pg_catalog.set_config('app.taj_crm_daily_form','on',true);
  if not private.can_write_taj_crm_org(p_organization_id) then
    raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501';
  end if;

  -- A single finalized form is allowed per organization and Tehran day,
  -- even when multiple organization members are signed in concurrently.
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(p_organization_id::text || ':' || p_report_date::text,0)
  );

  select * into v_existing
  from public.operation_events
  where organization_id=p_organization_id
    and entity_table='taj_crm_daily_forms'
    and event_type='taj_crm_daily_form_finalized'
    and payload->>'report_date'=p_report_date::text
  limit 1;

  if found then
    if v_existing.entity_id=p_form_id and v_existing.actor_id=v_actor then
      return jsonb_build_object(
        'saved',true,
        'idempotent_replay',true,
        'form_id',p_form_id,
        'report_date',p_report_date,
        'row_count',coalesce((v_existing.payload->>'row_count')::integer,0),
        'rows',coalesce(v_existing.payload->'rows','[]'::jsonb),
        'event_id',v_existing.id
      );
    end if;
    raise exception 'DAILY_FORM_ALREADY_FINAL' using errcode='23505';
  end if;

  if (
    select count(distinct value->>'operation_id')
    from jsonb_array_elements(p_rows)
  ) <> v_row_count then
    raise exception 'DAILY_FORM_OPERATION_IDS_MUST_BE_UNIQUE' using errcode='22023';
  end if;

  for v_row in select value from jsonb_array_elements(p_rows) loop
    v_row_index := v_row_index + 1;
    if jsonb_typeof(v_row) <> 'object'
       or nullif(v_row->>'operation_id','') is null
       or jsonb_typeof(v_row->'cafe') <> 'object'
       or jsonb_typeof(v_row->'visit') <> 'object'
       or length(btrim(coalesce(v_row#>>'{visit,report_text}',''))) < 3 then
      raise exception 'DAILY_FORM_ROW_INVALID:%',v_row_index using errcode='22023';
    end if;

    v_operation_id := (v_row->>'operation_id')::uuid;
    v_visit := (v_row->'visit') || jsonb_build_object(
      'expected_visit_date',p_report_date::text,
      'create_profile',coalesce((v_row->>'create_profile')::boolean,false)
    );
    if coalesce(v_visit->>'conversion_probability','') not in ('near_purchase','low_interest','unknown') then
      raise exception 'DAILY_FORM_CONVERSION_PROBABILITY_REQUIRED:%',v_row_index using errcode='22023';
    end if;
    perform pg_catalog.set_config(
      'app.taj_crm_conversion_probability',
      v_visit->>'conversion_probability',
      true
    );
    perform pg_catalog.set_config('app.taj_crm_mobile_phone', coalesce(nullif(v_row#>>'{cafe,phone}',''),''), true);
    perform pg_catalog.set_config(
      'app.taj_crm_landline_phone',
      coalesce(
        nullif(v_row#>>'{contact,phone}',''),
        (select cc.phone from public.customer_contacts cc
          where cc.id=nullif(v_row->>'contact_id','')::uuid
            and cc.organization_id=p_organization_id
          limit 1),
        ''
      ),
      true
    );

    v_result := public.alfa_dragon_commit_crm_visit(
      p_organization_id,
      v_operation_id,
      v_territory_id,
      p_territory,
      nullif(v_row->>'cafe_id','')::uuid,
      v_row->'cafe',
      nullif(v_row->>'contact_id','')::uuid,
      case when jsonb_typeof(v_row->'contact')='object' then v_row->'contact' else null end,
      false,
      v_visit,
      null,
      case when jsonb_typeof(v_row->'events')='array' then v_row->'events' else '[]'::jsonb end
    );

    v_territory_id := coalesce(nullif(v_result->>'territory_id','')::uuid,v_territory_id);
    v_mission_result := '{}'::jsonb;
    if nullif(v_visit->>'follow_up_at','') is not null then
      v_mission_result := private.taj_crm_create_daily_mission_for_visit(
        p_organization_id,
        v_territory_id,
        p_territory,
        nullif(v_result->>'cafe_id','')::uuid,
        nullif(v_result->>'visit_report_id','')::uuid,
        (v_visit->>'follow_up_at')::timestamptz,
        coalesce(nullif(v_row#>>'{followup,details}',''),v_visit->>'report_text'),
        v_visit->>'visit_type'
      );
    end if;
    v_rows_out := v_rows_out || jsonb_build_array(jsonb_build_object(
      'row_index',v_row_index,
      'operation_id',v_operation_id,
      'visit_report_id',v_result->'visit_report_id',
      'cafe_id',v_result->'cafe_id',
      'contact_id',v_result->'contact_id',
      'followup_id',v_result->'followup_id',
      'mission_id',v_mission_result->'mission_id',
      'mission_stop_id',v_mission_result->'mission_stop_id',
      'mission_date',v_mission_result->'mission_date',
      'idempotent_replay',coalesce((v_result->>'idempotent_replay')::boolean,false)
    ));
  end loop;

  insert into public.operation_events(
    operation_id,organization_id,actor_id,module_key,entity_table,entity_id,
    stage_key,event_type,result_status,payload,timezone
  ) values (
    p_form_id,p_organization_id,v_actor,'taj.crm','taj_crm_daily_forms',p_form_id,
    'final','taj_crm_daily_form_finalized','succeeded',
    jsonb_build_object(
      'form_id',p_form_id,
      'report_date',p_report_date,
      'row_count',v_row_count,
      'territory_id',v_territory_id,
      'territory_name',p_territory->>'name',
      'rows',v_rows_out,
      'finalized_by',v_actor,
      'finalized_at',pg_catalog.now()
    ),
    'Asia/Tehran'
  ) returning id into v_existing.id;

  return jsonb_build_object(
    'saved',true,
    'idempotent_replay',false,
    'form_id',p_form_id,
    'event_id',v_existing.id,
    'report_date',p_report_date,
    'row_count',v_row_count,
    'territory_id',v_territory_id,
    'rows',v_rows_out
  );
end;
$function$;

revoke all on function public.taj_crm_daily_form_commit(uuid,uuid,date,uuid,jsonb,jsonb,boolean) from public, anon;
grant execute on function public.taj_crm_daily_form_commit(uuid,uuid,date,uuid,jsonb,jsonb,boolean) to authenticated;
