-- Scoped, read-only report snapshots for TAJ CRM and sales exports.
-- PDF processing itself is invoked separately by the authenticated user's explicit action.

CREATE OR REPLACE FUNCTION public.request_taj_crm_report_pdf(
  p_organization_id uuid,
  p_from_date date,
  p_to_date date,
  p_confirm boolean DEFAULT false
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path='pg_catalog','public','auth','private','pg_temp'
AS $function$
DECLARE
  v_rows jsonb;
  v_related_tables jsonb := '{}'::jsonb;
  v_id uuid := gen_random_uuid();
  v_file_name text;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'AUTH_REQUIRED' USING errcode='28000'; END IF;
  IF p_confirm IS DISTINCT FROM true THEN RAISE EXCEPTION 'FINAL_CONFIRMATION_REQUIRED'; END IF;
  IF NOT private.is_org_member(p_organization_id) THEN RAISE EXCEPTION 'ORGANIZATION_ACCESS_DENIED' USING errcode='42501'; END IF;
  IF p_from_date IS NULL OR p_to_date IS NULL OR p_to_date < p_from_date OR p_to_date-p_from_date > 366 THEN
    RAISE EXCEPTION 'INVALID_REPORT_DATE_RANGE' USING errcode='22023';
  END IF;
  IF NOT private.can_export_module_table('taj.crm','visit_reports',p_organization_id) THEN
    RAISE EXCEPTION 'REPORT_SOURCE_NOT_ALLOWED_FOR_MODULE' USING errcode='42501';
  END IF;

  SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.visit_date,x.created_at),'[]'::jsonb)
  INTO v_rows
  FROM (
    SELECT * FROM public.visit_reports
    WHERE organization_id=p_organization_id
      AND visit_date BETWEEN p_from_date AND p_to_date
      AND status='final'
    ORDER BY visit_date,created_at
    LIMIT 500
  ) x;
  IF jsonb_array_length(coalesce(v_rows,'[]'::jsonb))=0 THEN RAISE EXCEPTION 'NO_VISIBLE_ROWS_TO_EXPORT'; END IF;

  SELECT jsonb_build_object(
    'cafes',coalesce((SELECT jsonb_agg(to_jsonb(c)) FROM public.cafes c
      WHERE c.organization_id=p_organization_id AND c.id IN (
        SELECT DISTINCT vr.cafe_id FROM public.visit_reports vr
        WHERE vr.organization_id=p_organization_id AND vr.status='final'
          AND vr.visit_date BETWEEN p_from_date AND p_to_date AND vr.cafe_id IS NOT NULL
      )),'[]'::jsonb),
    'customer_contacts',coalesce((SELECT jsonb_agg(to_jsonb(cc)) FROM public.customer_contacts cc
      WHERE cc.organization_id=p_organization_id AND cc.cafe_id IN (
        SELECT DISTINCT vr.cafe_id FROM public.visit_reports vr
        WHERE vr.organization_id=p_organization_id AND vr.status='final'
          AND vr.visit_date BETWEEN p_from_date AND p_to_date AND vr.cafe_id IS NOT NULL
      )),'[]'::jsonb),
    'customer_followups',coalesce((SELECT jsonb_agg(to_jsonb(cf)) FROM public.customer_followups cf
      WHERE cf.organization_id=p_organization_id AND cf.visit_report_id IN (
        SELECT vr.id FROM public.visit_reports vr
        WHERE vr.organization_id=p_organization_id AND vr.status='final'
          AND vr.visit_date BETWEEN p_from_date AND p_to_date
      )),'[]'::jsonb),
    'territories',coalesce((SELECT jsonb_agg(to_jsonb(t)) FROM public.territories t
      WHERE t.organization_id=p_organization_id AND t.id IN (
        SELECT DISTINCT vr.territory_id FROM public.visit_reports vr
        WHERE vr.organization_id=p_organization_id AND vr.status='final'
          AND vr.visit_date BETWEEN p_from_date AND p_to_date AND vr.territory_id IS NOT NULL
      )),'[]'::jsonb),
    'territory_neighborhoods',coalesce((SELECT jsonb_agg(to_jsonb(tn)) FROM public.territory_neighborhoods tn
      WHERE tn.organization_id=p_organization_id AND tn.territory_id IN (
        SELECT DISTINCT vr.territory_id FROM public.visit_reports vr
        WHERE vr.organization_id=p_organization_id AND vr.status='final'
          AND vr.visit_date BETWEEN p_from_date AND p_to_date AND vr.territory_id IS NOT NULL
      )),'[]'::jsonb),
    'daily_missions',coalesce((SELECT jsonb_agg(to_jsonb(dm)) FROM public.daily_missions dm
      WHERE dm.organization_id=p_organization_id AND dm.id IN (
        SELECT DISTINCT vr.mission_id FROM public.visit_reports vr
        WHERE vr.organization_id=p_organization_id AND vr.status='final'
          AND vr.visit_date BETWEEN p_from_date AND p_to_date AND vr.mission_id IS NOT NULL
      )),'[]'::jsonb),
    'mission_stops',coalesce((SELECT jsonb_agg(to_jsonb(ms)) FROM public.mission_stops ms
      WHERE ms.organization_id=p_organization_id AND ms.id IN (
        SELECT DISTINCT vr.mission_stop_id FROM public.visit_reports vr
        WHERE vr.organization_id=p_organization_id AND vr.status='final'
          AND vr.visit_date BETWEEN p_from_date AND p_to_date AND vr.mission_stop_id IS NOT NULL
      )),'[]'::jsonb),
    'operation_events',coalesce((SELECT jsonb_agg(to_jsonb(oe)) FROM public.operation_events oe
      WHERE oe.organization_id=p_organization_id AND oe.operation_id IN (
        SELECT DISTINCT vr.operation_id FROM public.visit_reports vr
        WHERE vr.organization_id=p_organization_id AND vr.status='final'
          AND vr.visit_date BETWEEN p_from_date AND p_to_date AND vr.operation_id IS NOT NULL
      )),'[]'::jsonb)
  ) INTO v_related_tables;

  v_file_name:='taj-crm-visits-'||to_char(p_from_date,'YYYYMMDD')||'-'||to_char(p_to_date,'YYYYMMDD')||'.pdf';
  INSERT INTO public.generated_documents(
    id,organization_id,record_type,record_id,file_name,status,created_by,report_payload
  ) VALUES (
    v_id,p_organization_id,'section_report',v_id,v_file_name,'pending',auth.uid(),
    jsonb_build_object(
      'title',CASE WHEN p_from_date=p_to_date THEN 'گزارش ویزیت روزانه TAJ' ELSE 'گزارش ویزیت TAJ' END,
      'module','taj.crm','table_name','visit_reports','from_date',p_from_date,'to_date',p_to_date,
      'requested_at',now(),'requested_by',auth.uid(),'rows',v_rows,'related_tables',v_related_tables
    )
  );
  RETURN jsonb_build_object('document_id',v_id,'status','pending','row_count',jsonb_array_length(v_rows),'file_name',v_file_name);
END;
$function$;

REVOKE ALL ON FUNCTION public.request_taj_crm_report_pdf(uuid,date,date,boolean) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.request_taj_crm_report_pdf(uuid,date,date,boolean) TO authenticated;

CREATE OR REPLACE FUNCTION public.request_taj_sales_report_pdf(
  p_organization_id uuid,
  p_from_date date,
  p_to_date date,
  p_cafe_id uuid DEFAULT NULL,
  p_confirm boolean DEFAULT false
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path='pg_catalog','public','auth','private','pg_temp'
AS $function$
DECLARE
  v_rows jsonb;
  v_items jsonb;
  v_ids uuid[];
  v_customer_name text;
  v_id uuid := gen_random_uuid();
  v_file_name text;
  v_title text;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'AUTH_REQUIRED' USING errcode='28000'; END IF;
  IF p_confirm IS DISTINCT FROM true THEN RAISE EXCEPTION 'FINAL_CONFIRMATION_REQUIRED'; END IF;
  IF NOT private.is_org_member(p_organization_id) THEN RAISE EXCEPTION 'ORGANIZATION_ACCESS_DENIED' USING errcode='42501'; END IF;
  IF NOT private.can_manage_org(p_organization_id) THEN RAISE EXCEPTION 'SALES_REPORT_MANAGER_PERMISSION_REQUIRED' USING errcode='42501'; END IF;
  IF p_from_date IS NULL OR p_to_date IS NULL OR p_to_date < p_from_date OR p_to_date-p_from_date > 366 THEN
    RAISE EXCEPTION 'INVALID_REPORT_DATE_RANGE' USING errcode='22023';
  END IF;
  IF p_cafe_id IS NOT NULL THEN
    SELECT name INTO v_customer_name FROM public.cafes
    WHERE id=p_cafe_id AND organization_id=p_organization_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'CUSTOMER_NOT_FOUND' USING errcode='P0002'; END IF;
  END IF;
  IF NOT private.can_export_module_table('taj.sales','invoices',p_organization_id) THEN
    RAISE EXCEPTION 'REPORT_SOURCE_NOT_ALLOWED_FOR_MODULE' USING errcode='42501';
  END IF;

  SELECT coalesce(array_agg(x.id),'{}'::uuid[]),
         coalesce(jsonb_agg(to_jsonb(x) ORDER BY x.issue_date,x.invoice_number),'[]'::jsonb)
  INTO v_ids,v_rows
  FROM (
    SELECT id,invoice_number,cafe_id,customer_name_snapshot,manager_name_snapshot,phone_snapshot,
           issue_date,delivery_date,currency,subtotal,discount,tax,total
    FROM public.invoices
    WHERE organization_id=p_organization_id AND status='final'
      AND issue_date BETWEEN p_from_date AND p_to_date
      AND (p_cafe_id IS NULL OR cafe_id=p_cafe_id)
    ORDER BY issue_date,invoice_number
    LIMIT 500
  ) x;
  IF coalesce(cardinality(v_ids),0)=0 THEN RAISE EXCEPTION 'NO_VISIBLE_ROWS_TO_EXPORT'; END IF;

  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'invoice_id',ii.invoice_id,'invoice_number',inv.invoice_number,
    'customer_name_snapshot',inv.customer_name_snapshot,
    'product_name_snapshot',ii.product_name_snapshot,'quantity',ii.quantity,'unit',ii.unit,
    'unit_price',ii.unit_price,'line_total',ii.line_total,'currency',inv.currency,
    'sort_order',ii.sort_order
  ) ORDER BY inv.issue_date,inv.invoice_number,ii.sort_order),'[]'::jsonb)
  INTO v_items
  FROM public.invoice_items ii
  JOIN public.invoices inv ON inv.id=ii.invoice_id AND inv.organization_id=p_organization_id
  WHERE ii.invoice_id=ANY(v_ids);

  v_title:=CASE WHEN p_cafe_id IS NOT NULL
    THEN 'گزارش فروش مشتری: '||coalesce(v_customer_name,'مشتری')
    WHEN p_from_date=p_to_date THEN 'گزارش فروش روزانه TAJ'
    ELSE 'گزارش فروش TAJ'
  END;
  v_file_name:='taj-sales-'||to_char(p_from_date,'YYYYMMDD')||'-'||to_char(p_to_date,'YYYYMMDD')||
    CASE WHEN p_cafe_id IS NOT NULL THEN '-customer' ELSE '' END||'.pdf';
  INSERT INTO public.generated_documents(
    id,organization_id,record_type,record_id,file_name,status,created_by,report_payload
  ) VALUES (
    v_id,p_organization_id,'section_report',v_id,v_file_name,'pending',auth.uid(),
    jsonb_build_object(
      'title',v_title,'module','taj.sales','table_name','invoices',
      'from_date',p_from_date,'to_date',p_to_date,'cafe_id',p_cafe_id,
      'requested_at',now(),'requested_by',auth.uid(),'rows',v_rows,'items',v_items
    )
  );
  RETURN jsonb_build_object('document_id',v_id,'status','pending',
    'row_count',jsonb_array_length(v_rows),'item_count',jsonb_array_length(v_items),'file_name',v_file_name);
END;
$function$;

REVOKE ALL ON FUNCTION public.request_taj_sales_report_pdf(uuid,date,date,uuid,boolean) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.request_taj_sales_report_pdf(uuid,date,date,uuid,boolean) TO authenticated;
