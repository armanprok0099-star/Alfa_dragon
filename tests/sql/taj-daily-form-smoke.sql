-- Synthetic transaction-scoped tests for the one-form-per-day TAJ CRM batch RPC.
-- All test rows and audit events are rolled back.
begin;

insert into auth.users (
  id,aud,role,email,encrypted_password,email_confirmed_at,
  created_at,updated_at,raw_app_meta_data,raw_user_meta_data
) values (
  '00000000-0000-4000-8000-000000000971',
  'authenticated','authenticated','ci-daily-crm@example.invalid','',
  now(),now(),now(),
  '{"dashboard_role":"taj_operator"}'::jsonb,'{}'::jsonb
);

insert into public.organizations (id,name,slug,status)
values (
  '00000000-0000-4000-8000-000000000972',
  'CI TAJ Daily Form Organization',
  'ci-taj-daily-form-organization',
  'active'
);

insert into public.organization_members (organization_id,user_id,role,status)
values (
  '00000000-0000-4000-8000-000000000972',
  '00000000-0000-4000-8000-000000000971',
  'member','active'
);

insert into public.territories (id,name,organization_id,north_boundary,south_boundary,east_boundary,west_boundary)
values (
  '00000000-0000-4000-8000-000000000973',
  'CI Daily Form Territory',
  '00000000-0000-4000-8000-000000000972',
  'N','S','E','W'
);

insert into public.cafes (id,name,territory_id,organization_id,city,phone)
values (
  '00000000-0000-4000-8000-000000000974',
  'CI Existing Daily Form Cafe',
  '00000000-0000-4000-8000-000000000973',
  '00000000-0000-4000-8000-000000000972',
  'تهران','09120000099'
);

insert into auth.users (
  id,aud,role,email,encrypted_password,email_confirmed_at,
  created_at,updated_at,raw_app_meta_data,raw_user_meta_data
) values (
  '00000000-0000-4000-8000-000000000982',
  'authenticated','authenticated','ci-legacy-link-owner@example.invalid','',
  now(),now(),now(),
  '{"dashboard_role":"owner"}'::jsonb,'{}'::jsonb
);

insert into public.organization_members (organization_id,user_id,role,status)
values (
  '00000000-0000-4000-8000-000000000972',
  '00000000-0000-4000-8000-000000000982',
  'owner','active'
);

insert into public.visit_reports (
  id,cafe_id,visit_type,cafe_name_snapshot,manager_name_snapshot,phone_snapshot,
  address_snapshot,needs_snapshot,report_text,status,finalized_at,organization_id,updated_by
) values (
  '00000000-0000-4000-8000-000000000983',
  null,'existing','CI Existing Daily Form Cafe','Legacy Manager','09120000099',
  'Tehran legacy address','Espresso','Legacy unlinked visit report','final',now(),
  '00000000-0000-4000-8000-000000000972','00000000-0000-4000-8000-000000000971'
);

set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000971',true);
select set_config(
  'request.jwt.claims',
  '{"sub":"00000000-0000-4000-8000-000000000971","role":"authenticated","app_metadata":{"dashboard_role":"taj_operator"}}',
  true
);

do $daily_form_check$
declare
  v_date date := (pg_catalog.now() at time zone 'Asia/Tehran')::date;
  v_form_id uuid := '00000000-0000-4000-8000-000000000975';
  v_result jsonb;
  v_retry jsonb;
  v_blocked boolean := false;
  v_invalid_territory_blocked boolean := false;
  v_existing_report_id uuid;
  v_new_report_id uuid;
  v_standalone_report_id uuid;
  v_standalone_mission_id uuid;
  v_standalone_mission_stop_id uuid;
  v_mission_id uuid;
  v_legacy_link_result jsonb;
  v_legacy_link_blocked boolean := false;
  v_legacy_retry_blocked boolean := false;
  v_legacy_linked_cafe_id uuid;
  v_mission_stop_id uuid;
  v_expected_due timestamptz := ((v_date + 2)::timestamp + time '10:00') at time zone 'Asia/Tehran';
begin
  -- The RPC must reject a missing boundary even when a client bypasses the UI.
  begin
    perform public.taj_crm_daily_form_commit(
      '00000000-0000-4000-8000-000000000972',
      '00000000-0000-4000-8000-000000000980',
      v_date,
      '00000000-0000-4000-8000-000000000973',
      jsonb_build_object(
        'name','CI Daily Form Territory',
        'north_boundary','N','south_boundary','S','east_boundary','E'
      ),
      jsonb_build_array('{}'::jsonb),
      true
    );
  exception when others then
    if sqlerrm='DAILY_FORM_TERRITORY_REQUIRED' then
      v_invalid_territory_blocked := true;
    else
      raise;
    end if;
  end;
  if not v_invalid_territory_blocked then
    raise exception 'DAILY_FORM_MISSING_WEST_BOUNDARY_WAS_NOT_BLOCKED';
  end if;

  v_result := public.taj_crm_daily_form_commit(
    '00000000-0000-4000-8000-000000000972',
    v_form_id,
    v_date,
    '00000000-0000-4000-8000-000000000973',
    jsonb_build_object(
      'name','CI Daily Form Territory',
      'north_boundary','N','south_boundary','S','east_boundary','E','west_boundary','W'
    ),
    jsonb_build_array(
      jsonb_build_object(
        'operation_id','00000000-0000-4000-8000-000000000976',
        'cafe_id','00000000-0000-4000-8000-000000000974',
        'create_profile',false,
        'cafe',jsonb_build_object('name','CI Existing Daily Form Cafe','city','تهران'),
        'contact',null,'contact_id',null,
        'followup',null,
        'events','[]'::jsonb,
        'visit',jsonb_build_object(
          'visit_type','existing','report_text','CI daily form existing customer visit.',
          'follow_up_at',v_expected_due,
          'cooperation_status','active','cafe_grade','A','conversion_probability','near_purchase'
        )
      ),
      jsonb_build_object(
        'operation_id','00000000-0000-4000-8000-000000000977',
        'cafe_id',null,
        'create_profile',true,
        'cafe',jsonb_build_object(
          'name','Blue Parrot Espresso Bar',
          'address','CI test address',
          'phone','09120000000',
          'monthly_consumption_kg','12',
          'current_supplier','CI supplier',
          'needs_summary','Espresso',
          'neighborhood','CI Daily Form Territory',
          'city','تهران'
        ),
        'contact',jsonb_build_object(
          'full_name','CI Manager',
          'phone','09120000001',
          'role_title','مدیر / مخاطب',
          'contact_role','manager',
          'is_decision_maker',false
        ),
        'contact_id',null,'followup',null,'events','[]'::jsonb,
        'visit',jsonb_build_object(
          'visit_type','new','report_text','CI daily form new customer visit.',
          'cooperation_status','negotiation','cafe_grade','B','conversion_probability','low_interest'
        )
      ),
      jsonb_build_object(
        'operation_id','00000000-0000-4000-8000-000000000981',
        'cafe_id',null,
        'create_profile',false,
        'cafe',jsonb_build_object(
          'name','CI Standalone Followup Cafe',
          'address','CI standalone address',
          'phone','09120000002',
          'monthly_consumption_kg','',
          'current_supplier','',
          'needs_summary','Espresso',
          'neighborhood','CI Daily Form Territory',
          'city','تهران'
        ),
        'contact',jsonb_build_object(
          'full_name','CI Standalone Manager',
          'phone','09120000003',
          'role_title','مدیر / مخاطب',
          'contact_role','manager',
          'is_decision_maker',false
        ),
        'contact_id',null,'followup',jsonb_build_object('details','CI standalone next visit detail'),'events','[]'::jsonb,
        'visit',jsonb_build_object(
          'visit_type','new','report_text','CI standalone visit with next appointment.',
          'follow_up_at',v_expected_due,
          'cooperation_status','negotiation','cafe_grade','B','conversion_probability','unknown'
        )
      )
    ),
    true
  );

  if v_result->>'saved' <> 'true'
     or v_result->>'row_count' <> '3'
     or jsonb_array_length(v_result->'rows') <> 3 then
    raise exception 'TAJ_DAILY_FORM_COMMIT_INVALID: %',v_result;
  end if;

  v_existing_report_id := (v_result#>>'{rows,0,visit_report_id}')::uuid;
  v_new_report_id := (v_result#>>'{rows,1,visit_report_id}')::uuid;
  v_mission_id := nullif(v_result#>>'{rows,0,mission_id}','')::uuid;
  v_mission_stop_id := nullif(v_result#>>'{rows,0,mission_stop_id}','')::uuid;
  v_standalone_report_id := (v_result#>>'{rows,2,visit_report_id}')::uuid;
  v_standalone_mission_id := nullif(v_result#>>'{rows,2,mission_id}','')::uuid;
  v_standalone_mission_stop_id := nullif(v_result#>>'{rows,2,mission_stop_id}','')::uuid;
  if v_mission_id is null then raise exception 'TAJ_DAILY_FORM_NEXT_VISIT_DID_NOT_CREATE_MISSION'; end if;
  if v_standalone_mission_id is null or v_standalone_mission_stop_id is null then
    raise exception 'TAJ_DAILY_FORM_STANDALONE_FOLLOWUP_DID_NOT_CREATE_MISSION_STOP';
  end if;
  if v_mission_stop_id is null then raise exception 'TAJ_DAILY_FORM_FOLLOWUP_MISSION_STOP_NOT_SAVED'; end if;

  if not exists (
    select 1 from public.daily_missions
    where id=v_mission_id
      and organization_id='00000000-0000-4000-8000-000000000972'
      and mission_date=v_date+2
      and territory_id='00000000-0000-4000-8000-000000000973'
  ) then raise exception 'TAJ_DAILY_FORM_FOLLOWUP_MISSION_NOT_SAVED'; end if;

  if not exists (
    select 1 from public.mission_stops
    where id=v_mission_stop_id
      and mission_id=v_mission_id
      and cafe_id='00000000-0000-4000-8000-000000000974'
      and organization_id='00000000-0000-4000-8000-000000000972'
      and stop_type='existing'
      and status='pending'
  ) then raise exception 'TAJ_DAILY_FORM_FOLLOWUP_MISSION_STOP_NOT_SAVED'; end if;

  if not exists (
    select 1 from public.operational_missions
    where organization_id='00000000-0000-4000-8000-000000000972'
      and source_record_type='daily_missions'
      and source_record_id=v_mission_id
      and source_module='taj'
      and source_submodule='taj.missions'
  ) then raise exception 'TAJ_DAILY_FORM_CENTRAL_MISSION_NOT_SYNCED'; end if;

  if not exists (
    select 1 from public.visit_reports
    where id=v_existing_report_id
      and mission_id=v_mission_id
      and mission_stop_id=v_mission_stop_id
  ) then raise exception 'TAJ_DAILY_FORM_REPORT_MISSION_LINK_NOT_SAVED'; end if;

  if exists (
    select 1 from public.customer_followups
    where visit_report_id=v_existing_report_id
  ) then raise exception 'TAJ_DAILY_FORM_CREATED_DUPLICATE_CUSTOMER_FOLLOWUP'; end if;

  if not exists (
    select 1 from public.visit_reports
    where id=v_existing_report_id
      and cafe_id='00000000-0000-4000-8000-000000000974'
      and visit_date=v_date
      and status='final'
  ) then raise exception 'TAJ_DAILY_FORM_EXISTING_ROW_NOT_SAVED'; end if;

  if not exists (
    select 1 from public.visit_reports
    where id=v_new_report_id
      and visit_date=v_date
      and status='final'
  ) then raise exception 'TAJ_DAILY_FORM_NEW_ROW_NOT_SAVED'; end if;

  if not exists (
    select 1 from public.visit_reports
    where id=v_standalone_report_id
      and cafe_id is null
      and visit_date=v_date
      and status='final'
      and mission_id=v_standalone_mission_id
      and mission_stop_id=v_standalone_mission_stop_id
  ) then raise exception 'TAJ_DAILY_FORM_STANDALONE_REPORT_MISSION_LINK_NOT_SAVED'; end if;

  if not exists (
    select 1 from public.mission_stops
    where id=v_standalone_mission_stop_id
      and mission_id=v_standalone_mission_id
      and cafe_id is null
      and organization_id='00000000-0000-4000-8000-000000000972'
      and status='pending'
      and notes='CI standalone next visit detail'
  ) then raise exception 'TAJ_DAILY_FORM_STANDALONE_MISSION_STOP_NOT_SAVED'; end if;

  if exists (
    select 1 from public.cafes
    where organization_id='00000000-0000-4000-8000-000000000972'
      and name='CI Standalone Followup Cafe'
  ) or exists (
    select 1 from public.customer_contacts
    where organization_id='00000000-0000-4000-8000-000000000972'
      and full_name='CI Standalone Manager'
  ) then raise exception 'TAJ_DAILY_FORM_STANDALONE_FOLLOWUP_CREATED_PROFILE'; end if;

  if exists (
    select 1 from public.customer_followups
    where visit_report_id=v_standalone_report_id
  ) then raise exception 'TAJ_DAILY_FORM_STANDALONE_CREATED_ORPHAN_FOLLOWUP'; end if;

  if not exists (
    select 1 from public.visit_reports
    where id=v_existing_report_id and conversion_probability='near_purchase'
  ) then raise exception 'TAJ_DAILY_FORM_EXISTING_CONVERSION_PROBABILITY_NOT_SAVED'; end if;

  if not exists (
    select 1 from public.visit_reports
    where id=v_new_report_id and conversion_probability='low_interest'
  ) then raise exception 'TAJ_DAILY_FORM_NEW_CONVERSION_PROBABILITY_NOT_SAVED'; end if;

  if not exists (
    select 1 from public.visit_reports
    where id=v_new_report_id
      and mobile_phone_snapshot='09120000000'
      and landline_phone_snapshot='09120000001'
  ) then raise exception 'TAJ_DAILY_FORM_MOBILE_AND_LANDLINE_NOT_SAVED'; end if;

  if not exists (
    select 1 from public.cafes
    where organization_id='00000000-0000-4000-8000-000000000972'
      and name='Blue Parrot Espresso Bar'
  ) then raise exception 'TAJ_DAILY_FORM_NEW_PROFILE_NOT_CREATED'; end if;

  if not exists (
    select 1
    from public.visit_reports vr
    join public.cafes c on c.id=vr.cafe_id
    where vr.id=v_new_report_id
      and c.organization_id='00000000-0000-4000-8000-000000000972'
      and c.name='Blue Parrot Espresso Bar'
  ) then raise exception 'TAJ_DAILY_FORM_NEW_REPORT_NOT_LINKED_TO_NEW_PROFILE_ID'; end if;

  if (select count(*) from public.cafes
      where organization_id='00000000-0000-4000-8000-000000000972'
        and name='Blue Parrot Espresso Bar') <> 1 then
    raise exception 'TAJ_DAILY_FORM_NEW_PROFILE_CREATED_MORE_THAN_ONCE';
  end if;

  if (select count(*) from public.cafes
      where id='00000000-0000-4000-8000-000000000974'
        and organization_id='00000000-0000-4000-8000-000000000972') <> 1 then
    raise exception 'TAJ_DAILY_FORM_EXISTING_PROFILE_IDENTITY_NOT_UNIQUE';
  end if;

  if not exists (
    select 1 from public.operation_events
    where organization_id='00000000-0000-4000-8000-000000000972'
      and actor_id='00000000-0000-4000-8000-000000000971'
      and entity_table='taj_crm_daily_forms'
      and entity_id=v_form_id
      and event_type='taj_crm_daily_form_finalized'
      and payload->>'row_count'='3'
  ) then raise exception 'TAJ_DAILY_FORM_HEADER_NOT_SAVED'; end if;

  v_retry := public.taj_crm_daily_form_commit(
    '00000000-0000-4000-8000-000000000972',
    v_form_id,
    v_date,
    '00000000-0000-4000-8000-000000000973',
    jsonb_build_object(
      'name','CI Daily Form Territory',
      'north_boundary','N','south_boundary','S','east_boundary','E','west_boundary','W'
    ),
    jsonb_build_array(jsonb_build_object('operation_id','00000000-0000-4000-8000-000000000976')),
    true
  );
  if v_retry->>'idempotent_replay' <> 'true'
     or v_retry->>'row_count' <> '3' then
    raise exception 'TAJ_DAILY_FORM_IDEMPOTENT_REPLAY_INVALID: %',v_retry;
  end if;

  begin
    perform public.taj_crm_daily_form_commit(
      '00000000-0000-4000-8000-000000000972',
      '00000000-0000-4000-8000-000000000978',
      v_date,
      '00000000-0000-4000-8000-000000000973',
      jsonb_build_object(
        'name','CI Daily Form Territory',
        'north_boundary','N','south_boundary','S','east_boundary','E','west_boundary','W'
      ),
      jsonb_build_array(jsonb_build_object('operation_id','00000000-0000-4000-8000-000000000979')),
      true
    );
  exception when others then
    if sqlerrm='DAILY_FORM_ALREADY_FINAL' then v_blocked := true; else raise; end if;
  end;
  if not v_blocked then raise exception 'SECOND_DAILY_FORM_WAS_NOT_BLOCKED'; end if;

  if (select count(*) from public.visit_reports
      where organization_id='00000000-0000-4000-8000-000000000972'
        and visit_date=v_date
        and id <> '00000000-0000-4000-8000-000000000983') <> 3 then
    raise exception 'TAJ_DAILY_FORM_DUPLICATED_VISIT_ROWS';
  end if;
  -- Legacy final visit reports can only be linked by a manager after explicit confirmation.
  perform set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000982',true);
  perform set_config(
    'request.jwt.claims',
    '{"sub":"00000000-0000-4000-8000-000000000982","role":"authenticated","app_metadata":{"dashboard_role":"owner"}}',
    true
  );
  begin
    perform public.taj_crm_link_unassigned_visit_history(
      '00000000-0000-4000-8000-000000000972',
      '00000000-0000-4000-8000-000000000974',
      ARRAY['00000000-0000-4000-8000-000000000983']::uuid[],
      false
    );
  exception when others then
    if sqlerrm='LEGACY_HISTORY_LINK_CONFIRMATION_REQUIRED' then
      v_legacy_link_blocked := true;
    else
      raise;
    end if;
  end;
  if not v_legacy_link_blocked then
    raise exception 'LEGACY_HISTORY_LINK_WITHOUT_CONFIRMATION_WAS_NOT_BLOCKED';
  end if;

  v_legacy_link_result := public.taj_crm_link_unassigned_visit_history(
    '00000000-0000-4000-8000-000000000972',
    '00000000-0000-4000-8000-000000000974',
    ARRAY['00000000-0000-4000-8000-000000000983']::uuid[],
    true
  );
  if not coalesce((v_legacy_link_result->>'saved')::boolean,false)
     or (v_legacy_link_result->>'linked_count')::integer <> 1 then
    raise exception 'LEGACY_HISTORY_LINK_RESULT_INVALID';
  end if;
  select cafe_id into v_legacy_linked_cafe_id
  from public.visit_reports
  where id='00000000-0000-4000-8000-000000000983'
    and organization_id='00000000-0000-4000-8000-000000000972';
  if v_legacy_linked_cafe_id <> '00000000-0000-4000-8000-000000000974'::uuid then
    raise exception 'LEGACY_HISTORY_REPORT_NOT_LINKED_TO_SELECTED_CAFE_ID';
  end if;
  begin
    perform public.taj_crm_link_unassigned_visit_history(
      '00000000-0000-4000-8000-000000000972',
      '00000000-0000-4000-8000-000000000974',
      ARRAY['00000000-0000-4000-8000-000000000983']::uuid[],
      true
    );
  exception when others then
    if sqlerrm='LEGACY_HISTORY_ROWS_NOT_UNLINKED_OR_NAME_MISMATCH' then
      v_legacy_retry_blocked := true;
    else
      raise;
    end if;
  end;
  if not v_legacy_retry_blocked then
    raise exception 'LEGACY_HISTORY_RELINK_WAS_NOT_BLOCKED';
  end if;

end;
$daily_form_check$;

rollback;
