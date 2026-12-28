-- Local-only RLS and controlled CRM write smoke test.
-- Synthetic auth/org/CRM rows are created in the isolated CI database and rolled back.

BEGIN;

INSERT INTO auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  created_at, updated_at, raw_app_meta_data, raw_user_meta_data
) VALUES
  ('00000000-0000-0000-0000-000000000101','authenticated','authenticated','qa-owner@example.invalid','',now(),now(),now(),'{}'::jsonb,'{}'::jsonb),
  ('00000000-0000-0000-0000-000000000102','authenticated','authenticated','qa-taj-operator@example.invalid','',now(),now(),now(),'{}'::jsonb,'{}'::jsonb);

INSERT INTO public.organizations (id,name,slug,status)
VALUES ('00000000-0000-0000-0000-000000000201','RLS QA Organization','alfa-rls-qa','active');

INSERT INTO public.taj_neighborhood_catalog(
  source_key,source_feature_index,canonical_name,normalized_name,validation_status,source_url
)
VALUES(
  'ci-smoke-'||gen_random_uuid()::text,1,'CI CRM Neighborhood','ci crm neighborhood','verified','https://example.invalid/ci-smoke'
);

INSERT INTO public.organization_members (organization_id,user_id,role,status)
VALUES
  ('00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101','owner','active'),
  ('00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000102','member','active');

DO $android_device_schema_check$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='public' AND table_name='user_devices' AND column_name='background_sync_consent'
  ) OR NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='public' AND table_name='user_devices' AND column_name='permission_setup_completed'
  ) OR NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema='public' AND table_name='user_devices' AND column_name='background_sync_status'
  ) THEN
    RAISE EXCEPTION 'Per-device background consent columns are missing';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conrelid='public.user_devices'::regclass
      AND conname='user_devices_device_type_check'
      AND pg_get_constraintdef(oid) LIKE '%android_native%'
  ) THEN
    RAISE EXCEPTION 'Native Android device type is not allowed by the registry constraint';
  END IF;
END;
$android_device_schema_check$;

DO $taj_sales_workflow_contract$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.dashboard_workflows
    WHERE module_key='taj.sales'
      AND source_tables @> ARRAY['taj_sales_targets','generated_documents']::text[]
      AND (workflow#>'{operational_contract,read_tables}') @> '["taj_sales_targets","generated_documents"]'::jsonb
  ) THEN
    RAISE EXCEPTION 'TAJ sales workflow does not expose target and invoice PDF read sources';
  END IF;
END;
$taj_sales_workflow_contract$;

DO $taj_actions_stage_contract$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM public.dashboard_workflows w
    WHERE w.module_key='taj.actions'
      AND jsonb_typeof(w.workflow->'stages')='array'
      AND jsonb_array_length(w.workflow->'stages')>0
      AND EXISTS (
        SELECT 1
        FROM jsonb_array_elements(w.workflow->'stages') stage
        WHERE stage->>'id'=w.workflow->>'entry_stage'
      )
  ) THEN
    RAISE EXCEPTION 'TAJ actions workflow is missing a valid entry stage contract';
  END IF;
END;
$taj_actions_stage_contract$;

DO $dashboard_registry_contract$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM public.dashboard_modules m
    LEFT JOIN public.dashboard_workflows w
      ON w.module_key=m.module_key AND w.is_enabled=true
    WHERE m.is_enabled=true AND w.module_key IS NULL
  ) THEN
    RAISE EXCEPTION 'An enabled dashboard module has no enabled workflow';
  END IF;
  IF EXISTS (
    SELECT 1
    FROM public.dashboard_workflows w
    WHERE w.is_enabled=true
      AND (
        jsonb_typeof(w.workflow->'stages') IS DISTINCT FROM 'array'
        OR jsonb_array_length(coalesce(w.workflow->'stages','[]'::jsonb))=0
        OR NOT EXISTS (
          SELECT 1
          FROM jsonb_array_elements(coalesce(w.workflow->'stages','[]'::jsonb)) stage
          WHERE stage->>'id'=w.workflow->>'entry_stage'
        )
      )
  ) THEN
    RAISE EXCEPTION 'An enabled dashboard workflow has an invalid entry-stage contract';
  END IF;
  IF EXISTS (
    SELECT 1
    FROM public.dashboard_workflows w
    CROSS JOIN LATERAL unnest(coalesce(w.source_tables,array[]::text[])) source_table
    LEFT JOIN information_schema.tables t
      ON t.table_schema='public' AND t.table_name=source_table
    WHERE w.is_enabled=true AND t.table_name IS NULL
  ) THEN
    RAISE EXCEPTION 'An enabled dashboard workflow references a missing public source table';
  END IF;
END;
$dashboard_registry_contract$;

INSERT INTO public.user_devices (
  id,organization_id,user_id,identity,device_type,notification_permission,push_enabled,
  permission_setup_completed,permission_setup_completed_at,background_sync_consent,
  background_sync_consent_at,background_sync_status,background_sync_checked_at,app_version,os_version
) VALUES (
  '00000000-0000-0000-0000-000000000801',
  '00000000-0000-0000-0000-000000000201',
  '00000000-0000-0000-0000-000000000101',
  'qa-native-android-device-identity',
  'android_native','granted',false,true,now(),true,now(),'scheduled',now(),'1.0.0','Android QA'
);


-- Invoice and target fixtures exist only in this rolled-back isolated transaction.
INSERT INTO public.cafes (id,name,organization_id)
VALUES ('00000000-0000-0000-0000-000000000601','کافه ياس','00000000-0000-0000-0000-000000000201');

DO $duplicate_normalization_check$
DECLARE duplicate_denied boolean := false;
BEGIN
  IF public.alfa_dragon_normalize_cafe_identity('کافه ياس')
     <> public.alfa_dragon_normalize_cafe_identity('کافه ئاس') THEN
    RAISE EXCEPTION 'Persian/Arabic yeh variants are not normalized equally';
  END IF;
  BEGIN
    INSERT INTO public.cafes (name,organization_id)
    VALUES ('کافه ئاس','00000000-0000-0000-0000-000000000201');
    RAISE EXCEPTION 'Normalized duplicate cafe name was unexpectedly accepted';
  EXCEPTION WHEN unique_violation THEN
    duplicate_denied := true;
  END;
  IF NOT duplicate_denied THEN RAISE EXCEPTION 'Normalized duplicate cafe name was not denied'; END IF;
END;
$duplicate_normalization_check$;

INSERT INTO public.invoices (
  id,invoice_number,cafe_id,customer_name_snapshot,manager_name_snapshot,phone_snapshot,
  issue_date,status,currency,subtotal,total,organization_id,created_by
) VALUES (
  '00000000-0000-0000-0000-000000000701',9001,
  '00000000-0000-0000-0000-000000000601','کافه ياس','مدیر تست','09120000000',
  CURRENT_DATE,'final','TOMAN',1000,1000,
  '00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101'
);
INSERT INTO public.products (id,group_code,product_type,name,arabica_percent,robusta_percent,default_unit,organization_id,created_by)
VALUES ('00000000-0000-0000-0000-000000000704','coffee','blend','محصول تست',50,50,'kg',
  '00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101');
INSERT INTO public.product_price_versions (id,product_id,price_label,unit,currency,price,effective_from,is_current,organization_id,created_by)
VALUES ('00000000-0000-0000-0000-000000000705','00000000-0000-0000-0000-000000000704',
  'قیمت تست','kg','TOMAN',1000,CURRENT_DATE,true,
  '00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101');
INSERT INTO public.invoice_items (
  id,invoice_id,product_id,price_version_id,product_name_snapshot,quantity,unit,unit_price,line_total,organization_id,created_by
) VALUES (
  '00000000-0000-0000-0000-000000000702',
  '00000000-0000-0000-0000-000000000701',
  '00000000-0000-0000-0000-000000000704','00000000-0000-0000-0000-000000000705',
  'قهوه تست',1,'kg',1000,1000,
  '00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101'
);
INSERT INTO public.taj_sales_targets (
  id,organization_id,user_id,jalali_year,jalali_month,month_start,next_month_start,target_amount_toman,is_enabled
) VALUES (
  '00000000-0000-0000-0000-000000000703',
  '00000000-0000-0000-0000-000000000201',
  '00000000-0000-0000-0000-000000000101',
  1405,10,CURRENT_DATE,CURRENT_DATE+30,5000000,true
);

INSERT INTO public.growth_learning_missions (
  id, organization_id, user_id, title, skill, current_level,
  expected_result, starts_on, duration_days, status, created_by, updated_by
) VALUES
  ('00000000-0000-0000-0000-000000000301',
   '00000000-0000-0000-0000-000000000201',
   '00000000-0000-0000-0000-000000000101',
   'Synthetic owner mission','qa-isolation','beginner',
   'Owner-only Growth mission record',CURRENT_DATE,7,'active',
   '00000000-0000-0000-0000-000000000101',
   '00000000-0000-0000-0000-000000000101'),
  ('00000000-0000-0000-0000-000000000302',
   '00000000-0000-0000-0000-000000000201',
   '00000000-0000-0000-0000-000000000102',
   'Synthetic TAJ mission','qa-isolation','beginner',
   'Must be hidden from TAJ operator',CURRENT_DATE,7,'active',
   '00000000-0000-0000-0000-000000000102',
   '00000000-0000-0000-0000-000000000102');

INSERT INTO public.growth_learning_mission_steps (
  id, mission_id, organization_id, user_id, step_order, title, acceptance_criteria
) VALUES
  ('00000000-0000-0000-0000-000000000401',
   '00000000-0000-0000-0000-000000000301',
   '00000000-0000-0000-0000-000000000201',
   '00000000-0000-0000-0000-000000000101',
   1,'Synthetic owner step','Owner-only acceptance criteria'),
  ('00000000-0000-0000-0000-000000000402',
   '00000000-0000-0000-0000-000000000302',
   '00000000-0000-0000-0000-000000000201',
   '00000000-0000-0000-0000-000000000102',
   1,'Synthetic TAJ step','Must be hidden from TAJ operator');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000101',true);
SELECT set_config('request.jwt.claims','{"sub":"00000000-0000-0000-0000-000000000101","role":"authenticated","app_metadata":{}}',true);
SELECT auth.uid() AS qa_auth_uid, auth.jwt() AS qa_auth_jwt,
       current_setting('request.jwt.claim.sub',true) AS qa_claim_sub,
       current_setting('request.jwt.claims',true) AS qa_claims;

DO $owner_check$
DECLARE mission_count integer; step_count integer; progress_count integer;
  invoice_count integer; invoice_item_count integer; target_count integer; device_count integer;
  progress jsonb; pdf_request jsonb; void_result jsonb; invoice_status text; void_reason text;
  invoice_delete_denied boolean:=false; item_delete_denied boolean:=false; deleted_rows integer:=0;
BEGIN
  SELECT count(*) INTO invoice_count FROM public.invoices WHERE id='00000000-0000-0000-0000-000000000701';
  SELECT count(*) INTO invoice_item_count FROM public.invoice_items WHERE id='00000000-0000-0000-0000-000000000702';
  SELECT count(*) INTO target_count FROM public.taj_sales_targets WHERE id='00000000-0000-0000-0000-000000000703';
  SELECT count(*) INTO device_count FROM public.user_devices
    WHERE id='00000000-0000-0000-0000-000000000801' AND device_type='android_native'
      AND permission_setup_completed AND background_sync_consent AND background_sync_status='scheduled';
  IF device_count<>1 THEN RAISE EXCEPTION 'Owner cannot read the registered native device consent state'; END IF;
  IF invoice_count<>1 OR invoice_item_count<>1 OR target_count<>1 THEN
    RAISE EXCEPTION 'Owner cannot read invoice, invoice item, or target: %, %, %',invoice_count,invoice_item_count,target_count;
  END IF;
  progress:=public.get_taj_sales_target_progress(
    '00000000-0000-0000-0000-000000000201',CURRENT_DATE,CURRENT_DATE+1,CURRENT_DATE
  );
  IF (progress->>'month_total_toman')::numeric<>1000 OR (progress->>'today_total_toman')::numeric<>1000 THEN
    RAISE EXCEPTION 'Owner target aggregate is incorrect: %',progress;
  END IF;
  pdf_request:=public.request_taj_invoice_pdf('00000000-0000-0000-0000-000000000701');
  IF pdf_request->>'status'<>'pending' OR nullif(pdf_request->>'document_id','') IS NULL THEN
    RAISE EXCEPTION 'Owner invoice PDF request failed: %',pdf_request;
  END IF;
  void_result:=public.alfa_dragon_void_invoice(
    '00000000-0000-0000-0000-000000000701','اصلاح با فاکتور جایگزین',true
  );
  IF void_result->>'voided'<>'true' OR void_result->>'status'<>'void' THEN
    RAISE EXCEPTION 'Controlled invoice void failed: %',void_result;
  END IF;
  SELECT i.status,i.void_reason INTO invoice_status,void_reason
    FROM public.invoices i WHERE i.id='00000000-0000-0000-0000-000000000701';
  IF invoice_status<>'void' OR void_reason<>'اصلاح با فاکتور جایگزین' THEN
    RAISE EXCEPTION 'Invoice void audit fields were not saved';
  END IF;
  progress:=public.get_taj_sales_target_progress(
    '00000000-0000-0000-0000-000000000201',CURRENT_DATE,CURRENT_DATE+1,CURRENT_DATE
  );
  IF (progress->>'month_total_toman')::numeric<>0 OR (progress->>'today_total_toman')::numeric<>0 THEN
    RAISE EXCEPTION 'Voided invoice still counts toward sales target: %',progress;
  END IF;
  BEGIN
    DELETE FROM public.invoices WHERE id='00000000-0000-0000-0000-000000000701';
    GET DIAGNOSTICS deleted_rows=ROW_COUNT;
    invoice_delete_denied:=deleted_rows=0;
  EXCEPTION WHEN insufficient_privilege THEN
    invoice_delete_denied:=true;
  END;
  deleted_rows:=0;
  BEGIN
    DELETE FROM public.invoice_items WHERE id='00000000-0000-0000-0000-000000000702';
    GET DIAGNOSTICS deleted_rows=ROW_COUNT;
    item_delete_denied:=deleted_rows=0;
  EXCEPTION WHEN insufficient_privilege THEN
    item_delete_denied:=true;
  END;
  IF NOT invoice_delete_denied OR NOT item_delete_denied THEN
    RAISE EXCEPTION 'Direct invoice or invoice-item deletion was not blocked';
  END IF;
  SELECT count(*) INTO mission_count FROM public.growth_learning_missions WHERE id='00000000-0000-0000-0000-000000000301';
  SELECT count(*) INTO step_count FROM public.growth_learning_mission_steps WHERE id='00000000-0000-0000-0000-000000000401';
  SELECT count(*) INTO progress_count FROM public.growth_learning_mission_progress WHERE id='00000000-0000-0000-0000-000000000301';
  IF mission_count <> 1 OR step_count <> 1 OR progress_count <> 1 THEN
    RAISE EXCEPTION 'Owner RLS test failed: missions %, steps %, progress %', mission_count, step_count, progress_count;
  END IF;
END;
$owner_check$;

SELECT set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000102',true);
SELECT set_config('request.jwt.claims','{"sub":"00000000-0000-0000-0000-000000000102","role":"authenticated","app_metadata":{"dashboard_role":"taj_operator"}}',true);

DO $taj_check$
DECLARE
  mission_count integer;
  step_count integer;
  progress_count integer;
  growth_insert_denied boolean := false;
  direct_cafe_write_denied boolean := false;
  rpc_result jsonb;
  report_count integer;
  test_neighborhood_id uuid;
  test_neighborhood_name text;
  invoice_count integer; invoice_item_count integer; target_count integer; pdf_document_count integer; device_count integer;
  invoice_pdf_denied boolean := false; target_progress_denied boolean := false; target_insert_denied boolean := false;
BEGIN
  SELECT count(*) INTO invoice_count FROM public.invoices;
  SELECT count(*) INTO invoice_item_count FROM public.invoice_items;
  SELECT count(*) INTO target_count FROM public.taj_sales_targets;
  SELECT count(*) INTO pdf_document_count FROM public.generated_documents WHERE record_type='invoice';
  SELECT count(*) INTO device_count FROM public.user_devices WHERE id='00000000-0000-0000-0000-000000000801';
  IF device_count<>0 THEN RAISE EXCEPTION 'TAJ operator can read another user device consent state'; END IF;
  IF invoice_count<>0 OR invoice_item_count<>0 OR target_count<>0 OR pdf_document_count<>0 THEN
    RAISE EXCEPTION 'TAJ operator can access owner invoice data: invoices %, items %, targets %, PDFs %',invoice_count,invoice_item_count,target_count,pdf_document_count;
  END IF;
  BEGIN
    PERFORM public.get_taj_sales_target_progress(
      '00000000-0000-0000-0000-000000000201',CURRENT_DATE,CURRENT_DATE+1,CURRENT_DATE
    );
    RAISE EXCEPTION 'TAJ operator unexpectedly read monthly sales target totals';
  EXCEPTION WHEN insufficient_privilege THEN
    target_progress_denied := true;
  END;
  IF NOT target_progress_denied THEN RAISE EXCEPTION 'TAJ operator target totals were not denied'; END IF;
  BEGIN
    PERFORM public.request_taj_invoice_pdf('00000000-0000-0000-0000-000000000701');
    RAISE EXCEPTION 'TAJ operator unexpectedly requested invoice PDF';
  EXCEPTION WHEN no_data_found THEN
    invoice_pdf_denied := true;
  END;
  IF NOT invoice_pdf_denied THEN RAISE EXCEPTION 'TAJ operator invoice PDF request was not denied'; END IF;
  BEGIN
    INSERT INTO public.taj_sales_targets (
      organization_id,user_id,jalali_year,jalali_month,month_start,next_month_start,target_amount_toman
    ) VALUES (
      '00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000102',
      1405,10,CURRENT_DATE,CURRENT_DATE+30,5000000
    );
    RAISE EXCEPTION 'TAJ operator unexpectedly created a sales target';
  EXCEPTION WHEN insufficient_privilege THEN
    target_insert_denied := true;
  END;
  IF NOT target_insert_denied THEN RAISE EXCEPTION 'TAJ operator target write was not denied'; END IF;

  SELECT count(*) INTO mission_count FROM public.growth_learning_missions;
  SELECT count(*) INTO step_count FROM public.growth_learning_mission_steps;
  SELECT count(*) INTO progress_count FROM public.growth_learning_mission_progress;
  IF mission_count <> 0 OR step_count <> 0 OR progress_count <> 0 THEN
    RAISE EXCEPTION 'TAJ operator can read Growth data: missions %, steps %, progress %', mission_count, step_count, progress_count;
  END IF;

  IF private.can_write_org('00000000-0000-0000-0000-000000000201') THEN
    RAISE EXCEPTION 'TAJ operator unexpectedly has generic organization write access';
  END IF;
  IF private.can_manage_org('00000000-0000-0000-0000-000000000201') THEN
    RAISE EXCEPTION 'TAJ operator unexpectedly has organization management access';
  END IF;
  IF private.can_write_taj_crm_org('00000000-0000-0000-0000-000000000201') THEN
    RAISE EXCEPTION 'TAJ operator has CRM write access without the controlled RPC context';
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
    RAISE EXCEPTION 'TAJ operator unexpectedly inserted a Growth mission';
  EXCEPTION WHEN insufficient_privilege THEN
    growth_insert_denied := true;
  END;
  IF NOT growth_insert_denied THEN
    RAISE EXCEPTION 'TAJ operator Growth write was not denied';
  END IF;

  BEGIN
    INSERT INTO public.cafes(name,organization_id)
    VALUES ('Forbidden direct CRM write','00000000-0000-0000-0000-000000000201');
    RAISE EXCEPTION 'TAJ operator unexpectedly inserted a cafe directly';
  EXCEPTION WHEN insufficient_privilege THEN
    direct_cafe_write_denied := true;
  END;
  IF NOT direct_cafe_write_denied THEN
    RAISE EXCEPTION 'TAJ operator direct cafe write was not denied';
  END IF;

  SELECT id,canonical_name INTO test_neighborhood_id,test_neighborhood_name
  FROM public.taj_neighborhood_catalog
  WHERE source_key LIKE 'ci-smoke-%'
  ORDER BY created_at DESC
  LIMIT 1;
  IF test_neighborhood_id IS NULL THEN
    RAISE EXCEPTION 'Neighborhood catalog must contain at least one canonical row for CRM mapping QA';
  END IF;

  rpc_result := public.alfa_dragon_commit_crm_visit(
    p_organization_id => '00000000-0000-0000-0000-000000000201',
    p_operation_id => '00000000-0000-0000-0000-000000000501',
    p_territory_id => NULL,
    p_territory => jsonb_build_object('name',test_neighborhood_name),
    p_cafe_id => NULL,
    p_cafe => '{"name":"CI synthetic cafe","address":"CI test address","city":"Tehran"}'::jsonb,
    p_contact_id => NULL,
    p_contact => '{"full_name":"CI synthetic manager","phone":"0000000000","contact_role":"purchasing","is_decision_maker":true}'::jsonb,
    p_update_profile => false,
    p_visit => '{"visit_type":"new","report_text":"CI CRM RPC security test","cooperation_status":"negotiation"}'::jsonb,
    p_followup => NULL,
    p_events => '[]'::jsonb
  );

  IF COALESCE((rpc_result->>'saved')::boolean,false) IS NOT TRUE
     OR nullif(rpc_result->>'visit_report_id','') IS NULL THEN
    RAISE EXCEPTION 'Controlled CRM RPC did not save a visit report: %', rpc_result;
  END IF;

  IF private.can_write_org('00000000-0000-0000-0000-000000000201') THEN
    RAISE EXCEPTION 'CRM RPC accidentally enabled generic organization writes';
  END IF;
  IF NOT private.can_write_taj_crm_org('00000000-0000-0000-0000-000000000201') THEN
    RAISE EXCEPTION 'CRM RPC did not establish the transaction-local CRM write context';
  END IF;

  SELECT count(*) INTO report_count
  FROM public.visit_reports
  WHERE id=(rpc_result->>'visit_report_id')::uuid
    AND organization_id='00000000-0000-0000-0000-000000000201'
    AND status='final';
  IF report_count <> 1 THEN
    RAISE EXCEPTION 'TAJ operator cannot read back the finalized CRM report';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.territory_neighborhoods
    WHERE organization_id='00000000-0000-0000-0000-000000000201'
      AND territory_id=(rpc_result->>'territory_id')::uuid
      AND neighborhood_id=test_neighborhood_id
      AND is_active=true
  ) THEN
    RAISE EXCEPTION 'CRM RPC did not create the canonical territory-neighborhood mapping';
  END IF;

  BEGIN
    INSERT INTO public.growth_learning_missions (
      organization_id,user_id,title,skill,current_level,expected_result,
      starts_on,duration_days,status,created_by,updated_by
    ) VALUES (
      '00000000-0000-0000-0000-000000000201',
      '00000000-0000-0000-0000-000000000102',
      'Still forbidden after CRM RPC','qa-isolation','beginner','must remain denied',
      CURRENT_DATE,7,'active',
      '00000000-0000-0000-0000-000000000102',
      '00000000-0000-0000-0000-000000000102'
    );
    RAISE EXCEPTION 'CRM transaction context leaked into Growth write scope';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;
END;
$taj_check$;

RESET ROLE;
ROLLBACK;
