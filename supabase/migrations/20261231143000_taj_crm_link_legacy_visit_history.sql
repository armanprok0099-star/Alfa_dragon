-- Explicitly attach legacy finalized TAJ visit reports to the selected cafe identity.
-- Only organization managers may reconcile historical records. Report snapshots remain immutable.

CREATE OR REPLACE FUNCTION public.taj_crm_link_unassigned_visit_history(
  p_organization_id uuid,
  p_cafe_id uuid,
  p_report_ids uuid[],
  p_confirm boolean DEFAULT false
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
DECLARE
  v_actor uuid := auth.uid();
  v_org uuid := p_organization_id;
  v_cafe public.cafes%rowtype;
  v_linked_count integer := 0;
  v_operation_id uuid := gen_random_uuid();
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'AUTH_REQUIRED' USING errcode='28000';
  END IF;
  IF p_confirm IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'LEGACY_HISTORY_LINK_CONFIRMATION_REQUIRED' USING errcode='22023';
  END IF;

  PERFORM set_config('app.taj_crm_write','on',true);
  IF v_org IS NULL OR NOT private.can_write_taj_crm_org(v_org) OR NOT private.can_manage_org(v_org) THEN
    RAISE EXCEPTION 'CRM_HISTORY_RECONCILIATION_FORBIDDEN' USING errcode='42501';
  END IF;
  IF p_cafe_id IS NULL THEN
    RAISE EXCEPTION 'CAFE_ID_REQUIRED' USING errcode='22023';
  END IF;
  IF p_report_ids IS NULL OR cardinality(p_report_ids) < 1 OR cardinality(p_report_ids) > 100
     OR array_position(p_report_ids, NULL) IS NOT NULL
     OR (SELECT count(DISTINCT report_id) FROM unnest(p_report_ids) AS u(report_id)) <> cardinality(p_report_ids) THEN
    RAISE EXCEPTION 'LEGACY_REPORT_IDS_INVALID' USING errcode='22023';
  END IF;

  SELECT * INTO v_cafe
  FROM public.cafes
  WHERE id=p_cafe_id AND organization_id=v_org AND archived_at IS NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'CAFE_NOT_FOUND' USING errcode='P0002';
  END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(v_org::text || ':legacy-visit-link:' || p_cafe_id::text || ':' || array_to_string(p_report_ids,','),0)
  );

  UPDATE public.visit_reports AS r
  SET cafe_id=p_cafe_id,
      updated_at=now(),
      updated_by=v_actor
  WHERE r.id = ANY(p_report_ids)
    AND r.organization_id=v_org
    AND r.cafe_id IS NULL
    AND r.status='final'
    AND regexp_replace(
      lower(translate(btrim(coalesce(r.cafe_name_snapshot,'')),'يىك','ییک')),
      '[[:space:][:punct:]،؛؟!…ـ]','','g'
    ) = regexp_replace(
      lower(translate(btrim(v_cafe.name),'يىك','ییک')),
      '[[:space:][:punct:]،؛؟!…ـ]','','g'
    );

  GET DIAGNOSTICS v_linked_count = ROW_COUNT;
  IF v_linked_count <> cardinality(p_report_ids) THEN
    RAISE EXCEPTION 'LEGACY_HISTORY_ROWS_NOT_UNLINKED_OR_NAME_MISMATCH' USING errcode='23505';
  END IF;

  INSERT INTO public.operation_events(
    operation_id,organization_id,actor_id,module_key,entity_table,entity_id,
    stage_key,event_type,result_status,payload
  )
  VALUES(
    v_operation_id,v_org,v_actor,'taj.crm','visit_reports',p_cafe_id,
    'profile_history_link','crm_legacy_visit_history_linked','succeeded',
    jsonb_build_object('report_ids',to_jsonb(p_report_ids),'linked_count',v_linked_count,'cafe_name_snapshot',v_cafe.name)
  );

  RETURN jsonb_build_object(
    'saved',true,
    'organization_id',v_org,
    'cafe_id',p_cafe_id,
    'linked_count',v_linked_count,
    'report_ids',to_jsonb(p_report_ids),
    'operation_id',v_operation_id
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.taj_crm_link_unassigned_visit_history(uuid,uuid,uuid[],boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.taj_crm_link_unassigned_visit_history(uuid,uuid,uuid[],boolean) TO authenticated;

COMMENT ON FUNCTION public.taj_crm_link_unassigned_visit_history(uuid,uuid,uuid[],boolean) IS
'Manager-confirmed, atomic reconciliation of finalized legacy TAJ visit reports with no cafe_id. Links only exact normalized cafe-name snapshots within the same organization, preserves historical snapshots, and writes an operation event.';
