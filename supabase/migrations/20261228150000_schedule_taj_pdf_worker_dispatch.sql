-- Dispatch pending TAJ invoice PDF documents to the existing private worker once per minute.
-- Production scheduling is enabled only after explicit release approval.
DO $schedule$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM cron.job WHERE jobname='taj-pdf-worker-dispatch') THEN
    PERFORM cron.schedule(
      'taj-pdf-worker-dispatch',
      '* * * * *',
      $cmd$SELECT net.http_post(
        url := 'https://lfzpyxfpktkpoemsivyj.supabase.co/functions/v1/taj-pdf-worker',
        headers := jsonb_build_object(
          'Content-Type','application/json',
          'apikey','sb_publishable_Fp0EjfWghuJWp9S_kbBrIA_czJOMBHZ',
          'x-worker-token',(SELECT worker_token FROM public.pdf_worker_config WHERE singleton=true)
        ),
        body := '{"limit":5}'::jsonb,
        timeout_milliseconds := 20000
      );$cmd$
    );
  END IF;
END;
$schedule$;
