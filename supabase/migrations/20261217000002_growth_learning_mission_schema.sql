-- Local isolated-CI schema reconstruction for the learning-mission tables.
-- These objects predate the checked-in access-grant migration but their original
-- table-creation migration is absent from this repository. No operational rows are seeded.

CREATE TABLE public.growth_learning_missions (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  organization_id uuid NOT NULL,
  user_id uuid NOT NULL,
  title text NOT NULL,
  skill text NOT NULL,
  current_level text,
  expected_result text NOT NULL,
  starts_on date NOT NULL,
  duration_days integer NOT NULL,
  deadline_on date GENERATED ALWAYS AS (((starts_on + duration_days) - 1)) STORED,
  status text DEFAULT 'active'::text NOT NULL,
  created_by uuid NOT NULL,
  updated_by uuid NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL,
  CONSTRAINT growth_learning_missions_pkey PRIMARY KEY (id),
  CONSTRAINT growth_learning_missions_duration_days_check CHECK (duration_days >= 1 AND duration_days <= 3650),
  CONSTRAINT growth_learning_missions_expected_result_check CHECK (length(btrim(expected_result)) >= 5 AND length(btrim(expected_result)) <= 3000),
  CONSTRAINT growth_learning_missions_skill_check CHECK (length(btrim(skill)) >= 2 AND length(btrim(skill)) <= 120),
  CONSTRAINT growth_learning_missions_status_check CHECK (status = ANY (ARRAY['active'::text,'paused'::text,'completed'::text,'abandoned'::text])),
  CONSTRAINT growth_learning_missions_title_check CHECK (length(btrim(title)) >= 3 AND length(btrim(title)) <= 180),
  CONSTRAINT growth_learning_missions_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id),
  CONSTRAINT growth_learning_missions_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT,
  CONSTRAINT growth_learning_missions_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES auth.users(id),
  CONSTRAINT growth_learning_missions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT
);

CREATE TABLE public.growth_learning_mission_steps (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  mission_id uuid NOT NULL,
  organization_id uuid NOT NULL,
  user_id uuid NOT NULL,
  step_order integer NOT NULL,
  title text NOT NULL,
  acceptance_criteria text NOT NULL,
  status text DEFAULT 'pending'::text NOT NULL,
  rejection_reason text,
  submitted_at timestamptz,
  reviewed_at timestamptz,
  reviewed_by uuid,
  completed_at timestamptz,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL,
  CONSTRAINT growth_learning_mission_steps_pkey PRIMARY KEY (id),
  CONSTRAINT growth_learning_mission_steps_mission_id_step_order_key UNIQUE (mission_id,step_order),
  CONSTRAINT growth_learning_mission_steps_acceptance_criteria_check CHECK (length(btrim(acceptance_criteria)) >= 3 AND length(btrim(acceptance_criteria)) <= 2000),
  CONSTRAINT growth_learning_mission_steps_check CHECK (status <> 'rejected' OR length(btrim(coalesce(rejection_reason,''))) >= 3),
  CONSTRAINT growth_learning_mission_steps_status_check CHECK (status = ANY (ARRAY['pending'::text,'in_progress'::text,'submitted'::text,'accepted'::text,'rejected'::text])),
  CONSTRAINT growth_learning_mission_steps_step_order_check CHECK (step_order > 0),
  CONSTRAINT growth_learning_mission_steps_title_check CHECK (length(btrim(title)) >= 2 AND length(btrim(title)) <= 240),
  CONSTRAINT growth_learning_mission_steps_mission_id_fkey FOREIGN KEY (mission_id) REFERENCES public.growth_learning_missions(id) ON DELETE RESTRICT,
  CONSTRAINT growth_learning_mission_steps_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT,
  CONSTRAINT growth_learning_mission_steps_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES auth.users(id),
  CONSTRAINT growth_learning_mission_steps_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT
);

CREATE INDEX growth_learning_missions_owner_deadline_idx
  ON public.growth_learning_missions USING btree (user_id,deadline_on,status);
CREATE INDEX growth_learning_steps_mission_order_idx
  ON public.growth_learning_mission_steps USING btree (mission_id,step_order);

ALTER TABLE public.growth_learning_missions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.growth_learning_mission_steps ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.growth_learning_missions FROM PUBLIC, anon, authenticated;
REVOKE ALL ON TABLE public.growth_learning_mission_steps FROM PUBLIC, anon;
GRANT ALL ON TABLE public.growth_learning_missions TO service_role;
GRANT ALL ON TABLE public.growth_learning_mission_steps TO service_role;

CREATE POLICY growth_learning_missions_owner_insert
  ON public.growth_learning_missions FOR INSERT TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()) AND created_by = (SELECT auth.uid()) AND updated_by = (SELECT auth.uid()) AND private.can_write_org(organization_id));
CREATE POLICY growth_learning_missions_owner_select
  ON public.growth_learning_missions FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()) AND private.is_org_member(organization_id));
CREATE POLICY growth_learning_missions_owner_update
  ON public.growth_learning_missions FOR UPDATE TO authenticated
  USING (user_id = (SELECT auth.uid()) AND private.can_write_org(organization_id))
  WITH CHECK (user_id = (SELECT auth.uid()) AND private.can_write_org(organization_id));
CREATE POLICY taj_operator_scope_guard
  ON public.growth_learning_missions AS RESTRICTIVE FOR ALL TO authenticated
  USING (COALESCE(((auth.jwt()->'app_metadata')->>'dashboard_role'),'') <> 'taj_operator')
  WITH CHECK (COALESCE(((auth.jwt()->'app_metadata')->>'dashboard_role'),'') <> 'taj_operator');

CREATE POLICY growth_learning_steps_owner_insert
  ON public.growth_learning_mission_steps FOR INSERT TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()) AND private.can_write_org(organization_id));
CREATE POLICY growth_learning_steps_owner_select
  ON public.growth_learning_mission_steps FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()) AND private.is_org_member(organization_id));
CREATE POLICY growth_learning_steps_owner_update
  ON public.growth_learning_mission_steps FOR UPDATE TO authenticated
  USING (user_id = (SELECT auth.uid()) AND private.can_write_org(organization_id))
  WITH CHECK (user_id = (SELECT auth.uid()) AND private.can_write_org(organization_id));
CREATE POLICY taj_operator_scope_guard
  ON public.growth_learning_mission_steps AS RESTRICTIVE FOR ALL TO authenticated
  USING (COALESCE(((auth.jwt()->'app_metadata')->>'dashboard_role'),'') <> 'taj_operator')
  WITH CHECK (COALESCE(((auth.jwt()->'app_metadata')->>'dashboard_role'),'') <> 'taj_operator');

CREATE VIEW public.growth_learning_mission_progress
WITH (security_invoker = true)
AS
SELECT
  m.id,
  m.organization_id,
  m.user_id,
  m.title,
  m.skill,
  m.current_level,
  m.expected_result,
  m.starts_on,
  m.duration_days,
  m.deadline_on,
  m.status,
  m.created_at,
  m.updated_at,
  count(s.id)::integer AS total_steps,
  count(s.id) FILTER (WHERE s.status = 'accepted'::text)::integer AS accepted_steps,
  CASE
    WHEN count(s.id) = 0 THEN 0::numeric
    ELSE round(100.0 * count(s.id) FILTER (WHERE s.status = 'accepted'::text)::numeric / count(s.id)::numeric, 1)
  END AS progress_percent
FROM public.growth_learning_missions m
LEFT JOIN public.growth_learning_mission_steps s ON s.mission_id = m.id
GROUP BY m.id;

REVOKE ALL ON TABLE public.growth_learning_mission_progress FROM PUBLIC, anon, authenticated;
GRANT ALL ON TABLE public.growth_learning_mission_progress TO service_role;
