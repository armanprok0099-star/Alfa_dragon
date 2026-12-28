-- Disable all event-driven and scheduled PDF dispatch.
-- PDF creation must happen only after an explicit user request, followed by
-- one explicit process_one invocation for that document.

DO $disable_pdf_auto_dispatch$
DECLARE
  trigger_row record;
  job_row record;
BEGIN
  FOR trigger_row IN
    SELECT n.nspname AS schema_name, c.relname AS table_name, t.tgname AS trigger_name
    FROM pg_trigger t
    JOIN pg_class c ON c.oid=t.tgrelid
    JOIN pg_namespace n ON n.oid=c.relnamespace
    JOIN pg_proc p ON p.oid=t.tgfoid
    WHERE NOT t.tgisinternal
      AND n.nspname='public'
      AND (p.proname LIKE 'queue_pdf_%' OR p.proname='enqueue_pdf_worker')
  LOOP
    EXECUTE format(
      'DROP TRIGGER IF EXISTS %I ON %I.%I',
      trigger_row.trigger_name, trigger_row.schema_name, trigger_row.table_name
    );
  END LOOP;

  IF to_regclass('cron.job') IS NOT NULL THEN
    FOR job_row IN EXECUTE
      'SELECT jobid FROM cron.job
       WHERE jobname ILIKE ''%pdf%''
          OR command ILIKE ''%taj-pdf-worker%''
          OR command ILIKE ''%queue_pdf_document%'''
    LOOP
      EXECUTE 'SELECT cron.unschedule($1)' USING job_row.jobid;
    END LOOP;
  END IF;
END
$disable_pdf_auto_dispatch$;

-- Internal queue helpers must never be directly callable by browser-authenticated users.
-- SECURITY DEFINER trigger owners retain the ability to call these functions where needed.
REVOKE ALL ON FUNCTION public.queue_pdf_document(text, uuid, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION private.enqueue_pdf_worker() FROM PUBLIC, anon, authenticated;
