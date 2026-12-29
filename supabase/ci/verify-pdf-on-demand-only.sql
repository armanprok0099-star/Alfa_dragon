-- Assert that no PDF queue trigger or scheduled PDF job remains active.
DO $verify_pdf_on_demand_only$
DECLARE
  v_trigger_names text[];
  v_job_count bigint := 0;
  v_security_definer boolean;
BEGIN
  SELECT array_agg(n.nspname||'.'||c.relname||'.'||t.tgname ORDER BY c.relname,t.tgname)
  INTO v_trigger_names
  FROM pg_trigger t
  JOIN pg_class c ON c.oid=t.tgrelid
  JOIN pg_namespace n ON n.oid=c.relnamespace
  JOIN pg_proc p ON p.oid=t.tgfoid
  WHERE NOT t.tgisinternal
    AND n.nspname='public'
    AND (p.proname LIKE 'queue_pdf_%' OR p.proname='enqueue_pdf_worker');

  IF coalesce(array_length(v_trigger_names,1),0)>0 THEN
    RAISE EXCEPTION 'Automatic PDF queue triggers remain active: %',v_trigger_names;
  END IF;

  IF to_regclass('cron.job') IS NOT NULL THEN
    EXECUTE
      'SELECT count(*) FROM cron.job
       WHERE jobname ILIKE ''%pdf%''
          OR command ILIKE ''%taj-pdf-worker%''
          OR command ILIKE ''%queue_pdf_document%'''
    INTO v_job_count;
  END IF;
  IF v_job_count>0 THEN
    RAISE EXCEPTION 'Automatic PDF cron jobs remain active: %',v_job_count;
  END IF;

  SELECT p.prosecdef INTO v_security_definer
  FROM pg_proc p
  JOIN pg_namespace n ON n.oid=p.pronamespace
  WHERE n.nspname='public'
    AND p.proname='request_pdf_section_report'
  LIMIT 1;
  IF v_security_definer IS DISTINCT FROM false THEN
    RAISE EXCEPTION 'request_pdf_section_report must remain SECURITY INVOKER';
  END IF;

  IF has_function_privilege('authenticated','public.queue_pdf_document(text,uuid,text)','EXECUTE')
     OR has_function_privilege('authenticated','private.enqueue_pdf_worker()','EXECUTE') THEN
    RAISE EXCEPTION 'Authenticated users must not execute internal automatic PDF queue helpers';
  END IF;

  IF NOT has_function_privilege('authenticated','public.request_pdf_section_report(uuid,text,text,text,boolean)','EXECUTE')
     OR NOT has_function_privilege('authenticated','public.request_taj_crm_report_pdf(uuid,date,date,boolean)','EXECUTE') THEN
    RAISE EXCEPTION 'Authenticated users must retain explicit, confirmed on-demand PDF request RPCs';
  END IF;

  RAISE NOTICE 'PASS: PDF processing is on-demand only; no automatic triggers or cron jobs remain.';
END
$verify_pdf_on_demand_only$;
