-- Local-only RLS smoke test. All records use synthetic IDs and are rolled back.
BEGIN;

ALTER TABLE auth.users DISABLE TRIGGER USER;
INSERT INTO auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  created_at, updated_at, raw_app_meta_data, raw_user_meta_data
) VALUES
  ('00000000-0000-0000-0000-000000000101','authenticated','authenticated','qa-owner@example.invalid','',now(),now(),now(),'{}'::jsonb,'{}'::jsonb),
  ('00000000-0000-0000-0000-000000000102','authenticated','authenticated','qa-taj-operator@example.invalid','',now(),now(),now(),'{"dashboard_role":"taj_operator"}'::jsonb,'{}'::jsonb);
ALTER TABLE auth.users ENABLE TRIGGER USER;

INSERT INTO public.organizations (id,name,slug,status)
VALUES ('00000000-0000-0000-0000-000000000201','RLS QA Organization','alfa-rls-qa','active');

ALTER TABLE public.growth_learning_missions DISABLE TRIGGER USER;
INSERT INTO public.growth_learning_missions (
  id, organization_id, user_id, title, skill, current_level,
  expected_result, starts_on, duration_days, status, created_by, updated_by
) VALUES (
  '00000000-0000-0000-0000-000000000301',
  '00000000-0000-0000-0000-000000000201',
  '00000000-0000-0000-0000-000000000101',
  'Synthetic RLS mission','qa-isolation','beginner',
  'Owner can read; TAJ operator cannot',CURRENT_DATE,7,'active',
  '00000000-0000-0000-0000-000000000101',
  '00000000-0000-0000-0000-000000000101'
);
ALTER TABLE public.growth_learning_missions ENABLE TRIGGER USER;

INSERT INTO public.growth_learning_mission_steps (
  id, mission_id, organization_id, user_id, step_order,
  title, expected_result, created_by, updated_by
) VALUES (
  '00000000-0000-0000-0000-000000000401',
  '00000000-0000-0000-0000-000000000301',
  '00000000-0000-0000-0000-000000000201',
  '00000000-0000-0000-0000-000000000101',
  1,'Synthetic RLS step','Owner-only step',
  '00000000-0000-0000-0000-000000000101',
  '00000000-0000-0000-0000-000000000101'
);

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000101',true);
SELECT set_config('request.jwt.claims','{"sub":"00000000-0000-0000-0000-000000000101","role":"authenticated","app_metadata":{}}',true);
DO $owner_check$
DECLARE mission_count integer; step_count integer; progress_count integer;
BEGIN
  SELECT count(*) INTO mission_count FROM public.growth_learning_missions WHERE id='00000000-0000-0000-0000-000000000301';
  SELECT count(*) INTO step_count FROM public.growth_learning_mission_steps WHERE id='00000000-0000-0000-0000-000000000401';
  SELECT count(*) INTO progress_count FROM public.growth_learning_mission_progress WHERE id='00000000-0000-0000-0000-000000000301';
  IF mission_count <> 1 OR step_count <> 1 OR progress_count <> 1 THEN
    RAISE EXCEPTION 'Owner RLS smoke test failed: missions %, steps %, progress %', mission_count, step_count, progress_count;
  END IF;
END;
$owner_check$;

SELECT set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000102',true);
SELECT set_config('request.jwt.claims','{"sub":"00000000-0000-0000-0000-000000000102","role":"authenticated","app_metadata":{"dashboard_role":"taj_operator"}}',true);
DO $taj_check$
DECLARE mission_count integer; step_count integer; progress_count integer; insert_denied boolean := false;
BEGIN
  SELECT count(*) INTO mission_count FROM public.growth_learning_missions WHERE id='00000000-0000-0000-0000-000000000301';
  SELECT count(*) INTO step_count FROM public.growth_learning_mission_steps WHERE id='00000000-0000-0000-0000-000000000401';
  SELECT count(*) INTO progress_count FROM public.growth_learning_mission_progress WHERE id='00000000-0000-0000-0000-000000000301';
  IF mission_count <> 0 OR step_count <> 0 OR progress_count <> 0 THEN
    RAISE EXCEPTION 'TAJ operator can read Growth data: missions %, steps %, progress %', mission_count, step_count, progress_count;
  END IF;
  BEGIN
    INSERT INTO public.growth_learning_missions (
      organization_id,user_id,title,skill,current_level,expected_result,
      starts_on,duration_days,status,created_by,updated_by
    ) VALUES (
      '00000000-0000-0000-0000-000000000201',
      '00000000-0000-0000-0000-000000000102',
      'Forbidden synthetic mission','qa-isolation','beginner','must be denied',
      CURRENT_DATE,7,'active',
      '00000000-0000-0000-0000-000000000102',
      '00000000-0000-0000-0000-000000000102'
    );
  EXCEPTION WHEN insufficient_privilege THEN
    insert_denied := true;
  END;
  IF NOT insert_denied THEN
    RAISE EXCEPTION 'TAJ operator unexpectedly inserted a Growth mission';
  END IF;
END;
$taj_check$;

ROLLBACK;
