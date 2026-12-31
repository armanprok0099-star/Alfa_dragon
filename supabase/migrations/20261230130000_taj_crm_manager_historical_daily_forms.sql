-- Manager-only historical editing of a single 20-row TAJ CRM daily form.
-- Keeps the existing one-form-per-organization/user/Tehran-day uniqueness rule.
-- Branch-only migration; do not deploy to production before release approval.

create or replace function private.enforce_visit_report_tehran_date()
returns trigger
language plpgsql
set search_path = ''
as $trigger$
begin
  if tg_op = 'INSERT' then
    if coalesce(pg_catalog.current_setting('app.taj_crm_historical_daily_form', true), '') = 'on' then
      if new.visit_date is null then
        raise exception 'HISTORICAL_VISIT_DATE_REQUIRED' using errcode = '22023';
      end if;
    else
      new.visit_date := (pg_catalog.clock_timestamp() at time zone 'Asia/Tehran')::date;
    end if;
  else
    new.visit_date := old.visit_date;
  end if;
  return new;
end;
$trigger$;

create or replace function public.taj_crm_manager_daily_form_commit(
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
  v_territory_id uuid := p_territory_id;
  v_territory_name text;
  v_north text;
  v_south text;
  v_east text;
  v_west text;
  v_row jsonb;
  v_row_index integer := 0;
  v_row_count integer := 0;
  v_report_id uuid;
  v_operation_id uuid;
  v_cafe_id uuid;
  v_cafe_name text;
  v_manager text;
  v_phone text;
  v_mobile_phone text;
  v_landline_phone text;
  v_address text;
  v_needs text;
  v_report_text text;
  v_cooperation text;
  v_conversion_probability text;
  v_visit_type text;
  v_grade text;
  v_report_ids jsonb := '[]'::jsonb;
  v_payload jsonb;
  v_today date := (pg_catalog.clock_timestamp() at time zone 'Asia/Tehran')::date;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_confirm is distinct from true then raise exception 'FINAL_CONFIRMATION_REQUIRED' using errcode='22023'; end if;
  if p_organization_id is null or p_form_id is null or p_report_date is null then
    raise exception 'DAILY_FORM_ID_REQUIRED' using errcode='22023';
  end if;
  if p_report_date < date '2026-03-21' or p_report_date > v_today then
    raise exception 'HISTORICAL_REPORT_DATE_OUT_OF_RANGE' using errcode='22023';
  end if;
  if jsonb_typeof(p_rows) is distinct from 'array' then
    raise exception 'DAILY_FORM_ROWS_REQUIRED' using errcode='22023';
  end if;
  if jsonb_array_length(p_rows) not between 1 and 20 then
    raise exception 'DAILY_FORM_ROW_COUNT_INVALID' using errcode='22023';
  end if;
  if p_territory is null or jsonb_typeof(p_territory) <> 'object'
     or nullif(btrim(p_territory->>'name'),'') is null then
    raise exception 'DAILY_FORM_TERRITORY_REQUIRED' using errcode='22023';
  end if;
  if not private.can_manage_org(p_organization_id) then
    raise exception 'MANAGER_REQUIRED_FOR_HISTORICAL_DAILY_FORM' using errcode='42501';
  end if;
  if not private.can_write_taj_crm_org(p_organization_id) then
    raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501';
  end if;

  perform pg_catalog.set_config('app.taj_crm_write','on',true);
  perform pg_catalog.set_config('app.taj_crm_daily_form','on',true);
  perform pg_catalog.set_config('app.taj_crm_historical_daily_form','on',true);
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(p_organization_id::text || ':' || v_actor::text || ':' || p_report_date::text,0)
  );

  select * into v_existing
  from public.operation_events
  where organization_id=p_organization_id
    and entity_table='taj_crm_daily_forms'
    and event_type='taj_crm_daily_form_finalized'
    and payload->>'report_date'=p_report_date::text
  limit 1;

  if found and v_existing.entity_id is distinct from p_form_id then
    raise exception 'DAILY_FORM_ID_MISMATCH' using errcode='23505';
  end if;

  v_territory_name := nullif(btrim(p_territory->>'name'),'');
  v_north := nullif(btrim(p_territory->>'north_boundary'),'');
  v_south := nullif(btrim(p_territory->>'south_boundary'),'');
  v_east := nullif(btrim(p_territory->>'east_boundary'),'');
  v_west := nullif(btrim(p_territory->>'west_boundary'),'');

  if v_territory_id is null then
    insert into public.territories(name,north_boundary,south_boundary,east_boundary,west_boundary,description,organization_id)
    values (v_territory_name,v_north,v_south,v_east,v_west,nullif(p_territory->>'description',''),p_organization_id)
    returning id into v_territory_id;
  else
    update public.territories
       set name=v_territory_name,
           north_boundary=v_north,
           south_boundary=v_south,
           east_boundary=v_east,
           west_boundary=v_west,
           updated_at=pg_catalog.now(),
           updated_by=v_actor
     where id=v_territory_id and organization_id=p_organization_id;
    if not found then raise exception 'TERRITORY_NOT_FOUND' using errcode='P0002'; end if;
  end if;

  for v_row in select value from jsonb_array_elements(p_rows) loop
    v_row_index := v_row_index + 1;
    v_report_id := nullif(v_row->>'report_id','')::uuid;
    v_operation_id := coalesce(nullif(v_row->>'operation_id','')::uuid,pg_catalog.gen_random_uuid());
    v_cafe_id := nullif(v_row->>'cafe_id','')::uuid;
    v_cafe_name := nullif(btrim(v_row->>'cafe_name_snapshot'),'');
    v_manager := nullif(btrim(v_row->>'manager_name_snapshot'),'');
    v_phone := nullif(btrim(v_row->>'phone_snapshot'),'');
    v_mobile_phone := nullif(btrim(v_row->>'mobile_phone_snapshot'),'');
    v_landline_phone := nullif(btrim(v_row->>'landline_phone_snapshot'),'');
    v_address := nullif(btrim(v_row->>'address_snapshot'),'');
    v_needs := nullif(btrim(v_row->>'needs_snapshot'),'');
    v_report_text := nullif(btrim(v_row->>'report_text'),'');
    v_cooperation := coalesce(nullif(v_row->>'cooperation_status',''),'negotiation');
    v_conversion_probability := nullif(v_row->>'conversion_probability','');
    if v_conversion_probability not in ('near_purchase','low_interest','unknown') then
      raise exception 'HISTORICAL_DAILY_FORM_CONVERSION_PROBABILITY_REQUIRED:%',v_row_index using errcode='22023';
    end if;
    perform pg_catalog.set_config('app.taj_crm_conversion_probability',v_conversion_probability,true);
    perform pg_catalog.set_config('app.taj_crm_mobile_phone',coalesce(v_mobile_phone,''),true);
    perform pg_catalog.set_config('app.taj_crm_landline_phone',coalesce(v_landline_phone,''),true);
    v_visit_type := case when v_cafe_id is null then 'new' else 'existing' end;
    v_grade := nullif(v_row->>'cafe_grade_snapshot','');

    if v_cafe_id is not null and not exists (
      select 1 from public.cafes c
      where c.id=v_cafe_id and c.organization_id=p_organization_id and c.archived_at is null
    ) then raise exception 'CAFE_NOT_FOUND' using errcode='P0002'; end if;
    if v_cooperation not in ('active','negotiation','near_purchase','temporarily_paused','unsuccessful') then
      raise exception 'INVALID_COOPERATION_STATUS' using errcode='22023';
    end if;
    if v_grade is not null and v_grade not in ('A+','A','B+','B','C') then
      raise exception 'INVALID_CAFE_GRADE' using errcode='22023';
    end if;

    if v_report_id is not null then
      update public.visit_reports
         set cafe_id=v_cafe_id,
             cafe_name_snapshot=coalesce(v_cafe_name,cafe_name_snapshot),
             manager_name_snapshot=v_manager,
             phone_snapshot=v_phone,
             mobile_phone_snapshot=v_mobile_phone,
             landline_phone_snapshot=v_landline_phone,
             address_snapshot=v_address,
             needs_snapshot=v_needs,
             report_text=v_report_text,
             conversion_probability=v_conversion_probability,
             cooperation_status=v_cooperation,
             cafe_grade_snapshot=v_grade,
             territory_id=v_territory_id,
             territory_name_snapshot=v_territory_name,
             north_boundary_snapshot=v_north,
             south_boundary_snapshot=v_south,
             east_boundary_snapshot=v_east,
             west_boundary_snapshot=v_west,
             updated_at=pg_catalog.now(),
             updated_by=v_actor
       where id=v_report_id and organization_id=p_organization_id and visit_date=p_report_date and status='final';
      if not found then raise exception 'VISIT_REPORT_NOT_FOUND_FOR_DAILY_FORM:%',v_row_index using errcode='P0002'; end if;
    elsif coalesce(v_cafe_name,'') <> '' or coalesce(v_report_text,'') <> '' or coalesce(v_phone,'') <> '' or coalesce(v_address,'') <> '' then
      if v_cafe_name is null or v_report_text is null or length(v_report_text) < 3 then
        raise exception 'NEW_DAILY_FORM_ROW_REQUIRES_NAME_AND_REPORT:%',v_row_index using errcode='22023';
      end if;
      insert into public.visit_reports(
        operation_id,cafe_id,visit_type,cafe_name_snapshot,manager_name_snapshot,phone_snapshot,mobile_phone_snapshot,landline_phone_snapshot,address_snapshot,
        needs_snapshot,report_text,follow_up_at,status,finalized_at,organization_id,cooperation_status,
        updated_by,cafe_grade_snapshot,territory_id,territory_name_snapshot,north_boundary_snapshot,
        south_boundary_snapshot,east_boundary_snapshot,west_boundary_snapshot,visit_date
      ) values (
        v_operation_id,v_cafe_id,v_visit_type,v_cafe_name,v_manager,v_phone,v_mobile_phone,v_landline_phone,v_address,
        v_needs,v_report_text,nullif(v_row->>'follow_up_at','')::timestamptz,'final',pg_catalog.now(),
        p_organization_id,v_cooperation,v_actor,v_grade,v_territory_id,v_territory_name,
        v_north,v_south,v_east,v_west,p_report_date
      ) returning id into v_report_id;
    end if;

    if v_report_id is not null then
      v_row_count := v_row_count + 1;
      v_report_ids := v_report_ids || pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object(
        'row_index',v_row_index,'visit_report_id',v_report_id,'operation_id',v_operation_id,'cafe_id',v_cafe_id
      ));
    end if;
  end loop;

  if v_row_count < 1 then raise exception 'DAILY_FORM_HAS_NO_REPORT_ROWS' using errcode='22023'; end if;

  v_payload := pg_catalog.jsonb_build_object(
    'form_id',p_form_id,
    'report_date',p_report_date,
    'row_count',v_row_count,
    'territory_id',v_territory_id,
    'territory_name',v_territory_name,
    'rows',v_report_ids,
    'finalized_by',v_actor,
    'finalized_at',pg_catalog.now(),
    'manager_edited',true
  );

  if v_existing.id is null then
    insert into public.operation_events(
      operation_id,organization_id,actor_id,module_key,entity_table,entity_id,
      stage_key,event_type,result_status,payload,timezone
    ) values (
      p_form_id,p_organization_id,v_actor,'taj.crm','taj_crm_daily_forms',p_form_id,
      'final','taj_crm_daily_form_finalized','succeeded',v_payload,'Asia/Tehran'
    );
  else
    -- operation_events is append-only for authenticated clients. Preserve the
    -- finalized header and append a separate manager-edit audit event instead.
    insert into public.operation_events(
      operation_id,organization_id,actor_id,module_key,entity_table,entity_id,
      stage_key,event_type,result_status,payload,timezone
    ) values (
      pg_catalog.gen_random_uuid(),p_organization_id,v_actor,'taj.crm','taj_crm_daily_forms',p_form_id,
      'manager_edit','taj_crm_daily_form_manager_edited','succeeded',v_payload,'Asia/Tehran'
    );
  end if;

  return pg_catalog.jsonb_build_object(
    'saved',true,'form_id',p_form_id,'report_date',p_report_date,'row_count',v_row_count,
    'territory_id',v_territory_id,'rows',v_report_ids,'manager_edited',true
  );
end;
$function$;

revoke all on function public.taj_crm_manager_daily_form_commit(uuid,uuid,date,uuid,jsonb,jsonb,boolean) from public, anon;
grant execute on function public.taj_crm_manager_daily_form_commit(uuid,uuid,date,uuid,jsonb,jsonb,boolean) to authenticated;
