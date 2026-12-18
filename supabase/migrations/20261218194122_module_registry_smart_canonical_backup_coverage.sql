-- ALFA DRAGON canonical module registry alignment.
-- Applied to the live Supabase project; this file mirrors the recorded migration version.
-- Keeps the four roots exactly: taj, alfa, growth, smart.
-- Renames the legacy fifth "command overlay" representation into the existing SMART root.
-- No operational customer, sales, finance, or mission rows are modified.

begin;

update public.dashboard_config
set config = jsonb_set(
  jsonb_set(
    (config - 'smart_command') ||
      jsonb_build_object(
        'smart',
        jsonb_set(
          coalesce(config->'smart_command','{}'::jsonb),
          '{display_key}',
          to_jsonb('smart'::text),
          true
        )
      ),
    '{roots,3,section_key}',
    to_jsonb('smart'::text),
    true
  ),
  '{smart,registry_key}',
  to_jsonb('smart'::text),
  true
),
config_version = config_version + 1,
updated_at = now()
where singleton = true
  and config ? 'smart_command';

do $$
declare
  r record;
  v_workflow jsonb;
  v_panel jsonb;
  v_visual_navigation jsonb;
  v_portals jsonb;
  v_portal jsonb;
  v_operational jsonb;
begin
  for r in
    select module_key, workflow
    from public.dashboard_workflows
    where module_key in ('taj','alfa','growth')
    for update
  loop
    v_workflow := r.workflow;

    -- Main module-specific visual key.
    v_panel := v_workflow #> '{ui_shell,panel_visuals}';
    if jsonb_typeof(v_panel) = 'object' and v_panel ? 'smart_command' then
      v_panel := (v_panel - 'smart_command') ||
        jsonb_build_object('smart', v_panel->'smart_command');
      v_workflow := jsonb_set(v_workflow,'{ui_shell,panel_visuals}',v_panel,true);
    end if;

    -- Root-level command center points to SMART, not a second overlay.
    if v_workflow #>> '{ui_shell,command_center,section_key}' = 'smart_command' then
      v_workflow := jsonb_set(
        v_workflow,
        '{ui_shell,command_center,section_key}',
        to_jsonb('smart'::text),
        true
      );
    end if;

    -- Legacy visual navigation contains a fourth command_overlay portal.
    v_visual_navigation := v_workflow #> '{ui_shell,visual_navigation}';
    if jsonb_typeof(v_visual_navigation) = 'object' then
      v_panel := v_visual_navigation->'panel_visuals';
      if jsonb_typeof(v_panel) = 'object' and v_panel ? 'smart_command' then
        v_panel := (v_panel - 'smart_command') ||
          jsonb_build_object('smart',v_panel->'smart_command');
        v_visual_navigation := jsonb_set(v_visual_navigation,'{panel_visuals}',v_panel,true);
      end if;

      v_portals := v_visual_navigation->'portals';
      if jsonb_typeof(v_portals) = 'array' and jsonb_array_length(v_portals) > 3 then
        v_portal := v_portals->3;
        if v_portal->>'key' = 'smart_command' then
          v_portal := (v_portal - 'not_a_root_module') ||
            jsonb_build_object(
              'key','smart',
              'kind','module',
              'visual_key','smart'
            );
          v_portals := jsonb_set(v_portals,'{3}',v_portal,true);
          v_visual_navigation := jsonb_set(v_visual_navigation,'{portals}',v_portals,true);
        end if;
      end if;

      v_workflow := jsonb_set(v_workflow,'{ui_shell,visual_navigation}',v_visual_navigation,true);
    end if;

    -- Rename obsolete SMART-specific metadata keys and values.
    v_operational := v_workflow->'operational_contract';
    if jsonb_typeof(v_operational) = 'object' then
      if v_operational ? 'smart_command_purpose'
         or v_operational ? 'smart_command_is_root_module' then
        v_operational :=
          (v_operational - 'smart_command_purpose' - 'smart_command_is_root_module') ||
          jsonb_build_object(
            'smart_purpose',v_operational->'smart_command_purpose',
            'smart_is_root_module',v_operational->'smart_command_is_root_module'
          );
      end if;
      if v_operational->>'fourth_dashboard_section' = 'smart_command' then
        v_operational := jsonb_set(
          v_operational,
          '{fourth_dashboard_section}',
          to_jsonb('smart'::text),
          true
        );
      end if;
      v_workflow := jsonb_set(v_workflow,'{operational_contract}',v_operational,true);
    end if;

    update public.dashboard_workflows
    set workflow = v_workflow,
        workflow_version = workflow_version + 1
    where module_key = r.module_key;
  end loop;
end $$;

update public.dashboard_workflows
set workflow = jsonb_set(
  workflow,
  '{operational_contract,mode}',
  to_jsonb('cross_module_smart'::text),
  true
),
workflow_version = workflow_version + 1
where module_key = 'smart'
  and workflow #>> '{operational_contract,mode}' = 'cross_module_smart_command';

do $$
declare
  v_roots text[];
begin
  select array_agg(module_key order by sort_order)
    into v_roots
  from public.dashboard_modules
  where is_enabled = true and parent_key is null;

  if v_roots is distinct from array['taj','alfa','growth','smart']::text[] then
    raise exception 'ROOT_MODULE_REGISTRY_MISMATCH: %', v_roots;
  end if;

  if exists (
    select 1 from public.dashboard_config
    where singleton = true and config ? 'smart_command'
  ) then
    raise exception 'LEGACY_SMART_CONFIG_KEY_REMAINS';
  end if;

  if exists (
    select 1 from public.dashboard_workflows
    where workflow::text ilike '%smart_command%'
  ) then
    raise exception 'LEGACY_SMART_WORKFLOW_REFERENCE_REMAINS';
  end if;

  if exists (
    select 1
    from public.dashboard_workflows w
    cross join lateral jsonb_array_elements(w.workflow #> '{ui_shell,visual_navigation,portals}') p
    where w.module_key in ('taj','alfa','growth')
      and p->>'kind' = 'command_overlay'
  ) then
    raise exception 'LEGACY_COMMAND_OVERLAY_REMAINS';
  end if;
end $$;

commit;
