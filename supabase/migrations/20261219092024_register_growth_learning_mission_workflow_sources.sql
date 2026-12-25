-- Register the dedicated learning mission tables and progress view in the Growth and SMART read allowlists.
-- Metadata only; no learning mission, session, user, or organization records are copied.
UPDATE public.dashboard_workflows
SET source_tables = ARRAY['daily_missions', 'growth_goals', 'growth_learning_mission_progress', 'growth_learning_mission_steps', 'growth_learning_missions', 'growth_learning_sessions', 'mission_requirements', 'mission_stops', 'operation_events', 'operational_missions', 'organizations']::text[],
    workflow = jsonb_set(
      COALESCE(workflow, '{}'::jsonb),
      '{specialized_flow,required_source_tables}',
      '["growth_learning_sessions","growth_goals","operation_events"]'::jsonb,
      true
    ),
    updated_at = now()
WHERE module_key = 'growth.learning';

UPDATE public.dashboard_workflows
SET source_tables = ARRAY['activity_logs', 'alfa_accounts', 'alfa_contracts', 'alfa_evidence', 'alfa_followups', 'alfa_opportunities', 'alfa_pipeline_summary', 'alfa_priority_accounts', 'alfa_proposals', 'alfa_requirements', 'alfa_strategy_settings', 'alfa_supplier_quotes', 'alfa_suppliers', 'cafes', 'customer_contacts', 'customer_followups', 'daily_missions', 'daily_operation_reports', 'daily_tasks', 'followup_notifications', 'growth_actions', 'growth_days', 'growth_finance_entries', 'growth_goals', 'growth_habit_logs', 'growth_habits', 'growth_health_logs', 'growth_learning_mission_progress', 'growth_learning_missions', 'growth_learning_sessions', 'growth_workouts', 'invoice_items', 'invoices', 'mission_stops', 'notifications', 'operation_events', 'operational_missions', 'organizations', 'product_price_versions', 'products', 'taj_crm_visit_reports_default', 'territories', 'territory_neighborhoods', 'visit_reports']::text[],
    updated_at = now()
WHERE module_key = 'smart';
