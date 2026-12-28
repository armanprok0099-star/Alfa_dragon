-- Normalize Persian and Arabic variants consistently for CRM search and duplicate prevention.
create or replace function public.alfa_dragon_normalize_cafe_identity(p_value text)
returns text
language sql
immutable
parallel safe
set search_path to 'pg_catalog'
as $function$
  select nullif(
    regexp_replace(
      translate(
        replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(
          lower(coalesce(p_value,'')),
          'ي','ی'),'ى','ی'),'ك','ک'),'ئ','ی'),'ؤ','و'),
          'أ','ا'),'إ','ا'),'آ','ا'),'ٱ','ا'),'ة','ه'),'ۀ','ه'),
        'ًٌٍَُِّْٰ‌ـ‎‏',''
      ),
      '[[:space:][:punct:]]+','','g'
    ),
    ''
  );
$function$;

-- Expose the operational sources required by the CRM profile and overdue action panel.
UPDATE public.dashboard_workflows w
SET source_tables=ARRAY(
      SELECT DISTINCT t FROM unnest(COALESCE(w.source_tables,ARRAY[]::text[])||
        ARRAY['cafes','customer_contacts','customer_followups','visit_reports','invoices','invoice_items',
              'operational_missions','daily_missions','mission_stops','territories','territory_neighborhoods','taj_neighborhood_catalog','notifications']::text[]) AS t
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
                'operational_missions','daily_missions','mission_stops','territories','territory_neighborhoods','taj_neighborhood_catalog','notifications']::text[]
        ) AS t
      ),true
    ),
    workflow_version=workflow_version+1,
    updated_at=now()
WHERE w.module_key='taj.crm' AND w.is_enabled=true;

-- Link each finalized visit's canonical neighborhood to its territory.
-- The CRM RPC sets app.taj_crm_write transaction-locally; direct REST writes
-- remain blocked for TAJ operators by the marker-aware RLS policies below.
CREATE OR REPLACE FUNCTION public.alfa_dragon_sync_territory_neighborhood_from_visit()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO 'pg_catalog','public','private','auth'
AS $function$
DECLARE
  v_neighborhood_id uuid;
  v_validation_status text;
BEGIN
  IF COALESCE(current_setting('app.taj_crm_write',true),'') <> 'on'
     OR NEW.status IS DISTINCT FROM 'final'
     OR NEW.territory_id IS NULL
     OR NULLIF(btrim(NEW.territory_name_snapshot),'') IS NULL THEN
    RETURN NEW;
  END IF;

  IF TG_OP='UPDATE' THEN
    IF NEW.status IS NOT DISTINCT FROM OLD.status
       AND NEW.territory_id IS NOT DISTINCT FROM OLD.territory_id
       AND NEW.territory_name_snapshot IS NOT DISTINCT FROM OLD.territory_name_snapshot THEN
      RETURN NEW;
    END IF;
  END IF;

  SELECT n.id,
         CASE WHEN n.validation_status IN ('verified','unverified')
              THEN n.validation_status ELSE 'needs_review' END
    INTO v_neighborhood_id,v_validation_status
    FROM public.taj_neighborhood_catalog n
   WHERE lower(btrim(n.canonical_name))=lower(btrim(NEW.territory_name_snapshot))
      OR n.normalized_name=public.alfa_dragon_normalize_cafe_identity(NEW.territory_name_snapshot)
   ORDER BY CASE WHEN lower(btrim(n.canonical_name))=lower(btrim(NEW.territory_name_snapshot)) THEN 0 ELSE 1 END,
            n.municipality_district NULLS LAST,n.id
   LIMIT 1;

  IF v_neighborhood_id IS NOT NULL THEN
    INSERT INTO public.territory_neighborhoods(
      organization_id,territory_id,neighborhood_id,is_active,validation_status,created_by
    )
    VALUES(
      NEW.organization_id,NEW.territory_id,v_neighborhood_id,true,
      COALESCE(v_validation_status,'needs_review'),auth.uid()
    )
    ON CONFLICT(organization_id,territory_id,neighborhood_id)
    DO UPDATE SET
      is_active=true,
      validation_status=EXCLUDED.validation_status,
      ended_at=NULL,
      updated_at=now();
  END IF;
  RETURN NEW;
END;
$function$;

DROP TRIGGER IF EXISTS trg_visit_reports_sync_territory_neighborhood ON public.visit_reports;
CREATE TRIGGER trg_visit_reports_sync_territory_neighborhood
AFTER INSERT OR UPDATE ON public.visit_reports
FOR EACH ROW EXECUTE FUNCTION public.alfa_dragon_sync_territory_neighborhood_from_visit();

DROP POLICY IF EXISTS territory_neighborhoods_org_insert ON public.territory_neighborhoods;
CREATE POLICY territory_neighborhoods_org_insert
ON public.territory_neighborhoods
FOR INSERT TO authenticated
WITH CHECK (private.can_write_taj_crm_org(organization_id));

DROP POLICY IF EXISTS territory_neighborhoods_org_update ON public.territory_neighborhoods;
CREATE POLICY territory_neighborhoods_org_update
ON public.territory_neighborhoods
FOR UPDATE TO authenticated
USING (private.can_write_taj_crm_org(organization_id))
WITH CHECK (private.can_write_taj_crm_org(organization_id));

-- The native and web sales workspaces must be able to read the manager-scoped
-- monthly target and invoice PDF job state through the same workflow contract.
UPDATE public.dashboard_workflows w
SET source_tables=ARRAY(
      SELECT DISTINCT t FROM unnest(COALESCE(w.source_tables,ARRAY[]::text[])||
        ARRAY['taj_sales_targets','generated_documents']::text[]) AS t
      ORDER BY t
    ),
    workflow=jsonb_set(
      COALESCE(w.workflow,'{}'::jsonb),
      '{operational_contract,read_tables}',
      (
        SELECT to_jsonb(array_agg(DISTINCT t ORDER BY t))
        FROM unnest(
          COALESCE(ARRAY(SELECT jsonb_array_elements_text(COALESCE(w.workflow#>'{operational_contract,read_tables}','[]'::jsonb))),ARRAY[]::text[])||
          ARRAY['taj_sales_targets','generated_documents']::text[]
        ) AS t
      ),true
    ),
    workflow_version=w.workflow_version+1,
    updated_at=now()
WHERE w.module_key='taj.sales' AND w.is_enabled=true;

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
revoke all on table public.taj_sales_targets from anon,authenticated;
grant select,insert,update on table public.taj_sales_targets to authenticated;
drop policy if exists taj_sales_targets_member_select on public.taj_sales_targets;
create policy taj_sales_targets_member_select on public.taj_sales_targets
  for select to authenticated
  using (user_id=(select auth.uid()) and private.is_org_member(organization_id));
drop policy if exists taj_sales_targets_member_insert on public.taj_sales_targets;
create policy taj_sales_targets_member_insert on public.taj_sales_targets
  for insert to authenticated
  with check (user_id=(select auth.uid()) and private.can_manage_org(organization_id));
drop policy if exists taj_sales_targets_member_update on public.taj_sales_targets;
create policy taj_sales_targets_member_update on public.taj_sales_targets
  for update to authenticated
  using (user_id=(select auth.uid()) and private.can_manage_org(organization_id))
  with check (user_id=(select auth.uid()) and private.can_manage_org(organization_id));
drop policy if exists taj_sales_targets_no_delete on public.taj_sales_targets;
create policy taj_sales_targets_no_delete on public.taj_sales_targets
  for delete to authenticated using (false);

-- A dedupe key lets the existing minute-based push dispatcher safely enqueue one target reminder per day.
alter table public.notifications add column if not exists dedupe_key text;
create unique index if not exists notifications_dedupe_key_uidx
  on public.notifications(dedupe_key);


-- Secure aggregate RPC is defined once below.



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
  if not private.can_manage_org(p_organization_id) then
    raise exception 'TARGET_MANAGER_PERMISSION_REQUIRED' using errcode='42501';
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


-- Controlled invoice voiding; invoices and their line snapshots are retained permanently.
alter table public.invoices
  add column if not exists voided_at timestamptz,
  add column if not exists voided_by uuid references auth.users(id) on delete set null,
  add column if not exists void_reason text;

create or replace function public.alfa_dragon_void_invoice(
  p_invoice_id uuid,p_reason text,p_confirm boolean default false
)
returns jsonb
language plpgsql
security invoker
set search_path='pg_catalog','public','auth','private','pg_temp'
as $function$
declare
  v_invoice public.invoices%rowtype;
  v_reason text:=btrim(coalesce(p_reason,''));
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_confirm is distinct from true then raise exception 'FINAL_CONFIRMATION_REQUIRED' using errcode='22023'; end if;
  if p_invoice_id is null then raise exception 'INVOICE_ID_REQUIRED' using errcode='22023'; end if;
  if length(v_reason)<5 or length(v_reason)>1000 then
    raise exception 'INVOICE_VOID_REASON_REQUIRED' using errcode='22023';
  end if;

  perform set_config('app.taj_sales_write','on',true);
  select * into v_invoice from public.invoices where id=p_invoice_id for update;
  if not found then raise exception 'INVOICE_NOT_FOUND' using errcode='P0002'; end if;
  if not private.can_manage_org(v_invoice.organization_id) then
    raise exception 'INVOICE_VOID_MANAGER_PERMISSION_REQUIRED' using errcode='42501';
  end if;
  if v_invoice.status<>'final' then
    raise exception 'ONLY_FINAL_INVOICES_CAN_BE_VOIDED' using errcode='22023';
  end if;

  update public.invoices
     set status='void',voided_at=now(),voided_by=auth.uid(),void_reason=v_reason,
         updated_at=now(),updated_by=auth.uid()
   where id=v_invoice.id and organization_id=v_invoice.organization_id
     and status='final';
  if not found then raise exception 'INVOICE_VOID_CONFLICT' using errcode='40001'; end if;

  return jsonb_build_object(
    'voided',true,'invoice_id',v_invoice.id,'status','void',
    'voided_at',now(),'void_reason',v_reason
  );
end;
$function$;
revoke all on function public.alfa_dragon_void_invoice(uuid,text,boolean) from public,anon;
grant execute on function public.alfa_dragon_void_invoice(uuid,text,boolean) to authenticated;

-- The invoice PDF request creates a document only for a final invoice visible to the authenticated member.
-- TAJ staff can manage visit reports, but customer invoices and their PDF exports remain owner/admin-only.
drop policy if exists invoices_manager_select_scope on public.invoices;
create policy invoices_manager_select_scope on public.invoices
  as restrictive for select to authenticated
  using (private.can_manage_org(organization_id));
drop policy if exists invoice_items_manager_select_scope on public.invoice_items;
create policy invoice_items_manager_select_scope on public.invoice_items
  as restrictive for select to authenticated
  using (exists (
    select 1 from public.invoices i
    where i.id=invoice_items.invoice_id and private.can_manage_org(i.organization_id)
  ));

drop policy if exists generated_documents_invoice_manager_select_scope on public.generated_documents;
create policy generated_documents_invoice_manager_select_scope on public.generated_documents
  as restrictive for select to authenticated
  using (record_type<>'invoice' or private.can_manage_org(organization_id));

drop policy if exists generated_documents_invoice_pdf_insert on public.generated_documents;
create policy generated_documents_invoice_pdf_insert on public.generated_documents
  for insert to authenticated
  with check (
    record_type='invoice'
    and created_by=(select auth.uid())
    and private.can_manage_org(organization_id)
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
  if not private.can_manage_org(v_invoice.organization_id) then
    raise exception 'INVOICE_PDF_MANAGER_PERMISSION_REQUIRED' using errcode='42501';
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
  v_file_name:='taj-invoice-'||v_invoice.invoice_number::text||'-'||to_char(v_invoice.issue_date,'YYYYMMDD')||'.pdf';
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

-- Process queued PDFs automatically. The worker validates its private token and only reads pending document jobs.
-- The client polls generated_documents and receives a signed URL only after the worker stores a valid PDF.
do $schedule$
begin
  if not exists (
    select 1 from cron.job where jobname='taj-pdf-worker-dispatch'
  ) then
    perform cron.schedule(
      'taj-pdf-worker-dispatch',
      '* * * * *',
      $cmd$select net.http_post(
        url := 'https://lfzpyxfpktkpoemsivyj.supabase.co/functions/v1/taj-pdf-worker',
        headers := jsonb_build_object(
          'Content-Type','application/json',
          'apikey','sb_publishable_Fp0EjfWghuJWp9S_kbBrIA_czJOMBHZ',
          'x-worker-token',(select worker_token from public.pdf_worker_config where singleton=true)
        ),
        body := '{"limit":5}'::jsonb,
        timeout_milliseconds := 20000
      );$cmd$
    );
  end if;
end;
$schedule$;

-- Dedicated TAJ action/overdue queue; read-only by design.
insert into public.dashboard_modules(module_key,title,is_enabled,sort_order,parent_key)
values('taj.actions','اقدامات و پیگیری‌ها',true,6,'taj')
on conflict(module_key) do update set
  title=excluded.title,is_enabled=true,sort_order=excluded.sort_order,parent_key=excluded.parent_key,updated_at=now();

insert into public.dashboard_workflows(module_key,workflow_version,navigation_mode,write_policy,workflow,source_tables,is_enabled)
values(
  'taj.actions',1,'in_place','read_only',
  jsonb_build_object(
    'entry_stage','queue',
    'stages',jsonb_build_array(
      jsonb_build_object('id','queue','label','فهرست اقدامات موعددار','interaction','in_place'),
      jsonb_build_object('id','details','label','جزئیات و تاریخچه اقدام','interaction','in_place'),
      jsonb_build_object('id','handoff','label','ارجاع به مأموریت مرتبط','interaction','in_place')
    ),
    'operational_contract',jsonb_build_object(
      'read_tables',jsonb_build_array('cafes','customer_followups','operational_missions','daily_missions','mission_stops','visit_reports','notifications','organizations')
    ),
    'specialized_flow',jsonb_build_object(
      'contract_version','taj-actions-v1',
      'title','اقدامات، پیگیری‌ها و مأموریت‌های موعدگذشته',
      'execution_sequence',jsonb_build_array('خواندن پرونده‌های باز و موعدهای گذشته','گروه‌بندی بر اساس محدوده و مشتری','نمایش جزئیات هر اقدام در پنجره شناور','ارجاع مأموریت به مرکز تکمیل مأموریت‌ها')
    )
  ),
  array['cafes','customer_followups','operational_missions','daily_missions','mission_stops','visit_reports','notifications','organizations']::text[],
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
