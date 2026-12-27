-- TAJ CRM optional profile linkage, authoritative Tehran visit date, and idempotent commit.
-- Branch-only migration; do not apply to production before reviewed approval.

alter table public.visit_reports
  add column if not exists visit_date date,
  add column if not exists operation_id uuid;

update public.visit_reports
   set visit_date = ((coalesce(created_at, finalized_at, now()) at time zone 'Asia/Tehran')::date)
 where visit_date is null;

alter table public.visit_reports
  alter column visit_date set default ((clock_timestamp() at time zone 'Asia/Tehran')::date),
  alter column visit_date set not null;

create unique index if not exists visit_reports_org_operation_id_uidx
  on public.visit_reports (organization_id, operation_id)
  where operation_id is not null;

create or replace function private.enforce_visit_report_tehran_date()
returns trigger language plpgsql
set search_path = pg_catalog, public, private
as $trigger$
begin
  if tg_op = 'INSERT' then
    new.visit_date := (clock_timestamp() at time zone 'Asia/Tehran')::date;
  else
    new.visit_date := old.visit_date;
  end if;
  return new;
end;
$trigger$;

drop trigger if exists visit_reports_tehran_date_guard on public.visit_reports;
create trigger visit_reports_tehran_date_guard
before insert or update of visit_date on public.visit_reports
for each row execute function private.enforce_visit_report_tehran_date();

create or replace function public.alfa_dragon_server_time()
returns jsonb language sql volatile security invoker
set search_path = pg_catalog, public
as $time$
  select jsonb_build_object('server_now', clock_timestamp(), 'time_zone', 'Asia/Tehran');
$time$;
revoke all on function public.alfa_dragon_server_time() from public, anon;
grant execute on function public.alfa_dragon_server_time() to authenticated;

CREATE OR REPLACE FUNCTION public.alfa_dragon_finalize_crm_draft(p_organization_id uuid, p_operation_id uuid, p_visit_report_id uuid, p_territory_id uuid, p_territory jsonb, p_cafe jsonb, p_contact jsonb, p_update_profile boolean DEFAULT false, p_followup jsonb DEFAULT NULL::jsonb, p_events jsonb DEFAULT '[]'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY INVOKER
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
declare
  v_actor uuid := auth.uid();
  v_org uuid := p_organization_id;
  v_report public.visit_reports%rowtype;
  v_territory_id uuid := p_territory_id;
  v_territory public.territories%rowtype;
  v_territory_name_snapshot text;
  v_north_boundary_snapshot text;
  v_south_boundary_snapshot text;
  v_east_boundary_snapshot text;
  v_west_boundary_snapshot text;
  v_cafe_id uuid;
  v_name_match_count integer := 0;
  v_name_match_id uuid;
  v_contact_id uuid;
  v_followup_id uuid;
  v_status text;
  v_cafe_name text;
  v_event jsonb;
  v_create_profile boolean := coalesce(nullif(p_cafe->>'create_profile','')::boolean,false);
  v_created_cafe boolean := false;
  v_cafe public.cafes%rowtype;
  v_contact public.customer_contacts%rowtype;
  v_manager_name text;
  v_phone_snapshot text;
  v_address_snapshot text;
  v_needs_snapshot text;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  perform set_config('app.taj_crm_write','on',true);
  if v_org is null or not private.can_write_taj_crm_org(v_org) then raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501'; end if;
  if p_operation_id is null or p_visit_report_id is null then raise exception 'OPERATION_OR_REPORT_ID_REQUIRED' using errcode='22023'; end if;
  if p_cafe is null or jsonb_typeof(p_cafe) <> 'object' then raise exception 'CAFE_REQUIRED' using errcode='22023'; end if;

  perform pg_advisory_xact_lock(hashtextextended(v_org::text || ':' || p_operation_id::text, 0));
  select * into v_report
    from public.visit_reports
   where id=p_visit_report_id and organization_id=v_org
   for update;
  if not found then raise exception 'DRAFT_NOT_FOUND' using errcode='P0002'; end if;
  if v_report.status = 'final' and v_report.operation_id = p_operation_id then
    select id into v_followup_id from public.customer_followups
     where visit_report_id=v_report.id and organization_id=v_org
     order by created_at desc limit 1;
    return jsonb_build_object('saved',true,'draft_promoted',true,'visit_report_id',v_report.id,
      'cafe_id',v_report.cafe_id,'contact_id',null,'followup_id',v_followup_id,
      'cooperation_status',v_report.cooperation_status,'idempotent_replay',true);
  end if;
  if v_report.status <> 'draft' then raise exception 'REPORT_IS_NOT_DRAFT' using errcode='22023'; end if;

  v_cafe_name := coalesce(nullif(btrim(p_cafe->>'name'),''),v_report.cafe_name_snapshot);
  if v_cafe_name is null then raise exception 'CAFE_NAME_REQUIRED' using errcode='22023'; end if;
  v_status := coalesce(nullif(v_report.cooperation_status,''),'negotiation');
  if v_status not in ('active','negotiation','near_purchase','temporarily_paused','unsuccessful') then
    raise exception 'INVALID_COOPERATION_STATUS' using errcode='22023';
  end if;

  if v_territory_id is null then
    if nullif(btrim(p_territory->>'name'),'') is null then raise exception 'TERRITORY_NAME_REQUIRED' using errcode='22023'; end if;
    insert into public.territories(name,north_boundary,south_boundary,east_boundary,west_boundary,description,organization_id)
    values (btrim(p_territory->>'name'),nullif(btrim(p_territory->>'north_boundary'),''),nullif(btrim(p_territory->>'south_boundary'),''),nullif(btrim(p_territory->>'east_boundary'),''),nullif(btrim(p_territory->>'west_boundary'),''),nullif(p_territory->>'description',''),v_org)
    returning id into v_territory_id;
  else
    perform 1 from public.territories where id=v_territory_id and organization_id=v_org;
    if not found then raise exception 'TERRITORY_NOT_FOUND' using errcode='P0002'; end if;
  end if;

  select * into v_territory from public.territories
   where id=v_territory_id and organization_id=v_org;
  if not found then raise exception 'TERRITORY_NOT_FOUND' using errcode='P0002'; end if;
  v_territory_name_snapshot := coalesce(nullif(btrim(p_territory->>'name'),''),v_territory.name);
  v_north_boundary_snapshot := case when p_territory ? 'north_boundary' then nullif(btrim(p_territory->>'north_boundary'),'') else v_report.north_boundary_snapshot end;
  v_south_boundary_snapshot := case when p_territory ? 'south_boundary' then nullif(btrim(p_territory->>'south_boundary'),'') else v_report.south_boundary_snapshot end;
  v_east_boundary_snapshot := case when p_territory ? 'east_boundary' then nullif(btrim(p_territory->>'east_boundary'),'') else v_report.east_boundary_snapshot end;
  v_west_boundary_snapshot := case when p_territory ? 'west_boundary' then nullif(btrim(p_territory->>'west_boundary'),'') else v_report.west_boundary_snapshot end;

  v_cafe_id := v_report.cafe_id;
  if v_cafe_id is null and v_create_profile then
    -- Reuse a single exact existing profile rather than creating a duplicate.
    select count(*), (array_agg(c.id order by c.created_at,c.id))[1]
      into v_name_match_count, v_name_match_id
      from public.cafes c
     where c.organization_id=v_org and c.archived_at is null
       and regexp_replace(replace(replace(lower(btrim(c.name)),'ي','ی'),'ك','ک'),'[[:space:]]+',' ','g')
           = regexp_replace(replace(replace(lower(btrim(v_cafe_name)),'ي','ی'),'ك','ک'),'[[:space:]]+',' ','g');
    if v_name_match_count > 1 then
      raise exception 'CAFE_MATCH_AMBIGUOUS_SELECT_EXISTING_PROFILE' using errcode='22023';
    elsif v_name_match_count = 1 then
      v_cafe_id := v_name_match_id;
    else
      insert into public.cafes(name,territory_id,address,neighborhood,city,phone,needs_summary,monthly_consumption_kg,current_supplier,notes,organization_id,cooperation_status,cooperation_status_updated_at,cooperation_status_note)
      values(v_cafe_name,v_territory_id,nullif(p_cafe->>'address',''),nullif(p_cafe->>'neighborhood',''),coalesce(nullif(p_cafe->>'city',''),'تهران'),nullif(p_cafe->>'phone',''),nullif(p_cafe->>'needs_summary',''),nullif(p_cafe->>'monthly_consumption_kg','')::numeric,nullif(p_cafe->>'current_supplier',''),nullif(p_cafe->>'notes',''),v_org,v_status,now(),v_report.cooperation_status_note)
      returning id into v_cafe_id;
      v_created_cafe := true;
    end if;
  end if;

  if v_cafe_id is not null then
    if p_update_profile then
      update public.cafes set
        name=v_cafe_name, territory_id=v_territory_id,
        address=nullif(p_cafe->>'address',''), phone=nullif(p_cafe->>'phone',''),
        needs_summary=nullif(p_cafe->>'needs_summary',''),
        monthly_consumption_kg=nullif(p_cafe->>'monthly_consumption_kg','')::numeric,
        current_supplier=nullif(p_cafe->>'current_supplier',''), notes=nullif(p_cafe->>'notes',''),
        cooperation_status=v_status,
        cooperation_status_note=v_report.cooperation_status_note,
        cooperation_status_updated_at=now(), updated_at=now(), updated_by=v_actor
      where id=v_cafe_id and organization_id=v_org;
      if not found then raise exception 'CAFE_NOT_FOUND' using errcode='P0002'; end if;
    end if;
    select * into v_cafe from public.cafes
     where id=v_cafe_id and organization_id=v_org and archived_at is null;
    if not found then raise exception 'CAFE_NOT_FOUND' using errcode='P0002'; end if;
    v_cafe_name := v_cafe.name;

    if p_contact is not null and nullif(btrim(p_contact->>'full_name'),'') is not null then
      if nullif(p_contact->>'id','') is not null then
        v_contact_id := (p_contact->>'id')::uuid;
        if p_update_profile then
          update public.customer_contacts set
            full_name=btrim(p_contact->>'full_name'),
            role_title=nullif(p_contact->>'role_title',''),
            phone=nullif(p_contact->>'phone',''),
            contact_role=coalesce(nullif(p_contact->>'contact_role',''),'purchasing'),
            is_primary=true, notes=nullif(p_contact->>'notes',''), updated_at=now(), updated_by=v_actor
          where id=v_contact_id and cafe_id=v_cafe_id and organization_id=v_org;
          if not found then raise exception 'CONTACT_NOT_FOUND' using errcode='P0002'; end if;
        end if;
        select * into v_contact from public.customer_contacts
         where id=v_contact_id and cafe_id=v_cafe_id and organization_id=v_org;
        if not found then raise exception 'CONTACT_NOT_FOUND' using errcode='P0002'; end if;
      elsif p_update_profile or v_created_cafe then
        insert into public.customer_contacts(cafe_id,full_name,role_title,phone,contact_role,is_primary,is_decision_maker,notes,organization_id,created_by,updated_by)
        values(v_cafe_id,btrim(p_contact->>'full_name'),nullif(p_contact->>'role_title',''),nullif(p_contact->>'phone',''),coalesce(nullif(p_contact->>'contact_role',''),'purchasing'),true,coalesce((p_contact->>'is_decision_maker')::boolean,false),nullif(p_contact->>'notes',''),v_org,v_actor,v_actor)
        returning id into v_contact_id;
        select * into v_contact from public.customer_contacts where id=v_contact_id and cafe_id=v_cafe_id and organization_id=v_org;
      else
        v_manager_name := nullif(btrim(p_contact->>'full_name'),'');
        v_phone_snapshot := nullif(p_contact->>'phone','');
      end if;
    end if;
    v_manager_name := coalesce(v_contact.full_name,v_manager_name,nullif(p_contact->>'full_name',''),v_report.manager_name_snapshot);
    v_phone_snapshot := coalesce(v_contact.phone,v_phone_snapshot,nullif(p_contact->>'phone',''),v_cafe.phone,v_report.phone_snapshot);
    v_address_snapshot := coalesce(v_cafe.address,v_report.address_snapshot);
    v_needs_snapshot := coalesce(v_cafe.needs_summary,v_report.needs_snapshot);
  else
    if p_update_profile then raise exception 'PROFILE_UPDATE_REQUIRES_LINKED_CAFE' using errcode='22023'; end if;
    if p_contact is not null and nullif(p_contact->>'id','') is not null then raise exception 'CONTACT_REQUIRES_LINKED_CAFE' using errcode='22023'; end if;
    v_contact_id := null;
    v_manager_name := coalesce(nullif(btrim(p_contact->>'full_name'),''),v_report.manager_name_snapshot);
    v_phone_snapshot := coalesce(nullif(p_contact->>'phone',''),nullif(p_cafe->>'phone',''),v_report.phone_snapshot);
    v_address_snapshot := coalesce(nullif(p_cafe->>'address',''),v_report.address_snapshot);
    v_needs_snapshot := coalesce(nullif(p_cafe->>'needs_summary',''),v_report.needs_snapshot);
  end if;

  update public.visit_reports set
    operation_id=p_operation_id,
    cafe_id=v_cafe_id,
    cafe_name_snapshot=v_cafe_name,
    manager_name_snapshot=v_manager_name,
    phone_snapshot=v_phone_snapshot,
    address_snapshot=v_address_snapshot,
    needs_snapshot=v_needs_snapshot,
    territory_id=v_territory_id,
    territory_name_snapshot=v_territory_name_snapshot,
    north_boundary_snapshot=v_north_boundary_snapshot,
    south_boundary_snapshot=v_south_boundary_snapshot,
    east_boundary_snapshot=v_east_boundary_snapshot,
    west_boundary_snapshot=v_west_boundary_snapshot,
    status='final',
    finalized_at=now(),
    updated_at=now(),
    updated_by=v_actor
  where id=p_visit_report_id and organization_id=v_org and status='draft';
  if not found then raise exception 'DRAFT_FINALIZATION_CONFLICT' using errcode='40001'; end if;

  if p_followup is not null and nullif(p_followup->>'due_at','') is not null then
    insert into public.customer_followups(cafe_id,visit_report_id,due_at,title,details,status,organization_id,created_by,updated_by)
    values(v_cafe_id,p_visit_report_id,(p_followup->>'due_at')::timestamptz,coalesce(nullif(p_followup->>'title',''),'پیگیری مشتری'),nullif(p_followup->>'details',''),'open',v_org,v_actor,v_actor)
    returning id into v_followup_id;
    insert into public.followup_notifications(organization_id,followup_id,recipient_id,scheduled_for,payload)
    values(v_org,v_followup_id,v_actor,(p_followup->>'due_at')::timestamptz,jsonb_build_object('cafe_name',v_cafe_name,'title',coalesce(nullif(p_followup->>'title',''),'پیگیری مشتری')))
    on conflict (followup_id,recipient_id,scheduled_for) do nothing;
  end if;

  if jsonb_typeof(p_events)='array' then
    for v_event in select value from jsonb_array_elements(p_events) loop
      insert into public.operation_events(operation_id,organization_id,actor_id,module_key,entity_table,entity_id,stage_key,event_type,result_status,payload)
      values(p_operation_id,v_org,v_actor,'taj.crm',nullif(v_event->>'entity_table',''),case when nullif(v_event->>'entity_id','') is null then null else (v_event->>'entity_id')::uuid end,coalesce(nullif(v_event->>'stage_key',''),'finalize'),coalesce(nullif(v_event->>'event_type',''),'draft_finalized'),coalesce(nullif(v_event->>'result_status',''),'succeeded'),coalesce(v_event->'payload','{}'::jsonb));
    end loop;
  end if;

  return jsonb_build_object('saved',true,'draft_promoted',true,'visit_report_id',p_visit_report_id,'cafe_id',v_cafe_id,'contact_id',v_contact_id,'followup_id',v_followup_id,'cooperation_status',v_status);
end;
$function$;

CREATE OR REPLACE FUNCTION public.alfa_dragon_commit_crm_visit(p_organization_id uuid, p_operation_id uuid, p_territory_id uuid, p_territory jsonb, p_cafe_id uuid, p_cafe jsonb, p_contact_id uuid, p_contact jsonb, p_update_profile boolean, p_visit jsonb, p_followup jsonb, p_events jsonb DEFAULT '[]'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY INVOKER
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
declare
  v_actor uuid := auth.uid();
  v_territory_id uuid := p_territory_id;
  v_territory public.territories%rowtype;
  v_cafe_id uuid := p_cafe_id;
  v_name_match_count integer := 0;
  v_name_match_id uuid;
  v_contact_id uuid := p_contact_id;
  v_visit_id uuid;
  v_followup_id uuid;
  v_cafe_name text;
  v_org uuid := p_organization_id;
  v_event jsonb;
  v_cooperation_status text;
  v_requested_status text := nullif(p_visit->>'cooperation_status','');
  v_create_profile boolean := coalesce(nullif(p_visit->>'create_profile','')::boolean,false);
  v_created_cafe boolean := false;
  v_cafe public.cafes%rowtype;
  v_contact public.customer_contacts%rowtype;
  v_existing_report public.visit_reports%rowtype;
  v_manager_name text;
  v_phone_snapshot text;
  v_address_snapshot text;
  v_needs_snapshot text;
  v_territory_name_snapshot text;
  v_north_boundary_snapshot text;
  v_south_boundary_snapshot text;
  v_east_boundary_snapshot text;
  v_west_boundary_snapshot text;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  perform set_config('app.taj_crm_write','on',true);
  if v_org is null or not private.can_write_taj_crm_org(v_org) then raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501'; end if;
  if p_operation_id is null then raise exception 'OPERATION_ID_REQUIRED' using errcode='22023'; end if;
  perform pg_advisory_xact_lock(hashtextextended(v_org::text || ':' || p_operation_id::text, 0));
  select * into v_existing_report
    from public.visit_reports
   where organization_id=v_org and operation_id=p_operation_id;
  if found then
    select id into v_followup_id from public.customer_followups
     where visit_report_id=v_existing_report.id and organization_id=v_org
     order by created_at desc limit 1;
    return jsonb_build_object(
      'territory_id',v_existing_report.territory_id,'cafe_id',v_existing_report.cafe_id,
      'contact_id',null,'visit_report_id',v_existing_report.id,'followup_id',v_followup_id,
      'cooperation_status',v_existing_report.cooperation_status,'saved',true,'idempotent_replay',true
    );
  end if;
  if nullif(p_visit->>'expected_visit_date','') is not null then
    if (p_visit->>'expected_visit_date') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
       or (p_visit->>'expected_visit_date')::date <> (clock_timestamp() at time zone 'Asia/Tehran')::date then
      raise exception 'VISIT_DATE_CHANGED_REFRESH_REQUIRED' using errcode='22023';
    end if;
  end if;
  if p_cafe is null or jsonb_typeof(p_cafe) <> 'object' then raise exception 'CAFE_REQUIRED' using errcode='22023'; end if;

  v_cafe_name := nullif(btrim(p_cafe->>'name'),'');
  if v_cafe_name is null then raise exception 'CAFE_NAME_REQUIRED' using errcode='22023'; end if;

  if v_cafe_id is null then
    v_cooperation_status := coalesce(v_requested_status,'negotiation');
  else
    select * into v_cafe
      from public.cafes
     where id=v_cafe_id and organization_id=v_org and archived_at is null
     for update;
    if not found then raise exception 'CAFE_NOT_FOUND' using errcode='P0002'; end if;
    v_cooperation_status := coalesce(v_requested_status,nullif(v_cafe.cooperation_status,''),'negotiation');
  end if;

  if v_cooperation_status not in ('active','negotiation','near_purchase','temporarily_paused','unsuccessful') then
    raise exception 'INVALID_COOPERATION_STATUS' using errcode='22023';
  end if;
  if nullif(p_visit->>'cafe_grade','') is not null
     and p_visit->>'cafe_grade' not in ('A+','A','B+','B','C') then
    raise exception 'INVALID_CAFE_GRADE' using errcode='22023';
  end if;
  if nullif(p_visit->>'no_cooperation_followup_days','') is not null
     and (p_visit->>'no_cooperation_followup_days')::integer not between 1 and 365 then
    raise exception 'INVALID_NO_COOPERATION_FOLLOWUP_DAYS' using errcode='22023';
  end if;

  if v_territory_id is null then
    if nullif(btrim(p_territory->>'name'),'') is null then raise exception 'TERRITORY_NAME_REQUIRED' using errcode='22023'; end if;
    insert into public.territories(name,north_boundary,south_boundary,east_boundary,west_boundary,description,organization_id)
    values (
      btrim(p_territory->>'name'),
      nullif(btrim(p_territory->>'north_boundary'),''),
      nullif(btrim(p_territory->>'south_boundary'),''),
      nullif(btrim(p_territory->>'east_boundary'),''),
      nullif(btrim(p_territory->>'west_boundary'),''),
      nullif(p_territory->>'description',''),
      v_org
    )
    returning id into v_territory_id;
  elsif p_update_profile and p_territory is not null then
    update public.territories set
      name=coalesce(nullif(btrim(p_territory->>'name'),''),name),
      north_boundary=case when p_territory->>'clear_north_boundary'='true' then null else coalesce(nullif(btrim(p_territory->>'north_boundary'),''),north_boundary) end,
      south_boundary=case when p_territory->>'clear_south_boundary'='true' then null else coalesce(nullif(btrim(p_territory->>'south_boundary'),''),south_boundary) end,
      east_boundary=case when p_territory->>'clear_east_boundary'='true' then null else coalesce(nullif(btrim(p_territory->>'east_boundary'),''),east_boundary) end,
      west_boundary=case when p_territory->>'clear_west_boundary'='true' then null else coalesce(nullif(btrim(p_territory->>'west_boundary'),''),west_boundary) end,
      updated_at=now(), updated_by=v_actor
    where id=v_territory_id and organization_id=v_org;
    if not found then raise exception 'TERRITORY_NOT_FOUND' using errcode='P0002'; end if;
  end if;

  select * into v_territory
    from public.territories
   where id=v_territory_id and organization_id=v_org;
  if not found then raise exception 'TERRITORY_NOT_FOUND' using errcode='P0002'; end if;
  v_territory_name_snapshot := coalesce(nullif(btrim(p_territory->>'name'),''),v_territory.name);
  v_north_boundary_snapshot := case when p_territory ? 'clear_north_boundary' and p_territory->>'clear_north_boundary'='true' then null when p_territory ? 'north_boundary' then nullif(btrim(p_territory->>'north_boundary'),'') else v_territory.north_boundary end;
  v_south_boundary_snapshot := case when p_territory ? 'clear_south_boundary' and p_territory->>'clear_south_boundary'='true' then null when p_territory ? 'south_boundary' then nullif(btrim(p_territory->>'south_boundary'),'') else v_territory.south_boundary end;
  v_east_boundary_snapshot := case when p_territory ? 'clear_east_boundary' and p_territory->>'clear_east_boundary'='true' then null when p_territory ? 'east_boundary' then nullif(btrim(p_territory->>'east_boundary'),'') else v_territory.east_boundary end;
  v_west_boundary_snapshot := case when p_territory ? 'clear_west_boundary' and p_territory->>'clear_west_boundary'='true' then null when p_territory ? 'west_boundary' then nullif(btrim(p_territory->>'west_boundary'),'') else v_territory.west_boundary end;


  if v_cafe_id is null and v_create_profile then
    -- The explicit "create/link" choice may only create when no exact profile exists.
    select count(*), (array_agg(c.id order by c.created_at,c.id))[1]
      into v_name_match_count, v_name_match_id
      from public.cafes c
     where c.organization_id=v_org and c.archived_at is null
       and regexp_replace(replace(replace(lower(btrim(c.name)),'ي','ی'),'ك','ک'),'[[:space:]]+',' ','g')
           = regexp_replace(replace(replace(lower(btrim(v_cafe_name)),'ي','ی'),'ك','ک'),'[[:space:]]+',' ','g');
    if v_name_match_count > 1 then
      raise exception 'CAFE_MATCH_AMBIGUOUS_SELECT_EXISTING_PROFILE' using errcode='22023';
    elsif v_name_match_count = 1 then
      v_cafe_id := v_name_match_id;
    else
      insert into public.cafes(
        name,territory_id,address,neighborhood,city,phone,needs_summary,monthly_consumption_kg,
        current_supplier,notes,organization_id,cooperation_status,cooperation_status_updated_at,cooperation_status_note
      )
      values (
        v_cafe_name,v_territory_id,nullif(p_cafe->>'address',''),nullif(p_cafe->>'neighborhood',''),
        coalesce(nullif(p_cafe->>'city',''),'تهران'),nullif(p_cafe->>'phone',''),
        nullif(p_cafe->>'needs_summary',''),nullif(p_cafe->>'monthly_consumption_kg','')::numeric,
        nullif(p_cafe->>'current_supplier',''),nullif(p_cafe->>'notes',''),v_org,
        v_cooperation_status,now(),nullif(p_visit->>'cooperation_status_note','')
      )
      returning id into v_cafe_id;
      v_created_cafe := true;
    end if;
  end if;

  if v_cafe_id is not null then
    if p_update_profile then
      update public.cafes set
        name=coalesce(nullif(v_cafe_name,''),name),
        territory_id=coalesce(v_territory_id,territory_id),
        address=case when p_cafe->>'clear_address'='true' then null else coalesce(nullif(p_cafe->>'address',''),address) end,
        phone=case when p_cafe->>'clear_phone'='true' then null else coalesce(nullif(p_cafe->>'phone',''),phone) end,
        needs_summary=case when p_cafe->>'clear_needs_summary'='true' then null else coalesce(nullif(p_cafe->>'needs_summary',''),needs_summary) end,
        monthly_consumption_kg=case
          when p_cafe->>'clear_monthly_consumption'='true' then null
          when nullif(p_cafe->>'monthly_consumption_kg','') is not null then (p_cafe->>'monthly_consumption_kg')::numeric
          else monthly_consumption_kg end,
        current_supplier=case when p_cafe->>'clear_current_supplier'='true' then null else coalesce(nullif(p_cafe->>'current_supplier',''),current_supplier) end,
        notes=case when p_cafe->>'clear_notes'='true' then null else coalesce(nullif(p_cafe->>'notes',''),notes) end,
        cooperation_status=v_cooperation_status,
        cooperation_status_note=coalesce(nullif(p_visit->>'cooperation_status_note',''),cooperation_status_note),
        cooperation_status_updated_at=case when v_requested_status is not null then now() else cooperation_status_updated_at end,
        updated_at=now(), updated_by=v_actor
      where id=v_cafe_id and organization_id=v_org;
      if not found then raise exception 'CAFE_NOT_FOUND' using errcode='P0002'; end if;
    end if;
    select * into v_cafe from public.cafes
     where id=v_cafe_id and organization_id=v_org and archived_at is null;
    if not found then raise exception 'CAFE_NOT_FOUND' using errcode='P0002'; end if;
    v_cafe_name := v_cafe.name;

    if v_contact_id is not null then
      if p_update_profile and p_contact is not null and nullif(btrim(p_contact->>'full_name'),'') is not null then
        update public.customer_contacts set
          full_name=btrim(p_contact->>'full_name'),
          role_title=case when p_contact->>'clear_role_title'='true' then null else coalesce(nullif(p_contact->>'role_title',''),role_title) end,
          phone=case when p_contact->>'clear_phone'='true' then null else coalesce(nullif(p_contact->>'phone',''),phone) end,
          contact_role=coalesce(nullif(p_contact->>'contact_role',''),contact_role),
          is_primary=true,
          notes=case when p_contact->>'clear_notes'='true' then null else coalesce(nullif(p_contact->>'notes',''),notes) end,
          updated_at=now(), updated_by=v_actor
        where id=v_contact_id and cafe_id=v_cafe_id and organization_id=v_org;
        if not found then raise exception 'CONTACT_NOT_FOUND' using errcode='P0002'; end if;
      end if;
      select * into v_contact from public.customer_contacts
       where id=v_contact_id and cafe_id=v_cafe_id and organization_id=v_org;
      if not found then raise exception 'CONTACT_NOT_FOUND' using errcode='P0002'; end if;
    elsif (p_update_profile or v_created_cafe) and p_contact is not null and nullif(btrim(p_contact->>'full_name'),'') is not null then
      insert into public.customer_contacts(
        cafe_id,full_name,role_title,phone,contact_role,is_primary,is_decision_maker,notes,organization_id,created_by,updated_by
      )
      values (
        v_cafe_id,btrim(p_contact->>'full_name'),nullif(p_contact->>'role_title',''),
        nullif(p_contact->>'phone',''),coalesce(nullif(p_contact->>'contact_role',''),'purchasing'),
        true,coalesce((p_contact->>'is_decision_maker')::boolean,false),nullif(p_contact->>'notes',''),v_org,v_actor,v_actor
      )
      returning id into v_contact_id;
      select * into v_contact from public.customer_contacts
       where id=v_contact_id and cafe_id=v_cafe_id and organization_id=v_org;
    end if;
    v_manager_name := coalesce(v_contact.full_name,nullif(p_contact->>'full_name',''));
    v_phone_snapshot := coalesce(v_contact.phone,nullif(p_contact->>'phone',''),v_cafe.phone);
    v_address_snapshot := v_cafe.address;
    v_needs_snapshot := v_cafe.needs_summary;
  else
    if p_update_profile then raise exception 'PROFILE_UPDATE_REQUIRES_LINKED_CAFE' using errcode='22023'; end if;
    if v_contact_id is not null then raise exception 'CONTACT_REQUIRES_LINKED_CAFE' using errcode='22023'; end if;
    v_manager_name := nullif(btrim(p_contact->>'full_name'),'');
    v_phone_snapshot := coalesce(nullif(p_contact->>'phone',''),nullif(p_cafe->>'phone',''));
    v_address_snapshot := nullif(p_cafe->>'address','');
    v_needs_snapshot := nullif(p_cafe->>'needs_summary','');
    v_contact_id := null;
  end if;

  insert into public.visit_reports(
    operation_id,cafe_id,visit_type,cafe_name_snapshot,manager_name_snapshot,phone_snapshot,address_snapshot,needs_snapshot,
    report_text,follow_up_at,status,finalized_at,organization_id,cooperation_status,cooperation_status_note,updated_by,
    cafe_grade_snapshot,territory_id,territory_name_snapshot,north_boundary_snapshot,south_boundary_snapshot,
    east_boundary_snapshot,west_boundary_snapshot,no_cooperation_followup_days
  )
  values (
    p_operation_id,v_cafe_id,case when p_visit->>'visit_type'='new' then 'new' else 'existing' end,
    v_cafe_name,v_manager_name,v_phone_snapshot,v_address_snapshot,v_needs_snapshot,
    nullif(p_visit->>'report_text',''),nullif(p_visit->>'follow_up_at','')::timestamptz,
    'final',now(),v_org,v_cooperation_status,
    coalesce(nullif(p_visit->>'cooperation_status_note',''),case when v_cafe_id is not null then v_cafe.cooperation_status_note else null end),
    v_actor,nullif(p_visit->>'cafe_grade',''),v_territory_id,v_territory_name_snapshot,v_north_boundary_snapshot,
    v_south_boundary_snapshot,v_east_boundary_snapshot,v_west_boundary_snapshot,
    nullif(p_visit->>'no_cooperation_followup_days','')::smallint
  )
  returning id into v_visit_id;

  if p_followup is not null and nullif(p_followup->>'due_at','') is not null then
    insert into public.customer_followups(cafe_id,visit_report_id,due_at,title,details,status,organization_id,created_by,updated_by)
    values (
      v_cafe_id,v_visit_id,(p_followup->>'due_at')::timestamptz,
      coalesce(nullif(p_followup->>'title',''),'پیگیری مشتری'),
      nullif(p_followup->>'details',''),'open',v_org,v_actor,v_actor
    )
    returning id into v_followup_id;
    insert into public.followup_notifications(organization_id,followup_id,recipient_id,scheduled_for,payload)
    values (
      v_org,v_followup_id,v_actor,(p_followup->>'due_at')::timestamptz,
      jsonb_build_object('cafe_name',v_cafe.name,'title',coalesce(nullif(p_followup->>'title',''),'پیگیری مشتری'))
    )
    on conflict (followup_id,recipient_id,scheduled_for) do nothing;
  end if;

  if jsonb_typeof(p_events)='array' then
    for v_event in select value from jsonb_array_elements(p_events) loop
      insert into public.operation_events(
        operation_id,organization_id,actor_id,module_key,entity_table,entity_id,stage_key,event_type,result_status,payload
      )
      values (
        p_operation_id,v_org,v_actor,'taj.crm',
        nullif(v_event->>'entity_table',''),
        case when nullif(v_event->>'entity_id','') is null then null else (v_event->>'entity_id')::uuid end,
        coalesce(nullif(v_event->>'stage_key',''),'commit'),
        coalesce(nullif(v_event->>'event_type',''),'stage_completed'),
        coalesce(nullif(v_event->>'result_status',''),'succeeded'),
        coalesce(v_event->'payload','{}'::jsonb)
      );
    end loop;
  end if;

  return jsonb_build_object(
    'territory_id',v_territory_id,'cafe_id',v_cafe_id,'contact_id',v_contact_id,
    'visit_report_id',v_visit_id,'followup_id',v_followup_id,
    'cooperation_status',v_cooperation_status,'saved',true
  );
end;
$function$;
