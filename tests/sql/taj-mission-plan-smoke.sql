-- Synthetic transaction-scoped test for the native TAJ mission planning RPC.
-- Verifies atomic mission + stops, central mission sync, idempotency and RLS.
begin;

insert into auth.users (
  id,aud,role,email,encrypted_password,email_confirmed_at,
  created_at,updated_at,raw_app_meta_data,raw_user_meta_data
) values (
  '00000000-0000-4000-8000-000000000991',
  'authenticated','authenticated','ci-taj-mission@example.invalid','',
  now(),now(),now(),
  '{"dashboard_role":"taj_operator"}'::jsonb,'{}'::jsonb
);

insert into public.organizations (id,name,slug,status)
values (
  '00000000-0000-4000-8000-000000000992',
  'CI TAJ Mission Organization',
  'ci-taj-mission-organization',
  'active'
);

insert into public.organization_members (organization_id,user_id,role,status)
values (
  '00000000-0000-4000-8000-000000000992',
  '00000000-0000-4000-8000-000000000991',
  'member','active'
);

insert into public.territories (id,name,organization_id,north_boundary,south_boundary,east_boundary,west_boundary)
values (
  '00000000-0000-4000-8000-000000000993',
  'CI Mission Territory',
  '00000000-0000-4000-8000-000000000992',
  'N','S','E','W'
);

insert into public.cafes (id,name,territory_id,organization_id,city,phone)
values
(
  '00000000-0000-4000-8000-000000000994',
  'Northstar Coffee House',
  '00000000-0000-4000-8000-000000000993',
  '00000000-0000-4000-8000-000000000992',
  'تهران','09991231231'
),
(
  '00000000-0000-4000-8000-000000000995',
  'Blue Harbor Espresso Lab',
  '00000000-0000-4000-8000-000000000993',
  '00000000-0000-4000-8000-000000000992',
  'تهران','09991231232'
);

do $trigger_diag$
declare
  v_trigger record;
begin
  for v_trigger in
    select c.relname as table_name,t.tgname as trigger_name,
           pg_catalog.pg_get_triggerdef(t.oid) as trigger_definition,
           p.proname as function_name,
           pg_catalog.pg_get_functiondef(p.oid) as function_definition
    from pg_catalog.pg_trigger t
    join pg_catalog.pg_class c on c.oid=t.tgrelid
    join pg_catalog.pg_namespace n on n.oid=c.relnamespace
    join pg_catalog.pg_proc p on p.oid=t.tgfoid
    where n.nspname='public'
      and c.relname in ('daily_missions','operational_missions')
      and not t.tgisinternal
  loop
    raise notice 'TAJ_TRIGGER_DIAGNOSTIC %',pg_catalog.to_jsonb(v_trigger);
  end loop;
  for v_trigger in
    select indexname as trigger_name,indexdef as trigger_definition
    from pg_catalog.pg_indexes
    where schemaname='public' and tablename='daily_missions'
      and indexdef ilike '%unique%'
  loop
    raise notice 'TAJ_INDEX_DIAGNOSTIC %',pg_catalog.to_jsonb(v_trigger);
  end loop;
end;
$trigger_diag$;

set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000991',true);
select set_config(
  'request.jwt.claims',
  '{"sub":"00000000-0000-4000-8000-000000000991","role":"authenticated","app_metadata":{"dashboard_role":"taj_operator"}}',
  true
);

do $mission_plan_check$
declare
  v_date date := (pg_catalog.now() at time zone 'Asia/Tehran')::date + 1;
  v_mission_id uuid := gen_random_uuid();
  v_stop_one_id uuid := gen_random_uuid();
  v_stop_two_id uuid := gen_random_uuid();
  v_result jsonb;
  v_retry jsonb;
  v_direct_write_blocked boolean := false;
begin
  begin
    insert into public.daily_missions(id,mission_date,territory_id,territory_name_snapshot,organization_id)
    values (
      gen_random_uuid(),
      v_date,
      '00000000-0000-4000-8000-000000000993',
      'Forbidden direct mission',
      '00000000-0000-4000-8000-000000000992'
    );
  exception when insufficient_privilege then
    v_direct_write_blocked := true;
  end;
  if not v_direct_write_blocked then
    raise exception 'TAJ_OPERATOR_DIRECT_MISSION_WRITE_WAS_NOT_BLOCKED';
  end if;

  if exists (select 1 from public.daily_missions where id=v_mission_id and organization_id='00000000-0000-4000-8000-000000000992') then
    raise exception 'TAJ_MISSION_PLAN_TEST_FIXTURE_COLLISION:%',v_mission_id;
  end if;
  raise notice 'TAJ_MISSION_PLAN_TEST_IDS mission=% organization=%',v_mission_id,'00000000-0000-4000-8000-000000000992';

  v_result := public.taj_mission_plan_commit(
    p_organization_id => '00000000-0000-4000-8000-000000000992',
    p_mission_id => v_mission_id,
    p_mission_date => v_date,
    p_territory_id => '00000000-0000-4000-8000-000000000993',
    p_territory => jsonb_build_object(
      'name','CI Mission Territory',
      'north_boundary','N','south_boundary','S','east_boundary','E','west_boundary','W'
    ),
    p_route_notes => 'CI atomic route notes',
    p_stops => jsonb_build_array(
      jsonb_build_object(
        'id',v_stop_one_id,
        'stop_number',1,
        'cafe_id','00000000-0000-4000-8000-000000000994',
        'stop_type','existing',
        'notes','CI first stop'
      ),
      jsonb_build_object(
        'id',v_stop_two_id,
        'stop_number',2,
        'cafe_id','00000000-0000-4000-8000-000000000995',
        'stop_type','new',
        'notes','CI second stop'
      )
    ),
    p_confirm => true
  );

  if v_result->>'saved' <> 'true'
     or v_result->>'mission_id' <> v_mission_id::text
     or v_result->>'stop_count' <> '2'
     or jsonb_array_length(v_result->'stops') <> 2 then
    raise exception 'TAJ_MISSION_PLAN_COMMIT_INVALID: %',v_result;
  end if;

  if not exists (
    select 1 from public.daily_missions
    where id=v_mission_id
      and organization_id='00000000-0000-4000-8000-000000000992'
      and mission_date=v_date
      and territory_id='00000000-0000-4000-8000-000000000993'
      and route_notes='CI atomic route notes'
  ) then raise exception 'TAJ_MISSION_PLAN_HEADER_NOT_SAVED'; end if;

  if (select count(*) from public.mission_stops
      where mission_id=v_mission_id
        and organization_id='00000000-0000-4000-8000-000000000992') <> 2 then
    raise exception 'TAJ_MISSION_PLAN_STOPS_NOT_ATOMICALLY_SAVED';
  end if;

  if not exists (
    select 1 from public.operational_missions
    where source_record_type='daily_missions'
      and source_record_id=v_mission_id
      and organization_id='00000000-0000-4000-8000-000000000992'
      and source_submodule='taj.missions'
  ) then raise exception 'TAJ_MISSION_PLAN_CENTRAL_MISSION_SYNC_FAILED'; end if;

  if not exists (
    select 1 from public.operation_events
    where organization_id='00000000-0000-4000-8000-000000000992'
      and actor_id='00000000-0000-4000-8000-000000000991'
      and entity_table='daily_missions'
      and entity_id=v_mission_id
      and event_type='taj_mission_plan_committed'
      and payload->>'stop_count'='2'
  ) then raise exception 'TAJ_MISSION_PLAN_EVENT_NOT_SAVED'; end if;

  v_retry := public.taj_mission_plan_commit(
    p_organization_id => '00000000-0000-4000-8000-000000000992',
    p_mission_id => v_mission_id,
    p_mission_date => v_date,
    p_territory_id => '00000000-0000-4000-8000-000000000993',
    p_territory => jsonb_build_object(
      'name','CI Mission Territory',
      'north_boundary','N','south_boundary','S','east_boundary','E','west_boundary','W'
    ),
    p_route_notes => 'CI atomic route notes',
    p_stops => jsonb_build_array(
      jsonb_build_object('id',v_stop_one_id,'stop_number',1,'cafe_id','00000000-0000-4000-8000-000000000994','stop_type','existing','notes','CI first stop'),
      jsonb_build_object('id',v_stop_two_id,'stop_number',2,'cafe_id','00000000-0000-4000-8000-000000000995','stop_type','new','notes','CI second stop')
    ),
    p_confirm => true
  );
  if v_retry->>'idempotent_replay' <> 'true' or v_retry->>'stop_count' <> '2' then
    raise exception 'TAJ_MISSION_PLAN_IDEMPOTENT_REPLAY_INVALID: %',v_retry;
  end if;

  if (select count(*) from public.daily_missions
      where id=v_mission_id and organization_id='00000000-0000-4000-8000-000000000992') <> 1
     or (select count(*) from public.mission_stops
      where mission_id=v_mission_id and organization_id='00000000-0000-4000-8000-000000000992') <> 2 then
    raise exception 'TAJ_MISSION_PLAN_REPLAY_CREATED_DUPLICATES';
  end if;

  perform pg_catalog.set_config('app.taj_crm_write','off',true);
  v_direct_write_blocked := false;
  begin
    insert into public.daily_missions(id,mission_date,territory_id,territory_name_snapshot,organization_id)
    values (
      gen_random_uuid(),
      v_date,
      '00000000-0000-4000-8000-000000000993',
      'Forbidden direct mission after RPC',
      '00000000-0000-4000-8000-000000000992'
    );
  exception when insufficient_privilege then
    v_direct_write_blocked := true;
  end;
  if not v_direct_write_blocked then
    raise exception 'TAJ_OPERATOR_DIRECT_MISSION_WRITE_AFTER_RPC_WAS_NOT_BLOCKED';
  end if;
end;
$mission_plan_check$;

rollback;
