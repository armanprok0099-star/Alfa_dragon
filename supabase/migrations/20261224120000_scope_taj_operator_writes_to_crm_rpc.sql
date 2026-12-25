-- Restrict TAJ operator access to read-only TAJ data plus the approved CRM visit RPC.
-- This migration is prepared for review only; it is not applied to the live database.

CREATE OR REPLACE FUNCTION private.can_write_org(target_org uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
  select exists (
    select 1 from public.organization_members m
    where m.organization_id = target_org
      and m.user_id = auth.uid()
      and m.status = 'active'
      and m.role in ('owner','admin','member')
  )
  and coalesce((auth.jwt()->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator';
$function$;

CREATE OR REPLACE FUNCTION private.can_manage_org(target_org uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
  select exists (
    select 1 from public.organization_members m
    where m.organization_id = target_org
      and m.user_id = auth.uid()
      and m.status = 'active'
      and m.role in ('owner','admin')
  )
  and coalesce((auth.jwt()->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator';
$function$;

CREATE OR REPLACE FUNCTION private.can_write_taj_crm_org(target_org uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
  select exists (
    select 1 from public.organization_members m
    where m.organization_id = target_org
      and m.user_id = auth.uid()
      and m.status = 'active'
      and m.role in ('owner','admin','member')
      and (
        coalesce((auth.jwt()->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
        or current_setting('app.taj_crm_write', true) = 'on'
      )
  );
$function$;

REVOKE ALL ON FUNCTION private.can_write_taj_crm_org(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.can_write_taj_crm_org(uuid) TO authenticated;

-- The controlled CRM RPC sets a transaction-local authorization marker before writing.
-- The marker is not set by the generic REST/API write path.
CREATE OR REPLACE FUNCTION public.alfa_dragon_commit_crm_visit(p_organization_id uuid, p_operation_id uuid, p_territory_id uuid, p_territory jsonb, p_cafe_id uuid, p_cafe jsonb, p_contact_id uuid, p_contact jsonb, p_update_profile boolean, p_visit jsonb, p_followup jsonb, p_events jsonb DEFAULT '[]'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY INVOKER
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
declare
  v_actor uuid := auth.uid();
  v_territory_id uuid := p_territory_id;
  v_territory public.territories%rowtype;
  v_cafe_id uuid := p_cafe_id;
  v_contact_id uuid := p_contact_id;
  v_visit_id uuid;
  v_followup_id uuid;
  v_cafe_name text;
  v_org uuid := p_organization_id;
  v_event jsonb;
  v_cooperation_status text;
  v_requested_status text := nullif(p_visit->>'cooperation_status','');
  v_cafe public.cafes%rowtype;
  v_contact public.customer_contacts%rowtype;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  perform set_config('app.taj_crm_write','on',true);
  if v_org is null or not private.can_write_taj_crm_org(v_org) then raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501'; end if;
  if p_operation_id is null then raise exception 'OPERATION_ID_REQUIRED' using errcode='22023'; end if;
  if p_cafe is null or jsonb_typeof(p_cafe) <> 'object' then raise exception 'CAFE_REQUIRED' using errcode='22023'; end if;

  v_cafe_name := nullif(btrim(p_cafe->>'name'),'');
  if v_cafe_name is null then raise exception 'CAFE_NAME_REQUIRED' using errcode='22023'; end if;

  if v_cafe_id is null then
    v_cooperation_status := coalesce(v_requested_status,'negotiation');
  else
    select * into v_cafe
      from public.cafes
     where id=v_cafe_id and organization_id=v_org and archived_at is null
     for update;
    if not found then raise exception 'CAFE_NOT_FOUND' using errcode='P0002'; end if;
    v_cooperation_status := coalesce(v_requested_status,nullif(v_cafe.cooperation_status,''),'negotiation');
  end if;

  if v_cooperation_status not in ('active','negotiation','near_purchase','temporarily_paused','unsuccessful') then
    raise exception 'INVALID_COOPERATION_STATUS' using errcode='22023';
  end if;
  if nullif(p_visit->>'cafe_grade','') is not null
     and p_visit->>'cafe_grade' not in ('A+','A','B+','B','C') then
    raise exception 'INVALID_CAFE_GRADE' using errcode='22023';
  end if;
  if nullif(p_visit->>'no_cooperation_followup_days','') is not null
     and (p_visit->>'no_cooperation_followup_days')::integer not between 1 and 365 then
    raise exception 'INVALID_NO_COOPERATION_FOLLOWUP_DAYS' using errcode='22023';
  end if;

  if v_territory_id is null then
    if nullif(btrim(p_territory->>'name'),'') is null then raise exception 'TERRITORY_NAME_REQUIRED' using errcode='22023'; end if;
    insert into public.territories(name,north_boundary,south_boundary,east_boundary,west_boundary,description,organization_id)
    values (
      btrim(p_territory->>'name'),
      nullif(btrim(p_territory->>'north_boundary'),''),
      nullif(btrim(p_territory->>'south_boundary'),''),
      nullif(btrim(p_territory->>'east_boundary'),''),
      nullif(btrim(p_territory->>'west_boundary'),''),
      nullif(p_territory->>'description',''),
      v_org
    )
    returning id into v_territory_id;
  elsif p_update_profile and p_territory is not null then
    update public.territories set
      name=coalesce(nullif(btrim(p_territory->>'name'),''),name),
      north_boundary=case when p_territory->>'clear_north_boundary'='true' then null else coalesce(nullif(btrim(p_territory->>'north_boundary'),''),north_boundary) end,
      south_boundary=case when p_territory->>'clear_south_boundary'='true' then null else coalesce(nullif(btrim(p_territory->>'south_boundary'),''),south_boundary) end,
      east_boundary=case when p_territory->>'clear_east_boundary'='true' then null else coalesce(nullif(btrim(p_territory->>'east_boundary'),''),east_boundary) end,
      west_boundary=case when p_territory->>'clear_west_boundary'='true' then null else coalesce(nullif(btrim(p_territory->>'west_boundary'),''),west_boundary) end,
      updated_at=now(), updated_by=v_actor
    where id=v_territory_id and organization_id=v_org;
    if not found then raise exception 'TERRITORY_NOT_FOUND' using errcode='P0002'; end if;
  end if;

  select * into v_territory
    from public.territories
   where id=v_territory_id and organization_id=v_org;
  if not found then raise exception 'TERRITORY_NOT_FOUND' using errcode='P0002'; end if;

  if v_cafe_id is null then
    insert into public.cafes(
      name,territory_id,address,neighborhood,city,phone,needs_summary,monthly_consumption_kg,
      current_supplier,notes,organization_id,cooperation_status,cooperation_status_updated_at,cooperation_status_note
    )
    values (
      v_cafe_name,v_territory_id,nullif(p_cafe->>'address',''),nullif(p_cafe->>'neighborhood',''),
      coalesce(nullif(p_cafe->>'city',''),'تهران'),nullif(p_cafe->>'phone',''),
      nullif(p_cafe->>'needs_summary',''),nullif(p_cafe->>'monthly_consumption_kg','')::numeric,
      nullif(p_cafe->>'current_supplier',''),nullif(p_cafe->>'notes',''),v_org,
      v_cooperation_status,now(),nullif(p_visit->>'cooperation_status_note','')
    )
    returning id into v_cafe_id;
  elsif p_update_profile then
    update public.cafes set
      name=coalesce(nullif(v_cafe_name,''),name),
      territory_id=coalesce(v_territory_id,territory_id),
      address=case when p_cafe->>'clear_address'='true' then null else coalesce(nullif(p_cafe->>'address',''),address) end,
      phone=case when p_cafe->>'clear_phone'='true' then null else coalesce(nullif(p_cafe->>'phone',''),phone) end,
      needs_summary=case when p_cafe->>'clear_needs_summary'='true' then null else coalesce(nullif(p_cafe->>'needs_summary',''),needs_summary) end,
      monthly_consumption_kg=case
        when p_cafe->>'clear_monthly_consumption'='true' then null
        when nullif(p_cafe->>'monthly_consumption_kg','') is not null then (p_cafe->>'monthly_consumption_kg')::numeric
        else monthly_consumption_kg end,
      current_supplier=case when p_cafe->>'clear_current_supplier'='true' then null else coalesce(nullif(p_cafe->>'current_supplier',''),current_supplier) end,
      notes=case when p_cafe->>'clear_notes'='true' then null else coalesce(nullif(p_cafe->>'notes',''),notes) end,
      cooperation_status=v_cooperation_status,
      cooperation_status_note=coalesce(nullif(p_visit->>'cooperation_status_note',''),cooperation_status_note),
      cooperation_status_updated_at=case when v_requested_status is not null then now() else cooperation_status_updated_at end,
      updated_at=now(), updated_by=v_actor
    where id=v_cafe_id and organization_id=v_org;
    if not found then raise exception 'CAFE_NOT_FOUND' using errcode='P0002'; end if;
  end if;

  select * into v_cafe
    from public.cafes
   where id=v_cafe_id and organization_id=v_org;
  if not found then raise exception 'CAFE_NOT_FOUND' using errcode='P0002'; end if;

  if p_contact is not null and nullif(btrim(p_contact->>'full_name'),'') is not null then
    if v_contact_id is not null and p_update_profile then
      update public.customer_contacts set
        full_name=coalesce(nullif(btrim(p_contact->>'full_name'),''),full_name),
        role_title=case when p_contact->>'clear_role_title'='true' then null else coalesce(nullif(p_contact->>'role_title',''),role_title) end,
        phone=case when p_contact->>'clear_phone'='true' then null else coalesce(nullif(p_contact->>'phone',''),phone) end,
        contact_role=coalesce(nullif(p_contact->>'contact_role',''),contact_role),
        is_primary=true,
        notes=case when p_contact->>'clear_notes'='true' then null else coalesce(nullif(p_contact->>'notes',''),notes) end,
        updated_at=now(), updated_by=v_actor
      where id=v_contact_id and cafe_id=v_cafe_id and organization_id=v_org;
      if not found then raise exception 'CONTACT_NOT_FOUND' using errcode='P0002'; end if;
    elsif v_contact_id is null then
      insert into public.customer_contacts(
        cafe_id,full_name,role_title,phone,contact_role,is_primary,is_decision_maker,notes,organization_id,created_by,updated_by
      )
      values (
        v_cafe_id,btrim(p_contact->>'full_name'),nullif(p_contact->>'role_title',''),
        nullif(p_contact->>'phone',''),coalesce(nullif(p_contact->>'contact_role',''),'purchasing'),
        true,coalesce((p_contact->>'is_decision_maker')::boolean,false),nullif(p_contact->>'notes',''),v_org,v_actor,v_actor
      )
      returning id into v_contact_id;
    end if;
  end if;

  if v_contact_id is not null then
    select * into v_contact
      from public.customer_contacts
     where id=v_contact_id and cafe_id=v_cafe_id and organization_id=v_org;
    if not found then raise exception 'CONTACT_NOT_FOUND' using errcode='P0002'; end if;
  end if;

  insert into public.visit_reports(
    cafe_id,visit_type,cafe_name_snapshot,manager_name_snapshot,phone_snapshot,address_snapshot,needs_snapshot,
    report_text,follow_up_at,status,finalized_at,organization_id,cooperation_status,cooperation_status_note,updated_by,
    cafe_grade_snapshot,territory_id,territory_name_snapshot,north_boundary_snapshot,south_boundary_snapshot,
    east_boundary_snapshot,west_boundary_snapshot,no_cooperation_followup_days
  )
  values (
    v_cafe_id,
    case when p_visit->>'visit_type'='new' then 'new' else 'existing' end,
    v_cafe.name,
    v_contact.full_name,
    coalesce(v_contact.phone,v_cafe.phone),
    v_cafe.address,
    v_cafe.needs_summary,
    nullif(p_visit->>'report_text',''),
    nullif(p_visit->>'follow_up_at','')::timestamptz,
    'final',now(),v_org,v_cooperation_status,
    coalesce(nullif(p_visit->>'cooperation_status_note',''),v_cafe.cooperation_status_note),
    v_actor,
    nullif(p_visit->>'cafe_grade',''),v_territory_id,v_territory.name,v_territory.north_boundary,
    v_territory.south_boundary,v_territory.east_boundary,v_territory.west_boundary,
    nullif(p_visit->>'no_cooperation_followup_days','')::smallint
  )
  returning id into v_visit_id;

  if p_followup is not null and nullif(p_followup->>'due_at','') is not null then
    insert into public.customer_followups(cafe_id,visit_report_id,due_at,title,details,status,organization_id,created_by,updated_by)
    values (
      v_cafe_id,v_visit_id,(p_followup->>'due_at')::timestamptz,
      coalesce(nullif(p_followup->>'title',''),'پیگیری مشتری'),
      nullif(p_followup->>'details',''),'open',v_org,v_actor,v_actor
    )
    returning id into v_followup_id;
    insert into public.followup_notifications(organization_id,followup_id,recipient_id,scheduled_for,payload)
    values (
      v_org,v_followup_id,v_actor,(p_followup->>'due_at')::timestamptz,
      jsonb_build_object('cafe_name',v_cafe.name,'title',coalesce(nullif(p_followup->>'title',''),'پیگیری مشتری'))
    )
    on conflict (followup_id,recipient_id,scheduled_for) do nothing;
  end if;

  if jsonb_typeof(p_events)='array' then
    for v_event in select value from jsonb_array_elements(p_events) loop
      insert into public.operation_events(
        operation_id,organization_id,actor_id,module_key,entity_table,entity_id,stage_key,event_type,result_status,payload
      )
      values (
        p_operation_id,v_org,v_actor,'taj.crm',
        nullif(v_event->>'entity_table',''),
        case when nullif(v_event->>'entity_id','') is null then null else (v_event->>'entity_id')::uuid end,
        coalesce(nullif(v_event->>'stage_key',''),'commit'),
        coalesce(nullif(v_event->>'event_type',''),'stage_completed'),
        coalesce(nullif(v_event->>'result_status',''),'succeeded'),
        coalesce(v_event->'payload','{}'::jsonb)
      );
    end loop;
  end if;

  return jsonb_build_object(
    'territory_id',v_territory_id,'cafe_id',v_cafe_id,'contact_id',v_contact_id,
    'visit_report_id',v_visit_id,'followup_id',v_followup_id,
    'cooperation_status',v_cooperation_status,'saved',true
  );
end;
$function$;

-- CRM tables needed by alfa_dragon_commit_crm_visit.
DROP POLICY IF EXISTS cafes_org_insert ON public.cafes;
CREATE POLICY cafes_org_insert ON public.cafes FOR INSERT TO authenticated
WITH CHECK (private.can_write_taj_crm_org(organization_id));
DROP POLICY IF EXISTS cafes_org_update ON public.cafes;
CREATE POLICY cafes_org_update ON public.cafes FOR UPDATE TO authenticated
USING (private.can_write_taj_crm_org(organization_id))
WITH CHECK (private.can_write_taj_crm_org(organization_id));

DROP POLICY IF EXISTS customer_contacts_org_insert ON public.customer_contacts;
CREATE POLICY customer_contacts_org_insert ON public.customer_contacts FOR INSERT TO authenticated
WITH CHECK (private.can_write_taj_crm_org(organization_id));
DROP POLICY IF EXISTS customer_contacts_org_update ON public.customer_contacts;
CREATE POLICY customer_contacts_org_update ON public.customer_contacts FOR UPDATE TO authenticated
USING (private.can_write_taj_crm_org(organization_id))
WITH CHECK (private.can_write_taj_crm_org(organization_id));

DROP POLICY IF EXISTS customer_followups_org_insert ON public.customer_followups;
CREATE POLICY customer_followups_org_insert ON public.customer_followups FOR INSERT TO authenticated
WITH CHECK (private.can_write_taj_crm_org(organization_id));
DROP POLICY IF EXISTS customer_followups_org_update ON public.customer_followups;
CREATE POLICY customer_followups_org_update ON public.customer_followups FOR UPDATE TO authenticated
USING (private.can_write_taj_crm_org(organization_id))
WITH CHECK (private.can_write_taj_crm_org(organization_id));

DROP POLICY IF EXISTS territories_org_insert ON public.territories;
CREATE POLICY territories_org_insert ON public.territories FOR INSERT TO authenticated
WITH CHECK (private.can_write_taj_crm_org(organization_id));
DROP POLICY IF EXISTS territories_org_update ON public.territories;
CREATE POLICY territories_org_update ON public.territories FOR UPDATE TO authenticated
USING (private.can_write_taj_crm_org(organization_id))
WITH CHECK (private.can_write_taj_crm_org(organization_id));

DROP POLICY IF EXISTS visit_reports_org_insert ON public.visit_reports;
CREATE POLICY visit_reports_org_insert ON public.visit_reports FOR INSERT TO authenticated
WITH CHECK (private.can_write_taj_crm_org(organization_id));
DROP POLICY IF EXISTS visit_reports_org_update ON public.visit_reports;
CREATE POLICY visit_reports_org_update ON public.visit_reports FOR UPDATE TO authenticated
USING (private.can_write_taj_crm_org(organization_id))
WITH CHECK (private.can_write_taj_crm_org(organization_id));

DROP POLICY IF EXISTS followup_notifications_recipient_insert ON public.followup_notifications;
CREATE POLICY followup_notifications_recipient_insert ON public.followup_notifications FOR INSERT TO authenticated
WITH CHECK (
  recipient_id = (SELECT auth.uid())
  AND private.can_write_taj_crm_org(organization_id)
);

DROP POLICY IF EXISTS operation_events_org_insert ON public.operation_events;
CREATE POLICY operation_events_org_insert ON public.operation_events FOR INSERT TO authenticated
WITH CHECK (
  private.can_write_taj_crm_org(organization_id)
  AND actor_id = (SELECT auth.uid())
);

DROP POLICY IF EXISTS operation_events_org_read ON public.operation_events;
CREATE POLICY operation_events_org_read ON public.operation_events FOR SELECT TO authenticated
USING (
  private.is_org_member(organization_id)
  AND (
    coalesce((auth.jwt()->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
    OR module_key = 'taj' OR module_key LIKE 'taj.%'
  )
);


-- Notifications can be broadcast to an organization; restrict TAJ operators to TAJ-origin notifications.
DROP POLICY IF EXISTS taj_operator_scope_guard ON public.notifications;
CREATE POLICY taj_operator_scope_guard ON public.notifications AS RESTRICTIVE FOR ALL TO authenticated
USING (
  coalesce((auth.jwt()->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR source_module = 'taj' OR source_module LIKE 'taj.%'
)
WITH CHECK (
  coalesce((auth.jwt()->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR source_module = 'taj' OR source_module LIKE 'taj.%'
);

DROP POLICY IF EXISTS taj_operator_scope_guard ON public.operation_events;
CREATE POLICY taj_operator_scope_guard ON public.operation_events AS RESTRICTIVE FOR ALL TO authenticated
USING (
  coalesce((auth.jwt()->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR module_key = 'taj' OR module_key LIKE 'taj.%'
)
WITH CHECK (
  coalesce((auth.jwt()->'app_metadata'->>'dashboard_role'), '') <> 'taj_operator'
  OR module_key = 'taj' OR module_key LIKE 'taj.%'
);

COMMENT ON FUNCTION private.can_write_taj_crm_org(uuid) IS
'Allows organization writes for regular members, but TAJ operators only inside the controlled CRM visit transaction.';


-- Draft finalization is a second approved CRM write path and needs the same transaction-local scope.
CREATE OR REPLACE FUNCTION public.alfa_dragon_finalize_crm_draft(p_organization_id uuid, p_operation_id uuid, p_visit_report_id uuid, p_territory_id uuid, p_territory jsonb, p_cafe jsonb, p_contact jsonb, p_update_profile boolean DEFAULT false, p_followup jsonb DEFAULT NULL::jsonb, p_events jsonb DEFAULT '[]'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY INVOKER
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
declare
  v_actor uuid := auth.uid();
  v_org uuid := p_organization_id;
  v_report public.visit_reports%rowtype;
  v_territory_id uuid := p_territory_id;
  v_cafe_id uuid;
  v_contact_id uuid;
  v_followup_id uuid;
  v_status text;
  v_cafe_name text;
  v_event jsonb;
begin
  if v_actor is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  perform set_config('app.taj_crm_write','on',true);
  if v_org is null or not private.can_write_taj_crm_org(v_org) then raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501'; end if;
  if p_operation_id is null or p_visit_report_id is null then raise exception 'OPERATION_OR_REPORT_ID_REQUIRED' using errcode='22023'; end if;
  if p_cafe is null or jsonb_typeof(p_cafe) <> 'object' then raise exception 'CAFE_REQUIRED' using errcode='22023'; end if;

  select * into v_report
    from public.visit_reports
   where id=p_visit_report_id and organization_id=v_org
   for update;
  if not found then raise exception 'DRAFT_NOT_FOUND' using errcode='P0002'; end if;
  if v_report.status <> 'draft' then raise exception 'REPORT_IS_NOT_DRAFT' using errcode='22023'; end if;

  v_cafe_name := coalesce(nullif(btrim(p_cafe->>'name'),''),v_report.cafe_name_snapshot);
  if v_cafe_name is null then raise exception 'CAFE_NAME_REQUIRED' using errcode='22023'; end if;
  v_status := coalesce(nullif(v_report.cooperation_status,''),'negotiation');
  if v_status not in ('active','negotiation','near_purchase','temporarily_paused','unsuccessful') then
    raise exception 'INVALID_COOPERATION_STATUS' using errcode='22023';
  end if;

  if v_territory_id is null then
    if nullif(btrim(p_territory->>'name'),'') is null then raise exception 'TERRITORY_NAME_REQUIRED' using errcode='22023'; end if;
    insert into public.territories(name,north_boundary,south_boundary,east_boundary,west_boundary,description,organization_id)
    values (btrim(p_territory->>'name'),nullif(btrim(p_territory->>'north_boundary'),''),nullif(btrim(p_territory->>'south_boundary'),''),nullif(btrim(p_territory->>'east_boundary'),''),nullif(btrim(p_territory->>'west_boundary'),''),nullif(p_territory->>'description',''),v_org)
    returning id into v_territory_id;
  else
    perform 1 from public.territories where id=v_territory_id and organization_id=v_org;
    if not found then raise exception 'TERRITORY_NOT_FOUND' using errcode='P0002'; end if;
  end if;

  v_cafe_id := v_report.cafe_id;
  if v_cafe_id is null then
    insert into public.cafes(name,territory_id,address,neighborhood,city,phone,needs_summary,monthly_consumption_kg,current_supplier,notes,organization_id,cooperation_status,cooperation_status_updated_at,cooperation_status_note)
    values (v_cafe_name,v_territory_id,nullif(p_cafe->>'address',''),nullif(p_cafe->>'neighborhood',''),coalesce(nullif(p_cafe->>'city',''),'تهران'),nullif(p_cafe->>'phone',''),nullif(p_cafe->>'needs_summary',''),nullif(p_cafe->>'monthly_consumption_kg','')::numeric,nullif(p_cafe->>'current_supplier',''),nullif(p_cafe->>'notes',''),v_org,v_status,now(),v_report.cooperation_status_note)
    returning id into v_cafe_id;
  elsif p_update_profile then
    update public.cafes set
      name=v_cafe_name, territory_id=v_territory_id,
      address=nullif(p_cafe->>'address',''), phone=nullif(p_cafe->>'phone',''),
      needs_summary=nullif(p_cafe->>'needs_summary',''),
      monthly_consumption_kg=nullif(p_cafe->>'monthly_consumption_kg','')::numeric,
      current_supplier=nullif(p_cafe->>'current_supplier',''), notes=nullif(p_cafe->>'notes',''),
      cooperation_status=v_status,
      cooperation_status_note=v_report.cooperation_status_note,
      cooperation_status_updated_at=now(), updated_at=now(), updated_by=v_actor
    where id=v_cafe_id and organization_id=v_org;
    if not found then raise exception 'CAFE_NOT_FOUND' using errcode='P0002'; end if;
  else
    update public.cafes set
      cooperation_status=v_status,
      cooperation_status_note=v_report.cooperation_status_note,
      cooperation_status_updated_at=now(), updated_at=now(), updated_by=v_actor
    where id=v_cafe_id and organization_id=v_org;
    if not found then raise exception 'CAFE_NOT_FOUND' using errcode='P0002'; end if;
  end if;

  if p_contact is not null and nullif(btrim(p_contact->>'full_name'),'') is not null then
    if nullif(p_contact->>'id','') is not null then
      v_contact_id := (p_contact->>'id')::uuid;
      update public.customer_contacts set
        full_name=btrim(p_contact->>'full_name'),
        role_title=nullif(p_contact->>'role_title',''),
        phone=nullif(p_contact->>'phone',''),
        contact_role=coalesce(nullif(p_contact->>'contact_role',''),'purchasing'),
        is_primary=true, notes=nullif(p_contact->>'notes',''), updated_at=now(), updated_by=v_actor
      where id=v_contact_id and cafe_id=v_cafe_id and organization_id=v_org;
      if not found then raise exception 'CONTACT_NOT_FOUND' using errcode='P0002'; end if;
    else
      insert into public.customer_contacts(cafe_id,full_name,role_title,phone,contact_role,is_primary,is_decision_maker,notes,organization_id,created_by,updated_by)
      values(v_cafe_id,btrim(p_contact->>'full_name'),nullif(p_contact->>'role_title',''),nullif(p_contact->>'phone',''),coalesce(nullif(p_contact->>'contact_role',''),'purchasing'),true,coalesce((p_contact->>'is_decision_maker')::boolean,false),nullif(p_contact->>'notes',''),v_org,v_actor,v_actor)
      returning id into v_contact_id;
    end if;
  end if;

  update public.visit_reports set
    cafe_id=v_cafe_id,
    cafe_name_snapshot=v_cafe_name,
    manager_name_snapshot=coalesce(nullif(p_contact->>'full_name',''),manager_name_snapshot),
    phone_snapshot=coalesce(nullif(p_contact->>'phone',''),phone_snapshot),
    address_snapshot=coalesce(nullif(p_cafe->>'address',''),address_snapshot),
    needs_snapshot=coalesce(nullif(p_cafe->>'needs_summary',''),needs_snapshot),
    status='final',
    finalized_at=now(),
    updated_at=now(),
    updated_by=v_actor
  where id=p_visit_report_id and organization_id=v_org and status='draft';

  if p_followup is not null and nullif(p_followup->>'due_at','') is not null then
    insert into public.customer_followups(cafe_id,visit_report_id,due_at,title,details,status,organization_id,created_by,updated_by)
    values(v_cafe_id,p_visit_report_id,(p_followup->>'due_at')::timestamptz,coalesce(nullif(p_followup->>'title',''),'پیگیری مشتری'),nullif(p_followup->>'details',''),'open',v_org,v_actor,v_actor)
    returning id into v_followup_id;
    insert into public.followup_notifications(organization_id,followup_id,recipient_id,scheduled_for,payload)
    values(v_org,v_followup_id,v_actor,(p_followup->>'due_at')::timestamptz,jsonb_build_object('cafe_name',v_cafe_name,'title',coalesce(nullif(p_followup->>'title',''),'پیگیری مشتری')))
    on conflict (followup_id,recipient_id,scheduled_for) do nothing;
  end if;

  if jsonb_typeof(p_events)='array' then
    for v_event in select value from jsonb_array_elements(p_events) loop
      insert into public.operation_events(operation_id,organization_id,actor_id,module_key,entity_table,entity_id,stage_key,event_type,result_status,payload)
      values(p_operation_id,v_org,v_actor,'taj.crm',nullif(v_event->>'entity_table',''),case when nullif(v_event->>'entity_id','') is null then null else (v_event->>'entity_id')::uuid end,coalesce(nullif(v_event->>'stage_key',''),'finalize'),coalesce(nullif(v_event->>'event_type',''),'draft_finalized'),coalesce(nullif(v_event->>'result_status',''),'succeeded'),coalesce(v_event->'payload','{}'::jsonb));
    end loop;
  end if;

  return jsonb_build_object('saved',true,'draft_promoted',true,'visit_report_id',p_visit_report_id,'cafe_id',v_cafe_id,'contact_id',v_contact_id,'followup_id',v_followup_id,'cooperation_status',v_status);
end;
$function$
;


-- Combine overlapping generated-document INSERT grants without changing their effective authorization.
DROP POLICY IF EXISTS generated_documents_member_report_insert ON public.generated_documents;
DROP POLICY IF EXISTS generated_documents_org_insert ON public.generated_documents;
CREATE POLICY generated_documents_org_insert ON public.generated_documents FOR INSERT TO authenticated
WITH CHECK (
  private.can_write_org(organization_id)
  OR (
    record_type = 'section_report'
    AND private.is_org_member(organization_id)
    AND created_by = (select auth.uid())
  )
);

-- Keep JWT-derived policy predicates as initplans instead of evaluating auth.jwt() for every row.
DO $policy_initplan$
DECLARE
  policy_row record;
  using_expr text;
  check_expr text;
  alter_sql text;
BEGIN
  FOR policy_row IN
    SELECT schemaname, tablename, policyname, qual, with_check
    FROM pg_policies
    WHERE schemaname = 'public'
      AND (
        coalesce(qual, '') LIKE '%auth.jwt()%'
        OR coalesce(with_check, '') LIKE '%auth.jwt()%'
      )
  LOOP
    using_expr := CASE
      WHEN policy_row.qual IS NULL THEN NULL
      ELSE replace(policy_row.qual, 'auth.jwt()', '(select auth.jwt())')
    END;
    check_expr := CASE
      WHEN policy_row.with_check IS NULL THEN NULL
      ELSE replace(policy_row.with_check, 'auth.jwt()', '(select auth.jwt())')
    END;
    alter_sql := format('ALTER POLICY %I ON %I.%I',
      policy_row.policyname, policy_row.schemaname, policy_row.tablename);
    IF using_expr IS NOT NULL THEN
      alter_sql := alter_sql || format(' USING (%s)', using_expr);
    END IF;
    IF check_expr IS NOT NULL THEN
      alter_sql := alter_sql || format(' WITH CHECK (%s)', check_expr);
    END IF;
    EXECUTE alter_sql;
  END LOOP;
END
$policy_initplan$;
