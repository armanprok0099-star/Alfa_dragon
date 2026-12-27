-- Atomically save the manager's own completion report and close the selected mission.
-- SECURITY DEFINER is narrowly scoped: only an authenticated active owner/admin/manager
-- can complete a mission inside their own organization.
CREATE OR REPLACE FUNCTION public.mission_hub_complete_with_report(
  p_mission_id uuid,
  p_report_text text,
  p_confirm boolean DEFAULT false
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_user_id uuid;
  v_row public.operational_missions%rowtype;
  v_event_id uuid;
BEGIN
  v_user_id := auth.uid();
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'AUTH_REQUIRED';
  END IF;
  IF p_confirm IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'FINAL_CONFIRMATION_REQUIRED';
  END IF;
  IF pg_catalog.length(pg_catalog.btrim(pg_catalog.coalesce(p_report_text,''))) < 3 THEN
    RAISE EXCEPTION 'COMPLETION_REPORT_REQUIRED';
  END IF;

  SELECT m.* INTO v_row
  FROM public.operational_missions AS m
  WHERE m.id = p_mission_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'MISSION_NOT_FOUND';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.organization_members AS om
    WHERE om.organization_id = v_row.organization_id
      AND om.user_id = v_user_id
      AND om.status = 'active'
      AND om.role IN ('owner','admin','manager')
  ) THEN
    RAISE EXCEPTION 'ACTIVE_MANAGER_MEMBERSHIP_REQUIRED';
  END IF;

  IF v_row.status IN ('completed','cancelled') THEN
    RAISE EXCEPTION 'MISSION_NOT_OPEN';
  END IF;

  UPDATE public.operational_missions
  SET status = 'completed',
      finished_at = pg_catalog.now(),
      actual_duration_seconds = CASE
        WHEN started_at IS NOT NULL
          THEN pg_catalog.greatest(0, pg_catalog.floor(pg_catalog.extract(epoch FROM (pg_catalog.now()-started_at)))::integer)
        ELSE NULL
      END,
      result_text = pg_catalog.btrim(p_report_text),
      completion_outcome = 'success',
      completion_confirmed_by = v_user_id,
      completion_confirmed_at = pg_catalog.now(),
      updated_by = v_user_id,
      updated_at = pg_catalog.now()
  WHERE id = p_mission_id;

  INSERT INTO public.operation_events(
    operation_id, organization_id, actor_id, module_key, entity_table, entity_id,
    stage_key, event_type, result_status, payload, occurred_at, timezone
  ) VALUES (
    v_row.id, v_row.organization_id, v_user_id, v_row.source_module,
    'operational_missions', v_row.id, 'completion', 'mission_completion_report',
    'succeeded',
    pg_catalog.jsonb_build_object(
      'summary', pg_catalog.btrim(p_report_text),
      'reported_by', v_user_id,
      'reported_at', pg_catalog.now(),
      'mission_title', v_row.title,
      'source_submodule', v_row.source_submodule
    ),
    pg_catalog.now(), 'Asia/Tehran'
  )
  RETURNING id INTO v_event_id;

  RETURN pg_catalog.jsonb_build_object(
    'saved', true,
    'id', v_row.id,
    'event_id', v_event_id,
    'status', 'completed',
    'completion_outcome', 'success',
    'completion_confirmed_by', v_user_id
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.mission_hub_complete_with_report(uuid,text,boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mission_hub_complete_with_report(uuid,text,boolean) TO authenticated;
