-- Atomic TAJ sales invoice workflow with immutable price-version snapshots.
-- Branch-only migration: do not apply to production before reviewed approval.

alter table public.invoices
  add column if not exists operation_id uuid;

create unique index if not exists invoices_org_operation_id_uidx
  on public.invoices (organization_id, operation_id)
  where operation_id is not null;

alter table public.invoice_items
  add column if not exists price_version_id uuid;

do $constraints$
begin
  if not exists (select 1 from pg_constraint where conrelid='public.invoice_items'::regclass and conname='invoice_items_price_version_id_fkey') then
    alter table public.invoice_items
      add constraint invoice_items_price_version_id_fkey
      foreign key (price_version_id) references public.product_price_versions(id) on delete restrict not valid;
  end if;
end;
$constraints$;

alter table public.invoice_items validate constraint invoice_items_price_version_id_fkey;
alter table public.invoice_items alter column price_version_id set not null;

-- Prevent generic table writes from bypassing the atomic invoice RPC.
alter table public.invoices enable row level security;
alter table public.invoice_items enable row level security;

drop policy if exists invoices_atomic_insert_guard on public.invoices;
create policy invoices_atomic_insert_guard on public.invoices as restrictive
  for insert to authenticated
  with check (coalesce(current_setting('app.taj_sales_write',true),'')='on' and private.can_write_org(organization_id));
drop policy if exists invoices_atomic_update_guard on public.invoices;
create policy invoices_atomic_update_guard on public.invoices as restrictive
  for update to authenticated
  using (coalesce(current_setting('app.taj_sales_write',true),'')='on' and private.can_write_org(organization_id))
  with check (coalesce(current_setting('app.taj_sales_write',true),'')='on' and private.can_write_org(organization_id));
drop policy if exists invoices_no_delete_guard on public.invoices;
create policy invoices_no_delete_guard on public.invoices as restrictive
  for delete to authenticated using (false);

drop policy if exists invoice_items_atomic_insert_guard on public.invoice_items;
create policy invoice_items_atomic_insert_guard on public.invoice_items as restrictive
  for insert to authenticated
  with check (coalesce(current_setting('app.taj_sales_write',true),'')='on' and private.can_write_org(organization_id));
drop policy if exists invoice_items_atomic_update_guard on public.invoice_items;
create policy invoice_items_atomic_update_guard on public.invoice_items as restrictive
  for update to authenticated
  using (coalesce(current_setting('app.taj_sales_write',true),'')='on' and private.can_write_org(organization_id))
  with check (coalesce(current_setting('app.taj_sales_write',true),'')='on' and private.can_write_org(organization_id));
drop policy if exists invoice_items_no_delete_guard on public.invoice_items;
create policy invoice_items_no_delete_guard on public.invoice_items as restrictive
  for delete to authenticated using (false);

create or replace function public.alfa_dragon_commit_invoice(
  p_organization_id uuid,
  p_operation_id uuid,
  p_cafe_id uuid,
  p_issue_date date,
  p_delivery_date date,
  p_discount numeric,
  p_tax numeric,
  p_notes text,
  p_items jsonb,
  p_confirm boolean default false
)
returns jsonb
language plpgsql
security invoker
set search_path = 'pg_catalog','public','private'
as $function$
declare
  v_actor uuid := auth.uid();
  v_org uuid := p_organization_id;
  v_cafe public.cafes%rowtype;
  v_contact public.customer_contacts%rowtype;
  v_invoice_id uuid;
  v_invoice_number bigint;
  v_invoice public.invoices%rowtype;
  v_item jsonb;
  v_product public.products%rowtype;
  v_price public.product_price_versions%rowtype;
  v_product_id uuid;
  v_price_version_id uuid;
  v_quantity numeric;
  v_line_total numeric;
  v_subtotal numeric := 0;
  v_currency text;
  v_index integer := 0;
  v_existing public.invoices%rowtype;
  v_items jsonb;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_confirm is distinct from true then raise exception 'FINAL_CONFIRMATION_REQUIRED' using errcode='22023'; end if;
  if v_org is null or not private.can_write_org(v_org) then raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501'; end if;
  perform set_config('app.taj_sales_write','on',true);
  if p_operation_id is null then raise exception 'OPERATION_ID_REQUIRED' using errcode='22023'; end if;
  if p_cafe_id is null then raise exception 'INVOICE_CUSTOMER_REQUIRED' using errcode='22023'; end if;
  if p_issue_date is null or p_delivery_date is null or p_delivery_date < p_issue_date then
    raise exception 'INVOICE_DATES_INVALID' using errcode='22023';
  end if;
  if coalesce(p_discount,0) < 0 or coalesce(p_tax,0) < 0 then
    raise exception 'INVOICE_ADJUSTMENTS_INVALID' using errcode='22023';
  end if;
  if p_items is null or jsonb_typeof(p_items) is distinct from 'array' then
    raise exception 'INVOICE_ITEMS_REQUIRED' using errcode='22023';
  end if;
  if jsonb_array_length(p_items) < 1 or jsonb_array_length(p_items) > 50 then
    raise exception 'INVOICE_ITEMS_REQUIRED' using errcode='22023';
  end if;

  perform pg_advisory_xact_lock(hashtextextended(v_org::text || ':' || p_operation_id::text,0));
  select * into v_existing from public.invoices
   where organization_id=v_org and operation_id=p_operation_id;
  if found then
    select coalesce(jsonb_agg(to_jsonb(ii) order by ii.sort_order,ii.created_at),'[]'::jsonb)
      into v_items from public.invoice_items ii
     where ii.invoice_id=v_existing.id and ii.organization_id=v_org;
    return jsonb_build_object('saved',true,'idempotent_replay',true,'invoice',to_jsonb(v_existing),'items',v_items);
  end if;

  select * into v_cafe from public.cafes
   where id=p_cafe_id and organization_id=v_org and archived_at is null;
  if not found then raise exception 'INVOICE_CUSTOMER_NOT_FOUND' using errcode='P0002'; end if;

  select * into v_contact from public.customer_contacts
   where cafe_id=v_cafe.id and organization_id=v_org and is_primary=true
   order by created_at,id limit 1;

  perform pg_advisory_xact_lock(hashtextextended('alfa_dragon_global_invoice_number',0));
  select coalesce(max(invoice_number),0)+1 into v_invoice_number from public.invoices;

  insert into public.invoices(
    invoice_number,cafe_id,customer_name_snapshot,manager_name_snapshot,phone_snapshot,
    issue_date,delivery_date,status,currency,subtotal,discount,tax,total,notes,
    operation_id,organization_id,created_by,updated_by
  ) values (
    v_invoice_number,v_cafe.id,v_cafe.name,v_contact.full_name,
    coalesce(v_contact.phone,v_cafe.phone),p_issue_date,p_delivery_date,'draft',null,
    0,coalesce(p_discount,0),coalesce(p_tax,0),0,nullif(btrim(p_notes), ''),
    p_operation_id,v_org,v_actor,v_actor
  ) returning id into v_invoice_id;

  for v_item in select value from jsonb_array_elements(p_items) loop
    v_index := v_index + 1;
    begin
      v_product_id := nullif(v_item->>'product_id','')::uuid;
      v_price_version_id := nullif(v_item->>'price_version_id','')::uuid;
      v_quantity := nullif(v_item->>'quantity','')::numeric;
    exception when others then
      raise exception 'INVOICE_ITEM_INVALID' using errcode='22023';
    end;
    if v_product_id is null or v_price_version_id is null or v_quantity is null or v_quantity <= 0 then
      raise exception 'INVOICE_ITEM_INVALID' using errcode='22023';
    end if;

    select * into v_product from public.products
     where id=v_product_id and organization_id=v_org and is_active=true;
    if not found then raise exception 'INVOICE_PRODUCT_NOT_FOUND_OR_INACTIVE' using errcode='P0002'; end if;

    select * into v_price from public.product_price_versions
     where id=v_price_version_id and product_id=v_product_id and organization_id=v_org
       and is_current=true and unit='kg'
       and effective_from <= p_issue_date
       and (effective_to is null or effective_to >= p_issue_date)
     for share;
    if not found then raise exception 'INVOICE_PRICE_VERSION_NOT_CURRENT_OR_OUT_OF_DATE' using errcode='22023'; end if;
    if v_price.currency is null or btrim(v_price.currency)='' then
      raise exception 'INVOICE_PRICE_CURRENCY_REQUIRED' using errcode='22023';
    end if;
    if v_currency is null then
      v_currency := v_price.currency;
      update public.invoices set currency=v_currency where id=v_invoice_id and organization_id=v_org;
    elsif v_currency <> v_price.currency then
      raise exception 'INVOICE_MIXED_CURRENCIES_NOT_ALLOWED' using errcode='22023';
    end if;

    v_line_total := round(v_quantity * v_price.price,2);
    v_subtotal := v_subtotal + v_line_total;
    insert into public.invoice_items(
      invoice_id,product_id,price_version_id,product_name_snapshot,quantity,unit,
      unit_price,line_total,sort_order,organization_id,created_by,updated_by
    ) values (
      v_invoice_id,v_product.id,v_price.id,v_product.name,v_quantity,'kg',
      v_price.price,v_line_total,v_index,v_org,v_actor,v_actor
    );
  end loop;

  if coalesce(p_discount,0) > v_subtotal then
    raise exception 'INVOICE_DISCOUNT_EXCEEDS_SUBTOTAL' using errcode='22023';
  end if;

  update public.invoices
     set status='final',finalized_at=now(),updated_at=now(),updated_by=v_actor
   where id=v_invoice_id and organization_id=v_org;
  if not found then raise exception 'INVOICE_FINALIZATION_FAILED' using errcode='40001'; end if;

  select * into v_invoice from public.invoices where id=v_invoice_id and organization_id=v_org;
  select coalesce(jsonb_agg(to_jsonb(ii) order by ii.sort_order,ii.created_at),'[]'::jsonb)
    into v_items from public.invoice_items ii
   where ii.invoice_id=v_invoice_id and ii.organization_id=v_org;

  if v_invoice.subtotal <> v_subtotal or v_invoice.total <> (v_subtotal-coalesce(p_discount,0)+coalesce(p_tax,0)) then
    raise exception 'INVOICE_TOTAL_RECONCILIATION_FAILED' using errcode='40001';
  end if;

  return jsonb_build_object('saved',true,'idempotent_replay',false,'invoice',to_jsonb(v_invoice),'items',v_items);
end;
$function$;

revoke all on function public.alfa_dragon_commit_invoice(uuid,uuid,uuid,date,date,numeric,numeric,text,jsonb,boolean) from public,anon;
grant execute on function public.alfa_dragon_commit_invoice(uuid,uuid,uuid,date,date,numeric,numeric,text,jsonb,boolean) to authenticated;
