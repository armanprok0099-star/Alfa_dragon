-- Enforce one finalized TAJ CRM daily report per organization/user/Tehran day.
-- Each daily form contains 1-20 visit rows and commits atomically by reusing
-- the existing CRM visit RPC. The form header is stored as an auditable event.
-- Branch-only until a separately approved production release.

alter table public.visit_reports
  add column if not exists conversion_probability text
  check (conversion_probability is null or conversion_probability in ('near_purchase','low_interest','unknown')),
  add column if not exists mobile_phone_snapshot text,
  add column if not exists landline_phone_snapshot text;

-- Conversion probability is independent from cafe cooperation/activity status.
create or replace function private.capture_taj_crm_conversion_probability()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $trigger$
declare
  v_probability text := nullif(pg_catalog.current_setting('app.taj_crm_conversion_probability', true), '');
  v_mobile text := nullif(pg_catalog.current_setting('app.taj_crm_mobile_phone', true), '');
  v_landline text := nullif(pg_catalog.current_setting('app.taj_crm_landline_phone', true), '');
begin
  if coalesce(pg_catalog.current_setting('app.taj_crm_daily_form', true), '') = 'on' then
    if v_probability is null or v_probability not in ('near_purchase','low_interest','unknown') then
      raise exception 'DAILY_FORM_CONVERSION_PROBABILITY_REQUIRED' using errcode='22023';
    end if;
    new.conversion_probability := v_probability;
    new.mobile_phone_snapshot := v_mobile;
    new.landline_phone_snapshot := v_landline;
  end if;
  return new;
end;
$trigger$;

drop trigger if exists capture_taj_crm_conversion_probability on public.visit_reports;
create trigger capture_taj_crm_conversion_probability
before insert on public.visit_reports
for each row execute function private.capture_taj_crm_conversion_probability();

revoke all on function private.capture_taj_crm_conversion_probability() from public, anon, authenticated;

create unique index if not exists operation_events_taj_crm_daily_form_once_per_day
on public.operation_events (
  organization_id,
  ((payload->>'report_date'))
)
where entity_table='taj_crm_daily_forms'
  and event_type='taj_crm_daily_form_finalized';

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
      case when jsonb_typeof(v_row->'followup')='object' then v_row->'followup' else null end,
      case when jsonb_typeof(v_row->'events')='array' then v_row->'events' else '[]'::jsonb end
    );

    v_territory_id := coalesce(nullif(v_result->>'territory_id','')::uuid,v_territory_id);
    v_rows_out := v_rows_out || jsonb_build_array(jsonb_build_object(
      'row_index',v_row_index,
      'operation_id',v_operation_id,
      'visit_report_id',v_result->'visit_report_id',
      'cafe_id',v_result->'cafe_id',
      'contact_id',v_result->'contact_id',
      'followup_id',v_result->'followup_id',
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


-- The low-level single-visit RPC is an internal primitive. Prevent clients
-- from bypassing the atomic daily-form boundary by calling it directly.
create or replace function private.require_taj_crm_daily_form_context()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $trigger$
begin
  if current_user in ('postgres','supabase_admin','service_role') then
    return new;
  end if;
  if coalesce(pg_catalog.current_setting('app.taj_crm_daily_form',true),'') <> 'on' then
    raise exception 'DAILY_FORM_RPC_REQUIRED' using errcode='42501';
  end if;
  return new;
end;
$trigger$;

drop trigger if exists require_taj_crm_daily_form_context on public.visit_reports;
create trigger require_taj_crm_daily_form_context
before insert on public.visit_reports
for each row execute function private.require_taj_crm_daily_form_context();

revoke all on function private.require_taj_crm_daily_form_context() from public, anon, authenticated;
