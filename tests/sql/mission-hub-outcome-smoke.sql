-- Synthetic transaction-scoped tests for mission success/failure reporting.
-- Run only against the isolated Supabase database. All inserted rows are rolled back.
begin;

-- Prevent recurrence of relation-not-allowed failures in TAJ mission, action,
-- and notification workspaces. These are server-side module allowlists.
do $taj_source_allowlist_check$
declare
  v_missing text;
begin
  with expected(module_key, table_name) as (
    values
      ('taj.missions','operational_missions'),
      ('taj.missions','mission_requirements'),
      ('taj.missions','daily_missions'),
      ('taj.missions','mission_stops'),
      ('taj.missions','visit_reports'),
      ('taj.missions','cafes'),
      ('taj.missions','customer_contacts'),
      ('taj.missions','customer_followups'),
      ('taj.missions','operation_events'),
      ('taj.missions','notifications'),
      ('taj.missions','followup_notifications'),
      ('taj.actions','cafes'),
      ('taj.actions','customer_contacts'),
      ('taj.actions','customer_followups'),
      ('taj.actions','operational_missions'),
      ('taj.actions','mission_stops'),
      ('taj.actions','notifications'),
      ('taj.actions','followup_notifications'),
      ('taj.actions','operation_events')
  )
  select string_agg(e.module_key || ':' || e.table_name, ', ' order by e.module_key,e.table_name)
    into v_missing
  from expected e
  left join public.dashboard_workflows w
    on w.module_key=e.module_key and w.is_enabled
  where w.module_key is null
     or not (coalesce(w.source_tables,array[]::text[]) @> array[e.table_name]::text[]);

  if v_missing is not null then
    raise exception 'TAJ_MODULE_SOURCE_ALLOWLIST_INCOMPLETE: %',v_missing;
  end if;

  select string_agg(w.module_key, ', ' order by w.module_key)
    into v_missing
  from public.dashboard_workflows w
  where w.is_enabled
    and (w.module_key='taj' or w.module_key like 'taj.%')
    and not (coalesce(w.source_tables,array[]::text[]) @> array['notifications']::text[]);

  if v_missing is not null then
    raise exception 'TAJ_NOTIFICATION_SOURCE_ALLOWLIST_INCOMPLETE: %',v_missing;
  end if;
end;
$taj_source_allowlist_check$;

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  created_at, updated_at, raw_app_meta_data, raw_user_meta_data
) values (
  '00000000-0000-4000-8000-000000000951',
  'authenticated','authenticated','ci-mission-manager@example.invalid','',
  now(),now(),now(),'{}'::jsonb,'{}'::jsonb
);

insert into public.organizations (id,name,slug,status)
values (
  '00000000-0000-4000-8000-000000000952',
  'CI Mission Outcome Organization',
  'ci-mission-outcome-organization',
  'active'
);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  created_at, updated_at, raw_app_meta_data, raw_user_meta_data
) values (
  '00000000-0000-4000-8000-000000000956',
  'authenticated','authenticated','ci-mission-manager-role@example.invalid','',
  now(),now(),now(),'{}'::jsonb,'{}'::jsonb
);

insert into public.organization_members (organization_id,user_id,role,status)
values
(
  '00000000-0000-4000-8000-000000000952',
  '00000000-0000-4000-8000-000000000951',
  'admin',
  'active'
),
(
  '00000000-0000-4000-8000-000000000952',
  '00000000-0000-4000-8000-000000000956',
  'manager',
  'active'
);

alter table public.operational_missions disable trigger user;
insert into public.operational_missions (
  id,title,description,status,source_module,source_submodule,
  organization_id,assigned_to,deadline_at
) values
(
  '00000000-0000-4000-8000-000000000953',
  'CI mission success outcome',
  'Synthetic success report test',
  'planned','taj','taj.crm',
  '00000000-0000-4000-8000-000000000952',
  '00000000-0000-4000-8000-000000000951',
  now() - interval '1 minute'
),
(
  '00000000-0000-4000-8000-000000000954',
  'CI mission failure outcome',
  'Synthetic failure report test',
  'planned','taj','taj.crm',
  '00000000-0000-4000-8000-000000000952',
  '00000000-0000-4000-8000-000000000951',
  now() - interval '1 minute'
),
(
  '00000000-0000-4000-8000-000000000957',
  'CI manager-role mission success outcome',
  'Synthetic manager-role report test',
  'planned','taj','taj.crm',
  '00000000-0000-4000-8000-000000000952',
  '00000000-0000-4000-8000-000000000956',
  now() - interval '1 minute'
),
(
  '00000000-0000-4000-8000-000000000955',
  'CI legacy ALFA mission success outcome',
  'Synthetic legacy SECURITY INVOKER RPC test',
  'planned','alfa','alfa.analytics',
  '00000000-0000-4000-8000-000000000952',
  '00000000-0000-4000-8000-000000000951',
  now() - interval '1 minute'
);
alter table public.operational_missions enable trigger user;

set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000951',true);
select set_config(
  'request.jwt.claims',
  '{"sub":"00000000-0000-4000-8000-000000000951","role":"authenticated","app_metadata":{"dashboard_role":"owner"}}',
  true
);

do $mission_outcome_check$
declare
  v_success jsonb;
  v_failure jsonb;
  v_legacy jsonb;
begin
  v_success := public.mission_hub_record_outcome(
    '00000000-0000-4000-8000-000000000953',
    'success',
    'CI success: customer visit completed and sample reviewed.',
    true
  );
  if v_success->>'status' <> 'completed'
     or v_success->>'completion_outcome' <> 'success'
     or coalesce((v_success->>'event_id')::uuid, null) is null then
    raise exception 'MISSION_SUCCESS_OUTCOME_RPC_INVALID: %', v_success;
  end if;

  v_failure := public.mission_hub_record_outcome(
    '00000000-0000-4000-8000-000000000954',
    'failure',
    'CI failure: manager absent; reschedule and call before returning.',
    true
  );
  if v_failure->>'status' <> 'needs_followup'
     or v_failure->>'completion_outcome' <> 'failure'
     or coalesce((v_failure->>'event_id')::uuid, null) is null then
    raise exception 'MISSION_FAILURE_OUTCOME_RPC_INVALID: %', v_failure;
  end if;

  v_legacy := public.mission_hub_complete_with_report(
    '00000000-0000-4000-8000-000000000955',
    'CI legacy success: mission report saved through SECURITY INVOKER RPC.',
    true
  );
  if v_legacy->>'saved' <> 'true'
     or v_legacy->>'status' <> 'completed'
     or coalesce((v_legacy->>'event_id')::uuid, null) is null then
    raise exception 'LEGACY_MISSION_COMPLETION_RPC_INVALID: %', v_legacy;
  end if;

  if not exists (
    select 1 from public.operational_missions
    where id='00000000-0000-4000-8000-000000000953'
      and status='completed'
      and completion_outcome='success'
      and result_text like 'CI success:%'
  ) then raise exception 'MISSION_SUCCESS_STATE_NOT_PERSISTED'; end if;

  if not exists (
    select 1 from public.operational_missions
    where id='00000000-0000-4000-8000-000000000954'
      and status='needs_followup'
      and completion_outcome='failure'
      and remaining_items like 'CI failure:%'
  ) then raise exception 'MISSION_FAILURE_STATE_NOT_PERSISTED'; end if;

  if not exists (
    select 1 from public.operational_missions
    where id='00000000-0000-4000-8000-000000000955'
      and status='completed'
      and completion_outcome='success'
      and result_text like 'CI legacy success:%'
  ) then raise exception 'LEGACY_MISSION_SUCCESS_STATE_NOT_PERSISTED'; end if;

  perform set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000956',true);
  perform set_config(
    'request.jwt.claims',
    '{"sub":"00000000-0000-4000-8000-000000000956","role":"authenticated","app_metadata":{}}',
    true
  );
  v_legacy := public.mission_hub_record_outcome(
    '00000000-0000-4000-8000-000000000957',
    'success',
    'CI manager role: mission report saved within the assigned organization.',
    true
  );
  if v_legacy->>'status' <> 'completed'
     or v_legacy->>'completion_outcome' <> 'success' then
    raise exception 'MISSION_MANAGER_ROLE_RPC_INVALID: %', v_legacy;
  end if;

  if (select count(*) from public.operation_events
      where operation_id in (
        '00000000-0000-4000-8000-000000000953',
        '00000000-0000-4000-8000-000000000954',
        '00000000-0000-4000-8000-000000000955',
        '00000000-0000-4000-8000-000000000957'
      )
      and event_type in ('mission_completion_report','mission_non_execution_report')) <> 4 then
    raise exception 'MISSION_OUTCOME_AUDIT_EVENTS_MISSING';
  end if;

  if (select count(*) from public.notifications
      where record_id in (
        '00000000-0000-4000-8000-000000000953',
        '00000000-0000-4000-8000-000000000954'
      )
      and notification_type in ('success','reminder')) <> 2 then
    raise exception 'MISSION_OUTCOME_NOTIFICATIONS_MISSING';
  end if;
end;
$mission_outcome_check$;

rollback;
