-- Synthetic, transaction-scoped RLS test data. This file is run only in isolated CI.
-- Every inserted row is rolled back; no production data is read or changed.
begin;

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at
) values (
  '00000000-0000-4000-8000-000000000002',
  'authenticated','authenticated','ci-taj-operator@example.invalid','',
  now(),'{"provider":"email","providers":["email"]}'::jsonb,'{}'::jsonb,now(),now()
);

insert into public.organizations (id,name,slug,status)
values ('00000000-0000-4000-8000-000000000001','CI scope test','ci-taj-operator-scope','active');

insert into public.organization_members (organization_id,user_id,role,status)
values ('00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002','member','active');

insert into public.alfa_accounts (id,organization_id,account_name)
values ('00000000-0000-4000-8000-000000000010','00000000-0000-4000-8000-000000000001','CI ALFA account');

insert into public.growth_goals (id,organization_id,user_id,title,area)
values ('00000000-0000-4000-8000-000000000011','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002','CI GROWTH goal','ci');

insert into public.operational_missions (id,title,status,source_module,organization_id,assigned_to)
values
 ('00000000-0000-4000-8000-000000000020','CI ALFA mission','planned','alfa','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002'),
 ('00000000-0000-4000-8000-000000000021','CI TAJ mission','planned','taj','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002');

insert into public.notifications (source_module,record_type,record_id,title,organization_id,recipient_id)
values
 ('alfa','ci_test_alfa','00000000-0000-4000-8000-000000000002','CI ALFA notification','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002'),
 ('taj','ci_test_taj','00000000-0000-4000-8000-000000000002','CI TAJ notification','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002'),
 ('alfa','operational_mission','00000000-0000-4000-8000-000000000020','CI ALFA mission notification','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002'),
 ('taj','operational_mission','00000000-0000-4000-8000-000000000021','CI TAJ mission notification','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002');

insert into public.generated_documents (record_type,record_id,file_name,organization_id,created_by,report_payload)
values
 ('growth_day','00000000-0000-4000-8000-000000000002','ci-growth-day.pdf','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002','{}'::jsonb),
 ('visit_report','00000000-0000-4000-8000-000000000002','ci-taj-visit.pdf','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002','{}'::jsonb),
 ('section_report','00000000-0000-4000-8000-000000000002','ci-alfa-section.pdf','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002','{"module":"alfa.accounts"}'::jsonb),
 ('section_report','00000000-0000-4000-8000-000000000002','ci-taj-section.pdf','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002','{"module":"taj.crm"}'::jsonb),
 ('operational_mission','00000000-0000-4000-8000-000000000020','ci-alfa-mission.pdf','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002','{}'::jsonb),
 ('operational_mission','00000000-0000-4000-8000-000000000021','ci-taj-mission.pdf','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002','{}'::jsonb);

set local role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000002',true);
select set_config(
  'request.jwt.claims',
  '{"sub":"00000000-0000-4000-8000-000000000002","role":"authenticated","app_metadata":{"dashboard_role":"taj_operator"}}',
  true
);

do $test$
declare
  v_count integer;
begin
  if (select count(*) from public.alfa_accounts where id='00000000-0000-4000-8000-000000000010') <> 0 then
    raise exception 'TAJ operator can read an ALFA account';
  end if;
  if (select count(*) from public.growth_goals where id='00000000-0000-4000-8000-000000000011') <> 0 then
    raise exception 'TAJ operator can read a GROWTH goal';
  end if;
  if (select count(*) from public.operational_missions where id='00000000-0000-4000-8000-000000000020') <> 0 then
    raise exception 'TAJ operator can read an ALFA operational mission';
  end if;
  if (select count(*) from public.operational_missions where id='00000000-0000-4000-8000-000000000021') <> 1 then
    raise exception 'TAJ operator cannot read a TAJ operational mission';
  end if;

  if (select count(*) from public.notifications where record_type='ci_test_alfa') <> 0 then
    raise exception 'TAJ operator can read an ALFA notification';
  end if;
  if (select count(*) from public.notifications where record_type='ci_test_taj') <> 1 then
    raise exception 'TAJ operator cannot read a TAJ notification';
  end if;
  if (select count(*) from public.notifications where record_type='operational_mission' and record_id='00000000-0000-4000-8000-000000000020') <> 0 then
    raise exception 'TAJ operator can read an ALFA mission notification';
  end if;
  if (select count(*) from public.notifications where record_type='operational_mission' and record_id='00000000-0000-4000-8000-000000000021') <> 1 then
    raise exception 'TAJ operator cannot read a TAJ mission notification';
  end if;

  if (select count(*) from public.generated_documents where file_name='ci-growth-day.pdf') <> 0 then
    raise exception 'TAJ operator can read a GROWTH PDF';
  end if;
  if (select count(*) from public.generated_documents where file_name='ci-taj-visit.pdf') <> 1 then
    raise exception 'TAJ operator cannot read a TAJ visit PDF';
  end if;
  if (select count(*) from public.generated_documents where file_name='ci-alfa-section.pdf') <> 0 then
    raise exception 'TAJ operator can read an ALFA section report';
  end if;
  if (select count(*) from public.generated_documents where file_name='ci-taj-section.pdf') <> 1 then
    raise exception 'TAJ operator cannot read a TAJ section report';
  end if;
  if (select count(*) from public.generated_documents where file_name='ci-alfa-mission.pdf') <> 0 then
    raise exception 'TAJ operator can read an ALFA mission PDF';
  end if;
  if (select count(*) from public.generated_documents where file_name='ci-taj-mission.pdf') <> 1 then
    raise exception 'TAJ operator cannot read a TAJ mission PDF';
  end if;

  if exists (
    select 1
    from pg_class c
    join pg_namespace n on n.oid=c.relnamespace
    where n.nspname='public' and c.relkind='r'
      and (c.relname like 'alfa_%' or c.relname like 'growth_%')
      and not exists (
        select 1 from pg_policies p
        where p.schemaname='public'
          and p.tablename=c.relname
          and p.policyname='taj_operator_scope_guard'
          and p.permissive='RESTRICTIVE'
      )
  ) then
    raise exception 'An ALFA/GROWTH table is missing its restrictive TAJ operator guard';
  end if;

  begin
    insert into public.notifications(source_module,record_type,title,organization_id,recipient_id)
    values('alfa','ci_test_blocked','CI blocked ALFA insert','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002');
    raise exception 'TAJ operator inserted an ALFA notification';
  exception when insufficient_privilege then
    null;
  end;

  begin
    insert into public.notifications(source_module,record_type,title,organization_id,recipient_id)
    values('taj','ci_test_allowed','CI allowed TAJ insert','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002');
    raise exception 'TAJ operator inserted a notification directly';
  exception when insufficient_privilege then
    null;
  end;

  begin
    insert into public.generated_documents(record_type,record_id,file_name,organization_id,created_by)
    values('growth_day','00000000-0000-4000-8000-000000000002','ci-blocked-growth-insert.pdf','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002');
    raise exception 'TAJ operator inserted a GROWTH PDF';
  exception when insufficient_privilege then
    null;
  end;

  begin
    insert into public.generated_documents(record_type,record_id,file_name,organization_id,created_by)
    values('visit_report','00000000-0000-4000-8000-000000000002','ci-blocked-direct-taj-insert.pdf','00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002');
    raise exception 'TAJ operator inserted a generated document directly instead of using the approved CRM RPC';
  exception when insufficient_privilege then
    null;
  end;
end
$test$;

reset role;
rollback;
