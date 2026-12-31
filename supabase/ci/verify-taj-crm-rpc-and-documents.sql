-- Synthetic, transaction-scoped tests for TAJ document visibility and the approved CRM write path.
-- Run only against the isolated Supabase database. All rows are rolled back.
BEGIN;

INSERT INTO auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  created_at, updated_at, raw_app_meta_data, raw_user_meta_data
) VALUES (
  '00000000-0000-4000-8000-000000000501',
  'authenticated','authenticated','ci-ta-operator-docs@example.invalid','',
  now(),now(),now(),'{}'::jsonb,'{}'::jsonb
);

INSERT INTO public.organizations (id,name,slug,status)
VALUES (
  '00000000-0000-4000-8000-000000000601',
  'CI TAJ document scope',
  'ci-taj-document-scope',
  'active'
);

INSERT INTO public.organization_members (organization_id,user_id,role,status)
VALUES (
  '00000000-0000-4000-8000-000000000601',
  '00000000-0000-4000-8000-000000000501',
  'member',
  'active'
);

INSERT INTO public.territories (id,name,organization_id)
VALUES (
  '00000000-0000-4000-8000-000000000801',
  'CI Existing Territory',
  '00000000-0000-4000-8000-000000000601'
);

INSERT INTO public.cafes (id,name,territory_id,organization_id)
VALUES (
  '00000000-0000-4000-8000-000000000802',
  'CI Existing Cafe',
  '00000000-0000-4000-8000-000000000801',
  '00000000-0000-4000-8000-000000000601'
);

INSERT INTO public.visit_reports (
  id,cafe_id,visit_type,cafe_name_snapshot,organization_id,status,created_by
) VALUES (
  '00000000-0000-4000-8000-000000000803',
  '00000000-0000-4000-8000-000000000802',
  'new','CI Existing Cafe',
  '00000000-0000-4000-8000-000000000601',
  'draft','00000000-0000-4000-8000-000000000501'
);

ALTER TABLE public.operational_missions DISABLE TRIGGER USER;
INSERT INTO public.operational_missions (id,title,status,source_module,organization_id,assigned_to)
VALUES
 (
  '00000000-0000-4000-8000-000000000701',
  'CI ALFA mission',
  'planned',
  'alfa',
  '00000000-0000-4000-8000-000000000601',
  '00000000-0000-4000-8000-000000000501'
 ),
 (
  '00000000-0000-4000-8000-000000000702',
  'CI TAJ mission',
  'planned',
  'taj',
  '00000000-0000-4000-8000-000000000601',
  '00000000-0000-4000-8000-000000000501'
 );
ALTER TABLE public.operational_missions ENABLE TRIGGER USER;

INSERT INTO public.notifications (source_module,record_type,record_id,title,organization_id,recipient_id)
VALUES
 (
  'alfa','ci_alfa_notification','00000000-0000-4000-8000-000000000501',
  'CI ALFA notification','00000000-0000-4000-8000-000000000601',
  '00000000-0000-4000-8000-000000000501'
 ),
 (
  'taj','ci_taj_notification','00000000-0000-4000-8000-000000000501',
  'CI TAJ notification','00000000-0000-4000-8000-000000000601',
  '00000000-0000-4000-8000-000000000501'
 );

INSERT INTO public.generated_documents (record_type,record_id,file_name,organization_id,created_by,report_payload)
VALUES
 (
  'growth_day','00000000-0000-4000-8000-000000000501','ci-growth-day.pdf',
  '00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','{}'::jsonb
 ),
 (
  'visit_report','00000000-0000-4000-8000-000000000501','ci-taj-visit.pdf',
  '00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','{}'::jsonb
 ),
 (
  'section_report','00000000-0000-4000-8000-000000000501','ci-alfa-section.pdf',
  '00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','{"module":"alfa.accounts"}'::jsonb
 ),
 (
  'section_report','00000000-0000-4000-8000-000000000501','ci-taj-section.pdf',
  '00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','{"module":"taj.crm"}'::jsonb
 ),
 (
  'section_report','00000000-0000-4000-8000-000000000501','ci-taj-root-section.pdf',
  '00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','{"module":"taj"}'::jsonb
 ),
 (
  'operational_mission','00000000-0000-4000-8000-000000000701','ci-alfa-mission.pdf',
  '00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','{}'::jsonb
 ),
 (
  'operational_mission','00000000-0000-4000-8000-000000000702','ci-taj-mission.pdf',
  '00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','{}'::jsonb
 );

INSERT INTO public.operation_events (
  operation_id,organization_id,actor_id,module_key,stage_key,event_type,result_status,payload
) VALUES
 (
  '00000000-0000-4000-8000-000000000711',
  '00000000-0000-4000-8000-000000000601',
  '00000000-0000-4000-8000-000000000501',
  'alfa','ci','ci_event','succeeded','{}'::jsonb
 ),
 (
  '00000000-0000-4000-8000-000000000712',
  '00000000-0000-4000-8000-000000000601',
  '00000000-0000-4000-8000-000000000501',
  'taj.crm','ci','ci_event','succeeded','{}'::jsonb
 );

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-4000-8000-000000000501',true);
SELECT set_config(
  'request.jwt.claims',
  '{"sub":"00000000-0000-4000-8000-000000000501","role":"authenticated","app_metadata":{"dashboard_role":"taj_operator"}}',
  true
);

DO $scope_check$
DECLARE
  v_result jsonb;
  v_report_id uuid;
  v_count integer;
  v_denied boolean;
BEGIN
  IF private.can_write_org('00000000-0000-4000-8000-000000000601') THEN
    RAISE EXCEPTION 'TAJ operator unexpectedly has generic organization write permission';
  END IF;
  IF private.can_manage_org('00000000-0000-4000-8000-000000000601') THEN
    RAISE EXCEPTION 'TAJ operator unexpectedly has organization management permission';
  END IF;
  IF private.can_write_taj_crm_org('00000000-0000-4000-8000-000000000601') THEN
    RAISE EXCEPTION 'TAJ CRM write marker was unexpectedly active before the approved RPC';
  END IF;

  IF (SELECT count(*) FROM public.notifications WHERE record_type='ci_alfa_notification') <> 0 THEN
    RAISE EXCEPTION 'TAJ operator can read an ALFA notification';
  END IF;
  IF (SELECT count(*) FROM public.notifications WHERE record_type='ci_taj_notification') <> 1 THEN
    RAISE EXCEPTION 'TAJ operator cannot read a TAJ notification';
  END IF;

  IF (SELECT count(*) FROM public.operation_events WHERE operation_id='00000000-0000-4000-8000-000000000711') <> 0 THEN
    RAISE EXCEPTION 'TAJ operator can read an ALFA operation event';
  END IF;
  IF (SELECT count(*) FROM public.operation_events WHERE operation_id='00000000-0000-4000-8000-000000000712') <> 1 THEN
    RAISE EXCEPTION 'TAJ operator cannot read a TAJ operation event';
  END IF;

  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='ci-growth-day.pdf') <> 0 THEN
    RAISE EXCEPTION 'TAJ operator can read a GROWTH PDF';
  END IF;
  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='ci-taj-visit.pdf') <> 1 THEN
    RAISE EXCEPTION 'TAJ operator cannot read a TAJ visit PDF';
  END IF;
  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='ci-alfa-section.pdf') <> 0 THEN
    RAISE EXCEPTION 'TAJ operator can read an ALFA section report';
  END IF;
  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='ci-taj-section.pdf') <> 1 THEN
    RAISE EXCEPTION 'TAJ operator cannot read a TAJ section report';
  END IF;
  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='ci-taj-root-section.pdf') <> 1 THEN
    RAISE EXCEPTION 'TAJ operator cannot read a root-level TAJ report';
  END IF;
  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='ci-alfa-mission.pdf') <> 0 THEN
    RAISE EXCEPTION 'TAJ operator can read an ALFA mission PDF';
  END IF;
  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='ci-taj-mission.pdf') <> 1 THEN
    RAISE EXCEPTION 'TAJ operator cannot read a TAJ mission PDF';
  END IF;

  v_denied := false;
  BEGIN
    INSERT INTO public.notifications(source_module,record_type,title,organization_id,recipient_id)
    VALUES('taj','ci_direct_notification','Forbidden direct notification','00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501');
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'TAJ operator unexpectedly inserted a notification directly'; END IF;

  v_denied := false;
  BEGIN
    INSERT INTO public.generated_documents(record_type,record_id,file_name,organization_id,created_by,report_payload)
    VALUES('section_report','00000000-0000-4000-8000-000000000501','ci-forbidden-alfa-insert.pdf','00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','{"module":"alfa.accounts"}'::jsonb);
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'TAJ operator unexpectedly inserted an ALFA section report'; END IF;

  INSERT INTO public.generated_documents(record_type,record_id,file_name,organization_id,created_by,report_payload)
  VALUES('section_report','00000000-0000-4000-8000-000000000501','ci-allowed-taj-insert.pdf','00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','{"module":"taj.crm"}'::jsonb);
  INSERT INTO public.generated_documents(record_type,record_id,file_name,organization_id,created_by,report_payload)
  VALUES('section_report','00000000-0000-4000-8000-000000000501','ci-allowed-taj-root-insert.pdf','00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','{"module":"taj"}'::jsonb);

  v_denied := false;
  BEGIN
    INSERT INTO public.generated_documents(record_type,record_id,file_name,organization_id,created_by,report_payload)
    VALUES('visit_report','00000000-0000-4000-8000-000000000501','ci-forbidden-visit-insert.pdf','00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','{}'::jsonb);
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'TAJ operator unexpectedly inserted a visit PDF outside the approved path'; END IF;

  v_denied := false;
  BEGIN
    INSERT INTO public.cafes(name,territory_id,organization_id)
    VALUES('CI forbidden direct cafe','00000000-0000-4000-8000-000000000801','00000000-0000-4000-8000-000000000601');
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'TAJ operator unexpectedly inserted a cafe outside the CRM RPC'; END IF;

  v_denied := false;
  BEGIN
    INSERT INTO public.visit_reports(cafe_id,visit_type,cafe_name_snapshot,organization_id)
    VALUES('00000000-0000-4000-8000-000000000802','new','CI Existing Cafe','00000000-0000-4000-8000-000000000601');
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'TAJ operator unexpectedly inserted a visit report outside the CRM RPC'; END IF;

  v_denied := false;
  BEGIN
    INSERT INTO public.operation_events(operation_id,organization_id,actor_id,module_key,stage_key,event_type,result_status,payload)
    VALUES('00000000-0000-4000-8000-000000000713','00000000-0000-4000-8000-000000000601','00000000-0000-4000-8000-000000000501','taj.crm','ci','direct_write','succeeded','{}'::jsonb);
  EXCEPTION WHEN insufficient_privilege THEN
    v_denied := true;
  END;
  IF NOT v_denied THEN RAISE EXCEPTION 'TAJ operator unexpectedly inserted an operation event outside the CRM RPC'; END IF;

  v_result := public.taj_crm_daily_form_commit(
    '00000000-0000-4000-8000-000000000601',
    '00000000-0000-4000-8000-000000000705',
    (pg_catalog.now() at time zone 'Asia/Tehran')::date,
    '00000000-0000-4000-8000-000000000801',
    '{"name":"CI Existing Territory","north_boundary":"North","south_boundary":"South","east_boundary":"East","west_boundary":"West","description":"Synthetic RLS test"}'::jsonb,
    jsonb_build_array(jsonb_build_object(
      'operation_id','00000000-0000-4000-8000-000000000703',
      'cafe_id',NULL,
      'create_profile',false,
      'cafe','{"name":"CI CRM Cafe","city":"Tehran","address":"CI","phone":"0000000000","needs_summary":"Synthetic CRM RPC test"}'::jsonb,
      'contact_id',NULL,
      'contact','{"full_name":"CI CRM Contact","phone":"0000000000","contact_role":"purchasing","is_decision_maker":true}'::jsonb,
      'visit','{"visit_type":"new","report_text":"CI CRM approved write path","cooperation_status":"negotiation","cafe_grade":"A","conversion_probability":"unknown"}'::jsonb,
      'followup',NULL,
      'events','[{"stage_key":"visit_saved","event_type":"visit_saved","result_status":"succeeded","payload":{"origin":"isolated-ci"}}]'::jsonb
    )),
    true
  );

  IF coalesce(v_result->>'saved','false') <> 'true'
     OR coalesce((v_result->>'row_count')::integer,0) <> 1 THEN
    RAISE EXCEPTION 'Approved daily CRM RPC did not report success: %', v_result;
  END IF;
  v_report_id := (v_result#>>'{rows,0,visit_report_id}')::uuid;
  IF v_report_id IS NULL THEN RAISE EXCEPTION 'Approved CRM RPC did not return a visit report id'; END IF;
  SELECT count(*) INTO v_count FROM public.visit_reports
   WHERE id=v_report_id AND status='final'
     AND conversion_probability='unknown'
     AND mobile_phone_snapshot='0000000000'
     AND landline_phone_snapshot='0000000000';
  IF v_count <> 1 THEN RAISE EXCEPTION 'Approved CRM RPC did not persist the exact conversion and phone snapshots'; END IF;
  SELECT count(*) INTO v_count FROM public.operation_events WHERE operation_id='00000000-0000-4000-8000-000000000703' AND module_key='taj.crm';
  IF v_count <> 1 THEN RAISE EXCEPTION 'Approved CRM RPC did not create the TAJ CRM operation event'; END IF;

  PERFORM set_config('app.taj_crm_write','',true);
  IF private.can_write_taj_crm_org('00000000-0000-4000-8000-000000000601') THEN
    RAISE EXCEPTION 'TAJ CRM write marker did not reset before draft finalization';
  END IF;

  v_result := public.alfa_dragon_finalize_crm_draft(
    '00000000-0000-4000-8000-000000000601',
    '00000000-0000-4000-8000-000000000704',
    '00000000-0000-4000-8000-000000000803',
    '00000000-0000-4000-8000-000000000801',
    NULL,
    '{"name":"CI Existing Cafe","address":"CI Finalized Address","phone":"0000000000"}'::jsonb,
    '{"full_name":"CI Finalized Contact","phone":"0000000000","contact_role":"purchasing"}'::jsonb,
    false,
    NULL,
    '[{"stage_key":"draft_finalized","event_type":"draft_finalized","result_status":"succeeded","payload":{"origin":"isolated-ci"}}]'::jsonb
  );

  IF coalesce(v_result->>'draft_promoted','false') <> 'true' THEN
    RAISE EXCEPTION 'Approved CRM draft finalization did not report success: %', v_result;
  END IF;
  SELECT count(*) INTO v_count FROM public.visit_reports
   WHERE id='00000000-0000-4000-8000-000000000803' AND status='final';
  IF v_count <> 1 THEN RAISE EXCEPTION 'Approved CRM draft finalization did not promote the draft'; END IF;
  SELECT count(*) INTO v_count FROM public.operation_events
   WHERE operation_id='00000000-0000-4000-8000-000000000704' AND module_key='taj.crm';
  IF v_count <> 1 THEN RAISE EXCEPTION 'Approved CRM draft finalization did not create the TAJ CRM operation event'; END IF;
END
$scope_check$;

RESET ROLE;
ROLLBACK;
