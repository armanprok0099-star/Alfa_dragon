-- Complete TAJ CRM territory linking and specialized sales/action read contracts.

UPDATE public.dashboard_workflows w
SET source_tables=ARRAY(
      SELECT DISTINCT t FROM unnest(COALESCE(w.source_tables,ARRAY[]::text[])||
        ARRAY['territory_neighborhoods','taj_neighborhood_catalog']::text[]) AS t
      ORDER BY t
    ),
    workflow=jsonb_set(
      COALESCE(w.workflow,'{}'::jsonb),
      '{operational_contract,read_tables}',
      (
        SELECT to_jsonb(array_agg(DISTINCT t ORDER BY t))
        FROM unnest(
          COALESCE(ARRAY(SELECT jsonb_array_elements_text(COALESCE(w.workflow#>'{operational_contract,read_tables}','[]'::jsonb))),ARRAY[]::text[])||
          ARRAY['territory_neighborhoods','taj_neighborhood_catalog']::text[]
        ) AS t
      ),true
    ),
    workflow_version=w.workflow_version+1,
    updated_at=now()
WHERE w.module_key='taj.crm' AND w.is_enabled=true;

CREATE OR REPLACE FUNCTION public.alfa_dragon_sync_territory_neighborhood_from_visit()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO 'pg_catalog','public','private','auth'
AS $function$
DECLARE
  v_neighborhood_id uuid;
  v_validation_status text;
BEGIN
  IF COALESCE(current_setting('app.taj_crm_write',true),'') <> 'on'
     OR NEW.status IS DISTINCT FROM 'final'
     OR NEW.territory_id IS NULL
     OR NULLIF(btrim(NEW.territory_name_snapshot),'') IS NULL THEN
    RETURN NEW;
  END IF;

  IF TG_OP='UPDATE' AND NEW.status IS NOT DISTINCT FROM OLD.status
     AND NEW.territory_id IS NOT DISTINCT FROM OLD.territory_id
     AND NEW.territory_name_snapshot IS NOT DISTINCT FROM OLD.territory_name_snapshot THEN
    RETURN NEW;
  END IF;

  SELECT n.id,
         CASE WHEN n.validation_status IN ('verified','unverified')
              THEN n.validation_status ELSE 'needs_review' END
    INTO v_neighborhood_id,v_validation_status
    FROM public.taj_neighborhood_catalog n
   WHERE lower(btrim(n.canonical_name))=lower(btrim(NEW.territory_name_snapshot))
      OR n.normalized_name=public.alfa_dragon_normalize_cafe_identity(NEW.territory_name_snapshot)
   ORDER BY CASE WHEN lower(btrim(n.canonical_name))=lower(btrim(NEW.territory_name_snapshot)) THEN 0 ELSE 1 END,
            n.municipality_district NULLS LAST,n.id
   LIMIT 1;

  IF v_neighborhood_id IS NOT NULL THEN
    INSERT INTO public.territory_neighborhoods(
      organization_id,territory_id,neighborhood_id,is_active,validation_status,created_by
    )
    VALUES(
      NEW.organization_id,NEW.territory_id,v_neighborhood_id,true,
      COALESCE(v_validation_status,'needs_review'),auth.uid()
    )
    ON CONFLICT(organization_id,territory_id,neighborhood_id)
    DO UPDATE SET is_active=true,validation_status=EXCLUDED.validation_status,ended_at=NULL,updated_at=now();
  END IF;
  RETURN NEW;
END;
$function$;

DROP TRIGGER IF EXISTS trg_visit_reports_sync_territory_neighborhood ON public.visit_reports;
CREATE TRIGGER trg_visit_reports_sync_territory_neighborhood
AFTER INSERT OR UPDATE ON public.visit_reports
FOR EACH ROW EXECUTE FUNCTION public.alfa_dragon_sync_territory_neighborhood_from_visit();

DROP POLICY IF EXISTS territory_neighborhoods_org_insert ON public.territory_neighborhoods;
CREATE POLICY territory_neighborhoods_org_insert
ON public.territory_neighborhoods
FOR INSERT TO authenticated
WITH CHECK (private.can_write_taj_crm_org(organization_id));

DROP POLICY IF EXISTS territory_neighborhoods_org_update ON public.territory_neighborhoods;
CREATE POLICY territory_neighborhoods_org_update
ON public.territory_neighborhoods
FOR UPDATE TO authenticated
USING (private.can_write_taj_crm_org(organization_id))
WITH CHECK (private.can_write_taj_crm_org(organization_id));

UPDATE public.dashboard_workflows w
SET source_tables=ARRAY(
      SELECT DISTINCT t FROM unnest(COALESCE(w.source_tables,ARRAY[]::text[])||
        ARRAY['taj_sales_targets','generated_documents']::text[]) AS t
      ORDER BY t
    ),
    workflow=jsonb_set(
      COALESCE(w.workflow,'{}'::jsonb),
      '{operational_contract,read_tables}',
      (
        SELECT to_jsonb(array_agg(DISTINCT t ORDER BY t))
        FROM unnest(
          COALESCE(ARRAY(SELECT jsonb_array_elements_text(COALESCE(w.workflow#>'{operational_contract,read_tables}','[]'::jsonb))),ARRAY[]::text[])||
          ARRAY['taj_sales_targets','generated_documents']::text[]
        ) AS t
      ),true
    ),
    workflow_version=w.workflow_version+1,
    updated_at=now()
WHERE w.module_key='taj.sales' AND w.is_enabled=true;

UPDATE public.dashboard_workflows
SET workflow=jsonb_set(
      jsonb_set(COALESCE(workflow,'{}'::jsonb),'{entry_stage}','"queue"'::jsonb,true),
      '{stages}',
      jsonb_build_array(
        jsonb_build_object('id','queue','label','فهرست اقدامات موعددار','interaction','in_place'),
        jsonb_build_object('id','details','label','جزئیات و تاریخچه اقدام','interaction','in_place'),
        jsonb_build_object('id','handoff','label','ارجاع به مأموریت مرتبط','interaction','in_place')
      ),true
    ),
    workflow_version=workflow_version+1,
    updated_at=now()
WHERE module_key='taj.actions' AND is_enabled=true;
