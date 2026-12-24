begin;

-- Keep TAJ staff notifications inside the TAJ module boundary.
-- Existing permissive organization policies remain in place; this restrictive
-- policy is ANDed with them, so an organization membership alone is not enough.
drop policy if exists notifications_taj_operator_module_scope_guard on public.notifications;
create policy notifications_taj_operator_module_scope_guard
on public.notifications
as restrictive
for all
to authenticated
using (
  coalesce(auth.jwt() -> 'app_metadata' ->> 'dashboard_role', '') <> 'taj_operator'
  or source_module = 'taj'
)
with check (
  coalesce(auth.jwt() -> 'app_metadata' ->> 'dashboard_role', '') <> 'taj_operator'
  or source_module = 'taj'
);

comment on policy notifications_taj_operator_module_scope_guard on public.notifications
is 'Restricts TAJ operator accounts to TAJ-origin notifications.';

-- Generated PDFs share one table across TAJ, ALFA and GROWTH. Scope the shared
-- table by document type and source record, not only by organization membership.
drop policy if exists generated_documents_taj_operator_module_scope_guard on public.generated_documents;
create policy generated_documents_taj_operator_module_scope_guard
on public.generated_documents
as restrictive
for all
to authenticated
using (
  coalesce(auth.jwt() -> 'app_metadata' ->> 'dashboard_role', '') <> 'taj_operator'
  or record_type in (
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
  or (
    record_type = 'section_report'
    and (
      coalesce(report_payload ->> 'module', '') = 'taj'
      or coalesce(report_payload ->> 'module', '') like 'taj.%'
    )
  )
  or (
    record_type = 'operational_mission'
    and exists (
      select 1
      from public.operational_missions m
      where m.id = generated_documents.record_id
        and m.organization_id = generated_documents.organization_id
        and m.source_module = 'taj'
    )
  )
)
with check (
  coalesce(auth.jwt() -> 'app_metadata' ->> 'dashboard_role', '') <> 'taj_operator'
  or record_type in (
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
  or (
    record_type = 'section_report'
    and (
      coalesce(report_payload ->> 'module', '') = 'taj'
      or coalesce(report_payload ->> 'module', '') like 'taj.%'
    )
  )
  or (
    record_type = 'operational_mission'
    and exists (
      select 1
      from public.operational_missions m
      where m.id = generated_documents.record_id
        and m.organization_id = generated_documents.organization_id
        and m.source_module = 'taj'
    )
  )
);

comment on policy generated_documents_taj_operator_module_scope_guard on public.generated_documents
is 'Restricts TAJ operator accounts to TAJ PDFs and TAJ section reports.';

commit;
