-- Synthetic transaction-scoped test for the native TAJ mission planning RPC.
-- Verifies atomic mission + stops, central mission sync, idempotency and RLS.
begin;

insert into auth.users (
  id,aud,role,email,encrypted_password,email_confirmed_at,
  created_at,updated_at,raw_app_meta_data,raw_user_meta_data
) values (
  '00000000-0000-4000-8000-000000000981',
  'authenticated','authenticated','ci-taj-mission@example.invalid','',
  now(),now(),now(),
  '{"dashboard_role":"taj_operator"}'::jsonb,'{}'::jsonb
);

insert into public.organizations (id,name,slug,status)
values (
  '00000000-0000-4000-8000-000000000982',
  'CI TAJ Mission Organization',
  'ci-taj-mission-organization',
  'active'
);

insert into public.organization_members (organization_id,user_id,role,status)
values (
  '00000000-0000-4000-8000-000000000982',
  '00000000-0000-4000-8000-000000000981',
  'member','active'
);

insert into public.territories (id,name,organization_id,north_boundary,south_boundary,east_boundary,west_boundary)
values (
  '00000000-0000-4000-8000-000000000983',
  'CI Mission Territory',
  '00000000-0000-4000-8000-000000000982',
  'N','S','E','W'
);

insert into public.cafes (id,name,territory_id,organization_id,city,phone)
values
(
  '00000000-0000-4000-8000-000000000984',
  'CI Atomic Plan Cafe One 20261231',
  '00000000-0000-4000-8000-000000000983',
  '00000000-0000-4000-8000-000000000982',
  'تهران','09991231231'
),
(
  '00000000-0000-4000-8000-000000000985',
  'CI Atomic Plan Cafe Two 20261231',
  '00000000-0000-4000-8000-000000000983',
  '00000000-0000-4000-8000-000000000982',
  'تهران','09991231232'
);

set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000981',true);
select set_config(
  'request.jwt.claims',
  '{"sub":"00000000-0000-4000-8000-000000000981","role":"authenticated","app_metadata":{"dashboard_role":"taj_operator"}}',
  true
);

do $mission_plan_check$
declare
  v_date date := (pg_catalog.now() at time zone 'Asia/Tehran')::date + 1;
  v_mission_id uuid := '00000000-0000-4000-8000-000000000986';
  v_result jsonb;
  v_retry jsonb;
  v_direct_write_blocked boolean := false;
begin
  begin
    insert into public.daily_missions(id,mission_date,territory_id,territory_name_snapshot,organization_id)
    values (
      '00000000-0000-4000-8000-000000000989',
      v_date,
      '00000000-0000-4000-8000-000000000983',
      'Forbidden direct mission',
      '00000000-0000-4000-8000-000000000982'
    );
  exception when insufficient_privilege then
    v_direct_write_blocked := true;
  end;
  if not v_direct_write_blocked then
    raise exception 'TAJ_OPERATOR_DIRECT_MISSION_WRITE_WAS_NOT_BLOCKED';
  end if;

  v_result := public.taj_mission_plan_commit(
    '00000000-0000-4000-8000-000000000982',
    v_mission_id,
    v_date,
    '00000000-0000-4000-8000-000000000983',
    jsonb_build_object(
      'name','CI Mission Territory',
      'north_boundary','N','south_boundary','S','east_boundary','E','west_boundary','W'
    ),
    'CI atomic route notes',
    jsonb_build_array(
      jsonb_build_object(
        'id','00000000-0000-4000-8000-000000000987',
        'stop_number',1,
        'cafe_id','00000000-0000-4000-8000-000000000984',
        'stop_type','existing',
        'notes','CI first stop'
      ),
      jsonb_build_object(
        'id','00000000-0000-4000-8000-000000000988',
        'stop_number',2,
        'cafe_id','00000000-0000-4000-8000-000000000985',
        'stop_type','new',
        'notes','CI second stop'
      )
    ),
    true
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
      and organization_id='00000000-0000-4000-8000-000000000982'
      and mission_date=v_date
      and territory_id='00000000-0000-4000-8000-000000000983'
      and route_notes='CI atomic route notes'
  ) then raise exception 'TAJ_MISSION_PLAN_HEADER_NOT_SAVED'; end if;

  if (select count(*) from public.mission_stops
      where mission_id=v_mission_id
        and organization_id='00000000-0000-4000-8000-000000000982') <> 2 then
    raise exception 'TAJ_MISSION_PLAN_STOPS_NOT_ATOMICALLY_SAVED';
  end if;

  if not exists (
    select 1 from public.operational_missions
    where source_record_type='daily_missions'
      and source_record_id=v_mission_id
      and organization_id='00000000-0000-4000-8000-000000000982'
      and source_submodule='taj.missions'
  ) then raise exception 'TAJ_MISSION_PLAN_CENTRAL_MISSION_SYNC_FAILED'; end if;

  if not exists (
    select 1 from public.operation_events
    where organization_id='00000000-0000-4000-8000-000000000982'
      and actor_id='00000000-0000-4000-8000-000000000981'
      and entity_table='daily_missions'
      and entity_id=v_mission_id
      and event_type='taj_mission_plan_committed'
      and payload->>'stop_count'='2'
  ) then raise exception 'TAJ_MISSION_PLAN_EVENT_NOT_SAVED'; end if;

  v_retry := public.taj_mission_plan_commit(
    '00000000-0000-4000-8000-000000000982',
    v_mission_id,
    v_date,
    '00000000-0000-4000-8000-000000000983',
    jsonb_build_object(
      'name','CI Mission Territory',
      'north_boundary','N','south_boundary','S','east_boundary','E','west_boundary','W'
    ),
    'CI atomic route notes',
    jsonb_build_array(
      jsonb_build_object('id','00000000-0000-4000-8000-000000000987','stop_number',1,'cafe_id','00000000-0000-4000-8000-000000000984','stop_type','existing','notes','CI first stop'),
      jsonb_build_object('id','00000000-0000-4000-8000-000000000988','stop_number',2,'cafe_id','00000000-0000-4000-8000-000000000985','stop_type','new','notes','CI second stop')
    ),
    true
  );
  if v_retry->>'idempotent_replay' <> 'true' or v_retry->>'stop_count' <> '2' then
    raise exception 'TAJ_MISSION_PLAN_IDEMPOTENT_REPLAY_INVALID: %',v_retry;
  end if;

  if (select count(*) from public.daily_missions
      where id=v_mission_id and organization_id='00000000-0000-4000-8000-000000000982') <> 1
     or (select count(*) from public.mission_stops
      where mission_id=v_mission_id and organization_id='00000000-0000-4000-8000-000000000982') <> 2 then
    raise exception 'TAJ_MISSION_PLAN_REPLAY_CREATED_DUPLICATES';
  end if;

  perform pg_catalog.set_config('app.taj_crm_write','off',true);
  v_direct_write_blocked := false;
  begin
    insert into public.daily_missions(id,mission_date,territory_id,territory_name_snapshot,organization_id)
    values (
      '00000000-0000-4000-8000-000000000990',
      v_date,
      '00000000-0000-4000-8000-000000000983',
      'Forbidden direct mission after RPC',
      '00000000-0000-4000-8000-000000000982'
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
