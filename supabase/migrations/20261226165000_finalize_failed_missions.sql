-- Allow an operator to close a mission with a confirmed unsuccessful outcome.
-- A separate needs_followup outcome remains open and continues to use the existing RPC.
CREATE OR REPLACE FUNCTION public.mission_hub_close_failed(
  p_mission_id uuid,
  p_explanation text,
  p_confirm boolean DEFAULT false
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = 'pg_catalog','public','auth','pg_temp'
AS $function$
DECLARE
  v_row public.operational_missions%rowtype;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'AUTH_REQUIRED'; END IF;
  IF p_confirm IS DISTINCT FROM true THEN RAISE EXCEPTION 'FINAL_CONFIRMATION_REQUIRED'; END IF;
  IF length(trim(coalesce(p_explanation,''))) < 3 THEN RAISE EXCEPTION 'COMPLETION_EXPLANATION_REQUIRED'; END IF;

  UPDATE public.operational_missions
  SET status='completed',
      finished_at=now(),
      actual_duration_seconds=CASE
        WHEN started_at IS NOT NULL THEN greatest(0,floor(extract(epoch FROM (now()-started_at)))::integer)
        ELSE NULL
      END,
      result_text=trim(p_explanation),
      completion_outcome='failure',
      completion_confirmed_by=auth.uid(),
      completion_confirmed_at=now(),
      updated_by=auth.uid()
  WHERE id=p_mission_id
    AND status NOT IN ('completed','cancelled')
  RETURNING * INTO v_row;

  IF NOT FOUND THEN RAISE EXCEPTION 'MISSION_NOT_FOUND_OR_ALREADY_FINAL'; END IF;

  RETURN jsonb_build_object(
    'id',v_row.id,
    'status',v_row.status,
    'completion_outcome',v_row.completion_outcome,
    'completion_confirmed_at',v_row.completion_confirmed_at,
    'completion_confirmed_by',v_row.completion_confirmed_by
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.mission_hub_close_failed(uuid,text,boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mission_hub_close_failed(uuid,text,boolean) TO authenticated;

-- Make the terminal notification distinguish a closed unsuccessful result from success.
CREATE OR REPLACE FUNCTION public.notify_operational_mission_changes()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = 'public','extensions','pg_temp'
AS $function$
BEGIN
  IF tg_op='INSERT' THEN
    INSERT INTO public.notifications(
      source_module,record_type,record_id,title,body,notification_type,
      organization_id,created_by,recipient_id,delivery_status
    ) VALUES (
      new.source_module,'operational_mission',new.id,'مأموریت جدید: '||new.title,
      coalesce(new.description,'مأموریت جدید ثبت شد.'),'info',
      new.organization_id,auth.uid(),new.assigned_to,'queued'
    );
  ELSIF old.status IS DISTINCT FROM new.status THEN
    IF new.status='in_progress' THEN
      INSERT INTO public.notifications(
        source_module,record_type,record_id,title,body,notification_type,
        organization_id,created_by,recipient_id,delivery_status
      ) VALUES (
        new.source_module,'operational_mission',new.id,'شروع مأموریت: '||new.title,
        'زمان‌سنج مأموریت فعال شد.','info',new.organization_id,auth.uid(),new.assigned_to,'queued'
      );
    ELSIF new.status='needs_followup' THEN
      INSERT INTO public.notifications(
        source_module,record_type,record_id,title,body,notification_type,scheduled_at,
        organization_id,created_by,recipient_id,delivery_status
      ) VALUES (
        new.source_module,'operational_mission',new.id,'نیازمند پیگیری: '||new.title,
        coalesce(new.remaining_items,new.result_text,'مأموریت نیازمند ادامه است.'),
        'reminder',new.follow_up_at,new.organization_id,auth.uid(),new.assigned_to,'queued'
      );
    ELSIF new.status='completed' THEN
      INSERT INTO public.notifications(
        source_module,record_type,record_id,title,body,notification_type,
        organization_id,created_by,recipient_id,delivery_status
      ) VALUES (
        new.source_module,'operational_mission',new.id,
        CASE WHEN new.completion_outcome='failure' THEN 'مأموریت با نتیجه ناموفق بسته شد: '||new.title ELSE 'مأموریت تکمیل شد: '||new.title END,
        coalesce(new.achieved_items,new.result_text,'تعیین تکلیف نهایی ثبت شد.'),
        CASE WHEN new.completion_outcome='failure' THEN 'warning' ELSE 'success' END,
        new.organization_id,auth.uid(),new.assigned_to,'queued'
      );
    END IF;
  END IF;
  RETURN new;
END;
$function$;
