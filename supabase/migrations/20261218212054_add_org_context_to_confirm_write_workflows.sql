update public.dashboard_workflows w
set source_tables = case when 'organizations' = any(w.source_tables) then w.source_tables else array_append(w.source_tables,'organizations') end,
    workflow = jsonb_set(
      w.workflow,
      '{operational_contract,read_tables}',
      (select jsonb_agg(to_jsonb(elem) order by elem)
       from (select distinct elem from jsonb_array_elements_text(coalesce(w.workflow->'operational_contract'->'read_tables','[]'::jsonb) || '["organizations"]'::jsonb) as e(elem)) q),
      true
    ),
    updated_at = now()
where w.workflow->'operational_contract'->>'mode' = 'confirm_write'
  and w.is_enabled = true;