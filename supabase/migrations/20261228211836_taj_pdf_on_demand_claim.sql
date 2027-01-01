-- Per-request PDF processing claim. No scheduler or cron is created.
ALTER TABLE public.generated_documents
  ADD COLUMN IF NOT EXISTS processing_token uuid,
  ADD COLUMN IF NOT EXISTS processing_started_at timestamptz;

CREATE INDEX IF NOT EXISTS generated_documents_pending_unclaimed_idx
  ON public.generated_documents(created_at)
  WHERE status='pending' AND processing_token IS NULL;

COMMENT ON COLUMN public.generated_documents.processing_token IS
'Atomic claim token for a single user-triggered PDF worker invocation; null when not being processed.';
COMMENT ON COLUMN public.generated_documents.processing_started_at IS
'Timestamp for the current on-demand PDF processing claim; null when not being processed.';
