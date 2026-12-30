-- Synthetic transaction-scoped tests for TAJ customer follow-up success/failure reporting.
-- Run only against the isolated Supabase database. All inserted rows are rolled back.
begin;

insert into auth.users (
  id,aud,role,email,encrypted_password,email_confirmed_at,
  created_at,updated_at,raw_app_meta_data,raw_user_meta_data
) values (
  '00000000-0000-4000-8000-000000000961',
  'authenticated','authenticated','ci-taj-followup@example.invalid','',
  now(),now(),now(),'{}'::jsonb,'{}'::jsonb
);

insert into public.organizations (id,name,slug,status)
values (
  '00000000-0000-4000-8000-000000000962',
  'CI TAJ Follow-up Organization',
  'ci-taj-followup-organization',
  'active'
);

insert into auth.users (
  id,aud,role,email,encrypted_password,email_confirmed_at,
  created_at,updated_at,raw_app_meta_data,raw_user_meta_data
) values (
  '00000000-0000-4000-8000-000000000968',
  'authenticated','authenticated','ci-taj-followup-manager@example.invalid','',
  now(),now(),now(),'{}'::jsonb,'{}'::jsonb
);

insert into public.organization_members (organization_id,user_id,role,status)
values
(
  '00000000-0000-4000-8000-000000000962',
  '00000000-0000-4000-8000-000000000961',
  'member','active'
),
(
  '00000000-0000-4000-8000-000000000962',
  '00000000-0000-4000-8000-000000000968',
  'manager','active'
);

insert into public.territories (id,name,organization_id)
values (
  '00000000-0000-4000-8000-000000000963',
  'CI Follow-up Territory',
  '00000000-0000-4000-8000-000000000962'
);

insert into public.cafes (id,name,territory_id,organization_id)
values (
  '00000000-0000-4000-8000-000000000964',
  'CI Follow-up Cafe',
  '00000000-0000-4000-8000-000000000963',
  '00000000-0000-4000-8000-000000000962'
);

do $constraint_debug$
declare v_definition text;
begin
  select pg_catalog.pg_get_constraintdef(oid) into v_definition
  from pg_catalog.pg_constraint
  where conrelid = 'public.customer_followups'::regclass
    and conname = 'customer_followups_status_check';
  raise notice 'CUSTOMER_FOLLOWUPS_STATUS_CONSTRAINT=%',v_definition;
end;
$constraint_debug$;

insert into public.customer_followups (
  id,cafe_id,due_at,title,details,status,organization_id,created_by,updated_by
) values
(
  '00000000-0000-4000-8000-000000000965',
  '00000000-0000-4000-8000-000000000964',
  now() - interval '1 minute',
  'CI follow-up success','Original follow-up details','open',
  '00000000-0000-4000-8000-000000000962',
  '00000000-0000-4000-8000-000000000961',
  '00000000-0000-4000-8000-000000000961'
),
(
  '00000000-0000-4000-8000-000000000966',
  '00000000-0000-4000-8000-000000000964',
  now() - interval '1 minute',
  'CI follow-up failure','Original follow-up details','open',
  '00000000-0000-4000-8000-000000000962',
  '00000000-0000-4000-8000-000000000961',
  '00000000-0000-4000-8000-000000000961'
),
(
  '00000000-0000-4000-8000-000000000967',
  '00000000-0000-4000-8000-000000000964',
  now() + interval '1 day',
  'CI follow-up future','Future follow-up details','open',
  '00000000-0000-4000-8000-000000000962',
  '00000000-0000-4000-8000-000000000961',
  '00000000-0000-4000-8000-000000000961'
),
(
  '00000000-0000-4000-8000-000000000969',
  '00000000-0000-4000-8000-000000000964',
  now() - interval '1 minute',
  'CI manager follow-up','Manager follow-up details','open',
  '00000000-0000-4000-8000-000000000962',
  '00000000-0000-4000-8000-000000000968',
  '00000000-0000-4000-8000-000000000968'
);

set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000961',true);
select set_config(
  'request.jwt.claims',
  '{"sub":"00000000-0000-4000-8000-000000000961","role":"authenticated","app_metadata":{"dashboard_role":"taj_operator"}}',
  true
);

do $followup_outcome_check$
declare
  v_success jsonb;
  v_failure jsonb;
  v_future_denied boolean := false;
begin
  v_success := public.taj_crm_record_followup_outcome(
    '00000000-0000-4000-8000-000000000965',
    'success',
    'CI success: customer answered and requested the current price list.',
    true
  );
  if v_success->>'status' <> 'done' or v_success->>'outcome' <> 'success' then
    raise exception 'TAJ_FOLLOWUP_SUCCESS_RPC_INVALID: %',v_success;
  end if;

  v_failure := public.taj_crm_record_followup_outcome(
    '00000000-0000-4000-8000-000000000966',
    'failure',
    'CI failure: manager absent; return after calling ahead.',
    true
  );
  if v_failure->>'status' <> 'open' or v_failure->>'outcome' <> 'failure' then
    raise exception 'TAJ_FOLLOWUP_FAILURE_RPC_INVALID: %',v_failure;
  end if;

  begin
    perform public.taj_crm_record_followup_outcome(
      '00000000-0000-4000-8000-000000000967',
      'success',
      'This future follow-up must be rejected.',
      true
    );
  exception when others then
    if sqlerrm = 'FOLLOWUP_NOT_DUE_YET' then
      v_future_denied := true;
    else
      raise;
    end if;
  end;

  if not v_future_denied then raise exception 'FUTURE_FOLLOWUP_WAS_NOT_BLOCKED'; end if;

  if not exists (
    select 1 from public.customer_followups
    where id='00000000-0000-4000-8000-000000000965'
      and status='done'
      and details like '%CI success:%'
  ) then raise exception 'TAJ_FOLLOWUP_SUCCESS_STATE_NOT_PERSISTED'; end if;

  if not exists (
    select 1 from public.customer_followups
    where id='00000000-0000-4000-8000-000000000966'
      and status='open'
      and details like '%CI failure:%'
  ) then raise exception 'TAJ_FOLLOWUP_FAILURE_STATE_NOT_PERSISTED'; end if;

  perform set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000968',true);
  perform set_config(
    'request.jwt.claims',
    '{"sub":"00000000-0000-4000-8000-000000000968","role":"authenticated","app_metadata":{}}',
    true
  );
  v_success := public.taj_crm_record_followup_outcome(
    '00000000-0000-4000-8000-000000000969',
    'success',
    'CI manager: customer confirmed the next visit.',
    true
  );
  if v_success->>'status' <> 'done' or v_success->>'outcome' <> 'success' then
    raise exception 'TAJ_FOLLOWUP_MANAGER_RPC_INVALID: %',v_success;
  end if;

  if (select count(*) from public.operation_events
      where entity_table='customer_followups'
        and entity_id in (
          '00000000-0000-4000-8000-000000000965',
          '00000000-0000-4000-8000-000000000966',
          '00000000-0000-4000-8000-000000000969'
        )
        and event_type in ('customer_followup_completed','customer_followup_non_execution_report')) <> 3 then
    raise exception 'TAJ_FOLLOWUP_AUDIT_EVENTS_MISSING';
  end if;
end;
$followup_outcome_check$;

rollback;
