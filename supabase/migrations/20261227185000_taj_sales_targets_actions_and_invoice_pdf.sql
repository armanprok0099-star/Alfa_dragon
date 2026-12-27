-- Expose the operational sources required by the CRM profile and overdue action panel.
UPDATE public.dashboard_workflows w
SET source_tables=ARRAY(
      SELECT DISTINCT t FROM unnest(COALESCE(w.source_tables,ARRAY[]::text[])||
        ARRAY['cafes','customer_contacts','customer_followups','visit_reports','invoices','invoice_items',
              'operational_missions','daily_missions','mission_stops','territories','notifications']::text[]) AS t
      ORDER BY t
    ),
    workflow=jsonb_set(
      COALESCE(w.workflow,'{}'::jsonb),
      '{operational_contract,read_tables}',
      (
        SELECT to_jsonb(array_agg(DISTINCT t ORDER BY t))
        FROM unnest(
          COALESCE(ARRAY(SELECT jsonb_array_elements_text(COALESCE(w.workflow#>'{operational_contract,read_tables}','[]'::jsonb))),ARRAY[]::text[])||
          ARRAY['cafes','customer_contacts','customer_followups','visit_reports','invoices','invoice_items',
                'operational_missions','daily_missions','mission_stops','territories','notifications']::text[]
        ) AS t
      ),true
    ),
    workflow_version=workflow_version+1,
    updated_at=now()
WHERE w.module_key='taj.crm' AND w.is_enabled=true;

-- TAJ monthly sales target, scheduled target reminders, customer action queue, and invoice-only PDF requests.
-- Branch-only migration. Production application requires the user's final release approval.

create table if not exists public.taj_sales_targets (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete restrict,
  user_id uuid not null references auth.users(id) on delete cascade,
  jalali_year integer not null check (jalali_year between 1200 and 1600),
  jalali_month integer not null check (jalali_month between 1 and 12),
  month_start date not null,
  next_month_start date not null,
  target_amount_toman numeric(18,0) not null check (target_amount_toman > 0),
  check (next_month_start > month_start),
  is_enabled boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (organization_id,user_id,jalali_year,jalali_month)
);

alter table public.taj_sales_targets enable row level security;
grant select,insert,update on public.taj_sales_targets to authenticated;
drop policy if exists taj_sales_targets_member_select on public.taj_sales_targets;
create policy taj_sales_targets_member_select on public.taj_sales_targets
  for select to authenticated
  using (user_id=(select auth.uid()) and private.is_org_member(organization_id));
drop policy if exists taj_sales_targets_member_insert on public.taj_sales_targets;
create policy taj_sales_targets_member_insert on public.taj_sales_targets
  for insert to authenticated
  with check (user_id=(select auth.uid()) and private.can_write_org(organization_id));
drop policy if exists taj_sales_targets_member_update on public.taj_sales_targets;
create policy taj_sales_targets_member_update on public.taj_sales_targets
  for update to authenticated
  using (user_id=(select auth.uid()) and private.can_write_org(organization_id))
  with check (user_id=(select auth.uid()) and private.can_write_org(organization_id));
drop policy if exists taj_sales_targets_no_delete on public.taj_sales_targets;
create policy taj_sales_targets_no_delete on public.taj_sales_targets
  for delete to authenticated using (false);

-- A dedupe key lets the existing minute-based push dispatcher safely enqueue one target reminder per day.
alter table public.notifications add column if not exists dedupe_key text;
create unique index if not exists notifications_dedupe_key_uidx
  on public.notifications(dedupe_key) where dedupe_key is not null;


create or replace function public.get_taj_sales_target_progress(
  p_organization_id uuid,p_start_date date,p_next_date date,p_today date
)
returns jsonb
language plpgsql
security invoker
set search_path='pg_catalog','public','auth','private','pg_temp'
as $function$
declare
  v_month_total numeric(18,2);
  v_today_total numeric(18,2);
  v_unsupported_count bigint;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_organization_id is null or not private.is_org_member(p_organization_id) then
    raise exception 'ORGANIZATION_ACCESS_DENIED' using errcode='42501';
  end if;
  if p_start_date is null or p_next_date is null or p_today is null
     or p_next_date<=p_start_date or p_today<p_start_date or p_today>=p_next_date then
    raise exception 'INVALID_TEHRAN_MONTH_RANGE' using errcode='22023';
  end if;

  select
    coalesce(sum(case
      when upper(coalesce(currency,'TOMAN'))='IRR' then total/10
      when upper(coalesce(currency,'TOMAN')) in ('TOMAN','IRT') then total
      else 0
    end),0),
    coalesce(sum(case when issue_date=p_today then case
      when upper(coalesce(currency,'TOMAN'))='IRR' then total/10
      when upper(coalesce(currency,'TOMAN')) in ('TOMAN','IRT') then total
      else 0
    end else 0 end),0),
    count(*) filter(where upper(coalesce(currency,'TOMAN')) not in ('IRR','TOMAN','IRT'))
  into v_month_total,v_today_total,v_unsupported_count
  from public.invoices
  where organization_id=p_organization_id
    and cafe_id is not null
    and status='final'
    and issue_date>=p_start_date
    and issue_date<p_next_date;

  return jsonb_build_object(
    'month_total_toman',v_month_total,
    'today_total_toman',v_today_total,
    'unsupported_currency_count',v_unsupported_count
  );
end;
$function$;
revoke all on function public.get_taj_sales_target_progress(uuid,date,date,date) from public,anon;
grant execute on function public.get_taj_sales_target_progress(uuid,date,date,date) to authenticated;

-- Server-side aggregation avoids client row limits and counts only finalized invoices tied to a real customer.
create or replace function public.get_taj_sales_target_progress(
  p_organization_id uuid,
  p_start_date date,
  p_next_date date,
  p_today date
)
returns jsonb
language plpgsql
security invoker
set search_path='pg_catalog','public','auth','private','pg_temp'
as $function$
declare
  v_month_total numeric(18,2);
  v_today_total numeric(18,2);
  v_unsupported integer;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_organization_id is null or p_start_date is null or p_next_date is null or p_today is null
     or p_next_date<=p_start_date or p_next_date-p_start_date>32
     or p_today<p_start_date or p_today>=p_next_date then
    raise exception 'INVALID_JALALI_MONTH_RANGE' using errcode='22023';
  end if;
  if not private.is_org_member(p_organization_id) then
    raise exception 'ORGANIZATION_ACCESS_DENIED' using errcode='42501';
  end if;

  select
    coalesce(sum(case
      when upper(coalesce(i.currency,'TOMAN'))='IRR' then i.total/10
      when upper(coalesce(i.currency,'TOMAN')) in ('TOMAN','IRT') then i.total
      else 0
    end),0),
    coalesce(sum(case
      when i.issue_date=p_today and upper(coalesce(i.currency,'TOMAN'))='IRR' then i.total/10
      when i.issue_date=p_today and upper(coalesce(i.currency,'TOMAN')) in ('TOMAN','IRT') then i.total
      else 0
    end),0),
    count(*) filter(where upper(coalesce(i.currency,'TOMAN')) not in ('IRR','TOMAN','IRT'))
  into v_month_total,v_today_total,v_unsupported
  from public.invoices i
  where i.organization_id=p_organization_id
    and i.status='final'
    and i.cafe_id is not null
    and i.issue_date>=p_start_date
    and i.issue_date<p_next_date;

  return jsonb_build_object(
    'month_total_toman',v_month_total,
    'today_total_toman',v_today_total,
    'unsupported_currency_count',v_unsupported
  );
end;
$function$;

revoke all on function public.get_taj_sales_target_progress(uuid,date,date,date) from public,anon;
grant execute on function public.get_taj_sales_target_progress(uuid,date,date,date) to authenticated;

-- The invoice PDF request creates a document only for a final invoice visible to the authenticated member.
drop policy if exists generated_documents_invoice_pdf_insert on public.generated_documents;
create policy generated_documents_invoice_pdf_insert on public.generated_documents
  for insert to authenticated
  with check (
    record_type='invoice'
    and created_by=(select auth.uid())
    and private.is_org_member(organization_id)
    and exists (
      select 1 from public.invoices i
      where i.id=generated_documents.record_id
        and i.organization_id=generated_documents.organization_id
        and i.status='final'
        and i.cafe_id is not null
        and exists(select 1 from public.cafes c where c.id=i.cafe_id and c.organization_id=i.organization_id)
    )
  );

create or replace function public.request_taj_invoice_pdf(p_invoice_id uuid)
returns jsonb
language plpgsql
security invoker
set search_path='pg_catalog','public','auth','private','pg_temp'
as $function$
declare
  v_invoice public.invoices%rowtype;
  v_document public.generated_documents%rowtype;
  v_id uuid;
  v_file_name text;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_invoice_id is null then raise exception 'INVOICE_ID_REQUIRED' using errcode='22023'; end if;

  select * into v_invoice
  from public.invoices
  where id=p_invoice_id and status='final';
  if not found then raise exception 'FINAL_INVOICE_NOT_FOUND' using errcode='P0002'; end if;
  if not private.is_org_member(v_invoice.organization_id) then
    raise exception 'ORGANIZATION_ACCESS_DENIED' using errcode='42501';
  end if;
  if v_invoice.cafe_id is null or not exists(
    select 1 from public.cafes c where c.id=v_invoice.cafe_id and c.organization_id=v_invoice.organization_id
  ) then
    raise exception 'INVOICE_CUSTOMER_REQUIRED' using errcode='22023';
  end if;

  select * into v_document
  from public.generated_documents
  where record_type='invoice'
    and record_id=v_invoice.id
    and organization_id=v_invoice.organization_id
    and created_by=auth.uid()
    and status in ('pending','ready')
  order by created_at desc
  limit 1;
  if found then
    return jsonb_build_object('document_id',v_document.id,'status',v_document.status,'file_name',v_document.file_name);
  end if;

  v_id:=gen_random_uuid();
  v_file_name:='taj-invoice-'||v_invoice.invoice_number||'-'||to_char(v_invoice.issue_date,'YYYYMMDD')||'.pdf';
  insert into public.generated_documents(
    id,record_type,record_id,organization_id,file_name,status,created_by
  ) values (
    v_id,'invoice',v_invoice.id,v_invoice.organization_id,v_file_name,'pending',auth.uid()
  );
  return jsonb_build_object('document_id',v_id,'status','pending','file_name',v_file_name);
end;
$function$;

revoke all on function public.request_taj_invoice_pdf(uuid) from public,anon;
grant execute on function public.request_taj_invoice_pdf(uuid) to authenticated;

-- Dedicated TAJ action/overdue queue; read-only by design.
insert into public.dashboard_modules(module_key,title,is_enabled,sort_order,parent_key)
values('taj.actions','اقدامات و پیگیری‌ها',true,6,'taj')
on conflict(module_key) do update set
  title=excluded.title,is_enabled=true,sort_order=excluded.sort_order,parent_key=excluded.parent_key,updated_at=now();

insert into public.dashboard_workflows(module_key,workflow_version,navigation_mode,write_policy,workflow,source_tables,is_enabled)
values(
  'taj.actions',1,'in_place','read_only',
  jsonb_build_object(
    'operational_contract',jsonb_build_object(
      'read_tables',jsonb_build_array('cafes','customer_followups','operational_missions','daily_missions','mission_stops','notifications','organizations')
    ),
    'specialized_flow',jsonb_build_object(
      'contract_version','taj-actions-v1',
      'title','اقدامات، پیگیری‌ها و مأموریت‌های موعدگذشته',
      'execution_sequence',jsonb_build_array('خواندن پرونده‌های باز و موعدهای گذشته','گروه‌بندی بر اساس محدوده و مشتری','نمایش جزئیات هر اقدام در پنجره شناور','ارجاع مأموریت به مرکز تکمیل مأموریت‌ها')
    )
  ),
  array['cafes','customer_followups','operational_missions','daily_missions','mission_stops','notifications','organizations']::text[],
  true
)
on conflict(module_key) do update set
  workflow_version=dashboard_workflows.workflow_version+1,
  navigation_mode='in_place',
  write_policy='read_only',
  workflow=excluded.workflow,
  source_tables=excluded.source_tables,
  is_enabled=true,
  updated_at=now();
