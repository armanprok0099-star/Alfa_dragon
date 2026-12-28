-- Keep invoice PDF document creation restricted to organization managers.
-- Merge invoice-specific checks into the single permissive insert policy so
-- the general organization-write policy cannot OR-bypass manager authorization.

drop policy if exists generated_documents_invoice_pdf_insert on public.generated_documents;
drop policy if exists generated_documents_org_insert on public.generated_documents;

create policy generated_documents_org_insert on public.generated_documents
  for insert to authenticated
  with check (
    (
      record_type = 'invoice'
      and created_by = (select auth.uid())
      and private.can_manage_org(organization_id)
      and exists (
        select 1
        from public.invoices i
        where i.id = generated_documents.record_id
          and i.organization_id = generated_documents.organization_id
          and i.status = 'final'
          and i.cafe_id is not null
          and exists (
            select 1
            from public.cafes c
            where c.id = i.cafe_id
              and c.organization_id = i.organization_id
          )
      )
    )
    or (
      record_type is distinct from 'invoice'
      and (
        private.can_write_org(organization_id)
        or (
          record_type = 'section_report'
          and private.is_org_member(organization_id)
          and created_by = (select auth.uid())
        )
      )
    )
  );
