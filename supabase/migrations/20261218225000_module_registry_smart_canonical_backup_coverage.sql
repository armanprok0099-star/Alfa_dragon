-- ALFA DRAGON canonical module registry alignment.
-- Staged for review: do not apply until the owner approves the exact SQL preview.
-- Keeps the four roots exactly: taj, alfa, growth, smart.
-- Renames only structural legacy references; no operational rows are touched.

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

update public.dashboard_workflows
set workflow = jsonb_set(
  jsonb_set(
    workflow,
    '{ui_shell,panel_visuals}',
    (
      (workflow #> '{ui_shell,panel_visuals}') - 'smart_command'
    ) || jsonb_build_object(
      'smart',
      workflow #> '{ui_shell,panel_visuals,smart_command}'
    ),
    true
  ),
  '{ui_shell,command_center,section_key}',
  to_jsonb('smart'::text),
  true
),
workflow_version = workflow_version + 1
where module_key in ('taj','alfa','growth')
  and (
    (workflow #> '{ui_shell,panel_visuals}') ? 'smart_command'
    or workflow #>> '{ui_shell,command_center,section_key}' = 'smart_command'
  );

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
    where (workflow #> '{ui_shell,panel_visuals}') ? 'smart_command'
       or workflow #>> '{ui_shell,command_center,section_key}' = 'smart_command'
       or workflow #>> '{operational_contract,mode}' = 'cross_module_smart_command'
  ) then
    raise exception 'LEGACY_SMART_WORKFLOW_REFERENCE_REMAINS';
  end if;
end $$;

commit;
