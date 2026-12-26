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

-- Put each module's two shared operational submodules first in its own menu.
-- Existing specialized submodules remain enabled and keep their identities.
UPDATE public.dashboard_modules
SET sort_order = CASE module_key
  WHEN 'taj.missions' THEN 1 WHEN 'taj.reports' THEN 2 WHEN 'taj.products' THEN 3 WHEN 'taj.crm' THEN 4 WHEN 'taj.sales' THEN 5
  WHEN 'alfa.followups' THEN 1 WHEN 'alfa.analytics' THEN 2 WHEN 'alfa.accounts' THEN 3 WHEN 'alfa.opportunities' THEN 4
  WHEN 'alfa.requirements' THEN 5 WHEN 'alfa.evidence' THEN 6 WHEN 'alfa.suppliers' THEN 7 WHEN 'alfa.quotes' THEN 8 WHEN 'alfa.proposals' THEN 9
  WHEN 'growth.routine' THEN 1 WHEN 'growth.habits' THEN 2 WHEN 'growth.health' THEN 3 WHEN 'growth.fitness' THEN 4
  WHEN 'growth.finance' THEN 5 WHEN 'growth.learning' THEN 6
  WHEN 'smart.priorities' THEN 1 WHEN 'smart.overview' THEN 2 WHEN 'smart.cross_analysis' THEN 3 WHEN 'smart.risks' THEN 4
  ELSE sort_order
END
WHERE module_key IN (
  'taj.missions','taj.reports','taj.products','taj.crm','taj.sales',
  'alfa.followups','alfa.analytics','alfa.accounts','alfa.opportunities','alfa.requirements','alfa.evidence','alfa.suppliers','alfa.quotes','alfa.proposals',
  'growth.routine','growth.habits','growth.health','growth.fitness','growth.finance','growth.learning',
  'smart.overview','smart.priorities','smart.cross_analysis','smart.risks'
);

-- SMART priorities owns the personal cross-module action queue. It may create
-- centrally tracked missions; source records in the other modules remain read-only.
UPDATE public.dashboard_workflows
SET write_policy='confirm',
    source_tables=array(
      SELECT DISTINCT unnest(COALESCE(source_tables,ARRAY[]::text[]) || ARRAY['operational_missions','operation_events','notifications','organizations']::text[])
    ),
    workflow=COALESCE(workflow,'{}'::jsonb) || jsonb_build_object(
      'operational_contract',
      COALESCE(workflow->'operational_contract','{}'::jsonb) || jsonb_build_object(
        'entry_table','operational_missions',
        'write_tables',jsonb_build_array('operational_missions')
      ),
      'specialized_flow',
      COALESCE(workflow->'specialized_flow','{}'::jsonb) || jsonb_build_object(
        'validation_rules',jsonb_build_array(
          'امتیاز و وزن‌ها آشکار',
          'ظرفیت و مهلت لحاظ شود',
          'فقط مأموریت‌های صف SMART در این بخش ساخته شوند',
          'داده‌های مبدأ در ماژول مالک بدون تغییر بمانند'
        ),
        'execution_sequence',jsonb_build_array(
          'دریافت فرصت‌ها و موعدهای واقعی',
          'حذف موارد تکراری و بسته‌شده',
          'امتیازدهی شفاف اثر، فوریت، هزینه و اعتماد',
          'کنترل ظرفیت و وابستگی',
          'ساخت مأموریت SMART با مسئول و موعد',
          'ارجاع اقدام تخصصی به ماژول مالک'
        )
      )
    ),
    workflow_version=workflow_version+1
WHERE module_key='smart.priorities';
