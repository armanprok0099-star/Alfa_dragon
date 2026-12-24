-- Reconstructed missing historical schema migration; schema only, no mission or user rows.
CREATE TABLE public.growth_learning_missions (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid NOT NULL,
  "title" text NOT NULL,
  "skill" text NOT NULL,
  "current_level" text,
  "expected_result" text NOT NULL,
  "starts_on" date NOT NULL,
  "duration_days" integer NOT NULL,
  "deadline_on" date GENERATED ALWAYS AS (((starts_on + duration_days) - 1)) STORED,
  "status" text DEFAULT 'active'::text NOT NULL,
  "created_by" uuid NOT NULL,
  "updated_by" uuid NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE public.growth_learning_mission_steps (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "mission_id" uuid NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid NOT NULL,
  "step_order" integer NOT NULL,
  "title" text NOT NULL,
  "acceptance_criteria" text NOT NULL,
  "status" text DEFAULT 'pending'::text NOT NULL,
  "rejection_reason" text,
  "submitted_at" timestamp with time zone,
  "reviewed_at" timestamp with time zone,
  "reviewed_by" uuid,
  "completed_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
-- Non-foreign-key constraints before foreign keys.
ALTER TABLE ONLY public."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_acceptance_criteria_check" CHECK (((length(btrim(acceptance_criteria)) >= 3) AND (length(btrim(acceptance_criteria)) <= 2000)));
ALTER TABLE ONLY public."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_check" CHECK (((status <> 'rejected'::text) OR (length(btrim(COALESCE(rejection_reason, ''::text))) >= 3)));
ALTER TABLE ONLY public."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_mission_id_step_order_key" UNIQUE (mission_id, step_order);
ALTER TABLE ONLY public."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY public."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_status_check" CHECK ((status = ANY (ARRAY['pending'::text, 'in_progress'::text, 'submitted'::text, 'accepted'::text, 'rejected'::text])));
ALTER TABLE ONLY public."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_step_order_check" CHECK ((step_order > 0));
ALTER TABLE ONLY public."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_title_check" CHECK (((length(btrim(title)) >= 2) AND (length(btrim(title)) <= 240)));
ALTER TABLE ONLY public."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_duration_days_check" CHECK (((duration_days >= 1) AND (duration_days <= 3650)));
ALTER TABLE ONLY public."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_expected_result_check" CHECK (((length(btrim(expected_result)) >= 5) AND (length(btrim(expected_result)) <= 3000)));
ALTER TABLE ONLY public."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY public."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_skill_check" CHECK (((length(btrim(skill)) >= 2) AND (length(btrim(skill)) <= 120)));
ALTER TABLE ONLY public."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_status_check" CHECK ((status = ANY (ARRAY['active'::text, 'paused'::text, 'completed'::text, 'abandoned'::text])));
ALTER TABLE ONLY public."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_title_check" CHECK (((length(btrim(title)) >= 3) AND (length(btrim(title)) <= 180)));
ALTER TABLE ONLY public."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_mission_id_fkey" FOREIGN KEY (mission_id) REFERENCES growth_learning_missions(id) ON DELETE RESTRICT;
ALTER TABLE ONLY public."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY public."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_reviewed_by_fkey" FOREIGN KEY (reviewed_by) REFERENCES auth.users(id);
ALTER TABLE ONLY public."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
ALTER TABLE ONLY public."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id);
ALTER TABLE ONLY public."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY public."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id);
ALTER TABLE ONLY public."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;
-- Supporting indexes.
CREATE UNIQUE INDEX IF NOT EXISTS growth_learning_mission_steps_pkey ON public.growth_learning_mission_steps USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS growth_learning_mission_steps_mission_id_step_order_key ON public.growth_learning_mission_steps USING btree (mission_id, step_order);
CREATE INDEX IF NOT EXISTS growth_learning_steps_mission_order_idx ON public.growth_learning_mission_steps USING btree (mission_id, step_order);
CREATE UNIQUE INDEX IF NOT EXISTS growth_learning_missions_pkey ON public.growth_learning_missions USING btree (id);
CREATE INDEX IF NOT EXISTS growth_learning_missions_owner_deadline_idx ON public.growth_learning_missions USING btree (user_id, deadline_on, status);
-- Progress view.
CREATE OR REPLACE VIEW public.growth_learning_mission_progress WITH (security_invoker=true) AS
SELECT m.id,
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
   FROM growth_learning_missions m
     LEFT JOIN growth_learning_mission_steps s ON s.mission_id = m.id
  GROUP BY m.id;
-- Mission-to-operations trigger.
CREATE OR REPLACE FUNCTION private.sync_operational_mission_from_source()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'private', 'auth', 'pg_temp'
AS $function$
declare v jsonb:=to_jsonb(new);v_table text:=tg_table_name;v_module text;v_submodule text;v_date_text text;v_deadline timestamptz;v_title text;v_description text;v_status text:='planned';
begin
 if coalesce(v->>'organization_id','')='' or coalesce(v->>'id','')='' then return new;end if;
 v_module:=case when v_table like 'alfa_%' then 'alfa' when v_table like 'growth_%' or v_table='daily_tasks' then 'growth' else 'taj' end;
 v_submodule:=case v_table
  when 'customer_followups' then 'taj.crm' when 'daily_missions' then 'taj.missions' when 'invoices' then 'taj.sales' when 'product_price_versions' then 'taj.products'
  when 'alfa_accounts' then 'alfa.accounts' when 'alfa_opportunities' then 'alfa.opportunities' when 'alfa_followups' then 'alfa.followups' when 'alfa_proposals' then 'alfa.proposals' when 'alfa_supplier_quotes' then 'alfa.quotes' when 'alfa_contracts' then 'alfa.proposals'
  when 'growth_actions' then 'growth.routine' when 'daily_tasks' then 'growth.routine' when 'growth_days' then 'growth.routine' when 'growth_goals' then 'growth.routine' when 'growth_habits' then 'growth.habits'
  when 'growth_learning_missions' then 'growth.learning' when 'growth_learning_sessions' then 'growth.learning' when 'growth_workouts' then 'growth.fitness' else v_module end;
 v_date_text:=coalesce(v->>'due_at',v->>'next_action_at',v->>'scheduled_at',v->>'deadline_on',v->>'mission_date',v->>'task_date',v->>'expected_decision_date',v->>'validity_until',v->>'quote_valid_until',v->>'ends_at',v->>'delivery_date',v->>'effective_to',v->>'growth_date',v->>'workout_date',v->>'session_date',v->>'target_date',v->>'ends_on');
 if coalesce(v_date_text,'')='' then return new;end if;
 if v_date_text ~ '^\d{4}-\d{2}-\d{2}$' then v_deadline:=((v_date_text::date+1)::timestamp at time zone 'Asia/Tehran')-interval '1 second';else v_deadline:=v_date_text::timestamptz;end if;
 v_title:=coalesce(nullif(v->>'title',''),nullif(v->>'name',''),nullif(v->>'account_name',''),nullif(v->>'contract_title',''),nullif(v->>'next_action',''),nullif(v->>'product_or_service',''),nullif(v->>'customer_name_snapshot',''),nullif(v->>'proposal_code',''),case when v_table='daily_missions' then 'مأموریت روزانه — '||coalesce(v->>'territory_name_snapshot','بدون محدوده') end,case when v_table='invoices' then 'تحویل فاکتور شماره '||coalesce(v->>'invoice_number','') end,case when v_table='product_price_versions' then 'پایان اعتبار قیمت محصول' end,'عملیات زمان‌دار — '||v_table);
 v_description:=coalesce(nullif(v->>'details',''),nullif(v->>'description',''),nullif(v->>'notes',''),nullif(v->>'next_step',''),nullif(v->>'expected_result',''),nullif(v->>'route_notes',''),nullif(v->>'delivery_terms',''),nullif(v->>'payment_terms',''));
 if lower(coalesce(v->>'status','')) in ('completed','done','visited','final','accepted') or coalesce(v->>'is_completed','false')='true' or (v_table='alfa_followups' and coalesce(v->>'outcome','')<>'') then v_status:='awaiting_review';
 elsif lower(coalesce(v->>'status','')) in ('cancelled','canceled','rejected','abandoned') then v_status:='cancelled';
 elsif lower(coalesce(v->>'status','')) in ('in_progress','active') then v_status:='in_progress';end if;
 insert into public.operational_missions(organization_id,source_module,source_submodule,source_record_type,source_record_id,title,description,allocated_minutes,deadline_at,status,created_by,assigned_to)
 values((v->>'organization_id')::uuid,v_module,v_submodule,v_table,(v->>'id')::uuid,v_title,v_description,null,v_deadline,v_status,auth.uid(),auth.uid())
 on conflict(source_record_type,source_record_id) where source_record_type is not null and source_record_id is not null
 do update set title=excluded.title,description=excluded.description,source_module=excluded.source_module,source_submodule=excluded.source_submodule,deadline_at=excluded.deadline_at,status=case when public.operational_missions.status in ('completed','cancelled') then public.operational_missions.status else excluded.status end,updated_by=auth.uid();
 return new;
end;$function$;
CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.growth_learning_missions FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();
-- Row-level security and TAJ operator isolation.
ALTER TABLE public.growth_learning_missions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.growth_learning_mission_steps ENABLE ROW LEVEL SECURITY;
CREATE POLICY "growth_learning_steps_owner_insert" ON public."growth_learning_mission_steps" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_learning_steps_owner_select" ON public."growth_learning_mission_steps" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "growth_learning_steps_owner_update" ON public."growth_learning_mission_steps" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "taj_operator_scope_guard" ON public."growth_learning_mission_steps" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));
CREATE POLICY "growth_learning_missions_owner_insert" ON public."growth_learning_missions" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (created_by = ( SELECT auth.uid() AS uid)) AND (updated_by = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_learning_missions_owner_select" ON public."growth_learning_missions" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "growth_learning_missions_owner_update" ON public."growth_learning_missions" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "taj_operator_scope_guard" ON public."growth_learning_missions" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));
GRANT ALL PRIVILEGES ON TABLE public.growth_learning_missions TO service_role;
GRANT ALL PRIVILEGES ON TABLE public.growth_learning_mission_steps TO service_role;
GRANT SELECT ON TABLE public.growth_learning_mission_progress TO service_role;
