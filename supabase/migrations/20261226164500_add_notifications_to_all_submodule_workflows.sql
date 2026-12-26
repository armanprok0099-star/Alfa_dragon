-- Expose the existing, RLS-scoped reminder inbox in every submodule.
-- This changes workflow metadata only; it does not create, update, or delete user records.
UPDATE public.dashboard_workflows
SET source_tables = array_append(COALESCE(source_tables, ARRAY[]::text[]), 'notifications'),
    workflow_version = workflow_version + 1
WHERE module_key = ANY (ARRAY[
  'taj.products','taj.crm','taj.sales','taj.missions','taj.reports',
  'alfa.accounts','alfa.opportunities','alfa.requirements','alfa.evidence',
  'alfa.suppliers','alfa.quotes','alfa.proposals','alfa.followups','alfa.analytics',
  'growth.health','growth.fitness','growth.routine','growth.finance','growth.learning','growth.habits',
  'smart.overview','smart.cross_analysis','smart.risks','smart.priorities'
]::text[])
AND NOT ('notifications' = ANY(COALESCE(source_tables, ARRAY[]::text[])));
