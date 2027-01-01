-- Keep the atomic TAJ invoice write guards transaction-scoped without
-- re-evaluating current_setting() for every row scanned by RLS.
-- Semantics and write authorization remain unchanged.
-- Branch-only until a separately approved production release.

alter policy invoice_items_atomic_insert_guard
on public.invoice_items
with check (
  (coalesce((select current_setting('app.taj_sales_write', true)), '') = 'on')
  and private.can_write_org(organization_id)
);

alter policy invoice_items_atomic_update_guard
on public.invoice_items
using (
  (coalesce((select current_setting('app.taj_sales_write', true)), '') = 'on')
  and private.can_write_org(organization_id)
)
with check (
  (coalesce((select current_setting('app.taj_sales_write', true)), '') = 'on')
  and private.can_write_org(organization_id)
);

alter policy invoices_atomic_insert_guard
on public.invoices
with check (
  (coalesce((select current_setting('app.taj_sales_write', true)), '') = 'on')
  and private.can_write_org(organization_id)
);

alter policy invoices_atomic_update_guard
on public.invoices
using (
  (coalesce((select current_setting('app.taj_sales_write', true)), '') = 'on')
  and private.can_write_org(organization_id)
)
with check (
  (coalesce((select current_setting('app.taj_sales_write', true)), '') = 'on')
  and private.can_write_org(organization_id)
);
