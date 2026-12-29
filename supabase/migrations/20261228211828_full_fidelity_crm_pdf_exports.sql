-- Full-fidelity section exports: include every authorized row in a report table.
-- This migration is part of the review branch and must not be applied to production before approval.

create or replace function public.request_pdf_section_report(
  p_organization_id uuid,
  p_table_name text,
  p_title text,
  p_module text,
  p_confirm boolean default false
)
returns jsonb
language plpgsql
set search_path to 'pg_catalog','public','auth','private','pg_temp'
as $function$
declare
  v_rows jsonb;
  v_id uuid := gen_random_uuid();
  v_has_created_at boolean;
  v_file_name text;
  v_related_tables jsonb := '{}'::jsonb;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED'; end if;
  if p_confirm is distinct from true then raise exception 'FINAL_CONFIRMATION_REQUIRED'; end if;
  if not private.is_org_member(p_organization_id) then raise exception 'ORGANIZATION_ACCESS_DENIED'; end if;
  if length(trim(coalesce(p_title,''))) < 2 or length(p_title) > 160 then raise exception 'INVALID_REPORT_TITLE'; end if;
  if not private.can_export_module_table(p_module,p_table_name,p_organization_id) then
    raise exception 'REPORT_SOURCE_NOT_ALLOWED_FOR_MODULE';
  end if;
  if not exists(
    select 1 from information_schema.columns
    where table_schema='public' and table_name=p_table_name and column_name='organization_id'
  ) then raise exception 'REPORT_SOURCE_HAS_NO_ORGANIZATION_SCOPE'; end if;

  select exists(
    select 1 from information_schema.columns
    where table_schema='public' and table_name=p_table_name and column_name='created_at'
  ) into v_has_created_at;

  if v_has_created_at then
    execute format(
      'select coalesce(jsonb_agg(to_jsonb(x)), ''[]''::jsonb) from (select * from public.%I where organization_id=$1 order by created_at desc nulls last) x',
      p_table_name
    ) into v_rows using p_organization_id;
  else
    execute format(
      'select coalesce(jsonb_agg(to_jsonb(x)), ''[]''::jsonb) from (select * from public.%I where organization_id=$1) x',
      p_table_name
    ) into v_rows using p_organization_id;
  end if;

  if jsonb_array_length(coalesce(v_rows,'[]'::jsonb))=0 then raise exception 'NO_VISIBLE_ROWS_TO_EXPORT'; end if;

  if p_module='taj.crm' and p_table_name='visit_reports' then
    select jsonb_build_object(
      'cafes',coalesce((select jsonb_agg(to_jsonb(c)) from public.cafes c
        where c.organization_id=p_organization_id and c.id in
          (select distinct vr.cafe_id from public.visit_reports vr where vr.organization_id=p_organization_id and vr.cafe_id is not null)),'[]'::jsonb),
      'customer_contacts',coalesce((select jsonb_agg(to_jsonb(cc)) from public.customer_contacts cc
        where cc.organization_id=p_organization_id and cc.cafe_id in
          (select distinct vr.cafe_id from public.visit_reports vr where vr.organization_id=p_organization_id and vr.cafe_id is not null)),'[]'::jsonb),
      'customer_followups',coalesce((select jsonb_agg(to_jsonb(cf)) from public.customer_followups cf
        where cf.organization_id=p_organization_id and cf.visit_report_id in
          (select vr.id from public.visit_reports vr where vr.organization_id=p_organization_id)),'[]'::jsonb),
      'territories',coalesce((select jsonb_agg(to_jsonb(t)) from public.territories t
        where t.organization_id=p_organization_id and t.id in
          (select distinct vr.territory_id from public.visit_reports vr where vr.organization_id=p_organization_id and vr.territory_id is not null)),'[]'::jsonb),
      'territory_neighborhoods',coalesce((select jsonb_agg(to_jsonb(tn)) from public.territory_neighborhoods tn
        where tn.organization_id=p_organization_id and tn.territory_id in
          (select distinct vr.territory_id from public.visit_reports vr where vr.organization_id=p_organization_id and vr.territory_id is not null)),'[]'::jsonb),
      'daily_missions',coalesce((select jsonb_agg(to_jsonb(dm)) from public.daily_missions dm
        where dm.organization_id=p_organization_id and dm.id in
          (select distinct vr.mission_id from public.visit_reports vr where vr.organization_id=p_organization_id and vr.mission_id is not null)),'[]'::jsonb),
      'mission_stops',coalesce((select jsonb_agg(to_jsonb(ms)) from public.mission_stops ms
        where ms.organization_id=p_organization_id and ms.id in
          (select distinct vr.mission_stop_id from public.visit_reports vr where vr.organization_id=p_organization_id and vr.mission_stop_id is not null)),'[]'::jsonb),
      'operation_events',coalesce((select jsonb_agg(to_jsonb(oe)) from public.operation_events oe
        where oe.organization_id=p_organization_id and oe.operation_id in
          (select distinct vr.operation_id from public.visit_reports vr where vr.organization_id=p_organization_id and vr.operation_id is not null)),'[]'::jsonb)
    ) into v_related_tables;
  end if;

  v_file_name := 'alfa-dragon-' || replace(p_module,'.','-') || '-' || p_table_name || '-' ||
    to_char(now() at time zone 'Asia/Tehran','YYYYMMDD-HH24MISS') || '.pdf';

  insert into public.generated_documents(
    id,organization_id,record_type,record_id,file_name,status,created_by,report_payload
  )
  values(
    v_id,p_organization_id,'section_report',v_id,v_file_name,'pending',auth.uid(),
    jsonb_build_object(
      'title',p_title,'module',p_module,'table_name',p_table_name,
      'requested_at',now(),'requested_by',auth.uid(),'rows',v_rows,'related_tables',v_related_tables
    )
  );

  return jsonb_build_object(
    'document_id',v_id,'status','pending',
    'row_count',jsonb_array_length(v_rows),'file_name',v_file_name
  );
end;
$function$;
