-- Enforce the agreed kg-only price basis for TAJ products and invoice lines.
-- Branch-only migration: do not apply to production before reviewed approval.
-- Existing production rows were inspected: product defaults and price versions are kg;
-- invoice_items currently has no rows. Historical data is not rewritten.

alter table public.products alter column default_unit set default 'kg';
alter table public.product_price_versions alter column unit set default 'kg';
alter table public.invoice_items alter column unit set default 'kg';

do $constraints$
begin
  if not exists (select 1 from pg_constraint where conrelid='public.products'::regclass and conname='products_default_unit_kg_chk') then
    alter table public.products add constraint products_default_unit_kg_chk check (default_unit='kg') not valid;
  end if;
  if not exists (select 1 from pg_constraint where conrelid='public.product_price_versions'::regclass and conname='product_price_versions_unit_kg_chk') then
    alter table public.product_price_versions add constraint product_price_versions_unit_kg_chk check (unit='kg') not valid;
  end if;
  if not exists (select 1 from pg_constraint where conrelid='public.invoice_items'::regclass and conname='invoice_items_unit_kg_chk') then
    alter table public.invoice_items add constraint invoice_items_unit_kg_chk check (unit='kg') not valid;
  end if;
end;
$constraints$;

alter table public.products validate constraint products_default_unit_kg_chk;
alter table public.product_price_versions validate constraint product_price_versions_unit_kg_chk;
alter table public.invoice_items validate constraint invoice_items_unit_kg_chk;
