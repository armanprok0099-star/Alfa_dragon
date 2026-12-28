-- Finalized TAJ CRM reports are editable only by organization managers.
-- TAJ staff can still create reports and promote draft rows through the controlled CRM RPC.
-- This is a branch migration only; do not apply to production before the user's release approval.

drop policy if exists visit_reports_org_update on public.visit_reports;

create policy visit_reports_org_update
on public.visit_reports
for update
to authenticated
using (
  private.can_write_taj_crm_org(organization_id)
  and (
    status <> 'final'
    or private.can_manage_org(organization_id)
  )
)
with check (
  private.can_write_taj_crm_org(organization_id)
);

comment on policy visit_reports_org_update on public.visit_reports is
'Members may update draft CRM reports through the authorized CRM workflow; finalized reports are updateable only by organization managers.';
