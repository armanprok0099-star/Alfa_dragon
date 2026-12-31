-- Permit the approved TAJ CRM RPC's follow-up trigger to create its one
-- linked operational mission for a TAJ operator. This does not grant general
-- mission creation, update, or delete access to TAJ operators.
--
-- The source follow-up must already exist, belong to the same organization,
-- be open, be created by the current actor, and carry the exact same deadline.
-- Existing organization membership and the restrictive TAJ-only module guard
-- remain in force.

DROP POLICY IF EXISTS taj_operator_crm_followup_mission_insert
ON public.operational_missions;

CREATE POLICY taj_operator_crm_followup_mission_insert
ON public.operational_missions
AS PERMISSIVE
FOR INSERT
TO authenticated
WITH CHECK (
  coalesce((select auth.jwt()->'app_metadata'->>'dashboard_role'), '') = 'taj_operator'
  AND source_module = 'taj'
  AND source_submodule = 'taj.crm'
  AND source_record_type = 'customer_followups'
  AND source_record_id IS NOT NULL
  AND created_by = (select auth.uid())
  AND assigned_to = (select auth.uid())
  AND EXISTS (
    SELECT 1
    FROM public.organization_members om
    WHERE om.organization_id = operational_missions.organization_id
      AND om.user_id = (select auth.uid())
      AND om.status = 'active'
      AND om.role IN ('owner','admin','member')
  )
  AND EXISTS (
    SELECT 1
    FROM public.customer_followups f
    WHERE f.id = operational_missions.source_record_id
      AND f.organization_id = operational_missions.organization_id
      AND f.created_by = (select auth.uid())
      AND f.status = 'open'
      AND f.due_at = operational_missions.deadline_at
  )
);

COMMENT ON POLICY taj_operator_crm_followup_mission_insert
ON public.operational_missions
IS 'Allows a TAJ operator to insert only the exact organization-scoped operational mission generated from their own open CRM customer_followup; no general mission writes.';
