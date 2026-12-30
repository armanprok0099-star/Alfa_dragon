-- CRM may read its own generated PDF document records so the signed PDF worker
-- can complete a selected-day archive export. No operational records are changed.

update public.dashboard_workflows
set
  workflow = jsonb_set(
    jsonb_set(
      coalesce(workflow, '{}'::jsonb),
      '{specialized_flow,required_source_tables}',
      (
        select to_jsonb(array(
          select distinct table_name
          from unnest(
            coalesce(
              array(select jsonb_array_elements_text(workflow->'specialized_flow'->'required_source_tables')),
              array[]::text[]
            ) || array['generated_documents']::text[]
          ) as table_name
          order by table_name
        ))
      ),
      true
    ),
    '{operational_contract,read_tables}',
    to_jsonb(array(
      select distinct table_name
      from unnest(coalesce(source_tables,array[]::text[]) || array['generated_documents']::text[]) as table_name
      order by table_name
    )),
    true
  ),
  source_tables = array(
    select distinct table_name
    from unnest(coalesce(source_tables,array[]::text[]) || array['generated_documents']::text[]) as table_name
    order by table_name
  ),
  workflow_version = workflow_version + 1,
  updated_at = now()
where module_key='taj.crm'
  and not ('generated_documents' = any(coalesce(source_tables,array[]::text[])));
