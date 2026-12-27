-- Daily mission visibility, manager-only hourly reminders, and atomic completion reports.
-- Branch-only: do not apply to production until the user approves the release.

update public.dashboard_workflows w
set source_tables = (
      select array_agg(distinct t order by t)
      from unnest(coalesce(w.source_tables,'{}'::text[]) || array['operational_missions','notifications']) as t
    ),
    workflow = jsonb_set(
      w.workflow,
      '{operational_contract,read_tables}',
      (
        select jsonb_agg(to_jsonb(x.t) order by x.t)
        from (
          select distinct value as t
          from jsonb_array_elements_text(coalesce(w.workflow#>'{operational_contract,read_tables}','[]'::jsonb))
          union select 'operational_missions'
          union select 'notifications'
        ) x
      ),
      true
    ),
    updated_at = now()
where w.module_key in ('smart.priorities','smart.risks');

create unique index if not exists notifications_hourly_mission_unique
  on public.notifications(organization_id,recipient_id,record_id,scheduled_at)
  where record_type='operational_mission_hourly' and record_id is not null and recipient_id is not null;

create or replace function public.alfa_dragon_enqueue_hourly_mission_reminders()
returns integer
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_local timestamp without time zone := pg_catalog.clock_timestamp() at time zone 'Asia/Tehran';
  v_slot timestamptz;
  v_row record;
  v_count integer := 0;
  v_module_label text;
  v_title text;
  v_body text;
begin
  -- Cron runs every minute; the first three minutes of each local hour
  -- provide a small retry window while the unique key prevents duplicates.
  if extract(hour from v_local) not between 10 and 22
     or extract(minute from v_local) > 2 then
    return 0;
  end if;
  v_slot := pg_catalog.date_trunc('hour',v_local) at time zone 'Asia/Tehran';

  for v_row in
    select m.id,m.organization_id,m.source_module,m.source_submodule,m.title,m.description,m.deadline_at,
      om.user_id as manager_id
    from public.operational_missions m
    join public.organization_members om
      on om.organization_id=m.organization_id and om.status='active' and om.role in ('owner','admin','manager')
    where m.deadline_at is not null
      and (m.deadline_at at time zone 'Asia/Tehran')::date = v_local::date
      and m.status not in ('completed','cancelled','closed')
    order by m.deadline_at,m.created_at,om.created_at
  loop
    if v_row.manager_id is null then continue; end if;
    v_module_label := case split_part(coalesce(v_row.source_module,'smart'),'.',1)
      when 'taj' then 'TAJ' when 'alfa' then 'ALFA'
      when 'growth' then 'GROWTH' when 'smart' then 'SMART'
      else upper(coalesce(v_row.source_module,'SMART')) end;
    if mod(extract(hour from v_local)::integer,2)=0 then
      v_title := 'ماموریت «'||coalesce(v_row.title,'مأموریت ثبت‌شده')||'» ماژول «'||v_module_label||'» رو انجام دادی؟';
    else
      v_title := 'ماموریت «'||coalesce(v_row.title,'مأموریت ثبت‌شده')||'» ماژول «'||v_module_label||'» اگه تکمیلش کردی بیا ثبتش بزن.';
    end if;
    v_body := coalesce(nullif(btrim(v_row.description),''),'برای ثبت نتیجه، وارد مرکز مأموریت‌ها شو و گزارش اجرای واقعی را ثبت کن.');
    insert into public.notifications(
      source_module,record_type,record_id,title,body,notification_type,scheduled_at,
      is_read,is_dismissed,organization_id,created_by,recipient_id,delivery_status
    ) values (
      coalesce(v_row.source_module,'smart'),'operational_mission_hourly',v_row.id,
      v_title,v_body,'reminder',v_slot,false,false,v_row.organization_id,null,v_row.manager_id,'queued'
    )
    on conflict do nothing;
    if found then v_count:=v_count+1; end if;
  end loop;
  return v_count;
end;
$function$;

revoke all on function public.alfa_dragon_enqueue_hourly_mission_reminders() from public,anon,authenticated;
grant execute on function public.alfa_dragon_enqueue_hourly_mission_reminders() to service_role;

create or replace function public.mission_hub_complete_with_report(
  p_mission_id uuid,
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
  v_mission public.operational_missions%rowtype;
  v_event_id uuid;
  v_report text := btrim(coalesce(p_report_text,''));
  v_module_key text;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_confirm is distinct from true then raise exception 'FINAL_CONFIRMATION_REQUIRED' using errcode='22023'; end if;
  if length(v_report)<3 then raise exception 'MISSION_REPORT_REQUIRED' using errcode='22023'; end if;
  select * into v_mission from public.operational_missions where id=p_mission_id for update;
  if not found then raise exception 'MISSION_NOT_FOUND' using errcode='P0002'; end if;
  if not exists (
    select 1 from public.organization_members om
    where om.organization_id=v_mission.organization_id
      and om.user_id=v_actor and om.status='active'
      and om.role in ('owner','admin','manager')
  ) then raise exception 'MANAGER_PERMISSION_REQUIRED' using errcode='42501'; end if;
  if v_mission.deadline_at is not null
     and (v_mission.deadline_at at time zone 'Asia/Tehran')::date >
         (pg_catalog.now() at time zone 'Asia/Tehran')::date then
    raise exception 'MISSION_NOT_DUE_YET' using errcode='22023';
  end if;
  if v_mission.status in ('completed','cancelled','closed') then raise exception 'MISSION_ALREADY_FINAL' using errcode='22023'; end if;

  v_module_key := coalesce(nullif(v_mission.source_submodule,''),nullif(v_mission.source_module,''),'smart');
  update public.operational_missions
  set status='completed',
      finished_at=pg_catalog.now(),
      actual_duration_seconds=case when started_at is not null then greatest(0,floor(extract(epoch from (pg_catalog.now()-started_at)))::integer) else null end,
      result_text=v_report,
      achieved_items=v_report,
      completion_outcome='success',
      completion_confirmed_by=v_actor,
      completion_confirmed_at=pg_catalog.now(),
      updated_by=v_actor
  where id=v_mission.id;

  insert into public.operation_events(
    operation_id,organization_id,actor_id,module_key,entity_table,entity_id,
    stage_key,event_type,result_status,payload,timezone
  ) values (
    v_mission.id,v_mission.organization_id,v_actor,v_module_key,
    'operational_missions',v_mission.id,'execution','mission_completion_report','succeeded',
    jsonb_build_object(
      'report_text',v_report,
      'reported_by',v_actor,
      'reported_by_email',(select u.email from auth.users u where u.id=v_actor),
      'reported_at',pg_catalog.now()
    ),
    'Asia/Tehran'
  ) returning id into v_event_id;

  return jsonb_build_object('saved',true,'mission_id',v_mission.id,'event_id',v_event_id,'status','completed','reported_by',v_actor);
end;
$function$;

revoke all on function public.mission_hub_complete_with_report(uuid,text,boolean) from public,anon;
grant execute on function public.mission_hub_complete_with_report(uuid,text,boolean) to authenticated;

do $schedule$
begin
  if not exists(select 1 from cron.job where jobname='alfa-dragon-hourly-mission-reminders') then
    perform cron.schedule(
      'alfa-dragon-hourly-mission-reminders',
      '* * * * *',
      'select public.alfa_dragon_enqueue_hourly_mission_reminders();'
    );
  end if;
end;
$schedule$;

-- Every mission lifecycle notification is addressed to an active organization
-- manager (owner/admin/manager), not whichever staff account happened to create it.
create or replace function public.notify_operational_mission_changes()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_manager_id uuid;
  v_title text;
  v_body text;
  v_type text;
begin
  if tg_op='INSERT' then
    -- Future-dated missions stay in the central schedule; notify only on their Tehran due date.
    if new.deadline_at is not null
       and (new.deadline_at at time zone 'Asia/Tehran')::date >
           (pg_catalog.now() at time zone 'Asia/Tehran')::date then
      return new;
    end if;
    v_title:='مأموریت جدید: '||new.title;
    v_body:=coalesce(new.description,'مأموریت جدید ثبت شد.');
    v_type:='info';
  elsif old.status is distinct from new.status then
    if new.status='in_progress' then
      v_title:='شروع مأموریت: '||new.title;
      v_body:='زمان‌سنج مأموریت فعال شد.';
      v_type:='info';
    elsif new.status='needs_followup' then
      v_title:='نیازمند پیگیری: '||new.title;
      v_body:=coalesce(new.remaining_items,new.result_text,'مأموریت نیازمند ادامه است.');
      v_type:='reminder';
    elsif new.status='completed' then
      v_title:=case when new.completion_outcome='failure' then 'مأموریت با نتیجه ناموفق بسته شد: '||new.title else 'مأموریت تکمیل شد: '||new.title end;
      v_body:=coalesce(new.achieved_items,new.result_text,'تعیین تکلیف نهایی ثبت شد.');
      v_type:=case when new.completion_outcome='failure' then 'warning' else 'success' end;
    else
      return new;
    end if;
  else
    return new;
  end if;

  for v_manager_id in
    select om.user_id from public.organization_members om
    where om.organization_id=new.organization_id and om.status='active' and om.role in ('owner','admin','manager')
    order by case om.role when 'owner' then 0 else 1 end,om.created_at
  loop
    insert into public.notifications(
      source_module,record_type,record_id,title,body,notification_type,scheduled_at,
      organization_id,created_by,recipient_id,delivery_status
    ) values (
      new.source_module,'operational_mission',new.id,v_title,v_body,v_type,
      case when v_type='reminder' then new.follow_up_at else null end,
      new.organization_id,auth.uid(),v_manager_id,'queued'
    );
  end loop;
  return new;
end;
$function$;
