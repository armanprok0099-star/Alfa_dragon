-- Local-only RLS and controlled CRM write smoke test.
-- Synthetic auth/org/CRM rows are created in the isolated CI database and rolled back.

BEGIN;

INSERT INTO auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  created_at, updated_at, raw_app_meta_data, raw_user_meta_data
) VALUES
  ('00000000-0000-0000-0000-000000000101','authenticated','authenticated','qa-owner@example.invalid','',now(),now(),now(),'{}'::jsonb,'{}'::jsonb),
  ('00000000-0000-0000-0000-000000000102','authenticated','authenticated','qa-taj-operator@example.invalid','',now(),now(),now(),'{}'::jsonb,'{}'::jsonb),
  ('00000000-0000-0000-0000-000000000103','authenticated','authenticated','qa-member@example.invalid','',now(),now(),now(),'{}'::jsonb,'{}'::jsonb);

INSERT INTO public.organizations (id,name,slug,status)
VALUES ('00000000-0000-0000-0000-000000000201','RLS QA Organization','alfa-rls-qa','active');

INSERT INTO public.organization_members (organization_id,user_id,role,status)
VALUES
  ('00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101','owner','active'),
  ('00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000102','member','active'),
  ('00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000103','member','active');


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


-- Shared PDF storage must remain module-scoped for TAJ operator accounts.
ALTER TABLE public.operational_missions DISABLE TRIGGER USER;
INSERT INTO public.operational_missions (id,title,status,source_module,organization_id,assigned_to)
VALUES
 ('00000000-0000-0000-0000-000000000801','QA ALFA mission','planned','alfa','00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000102'),
 ('00000000-0000-0000-0000-000000000802','QA TAJ mission','planned','taj','00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000102');
ALTER TABLE public.operational_missions ENABLE TRIGGER USER;

INSERT INTO public.generated_documents (record_type,record_id,file_name,organization_id,created_by,report_payload)
VALUES
 ('growth_day','00000000-0000-0000-0000-000000000901','qa-growth-day.pdf','00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101','{}'::jsonb),
 ('visit_report','00000000-0000-0000-0000-000000000902','qa-taj-visit.pdf','00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101','{}'::jsonb),
 ('section_report','00000000-0000-0000-0000-000000000903','qa-alfa-section.pdf','00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101','{"module":"alfa.accounts"}'::jsonb),
 ('section_report','00000000-0000-0000-0000-000000000904','qa-taj-section.pdf','00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101','{"module":"taj.crm"}'::jsonb),
 ('section_report','00000000-0000-0000-0000-000000000905','qa-taj-root-section.pdf','00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101','{"module":"taj"}'::jsonb),
 ('operational_mission','00000000-0000-0000-0000-000000000801','qa-alfa-mission.pdf','00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101','{}'::jsonb),
 ('operational_mission','00000000-0000-0000-0000-000000000802','qa-taj-mission.pdf','00000000-0000-0000-0000-000000000201','00000000-0000-0000-0000-000000000101','{}'::jsonb);

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000101',true);
SELECT set_config('request.jwt.claims','{"sub":"00000000-0000-0000-0000-000000000101","role":"authenticated","app_metadata":{}}',true);
SELECT auth.uid() AS qa_auth_uid, auth.jwt() AS qa_auth_jwt,
       current_setting('request.jwt.claim.sub',true) AS qa_claim_sub,
       current_setting('request.jwt.claims',true) AS qa_claims;

DO $owner_check$
DECLARE mission_count integer; step_count integer; progress_count integer;
  invoice_count integer; invoice_item_count integer; target_count integer;
  progress jsonb; pdf_request jsonb; sales_pdf_request jsonb; void_result jsonb; invoice_status text; void_reason text;
  invoice_delete_denied boolean:=false; item_delete_denied boolean:=false; deleted_rows integer:=0;
BEGIN
  SELECT count(*) INTO invoice_count FROM public.invoices WHERE id='00000000-0000-0000-0000-000000000701';
  SELECT count(*) INTO invoice_item_count FROM public.invoice_items WHERE id='00000000-0000-0000-0000-000000000702';
  SELECT count(*) INTO target_count FROM public.taj_sales_targets WHERE id='00000000-0000-0000-0000-000000000703';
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
  sales_pdf_request:=public.request_taj_sales_report_pdf(
    '00000000-0000-0000-0000-000000000201',CURRENT_DATE,CURRENT_DATE,NULL,true
  );
  IF sales_pdf_request->>'status'<>'pending'
     OR (sales_pdf_request->>'row_count')::integer<>1
     OR (sales_pdf_request->>'item_count')::integer<>1 THEN
    RAISE EXCEPTION 'Owner scoped sales PDF request failed or omitted invoice items: %',sales_pdf_request;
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
  tehran_today date := (clock_timestamp() at time zone 'Asia/Tehran')::date;
  mission_count integer;
  step_count integer;
  progress_count integer;
  growth_insert_denied boolean := false;
  direct_cafe_write_denied boolean := false;
  direct_crm_rpc_denied boolean := false;
  rpc_result jsonb;
  profile_result jsonb;
  profile_cafe_count integer;
  profile_contact_count integer;
  profile_visit_count integer;
  crm_pdf_request jsonb;
  report_count integer;
  invoice_count integer; invoice_item_count integer; target_count integer; pdf_document_count integer;
  invoice_pdf_denied boolean := false; target_progress_denied boolean := false; target_insert_denied boolean := false;
BEGIN
  SELECT count(*) INTO invoice_count FROM public.invoices;
  SELECT count(*) INTO invoice_item_count FROM public.invoice_items;
  SELECT count(*) INTO target_count FROM public.taj_sales_targets;
  SELECT count(*) INTO pdf_document_count FROM public.generated_documents WHERE record_type='invoice';
  IF invoice_count<>0 OR invoice_item_count<>0 OR target_count<>0 OR pdf_document_count<>0 THEN
    RAISE EXCEPTION 'TAJ operator can access owner invoice data: invoices %, items %, targets %, PDFs %',invoice_count,invoice_item_count,target_count,pdf_document_count;
  END IF;
  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='qa-growth-day.pdf')<>0 THEN
    RAISE EXCEPTION 'TAJ operator can read a GROWTH PDF';
  END IF;
  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='qa-taj-visit.pdf')<>1 THEN
    RAISE EXCEPTION 'TAJ operator cannot read a TAJ visit PDF';
  END IF;
  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='qa-alfa-section.pdf')<>0 THEN
    RAISE EXCEPTION 'TAJ operator can read an ALFA section PDF';
  END IF;
  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='qa-taj-section.pdf')<>1
     OR (SELECT count(*) FROM public.generated_documents WHERE file_name='qa-taj-root-section.pdf')<>1 THEN
    RAISE EXCEPTION 'TAJ operator cannot read a TAJ section/root PDF';
  END IF;
  IF (SELECT count(*) FROM public.generated_documents WHERE file_name='qa-alfa-mission.pdf')<>0
     OR (SELECT count(*) FROM public.generated_documents WHERE file_name='qa-taj-mission.pdf')<>1 THEN
    RAISE EXCEPTION 'TAJ operator PDF mission scope is incorrect';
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

  BEGIN
    PERFORM public.alfa_dragon_commit_crm_visit(
      p_organization_id => '00000000-0000-0000-0000-000000000201',
      p_operation_id => '00000000-0000-0000-0000-000000000501',
      p_territory_id => NULL,
      p_territory => '{"name":"CI synthetic territory"}'::jsonb,
      p_cafe_id => NULL,
      p_cafe => '{"name":"CI synthetic cafe","address":"CI test address","city":"Tehran"}'::jsonb,
      p_contact_id => NULL,
      p_contact => NULL,
      p_update_profile => false,
      p_visit => '{"visit_type":"new","report_text":"Direct CRM RPC must be blocked","cooperation_status":"negotiation"}'::jsonb,
      p_followup => NULL,
      p_events => '[]'::jsonb
    );
    RAISE EXCEPTION 'Direct low-level CRM visit RPC bypassed the daily-form boundary';
  EXCEPTION WHEN insufficient_privilege THEN
    IF SQLERRM='DAILY_FORM_RPC_REQUIRED' THEN
      direct_crm_rpc_denied := true;
    ELSE
      RAISE;
    END IF;
  END;
  IF NOT direct_crm_rpc_denied THEN
    RAISE EXCEPTION 'Direct low-level CRM visit RPC was not blocked';
  END IF;

  rpc_result := public.taj_crm_daily_form_commit(
    p_organization_id => '00000000-0000-0000-0000-000000000201',
    p_form_id => '00000000-0000-0000-0000-000000000502',
    p_report_date => tehran_today,
    p_territory_id => NULL,
    p_territory => '{"name":"CI synthetic territory","north_boundary":"N","south_boundary":"S","east_boundary":"E","west_boundary":"W"}'::jsonb,
    p_rows => jsonb_build_array(jsonb_build_object(
      'operation_id','00000000-0000-0000-0000-000000000501',
      'cafe_id',NULL,
      'create_profile',false,
      'cafe','{"name":"CI synthetic cafe","address":"CI test address","city":"Tehran"}'::jsonb,
      'contact_id',NULL,
      'contact','{"full_name":"CI synthetic manager","phone":"0000000000","contact_role":"purchasing","is_decision_maker":true}'::jsonb,
      'visit','{"visit_type":"new","report_text":"CI CRM RPC security test","cooperation_status":"negotiation","conversion_probability":"unknown"}'::jsonb,
      'followup',NULL,
      'events','[]'::jsonb
    )),
    p_confirm => true
  );

  IF COALESCE((rpc_result->>'saved')::boolean,false) IS NOT TRUE
     OR nullif(rpc_result#>>'{rows,0,visit_report_id}','') IS NULL
     OR COALESCE((rpc_result->>'row_count')::integer,0) <> 1 THEN
    RAISE EXCEPTION 'Controlled daily CRM RPC did not save a visit report: %', rpc_result;
  END IF;

  IF private.can_write_org('00000000-0000-0000-0000-000000000201') THEN
    RAISE EXCEPTION 'CRM RPC accidentally enabled generic organization writes';
  END IF;
  IF NOT private.can_write_taj_crm_org('00000000-0000-0000-0000-000000000201') THEN
    RAISE EXCEPTION 'CRM RPC did not establish the transaction-local CRM write context';
  END IF;

  SELECT count(*) INTO report_count
  FROM public.visit_reports
  WHERE id=(rpc_result#>>'{rows,0,visit_report_id}')::uuid
    AND organization_id='00000000-0000-0000-0000-000000000201'
    AND status='final';
  IF report_count <> 1 THEN
    RAISE EXCEPTION 'TAJ operator cannot read back the finalized CRM report';
  END IF;
  PERFORM set_config('qa.crm_report_id',rpc_result#>>'{rows,0,visit_report_id}',true);

  profile_result := public.alfa_dragon_create_customer_profile(
    p_organization_id => '00000000-0000-0000-0000-000000000201',
    p_cafe => '{"name":"CI profile-only customer","phone":"09120000011","city":"Tehran","neighborhood":"Yousefabad","needs_summary":"Espresso"}'::jsonb,
    p_contact => '{"full_name":"CI profile-only manager","role_title":"Manager","phone":"09120000012","contact_role":"purchasing","is_decision_maker":true}'::jsonb
  );
  IF COALESCE((profile_result->>'saved')::boolean,false) IS NOT TRUE
     OR nullif(profile_result->>'cafe_id','') IS NULL
     OR nullif(profile_result->>'contact_id','') IS NULL THEN
    RAISE EXCEPTION 'Customer profile RPC did not return the saved profile and contact: %',profile_result;
  END IF;
  SELECT count(*) INTO profile_cafe_count FROM public.cafes
   WHERE id=(profile_result->>'cafe_id')::uuid AND organization_id='00000000-0000-0000-0000-000000000201';
  SELECT count(*) INTO profile_contact_count FROM public.customer_contacts
   WHERE id=(profile_result->>'contact_id')::uuid AND cafe_id=(profile_result->>'cafe_id')::uuid;
  SELECT count(*) INTO profile_visit_count FROM public.visit_reports
   WHERE cafe_id=(profile_result->>'cafe_id')::uuid;
  IF profile_cafe_count<>1 OR profile_contact_count<>1 OR profile_visit_count<>0 THEN
    RAISE EXCEPTION 'Profile-only registration must create one cafe/contact and no visit report: cafes %, contacts %, visits %',
      profile_cafe_count,profile_contact_count,profile_visit_count;
  END IF;

  crm_pdf_request:=public.request_taj_crm_report_pdf(
    '00000000-0000-0000-0000-000000000201',tehran_today,tehran_today,true
  );
  IF crm_pdf_request->>'status'<>'pending'
     OR (crm_pdf_request->>'row_count')::integer<1 THEN
    RAISE EXCEPTION 'TAJ operator scoped CRM PDF request failed: %',crm_pdf_request;
  END IF;
  BEGIN
    PERFORM public.request_taj_sales_report_pdf(
      '00000000-0000-0000-0000-000000000201',CURRENT_DATE,CURRENT_DATE,NULL,true
    );
    RAISE EXCEPTION 'TAJ operator unexpectedly requested a manager-only sales PDF';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;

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

-- A regular organization member may read reports but cannot edit a finalized report.
SELECT set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000103',true);
SELECT set_config('request.jwt.claims','{"sub":"00000000-0000-0000-0000-000000000103","role":"authenticated","app_metadata":{}}',true);
DO $member_final_report_edit$
DECLARE affected integer:=0;
BEGIN
  UPDATE public.visit_reports
  SET report_text='unauthorized member edit'
  WHERE id=current_setting('qa.crm_report_id')::uuid;
  GET DIAGNOSTICS affected=ROW_COUNT;
  IF affected<>0 THEN
    RAISE EXCEPTION 'Non-manager organization member updated a finalized CRM report';
  END IF;
END;
$member_final_report_edit$;

-- The organization owner remains able to edit that same finalized report.
SELECT set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000101',true);
SELECT set_config('request.jwt.claims','{"sub":"00000000-0000-0000-0000-000000000101","role":"authenticated","app_metadata":{}}',true);
DO $owner_final_report_edit$
DECLARE affected integer:=0; saved_text text;
BEGIN
  UPDATE public.visit_reports
  SET report_text='authorized manager edit'
  WHERE id=current_setting('qa.crm_report_id')::uuid;
  GET DIAGNOSTICS affected=ROW_COUNT;
  IF affected<>1 THEN
    RAISE EXCEPTION 'Organization owner could not edit the finalized CRM report';
  END IF;
  SELECT report_text INTO saved_text FROM public.visit_reports
  WHERE id=current_setting('qa.crm_report_id')::uuid;
  IF saved_text<>'authorized manager edit' THEN
    RAISE EXCEPTION 'Manager edit did not persist on the selected CRM report';
  END IF;
END;
$owner_final_report_edit$;

RESET ROLE;
ROLLBACK;
