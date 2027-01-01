-- Auditable success/failure reporting for customer follow-ups shown in the TAJ action center.
-- The scoped RPC follows the Native UI roles: TAJ operators (active owner/admin/member)
-- or standard organization owners/admins. It does not rely on an unsupported manager role.

create or replace function public.taj_crm_record_followup_outcome(
  p_followup_id uuid,
  p_outcome text,
  p_report_text text,
  p_confirm boolean default false
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_actor uuid := auth.uid();
  v_dashboard_role text := coalesce(auth.jwt()->'app_metadata'->>'dashboard_role','');
  v_followup public.customer_followups%rowtype;
  v_report text := btrim(coalesce(p_report_text, ''));
  v_event_id uuid;
  v_operation_id uuid;
  v_next_status text;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_confirm is distinct from true then raise exception 'FINAL_CONFIRMATION_REQUIRED' using errcode='22023'; end if;
  if p_outcome not in ('success','failure') then raise exception 'INVALID_FOLLOWUP_OUTCOME' using errcode='22023'; end if;
  if length(v_report) < 3 then raise exception 'FOLLOWUP_REPORT_REQUIRED' using errcode='22023'; end if;

  select * into v_followup
  from public.customer_followups
  where id = p_followup_id
  for update;

  if not found then raise exception 'FOLLOWUP_NOT_FOUND' using errcode='P0002'; end if;

  if not exists (
    select 1
    from public.organization_members om
    where om.organization_id = v_followup.organization_id
      and om.user_id = v_actor
      and om.status = 'active'
      and (
        (v_dashboard_role = 'taj_operator' and om.role in ('owner','admin','member'))
        or
        (v_dashboard_role <> 'taj_operator' and om.role in ('owner','admin'))
      )
  ) then raise exception 'TAJ_FOLLOWUP_PERMISSION_REQUIRED' using errcode='42501'; end if;

  if v_followup.status in ('done','completed','cancelled') then raise exception 'FOLLOWUP_ALREADY_COMPLETED' using errcode='22023'; end if;
  if v_followup.due_at is not null and v_followup.due_at > pg_catalog.now() then
    raise exception 'FOLLOWUP_NOT_DUE_YET' using errcode='22023';
  end if;

  v_next_status := case when p_outcome = 'success' then 'done' else 'open' end;
  select id into v_operation_id
  from public.operational_missions
  where source_record_type = 'customer_followups'
    and source_record_id = v_followup.id
    and organization_id = v_followup.organization_id
  order by created_at desc
  limit 1;

  update public.customer_followups
  set status = v_next_status,
      details = concat_ws(
        E'\n\n',
        nullif(details,''),
        case when p_outcome = 'success' then 'گزارش انجام پیگیری: ' else 'گزارش عدم اجرا و ارجاع: ' end || v_report
      ),
      updated_by = v_actor,
      updated_at = pg_catalog.now()
  where id = v_followup.id
    and organization_id = v_followup.organization_id;

  insert into public.operation_events(
    operation_id,organization_id,actor_id,module_key,entity_table,entity_id,
    stage_key,event_type,result_status,payload,timezone
  ) values (
    coalesce(v_operation_id,v_followup.id),v_followup.organization_id,v_actor,'taj.crm',
    'customer_followups',v_followup.id,'followup_execution',
    case when p_outcome = 'success' then 'customer_followup_completed' else 'customer_followup_non_execution_report' end,
    case when p_outcome = 'success' then 'succeeded' else 'failed' end,
    jsonb_build_object(
      'followup_id',v_followup.id,
      'outcome',p_outcome,
      'report_text',v_report,
      'previous_status',v_followup.status,
      'new_status',v_next_status,
      'due_at',v_followup.due_at,
      'reported_by',v_actor,
      'reported_at',pg_catalog.now()
    ),
    'Asia/Tehran'
  ) returning id into v_event_id;

  return jsonb_build_object(
    'saved',true,
    'followup_id',v_followup.id,
    'event_id',v_event_id,
    'status',v_next_status,
    'outcome',p_outcome
  );
end;
$function$;

revoke all on function public.taj_crm_record_followup_outcome(uuid,text,text,boolean) from public, anon;
grant execute on function public.taj_crm_record_followup_outcome(uuid,text,text,boolean) to authenticated;
