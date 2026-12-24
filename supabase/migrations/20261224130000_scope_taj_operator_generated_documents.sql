-- Restrict the shared generated_documents table to TAJ document types for TAJ operators.
-- Existing permissive organization policies still apply; this restrictive policy
-- prevents organization membership from exposing ALFA/GROWTH documents.
DROP POLICY IF EXISTS generated_documents_taj_operator_module_scope_guard
ON public.generated_documents;

CREATE POLICY generated_documents_taj_operator_module_scope_guard
ON public.generated_documents
AS RESTRICTIVE
FOR ALL
TO authenticated
USING (
  coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR record_type IN (
    'cafe',
    'customer_contact',
    'territory',
    'product',
    'product_price',
    'daily_mission',
    'invoice',
    'visit_report',
    'customer_followup'
  )
  OR (
    record_type = 'section_report'
    AND (
      coalesce(report_payload->>'module','') = 'taj'
      OR coalesce(report_payload->>'module','') LIKE 'taj.%'
    )
  )
  OR (
    record_type = 'operational_mission'
    AND EXISTS (
      SELECT 1
      FROM public.operational_missions m
      WHERE m.id = generated_documents.record_id
        AND m.organization_id = generated_documents.organization_id
        AND m.source_module = 'taj'
    )
  )
)
WITH CHECK (
  coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR record_type IN (
    'cafe',
    'customer_contact',
    'territory',
    'product',
    'product_price',
    'daily_mission',
    'invoice',
    'visit_report',
    'customer_followup'
  )
  OR (
    record_type = 'section_report'
    AND (
      coalesce(report_payload->>'module','') = 'taj'
      OR coalesce(report_payload->>'module','') LIKE 'taj.%'
    )
  )
  OR (
    record_type = 'operational_mission'
    AND EXISTS (
      SELECT 1
      FROM public.operational_missions m
      WHERE m.id = generated_documents.record_id
        AND m.organization_id = generated_documents.organization_id
        AND m.source_module = 'taj'
    )
  )
);

COMMENT ON POLICY generated_documents_taj_operator_module_scope_guard
ON public.generated_documents
IS 'Restricts TAJ operator accounts to TAJ PDFs and TAJ section reports.';


-- Root-level TAJ reports are part of the TAJ workspace, not a separate module.
ALTER POLICY generated_documents_taj_operator_section_scope
ON public.generated_documents
USING (
  coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR record_type <> 'section_report'
  OR coalesce(report_payload->>'module','') = 'taj'
  OR coalesce(report_payload->>'module','') LIKE 'taj.%'
);

ALTER POLICY generated_documents_taj_operator_section_insert_scope
ON public.generated_documents
WITH CHECK (
  coalesce(((select auth.jwt())->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR record_type <> 'section_report'
  OR coalesce(report_payload->>'module','') = 'taj'
  OR coalesce(report_payload->>'module','') LIKE 'taj.%'
);
