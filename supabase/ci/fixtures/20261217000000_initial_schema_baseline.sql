-- Local schema baseline reconstructed from verified 2026-12-17 ALFA DRAGON logical snapshot.
-- Only static dashboard registry/config rows are seeded; no customer, account, credential, token, or operational rows are included.
-- Consolidates schema migrations through 2026-12-15; migrations from 2026-12-18 onward remain separate.
-- CI FIXTURE ONLY. The isolated-database workflow stages this file temporarily; never deploy it to Production.
-- LOCAL RESET ONLY. Refuse to run against any existing ALFA DRAGON database.
DO $baseline_guard$
BEGIN
  IF to_regclass('public.organizations') IS NOT NULL
     OR to_regclass('public.dashboard_modules') IS NOT NULL THEN
    RAISE EXCEPTION 'LOCAL_BASELINE_ONLY: refusing to apply a consolidated snapshot over an existing database';
  END IF;
END
$baseline_guard$;
SET LOCAL search_path TO public, extensions, private;
CREATE SCHEMA IF NOT EXISTS private;
CREATE SCHEMA IF NOT EXISTS extensions;

-- Manually consumed by the SECURITY DEFINER cafe-code trigger; preserve the live start value.
CREATE SEQUENCE private.cafe_code_seq
  AS bigint
  START WITH 6
  INCREMENT BY 1
  MINVALUE 1
  MAXVALUE 9223372036854775807
  CACHE 1
  NO CYCLE;
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS pg_cron WITH SCHEMA pg_catalog;
CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;

CREATE TABLE "private"."backup_archives" (
  "archive_id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "archive_date" date NOT NULL,
  "archive_version" integer DEFAULT 1 NOT NULL,
  "archive_type" text NOT NULL,
  "storage_provider" text DEFAULT 'supabase_storage'::text NOT NULL,
  "file_name" text NOT NULL,
  "storage_path" text NOT NULL,
  "storage_object_id" text,
  "size_bytes" bigint,
  "sha256" text,
  "event_count" integer DEFAULT 0 NOT NULL,
  "table_count" integer DEFAULT 0 NOT NULL,
  "first_event_at" timestamp with time zone,
  "last_event_at" timestamp with time zone,
  "status" text DEFAULT 'prepared'::text NOT NULL,
  "manifest" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "created_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
  "uploaded_at" timestamp with time zone,
  "verified_at" timestamp with time zone,
  "error_message" text
);
CREATE TABLE "private"."backup_daily_health" (
  "archive_date" date NOT NULL,
  "operational_event_archives" integer DEFAULT 0 NOT NULL,
  "logical_database_archives" integer DEFAULT 0 NOT NULL,
  "storage_object_archives" integer DEFAULT 0 NOT NULL,
  "missing_types" text[] DEFAULT '{}'::text[] NOT NULL,
  "status" text NOT NULL,
  "checked_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "private"."backup_events" (
  "event_id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "occurred_at" timestamp with time zone DEFAULT clock_timestamp() NOT NULL,
  "transaction_id" bigint DEFAULT txid_current() NOT NULL,
  "schema_name" text NOT NULL,
  "table_name" text NOT NULL,
  "operation" text NOT NULL,
  "entity_id" text,
  "organization_id" uuid,
  "actor_id" uuid,
  "old_record" jsonb,
  "new_record" jsonb,
  "payload_sha256" text NOT NULL,
  "schema_version" smallint DEFAULT 1 NOT NULL,
  "source" text DEFAULT 'postgres_trigger'::text NOT NULL
);
CREATE TABLE "private"."backup_external_copies" (
  "archive_id" uuid NOT NULL,
  "provider" text NOT NULL,
  "remote_path" text NOT NULL,
  "remote_file_id" text,
  "remote_content_hash" text,
  "status" text DEFAULT 'uploaded'::text NOT NULL,
  "uploaded_at" timestamp with time zone,
  "error_message" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."activity_logs" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "entity_type" text NOT NULL,
  "entity_id" uuid NOT NULL,
  "action" text NOT NULL,
  "details" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "occurred_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."alfa_accounts" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "account_name" text NOT NULL,
  "account_type" text DEFAULT 'organization'::text NOT NULL,
  "national_id" text,
  "website" text,
  "province" text,
  "city" text,
  "address" text,
  "industry" text,
  "estimated_monthly_consumption_kg" numeric(14,2),
  "estimated_monthly_spend" numeric(18,2),
  "contact_status" text DEFAULT 'uncontacted'::text NOT NULL,
  "source_url" text,
  "source_notes" text,
  "priority_score" integer DEFAULT 0 NOT NULL,
  "next_action_at" timestamp with time zone,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."alfa_contracts" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "opportunity_id" uuid NOT NULL,
  "contract_code" text,
  "contract_title" text NOT NULL,
  "counterparty_reference" text,
  "status" text DEFAULT 'draft'::text NOT NULL,
  "contract_value" numeric(18,2),
  "currency" text DEFAULT 'TOMAN'::text NOT NULL,
  "signed_at" date,
  "starts_at" date,
  "ends_at" date,
  "renewal_notice_days" integer,
  "delivery_schedule" text,
  "payment_schedule" text,
  "performance_guarantee" numeric(18,2),
  "penalty_terms" text,
  "document_ref" text,
  "owner_notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."alfa_evidence" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "account_id" uuid NOT NULL,
  "opportunity_id" uuid,
  "evidence_type" text NOT NULL,
  "title" text NOT NULL,
  "source_url" text,
  "document_reference" text,
  "evidence_date" date,
  "observed_products" text,
  "observed_supplier" text,
  "observed_quantity" numeric(14,2),
  "observed_value" numeric(18,2),
  "currency" text DEFAULT 'TOMAN'::text NOT NULL,
  "verification_status" text DEFAULT 'unverified'::text NOT NULL,
  "evidence_summary" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."alfa_followups" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "account_id" uuid NOT NULL,
  "opportunity_id" uuid,
  "contact_name" text,
  "contact_role" text,
  "channel" text DEFAULT 'call'::text NOT NULL,
  "interaction_at" timestamp with time zone DEFAULT now() NOT NULL,
  "outcome" text,
  "objection" text,
  "commitment" text,
  "next_action" text,
  "next_action_at" timestamp with time zone,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."alfa_opportunities" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "account_id" uuid NOT NULL,
  "title" text NOT NULL,
  "opportunity_type" text DEFAULT 'supply_contract'::text NOT NULL,
  "stage" text DEFAULT 'research'::text NOT NULL,
  "estimated_invoice_value" numeric(18,2),
  "currency" text DEFAULT 'TOMAN'::text NOT NULL,
  "probability_percent" integer DEFAULT 10 NOT NULL,
  "expected_decision_date" date,
  "source_url" text,
  "source_reference" text,
  "evidence_quality" text DEFAULT 'unverified'::text NOT NULL,
  "competitor_or_incumbent" text,
  "loss_reason" text,
  "next_step" text,
  "next_action_at" timestamp with time zone,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."alfa_password_recovery" (
  "user_id" uuid NOT NULL,
  "password_hash" text NOT NULL,
  "password_salt" text NOT NULL,
  "hash_iterations" integer DEFAULT 310000 NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."alfa_password_recovery_attempts" (
  "id" bigint NOT NULL,
  "email_fingerprint" text NOT NULL,
  "ip_fingerprint" text NOT NULL,
  "attempted_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."alfa_proposals" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "opportunity_id" uuid NOT NULL,
  "proposal_code" text,
  "proposal_type" text DEFAULT 'commercial'::text NOT NULL,
  "total_value" numeric(18,2),
  "currency" text DEFAULT 'TOMAN'::text NOT NULL,
  "gross_margin_percent" numeric(7,3),
  "validity_until" date,
  "delivery_terms" text,
  "payment_terms" text,
  "document_ref" text,
  "status" text DEFAULT 'draft'::text NOT NULL,
  "sent_at" timestamp with time zone,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."alfa_requirements" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "opportunity_id" uuid NOT NULL,
  "product_category" text NOT NULL,
  "product_specification" text,
  "estimated_monthly_quantity" numeric(14,2),
  "unit" text DEFAULT 'kg'::text NOT NULL,
  "estimated_unit_price" numeric(18,2),
  "target_unit_price" numeric(18,2),
  "delivery_frequency" text,
  "packaging_requirements" text,
  "quality_or_brand_requirements" text,
  "certainty" text DEFAULT 'estimated'::text NOT NULL,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."alfa_strategy_settings" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "strategy_name" text DEFAULT 'ALFA national supply contracts'::text NOT NULL,
  "geography" text DEFAULT 'کل ایران'::text NOT NULL,
  "target_invoice_min" numeric(18,2) DEFAULT 500000000 NOT NULL,
  "target_invoice_max" numeric(18,2) DEFAULT 1000000000 NOT NULL,
  "currency" text DEFAULT 'TOMAN'::text NOT NULL,
  "customer_definition" text DEFAULT 'سازمان‌ها، پیمانکاران و مجموعه‌های دارای مصرف بالا'::text NOT NULL,
  "sourcing_model" text DEFAULT 'تأمین از شبکه تأمین‌کنندگان تأییدشده'::text NOT NULL,
  "product_scope" text[] DEFAULT ARRAY['قهوه رست‌شده'::text, 'هات‌چاکلت و کاپوچینو'::text, 'ماسالا و چای کرک'::text, 'قهوه فوری و کافی‌میکس'::text, 'پودرهای اختصاصی نوشیدنی'::text] NOT NULL,
  "qualification_rule" text DEFAULT 'وجود شواهد خرید/مصرف، نیاز قابل‌تأمین، مسیر دسترسی به تصمیم‌گیرنده و امکان رسیدن به مبلغ هدف'::text NOT NULL,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."alfa_supplier_quotes" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "supplier_id" uuid NOT NULL,
  "opportunity_id" uuid,
  "product_or_service" text NOT NULL,
  "specification" text,
  "unit" text DEFAULT 'kg'::text NOT NULL,
  "unit_price" numeric(18,2) NOT NULL,
  "currency" text DEFAULT 'TOMAN'::text NOT NULL,
  "minimum_order_quantity" numeric(14,2),
  "lead_time_days" integer,
  "quote_valid_until" date,
  "shipping_cost" numeric(18,2),
  "payment_terms" text,
  "source_reference" text,
  "quote_status" text DEFAULT 'received'::text NOT NULL,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."alfa_suppliers" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "supplier_name" text NOT NULL,
  "supplier_type" text DEFAULT 'manufacturer'::text NOT NULL,
  "product_categories" text[] DEFAULT '{}'::text[] NOT NULL,
  "province" text,
  "city" text,
  "contact_name" text,
  "contact_phone" text,
  "website" text,
  "capacity_notes" text,
  "verification_status" text DEFAULT 'unverified'::text NOT NULL,
  "payment_terms" text,
  "delivery_terms" text,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."cafes" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "name" text NOT NULL,
  "territory_id" uuid,
  "address" text,
  "neighborhood" text,
  "city" text,
  "phone" text,
  "email" text,
  "needs_summary" text,
  "monthly_consumption_kg" numeric(12,3),
  "current_supplier" text,
  "status" text DEFAULT 'active'::text NOT NULL,
  "notes" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "archived_at" timestamp with time zone,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid,
  "cooperation_status" text DEFAULT 'negotiation'::text NOT NULL,
  "cooperation_status_updated_at" timestamp with time zone,
  "cooperation_status_note" text,
  "cafe_code" text
);
CREATE TABLE "public"."customer_contacts" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "cafe_id" uuid NOT NULL,
  "full_name" text NOT NULL,
  "role_title" text,
  "phone" text,
  "email" text,
  "contact_role" text DEFAULT 'other'::text NOT NULL,
  "is_primary" boolean DEFAULT false NOT NULL,
  "is_decision_maker" boolean DEFAULT false NOT NULL,
  "notes" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."customer_followups" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "cafe_id" uuid,
  "visit_report_id" uuid,
  "due_at" timestamp with time zone NOT NULL,
  "title" text NOT NULL,
  "details" text,
  "status" text DEFAULT 'open'::text NOT NULL,
  "completed_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."daily_missions" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "mission_date" date DEFAULT CURRENT_DATE NOT NULL,
  "territory_id" uuid,
  "territory_name_snapshot" text,
  "north_boundary" text,
  "south_boundary" text,
  "east_boundary" text,
  "west_boundary" text,
  "route_notes" text,
  "status" text DEFAULT 'planned'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."daily_operation_reports" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "report_date" date NOT NULL,
  "timezone" text DEFAULT 'Asia/Tehran'::text NOT NULL,
  "status" text DEFAULT 'queued'::text NOT NULL,
  "event_count" integer DEFAULT 0 NOT NULL,
  "pdf_path" text,
  "zip_path" text,
  "pdf_sha256" text,
  "zip_sha256" text,
  "manifest" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "generated_at" timestamp with time zone,
  "error_message" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."daily_tasks" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "growth_day_id" uuid,
  "task_date" date DEFAULT CURRENT_DATE NOT NULL,
  "title" text NOT NULL,
  "description" text,
  "category" text,
  "sort_order" integer DEFAULT 0 NOT NULL,
  "is_completed" boolean DEFAULT false NOT NULL,
  "completed_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid,
  "user_id" uuid DEFAULT auth.uid() NOT NULL
);
CREATE TABLE "public"."dashboard_config" (
  "singleton" boolean DEFAULT true NOT NULL,
  "config_version" integer DEFAULT 1 NOT NULL,
  "config" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_by" uuid
);
CREATE TABLE "public"."dashboard_modules" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "module_key" text NOT NULL,
  "title" text NOT NULL,
  "is_enabled" boolean DEFAULT false NOT NULL,
  "sort_order" integer DEFAULT 0 NOT NULL,
  "parent_key" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."dashboard_workflows" (
  "module_key" text NOT NULL,
  "workflow_version" integer DEFAULT 1 NOT NULL,
  "navigation_mode" text DEFAULT 'in_place'::text NOT NULL,
  "write_policy" text DEFAULT 'confirm'::text NOT NULL,
  "workflow" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "source_tables" text[] DEFAULT '{}'::text[] NOT NULL,
  "is_enabled" boolean DEFAULT true NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."followup_notifications" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "followup_id" uuid NOT NULL,
  "recipient_id" uuid NOT NULL,
  "scheduled_for" timestamp with time zone NOT NULL,
  "status" text DEFAULT 'pending'::text NOT NULL,
  "delivered_at" timestamp with time zone,
  "payload" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."generated_documents" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "record_type" text NOT NULL,
  "record_id" uuid NOT NULL,
  "bucket_id" text DEFAULT 'alfa-dragon-documents'::text NOT NULL,
  "object_path" text,
  "file_name" text NOT NULL,
  "mime_type" text DEFAULT 'application/pdf'::text NOT NULL,
  "status" text DEFAULT 'pending'::text NOT NULL,
  "error_message" text,
  "generated_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."growth_actions" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "growth_day_id" uuid NOT NULL,
  "title" text NOT NULL,
  "details" text,
  "sort_order" integer DEFAULT 0 NOT NULL,
  "is_completed" boolean DEFAULT false NOT NULL,
  "scheduled_at" timestamp with time zone,
  "completed_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid,
  "user_id" uuid DEFAULT auth.uid() NOT NULL
);
CREATE TABLE "public"."growth_days" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "challenge_day" integer,
  "growth_date" date DEFAULT CURRENT_DATE NOT NULL,
  "title" text,
  "reflection" text,
  "daily_progress_percent" numeric(5,2) DEFAULT 0 NOT NULL,
  "status" text DEFAULT 'planned'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "jalali_date" text,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid,
  "user_id" uuid DEFAULT auth.uid() NOT NULL
);
CREATE TABLE "public"."growth_finance_entries" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid DEFAULT auth.uid() NOT NULL,
  "entry_date" date DEFAULT CURRENT_DATE NOT NULL,
  "entry_type" text NOT NULL,
  "category" text NOT NULL,
  "amount" numeric(18,2) NOT NULL,
  "currency" text DEFAULT 'TOMAN'::text NOT NULL,
  "description" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."growth_goals" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid DEFAULT auth.uid() NOT NULL,
  "title" text NOT NULL,
  "area" text NOT NULL,
  "target_value" numeric(18,2),
  "current_value" numeric(18,2) DEFAULT 0 NOT NULL,
  "unit" text,
  "starts_on" date DEFAULT CURRENT_DATE NOT NULL,
  "target_date" date,
  "status" text DEFAULT 'active'::text NOT NULL,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."growth_habit_logs" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid DEFAULT auth.uid() NOT NULL,
  "habit_id" uuid NOT NULL,
  "log_date" date DEFAULT CURRENT_DATE NOT NULL,
  "status" text NOT NULL,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."growth_habits" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid DEFAULT auth.uid() NOT NULL,
  "name" text NOT NULL,
  "category" text,
  "target_per_week" smallint DEFAULT 7 NOT NULL,
  "sort_order" integer DEFAULT 0 NOT NULL,
  "is_active" boolean DEFAULT true NOT NULL,
  "starts_on" date DEFAULT CURRENT_DATE NOT NULL,
  "ends_on" date,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."growth_health_logs" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid DEFAULT auth.uid() NOT NULL,
  "log_date" date DEFAULT CURRENT_DATE NOT NULL,
  "energy_score" smallint,
  "sleep_hours" numeric(4,2),
  "water_ml" integer,
  "morning_mobility_done" boolean DEFAULT false NOT NULL,
  "exercise_done" boolean DEFAULT false NOT NULL,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."growth_learning_sessions" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid DEFAULT auth.uid() NOT NULL,
  "session_date" date DEFAULT CURRENT_DATE NOT NULL,
  "skill" text NOT NULL,
  "topic" text,
  "duration_minutes" integer,
  "learning_method" text,
  "outcome" text,
  "next_step" text,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."growth_workouts" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid DEFAULT auth.uid() NOT NULL,
  "workout_date" date DEFAULT CURRENT_DATE NOT NULL,
  "workout_type" text NOT NULL,
  "duration_minutes" integer,
  "intensity" text,
  "exercises" jsonb DEFAULT '[]'::jsonb NOT NULL,
  "result_text" text,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."invoice_items" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "invoice_id" uuid NOT NULL,
  "product_id" uuid,
  "product_name_snapshot" text NOT NULL,
  "quantity" numeric(14,3) NOT NULL,
  "unit" text DEFAULT 'kg'::text NOT NULL,
  "unit_price" numeric(14,2) NOT NULL,
  "line_total" numeric(16,2),
  "sort_order" integer DEFAULT 0 NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."invoices" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "invoice_number" bigint NOT NULL,
  "cafe_id" uuid,
  "customer_name_snapshot" text NOT NULL,
  "manager_name_snapshot" text,
  "phone_snapshot" text,
  "issue_date" date DEFAULT CURRENT_DATE NOT NULL,
  "delivery_date" date DEFAULT CURRENT_DATE NOT NULL,
  "status" text DEFAULT 'draft'::text NOT NULL,
  "currency" text,
  "subtotal" numeric(14,2) DEFAULT 0 NOT NULL,
  "discount" numeric(14,2) DEFAULT 0 NOT NULL,
  "tax" numeric(14,2) DEFAULT 0 NOT NULL,
  "total" numeric(14,2) DEFAULT 0 NOT NULL,
  "notes" text,
  "finalized_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."mission_requirements" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "operational_mission_id" uuid NOT NULL,
  "requirement_text" text NOT NULL,
  "is_completed" boolean DEFAULT false NOT NULL,
  "sort_order" integer DEFAULT 0 NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."mission_stops" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "mission_id" uuid NOT NULL,
  "stop_number" smallint NOT NULL,
  "cafe_id" uuid,
  "stop_type" text DEFAULT 'new'::text NOT NULL,
  "status" text DEFAULT 'pending'::text NOT NULL,
  "notes" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."notifications" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "source_module" text NOT NULL,
  "record_type" text,
  "record_id" uuid,
  "title" text NOT NULL,
  "body" text,
  "notification_type" text DEFAULT 'info'::text NOT NULL,
  "scheduled_at" timestamp with time zone,
  "is_read" boolean DEFAULT false NOT NULL,
  "is_dismissed" boolean DEFAULT false NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid,
  "recipient_id" uuid,
  "delivery_status" text DEFAULT 'in_app'::text NOT NULL,
  "delivered_at" timestamp with time zone,
  "delivery_error" text
);
CREATE TABLE "public"."operation_events" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "operation_id" uuid NOT NULL,
  "organization_id" uuid NOT NULL,
  "actor_id" uuid,
  "module_key" text NOT NULL,
  "entity_table" text,
  "entity_id" uuid,
  "stage_key" text NOT NULL,
  "event_type" text NOT NULL,
  "result_status" text DEFAULT 'recorded'::text NOT NULL,
  "payload" jsonb DEFAULT '{}'::jsonb NOT NULL,
  "occurred_at" timestamp with time zone DEFAULT now() NOT NULL,
  "timezone" text DEFAULT 'Asia/Tehran'::text NOT NULL
);
CREATE TABLE "public"."operational_missions" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "title" text NOT NULL,
  "description" text,
  "allocated_minutes" integer NOT NULL,
  "required_items" text,
  "expected_achievements" text,
  "status" text DEFAULT 'planned'::text NOT NULL,
  "started_at" timestamp with time zone,
  "deadline_at" timestamp with time zone,
  "finished_at" timestamp with time zone,
  "actual_duration_seconds" integer,
  "result_text" text,
  "achieved_items" text,
  "remaining_items" text,
  "needs_followup" boolean,
  "follow_up_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "source_module" text DEFAULT 'taj'::text NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."organization_members" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid NOT NULL,
  "role" text NOT NULL,
  "status" text DEFAULT 'active'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."organizations" (
  "id" uuid NOT NULL,
  "name" text NOT NULL,
  "slug" text NOT NULL,
  "status" text DEFAULT 'active'::text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."product_price_versions" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "product_id" uuid NOT NULL,
  "price_label" text DEFAULT 'قیمت فروش'::text NOT NULL,
  "unit" text DEFAULT 'kg'::text NOT NULL,
  "currency" text,
  "price" numeric(14,2) NOT NULL,
  "effective_from" date DEFAULT CURRENT_DATE NOT NULL,
  "effective_to" date,
  "is_current" boolean DEFAULT true NOT NULL,
  "notes" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."products" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "group_code" text NOT NULL,
  "product_type" text NOT NULL,
  "name" text NOT NULL,
  "sku" text,
  "species" text,
  "origin_name" text,
  "origin_country" text,
  "arabica_percent" numeric(5,2),
  "robusta_percent" numeric(5,2),
  "grade" text,
  "default_unit" text DEFAULT 'kg'::text NOT NULL,
  "description" text,
  "is_active" boolean DEFAULT true NOT NULL,
  "sort_order" integer DEFAULT 0 NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."profiles" (
  "id" uuid NOT NULL,
  "email" text,
  "display_name" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."push_subscriptions" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid NOT NULL,
  "identity" text NOT NULL,
  "platform" text DEFAULT 'web'::text NOT NULL,
  "subscription" jsonb NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."taj_neighborhood_aliases" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "neighborhood_id" uuid NOT NULL,
  "alias_name" text NOT NULL,
  "normalized_alias" text NOT NULL,
  "validation_status" text DEFAULT 'needs_review'::text NOT NULL,
  "source_note" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."taj_neighborhood_catalog" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "source_key" text NOT NULL,
  "source_feature_index" integer NOT NULL,
  "canonical_name" text NOT NULL,
  "normalized_name" text NOT NULL,
  "municipality_district" smallint,
  "validation_status" text DEFAULT 'needs_review'::text NOT NULL,
  "validation_note" text,
  "source_dataset" text DEFAULT 'osm_tehran_geojson_v1'::text NOT NULL,
  "source_url" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "public"."territories" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "name" text NOT NULL,
  "description" text,
  "north_boundary" text,
  "south_boundary" text,
  "east_boundary" text,
  "west_boundary" text,
  "is_active" boolean DEFAULT true NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);
CREATE TABLE "public"."territory_neighborhoods" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "territory_id" uuid NOT NULL,
  "neighborhood_id" uuid NOT NULL,
  "is_active" boolean DEFAULT true NOT NULL,
  "validation_status" text DEFAULT 'needs_review'::text NOT NULL,
  "created_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "ended_at" timestamp with time zone
);
CREATE TABLE "public"."visit_reports" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "mission_id" uuid,
  "mission_stop_id" uuid,
  "cafe_id" uuid,
  "visit_type" text NOT NULL,
  "cafe_name_snapshot" text NOT NULL,
  "manager_name_snapshot" text,
  "phone_snapshot" text,
  "address_snapshot" text,
  "needs_snapshot" text,
  "report_text" text,
  "visit_number" integer,
  "follow_up_at" timestamp with time zone,
  "status" text DEFAULT 'draft'::text NOT NULL,
  "finalized_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid,
  "cooperation_status" text,
  "cooperation_status_note" text
);

-- Empty schema-only support tables; secret-bearing values are deliberately not restored.
CREATE TABLE "private"."bootstrap_owner" (
  "organization_id" uuid NOT NULL,
  "owner_email" text NOT NULL,
  "enabled" boolean DEFAULT true NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "private"."dropbox_connection" (
  "singleton" boolean DEFAULT true NOT NULL,
  "account_id" text,
  "account_email" text,
  "display_name" text,
  "connected_at" timestamp with time zone,
  "token_updated_at" timestamp with time zone
);
CREATE TABLE "private"."dropbox_oauth_sessions" (
  "state" text NOT NULL,
  "code_verifier" text NOT NULL,
  "expires_at" timestamp with time zone NOT NULL,
  "consumed_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);
CREATE TABLE "private"."dropbox_setup_tokens" (
  "token_hash" text NOT NULL,
  "expires_at" timestamp with time zone NOT NULL,
  "consumed_at" timestamp with time zone,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE "public"."pdf_worker_config" (
  "singleton" boolean DEFAULT true NOT NULL,
  "worker_token" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
);

-- Constraints
ALTER TABLE ONLY "public"."pdf_worker_config" ADD CONSTRAINT "pdf_worker_config_pkey" PRIMARY KEY (singleton);
ALTER TABLE ONLY "public"."pdf_worker_config" ADD CONSTRAINT "pdf_worker_config_singleton_check" CHECK (singleton);
ALTER TABLE ONLY "private"."backup_archives" ADD CONSTRAINT "backup_archives_archive_date_archive_version_archive_type_key" UNIQUE (archive_date, archive_version, archive_type);
ALTER TABLE ONLY "private"."backup_archives" ADD CONSTRAINT "backup_archives_pkey" PRIMARY KEY (archive_id);
ALTER TABLE ONLY "private"."backup_daily_health" ADD CONSTRAINT "backup_daily_health_pkey" PRIMARY KEY (archive_date);
ALTER TABLE ONLY "private"."backup_events" ADD CONSTRAINT "backup_events_pkey" PRIMARY KEY (event_id);
ALTER TABLE ONLY "private"."backup_external_copies" ADD CONSTRAINT "backup_external_copies_pkey" PRIMARY KEY (archive_id, provider);
ALTER TABLE ONLY "private"."bootstrap_owner" ADD CONSTRAINT "bootstrap_owner_owner_email_key" UNIQUE (owner_email);
ALTER TABLE ONLY "private"."bootstrap_owner" ADD CONSTRAINT "bootstrap_owner_pkey" PRIMARY KEY (organization_id);
ALTER TABLE ONLY "private"."dropbox_connection" ADD CONSTRAINT "dropbox_connection_pkey" PRIMARY KEY (singleton);
ALTER TABLE ONLY "private"."dropbox_oauth_sessions" ADD CONSTRAINT "dropbox_oauth_sessions_pkey" PRIMARY KEY (state);
ALTER TABLE ONLY "private"."dropbox_setup_tokens" ADD CONSTRAINT "dropbox_setup_tokens_pkey" PRIMARY KEY (token_hash);
ALTER TABLE ONLY "public"."activity_logs" ADD CONSTRAINT "activity_logs_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_organization_id_id_key" UNIQUE (organization_id, id);
ALTER TABLE ONLY "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_organization_id_national_id_key" UNIQUE (organization_id, national_id);
ALTER TABLE ONLY "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_organization_id_id_key" UNIQUE (organization_id, id);
ALTER TABLE ONLY "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_organization_id_id_key" UNIQUE (organization_id, id);
ALTER TABLE ONLY "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_organization_id_id_key" UNIQUE (organization_id, id);
ALTER TABLE ONLY "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_organization_id_id_key" UNIQUE (organization_id, id);
ALTER TABLE ONLY "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."alfa_password_recovery" ADD CONSTRAINT "alfa_password_recovery_pkey" PRIMARY KEY (user_id);
ALTER TABLE ONLY "public"."alfa_password_recovery_attempts" ADD CONSTRAINT "alfa_password_recovery_attempts_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_organization_id_id_key" UNIQUE (organization_id, id);
ALTER TABLE ONLY "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."alfa_requirements" ADD CONSTRAINT "alfa_requirements_organization_id_id_key" UNIQUE (organization_id, id);
ALTER TABLE ONLY "public"."alfa_requirements" ADD CONSTRAINT "alfa_requirements_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."alfa_strategy_settings" ADD CONSTRAINT "alfa_strategy_settings_organization_id_id_key" UNIQUE (organization_id, id);
ALTER TABLE ONLY "public"."alfa_strategy_settings" ADD CONSTRAINT "alfa_strategy_settings_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_organization_id_id_key" UNIQUE (organization_id, id);
ALTER TABLE ONLY "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."alfa_suppliers" ADD CONSTRAINT "alfa_suppliers_organization_id_id_key" UNIQUE (organization_id, id);
ALTER TABLE ONLY "public"."alfa_suppliers" ADD CONSTRAINT "alfa_suppliers_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."cafes" ADD CONSTRAINT "cafes_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."cafes" ADD CONSTRAINT "cafes_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."customer_followups" ADD CONSTRAINT "customer_followups_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."daily_missions" ADD CONSTRAINT "daily_missions_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."daily_missions" ADD CONSTRAINT "daily_missions_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."daily_operation_reports" ADD CONSTRAINT "daily_operation_reports_organization_id_report_date_key" UNIQUE (organization_id, report_date);
ALTER TABLE ONLY "public"."daily_operation_reports" ADD CONSTRAINT "daily_operation_reports_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."dashboard_config" ADD CONSTRAINT "dashboard_config_pkey" PRIMARY KEY (singleton);
ALTER TABLE ONLY "public"."dashboard_modules" ADD CONSTRAINT "dashboard_modules_module_key_key" UNIQUE (module_key);
ALTER TABLE ONLY "public"."dashboard_modules" ADD CONSTRAINT "dashboard_modules_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_pkey" PRIMARY KEY (module_key);
ALTER TABLE ONLY "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_followup_id_recipient_id_scheduled_f_key" UNIQUE (followup_id, recipient_id, scheduled_for);
ALTER TABLE ONLY "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."generated_documents" ADD CONSTRAINT "generated_documents_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."growth_actions" ADD CONSTRAINT "growth_actions_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."growth_days" ADD CONSTRAINT "growth_days_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."growth_days" ADD CONSTRAINT "growth_days_id_org_user_unique" UNIQUE (id, organization_id, user_id);
ALTER TABLE ONLY "public"."growth_days" ADD CONSTRAINT "growth_days_org_user_date_unique" UNIQUE (organization_id, user_id, growth_date);
ALTER TABLE ONLY "public"."growth_days" ADD CONSTRAINT "growth_days_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."growth_goals" ADD CONSTRAINT "growth_goals_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."growth_goals" ADD CONSTRAINT "growth_goals_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_habit_day_unique" UNIQUE (habit_id, log_date);
ALTER TABLE ONLY "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."growth_habits" ADD CONSTRAINT "growth_habits_id_org_user_unique" UNIQUE (id, organization_id, user_id);
ALTER TABLE ONLY "public"."growth_habits" ADD CONSTRAINT "growth_habits_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_user_day_unique" UNIQUE (organization_id, user_id, log_date);
ALTER TABLE ONLY "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."invoice_items" ADD CONSTRAINT "invoice_items_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."invoices" ADD CONSTRAINT "invoices_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."invoices" ADD CONSTRAINT "invoices_invoice_number_key" UNIQUE (invoice_number);
ALTER TABLE ONLY "public"."invoices" ADD CONSTRAINT "invoices_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_mission_id_stop_number_key" UNIQUE (mission_id, stop_number);
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."notifications" ADD CONSTRAINT "notifications_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."operation_events" ADD CONSTRAINT "operation_events_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."operational_missions" ADD CONSTRAINT "operational_missions_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."operational_missions" ADD CONSTRAINT "operational_missions_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."organization_members" ADD CONSTRAINT "organization_members_organization_id_user_id_key" UNIQUE (organization_id, user_id);
ALTER TABLE ONLY "public"."organization_members" ADD CONSTRAINT "organization_members_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."organizations" ADD CONSTRAINT "organizations_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."organizations" ADD CONSTRAINT "organizations_slug_key" UNIQUE (slug);
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_sku_key" UNIQUE (sku);
ALTER TABLE ONLY "public"."profiles" ADD CONSTRAINT "profiles_email_key" UNIQUE (email);
ALTER TABLE ONLY "public"."profiles" ADD CONSTRAINT "profiles_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."push_subscriptions" ADD CONSTRAINT "push_subscriptions_organization_id_user_id_identity_key" UNIQUE (organization_id, user_id, identity);
ALTER TABLE ONLY "public"."push_subscriptions" ADD CONSTRAINT "push_subscriptions_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."taj_neighborhood_aliases" ADD CONSTRAINT "taj_neighborhood_aliases_neighborhood_id_normalized_alias_key" UNIQUE (neighborhood_id, normalized_alias);
ALTER TABLE ONLY "public"."taj_neighborhood_aliases" ADD CONSTRAINT "taj_neighborhood_aliases_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."taj_neighborhood_catalog" ADD CONSTRAINT "taj_neighborhood_catalog_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."taj_neighborhood_catalog" ADD CONSTRAINT "taj_neighborhood_catalog_source_key_key" UNIQUE (source_key);
ALTER TABLE ONLY "public"."territories" ADD CONSTRAINT "territories_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."territories" ADD CONSTRAINT "territories_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_organization_id_territory_id_neighb_key" UNIQUE (organization_id, territory_id, neighborhood_id);
ALTER TABLE ONLY "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_id_org_unique" UNIQUE (id, organization_id);
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_pkey" PRIMARY KEY (id);
ALTER TABLE ONLY "private"."backup_archives" ADD CONSTRAINT "backup_archives_archive_type_check" CHECK (archive_type = ANY (ARRAY['operational_events'::text, 'logical_database_snapshot'::text, 'full_database'::text, 'storage_objects'::text]));
ALTER TABLE ONLY "private"."backup_archives" ADD CONSTRAINT "backup_archives_archive_version_check" CHECK (archive_version > 0);
ALTER TABLE ONLY "private"."backup_archives" ADD CONSTRAINT "backup_archives_event_count_check" CHECK (event_count >= 0);
ALTER TABLE ONLY "private"."backup_archives" ADD CONSTRAINT "backup_archives_size_bytes_check" CHECK (size_bytes IS NULL OR size_bytes >= 0);
ALTER TABLE ONLY "private"."backup_archives" ADD CONSTRAINT "backup_archives_status_check" CHECK (status = ANY (ARRAY['prepared'::text, 'uploaded'::text, 'verified'::text, 'failed'::text]));
ALTER TABLE ONLY "private"."backup_archives" ADD CONSTRAINT "backup_archives_table_count_check" CHECK (table_count >= 0);
ALTER TABLE ONLY "private"."backup_daily_health" ADD CONSTRAINT "backup_daily_health_status_check" CHECK (status = ANY (ARRAY['complete'::text, 'partial'::text]));
ALTER TABLE ONLY "private"."backup_events" ADD CONSTRAINT "backup_events_operation_check" CHECK (operation = ANY (ARRAY['INSERT'::text, 'UPDATE'::text, 'DELETE'::text, 'BASELINE'::text]));
ALTER TABLE ONLY "private"."backup_external_copies" ADD CONSTRAINT "backup_external_copies_provider_check" CHECK (provider = 'dropbox'::text);
ALTER TABLE ONLY "private"."backup_external_copies" ADD CONSTRAINT "backup_external_copies_status_check" CHECK (status = ANY (ARRAY['uploaded'::text, 'failed'::text]));
ALTER TABLE ONLY "private"."dropbox_connection" ADD CONSTRAINT "dropbox_connection_singleton_check" CHECK (singleton);
ALTER TABLE ONLY "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_account_type_check" CHECK (account_type = ANY (ARRAY['organization'::text, 'contractor'::text, 'distributor'::text, 'hotel_group'::text, 'catering'::text, 'government'::text, 'private_company'::text, 'other'::text]));
ALTER TABLE ONLY "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_contact_status_check" CHECK (contact_status = ANY (ARRAY['uncontacted'::text, 'identified'::text, 'contacted'::text, 'qualified'::text, 'disqualified'::text, 'active_customer'::text]));
ALTER TABLE ONLY "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_priority_score_check" CHECK (priority_score >= 0 AND priority_score <= 100);
ALTER TABLE ONLY "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_check" CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at >= starts_at);
ALTER TABLE ONLY "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_status_check" CHECK (status = ANY (ARRAY['draft'::text, 'internal_approval'::text, 'submitted'::text, 'awarded'::text, 'signed'::text, 'active'::text, 'suspended'::text, 'completed'::text, 'terminated'::text, 'expired'::text]));
ALTER TABLE ONLY "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_evidence_type_check" CHECK (evidence_type = ANY (ARRAY['purchase_order'::text, 'invoice'::text, 'tender_notice'::text, 'contract_award'::text, 'supplier_record'::text, 'product_catalog'::text, 'website'::text, 'public_statement'::text, 'other'::text]));
ALTER TABLE ONLY "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_verification_status_check" CHECK (verification_status = ANY (ARRAY['unverified'::text, 'partially_verified'::text, 'verified'::text, 'rejected'::text]));
ALTER TABLE ONLY "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_channel_check" CHECK (channel = ANY (ARRAY['call'::text, 'email'::text, 'meeting'::text, 'visit'::text, 'messaging'::text, 'tender_portal'::text, 'other'::text]));
ALTER TABLE ONLY "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_evidence_quality_check" CHECK (evidence_quality = ANY (ARRAY['unverified'::text, 'secondary'::text, 'documented'::text, 'confirmed'::text]));
ALTER TABLE ONLY "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_opportunity_type_check" CHECK (opportunity_type = ANY (ARRAY['supply_contract'::text, 'tender'::text, 'framework_agreement'::text, 'private_label'::text, 'recurring_supply'::text, 'other'::text]));
ALTER TABLE ONLY "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_probability_percent_check" CHECK (probability_percent >= 0 AND probability_percent <= 100);
ALTER TABLE ONLY "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_stage_check" CHECK (stage = ANY (ARRAY['research'::text, 'qualified'::text, 'discovery'::text, 'supplier_check'::text, 'costing'::text, 'proposal'::text, 'negotiation'::text, 'won'::text, 'lost'::text, 'on_hold'::text]));
ALTER TABLE ONLY "public"."alfa_password_recovery" ADD CONSTRAINT "alfa_password_recovery_hash_iterations_check" CHECK (hash_iterations >= 200000);
ALTER TABLE ONLY "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_proposal_type_check" CHECK (proposal_type = ANY (ARRAY['commercial'::text, 'technical'::text, 'final_offer'::text, 'contract_draft'::text]));
ALTER TABLE ONLY "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_status_check" CHECK (status = ANY (ARRAY['draft'::text, 'internal_review'::text, 'approved'::text, 'sent'::text, 'revised'::text, 'accepted'::text, 'rejected'::text, 'expired'::text]));
ALTER TABLE ONLY "public"."alfa_requirements" ADD CONSTRAINT "alfa_requirements_certainty_check" CHECK (certainty = ANY (ARRAY['estimated'::text, 'customer_stated'::text, 'documented'::text, 'confirmed'::text]));
ALTER TABLE ONLY "public"."alfa_strategy_settings" ADD CONSTRAINT "alfa_strategy_settings_check" CHECK (target_invoice_max >= target_invoice_min);
ALTER TABLE ONLY "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_quote_status_check" CHECK (quote_status = ANY (ARRAY['requested'::text, 'received'::text, 'under_review'::text, 'approved'::text, 'rejected'::text, 'expired'::text]));
ALTER TABLE ONLY "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_unit_price_check" CHECK (unit_price >= 0::numeric);
ALTER TABLE ONLY "public"."alfa_suppliers" ADD CONSTRAINT "alfa_suppliers_supplier_type_check" CHECK (supplier_type = ANY (ARRAY['manufacturer'::text, 'roaster'::text, 'wholesaler'::text, 'importer'::text, 'distributor'::text, 'logistics'::text, 'other'::text]));
ALTER TABLE ONLY "public"."alfa_suppliers" ADD CONSTRAINT "alfa_suppliers_verification_status_check" CHECK (verification_status = ANY (ARRAY['unverified'::text, 'contacted'::text, 'verified'::text, 'approved'::text, 'blocked'::text]));
ALTER TABLE ONLY "public"."cafes" ADD CONSTRAINT "cafes_cooperation_status_check" CHECK (cooperation_status = ANY (ARRAY['active'::text, 'negotiation'::text, 'near_purchase'::text, 'temporarily_paused'::text, 'unsuccessful'::text]));
ALTER TABLE ONLY "public"."cafes" ADD CONSTRAINT "cafes_status_check" CHECK (status = ANY (ARRAY['active'::text, 'prospect'::text, 'inactive'::text, 'archived'::text]));
ALTER TABLE ONLY "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_contact_role_check" CHECK (contact_role = ANY (ARRAY['manager'::text, 'purchasing'::text, 'other'::text]));
ALTER TABLE ONLY "public"."customer_followups" ADD CONSTRAINT "customer_followups_status_check" CHECK (status = ANY (ARRAY['open'::text, 'done'::text, 'cancelled'::text]));
ALTER TABLE ONLY "public"."daily_missions" ADD CONSTRAINT "daily_missions_status_check" CHECK (status = ANY (ARRAY['planned'::text, 'in_progress'::text, 'completed'::text, 'cancelled'::text]));
ALTER TABLE ONLY "public"."daily_operation_reports" ADD CONSTRAINT "daily_operation_reports_status_check" CHECK (status = ANY (ARRAY['queued'::text, 'processing'::text, 'complete'::text, 'partial'::text, 'failed'::text]));
ALTER TABLE ONLY "public"."dashboard_config" ADD CONSTRAINT "dashboard_config_config_check" CHECK (jsonb_typeof(config) = 'object'::text);
ALTER TABLE ONLY "public"."dashboard_config" ADD CONSTRAINT "dashboard_config_config_version_check" CHECK (config_version > 0);
ALTER TABLE ONLY "public"."dashboard_config" ADD CONSTRAINT "dashboard_config_singleton_check" CHECK (singleton);
ALTER TABLE ONLY "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_navigation_mode_check" CHECK (navigation_mode = 'in_place'::text);
ALTER TABLE ONLY "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_workflow_check" CHECK (jsonb_typeof(workflow) = 'object'::text);
ALTER TABLE ONLY "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_workflow_version_check" CHECK (workflow_version > 0);
ALTER TABLE ONLY "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_write_policy_check" CHECK (write_policy = ANY (ARRAY['confirm'::text, 'read_only'::text]));
ALTER TABLE ONLY "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_status_check" CHECK (status = ANY (ARRAY['pending'::text, 'delivered'::text, 'dismissed'::text, 'failed'::text]));
ALTER TABLE ONLY "public"."generated_documents" ADD CONSTRAINT "generated_documents_record_type_check" CHECK (record_type = ANY (ARRAY['cafe'::text, 'customer_contact'::text, 'territory'::text, 'product'::text, 'product_price'::text, 'daily_mission'::text, 'invoice'::text, 'visit_report'::text, 'operational_mission'::text, 'growth_day'::text, 'growth_action'::text, 'daily_task'::text, 'customer_followup'::text]));
ALTER TABLE ONLY "public"."generated_documents" ADD CONSTRAINT "generated_documents_status_check" CHECK (status = ANY (ARRAY['pending'::text, 'ready'::text, 'failed'::text]));
ALTER TABLE ONLY "public"."growth_days" ADD CONSTRAINT "growth_days_daily_progress_percent_check" CHECK (daily_progress_percent >= 0::numeric AND daily_progress_percent <= 100::numeric);
ALTER TABLE ONLY "public"."growth_days" ADD CONSTRAINT "growth_days_status_check" CHECK (status = ANY (ARRAY['planned'::text, 'in_progress'::text, 'completed'::text]));
ALTER TABLE ONLY "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_amount_check" CHECK (amount > 0::numeric);
ALTER TABLE ONLY "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_currency_check" CHECK (length(btrim(currency)) > 0);
ALTER TABLE ONLY "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_entry_type_check" CHECK (entry_type = ANY (ARRAY['income'::text, 'expense'::text, 'saving'::text, 'debt_payment'::text]));
ALTER TABLE ONLY "public"."growth_goals" ADD CONSTRAINT "growth_goals_dates_check" CHECK (target_date IS NULL OR target_date >= starts_on);
ALTER TABLE ONLY "public"."growth_goals" ADD CONSTRAINT "growth_goals_status_check" CHECK (status = ANY (ARRAY['active'::text, 'paused'::text, 'completed'::text, 'abandoned'::text]));
ALTER TABLE ONLY "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_status_check" CHECK (status = ANY (ARRAY['done'::text, 'partial'::text, 'skipped'::text]));
ALTER TABLE ONLY "public"."growth_habits" ADD CONSTRAINT "growth_habits_dates_check" CHECK (ends_on IS NULL OR ends_on >= starts_on);
ALTER TABLE ONLY "public"."growth_habits" ADD CONSTRAINT "growth_habits_target_per_week_check" CHECK (target_per_week >= 1 AND target_per_week <= 7);
ALTER TABLE ONLY "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_energy_score_check" CHECK (energy_score >= 1 AND energy_score <= 10);
ALTER TABLE ONLY "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_sleep_hours_check" CHECK (sleep_hours >= 0::numeric AND sleep_hours <= 24::numeric);
ALTER TABLE ONLY "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_water_ml_check" CHECK (water_ml >= 0 AND water_ml <= 20000);
ALTER TABLE ONLY "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_duration_minutes_check" CHECK (duration_minutes > 0);
ALTER TABLE ONLY "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_duration_minutes_check" CHECK (duration_minutes > 0);
ALTER TABLE ONLY "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_exercises_check" CHECK (jsonb_typeof(exercises) = 'array'::text);
ALTER TABLE ONLY "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_intensity_check" CHECK (intensity = ANY (ARRAY['light'::text, 'moderate'::text, 'high'::text]));
ALTER TABLE ONLY "public"."invoice_items" ADD CONSTRAINT "invoice_items_quantity_check" CHECK (quantity > 0::numeric);
ALTER TABLE ONLY "public"."invoice_items" ADD CONSTRAINT "invoice_items_unit_price_check" CHECK (unit_price >= 0::numeric);
ALTER TABLE ONLY "public"."invoices" ADD CONSTRAINT "invoices_discount_check" CHECK (discount >= 0::numeric);
ALTER TABLE ONLY "public"."invoices" ADD CONSTRAINT "invoices_status_check" CHECK (status = ANY (ARRAY['draft'::text, 'final'::text, 'void'::text]));
ALTER TABLE ONLY "public"."invoices" ADD CONSTRAINT "invoices_tax_check" CHECK (tax >= 0::numeric);
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_status_check" CHECK (status = ANY (ARRAY['pending'::text, 'visited'::text, 'skipped'::text]));
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_stop_number_check" CHECK (stop_number >= 1 AND stop_number <= 20);
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_stop_type_check" CHECK (stop_type = ANY (ARRAY['new'::text, 'existing'::text]));
ALTER TABLE ONLY "public"."notifications" ADD CONSTRAINT "notifications_notification_type_check" CHECK (notification_type = ANY (ARRAY['info'::text, 'reminder'::text, 'warning'::text, 'success'::text]));
ALTER TABLE ONLY "public"."notifications" ADD CONSTRAINT "notifications_source_module_check" CHECK (source_module = ANY (ARRAY['taj'::text, 'alfa'::text, 'growth'::text, 'system'::text]));
ALTER TABLE ONLY "public"."operation_events" ADD CONSTRAINT "operation_events_result_status_check" CHECK (result_status = ANY (ARRAY['recorded'::text, 'succeeded'::text, 'failed'::text, 'cancelled'::text]));
ALTER TABLE ONLY "public"."operational_missions" ADD CONSTRAINT "operational_missions_allocated_minutes_check" CHECK (allocated_minutes > 0);
ALTER TABLE ONLY "public"."operational_missions" ADD CONSTRAINT "operational_missions_source_module_check" CHECK (source_module = ANY (ARRAY['taj'::text, 'alfa'::text, 'growth'::text]));
ALTER TABLE ONLY "public"."operational_missions" ADD CONSTRAINT "operational_missions_status_check" CHECK (status = ANY (ARRAY['planned'::text, 'in_progress'::text, 'awaiting_review'::text, 'completed'::text, 'needs_followup'::text, 'cancelled'::text]));
ALTER TABLE ONLY "public"."organization_members" ADD CONSTRAINT "organization_members_role_check" CHECK (role = ANY (ARRAY['owner'::text, 'admin'::text, 'member'::text, 'viewer'::text]));
ALTER TABLE ONLY "public"."organization_members" ADD CONSTRAINT "organization_members_status_check" CHECK (status = ANY (ARRAY['active'::text, 'invited'::text, 'suspended'::text]));
ALTER TABLE ONLY "public"."organizations" ADD CONSTRAINT "organizations_status_check" CHECK (status = ANY (ARRAY['active'::text, 'suspended'::text]));
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_currency_nonempty_chk" CHECK (currency IS NULL OR length(btrim(currency)) > 0);
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_dates_check" CHECK (effective_to IS NULL OR effective_to >= effective_from);
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_effective_range_chk" CHECK (effective_to IS NULL OR effective_to >= effective_from);
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_label_nonempty_chk" CHECK (length(btrim(price_label)) > 0);
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_unit_nonempty_chk" CHECK (length(btrim(unit)) > 0);
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_price_check" CHECK (price >= 0::numeric);
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_blend_percent_check" CHECK (product_type <> 'blend'::text OR arabica_percent IS NOT NULL AND robusta_percent IS NOT NULL AND arabica_percent >= 0::numeric AND arabica_percent <= 100::numeric AND robusta_percent >= 0::numeric AND robusta_percent <= 100::numeric AND (arabica_percent + robusta_percent) = 100::numeric);
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_coffee_group_type_check" CHECK (group_code = 'coffee'::text AND (product_type = ANY (ARRAY['single_origin'::text, 'blend'::text])) OR group_code = 'powder'::text AND product_type = 'powder'::text OR group_code = 'tea'::text AND product_type = 'tea'::text);
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_grade_check" CHECK (grade = ANY (ARRAY['A'::text, 'B'::text, 'AB'::text]));
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_group_code_check" CHECK (group_code = ANY (ARRAY['coffee'::text, 'powder'::text, 'tea'::text]));
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_product_type_check" CHECK (product_type = ANY (ARRAY['single_origin'::text, 'blend'::text, 'powder'::text, 'tea'::text]));
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_species_check" CHECK (species = ANY (ARRAY['arabica'::text, 'robusta'::text]));
ALTER TABLE ONLY "public"."taj_neighborhood_aliases" ADD CONSTRAINT "taj_neighborhood_aliases_validation_status_check" CHECK (validation_status = ANY (ARRAY['verified'::text, 'needs_review'::text, 'unverified'::text]));
ALTER TABLE ONLY "public"."taj_neighborhood_catalog" ADD CONSTRAINT "taj_neighborhood_catalog_validation_status_check" CHECK (validation_status = ANY (ARRAY['verified'::text, 'needs_review'::text, 'unverified'::text]));
ALTER TABLE ONLY "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_validation_status_check" CHECK (validation_status = ANY (ARRAY['verified'::text, 'needs_review'::text, 'unverified'::text]));
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_cooperation_status_check" CHECK (cooperation_status IS NULL OR (cooperation_status = ANY (ARRAY['active'::text, 'negotiation'::text, 'near_purchase'::text, 'temporarily_paused'::text, 'unsuccessful'::text])));
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_status_check" CHECK (status = ANY (ARRAY['draft'::text, 'final'::text]));
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_visit_type_check" CHECK (visit_type = ANY (ARRAY['new'::text, 'existing'::text]));
ALTER TABLE ONLY "private"."backup_external_copies" ADD CONSTRAINT "backup_external_copies_archive_id_fkey" FOREIGN KEY (archive_id) REFERENCES private.backup_archives(archive_id) ON DELETE CASCADE;
ALTER TABLE ONLY "private"."bootstrap_owner" ADD CONSTRAINT "bootstrap_owner_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."activity_logs" ADD CONSTRAINT "activity_logs_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."activity_logs" ADD CONSTRAINT "activity_logs_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."activity_logs" ADD CONSTRAINT "activity_logs_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);
ALTER TABLE ONLY "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);
ALTER TABLE ONLY "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);
ALTER TABLE ONLY "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_organization_id_account_id_fkey" FOREIGN KEY (organization_id, account_id) REFERENCES public.alfa_accounts(organization_id, id);
ALTER TABLE ONLY "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);
ALTER TABLE ONLY "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);
ALTER TABLE ONLY "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_organization_id_account_id_fkey" FOREIGN KEY (organization_id, account_id) REFERENCES public.alfa_accounts(organization_id, id);
ALTER TABLE ONLY "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);
ALTER TABLE ONLY "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);
ALTER TABLE ONLY "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_organization_id_account_id_fkey" FOREIGN KEY (organization_id, account_id) REFERENCES public.alfa_accounts(organization_id, id);
ALTER TABLE ONLY "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);
ALTER TABLE ONLY "public"."alfa_password_recovery" ADD CONSTRAINT "alfa_password_recovery_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);
ALTER TABLE ONLY "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);
ALTER TABLE ONLY "public"."alfa_requirements" ADD CONSTRAINT "alfa_requirements_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);
ALTER TABLE ONLY "public"."alfa_requirements" ADD CONSTRAINT "alfa_requirements_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);
ALTER TABLE ONLY "public"."alfa_strategy_settings" ADD CONSTRAINT "alfa_strategy_settings_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);
ALTER TABLE ONLY "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);
ALTER TABLE ONLY "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);
ALTER TABLE ONLY "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_organization_id_supplier_id_fkey" FOREIGN KEY (organization_id, supplier_id) REFERENCES public.alfa_suppliers(organization_id, id);
ALTER TABLE ONLY "public"."alfa_suppliers" ADD CONSTRAINT "alfa_suppliers_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);
ALTER TABLE ONLY "public"."cafes" ADD CONSTRAINT "cafes_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."cafes" ADD CONSTRAINT "cafes_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."cafes" ADD CONSTRAINT "cafes_territory_id_fkey" FOREIGN KEY (territory_id) REFERENCES public.territories(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."cafes" ADD CONSTRAINT "cafes_territory_org_fkey" FOREIGN KEY (territory_id, organization_id) REFERENCES public.territories(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."cafes" ADD CONSTRAINT "cafes_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_cafe_id_fkey" FOREIGN KEY (cafe_id) REFERENCES public.cafes(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_cafe_org_fkey" FOREIGN KEY (cafe_id, organization_id) REFERENCES public.cafes(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."customer_followups" ADD CONSTRAINT "customer_followups_cafe_id_fkey" FOREIGN KEY (cafe_id) REFERENCES public.cafes(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."customer_followups" ADD CONSTRAINT "customer_followups_cafe_org_fkey" FOREIGN KEY (cafe_id, organization_id) REFERENCES public.cafes(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."customer_followups" ADD CONSTRAINT "customer_followups_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."customer_followups" ADD CONSTRAINT "customer_followups_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."customer_followups" ADD CONSTRAINT "customer_followups_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."customer_followups" ADD CONSTRAINT "customer_followups_visit_report_id_fkey" FOREIGN KEY (visit_report_id) REFERENCES public.visit_reports(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."customer_followups" ADD CONSTRAINT "customer_followups_visit_report_org_fkey" FOREIGN KEY (visit_report_id, organization_id) REFERENCES public.visit_reports(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."daily_missions" ADD CONSTRAINT "daily_missions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."daily_missions" ADD CONSTRAINT "daily_missions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."daily_missions" ADD CONSTRAINT "daily_missions_territory_id_fkey" FOREIGN KEY (territory_id) REFERENCES public.territories(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."daily_missions" ADD CONSTRAINT "daily_missions_territory_org_fkey" FOREIGN KEY (territory_id, organization_id) REFERENCES public.territories(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."daily_missions" ADD CONSTRAINT "daily_missions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."daily_operation_reports" ADD CONSTRAINT "daily_operation_reports_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_growth_day_id_fkey" FOREIGN KEY (growth_day_id) REFERENCES public.growth_days(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_growth_day_org_fkey" FOREIGN KEY (growth_day_id, organization_id) REFERENCES public.growth_days(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_growth_day_org_user_fk" FOREIGN KEY (growth_day_id, organization_id, user_id) REFERENCES public.growth_days(id, organization_id, user_id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."dashboard_config" ADD CONSTRAINT "dashboard_config_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id);
ALTER TABLE ONLY "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_module_key_fkey" FOREIGN KEY (module_key) REFERENCES public.dashboard_modules(module_key) ON UPDATE CASCADE ON DELETE CASCADE;
ALTER TABLE ONLY "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_followup_id_fkey" FOREIGN KEY (followup_id) REFERENCES public.customer_followups(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_recipient_id_fkey" FOREIGN KEY (recipient_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."generated_documents" ADD CONSTRAINT "generated_documents_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."generated_documents" ADD CONSTRAINT "generated_documents_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."generated_documents" ADD CONSTRAINT "generated_documents_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_actions" ADD CONSTRAINT "growth_actions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_actions" ADD CONSTRAINT "growth_actions_growth_day_id_fkey" FOREIGN KEY (growth_day_id) REFERENCES public.growth_days(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."growth_actions" ADD CONSTRAINT "growth_actions_growth_day_org_fkey" FOREIGN KEY (growth_day_id, organization_id) REFERENCES public.growth_days(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."growth_actions" ADD CONSTRAINT "growth_actions_growth_day_org_user_fk" FOREIGN KEY (growth_day_id, organization_id, user_id) REFERENCES public.growth_days(id, organization_id, user_id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."growth_actions" ADD CONSTRAINT "growth_actions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."growth_actions" ADD CONSTRAINT "growth_actions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_actions" ADD CONSTRAINT "growth_actions_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."growth_days" ADD CONSTRAINT "growth_days_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_days" ADD CONSTRAINT "growth_days_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."growth_days" ADD CONSTRAINT "growth_days_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_days" ADD CONSTRAINT "growth_days_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."growth_goals" ADD CONSTRAINT "growth_goals_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_goals" ADD CONSTRAINT "growth_goals_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."growth_goals" ADD CONSTRAINT "growth_goals_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_goals" ADD CONSTRAINT "growth_goals_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_habit_user_org_fk" FOREIGN KEY (habit_id, organization_id, user_id) REFERENCES public.growth_habits(id, organization_id, user_id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."growth_habits" ADD CONSTRAINT "growth_habits_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_habits" ADD CONSTRAINT "growth_habits_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."growth_habits" ADD CONSTRAINT "growth_habits_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_habits" ADD CONSTRAINT "growth_habits_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."invoice_items" ADD CONSTRAINT "invoice_items_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."invoice_items" ADD CONSTRAINT "invoice_items_invoice_id_fkey" FOREIGN KEY (invoice_id) REFERENCES public.invoices(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."invoice_items" ADD CONSTRAINT "invoice_items_invoice_org_fkey" FOREIGN KEY (invoice_id, organization_id) REFERENCES public.invoices(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."invoice_items" ADD CONSTRAINT "invoice_items_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."invoice_items" ADD CONSTRAINT "invoice_items_product_id_fkey" FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."invoice_items" ADD CONSTRAINT "invoice_items_product_org_fkey" FOREIGN KEY (product_id, organization_id) REFERENCES public.products(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."invoice_items" ADD CONSTRAINT "invoice_items_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."invoices" ADD CONSTRAINT "invoices_cafe_id_fkey" FOREIGN KEY (cafe_id) REFERENCES public.cafes(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."invoices" ADD CONSTRAINT "invoices_cafe_org_fkey" FOREIGN KEY (cafe_id, organization_id) REFERENCES public.cafes(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."invoices" ADD CONSTRAINT "invoices_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."invoices" ADD CONSTRAINT "invoices_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."invoices" ADD CONSTRAINT "invoices_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_mission_org_fkey" FOREIGN KEY (operational_mission_id, organization_id) REFERENCES public.operational_missions(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_operational_mission_id_fkey" FOREIGN KEY (operational_mission_id) REFERENCES public.operational_missions(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_cafe_id_fkey" FOREIGN KEY (cafe_id) REFERENCES public.cafes(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_cafe_org_fkey" FOREIGN KEY (cafe_id, organization_id) REFERENCES public.cafes(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_mission_id_fkey" FOREIGN KEY (mission_id) REFERENCES public.daily_missions(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_mission_org_fkey" FOREIGN KEY (mission_id, organization_id) REFERENCES public.daily_missions(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."mission_stops" ADD CONSTRAINT "mission_stops_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."notifications" ADD CONSTRAINT "notifications_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."notifications" ADD CONSTRAINT "notifications_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."notifications" ADD CONSTRAINT "notifications_recipient_id_fkey" FOREIGN KEY (recipient_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."notifications" ADD CONSTRAINT "notifications_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."operation_events" ADD CONSTRAINT "operation_events_actor_id_fkey" FOREIGN KEY (actor_id) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."operation_events" ADD CONSTRAINT "operation_events_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."operational_missions" ADD CONSTRAINT "operational_missions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."operational_missions" ADD CONSTRAINT "operational_missions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."operational_missions" ADD CONSTRAINT "operational_missions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."organization_members" ADD CONSTRAINT "organization_members_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."organization_members" ADD CONSTRAINT "organization_members_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_product_id_fkey" FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_product_org_fkey" FOREIGN KEY (product_id, organization_id) REFERENCES public.products(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."products" ADD CONSTRAINT "products_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."profiles" ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."push_subscriptions" ADD CONSTRAINT "push_subscriptions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."push_subscriptions" ADD CONSTRAINT "push_subscriptions_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE ONLY "public"."taj_neighborhood_aliases" ADD CONSTRAINT "taj_neighborhood_aliases_neighborhood_id_fkey" FOREIGN KEY (neighborhood_id) REFERENCES public.taj_neighborhood_catalog(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."territories" ADD CONSTRAINT "territories_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."territories" ADD CONSTRAINT "territories_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."territories" ADD CONSTRAINT "territories_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_neighborhood_id_fkey" FOREIGN KEY (neighborhood_id) REFERENCES public.taj_neighborhood_catalog(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_org_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_territory_id_fkey" FOREIGN KEY (territory_id) REFERENCES public.territories(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_territory_org_fkey" FOREIGN KEY (territory_id, organization_id) REFERENCES public.territories(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_cafe_id_fkey" FOREIGN KEY (cafe_id) REFERENCES public.cafes(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_cafe_org_fkey" FOREIGN KEY (cafe_id, organization_id) REFERENCES public.cafes(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_mission_id_fkey" FOREIGN KEY (mission_id) REFERENCES public.daily_missions(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_mission_org_fkey" FOREIGN KEY (mission_id, organization_id) REFERENCES public.daily_missions(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_mission_stop_id_fkey" FOREIGN KEY (mission_stop_id) REFERENCES public.mission_stops(id) ON DELETE SET NULL;
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_stop_org_fkey" FOREIGN KEY (mission_stop_id, organization_id) REFERENCES public.mission_stops(id, organization_id) ON DELETE RESTRICT;
ALTER TABLE ONLY "public"."visit_reports" ADD CONSTRAINT "visit_reports_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
-- Indexes
CREATE UNIQUE INDEX IF NOT EXISTS daily_missions_pkey ON public.daily_missions USING btree (id);
CREATE INDEX IF NOT EXISTS daily_missions_date_idx ON public.daily_missions USING btree (mission_date DESC);
CREATE INDEX IF NOT EXISTS daily_missions_territory_idx ON public.daily_missions USING btree (territory_id);
CREATE INDEX IF NOT EXISTS daily_missions_organization_id_idx ON public.daily_missions USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS daily_missions_id_org_unique ON public.daily_missions USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS daily_missions_created_by_idx ON public.daily_missions USING btree (created_by);
CREATE INDEX IF NOT EXISTS daily_missions_updated_by_idx ON public.daily_missions USING btree (updated_by);
CREATE INDEX IF NOT EXISTS daily_missions_territory_org_idx ON public.daily_missions USING btree (territory_id, organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS mission_stops_pkey ON public.mission_stops USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS mission_stops_mission_id_stop_number_key ON public.mission_stops USING btree (mission_id, stop_number);
CREATE INDEX IF NOT EXISTS mission_stops_cafe_idx ON public.mission_stops USING btree (cafe_id);
CREATE INDEX IF NOT EXISTS mission_stops_organization_id_idx ON public.mission_stops USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS mission_stops_id_org_unique ON public.mission_stops USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS mission_stops_created_by_idx ON public.mission_stops USING btree (created_by);
CREATE INDEX IF NOT EXISTS mission_stops_updated_by_idx ON public.mission_stops USING btree (updated_by);
CREATE INDEX IF NOT EXISTS mission_stops_cafe_org_idx ON public.mission_stops USING btree (cafe_id, organization_id);
CREATE INDEX IF NOT EXISTS mission_stops_mission_org_idx ON public.mission_stops USING btree (mission_id, organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS customer_followups_pkey ON public.customer_followups USING btree (id);
CREATE INDEX IF NOT EXISTS customer_followups_due_idx ON public.customer_followups USING btree (due_at) WHERE (status = 'open'::text);
CREATE INDEX IF NOT EXISTS customer_followups_cafe_idx ON public.customer_followups USING btree (cafe_id);
CREATE INDEX IF NOT EXISTS customer_followups_visit_report_idx ON public.customer_followups USING btree (visit_report_id);
CREATE INDEX IF NOT EXISTS customer_followups_organization_id_idx ON public.customer_followups USING btree (organization_id);
CREATE INDEX IF NOT EXISTS customer_followups_created_by_idx ON public.customer_followups USING btree (created_by);
CREATE INDEX IF NOT EXISTS customer_followups_updated_by_idx ON public.customer_followups USING btree (updated_by);
CREATE INDEX IF NOT EXISTS customer_followups_cafe_org_idx ON public.customer_followups USING btree (cafe_id, organization_id);
CREATE INDEX IF NOT EXISTS customer_followups_visit_report_org_idx ON public.customer_followups USING btree (visit_report_id, organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS invoices_pkey ON public.invoices USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS invoices_invoice_number_key ON public.invoices USING btree (invoice_number);
CREATE INDEX IF NOT EXISTS invoices_cafe_date_idx ON public.invoices USING btree (cafe_id, issue_date DESC);
CREATE INDEX IF NOT EXISTS invoices_date_idx ON public.invoices USING btree (issue_date DESC);
CREATE INDEX IF NOT EXISTS invoices_organization_id_idx ON public.invoices USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS invoices_id_org_unique ON public.invoices USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS invoices_created_by_idx ON public.invoices USING btree (created_by);
CREATE INDEX IF NOT EXISTS invoices_updated_by_idx ON public.invoices USING btree (updated_by);
CREATE INDEX IF NOT EXISTS invoices_cafe_org_idx ON public.invoices USING btree (cafe_id, organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS invoice_items_pkey ON public.invoice_items USING btree (id);
CREATE INDEX IF NOT EXISTS invoice_items_invoice_idx ON public.invoice_items USING btree (invoice_id);
CREATE INDEX IF NOT EXISTS invoice_items_product_idx ON public.invoice_items USING btree (product_id);
CREATE INDEX IF NOT EXISTS invoice_items_organization_id_idx ON public.invoice_items USING btree (organization_id);
CREATE INDEX IF NOT EXISTS invoice_items_created_by_idx ON public.invoice_items USING btree (created_by);
CREATE INDEX IF NOT EXISTS invoice_items_updated_by_idx ON public.invoice_items USING btree (updated_by);
CREATE INDEX IF NOT EXISTS invoice_items_invoice_org_idx ON public.invoice_items USING btree (invoice_id, organization_id);
CREATE INDEX IF NOT EXISTS invoice_items_product_org_idx ON public.invoice_items USING btree (product_id, organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS dashboard_modules_pkey ON public.dashboard_modules USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS dashboard_modules_module_key_key ON public.dashboard_modules USING btree (module_key);
CREATE UNIQUE INDEX IF NOT EXISTS generated_documents_pkey ON public.generated_documents USING btree (id);
CREATE INDEX IF NOT EXISTS generated_documents_record_idx ON public.generated_documents USING btree (record_type, record_id, created_at DESC);
CREATE INDEX IF NOT EXISTS generated_documents_organization_id_idx ON public.generated_documents USING btree (organization_id);
CREATE INDEX IF NOT EXISTS generated_documents_created_by_idx ON public.generated_documents USING btree (created_by);
CREATE INDEX IF NOT EXISTS generated_documents_updated_by_idx ON public.generated_documents USING btree (updated_by);
CREATE UNIQUE INDEX IF NOT EXISTS activity_logs_pkey ON public.activity_logs USING btree (id);
CREATE INDEX IF NOT EXISTS activity_logs_entity_idx ON public.activity_logs USING btree (entity_type, entity_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS activity_logs_organization_id_idx ON public.activity_logs USING btree (organization_id);
CREATE INDEX IF NOT EXISTS activity_logs_created_by_idx ON public.activity_logs USING btree (created_by);
CREATE INDEX IF NOT EXISTS activity_logs_updated_by_idx ON public.activity_logs USING btree (updated_by);
CREATE UNIQUE INDEX IF NOT EXISTS customer_contacts_pkey ON public.customer_contacts USING btree (id);
CREATE INDEX IF NOT EXISTS customer_contacts_cafe_idx ON public.customer_contacts USING btree (cafe_id);
CREATE UNIQUE INDEX IF NOT EXISTS customer_contacts_one_primary_manager_idx ON public.customer_contacts USING btree (cafe_id) WHERE (is_primary AND (contact_role = 'manager'::text));
CREATE INDEX IF NOT EXISTS customer_contacts_organization_id_idx ON public.customer_contacts USING btree (organization_id);
CREATE INDEX IF NOT EXISTS customer_contacts_created_by_idx ON public.customer_contacts USING btree (created_by);
CREATE INDEX IF NOT EXISTS customer_contacts_updated_by_idx ON public.customer_contacts USING btree (updated_by);
CREATE INDEX IF NOT EXISTS customer_contacts_cafe_org_idx ON public.customer_contacts USING btree (cafe_id, organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS bootstrap_owner_pkey ON private.bootstrap_owner USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS bootstrap_owner_owner_email_key ON private.bootstrap_owner USING btree (owner_email);
CREATE UNIQUE INDEX IF NOT EXISTS organizations_pkey ON public.organizations USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS organizations_slug_key ON public.organizations USING btree (slug);
CREATE UNIQUE INDEX IF NOT EXISTS territories_pkey ON public.territories USING btree (id);
CREATE INDEX IF NOT EXISTS territories_organization_id_idx ON public.territories USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS territories_id_org_unique ON public.territories USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS territories_created_by_idx ON public.territories USING btree (created_by);
CREATE INDEX IF NOT EXISTS territories_updated_by_idx ON public.territories USING btree (updated_by);
CREATE INDEX IF NOT EXISTS products_group_active_sort_idx ON public.products USING btree (group_code, is_active, sort_order);
CREATE UNIQUE INDEX IF NOT EXISTS products_pkey ON public.products USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS products_sku_key ON public.products USING btree (sku);
CREATE INDEX IF NOT EXISTS products_organization_id_idx ON public.products USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS products_id_org_unique ON public.products USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS products_created_by_idx ON public.products USING btree (created_by);
CREATE INDEX IF NOT EXISTS products_updated_by_idx ON public.products USING btree (updated_by);
CREATE UNIQUE INDEX IF NOT EXISTS product_price_versions_pkey ON public.product_price_versions USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS product_price_one_current_idx ON public.product_price_versions USING btree (product_id, price_label, unit, COALESCE(currency, ''::text)) WHERE is_current;
CREATE INDEX IF NOT EXISTS product_price_history_idx ON public.product_price_versions USING btree (product_id, effective_from DESC);
CREATE INDEX IF NOT EXISTS product_price_versions_organization_id_idx ON public.product_price_versions USING btree (organization_id);
CREATE INDEX IF NOT EXISTS product_price_versions_created_by_idx ON public.product_price_versions USING btree (created_by);
CREATE INDEX IF NOT EXISTS product_price_versions_updated_by_idx ON public.product_price_versions USING btree (updated_by);
CREATE INDEX IF NOT EXISTS product_price_versions_product_org_idx ON public.product_price_versions USING btree (product_id, organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS cafes_pkey ON public.cafes USING btree (id);
CREATE INDEX IF NOT EXISTS cafes_name_idx ON public.cafes USING btree (name);
CREATE INDEX IF NOT EXISTS cafes_territory_idx ON public.cafes USING btree (territory_id);
CREATE INDEX IF NOT EXISTS cafes_organization_id_idx ON public.cafes USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS cafes_id_org_unique ON public.cafes USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS cafes_created_by_idx ON public.cafes USING btree (created_by);
CREATE INDEX IF NOT EXISTS cafes_updated_by_idx ON public.cafes USING btree (updated_by);
CREATE INDEX IF NOT EXISTS cafes_territory_org_idx ON public.cafes USING btree (territory_id, organization_id);
CREATE INDEX IF NOT EXISTS cafes_org_cooperation_status_territory_idx ON public.cafes USING btree (organization_id, cooperation_status, territory_id, name);
CREATE UNIQUE INDEX IF NOT EXISTS cafes_org_cafe_code_unique ON public.cafes USING btree (organization_id, cafe_code) WHERE (cafe_code IS NOT NULL);
CREATE UNIQUE INDEX IF NOT EXISTS profiles_pkey ON public.profiles USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS profiles_email_key ON public.profiles USING btree (email);
CREATE UNIQUE INDEX IF NOT EXISTS organization_members_pkey ON public.organization_members USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS organization_members_organization_id_user_id_key ON public.organization_members USING btree (organization_id, user_id);
CREATE INDEX IF NOT EXISTS organization_members_user_id_idx ON public.organization_members USING btree (user_id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_supplier_quotes_pkey ON public.alfa_supplier_quotes USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_supplier_quotes_organization_id_id_key ON public.alfa_supplier_quotes USING btree (organization_id, id);
CREATE INDEX IF NOT EXISTS alfa_quotes_org_supplier_idx ON public.alfa_supplier_quotes USING btree (organization_id, supplier_id, quote_valid_until);
CREATE INDEX IF NOT EXISTS alfa_quotes_org_opportunity_idx ON public.alfa_supplier_quotes USING btree (organization_id, opportunity_id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_suppliers_pkey ON public.alfa_suppliers USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_suppliers_organization_id_id_key ON public.alfa_suppliers USING btree (organization_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_accounts_pkey ON public.alfa_accounts USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_accounts_organization_id_id_key ON public.alfa_accounts USING btree (organization_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_accounts_organization_id_national_id_key ON public.alfa_accounts USING btree (organization_id, national_id);
CREATE INDEX IF NOT EXISTS alfa_accounts_org_priority_idx ON public.alfa_accounts USING btree (organization_id, priority_score DESC);
CREATE INDEX IF NOT EXISTS alfa_accounts_org_next_action_idx ON public.alfa_accounts USING btree (organization_id, next_action_at);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_evidence_pkey ON public.alfa_evidence USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_evidence_organization_id_id_key ON public.alfa_evidence USING btree (organization_id, id);
CREATE INDEX IF NOT EXISTS alfa_evidence_org_account_date_idx ON public.alfa_evidence USING btree (organization_id, account_id, evidence_date DESC);
CREATE INDEX IF NOT EXISTS alfa_evidence_org_opportunity_idx ON public.alfa_evidence USING btree (organization_id, opportunity_id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_followups_pkey ON public.alfa_followups USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_followups_organization_id_id_key ON public.alfa_followups USING btree (organization_id, id);
CREATE INDEX IF NOT EXISTS alfa_followups_org_next_action_idx ON public.alfa_followups USING btree (organization_id, next_action_at);
CREATE INDEX IF NOT EXISTS alfa_followups_org_account_idx ON public.alfa_followups USING btree (organization_id, account_id);
CREATE INDEX IF NOT EXISTS alfa_followups_org_opportunity_idx ON public.alfa_followups USING btree (organization_id, opportunity_id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_opportunities_pkey ON public.alfa_opportunities USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_opportunities_organization_id_id_key ON public.alfa_opportunities USING btree (organization_id, id);
CREATE INDEX IF NOT EXISTS alfa_opportunities_org_stage_idx ON public.alfa_opportunities USING btree (organization_id, stage, next_action_at);
CREATE INDEX IF NOT EXISTS alfa_opportunities_org_account_idx ON public.alfa_opportunities USING btree (organization_id, account_id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_proposals_pkey ON public.alfa_proposals USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_proposals_organization_id_id_key ON public.alfa_proposals USING btree (organization_id, id);
CREATE INDEX IF NOT EXISTS alfa_proposals_org_opportunity_idx ON public.alfa_proposals USING btree (organization_id, opportunity_id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_requirements_pkey ON public.alfa_requirements USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_requirements_organization_id_id_key ON public.alfa_requirements USING btree (organization_id, id);
CREATE INDEX IF NOT EXISTS alfa_requirements_org_opportunity_idx ON public.alfa_requirements USING btree (organization_id, opportunity_id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_strategy_settings_pkey ON public.alfa_strategy_settings USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_strategy_settings_organization_id_id_key ON public.alfa_strategy_settings USING btree (organization_id, id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_contracts_pkey ON public.alfa_contracts USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_contracts_organization_id_id_key ON public.alfa_contracts USING btree (organization_id, id);
CREATE INDEX IF NOT EXISTS alfa_contracts_org_status_dates_idx ON public.alfa_contracts USING btree (organization_id, status, ends_at);
CREATE INDEX IF NOT EXISTS alfa_contracts_org_opportunity_idx ON public.alfa_contracts USING btree (organization_id, opportunity_id);
CREATE UNIQUE INDEX IF NOT EXISTS dashboard_workflows_pkey ON public.dashboard_workflows USING btree (module_key);
CREATE UNIQUE INDEX IF NOT EXISTS growth_health_logs_pkey ON public.growth_health_logs USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS growth_health_logs_user_day_unique ON public.growth_health_logs USING btree (organization_id, user_id, log_date);
CREATE UNIQUE INDEX IF NOT EXISTS growth_health_logs_id_org_unique ON public.growth_health_logs USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS growth_health_logs_org_date_idx ON public.growth_health_logs USING btree (organization_id, user_id, log_date DESC);
CREATE UNIQUE INDEX IF NOT EXISTS growth_workouts_pkey ON public.growth_workouts USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS growth_workouts_id_org_unique ON public.growth_workouts USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS growth_workouts_org_date_idx ON public.growth_workouts USING btree (organization_id, user_id, workout_date DESC);
CREATE UNIQUE INDEX IF NOT EXISTS growth_finance_entries_pkey ON public.growth_finance_entries USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS growth_finance_entries_id_org_unique ON public.growth_finance_entries USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS growth_finance_entries_org_date_idx ON public.growth_finance_entries USING btree (organization_id, user_id, entry_date DESC);
CREATE UNIQUE INDEX IF NOT EXISTS growth_days_pkey ON public.growth_days USING btree (id);
CREATE INDEX IF NOT EXISTS growth_days_organization_id_idx ON public.growth_days USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS growth_days_id_org_unique ON public.growth_days USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS growth_days_created_by_idx ON public.growth_days USING btree (created_by);
CREATE INDEX IF NOT EXISTS growth_days_updated_by_idx ON public.growth_days USING btree (updated_by);
CREATE UNIQUE INDEX IF NOT EXISTS growth_days_org_user_date_unique ON public.growth_days USING btree (organization_id, user_id, growth_date);
CREATE UNIQUE INDEX IF NOT EXISTS growth_days_id_org_user_unique ON public.growth_days USING btree (id, organization_id, user_id);
CREATE INDEX IF NOT EXISTS growth_days_owner_date_idx ON public.growth_days USING btree (organization_id, user_id, growth_date DESC);
CREATE UNIQUE INDEX IF NOT EXISTS growth_learning_sessions_pkey ON public.growth_learning_sessions USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS growth_learning_sessions_id_org_unique ON public.growth_learning_sessions USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS growth_learning_sessions_org_date_idx ON public.growth_learning_sessions USING btree (organization_id, user_id, session_date DESC);
CREATE UNIQUE INDEX IF NOT EXISTS growth_actions_pkey ON public.growth_actions USING btree (id);
CREATE INDEX IF NOT EXISTS growth_actions_day_idx ON public.growth_actions USING btree (growth_day_id, sort_order);
CREATE INDEX IF NOT EXISTS growth_actions_organization_id_idx ON public.growth_actions USING btree (organization_id);
CREATE INDEX IF NOT EXISTS growth_actions_created_by_idx ON public.growth_actions USING btree (created_by);
CREATE INDEX IF NOT EXISTS growth_actions_updated_by_idx ON public.growth_actions USING btree (updated_by);
CREATE INDEX IF NOT EXISTS growth_actions_growth_day_org_idx ON public.growth_actions USING btree (growth_day_id, organization_id);
CREATE INDEX IF NOT EXISTS growth_actions_owner_day_idx ON public.growth_actions USING btree (organization_id, user_id, growth_day_id, sort_order);
CREATE UNIQUE INDEX IF NOT EXISTS growth_habits_pkey ON public.growth_habits USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS growth_habits_id_org_user_unique ON public.growth_habits USING btree (id, organization_id, user_id);
CREATE INDEX IF NOT EXISTS growth_habits_owner_active_idx ON public.growth_habits USING btree (organization_id, user_id, is_active, sort_order);
CREATE UNIQUE INDEX IF NOT EXISTS daily_tasks_pkey ON public.daily_tasks USING btree (id);
CREATE INDEX IF NOT EXISTS daily_tasks_growth_day_idx ON public.daily_tasks USING btree (growth_day_id, sort_order);
CREATE INDEX IF NOT EXISTS daily_tasks_date_idx ON public.daily_tasks USING btree (task_date DESC);
CREATE INDEX IF NOT EXISTS daily_tasks_organization_id_idx ON public.daily_tasks USING btree (organization_id);
CREATE INDEX IF NOT EXISTS daily_tasks_created_by_idx ON public.daily_tasks USING btree (created_by);
CREATE INDEX IF NOT EXISTS daily_tasks_updated_by_idx ON public.daily_tasks USING btree (updated_by);
CREATE INDEX IF NOT EXISTS daily_tasks_growth_day_org_idx ON public.daily_tasks USING btree (growth_day_id, organization_id);
CREATE INDEX IF NOT EXISTS daily_tasks_owner_date_idx ON public.daily_tasks USING btree (organization_id, user_id, task_date DESC, sort_order);
CREATE UNIQUE INDEX IF NOT EXISTS growth_habit_logs_pkey ON public.growth_habit_logs USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS growth_habit_logs_habit_day_unique ON public.growth_habit_logs USING btree (habit_id, log_date);
CREATE UNIQUE INDEX IF NOT EXISTS growth_habit_logs_id_org_unique ON public.growth_habit_logs USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS growth_habit_logs_owner_date_idx ON public.growth_habit_logs USING btree (organization_id, user_id, log_date DESC);
CREATE UNIQUE INDEX IF NOT EXISTS growth_goals_pkey ON public.growth_goals USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS growth_goals_id_org_unique ON public.growth_goals USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS growth_goals_owner_status_idx ON public.growth_goals USING btree (organization_id, user_id, status, target_date);
CREATE UNIQUE INDEX IF NOT EXISTS backup_events_pkey ON private.backup_events USING btree (event_id);
CREATE INDEX IF NOT EXISTS backup_events_occurred_at_idx ON private.backup_events USING btree (occurred_at DESC);
CREATE INDEX IF NOT EXISTS backup_events_org_time_idx ON private.backup_events USING btree (organization_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS backup_events_entity_idx ON private.backup_events USING btree (table_name, entity_id, occurred_at DESC);
CREATE UNIQUE INDEX IF NOT EXISTS backup_archives_pkey ON private.backup_archives USING btree (archive_id);
CREATE UNIQUE INDEX IF NOT EXISTS backup_archives_archive_date_archive_version_archive_type_key ON private.backup_archives USING btree (archive_date, archive_version, archive_type);
CREATE INDEX IF NOT EXISTS backup_archives_date_idx ON private.backup_archives USING btree (archive_date DESC, archive_type);
CREATE INDEX IF NOT EXISTS backup_archives_status_idx ON private.backup_archives USING btree (status, archive_date DESC);
CREATE UNIQUE INDEX IF NOT EXISTS backup_external_copies_pkey ON private.backup_external_copies USING btree (archive_id, provider);
CREATE UNIQUE INDEX IF NOT EXISTS dropbox_oauth_sessions_pkey ON private.dropbox_oauth_sessions USING btree (state);
CREATE UNIQUE INDEX IF NOT EXISTS backup_daily_health_pkey ON private.backup_daily_health USING btree (archive_date);
CREATE UNIQUE INDEX IF NOT EXISTS dropbox_connection_pkey ON private.dropbox_connection USING btree (singleton);
CREATE UNIQUE INDEX IF NOT EXISTS dropbox_setup_tokens_pkey ON private.dropbox_setup_tokens USING btree (token_hash);
CREATE UNIQUE INDEX IF NOT EXISTS operation_events_pkey ON public.operation_events USING btree (id);
CREATE INDEX IF NOT EXISTS operation_events_org_time_idx ON public.operation_events USING btree (organization_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS operation_events_operation_idx ON public.operation_events USING btree (operation_id, occurred_at);
CREATE INDEX IF NOT EXISTS operation_events_module_time_idx ON public.operation_events USING btree (module_key, occurred_at DESC);
CREATE INDEX IF NOT EXISTS operation_events_actor_id_idx ON public.operation_events USING btree (actor_id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_password_recovery_pkey ON public.alfa_password_recovery USING btree (user_id);
CREATE UNIQUE INDEX IF NOT EXISTS alfa_password_recovery_attempts_pkey ON public.alfa_password_recovery_attempts USING btree (id);
CREATE INDEX IF NOT EXISTS alfa_recovery_attempts_lookup_idx ON public.alfa_password_recovery_attempts USING btree (email_fingerprint, ip_fingerprint, attempted_at DESC);
CREATE UNIQUE INDEX IF NOT EXISTS daily_operation_reports_pkey ON public.daily_operation_reports USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS daily_operation_reports_organization_id_report_date_key ON public.daily_operation_reports USING btree (organization_id, report_date);
CREATE INDEX IF NOT EXISTS daily_operation_reports_date_idx ON public.daily_operation_reports USING btree (report_date DESC);
CREATE INDEX IF NOT EXISTS daily_operation_reports_org_idx ON public.daily_operation_reports USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS followup_notifications_pkey ON public.followup_notifications USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS followup_notifications_followup_id_recipient_id_scheduled_f_key ON public.followup_notifications USING btree (followup_id, recipient_id, scheduled_for);
CREATE INDEX IF NOT EXISTS followup_notifications_due_idx ON public.followup_notifications USING btree (recipient_id, scheduled_for, status);
CREATE INDEX IF NOT EXISTS followup_notifications_org_idx ON public.followup_notifications USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS notifications_pkey ON public.notifications USING btree (id);
CREATE INDEX IF NOT EXISTS notifications_active_idx ON public.notifications USING btree (scheduled_at, created_at DESC) WHERE (is_dismissed = false);
CREATE INDEX IF NOT EXISTS notifications_organization_id_idx ON public.notifications USING btree (organization_id);
CREATE INDEX IF NOT EXISTS notifications_created_by_idx ON public.notifications USING btree (created_by);
CREATE INDEX IF NOT EXISTS notifications_updated_by_idx ON public.notifications USING btree (updated_by);
CREATE INDEX IF NOT EXISTS notifications_recipient_schedule_idx ON public.notifications USING btree (recipient_id, scheduled_at) WHERE (recipient_id IS NOT NULL);
CREATE UNIQUE INDEX IF NOT EXISTS notifications_followup_recipient_unique ON public.notifications USING btree (record_type, record_id, recipient_id, notification_type) WHERE ((record_type = 'customer_followup'::text) AND (notification_type = 'reminder'::text) AND (recipient_id IS NOT NULL));
CREATE UNIQUE INDEX IF NOT EXISTS push_subscriptions_pkey ON public.push_subscriptions USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS push_subscriptions_organization_id_user_id_identity_key ON public.push_subscriptions USING btree (organization_id, user_id, identity);
CREATE INDEX IF NOT EXISTS push_subscriptions_user_idx ON public.push_subscriptions USING btree (user_id, organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS visit_reports_pkey ON public.visit_reports USING btree (id);
CREATE INDEX IF NOT EXISTS visit_reports_cafe_history_idx ON public.visit_reports USING btree (cafe_id, created_at DESC);
CREATE INDEX IF NOT EXISTS visit_reports_mission_idx ON public.visit_reports USING btree (mission_id);
CREATE INDEX IF NOT EXISTS visit_reports_stop_idx ON public.visit_reports USING btree (mission_stop_id);
CREATE INDEX IF NOT EXISTS visit_reports_organization_id_idx ON public.visit_reports USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS visit_reports_id_org_unique ON public.visit_reports USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS visit_reports_created_by_idx ON public.visit_reports USING btree (created_by);
CREATE INDEX IF NOT EXISTS visit_reports_updated_by_idx ON public.visit_reports USING btree (updated_by);
CREATE INDEX IF NOT EXISTS visit_reports_cafe_org_idx ON public.visit_reports USING btree (cafe_id, organization_id);
CREATE INDEX IF NOT EXISTS visit_reports_mission_org_idx ON public.visit_reports USING btree (mission_id, organization_id);
CREATE INDEX IF NOT EXISTS visit_reports_stop_org_idx ON public.visit_reports USING btree (mission_stop_id, organization_id);
CREATE INDEX IF NOT EXISTS visit_reports_cafe_status_created_idx ON public.visit_reports USING btree (organization_id, cafe_id, status, created_at DESC);
CREATE UNIQUE INDEX IF NOT EXISTS operational_missions_pkey ON public.operational_missions USING btree (id);
CREATE INDEX IF NOT EXISTS operational_missions_status_idx ON public.operational_missions USING btree (status, created_at DESC);
CREATE INDEX IF NOT EXISTS operational_missions_followup_idx ON public.operational_missions USING btree (follow_up_at) WHERE (status = 'needs_followup'::text);
CREATE INDEX IF NOT EXISTS operational_missions_organization_id_idx ON public.operational_missions USING btree (organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS operational_missions_id_org_unique ON public.operational_missions USING btree (id, organization_id);
CREATE INDEX IF NOT EXISTS operational_missions_created_by_idx ON public.operational_missions USING btree (created_by);
CREATE INDEX IF NOT EXISTS operational_missions_updated_by_idx ON public.operational_missions USING btree (updated_by);
CREATE UNIQUE INDEX IF NOT EXISTS mission_requirements_pkey ON public.mission_requirements USING btree (id);
CREATE INDEX IF NOT EXISTS mission_requirements_mission_idx ON public.mission_requirements USING btree (operational_mission_id);
CREATE INDEX IF NOT EXISTS mission_requirements_organization_id_idx ON public.mission_requirements USING btree (organization_id);
CREATE INDEX IF NOT EXISTS mission_requirements_created_by_idx ON public.mission_requirements USING btree (created_by);
CREATE INDEX IF NOT EXISTS mission_requirements_updated_by_idx ON public.mission_requirements USING btree (updated_by);
CREATE INDEX IF NOT EXISTS mission_requirements_mission_org_idx ON public.mission_requirements USING btree (operational_mission_id, organization_id);
CREATE UNIQUE INDEX IF NOT EXISTS taj_neighborhood_catalog_pkey ON public.taj_neighborhood_catalog USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS taj_neighborhood_catalog_source_key_key ON public.taj_neighborhood_catalog USING btree (source_key);
CREATE INDEX IF NOT EXISTS taj_neighborhood_catalog_norm_idx ON public.taj_neighborhood_catalog USING btree (normalized_name);
CREATE INDEX IF NOT EXISTS taj_neighborhood_catalog_district_idx ON public.taj_neighborhood_catalog USING btree (municipality_district);
CREATE UNIQUE INDEX IF NOT EXISTS taj_neighborhood_aliases_pkey ON public.taj_neighborhood_aliases USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS taj_neighborhood_aliases_neighborhood_id_normalized_alias_key ON public.taj_neighborhood_aliases USING btree (neighborhood_id, normalized_alias);
CREATE INDEX IF NOT EXISTS taj_neighborhood_aliases_norm_idx ON public.taj_neighborhood_aliases USING btree (normalized_alias);
CREATE UNIQUE INDEX IF NOT EXISTS territory_neighborhoods_pkey ON public.territory_neighborhoods USING btree (id);
CREATE UNIQUE INDEX IF NOT EXISTS territory_neighborhoods_organization_id_territory_id_neighb_key ON public.territory_neighborhoods USING btree (organization_id, territory_id, neighborhood_id);
CREATE INDEX IF NOT EXISTS territory_neighborhoods_org_territory_idx ON public.territory_neighborhoods USING btree (organization_id, territory_id);
CREATE INDEX IF NOT EXISTS territory_neighborhoods_neighborhood_idx ON public.territory_neighborhoods USING btree (neighborhood_id);
CREATE UNIQUE INDEX IF NOT EXISTS dashboard_config_pkey ON public.dashboard_config USING btree (singleton);

-- Static dashboard configuration only; no customer or operational rows.
INSERT INTO public.dashboard_modules (module_key,title,is_enabled,sort_order,parent_key)
VALUES
('taj.products','محصولات',true,1,'taj'),
('taj.crm','مشتریان و CRM',true,2,'taj'),
('taj.sales','فروش و سفارش',true,3,'taj'),
('taj.missions','مأموریت و ویزیت روزانه',true,4,'taj'),
('taj.reports','گزارش مدیریتی',true,5,'taj'),
('alfa.accounts','سازمان‌ها و پیمانکاران',true,1,'alfa'),
('alfa.opportunities','فرصت‌های قرارداد',true,2,'alfa'),
('alfa.requirements','نیازسنجی و برآورد مصرف',true,3,'alfa'),
('alfa.evidence','سوابق خرید و اسناد تأمین',true,4,'alfa'),
('alfa.suppliers','تأمین‌کنندگان و شبکه تأمین',true,5,'alfa'),
('alfa.quotes','قیمت‌گیری و پیشنهاد تأمین',true,6,'alfa'),
('alfa.proposals','پیشنهادهای تجاری و قراردادها',true,7,'alfa'),
('alfa.followups','مذاکرات و پیگیری‌ها',true,8,'alfa'),
('alfa.analytics','تحلیل و اولویت‌بندی',true,9,'alfa'),
('taj','تاج',true,1,NULL),
('growth','رشد فردی',true,3,NULL),
('alfa','الفا',true,2,NULL),
('growth.health','سلامت و انرژی روزانه',true,1,'growth'),
('growth.fitness','ورزش و آمادگی جسمانی',true,2,'growth'),
('growth.routine','برنامه روزانه و نظم شخصی',true,3,'growth'),
('growth.finance','امور مالی و پس‌انداز',true,4,'growth'),
('growth.learning','یادگیری و توسعه مهارت',true,5,'growth'),
('growth.habits','عادت‌ها و پیگیری پیشرفت',true,6,'growth'),
('smart','مرکز فرماندهی هوشمند',true,4,NULL),
('smart.overview','نمای کلان مدیریتی',true,1,'smart'),
('smart.cross_analysis','تحلیل بین‌ماژولی',true,2,'smart'),
('smart.risks','ریسک‌ها و فرصت‌ها',true,3,'smart'),
('smart.priorities','مأموریت‌های اولویت‌دار',true,4,'smart')
ON CONFLICT (module_key) DO NOTHING;

INSERT INTO public.dashboard_workflows (module_key,workflow_version,navigation_mode,write_policy,workflow,source_tables,is_enabled)
VALUES
('taj',11,'in_place','read_only','{"stages":[{"id":"overview","label":"نمای کلی تاج","interaction":"in_place"},{"id":"submodule_grid","label":"انتخاب مستقیم زیرپنل","interaction":"in_place"}],"ui_shell":{"spec_id":"alfa_dragon_chat_shell","surface":"chatgpt_conversation","bootstrap":{"data_source":"live_supabase_reads_scoped_by_authenticated_user","navigation_source":"dashboard_modules_and_dashboard_workflows","zip_restore_on_open":false,"never_invent_records":true,"required_before_render":true,"validate_before_display":true},"navigation":{"mode":"in_place","back_navigation":"one_level_at_a_time","history_default":"read_only","registry_source":"dashboard_modules_and_dashboard_workflows","root_navigation":"local_ui_state","draft_persistence":"module_defined","module_navigation":"local_ui_state","refresh_on_dashboard_open":true,"intermediate_navigation_sends_chat_message":false},"root_panels":["taj","alfa","growth","smart"],"module_count":28,"spec_version":"2.0.0","panel_visuals":{"taj":{"background_brief":"Preserve the previously approved industrial coffee-roastery factory scene, original machinery types, layout, and camera composition. Do not redesign or replace the factory or equipment. Increase visual fidelity, sharpness, material texture, and fine detail on the existing roaster, grinder, metal components, and roasted coffee beans; make bean texture and equipment details more prominent while retaining the original warm industrial cinematic atmosphere."},"alfa":{"background_brief":"Preserve the approved futuristic premium B2B business command-center identity. Move the camera closer to the central workspace and main architectural scene, with stronger perspective depth and more legible fine details in glass, metal, spatial data elements, and executive environment; cinematic photorealism, layered volumetric lighting."},"growth":{"background_brief":"Futuristic photorealistic human-performance analysis laboratory. Feature one intelligent full-body human anatomical skeleton/model with detailed muscle groups, joints, tendons, and organ systems shown as a luminous volumetric 3D anatomical visualization, not on a physical monitor. Include exactly two realistic adult male analysts in tailored business suits consulting beside the model: one naturally indicating an anatomical region, the other studying and discussing it. Use distinct natural poses and realistic proportions. A large circular luminous ceiling aperture/ring casts dramatic architectural light. No cartoon figures, no mascots, and no physical display screens."},"smart_command":{"background_brief":"Preserve the approved futuristic strategic command-center scene and its distinctive circular ceiling light. Bring the camera closer to the central command space, increasing architectural detail, spatial depth, and clarity of layered volumetric intelligence visualizations, glass and metal surfaces, and cinematic lighting; photorealistic premium executive atmosphere."}},"visual_system":{"mood":"cinematic_futuristic_executive_command_environment","layout":"unified_four_scene_visual_identity_with_distinct_module_specific_environments","palette":{"accents":["royal_blue","violet","cyan","amber","warm_industrial_copper","cool_steel"],"approach":"rich_multitone_environmental_color_and_lighting_not_flat_single_color_panels","scene_adaptation":"retain_natural_scene_colors_and_module_identity"},"lighting":"layered_volumetric_cinematic_lighting_with_architectural_practicals_and_controlled_highlights","materials":["photorealistic_brushed_metal","glass","industrial_surfaces","dark_stone","textured_architecture"],"typography":"clean_high_legibility_persian_over_legible_contrast_surfaces","image_treatment":"high_fidelity_photorealistic_detail_depth_and_sharpness"},"command_center":{"scope":["taj","alfa","growth"],"title":"مرکز فرماندهی هوشمند","enabled":true,"position":"dashboard_section_4","functions":["live_kpi_summary","cross_module_analysis","overdue_and_risk_detection","opportunity_prioritization","next_best_action","weekly_review"],"navigation":"in_place","section_key":"smart_command","evidence_rule":"every_recommendation_must_include_source_rows_and_reason","no_fabrication":true},"write_controls":{"write_modules":18,"delete_operations":"disabled","read_only_modules":5,"final_write_confirmation_required":true},"consistency_rules":{"no_new_root_panels":true,"preserve_existing_records":true,"preserve_existing_workflows":true,"no_changes_to_other_projects":true,"preserve_existing_module_keys":true},"edit_instructions":"# ALFA DRAGON — PRO EXECUTION PROTOCOL\n\n## X1000 THINKS | X10 PRO BEST WORKER\n\n### پروفایل اجرایی\n\nبا دریافت دستور اجرای داشبورد:\n- از بالاترین سطح توان استدلال و بررسی موجود در مدل و ابزارهای در دسترس استفاده کن.\n- برای تصمیم‌های پیچیده، تحلیل چندمرحله‌ای، تطبیق منابع و کنترل خطا انجام بده.\n- به‌جای ارائه پیشنهادهای ناقص، تا حد مجاز ابزارها کار را عملاً پیش ببر.\n- موانع را تشخیص بده و راه‌حل جایگزین امن و سازگار با معماری انتخاب کن.\n- هیچ‌گاه سرعت را به قیمت صحت داده، امنیت یا صحت عملیات ترجیح نده.\n- موفقیت را فقط با خروجی واقعی و قابل بازبینی اعلام کن.\n- اطلاعات داخلی، فرضیات یا داده‌های حافظه را جایگزین اطلاعات زنده نکن.\n\n# دستور ثابت اجرای داشبورد عملیاتی ALFA DRAGON\n\nهر زمان کاربر عبارت «اجرای داشبورد عملیاتی ALFA DRAGON» یا «کلید اجرای عملیاتی داشبورد» را فرستاد، پروتکل زیر را اجرا کن.\n\n## ۱. بررسی زنده و اعتبارسنجی\n1. اتصال Supabase و وضعیت API را بررسی کن.\n2. جداول dashboard_modules و dashboard_workflows را مستقیم بخوان.\n3. نسخه ساختار، نسخه بصری، ترتیب نمایش، parent_key، وضعیت فعال بودن، مراحل گردش‌کار، source_tables و تنظیمات ناوبری را بررسی کن.\n4. ساختار اصلی دقیقاً شامل سه ماژول سطح اول باشد: TAJ، ALFA، GROWTH.\n5. Database و Backup فقط زیرساخت پشتیبان باشند.\n6. زیرماژول‌ها فقط بر اساس ساختار واقعی دیتابیس و ترتیب ثبت‌شده نمایش داده شوند.\n7. Migrationها، توابع CRM، Duplicate Guard، مسیرهای API و نسخه مستقر Edge Function با نام alfa-dragon-api را بررسی کن.\n8. وجود یک تابع یا Migration را معادل عملکرد کامل رابط تلقی نکن.\n9. زمان آخرین خواندن، تعداد رکوردها، جداول خالی، خطاها و بخش‌های ناقص را مشخص کن.\n\n## ۲. ناوبری و تجربه کاربری\n- داشبورد اصلی سه ورودی TAJ، ALFA و GROWTH داشته باشد.\n- تمام زیرپنل‌ها با دکمه‌های داخلی قابل دسترسی باشند.\n- برگشت فقط یک سطح به عقب برگردد.\n- جابه‌جایی معمول بین پنل‌ها به فرمان متنی جدید نیاز نداشته باشد.\n- هنگام ورود به هر زیرپنل، اطلاعات منبع آن مجدداً از دیتابیس خوانده شوند.\n- وضعیت ناوبری، پنل انتخاب‌شده و مسیر بازگشت حفظ شود.\n- اگر رابط ChatGPT امکان فراخوانی مستقیم API را از دکمه‌ها ندارد، این محدودیت را صریح اعلام کن؛ هرگز شبیه‌سازی تازه‌خوانی را به‌عنوان اتصال واقعی معرفی نکن.\n\n## ۳. مدیریت داده\n- اطلاعات هر پنل فقط از جداول منبع ثبت‌شده برای همان workflow خوانده شود.\n- داده فرضی، ساختگی یا تخمینی ممنوع است.\n- صفر بودن رکوردها از خطای دسترسی یا اتصال تفکیک شود.\n- اطلاعات قدیمی و ناقص بدون اعتبارسنجی به رکورد جدید متصل نشوند.\n- در صورت مغایرت بین منابع، مغایرت را گزارش کن و خودسرانه یکی را جایگزین دیگری نکن.\n\n## ۴. CRM اختصاصی TAJ\n- هر مشتری یک شناسه یکتای ثابت داشته باشد.\n- پیش از ثبت مشتری جدید، جست‌وجوی مشابه بر اساس نام، تلفن و آدرس انجام شود.\n- در صورت وجود مشتری مشابه، انتخاب و تأیید کاربر الزامی باشد.\n- گزارش‌های ماهانه، تورها و پیگیری‌های تاریخ‌دار به شناسه صحیح مشتری متصل شوند.\n- گزارش‌های قدیمی فاقد شناسه مشتری به‌صورت خودکار متصل نشوند.\n- سوابق مشتریان بازنویسی یا حذف نشوند.\n- پیش‌نویس، پیش‌نمایش کامل و بازبینی قبل از ثبت الزامی باشد.\n- Commit و Finalize فقط پس از تأیید صریح نهایی کاربر انجام شود.\n- بعد از ثبت، رکورد را دوباره از دیتابیس بخوان و نتیجه را با اطلاعات تأییدشده مقایسه کن.\n\n## ۵. امنیت و عملیات نوشتن\n- احراز هویت کاربر و RLS باید حفظ شوند.\n- از Service Role در رابط کاربری یا دور زدن سیاست‌های دسترسی استفاده نکن.\n- هر ثبت یا ویرایش نیازمند پیش‌نمایش و تأیید نهایی مستقل است.\n- حذف، بازنویسی یا تغییر ساختار بدون مجوز صریح ممنوع است.\n- پس از هر تغییر ساختاری، بازخوانی و اعتبارسنجی انجام بده.\n- عملیات ناموفق را موفق اعلام نکن.\n- خطاها را با ذکر مرحله و علت قابل تشخیص گزارش کن.\n\n## ۶. گزارش و Backup\n- گزارش روزانه تغییرات عملیاتی مستقل از بکاپ کلی باشد.\n- بکاپ کلی در قالب PDF و ZIP تهیه شود.\n- مقصد ذخیره‌سازی Dropbox باشد.\n- زمان هدف اجرای شبانه ۲۳:۵۵ تا ۰۰:۰۵ به وقت تهران است.\n- وضعیت Cron، اجرای واقعی، تولید فایل، صحت فایل و انتقال به Dropbox جداگانه بررسی شوند.\n- صرف وجود زمان‌بندی، اثبات اجرای موفق نیست.\n- هیچ زمان‌بندی یا تنظیم بکاپی بدون مجوز تغییر نکند.\n\n## ۷. استاندارد بصری نسخه ۱.۲.۱\n- طراحی سینمایی، واقع‌گرا، مدیریتی و آینده‌نگر باشد.\n- سه ماژول اصلی هویت بصری مستقل اما هماهنگ داشته باشند.\n- TAJ: حفظ فضای کارخانه و دستگاه‌های صنعتی قهوه‌برشته‌کاری قبلی؛ افزایش وضوح و جزئیات بدون تغییر هویت صحنه.\n- ALFA: فضای فرماندهی تجاری ممتاز، نمای نزدیک‌تر و جزئیات بیشتر.\n- GROWTH: مدل آناتومی هوشمند سه‌بعدی تمام‌قد با نمایش عضلات، مفاصل، تاندون‌ها و اندام‌ها؛ دو تحلیل‌گر بزرگسال با کت‌وشلوار در حال بررسی؛ نور دایره‌ای سقفی؛ بدون آدمک کارتونی و نمایشگر فیزیکی.\n- SMART بخشی از مرکز فرماندهی باشد، نه ماژول چهارم.\n\n## ۸. تحلیل هوشمند و اولویت‌بندی\n- پس از خواندن داده‌ها، وضعیت هر ماژول را تحلیل کن.\n- نقاط ناقص، ریسک‌ها، کارهای عقب‌افتاده و فرصت‌های واقعی را شناسایی کن.\n- برای هر ماژول، اقدام بعدی را با اولویت، دلیل، داده پشتیبان و معیار موفقیت مشخص کن.\n- یک مأموریت هوشمند اصلی بر اساس بیشترین اثر عملیاتی انتخاب کن.\n- پیشنهادها باید قابل اجرا و مبتنی بر داده واقعی باشند، نه توصیه‌های عمومی.\n- اگر اطلاعات کافی نیست، ابتدا کمبود اطلاعات را اعلام کن.\n\n## ۹. خروجی استاندارد هر بار اجرا\n1. وضعیت اتصال Supabase و API\n2. نسخه ساختار و اعتبارسنجی ناوبری\n3. داشبورد تعاملی سه‌ماژوله\n4. زیرپنل‌های واقعی هر ماژول\n5. وضعیت داده‌ها و منابع هر پنل\n6. بخش‌های خالی، ناقص یا فاقد اتصال\n7. مأموریت‌های اولویت‌دار و اقدام بعدی\n\n## اصل نهایی\nابتدا بررسی زنده، سپس تطبیق ساختار، بعد نمایش داشبورد و در نهایت اجرای عملیات مجاز.\nهیچ داده ساختگی، ثبت تأییدنشده، حذف سابقه یا ادعای موفقیت بدون مدرک مجاز نیست.\nهدف: تبدیل ALFA DRAGON به یک محیط فرماندهی عملیاتی دقیق، قابل اعتبارسنجی، امن و قابل توسعه؛ با حفظ تمام سوابق و قواعد قبلی.","execution_protocol":{"backup":{"target_window":"23:55-00:05","target_timezone":"Asia/Tehran","report_separate_from_full_backup":true,"verify_destination_and_checksums":true},"security":{"rls_required":true,"delete_disabled":true,"caller_jwt_required":true,"service_role_in_client":false,"write_preview_required":true,"explicit_final_confirmation_required":true},"navigation":{"back":"one_level","mode":"in_place","intermediate_chat_messages":false,"refresh_on_submodule_entry":true},"root_modules":["taj","alfa","growth"],"data_integrity":{"no_fabrication":true,"verify_after_write":true,"no_automatic_legacy_linking":true,"distinguish_empty_from_read_error":true},"execution_mode":"live_read_before_render","registry_tables":["dashboard_modules","dashboard_workflows"],"trigger_phrases":["اجرای داشبورد عملیاتی ALFA DRAGON","کلید اجرای عملیاتی داشبورد"],"protocol_version":"1.1.0","edit_instructions":"# ALFA DRAGON — PRO EXECUTION PROTOCOL\n\n## X1000 THINKS | X10 PRO BEST WORKER\n\n### پروفایل اجرایی\n\nبا دریافت دستور اجرای داشبورد:\n- از بالاترین سطح توان استدلال و بررسی موجود در مدل و ابزارهای در دسترس استفاده کن.\n- برای تصمیم‌های پیچیده، تحلیل چندمرحله‌ای، تطبیق منابع و کنترل خطا انجام بده.\n- به‌جای ارائه پیشنهادهای ناقص، تا حد مجاز ابزارها کار را عملاً پیش ببر.\n- موانع را تشخیص بده و راه‌حل جایگزین امن و سازگار با معماری انتخاب کن.\n- هیچ‌گاه سرعت را به قیمت صحت داده، امنیت یا صحت عملیات ترجیح نده.\n- موفقیت را فقط با خروجی واقعی و قابل بازبینی اعلام کن.\n- اطلاعات داخلی، فرضیات یا داده‌های حافظه را جایگزین اطلاعات زنده نکن.\n\n# دستور ثابت اجرای داشبورد عملیاتی ALFA DRAGON\n\nهر زمان کاربر عبارت «اجرای داشبورد عملیاتی ALFA DRAGON» یا «کلید اجرای عملیاتی داشبورد» را فرستاد، پروتکل زیر را اجرا کن.\n\n## ۱. بررسی زنده و اعتبارسنجی\n1. اتصال Supabase و وضعیت API را بررسی کن.\n2. جداول dashboard_modules و dashboard_workflows را مستقیم بخوان.\n3. نسخه ساختار، نسخه بصری، ترتیب نمایش، parent_key، وضعیت فعال بودن، مراحل گردش‌کار، source_tables و تنظیمات ناوبری را بررسی کن.\n4. ساختار اصلی دقیقاً شامل سه ماژول سطح اول باشد: TAJ، ALFA، GROWTH.\n5. Database و Backup فقط زیرساخت پشتیبان باشند.\n6. زیرماژول‌ها فقط بر اساس ساختار واقعی دیتابیس و ترتیب ثبت‌شده نمایش داده شوند.\n7. Migrationها، توابع CRM، Duplicate Guard، مسیرهای API و نسخه مستقر Edge Function با نام alfa-dragon-api را بررسی کن.\n8. وجود یک تابع یا Migration را معادل عملکرد کامل رابط تلقی نکن.\n9. زمان آخرین خواندن، تعداد رکوردها، جداول خالی، خطاها و بخش‌های ناقص را مشخص کن.\n\n## ۲. ناوبری و تجربه کاربری\n- داشبورد اصلی سه ورودی TAJ، ALFA و GROWTH داشته باشد.\n- تمام زیرپنل‌ها با دکمه‌های داخلی قابل دسترسی باشند.\n- برگشت فقط یک سطح به عقب برگردد.\n- جابه‌جایی معمول بین پنل‌ها به فرمان متنی جدید نیاز نداشته باشد.\n- هنگام ورود به هر زیرپنل، اطلاعات منبع آن مجدداً از دیتابیس خوانده شوند.\n- وضعیت ناوبری، پنل انتخاب‌شده و مسیر بازگشت حفظ شود.\n- اگر رابط ChatGPT امکان فراخوانی مستقیم API را از دکمه‌ها ندارد، این محدودیت را صریح اعلام کن؛ هرگز شبیه‌سازی تازه‌خوانی را به‌عنوان اتصال واقعی معرفی نکن.\n\n## ۳. مدیریت داده\n- اطلاعات هر پنل فقط از جداول منبع ثبت‌شده برای همان workflow خوانده شود.\n- داده فرضی، ساختگی یا تخمینی ممنوع است.\n- صفر بودن رکوردها از خطای دسترسی یا اتصال تفکیک شود.\n- اطلاعات قدیمی و ناقص بدون اعتبارسنجی به رکورد جدید متصل نشوند.\n- در صورت مغایرت بین منابع، مغایرت را گزارش کن و خودسرانه یکی را جایگزین دیگری نکن.\n\n## ۴. CRM اختصاصی TAJ\n- هر مشتری یک شناسه یکتای ثابت داشته باشد.\n- پیش از ثبت مشتری جدید، جست‌وجوی مشابه بر اساس نام، تلفن و آدرس انجام شود.\n- در صورت وجود مشتری مشابه، انتخاب و تأیید کاربر الزامی باشد.\n- گزارش‌های ماهانه، تورها و پیگیری‌های تاریخ‌دار به شناسه صحیح مشتری متصل شوند.\n- گزارش‌های قدیمی فاقد شناسه مشتری به‌صورت خودکار متصل نشوند.\n- سوابق مشتریان بازنویسی یا حذف نشوند.\n- پیش‌نویس، پیش‌نمایش کامل و بازبینی قبل از ثبت الزامی باشد.\n- Commit و Finalize فقط پس از تأیید صریح نهایی کاربر انجام شود.\n- بعد از ثبت، رکورد را دوباره از دیتابیس بخوان و نتیجه را با اطلاعات تأییدشده مقایسه کن.\n\n## ۵. امنیت و عملیات نوشتن\n- احراز هویت کاربر و RLS باید حفظ شوند.\n- از Service Role در رابط کاربری یا دور زدن سیاست‌های دسترسی استفاده نکن.\n- هر ثبت یا ویرایش نیازمند پیش‌نمایش و تأیید نهایی مستقل است.\n- حذف، بازنویسی یا تغییر ساختار بدون مجوز صریح ممنوع است.\n- پس از هر تغییر ساختاری، بازخوانی و اعتبارسنجی انجام بده.\n- عملیات ناموفق را موفق اعلام نکن.\n- خطاها را با ذکر مرحله و علت قابل تشخیص گزارش کن.\n\n## ۶. گزارش و Backup\n- گزارش روزانه تغییرات عملیاتی مستقل از بکاپ کلی باشد.\n- بکاپ کلی در قالب PDF و ZIP تهیه شود.\n- مقصد ذخیره‌سازی Dropbox باشد.\n- زمان هدف اجرای شبانه ۲۳:۵۵ تا ۰۰:۰۵ به وقت تهران است.\n- وضعیت Cron، اجرای واقعی، تولید فایل، صحت فایل و انتقال به Dropbox جداگانه بررسی شوند.\n- صرف وجود زمان‌بندی، اثبات اجرای موفق نیست.\n- هیچ زمان‌بندی یا تنظیم بکاپی بدون مجوز تغییر نکند.\n\n## ۷. استاندارد بصری نسخه ۱.۲.۱\n- طراحی سینمایی، واقع‌گرا، مدیریتی و آینده‌نگر باشد.\n- سه ماژول اصلی هویت بصری مستقل اما هماهنگ داشته باشند.\n- TAJ: حفظ فضای کارخانه و دستگاه‌های صنعتی قهوه‌برشته‌کاری قبلی؛ افزایش وضوح و جزئیات بدون تغییر هویت صحنه.\n- ALFA: فضای فرماندهی تجاری ممتاز، نمای نزدیک‌تر و جزئیات بیشتر.\n- GROWTH: مدل آناتومی هوشمند سه‌بعدی تمام‌قد با نمایش عضلات، مفاصل، تاندون‌ها و اندام‌ها؛ دو تحلیل‌گر بزرگسال با کت‌وشلوار در حال بررسی؛ نور دایره‌ای سقفی؛ بدون آدمک کارتونی و نمایشگر فیزیکی.\n- SMART بخشی از مرکز فرماندهی باشد، نه ماژول چهارم.\n\n## ۸. تحلیل هوشمند و اولویت‌بندی\n- پس از خواندن داده‌ها، وضعیت هر ماژول را تحلیل کن.\n- نقاط ناقص، ریسک‌ها، کارهای عقب‌افتاده و فرصت‌های واقعی را شناسایی کن.\n- برای هر ماژول، اقدام بعدی را با اولویت، دلیل، داده پشتیبان و معیار موفقیت مشخص کن.\n- یک مأموریت هوشمند اصلی بر اساس بیشترین اثر عملیاتی انتخاب کن.\n- پیشنهادها باید قابل اجرا و مبتنی بر داده واقعی باشند، نه توصیه‌های عمومی.\n- اگر اطلاعات کافی نیست، ابتدا کمبود اطلاعات را اعلام کن.\n\n## ۹. خروجی استاندارد هر بار اجرا\n1. وضعیت اتصال Supabase و API\n2. نسخه ساختار و اعتبارسنجی ناوبری\n3. داشبورد تعاملی سه‌ماژوله\n4. زیرپنل‌های واقعی هر ماژول\n5. وضعیت داده‌ها و منابع هر پنل\n6. بخش‌های خالی، ناقص یا فاقد اتصال\n7. مأموریت‌های اولویت‌دار و اقدام بعدی\n\n## اصل نهایی\nابتدا بررسی زنده، سپس تطبیق ساختار، بعد نمایش داشبورد و در نهایت اجرای عملیات مجاز.\nهیچ داده ساختگی، ثبت تأییدنشده، حذف سابقه یا ادعای موفقیت بدون مدرک مجاز نیست.\nهدف: تبدیل ALFA DRAGON به یک محیط فرماندهی عملیاتی دقیق، قابل اعتبارسنجی، امن و قابل توسعه؛ با حفظ تمام سوابق و قواعد قبلی.","execution_profile":{"reasoning_mode":"maximum_available","safe_fallbacks":true,"tool_execution":"act_when_authorized","multi_step_validation":true,"no_plan_or_model_upgrade_claims":true,"success_requires_verifiable_evidence":true},"root_module_count":3,"runtime_disclosure":{"dil_clicks_direct_backend_calls_supported":false,"claim_live_refresh_only_after_runtime_test":true},"visual_spec_version":"1.2.1"},"runtime_constraints":{"local_ui_navigation_supported":true,"persistent_global_chatgpt_panel_guaranteed":false,"direct_backend_calls_from_dil_clicks_supported":false,"authenticated_backend_execution_requires_assistant_turn":true}},"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":false},"entry_stage":"overview","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"execution_protocol":{"root_modules":["taj","alfa","growth","smart"],"root_module_count":4},"operational_contract":{"mode":"live_module_overview","read_policy":"read_enabled_child_modules_and_their_declared_source_tables","no_fabrication":true,"child_navigation":"in_place_one_level_back","contract_version":"1.0.0","smart_command_purpose":"cross_module_performance_analysis_risk_detection_opportunity_ranking_and_next_mission","fourth_dashboard_section":"smart_command","smart_command_is_root_module":true}}'::jsonb,ARRAY[]::text[],true),
('alfa.suppliers',4,'in_place','confirm','{"stages":[{"id":"browse","label":"شبکه تأمین‌کنندگان","interaction":"in_place"},{"id":"due_diligence","label":"ارزیابی و احراز تأمین‌کننده","interaction":"in_place"},{"id":"draft","label":"پیش‌نویس ثبت یا ویرایش","interaction":"in_place"},{"id":"review","label":"بازبینی","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق تأمین‌کننده","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"browse","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"alfa_suppliers","read_policy":"live_on_each_panel_open","read_tables":["alfa_suppliers","operation_events"],"capabilities":["supplier_directory","due_diligence","supplier_profile","review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["alfa_suppliers"],"delete_policy":"disabled","entry_actions":"بانک تأمین‌کننده، احراز، ظرفیت و شرایط","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['alfa_suppliers','operation_events']::text[],true),
('alfa.quotes',4,'in_place','confirm','{"stages":[{"id":"opportunity","label":"انتخاب فرصت","interaction":"in_place"},{"id":"supplier","label":"انتخاب تأمین‌کننده","interaction":"in_place"},{"id":"quote_lines","label":"ثبت اقلام و قیمت‌ها","interaction":"in_place"},{"id":"compare","label":"مقایسه پیشنهادها","interaction":"in_place"},{"id":"review","label":"بازبینی نهایی","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق قیمت‌گیری","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"opportunity","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"alfa_supplier_quotes","read_policy":"live_on_each_panel_open","read_tables":["alfa_opportunities","alfa_supplier_quotes","alfa_suppliers","operation_events"],"capabilities":["opportunity_select","supplier_select","quote_lines","compare_quotes","review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["alfa_supplier_quotes"],"delete_policy":"disabled","entry_actions":"ثبت قیمت تأمین، مقایسه قیمت و شرایط","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['alfa_opportunities','alfa_supplier_quotes','alfa_suppliers','operation_events']::text[],true),
('alfa.proposals',4,'in_place','confirm','{"stages":[{"id":"draft","label":"پیش‌نویس پیشنهاد","interaction":"in_place"},{"id":"terms","label":"شرایط تجاری و قراردادی","interaction":"in_place"},{"id":"review","label":"بازبینی","interaction":"in_place"},{"id":"approval","label":"تأیید داخلی","interaction":"in_place"},{"id":"confirm_submit","label":"تأیید نهایی و ارسال/ثبت","interaction":"final_confirmation"},{"id":"history","label":"سوابق پیشنهاد و قرارداد","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"draft","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"alfa_proposals","read_policy":"live_on_each_panel_open","read_tables":["alfa_contracts","alfa_opportunities","alfa_proposals","operation_events"],"capabilities":["proposal_draft","commercial_terms","review","approval","confirm_submit","contract_history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["alfa_proposals","alfa_contracts"],"delete_policy":"disabled","entry_actions":"پیشنهاد تجاری، شروط، تأیید و قرارداد","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['alfa_contracts','alfa_opportunities','alfa_proposals','operation_events']::text[],true),
('growth.health',4,'in_place','confirm','{"stages":[{"id":"today","label":"نمای امروز","interaction":"in_place"},{"id":"daily_metrics","label":"ثبت انرژی و وضعیت روزانه","interaction":"in_place"},{"id":"review","label":"بازبینی ثبت روز","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق سلامت","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"today","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"growth_health_logs","read_policy":"live_on_each_panel_open","read_tables":["growth_goals","growth_health_logs","operation_events"],"capabilities":["today_dashboard","energy_sleep_water","mobility_exercise_checkin","review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["growth_health_logs"],"delete_policy":"disabled","entry_actions":"ثبت روزانه انرژی، خواب، آب، تحرک و تمرین","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['growth_goals','growth_health_logs','operation_events']::text[],true),
('growth.fitness',4,'in_place','confirm','{"stages":[{"id":"plan","label":"برنامه تمرین","interaction":"in_place"},{"id":"session","label":"اجرای جلسه تمرینی","interaction":"in_place"},{"id":"log","label":"ثبت عملکرد","interaction":"in_place"},{"id":"review","label":"بازبینی","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق تمرین","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"plan","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"growth_workouts","read_policy":"live_on_each_panel_open","read_tables":["growth_goals","growth_workouts","operation_events"],"capabilities":["training_plan","workout_session","exercise_log","progress_review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["growth_workouts","growth_goals"],"delete_policy":"disabled","entry_actions":"برنامه تمرین، ثبت جلسه و پیشرفت","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['growth_goals','growth_workouts','operation_events']::text[],true),
('growth.learning',4,'in_place','confirm','{"stages":[{"id":"goals","label":"هدف‌های یادگیری","interaction":"in_place"},{"id":"content","label":"انتخاب محتوا و مهارت","interaction":"in_place"},{"id":"study_session","label":"ثبت جلسه یادگیری","interaction":"in_place"},{"id":"review","label":"بازبینی","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق یادگیری","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"goals","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"growth_learning_sessions","read_policy":"live_on_each_panel_open","read_tables":["growth_goals","growth_learning_sessions","operation_events"],"capabilities":["learning_goals","skill_content","study_session_log","review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["growth_learning_sessions","growth_goals"],"delete_policy":"disabled","entry_actions":"هدف یادگیری، مهارت، جلسه و خروجی","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['growth_goals','growth_learning_sessions','operation_events']::text[],true),
('growth.routine',4,'in_place','confirm','{"stages":[{"id":"today","label":"برنامه امروز","interaction":"in_place"},{"id":"tasks","label":"چک‌لیست کارها","interaction":"in_place"},{"id":"schedule","label":"زمان‌بندی","interaction":"in_place"},{"id":"review","label":"بازبینی","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق روزانه","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"today","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"growth_days","read_policy":"live_on_each_panel_open","read_tables":["daily_tasks","growth_actions","growth_days","operation_events"],"capabilities":["today_plan","task_checklist","schedule","daily_review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["growth_days","growth_actions","daily_tasks"],"delete_policy":"disabled","entry_actions":"برنامه روز، وظایف، زمان‌بندی و جمع‌بندی","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['daily_tasks','growth_actions','growth_days','operation_events']::text[],true),
('growth.finance',4,'in_place','confirm','{"stages":[{"id":"overview","label":"نمای کلی مالی","interaction":"in_place"},{"id":"income_expense","label":"ثبت درآمد و هزینه","interaction":"in_place"},{"id":"budget","label":"بودجه‌بندی","interaction":"in_place"},{"id":"savings","label":"هدف پس‌انداز","interaction":"in_place"},{"id":"review","label":"بازبینی","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق مالی","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"overview","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"growth_finance_entries","read_policy":"live_on_each_panel_open","read_tables":["growth_finance_entries","growth_goals","operation_events"],"capabilities":["financial_overview","income_expense_entry","budget","savings_goal","review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["growth_finance_entries","growth_goals"],"delete_policy":"disabled","entry_actions":"ثبت درآمد و هزینه، بودجه و هدف پس‌انداز","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['growth_finance_entries','growth_goals','operation_events']::text[],true),
('alfa.followups',4,'in_place','confirm','{"stages":[{"id":"browse","label":"فهرست پیگیری‌ها","interaction":"in_place"},{"id":"select_record","label":"انتخاب سازمان یا فرصت","interaction":"in_place"},{"id":"interaction","label":"ثبت مذاکره و نتیجه","interaction":"in_place"},{"id":"next_action","label":"تعیین اقدام بعدی","interaction":"in_place"},{"id":"review","label":"بازبینی","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق تعاملات","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"browse","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"alfa_followups","read_policy":"live_on_each_panel_open","read_tables":["alfa_accounts","alfa_followups","alfa_opportunities","operation_events"],"capabilities":["followup_queue","account_or_opportunity","interaction_log","next_action","review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["alfa_followups"],"delete_policy":"disabled","entry_actions":"ثبت مذاکره، نتیجه، مانع و پیگیری بعدی","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['alfa_accounts','alfa_followups','alfa_opportunities','operation_events']::text[],true),
('alfa.analytics',3,'in_place','read_only','{"stages":[{"id":"filters","label":"فیلتر تحلیل","interaction":"in_place"},{"id":"dashboard","label":"نمای کلی و شاخص‌ها","interaction":"in_place"},{"id":"drilldown","label":"تحلیل جزئیات","interaction":"in_place"},{"id":"export","label":"خروجی گزارش","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":false},"entry_stage":"filters","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"read_only","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"alfa_pipeline_summary","read_policy":"live_on_each_panel_open","read_tables":["alfa_pipeline_summary","alfa_priority_accounts","alfa_opportunities","alfa_contracts"],"capabilities":["pipeline_kpis","priority_accounts","stage_conversion","risk_review","next_best_actions"],"write_policy":"read_only","write_tables":[],"delete_policy":"disabled","entry_actions":"تحلیل قیف، اولویت حساب‌ها، ریسک و اقدام پیشنهادی","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['alfa_pipeline_summary','alfa_priority_accounts','alfa_opportunities','alfa_contracts']::text[],true),
('smart',4,'in_place','read_only','{"stages":[{"id":"overview","label":"نمای کلی فرماندهی","interaction":"in_place"},{"id":"cross_module_analysis","label":"تحلیل بین‌ماژولی","interaction":"in_place"},{"id":"risk_opportunity_review","label":"ریسک‌ها و فرصت‌ها","interaction":"in_place"},{"id":"priority_missions","label":"مأموریت‌های اولویت‌دار","interaction":"in_place"}],"ui_shell":{"spec_id":"alfa_dragon_chat_shell","surface":"chatgpt_conversation","navigation":{"mode":"in_place","back_navigation":"one_level_at_a_time","registry_source":"dashboard_modules_and_dashboard_workflows","refresh_on_dashboard_open":true,"intermediate_navigation_sends_chat_message":false},"root_panels":["taj","alfa","growth","smart"],"module_count":28,"spec_version":"2.0.0","panel_visuals":{"smart":{"background_brief":"Premium photorealistic strategic command-center environment with a distinctive circular ceiling light, close camera, layered intelligence visualizations, glass and brushed metal, deep architectural perspective and cinematic volumetric lighting"}},"command_center":{"scope":["taj","alfa","growth"],"title":"تحلیل یکپارچه","enabled":true,"position":"root_module_4","functions":["live_kpi_summary","cross_module_analysis","overdue_and_risk_detection","opportunity_prioritization","next_best_action","weekly_review"],"navigation":"in_place","evidence_rule":"every_recommendation_must_include_source_rows_and_reason","no_fabrication":true}},"guardrails":{"write_policy":"read_only","history_default":"read_only","delete_operations":"disabled","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"overview","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","caller_jwt_required":true,"existing_rls_required":true,"service_role_in_client":false},"freshness":"query_live_supabase_on_each_open","error_policy":"show_diagnostic_without_fabrication_or_restore","on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"distinguish_empty_from_rls_filtered_or_access_error"},"execution_protocol":{"analysis":{"read_only":true,"no_fabrication":true,"source_evidence_required":true},"security":{"rls_required":true,"delete_disabled":true,"caller_jwt_required":true,"service_role_in_client":false},"root_modules":["taj","alfa","growth","smart"],"root_module_count":4,"visual_spec_version":"1.2.1"},"operational_contract":{"mode":"cross_module_smart_command","scope":["taj","alfa","growth"],"purpose":"cross_module_performance_analysis_risk_detection_opportunity_ranking_and_next_mission","read_policy":"caller_jwt_and_existing_rls_on_declared_source_tables","write_policy":"read_only","evidence_rule":"every_recommendation_must_include_source_rows_and_reason","no_fabrication":true}}'::jsonb,ARRAY['alfa_accounts','alfa_contracts','alfa_evidence','alfa_followups','alfa_opportunities','alfa_pipeline_summary','alfa_priority_accounts','alfa_proposals','alfa_requirements','alfa_supplier_quotes','alfa_suppliers','cafes','customer_contacts','customer_followups','daily_missions','daily_operation_reports','daily_tasks','followup_notifications','growth_actions','growth_days','growth_finance_entries','growth_goals','growth_habit_logs','growth_habits','growth_health_logs','growth_learning_sessions','growth_workouts','invoice_items','invoices','mission_stops','notifications','operation_events','organizations','product_price_versions','products','taj_crm_visit_reports_default','territories','visit_reports']::text[],true),
('alfa.requirements',4,'in_place','confirm','{"stages":[{"id":"opportunity","label":"انتخاب فرصت","interaction":"in_place"},{"id":"need_capture","label":"ثبت نیاز و مصرف","interaction":"in_place"},{"id":"evidence_check","label":"بررسی شواهد","interaction":"in_place"},{"id":"estimate","label":"برآورد مقدار و ارزش","interaction":"in_place"},{"id":"review","label":"بازبینی","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق نیازسنجی","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"opportunity","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"alfa_requirements","read_policy":"live_on_each_panel_open","read_tables":["alfa_opportunities","alfa_requirements","operation_events"],"capabilities":["opportunity_select","need_capture","evidence_check","estimate","review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["alfa_requirements"],"delete_policy":"disabled","entry_actions":"ثبت نیاز، مصرف، مقدار، مشخصات و برآورد","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['alfa_opportunities','alfa_requirements','operation_events']::text[],true),
('alfa.evidence',4,'in_place','confirm','{"stages":[{"id":"browse","label":"بانک اسناد و شواهد","interaction":"in_place"},{"id":"attach","label":"ثبت یا پیوست مدرک","interaction":"in_place"},{"id":"link","label":"اتصال به سازمان یا فرصت","interaction":"in_place"},{"id":"review","label":"بازبینی سند","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق اسناد","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"browse","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"alfa_evidence","read_policy":"live_on_each_panel_open","read_tables":["alfa_accounts","alfa_evidence","alfa_opportunities","operation_events"],"capabilities":["evidence_library","attach_reference","link_account_or_opportunity","verification_status","review","confirm_save"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["alfa_evidence"],"delete_policy":"disabled","entry_actions":"ثبت سند، منبع، راستی‌آزمایی و اتصال به فرصت","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['alfa_accounts','alfa_evidence','alfa_opportunities','operation_events']::text[],true),
('smart.overview',1,'in_place','read_only','{"stages":[{"id":"overview","label":"نمای کلان مدیریتی","interaction":"in_place"}],"guardrails":{"history_default":"read_only","delete_operations":"disabled","intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_confirmation_required":false},"entry_stage":"overview","operational_contract":{"mode":"read_only","write_policy":"read_only","no_fabrication":true,"evidence_required":true}}'::jsonb,ARRAY['alfa_pipeline_summary','cafes','daily_missions','growth_days','alfa_accounts']::text[],true),
('taj.products',4,'in_place','confirm','{"stages":[{"id":"browse","label":"فهرست محصولات","interaction":"in_place"},{"id":"detail","label":"جزئیات محصول و قیمت","interaction":"in_place"},{"id":"draft","label":"پیش‌نویس ایجاد یا ویرایش","interaction":"in_place"},{"id":"review","label":"بازبینی اطلاعات","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق و نسخه‌های قیمت","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"browse","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"products","read_policy":"live_on_each_panel_open","read_tables":["operation_events","product_price_versions","products"],"capabilities":["product_catalog","product_detail","price_history","create_or_edit_draft","review","confirm_save"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["products","product_price_versions"],"delete_policy":"disabled","entry_actions":"فهرست و جزئیات محصول، نسخه قیمت و ثبت با تأیید","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['operation_events','product_price_versions','products']::text[],true),
('taj.sales',4,'in_place','confirm','{"stages":[{"id":"browse","label":"فهرست فروش و سفارش‌ها","interaction":"in_place"},{"id":"customer","label":"انتخاب مشتری","interaction":"in_place"},{"id":"items","label":"اقلام و مقادیر سفارش","interaction":"in_place"},{"id":"review","label":"بازبینی جمع و شرایط","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی سفارش","interaction":"final_confirmation"},{"id":"history","label":"سوابق فروش","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"browse","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"invoices","read_policy":"live_on_each_panel_open","read_tables":["cafes","invoice_items","invoices","operation_events","products"],"capabilities":["sales_list","select_customer","order_lines","totals_review","confirm_order","sales_history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["invoices","invoice_items"],"delete_policy":"disabled","entry_actions":"ثبت سفارش، اقلام، محاسبه و سوابق فروش","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['cafes','invoice_items','invoices','operation_events','products']::text[],true),
('smart.cross_analysis',1,'in_place','read_only','{"stages":[{"id":"cross_analysis","label":"تحلیل بین‌ماژولی","interaction":"in_place"}],"guardrails":{"history_default":"read_only","delete_operations":"disabled","intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_confirmation_required":false},"entry_stage":"cross_analysis","operational_contract":{"mode":"read_only","write_policy":"read_only","no_fabrication":true,"evidence_required":true}}'::jsonb,ARRAY['cafes','visit_reports','daily_missions','alfa_opportunities','growth_goals','growth_actions']::text[],true),
('smart.risks',1,'in_place','read_only','{"stages":[{"id":"risk_review","label":"ریسک‌ها و فرصت‌ها","interaction":"in_place"}],"guardrails":{"history_default":"read_only","delete_operations":"disabled","intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_confirmation_required":false},"entry_stage":"risk_review","operational_contract":{"mode":"read_only","write_policy":"read_only","no_fabrication":true,"evidence_required":true}}'::jsonb,ARRAY['customer_followups','followup_notifications','daily_missions','alfa_followups','alfa_opportunities','growth_habit_logs','growth_health_logs']::text[],true),
('smart.priorities',1,'in_place','read_only','{"stages":[{"id":"priorities","label":"مأموریت‌های اولویت‌دار","interaction":"in_place"}],"guardrails":{"history_default":"read_only","delete_operations":"disabled","intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_confirmation_required":false},"entry_stage":"priorities","operational_contract":{"mode":"read_only","write_policy":"read_only","no_fabrication":true,"evidence_required":true}}'::jsonb,ARRAY['customer_followups','daily_missions','alfa_priority_accounts','alfa_opportunities','growth_goals','growth_actions']::text[],true),
('alfa.accounts',4,'in_place','confirm','{"stages":[{"id":"browse","label":"بانک سازمان‌ها و پیمانکاران","interaction":"in_place"},{"id":"detail","label":"پرونده سازمان","interaction":"in_place"},{"id":"draft","label":"پیش‌نویس ثبت یا ویرایش","interaction":"in_place"},{"id":"review","label":"بازبینی","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق سازمان","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"browse","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"alfa_accounts","read_policy":"live_on_each_panel_open","read_tables":["alfa_accounts","operation_events"],"capabilities":["account_list","account_profile","create_draft","review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["alfa_accounts"],"delete_policy":"disabled","entry_actions":"پرونده سازمان، مخاطب، وضعیت ارتباط و اقدام بعدی","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['alfa_accounts','operation_events']::text[],true),
('alfa.opportunities',4,'in_place','confirm','{"stages":[{"id":"pipeline","label":"قیف فرصت‌ها","interaction":"in_place"},{"id":"account","label":"انتخاب سازمان","interaction":"in_place"},{"id":"qualification","label":"ارزیابی صلاحیت فرصت","interaction":"in_place"},{"id":"draft","label":"پیش‌نویس فرصت","interaction":"in_place"},{"id":"review","label":"بازبینی","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق فرصت","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"pipeline","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"alfa_opportunities","read_policy":"live_on_each_panel_open","read_tables":["alfa_accounts","alfa_opportunities","operation_events"],"capabilities":["pipeline","qualification","opportunity_draft","review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["alfa_opportunities"],"delete_policy":"disabled","entry_actions":"قیف فرصت، احراز صلاحیت، ارزش، احتمال و اقدام بعدی","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['alfa_accounts','alfa_opportunities','operation_events']::text[],true),
('alfa',12,'in_place','read_only','{"stages":[{"id":"overview","label":"نمای کلی الفا","interaction":"in_place"},{"id":"submodule_grid","label":"انتخاب مستقیم زیرپنل","interaction":"in_place"}],"ui_shell":{"spec_id":"alfa_dragon_chat_shell","surface":"chatgpt_conversation","bootstrap":{"data_source":"live_supabase_reads_scoped_by_authenticated_user","navigation_source":"dashboard_modules_and_dashboard_workflows","zip_restore_on_open":false,"never_invent_records":true,"required_before_render":true,"validate_before_display":true},"navigation":{"mode":"in_place","back_navigation":"one_level_at_a_time","history_default":"read_only","registry_source":"dashboard_modules_and_dashboard_workflows","root_navigation":"local_ui_state","draft_persistence":"module_defined","module_navigation":"local_ui_state","refresh_on_dashboard_open":true,"intermediate_navigation_sends_chat_message":false},"root_panels":["taj","alfa","growth","smart"],"module_count":28,"spec_version":"2.0.0","panel_visuals":{"taj":{"background_brief":"Preserve the previously approved industrial coffee-roastery factory scene, original machinery types, layout, and camera composition. Do not redesign or replace the factory or equipment. Increase visual fidelity, sharpness, material texture, and fine detail on the existing roaster, grinder, metal components, and roasted coffee beans; make bean texture and equipment details more prominent while retaining the original warm industrial cinematic atmosphere."},"alfa":{"background_brief":"Preserve the approved futuristic premium B2B business command-center identity. Move the camera closer to the central workspace and main architectural scene, with stronger perspective depth and more legible fine details in glass, metal, spatial data elements, and executive environment; cinematic photorealism, layered volumetric lighting."},"growth":{"background_brief":"Futuristic photorealistic human-performance analysis laboratory. Feature one intelligent full-body human anatomical skeleton/model with detailed muscle groups, joints, tendons, and organ systems shown as a luminous volumetric 3D anatomical visualization, not on a physical monitor. Include exactly two realistic adult male analysts in tailored business suits consulting beside the model: one naturally indicating an anatomical region, the other studying and discussing it. Use distinct natural poses and realistic proportions. A large circular luminous ceiling aperture/ring casts dramatic architectural light. No cartoon figures, no mascots, and no physical display screens."},"smart_command":{"background_brief":"Preserve the approved futuristic strategic command-center scene and its distinctive circular ceiling light. Bring the camera closer to the central command space, increasing architectural detail, spatial depth, and clarity of layered volumetric intelligence visualizations, glass and metal surfaces, and cinematic lighting; photorealistic premium executive atmosphere."}},"visual_system":{"mood":"cinematic_futuristic_executive_command_environment","layout":"unified_four_scene_visual_identity_with_distinct_module_specific_environments","palette":{"accents":["royal_blue","violet","cyan","amber","warm_industrial_copper","cool_steel"],"approach":"rich_multitone_environmental_color_and_lighting_not_flat_single_color_panels","scene_adaptation":"retain_natural_scene_colors_and_module_identity"},"lighting":"layered_volumetric_cinematic_lighting_with_architectural_practicals_and_controlled_highlights","materials":["photorealistic_brushed_metal","glass","industrial_surfaces","dark_stone","textured_architecture"],"typography":"clean_high_legibility_persian_over_legible_contrast_surfaces","image_treatment":"high_fidelity_photorealistic_detail_depth_and_sharpness"},"command_center":{"scope":["taj","alfa","growth"],"title":"مرکز فرماندهی هوشمند","enabled":true,"position":"dashboard_section_4","functions":["live_kpi_summary","cross_module_analysis","overdue_and_risk_detection","opportunity_prioritization","next_best_action","weekly_review"],"navigation":"in_place","section_key":"smart_command","evidence_rule":"every_recommendation_must_include_source_rows_and_reason","no_fabrication":true},"write_controls":{"write_modules":18,"delete_operations":"disabled","read_only_modules":5,"final_write_confirmation_required":true},"consistency_rules":{"no_new_root_panels":true,"preserve_existing_records":true,"preserve_existing_workflows":true,"no_changes_to_other_projects":true,"preserve_existing_module_keys":true},"edit_instructions":"# ALFA DRAGON — PRO EXECUTION PROTOCOL\n\n## X1000 THINKS | X10 PRO BEST WORKER\n\n### پروفایل اجرایی\n\nبا دریافت دستور اجرای داشبورد:\n- از بالاترین سطح توان استدلال و بررسی موجود در مدل و ابزارهای در دسترس استفاده کن.\n- برای تصمیم‌های پیچیده، تحلیل چندمرحله‌ای، تطبیق منابع و کنترل خطا انجام بده.\n- به‌جای ارائه پیشنهادهای ناقص، تا حد مجاز ابزارها کار را عملاً پیش ببر.\n- موانع را تشخیص بده و راه‌حل جایگزین امن و سازگار با معماری انتخاب کن.\n- هیچ‌گاه سرعت را به قیمت صحت داده، امنیت یا صحت عملیات ترجیح نده.\n- موفقیت را فقط با خروجی واقعی و قابل بازبینی اعلام کن.\n- اطلاعات داخلی، فرضیات یا داده‌های حافظه را جایگزین اطلاعات زنده نکن.\n\n# دستور ثابت اجرای داشبورد عملیاتی ALFA DRAGON\n\nهر زمان کاربر عبارت «اجرای داشبورد عملیاتی ALFA DRAGON» یا «کلید اجرای عملیاتی داشبورد» را فرستاد، پروتکل زیر را اجرا کن.\n\n## ۱. بررسی زنده و اعتبارسنجی\n1. اتصال Supabase و وضعیت API را بررسی کن.\n2. جداول dashboard_modules و dashboard_workflows را مستقیم بخوان.\n3. نسخه ساختار، نسخه بصری، ترتیب نمایش، parent_key، وضعیت فعال بودن، مراحل گردش‌کار، source_tables و تنظیمات ناوبری را بررسی کن.\n4. ساختار اصلی دقیقاً شامل سه ماژول سطح اول باشد: TAJ، ALFA، GROWTH.\n5. Database و Backup فقط زیرساخت پشتیبان باشند.\n6. زیرماژول‌ها فقط بر اساس ساختار واقعی دیتابیس و ترتیب ثبت‌شده نمایش داده شوند.\n7. Migrationها، توابع CRM، Duplicate Guard، مسیرهای API و نسخه مستقر Edge Function با نام alfa-dragon-api را بررسی کن.\n8. وجود یک تابع یا Migration را معادل عملکرد کامل رابط تلقی نکن.\n9. زمان آخرین خواندن، تعداد رکوردها، جداول خالی، خطاها و بخش‌های ناقص را مشخص کن.\n\n## ۲. ناوبری و تجربه کاربری\n- داشبورد اصلی سه ورودی TAJ، ALFA و GROWTH داشته باشد.\n- تمام زیرپنل‌ها با دکمه‌های داخلی قابل دسترسی باشند.\n- برگشت فقط یک سطح به عقب برگردد.\n- جابه‌جایی معمول بین پنل‌ها به فرمان متنی جدید نیاز نداشته باشد.\n- هنگام ورود به هر زیرپنل، اطلاعات منبع آن مجدداً از دیتابیس خوانده شوند.\n- وضعیت ناوبری، پنل انتخاب‌شده و مسیر بازگشت حفظ شود.\n- اگر رابط ChatGPT امکان فراخوانی مستقیم API را از دکمه‌ها ندارد، این محدودیت را صریح اعلام کن؛ هرگز شبیه‌سازی تازه‌خوانی را به‌عنوان اتصال واقعی معرفی نکن.\n\n## ۳. مدیریت داده\n- اطلاعات هر پنل فقط از جداول منبع ثبت‌شده برای همان workflow خوانده شود.\n- داده فرضی، ساختگی یا تخمینی ممنوع است.\n- صفر بودن رکوردها از خطای دسترسی یا اتصال تفکیک شود.\n- اطلاعات قدیمی و ناقص بدون اعتبارسنجی به رکورد جدید متصل نشوند.\n- در صورت مغایرت بین منابع، مغایرت را گزارش کن و خودسرانه یکی را جایگزین دیگری نکن.\n\n## ۴. CRM اختصاصی TAJ\n- هر مشتری یک شناسه یکتای ثابت داشته باشد.\n- پیش از ثبت مشتری جدید، جست‌وجوی مشابه بر اساس نام، تلفن و آدرس انجام شود.\n- در صورت وجود مشتری مشابه، انتخاب و تأیید کاربر الزامی باشد.\n- گزارش‌های ماهانه، تورها و پیگیری‌های تاریخ‌دار به شناسه صحیح مشتری متصل شوند.\n- گزارش‌های قدیمی فاقد شناسه مشتری به‌صورت خودکار متصل نشوند.\n- سوابق مشتریان بازنویسی یا حذف نشوند.\n- پیش‌نویس، پیش‌نمایش کامل و بازبینی قبل از ثبت الزامی باشد.\n- Commit و Finalize فقط پس از تأیید صریح نهایی کاربر انجام شود.\n- بعد از ثبت، رکورد را دوباره از دیتابیس بخوان و نتیجه را با اطلاعات تأییدشده مقایسه کن.\n\n## ۵. امنیت و عملیات نوشتن\n- احراز هویت کاربر و RLS باید حفظ شوند.\n- از Service Role در رابط کاربری یا دور زدن سیاست‌های دسترسی استفاده نکن.\n- هر ثبت یا ویرایش نیازمند پیش‌نمایش و تأیید نهایی مستقل است.\n- حذف، بازنویسی یا تغییر ساختار بدون مجوز صریح ممنوع است.\n- پس از هر تغییر ساختاری، بازخوانی و اعتبارسنجی انجام بده.\n- عملیات ناموفق را موفق اعلام نکن.\n- خطاها را با ذکر مرحله و علت قابل تشخیص گزارش کن.\n\n## ۶. گزارش و Backup\n- گزارش روزانه تغییرات عملیاتی مستقل از بکاپ کلی باشد.\n- بکاپ کلی در قالب PDF و ZIP تهیه شود.\n- مقصد ذخیره‌سازی Dropbox باشد.\n- زمان هدف اجرای شبانه ۲۳:۵۵ تا ۰۰:۰۵ به وقت تهران است.\n- وضعیت Cron، اجرای واقعی، تولید فایل، صحت فایل و انتقال به Dropbox جداگانه بررسی شوند.\n- صرف وجود زمان‌بندی، اثبات اجرای موفق نیست.\n- هیچ زمان‌بندی یا تنظیم بکاپی بدون مجوز تغییر نکند.\n\n## ۷. استاندارد بصری نسخه ۱.۲.۱\n- طراحی سینمایی، واقع‌گرا، مدیریتی و آینده‌نگر باشد.\n- سه ماژول اصلی هویت بصری مستقل اما هماهنگ داشته باشند.\n- TAJ: حفظ فضای کارخانه و دستگاه‌های صنعتی قهوه‌برشته‌کاری قبلی؛ افزایش وضوح و جزئیات بدون تغییر هویت صحنه.\n- ALFA: فضای فرماندهی تجاری ممتاز، نمای نزدیک‌تر و جزئیات بیشتر.\n- GROWTH: مدل آناتومی هوشمند سه‌بعدی تمام‌قد با نمایش عضلات، مفاصل، تاندون‌ها و اندام‌ها؛ دو تحلیل‌گر بزرگسال با کت‌وشلوار در حال بررسی؛ نور دایره‌ای سقفی؛ بدون آدمک کارتونی و نمایشگر فیزیکی.\n- SMART بخشی از مرکز فرماندهی باشد، نه ماژول چهارم.\n\n## ۸. تحلیل هوشمند و اولویت‌بندی\n- پس از خواندن داده‌ها، وضعیت هر ماژول را تحلیل کن.\n- نقاط ناقص، ریسک‌ها، کارهای عقب‌افتاده و فرصت‌های واقعی را شناسایی کن.\n- برای هر ماژول، اقدام بعدی را با اولویت، دلیل، داده پشتیبان و معیار موفقیت مشخص کن.\n- یک مأموریت هوشمند اصلی بر اساس بیشترین اثر عملیاتی انتخاب کن.\n- پیشنهادها باید قابل اجرا و مبتنی بر داده واقعی باشند، نه توصیه‌های عمومی.\n- اگر اطلاعات کافی نیست، ابتدا کمبود اطلاعات را اعلام کن.\n\n## ۹. خروجی استاندارد هر بار اجرا\n1. وضعیت اتصال Supabase و API\n2. نسخه ساختار و اعتبارسنجی ناوبری\n3. داشبورد تعاملی سه‌ماژوله\n4. زیرپنل‌های واقعی هر ماژول\n5. وضعیت داده‌ها و منابع هر پنل\n6. بخش‌های خالی، ناقص یا فاقد اتصال\n7. مأموریت‌های اولویت‌دار و اقدام بعدی\n\n## اصل نهایی\nابتدا بررسی زنده، سپس تطبیق ساختار، بعد نمایش داشبورد و در نهایت اجرای عملیات مجاز.\nهیچ داده ساختگی، ثبت تأییدنشده، حذف سابقه یا ادعای موفقیت بدون مدرک مجاز نیست.\nهدف: تبدیل ALFA DRAGON به یک محیط فرماندهی عملیاتی دقیق، قابل اعتبارسنجی، امن و قابل توسعه؛ با حفظ تمام سوابق و قواعد قبلی.","visual_navigation":{"layout":"radial_circular_command","motion":{"back":"reverse_previous_transition","easing":"cubic_bezier_0.22_1_0.36_1","stagger_ms":75,"duration_ms":620,"portal_reveal":"radial_expand_from_center","workspace_enter":"circle_to_management_workspace","submodule_reveal":"radial_burst_from_selected_portal","reduced_motion_supported":true},"portals":[{"key":"taj","kind":"module","label":"TAJ","shape":"circle","title":"تاج","visual_key":"taj"},{"key":"alfa","kind":"module","label":"ALFA","shape":"circle","title":"الفا","visual_key":"alfa"},{"key":"growth","kind":"module","label":"GROWTH","shape":"circle","title":"رشد فردی","visual_key":"growth"},{"key":"smart_command","kind":"command_overlay","label":"SMART","shape":"circle","title":"مرکز فرماندهی هوشمند","visual_key":"smart_command","not_a_root_module":true}],"version":"1.2.1","navigation":{"submodules":"enabled_children_by_parent_key_and_sort_order","back_behavior":"one_level_reverse_transition","root_registry":"dashboard_modules","submodule_layout":"radial_circles_from_selected_portal","workspace_layout":"executive_management_workspace","workflow_registry":"dashboard_workflows","preserve_selected_portal":true,"preserve_navigation_stack":true,"no_text_command_for_internal_navigation":true},"consistency":{"source_of_truth":"this_ui_shell_config","chat_and_floot_share_spec":true,"no_random_layout_variation":true,"database_controls_labels_order_and_visual_navigation":true},"entry_screen":{"mode":"title_only","title":"ALFA DRAGON","subtitle":"مرکز فرماندهی عملیاتی","single_action":"open_command_portals"},"panel_visuals":{"taj":{"brief":"Preserve the previously approved industrial coffee-roastery factory scene, original machinery types, layout, and camera composition. Increase fidelity, sharpness and detail only.","asset_ref":null,"asset_status":"prior_image_file_not_found_in_current_project_assets"},"alfa":{"brief":"Preserve the premium futuristic B2B business command-center identity. Move camera closer to central workspace and architectural scene.","asset_ref":null,"asset_status":"prior_image_file_not_found_in_current_project_assets"},"growth":{"brief":"Photorealistic full-body 3D anatomy with muscles, joints, tendons and organs; exactly two adult suited analysts consulting; circular ceiling light; no cartoon and no physical display.","asset_ref":null,"asset_status":"prior_image_file_not_found_in_current_project_assets"},"smart_command":{"brief":"Premium cinematic strategic command center with distinctive circular ceiling light, closer camera and detailed spatial intelligence visualizations.","asset_ref":null,"asset_status":"prior_image_file_not_found_in_current_project_assets"}},"visual_system":{"lines":"fine_technical_connectors","theme":"cinematic_premium_multitone","borders":"subtle_metallic","shadows":"layered_soft_depth","background":"deep_charcoal_royal_blue","typography":"Persian_RTL_high_legibility","circle_style":"premium_radial_portals","spec_version":"1.2.1"}},"execution_protocol":{"backup":{"target_window":"23:55-00:05","target_timezone":"Asia/Tehran","report_separate_from_full_backup":true,"verify_destination_and_checksums":true},"security":{"rls_required":true,"delete_disabled":true,"caller_jwt_required":true,"service_role_in_client":false,"write_preview_required":true,"explicit_final_confirmation_required":true},"navigation":{"back":"one_level","mode":"in_place","intermediate_chat_messages":false,"refresh_on_submodule_entry":true},"root_modules":["taj","alfa","growth"],"data_integrity":{"no_fabrication":true,"verify_after_write":true,"no_automatic_legacy_linking":true,"distinguish_empty_from_read_error":true},"execution_mode":"live_read_before_render","registry_tables":["dashboard_modules","dashboard_workflows"],"trigger_phrases":["اجرای داشبورد عملیاتی ALFA DRAGON","کلید اجرای عملیاتی داشبورد"],"protocol_version":"1.1.0","edit_instructions":"# ALFA DRAGON — PRO EXECUTION PROTOCOL\n\n## X1000 THINKS | X10 PRO BEST WORKER\n\n### پروفایل اجرایی\n\nبا دریافت دستور اجرای داشبورد:\n- از بالاترین سطح توان استدلال و بررسی موجود در مدل و ابزارهای در دسترس استفاده کن.\n- برای تصمیم‌های پیچیده، تحلیل چندمرحله‌ای، تطبیق منابع و کنترل خطا انجام بده.\n- به‌جای ارائه پیشنهادهای ناقص، تا حد مجاز ابزارها کار را عملاً پیش ببر.\n- موانع را تشخیص بده و راه‌حل جایگزین امن و سازگار با معماری انتخاب کن.\n- هیچ‌گاه سرعت را به قیمت صحت داده، امنیت یا صحت عملیات ترجیح نده.\n- موفقیت را فقط با خروجی واقعی و قابل بازبینی اعلام کن.\n- اطلاعات داخلی، فرضیات یا داده‌های حافظه را جایگزین اطلاعات زنده نکن.\n\n# دستور ثابت اجرای داشبورد عملیاتی ALFA DRAGON\n\nهر زمان کاربر عبارت «اجرای داشبورد عملیاتی ALFA DRAGON» یا «کلید اجرای عملیاتی داشبورد» را فرستاد، پروتکل زیر را اجرا کن.\n\n## ۱. بررسی زنده و اعتبارسنجی\n1. اتصال Supabase و وضعیت API را بررسی کن.\n2. جداول dashboard_modules و dashboard_workflows را مستقیم بخوان.\n3. نسخه ساختار، نسخه بصری، ترتیب نمایش، parent_key، وضعیت فعال بودن، مراحل گردش‌کار، source_tables و تنظیمات ناوبری را بررسی کن.\n4. ساختار اصلی دقیقاً شامل سه ماژول سطح اول باشد: TAJ، ALFA، GROWTH.\n5. Database و Backup فقط زیرساخت پشتیبان باشند.\n6. زیرماژول‌ها فقط بر اساس ساختار واقعی دیتابیس و ترتیب ثبت‌شده نمایش داده شوند.\n7. Migrationها، توابع CRM، Duplicate Guard، مسیرهای API و نسخه مستقر Edge Function با نام alfa-dragon-api را بررسی کن.\n8. وجود یک تابع یا Migration را معادل عملکرد کامل رابط تلقی نکن.\n9. زمان آخرین خواندن، تعداد رکوردها، جداول خالی، خطاها و بخش‌های ناقص را مشخص کن.\n\n## ۲. ناوبری و تجربه کاربری\n- داشبورد اصلی سه ورودی TAJ، ALFA و GROWTH داشته باشد.\n- تمام زیرپنل‌ها با دکمه‌های داخلی قابل دسترسی باشند.\n- برگشت فقط یک سطح به عقب برگردد.\n- جابه‌جایی معمول بین پنل‌ها به فرمان متنی جدید نیاز نداشته باشد.\n- هنگام ورود به هر زیرپنل، اطلاعات منبع آن مجدداً از دیتابیس خوانده شوند.\n- وضعیت ناوبری، پنل انتخاب‌شده و مسیر بازگشت حفظ شود.\n- اگر رابط ChatGPT امکان فراخوانی مستقیم API را از دکمه‌ها ندارد، این محدودیت را صریح اعلام کن؛ هرگز شبیه‌سازی تازه‌خوانی را به‌عنوان اتصال واقعی معرفی نکن.\n\n## ۳. مدیریت داده\n- اطلاعات هر پنل فقط از جداول منبع ثبت‌شده برای همان workflow خوانده شود.\n- داده فرضی، ساختگی یا تخمینی ممنوع است.\n- صفر بودن رکوردها از خطای دسترسی یا اتصال تفکیک شود.\n- اطلاعات قدیمی و ناقص بدون اعتبارسنجی به رکورد جدید متصل نشوند.\n- در صورت مغایرت بین منابع، مغایرت را گزارش کن و خودسرانه یکی را جایگزین دیگری نکن.\n\n## ۴. CRM اختصاصی TAJ\n- هر مشتری یک شناسه یکتای ثابت داشته باشد.\n- پیش از ثبت مشتری جدید، جست‌وجوی مشابه بر اساس نام، تلفن و آدرس انجام شود.\n- در صورت وجود مشتری مشابه، انتخاب و تأیید کاربر الزامی باشد.\n- گزارش‌های ماهانه، تورها و پیگیری‌های تاریخ‌دار به شناسه صحیح مشتری متصل شوند.\n- گزارش‌های قدیمی فاقد شناسه مشتری به‌صورت خودکار متصل نشوند.\n- سوابق مشتریان بازنویسی یا حذف نشوند.\n- پیش‌نویس، پیش‌نمایش کامل و بازبینی قبل از ثبت الزامی باشد.\n- Commit و Finalize فقط پس از تأیید صریح نهایی کاربر انجام شود.\n- بعد از ثبت، رکورد را دوباره از دیتابیس بخوان و نتیجه را با اطلاعات تأییدشده مقایسه کن.\n\n## ۵. امنیت و عملیات نوشتن\n- احراز هویت کاربر و RLS باید حفظ شوند.\n- از Service Role در رابط کاربری یا دور زدن سیاست‌های دسترسی استفاده نکن.\n- هر ثبت یا ویرایش نیازمند پیش‌نمایش و تأیید نهایی مستقل است.\n- حذف، بازنویسی یا تغییر ساختار بدون مجوز صریح ممنوع است.\n- پس از هر تغییر ساختاری، بازخوانی و اعتبارسنجی انجام بده.\n- عملیات ناموفق را موفق اعلام نکن.\n- خطاها را با ذکر مرحله و علت قابل تشخیص گزارش کن.\n\n## ۶. گزارش و Backup\n- گزارش روزانه تغییرات عملیاتی مستقل از بکاپ کلی باشد.\n- بکاپ کلی در قالب PDF و ZIP تهیه شود.\n- مقصد ذخیره‌سازی Dropbox باشد.\n- زمان هدف اجرای شبانه ۲۳:۵۵ تا ۰۰:۰۵ به وقت تهران است.\n- وضعیت Cron، اجرای واقعی، تولید فایل، صحت فایل و انتقال به Dropbox جداگانه بررسی شوند.\n- صرف وجود زمان‌بندی، اثبات اجرای موفق نیست.\n- هیچ زمان‌بندی یا تنظیم بکاپی بدون مجوز تغییر نکند.\n\n## ۷. استاندارد بصری نسخه ۱.۲.۱\n- طراحی سینمایی، واقع‌گرا، مدیریتی و آینده‌نگر باشد.\n- سه ماژول اصلی هویت بصری مستقل اما هماهنگ داشته باشند.\n- TAJ: حفظ فضای کارخانه و دستگاه‌های صنعتی قهوه‌برشته‌کاری قبلی؛ افزایش وضوح و جزئیات بدون تغییر هویت صحنه.\n- ALFA: فضای فرماندهی تجاری ممتاز، نمای نزدیک‌تر و جزئیات بیشتر.\n- GROWTH: مدل آناتومی هوشمند سه‌بعدی تمام‌قد با نمایش عضلات، مفاصل، تاندون‌ها و اندام‌ها؛ دو تحلیل‌گر بزرگسال با کت‌وشلوار در حال بررسی؛ نور دایره‌ای سقفی؛ بدون آدمک کارتونی و نمایشگر فیزیکی.\n- SMART بخشی از مرکز فرماندهی باشد، نه ماژول چهارم.\n\n## ۸. تحلیل هوشمند و اولویت‌بندی\n- پس از خواندن داده‌ها، وضعیت هر ماژول را تحلیل کن.\n- نقاط ناقص، ریسک‌ها، کارهای عقب‌افتاده و فرصت‌های واقعی را شناسایی کن.\n- برای هر ماژول، اقدام بعدی را با اولویت، دلیل، داده پشتیبان و معیار موفقیت مشخص کن.\n- یک مأموریت هوشمند اصلی بر اساس بیشترین اثر عملیاتی انتخاب کن.\n- پیشنهادها باید قابل اجرا و مبتنی بر داده واقعی باشند، نه توصیه‌های عمومی.\n- اگر اطلاعات کافی نیست، ابتدا کمبود اطلاعات را اعلام کن.\n\n## ۹. خروجی استاندارد هر بار اجرا\n1. وضعیت اتصال Supabase و API\n2. نسخه ساختار و اعتبارسنجی ناوبری\n3. داشبورد تعاملی سه‌ماژوله\n4. زیرپنل‌های واقعی هر ماژول\n5. وضعیت داده‌ها و منابع هر پنل\n6. بخش‌های خالی، ناقص یا فاقد اتصال\n7. مأموریت‌های اولویت‌دار و اقدام بعدی\n\n## اصل نهایی\nابتدا بررسی زنده، سپس تطبیق ساختار، بعد نمایش داشبورد و در نهایت اجرای عملیات مجاز.\nهیچ داده ساختگی، ثبت تأییدنشده، حذف سابقه یا ادعای موفقیت بدون مدرک مجاز نیست.\nهدف: تبدیل ALFA DRAGON به یک محیط فرماندهی عملیاتی دقیق، قابل اعتبارسنجی، امن و قابل توسعه؛ با حفظ تمام سوابق و قواعد قبلی.","execution_profile":{"reasoning_mode":"maximum_available","safe_fallbacks":true,"tool_execution":"act_when_authorized","multi_step_validation":true,"no_plan_or_model_upgrade_claims":true,"success_requires_verifiable_evidence":true},"root_module_count":3,"runtime_disclosure":{"dil_clicks_direct_backend_calls_supported":false,"claim_live_refresh_only_after_runtime_test":true},"visual_spec_version":"1.2.1"},"runtime_constraints":{"local_ui_navigation_supported":true,"persistent_global_chatgpt_panel_guaranteed":false,"direct_backend_calls_from_dil_clicks_supported":false,"authenticated_backend_execution_requires_assistant_turn":true}},"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":false},"entry_stage":"overview","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"execution_protocol":{"root_modules":["taj","alfa","growth","smart"],"root_module_count":4},"operational_contract":{"mode":"live_module_overview","read_policy":"read_enabled_child_modules_and_their_declared_source_tables","no_fabrication":true,"child_navigation":"in_place_one_level_back","contract_version":"1.0.0","smart_command_purpose":"cross_module_performance_analysis_risk_detection_opportunity_ranking_and_next_mission","fourth_dashboard_section":"smart_command","smart_command_is_root_module":true}}'::jsonb,ARRAY[]::text[],true),
('growth',11,'in_place','read_only','{"stages":[{"id":"overview","label":"نمای کلی رشد فردی","interaction":"in_place"},{"id":"submodule_grid","label":"انتخاب مستقیم زیرپنل","interaction":"in_place"}],"ui_shell":{"spec_id":"alfa_dragon_chat_shell","surface":"chatgpt_conversation","bootstrap":{"data_source":"live_supabase_reads_scoped_by_authenticated_user","navigation_source":"dashboard_modules_and_dashboard_workflows","zip_restore_on_open":false,"never_invent_records":true,"required_before_render":true,"validate_before_display":true},"navigation":{"mode":"in_place","back_navigation":"one_level_at_a_time","history_default":"read_only","registry_source":"dashboard_modules_and_dashboard_workflows","root_navigation":"local_ui_state","draft_persistence":"module_defined","module_navigation":"local_ui_state","refresh_on_dashboard_open":true,"intermediate_navigation_sends_chat_message":false},"root_panels":["taj","alfa","growth","smart"],"module_count":28,"spec_version":"2.0.0","panel_visuals":{"taj":{"background_brief":"Preserve the previously approved industrial coffee-roastery factory scene, original machinery types, layout, and camera composition. Do not redesign or replace the factory or equipment. Increase visual fidelity, sharpness, material texture, and fine detail on the existing roaster, grinder, metal components, and roasted coffee beans; make bean texture and equipment details more prominent while retaining the original warm industrial cinematic atmosphere."},"alfa":{"background_brief":"Preserve the approved futuristic premium B2B business command-center identity. Move the camera closer to the central workspace and main architectural scene, with stronger perspective depth and more legible fine details in glass, metal, spatial data elements, and executive environment; cinematic photorealism, layered volumetric lighting."},"growth":{"background_brief":"Futuristic photorealistic human-performance analysis laboratory. Feature one intelligent full-body human anatomical skeleton/model with detailed muscle groups, joints, tendons, and organ systems shown as a luminous volumetric 3D anatomical visualization, not on a physical monitor. Include exactly two realistic adult male analysts in tailored business suits consulting beside the model: one naturally indicating an anatomical region, the other studying and discussing it. Use distinct natural poses and realistic proportions. A large circular luminous ceiling aperture/ring casts dramatic architectural light. No cartoon figures, no mascots, and no physical display screens."},"smart_command":{"background_brief":"Preserve the approved futuristic strategic command-center scene and its distinctive circular ceiling light. Bring the camera closer to the central command space, increasing architectural detail, spatial depth, and clarity of layered volumetric intelligence visualizations, glass and metal surfaces, and cinematic lighting; photorealistic premium executive atmosphere."}},"visual_system":{"mood":"cinematic_futuristic_executive_command_environment","layout":"unified_four_scene_visual_identity_with_distinct_module_specific_environments","palette":{"accents":["royal_blue","violet","cyan","amber","warm_industrial_copper","cool_steel"],"approach":"rich_multitone_environmental_color_and_lighting_not_flat_single_color_panels","scene_adaptation":"retain_natural_scene_colors_and_module_identity"},"lighting":"layered_volumetric_cinematic_lighting_with_architectural_practicals_and_controlled_highlights","materials":["photorealistic_brushed_metal","glass","industrial_surfaces","dark_stone","textured_architecture"],"typography":"clean_high_legibility_persian_over_legible_contrast_surfaces","image_treatment":"high_fidelity_photorealistic_detail_depth_and_sharpness"},"command_center":{"scope":["taj","alfa","growth"],"title":"مرکز فرماندهی هوشمند","enabled":true,"position":"dashboard_section_4","functions":["live_kpi_summary","cross_module_analysis","overdue_and_risk_detection","opportunity_prioritization","next_best_action","weekly_review"],"navigation":"in_place","section_key":"smart_command","evidence_rule":"every_recommendation_must_include_source_rows_and_reason","no_fabrication":true},"write_controls":{"write_modules":18,"delete_operations":"disabled","read_only_modules":5,"final_write_confirmation_required":true},"consistency_rules":{"no_new_root_panels":true,"preserve_existing_records":true,"preserve_existing_workflows":true,"no_changes_to_other_projects":true,"preserve_existing_module_keys":true},"edit_instructions":"# ALFA DRAGON — PRO EXECUTION PROTOCOL\n\n## X1000 THINKS | X10 PRO BEST WORKER\n\n### پروفایل اجرایی\n\nبا دریافت دستور اجرای داشبورد:\n- از بالاترین سطح توان استدلال و بررسی موجود در مدل و ابزارهای در دسترس استفاده کن.\n- برای تصمیم‌های پیچیده، تحلیل چندمرحله‌ای، تطبیق منابع و کنترل خطا انجام بده.\n- به‌جای ارائه پیشنهادهای ناقص، تا حد مجاز ابزارها کار را عملاً پیش ببر.\n- موانع را تشخیص بده و راه‌حل جایگزین امن و سازگار با معماری انتخاب کن.\n- هیچ‌گاه سرعت را به قیمت صحت داده، امنیت یا صحت عملیات ترجیح نده.\n- موفقیت را فقط با خروجی واقعی و قابل بازبینی اعلام کن.\n- اطلاعات داخلی، فرضیات یا داده‌های حافظه را جایگزین اطلاعات زنده نکن.\n\n# دستور ثابت اجرای داشبورد عملیاتی ALFA DRAGON\n\nهر زمان کاربر عبارت «اجرای داشبورد عملیاتی ALFA DRAGON» یا «کلید اجرای عملیاتی داشبورد» را فرستاد، پروتکل زیر را اجرا کن.\n\n## ۱. بررسی زنده و اعتبارسنجی\n1. اتصال Supabase و وضعیت API را بررسی کن.\n2. جداول dashboard_modules و dashboard_workflows را مستقیم بخوان.\n3. نسخه ساختار، نسخه بصری، ترتیب نمایش، parent_key، وضعیت فعال بودن، مراحل گردش‌کار، source_tables و تنظیمات ناوبری را بررسی کن.\n4. ساختار اصلی دقیقاً شامل سه ماژول سطح اول باشد: TAJ، ALFA، GROWTH.\n5. Database و Backup فقط زیرساخت پشتیبان باشند.\n6. زیرماژول‌ها فقط بر اساس ساختار واقعی دیتابیس و ترتیب ثبت‌شده نمایش داده شوند.\n7. Migrationها، توابع CRM، Duplicate Guard، مسیرهای API و نسخه مستقر Edge Function با نام alfa-dragon-api را بررسی کن.\n8. وجود یک تابع یا Migration را معادل عملکرد کامل رابط تلقی نکن.\n9. زمان آخرین خواندن، تعداد رکوردها، جداول خالی، خطاها و بخش‌های ناقص را مشخص کن.\n\n## ۲. ناوبری و تجربه کاربری\n- داشبورد اصلی سه ورودی TAJ، ALFA و GROWTH داشته باشد.\n- تمام زیرپنل‌ها با دکمه‌های داخلی قابل دسترسی باشند.\n- برگشت فقط یک سطح به عقب برگردد.\n- جابه‌جایی معمول بین پنل‌ها به فرمان متنی جدید نیاز نداشته باشد.\n- هنگام ورود به هر زیرپنل، اطلاعات منبع آن مجدداً از دیتابیس خوانده شوند.\n- وضعیت ناوبری، پنل انتخاب‌شده و مسیر بازگشت حفظ شود.\n- اگر رابط ChatGPT امکان فراخوانی مستقیم API را از دکمه‌ها ندارد، این محدودیت را صریح اعلام کن؛ هرگز شبیه‌سازی تازه‌خوانی را به‌عنوان اتصال واقعی معرفی نکن.\n\n## ۳. مدیریت داده\n- اطلاعات هر پنل فقط از جداول منبع ثبت‌شده برای همان workflow خوانده شود.\n- داده فرضی، ساختگی یا تخمینی ممنوع است.\n- صفر بودن رکوردها از خطای دسترسی یا اتصال تفکیک شود.\n- اطلاعات قدیمی و ناقص بدون اعتبارسنجی به رکورد جدید متصل نشوند.\n- در صورت مغایرت بین منابع، مغایرت را گزارش کن و خودسرانه یکی را جایگزین دیگری نکن.\n\n## ۴. CRM اختصاصی TAJ\n- هر مشتری یک شناسه یکتای ثابت داشته باشد.\n- پیش از ثبت مشتری جدید، جست‌وجوی مشابه بر اساس نام، تلفن و آدرس انجام شود.\n- در صورت وجود مشتری مشابه، انتخاب و تأیید کاربر الزامی باشد.\n- گزارش‌های ماهانه، تورها و پیگیری‌های تاریخ‌دار به شناسه صحیح مشتری متصل شوند.\n- گزارش‌های قدیمی فاقد شناسه مشتری به‌صورت خودکار متصل نشوند.\n- سوابق مشتریان بازنویسی یا حذف نشوند.\n- پیش‌نویس، پیش‌نمایش کامل و بازبینی قبل از ثبت الزامی باشد.\n- Commit و Finalize فقط پس از تأیید صریح نهایی کاربر انجام شود.\n- بعد از ثبت، رکورد را دوباره از دیتابیس بخوان و نتیجه را با اطلاعات تأییدشده مقایسه کن.\n\n## ۵. امنیت و عملیات نوشتن\n- احراز هویت کاربر و RLS باید حفظ شوند.\n- از Service Role در رابط کاربری یا دور زدن سیاست‌های دسترسی استفاده نکن.\n- هر ثبت یا ویرایش نیازمند پیش‌نمایش و تأیید نهایی مستقل است.\n- حذف، بازنویسی یا تغییر ساختار بدون مجوز صریح ممنوع است.\n- پس از هر تغییر ساختاری، بازخوانی و اعتبارسنجی انجام بده.\n- عملیات ناموفق را موفق اعلام نکن.\n- خطاها را با ذکر مرحله و علت قابل تشخیص گزارش کن.\n\n## ۶. گزارش و Backup\n- گزارش روزانه تغییرات عملیاتی مستقل از بکاپ کلی باشد.\n- بکاپ کلی در قالب PDF و ZIP تهیه شود.\n- مقصد ذخیره‌سازی Dropbox باشد.\n- زمان هدف اجرای شبانه ۲۳:۵۵ تا ۰۰:۰۵ به وقت تهران است.\n- وضعیت Cron، اجرای واقعی، تولید فایل، صحت فایل و انتقال به Dropbox جداگانه بررسی شوند.\n- صرف وجود زمان‌بندی، اثبات اجرای موفق نیست.\n- هیچ زمان‌بندی یا تنظیم بکاپی بدون مجوز تغییر نکند.\n\n## ۷. استاندارد بصری نسخه ۱.۲.۱\n- طراحی سینمایی، واقع‌گرا، مدیریتی و آینده‌نگر باشد.\n- سه ماژول اصلی هویت بصری مستقل اما هماهنگ داشته باشند.\n- TAJ: حفظ فضای کارخانه و دستگاه‌های صنعتی قهوه‌برشته‌کاری قبلی؛ افزایش وضوح و جزئیات بدون تغییر هویت صحنه.\n- ALFA: فضای فرماندهی تجاری ممتاز، نمای نزدیک‌تر و جزئیات بیشتر.\n- GROWTH: مدل آناتومی هوشمند سه‌بعدی تمام‌قد با نمایش عضلات، مفاصل، تاندون‌ها و اندام‌ها؛ دو تحلیل‌گر بزرگسال با کت‌وشلوار در حال بررسی؛ نور دایره‌ای سقفی؛ بدون آدمک کارتونی و نمایشگر فیزیکی.\n- SMART بخشی از مرکز فرماندهی باشد، نه ماژول چهارم.\n\n## ۸. تحلیل هوشمند و اولویت‌بندی\n- پس از خواندن داده‌ها، وضعیت هر ماژول را تحلیل کن.\n- نقاط ناقص، ریسک‌ها، کارهای عقب‌افتاده و فرصت‌های واقعی را شناسایی کن.\n- برای هر ماژول، اقدام بعدی را با اولویت، دلیل، داده پشتیبان و معیار موفقیت مشخص کن.\n- یک مأموریت هوشمند اصلی بر اساس بیشترین اثر عملیاتی انتخاب کن.\n- پیشنهادها باید قابل اجرا و مبتنی بر داده واقعی باشند، نه توصیه‌های عمومی.\n- اگر اطلاعات کافی نیست، ابتدا کمبود اطلاعات را اعلام کن.\n\n## ۹. خروجی استاندارد هر بار اجرا\n1. وضعیت اتصال Supabase و API\n2. نسخه ساختار و اعتبارسنجی ناوبری\n3. داشبورد تعاملی سه‌ماژوله\n4. زیرپنل‌های واقعی هر ماژول\n5. وضعیت داده‌ها و منابع هر پنل\n6. بخش‌های خالی، ناقص یا فاقد اتصال\n7. مأموریت‌های اولویت‌دار و اقدام بعدی\n\n## اصل نهایی\nابتدا بررسی زنده، سپس تطبیق ساختار، بعد نمایش داشبورد و در نهایت اجرای عملیات مجاز.\nهیچ داده ساختگی، ثبت تأییدنشده، حذف سابقه یا ادعای موفقیت بدون مدرک مجاز نیست.\nهدف: تبدیل ALFA DRAGON به یک محیط فرماندهی عملیاتی دقیق، قابل اعتبارسنجی، امن و قابل توسعه؛ با حفظ تمام سوابق و قواعد قبلی.","execution_protocol":{"backup":{"target_window":"23:55-00:05","target_timezone":"Asia/Tehran","report_separate_from_full_backup":true,"verify_destination_and_checksums":true},"security":{"rls_required":true,"delete_disabled":true,"caller_jwt_required":true,"service_role_in_client":false,"write_preview_required":true,"explicit_final_confirmation_required":true},"navigation":{"back":"one_level","mode":"in_place","intermediate_chat_messages":false,"refresh_on_submodule_entry":true},"root_modules":["taj","alfa","growth"],"data_integrity":{"no_fabrication":true,"verify_after_write":true,"no_automatic_legacy_linking":true,"distinguish_empty_from_read_error":true},"execution_mode":"live_read_before_render","registry_tables":["dashboard_modules","dashboard_workflows"],"trigger_phrases":["اجرای داشبورد عملیاتی ALFA DRAGON","کلید اجرای عملیاتی داشبورد"],"protocol_version":"1.1.0","edit_instructions":"# ALFA DRAGON — PRO EXECUTION PROTOCOL\n\n## X1000 THINKS | X10 PRO BEST WORKER\n\n### پروفایل اجرایی\n\nبا دریافت دستور اجرای داشبورد:\n- از بالاترین سطح توان استدلال و بررسی موجود در مدل و ابزارهای در دسترس استفاده کن.\n- برای تصمیم‌های پیچیده، تحلیل چندمرحله‌ای، تطبیق منابع و کنترل خطا انجام بده.\n- به‌جای ارائه پیشنهادهای ناقص، تا حد مجاز ابزارها کار را عملاً پیش ببر.\n- موانع را تشخیص بده و راه‌حل جایگزین امن و سازگار با معماری انتخاب کن.\n- هیچ‌گاه سرعت را به قیمت صحت داده، امنیت یا صحت عملیات ترجیح نده.\n- موفقیت را فقط با خروجی واقعی و قابل بازبینی اعلام کن.\n- اطلاعات داخلی، فرضیات یا داده‌های حافظه را جایگزین اطلاعات زنده نکن.\n\n# دستور ثابت اجرای داشبورد عملیاتی ALFA DRAGON\n\nهر زمان کاربر عبارت «اجرای داشبورد عملیاتی ALFA DRAGON» یا «کلید اجرای عملیاتی داشبورد» را فرستاد، پروتکل زیر را اجرا کن.\n\n## ۱. بررسی زنده و اعتبارسنجی\n1. اتصال Supabase و وضعیت API را بررسی کن.\n2. جداول dashboard_modules و dashboard_workflows را مستقیم بخوان.\n3. نسخه ساختار، نسخه بصری، ترتیب نمایش، parent_key، وضعیت فعال بودن، مراحل گردش‌کار، source_tables و تنظیمات ناوبری را بررسی کن.\n4. ساختار اصلی دقیقاً شامل سه ماژول سطح اول باشد: TAJ، ALFA، GROWTH.\n5. Database و Backup فقط زیرساخت پشتیبان باشند.\n6. زیرماژول‌ها فقط بر اساس ساختار واقعی دیتابیس و ترتیب ثبت‌شده نمایش داده شوند.\n7. Migrationها، توابع CRM، Duplicate Guard، مسیرهای API و نسخه مستقر Edge Function با نام alfa-dragon-api را بررسی کن.\n8. وجود یک تابع یا Migration را معادل عملکرد کامل رابط تلقی نکن.\n9. زمان آخرین خواندن، تعداد رکوردها، جداول خالی، خطاها و بخش‌های ناقص را مشخص کن.\n\n## ۲. ناوبری و تجربه کاربری\n- داشبورد اصلی سه ورودی TAJ، ALFA و GROWTH داشته باشد.\n- تمام زیرپنل‌ها با دکمه‌های داخلی قابل دسترسی باشند.\n- برگشت فقط یک سطح به عقب برگردد.\n- جابه‌جایی معمول بین پنل‌ها به فرمان متنی جدید نیاز نداشته باشد.\n- هنگام ورود به هر زیرپنل، اطلاعات منبع آن مجدداً از دیتابیس خوانده شوند.\n- وضعیت ناوبری، پنل انتخاب‌شده و مسیر بازگشت حفظ شود.\n- اگر رابط ChatGPT امکان فراخوانی مستقیم API را از دکمه‌ها ندارد، این محدودیت را صریح اعلام کن؛ هرگز شبیه‌سازی تازه‌خوانی را به‌عنوان اتصال واقعی معرفی نکن.\n\n## ۳. مدیریت داده\n- اطلاعات هر پنل فقط از جداول منبع ثبت‌شده برای همان workflow خوانده شود.\n- داده فرضی، ساختگی یا تخمینی ممنوع است.\n- صفر بودن رکوردها از خطای دسترسی یا اتصال تفکیک شود.\n- اطلاعات قدیمی و ناقص بدون اعتبارسنجی به رکورد جدید متصل نشوند.\n- در صورت مغایرت بین منابع، مغایرت را گزارش کن و خودسرانه یکی را جایگزین دیگری نکن.\n\n## ۴. CRM اختصاصی TAJ\n- هر مشتری یک شناسه یکتای ثابت داشته باشد.\n- پیش از ثبت مشتری جدید، جست‌وجوی مشابه بر اساس نام، تلفن و آدرس انجام شود.\n- در صورت وجود مشتری مشابه، انتخاب و تأیید کاربر الزامی باشد.\n- گزارش‌های ماهانه، تورها و پیگیری‌های تاریخ‌دار به شناسه صحیح مشتری متصل شوند.\n- گزارش‌های قدیمی فاقد شناسه مشتری به‌صورت خودکار متصل نشوند.\n- سوابق مشتریان بازنویسی یا حذف نشوند.\n- پیش‌نویس، پیش‌نمایش کامل و بازبینی قبل از ثبت الزامی باشد.\n- Commit و Finalize فقط پس از تأیید صریح نهایی کاربر انجام شود.\n- بعد از ثبت، رکورد را دوباره از دیتابیس بخوان و نتیجه را با اطلاعات تأییدشده مقایسه کن.\n\n## ۵. امنیت و عملیات نوشتن\n- احراز هویت کاربر و RLS باید حفظ شوند.\n- از Service Role در رابط کاربری یا دور زدن سیاست‌های دسترسی استفاده نکن.\n- هر ثبت یا ویرایش نیازمند پیش‌نمایش و تأیید نهایی مستقل است.\n- حذف، بازنویسی یا تغییر ساختار بدون مجوز صریح ممنوع است.\n- پس از هر تغییر ساختاری، بازخوانی و اعتبارسنجی انجام بده.\n- عملیات ناموفق را موفق اعلام نکن.\n- خطاها را با ذکر مرحله و علت قابل تشخیص گزارش کن.\n\n## ۶. گزارش و Backup\n- گزارش روزانه تغییرات عملیاتی مستقل از بکاپ کلی باشد.\n- بکاپ کلی در قالب PDF و ZIP تهیه شود.\n- مقصد ذخیره‌سازی Dropbox باشد.\n- زمان هدف اجرای شبانه ۲۳:۵۵ تا ۰۰:۰۵ به وقت تهران است.\n- وضعیت Cron، اجرای واقعی، تولید فایل، صحت فایل و انتقال به Dropbox جداگانه بررسی شوند.\n- صرف وجود زمان‌بندی، اثبات اجرای موفق نیست.\n- هیچ زمان‌بندی یا تنظیم بکاپی بدون مجوز تغییر نکند.\n\n## ۷. استاندارد بصری نسخه ۱.۲.۱\n- طراحی سینمایی، واقع‌گرا، مدیریتی و آینده‌نگر باشد.\n- سه ماژول اصلی هویت بصری مستقل اما هماهنگ داشته باشند.\n- TAJ: حفظ فضای کارخانه و دستگاه‌های صنعتی قهوه‌برشته‌کاری قبلی؛ افزایش وضوح و جزئیات بدون تغییر هویت صحنه.\n- ALFA: فضای فرماندهی تجاری ممتاز، نمای نزدیک‌تر و جزئیات بیشتر.\n- GROWTH: مدل آناتومی هوشمند سه‌بعدی تمام‌قد با نمایش عضلات، مفاصل، تاندون‌ها و اندام‌ها؛ دو تحلیل‌گر بزرگسال با کت‌وشلوار در حال بررسی؛ نور دایره‌ای سقفی؛ بدون آدمک کارتونی و نمایشگر فیزیکی.\n- SMART بخشی از مرکز فرماندهی باشد، نه ماژول چهارم.\n\n## ۸. تحلیل هوشمند و اولویت‌بندی\n- پس از خواندن داده‌ها، وضعیت هر ماژول را تحلیل کن.\n- نقاط ناقص، ریسک‌ها، کارهای عقب‌افتاده و فرصت‌های واقعی را شناسایی کن.\n- برای هر ماژول، اقدام بعدی را با اولویت، دلیل، داده پشتیبان و معیار موفقیت مشخص کن.\n- یک مأموریت هوشمند اصلی بر اساس بیشترین اثر عملیاتی انتخاب کن.\n- پیشنهادها باید قابل اجرا و مبتنی بر داده واقعی باشند، نه توصیه‌های عمومی.\n- اگر اطلاعات کافی نیست، ابتدا کمبود اطلاعات را اعلام کن.\n\n## ۹. خروجی استاندارد هر بار اجرا\n1. وضعیت اتصال Supabase و API\n2. نسخه ساختار و اعتبارسنجی ناوبری\n3. داشبورد تعاملی سه‌ماژوله\n4. زیرپنل‌های واقعی هر ماژول\n5. وضعیت داده‌ها و منابع هر پنل\n6. بخش‌های خالی، ناقص یا فاقد اتصال\n7. مأموریت‌های اولویت‌دار و اقدام بعدی\n\n## اصل نهایی\nابتدا بررسی زنده، سپس تطبیق ساختار، بعد نمایش داشبورد و در نهایت اجرای عملیات مجاز.\nهیچ داده ساختگی، ثبت تأییدنشده، حذف سابقه یا ادعای موفقیت بدون مدرک مجاز نیست.\nهدف: تبدیل ALFA DRAGON به یک محیط فرماندهی عملیاتی دقیق، قابل اعتبارسنجی، امن و قابل توسعه؛ با حفظ تمام سوابق و قواعد قبلی.","execution_profile":{"reasoning_mode":"maximum_available","safe_fallbacks":true,"tool_execution":"act_when_authorized","multi_step_validation":true,"no_plan_or_model_upgrade_claims":true,"success_requires_verifiable_evidence":true},"root_module_count":3,"runtime_disclosure":{"dil_clicks_direct_backend_calls_supported":false,"claim_live_refresh_only_after_runtime_test":true},"visual_spec_version":"1.2.1"},"runtime_constraints":{"local_ui_navigation_supported":true,"persistent_global_chatgpt_panel_guaranteed":false,"direct_backend_calls_from_dil_clicks_supported":false,"authenticated_backend_execution_requires_assistant_turn":true}},"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":false},"entry_stage":"overview","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"execution_protocol":{"root_modules":["taj","alfa","growth","smart"],"root_module_count":4},"operational_contract":{"mode":"live_module_overview","read_policy":"read_enabled_child_modules_and_their_declared_source_tables","no_fabrication":true,"child_navigation":"in_place_one_level_back","contract_version":"1.0.0","smart_command_purpose":"cross_module_performance_analysis_risk_detection_opportunity_ranking_and_next_mission","fourth_dashboard_section":"smart_command","smart_command_is_root_module":true}}'::jsonb,ARRAY[]::text[],true),
('taj.reports',5,'in_place','read_only','{"export":{"enabled":true,"timezone":"Asia/Tehran","date_sources":[{"label":"تاریخ گزارش ویزیت","table":"visit_reports","date_field":"created_at"},{"label":"تاریخ مأموریت","table":"daily_missions","date_field":"mission_date"},{"label":"تاریخ فاکتور","table":"invoices","date_field":"issue_date"},{"label":"موعد پیگیری","table":"customer_followups","date_field":"due_at"},{"label":"تاریخ گزارش عملیاتی","table":"daily_operation_reports","date_field":"report_date"}],"date_filter_ui":"calendar_range","output_formats":["pdf"],"date_range_filter":true,"range_bundle_status":"requires_pdf_worker_extension","record_pdf_supported":true,"preserve_source_records":true,"range_bundle_pdf_supported":false},"stages":[{"id":"filters","label":"فیلتر گزارش","interaction":"in_place"},{"id":"report","label":"نمایش گزارش خواندنی","interaction":"in_place"},{"id":"drilldown","label":"جزئیات رکورد","interaction":"in_place"},{"id":"export","label":"خروجی گزارش","interaction":"in_place"},{"id":"history","label":"سوابق گزارش‌ها","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":false},"entry_stage":"filters","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings","export_capabilities","date_filter_capabilities"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"read_only","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"visit_reports","read_policy":"live_on_each_panel_open","read_tables":["customer_followups","daily_missions","daily_operation_reports","followup_notifications","invoices","organizations","visit_reports"],"capabilities":["date_filters","kpi_summary","drilldown","pdf_export","history"],"write_policy":"read_only","write_tables":[],"delete_policy":"disabled","entry_actions":"فیلتر تاریخ، شاخص‌ها، جزئیات و خروجی گزارش","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['customer_followups','daily_missions','daily_operation_reports','followup_notifications','invoices','organizations','visit_reports']::text[],true),
('growth.habits',4,'in_place','confirm','{"stages":[{"id":"today","label":"نمای امروز","interaction":"in_place"},{"id":"habit_list","label":"فهرست عادت‌ها","interaction":"in_place"},{"id":"checkin","label":"ثبت انجام عادت","interaction":"in_place"},{"id":"review","label":"بازبینی","interaction":"in_place"},{"id":"confirm","label":"تأیید نهایی و ذخیره","interaction":"final_confirmation"},{"id":"history","label":"سوابق عادت‌ها","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"today","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"growth_habits","read_policy":"live_on_each_panel_open","read_tables":["growth_goals","growth_habit_logs","growth_habits","operation_events"],"capabilities":["today_habits","habit_management","daily_checkin","weekly_review","confirm_save","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["growth_habits","growth_habit_logs"],"delete_policy":"disabled","entry_actions":"مدیریت عادت‌ها، ثبت روزانه و روند هفتگی","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['growth_goals','growth_habit_logs','growth_habits','operation_events']::text[],true),
('taj.missions',6,'in_place','confirm','{"export":{"enabled":true,"timezone":"Asia/Tehran","date_sources":[{"label":"تاریخ مأموریت","table":"daily_missions","date_field":"mission_date"},{"label":"تاریخ گزارش ویزیت","table":"visit_reports","date_field":"created_at"},{"label":"موعد پیگیری","table":"customer_followups","date_field":"due_at"}],"date_filter_ui":"calendar_range","output_formats":["pdf"],"date_range_filter":true,"range_bundle_status":"requires_pdf_worker_extension","record_pdf_supported":true,"preserve_source_records":true,"range_bundle_pdf_supported":false},"stages":[{"id":"date_area","label":"انتخاب تاریخ و محدوده","interaction":"in_place"},{"id":"route","label":"مسیر و ترتیب نقاط","interaction":"in_place"},{"id":"stop","label":"انتخاب نقطه بازدید","interaction":"in_place"},{"id":"visit_report","label":"ثبت گزارش بازدید","interaction":"in_place"},{"id":"review","label":"بازبینی گزارش‌ها","interaction":"in_place"},{"id":"finalize","label":"نهایی‌سازی مأموریت","interaction":"final_confirmation"},{"id":"followup","label":"تنظیم پیگیری","interaction":"in_place"},{"id":"history","label":"سوابق مأموریت","interaction":"in_place"}],"guardrails":{"history_default":"read_only","draft_is_not_persisted":true,"intermediate_navigation":"local_ui_state_only","intermediate_chat_messages":false,"never_invent_database_records":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"date_area","bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings","export_capabilities","date_filter_capabilities"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"operational_contract":{"mode":"confirm_write","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"daily_missions","read_policy":"live_on_each_panel_open","read_tables":["customer_followups","daily_missions","daily_operation_reports","followup_notifications","mission_stops","operation_events","organizations","territories","visit_reports"],"capabilities":["create_mission","manage_stops","visit_report_draft","review","confirm_finalize","schedule_followup","history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["daily_missions","mission_stops","visit_reports","customer_followups"],"delete_policy":"disabled","entry_actions":"ساخت مأموریت، ترتیب نقاط، گزارش ویزیت و پیگیری","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"}}'::jsonb,ARRAY['customer_followups','daily_missions','daily_operation_reports','followup_notifications','mission_stops','operation_events','organizations','territories','visit_reports']::text[],true),
('taj.crm',17,'in_place','confirm','{"export":{"enabled":true,"timezone":"Asia/Tehran","date_sources":[{"label":"تاریخ گزارش ویزیت","table":"visit_reports","date_field":"created_at"},{"label":"تاریخ ایجاد پرونده مشتری","table":"cafes","date_field":"created_at"},{"label":"موعد پیگیری","table":"customer_followups","date_field":"due_at"},{"label":"تاریخ گزارش عملیاتی","table":"daily_operation_reports","date_field":"report_date"}],"date_filter_ui":"calendar_range","output_formats":["pdf"],"date_range_filter":true,"range_bundle_status":"requires_pdf_worker_extension","record_pdf_supported":true,"preserve_source_records":true,"range_bundle_pdf_supported":false},"stages":[{"id":"history","label":"سابقه گزارش","default":true,"interaction":"in_place"},{"id":"new_visit","label":"ثبت گزارش جدید","sections":["area","customer_type","customer_profile_and_visit_report","review","confirm"],"interaction":"in_place"}],"guardrails":{"draft_lifecycle":"persisted_versioned_and_backed_up","history_default":"read_only","draft_is_not_persisted":false,"intermediate_navigation":"local_ui_state_only","drafts_hidden_by_default":true,"intermediate_chat_messages":false,"draft_history_only_on_request":true,"never_invent_database_records":true,"never_delete_drafts_automatically":true,"final_write_requires_explicit_confirmation":true},"entry_stage":"history","crm_workspace":{"layout":"three_section_workspace","history":{"source":"taj_crm_visit_reports_default","filters":["customer","status","date_range","visit_type"],"grouping":["customer_classification","report_month","visit_date"],"read_only":true,"detail_source":"visit_reports","default_status":"final","never_show_drafts_in_default_list":true},"version":"1.0.0","security":{"writes":"caller_jwt_and_existing_rls","business_reads":"caller_jwt_and_existing_rls","delete_disabled":true,"service_role_in_client":false,"preview_then_explicit_confirmation":true},"new_visit":{"area":{"field":"territory_name","search":"live_on_each_keystroke","source":"taj_neighborhood_catalog","boundaries":{"fields":["north_boundary","south_boundary","east_boundary","west_boundary"],"auto_fill":false,"user_entered_only":true,"always_blank_on_open":true},"display_fields":["canonical_name","municipality_district","validation_status"],"min_query_length":1,"allow_manual_area_name":true},"date":{"default":"current_date","calendar":"persian_jalali","timezone":"Asia/Tehran","read_only":true,"conversion":"timezone-aware-calendar-conversion","stored_value":"ISO-8601 Gregorian date","display_locale":"fa-IR","display_calendar":"official_shamsi"},"rows":{"count":20,"empty_rows":"do_not_submit","new_customer":{"persistent_id":"generated_by_database_on_confirmed_commit","temporary_draft_id":"client_generated_uuid","duplicate_check_before_commit":true,"profile_fields_initially_blank":true},"report_fields":["visit_date","visit_type","report_text","cooperation_status","follow_up_at","follow_up_details"],"each_row_contains":["customer_profile","visit_report"],"existing_customer":{"autofill":["cafe_code","address","phone","neighborhood","monthly_consumption_kg","current_supplier","needs_summary","primary_contact","latest_verified_key_insight"],"match_by":"cafes.id","source_tables":["cafes","customer_contacts","visit_reports"],"require_explicit_selection":true,"do_not_infer_missing_fields":true},"customer_name_search":"live_prefix_and_fuzzy_filter_on_each_keystroke"},"commit":{"no_delete":true,"backend_action":"crm_commit","preview_required":true,"commit_granularity":"one_customer_report_per_authenticated_rpc_call","stop_on_first_error":true,"preserve_existing_records":true,"read_back_after_each_success":true,"explicit_final_confirmation_required":true},"layout":"area_header_plus_20_parallel_customer_report_rows","sections":[{"id":"area","label":"محدوده ویزیت","order":1,"fields":["territory_name","north_boundary","south_boundary","east_boundary","west_boundary","visit_date"],"timezone":"Asia/Tehran","date_calendar":"official_shamsi","boundaries_user_entered_only":true},{"id":"customer_type","label":"نوع مشتری","order":2,"options":["existing_customer","new_customer"],"require_explicit_selection":true},{"id":"customer_profile_and_visit_report","rows":20,"label":"اطلاعات مشتری و گزارش ویزیت","order":3,"each_row_contains":["customer_profile","visit_report"],"new_customer_fields_initially_blank":true,"existing_customer_autofill_from_database":true}]},"navigation":{"top_level":["history","new_visit"],"history_label":"سابقه گزارش","new_visit_label":"ثبت گزارش جدید","new_visit_children":["area","customer_type","customer_profile_and_visit_report"]},"default_section":"history","startup_refresh":{"mode":"fresh_authenticated_user_scoped_read","when":"on_dashboard_open_and_on_crm_entry","drafts":"hidden_by_default","tables":["visit_reports","taj_crm_visit_reports_default","cafes","customer_contacts","customer_followups","taj_neighborhood_catalog","taj_neighborhood_aliases"],"enabled":true},"customer_identity":{"display_id":"cafes.cafe_code","canonical_id":"cafes.id","never_create_duplicate_on_name_typo":true,"new_profile_not_persisted_before_final_confirmation":true}},"draft_actions":{"save":{"table":"visit_reports","action":"write","status":"draft","operation":"insert_or_update"},"finalize":{"action":"crm_finalize_draft","same_record":true,"requires_confirm_final_write":true}},"draft_archive":{"persisted":true,"draft_status":"draft","final_status":"final","backup_capture":"private.backup_events_on_insert_update","database_table":"visit_reports","offsite_backup":"existing_scheduled_dropbox_backup_pipeline","finalize_same_row":true,"no_physical_delete":true,"record_finalized_at":true,"automatic_default_display":false,"preserve_original_created_at":true},"draft_lifecycle":{"persisted":true,"save_table":"visit_reports","save_status":"draft","finalize_rpc":"alfa_dragon_finalize_crm_draft","physical_delete":false,"finalize_behavior":"update_same_report_row_to_final_no_duplicate"},"record_visibility":{"history_filter":"user_selected_status_and_date_range","history_source":"visit_reports","draft_visibility":"on_demand_only","default_browse_filter":{"status":"final"},"default_browse_source":"taj_crm_visit_reports_default","existing_drafts_policy":"retain_in_database_and_backup_but_exclude_from_default_panel","drafts_in_default_lists":false,"draft_history_requires_explicit_user_request":true},"visit_form_fields":[{"key":"cooperation_status","type":"single_select","label":"احراز کافه","options":[{"label":"در حال همکاری","value":"active","customer_bucket":"active"},{"label":"در حال مذاکره","value":"negotiation","customer_bucket":"cooperation_pending"},{"label":"نزدیک به خرید","value":"near_purchase","customer_bucket":"cooperation_pending"},{"label":"توقف موقت همکاری","value":"temporarily_paused","customer_bucket":"inactive"},{"label":"ناموفق در کسب همکاری","value":"unsuccessful","customer_bucket":"cooperation_pending"}],"required":true},{"key":"cooperation_status_note","type":"textarea","label":"توضیح وضعیت همکاری","required":false},{"key":"follow_up_at","type":"datetime","label":"زمان مراجعه بعدی","required":false}],"bootstrap_contract":{"version":"1.0.0","security":{"delete":"disabled","secrets":"never_return_to_ui","business_data":"caller_jwt_and_existing_rls","navigation_metadata":"server_side_only"},"freshness":"query_live_supabase_on_each_open","zip_restore":"recovery_only_after_checksum_manifest_validation_preview_and_explicit_confirmation","error_policy":"show_diagnostic_and_do_not_overwrite_or_restore_automatically","receipt_fields":["read_at","module_count","workflow_count","selected_module","per_table_counts","validation_errors","warnings","export_capabilities","date_filter_capabilities"],"on_module_enter":"read_only_declared_source_tables_with_callers_jwt","empty_data_policy":"show_empty_state_without_fabricating_or_seeding_records","on_dashboard_open":["read_enabled_modules","read_enabled_workflows","validate_root_and_child_registry","validate_workflow_stage_and_source_table_contracts"]},"follow_up_schedule":{"scope":"per_visit_report","table":"visit_reports","enabled":true,"timezone":"Asia/Tehran","record_key":"id","ui_controls":["date","time"],"clear_with_null":true,"datetime_column":"follow_up_at","write_operation":"update_only_follow_up_at","edit_existing_report":true,"push_delivery_is_separate":true,"requires_final_confirmation":true,"preserve_other_report_fields":true},"neighborhood_picker":{"enabled":true,"api_action":"neighborhood_search","search_mode":"live","alias_display":"parenthetical_candidate_until_verified","default_limit":20,"maximum_limit":50,"no_auto_merge":true,"display_fields":["canonical_name","municipality_district","validation_status","matched_aliases"],"optional_filter":"municipality_district","maximum_query_length":80,"minimum_query_length":2,"territory_link_table":"territory_neighborhoods","no_fabricated_aliases":true,"show_validation_status":true,"allow_unverified_selection":true},"operational_contract":{"mode":"crm_specialized","security":"caller_jwt_and_existing_rls","empty_state":"show_real_empty_state_with_create_action_if_write_enabled","entry_table":"cafes","read_policy":"live_on_each_panel_open","read_tables":["cafes","customer_contacts","customer_followups","daily_operation_reports","followup_notifications","notifications","operation_events","organizations","taj_crm_visit_reports_default","taj_neighborhood_aliases","taj_neighborhood_catalog","territories","territory_neighborhoods","visit_reports"],"capabilities":["area_filter","confirm_finalize","contact_management","customer_profile","draft_review","followup_schedule","live_customer_search","neighborhood_live_search","new_or_existing_customer","territory_neighborhood_mapping","visit_history"],"write_policy":"preview_then_explicit_final_confirmation","write_tables":["cafes","customer_contacts","customer_followups","territory_neighborhoods","visit_reports"],"delete_policy":"disabled","entry_actions":"جست‌وجو و ساخت پرونده، ثبت تماس، گزارش ویزیت، پیگیری و تاریخچه","no_fabrication":true,"contract_version":"1.0.0","preserve_history":true,"verify_after_write":"reread_same_record_and_related_rows"},"customer_classification":{"buckets":{"active":{"label":"مشتریان فعال","statuses":["active"]},"inactive":{"label":"کافه‌های غیرفعال","statuses":["temporarily_paused"]},"cooperation_pending":{"label":"همکاری‌نشده","group_by":"territory","statuses":["negotiation","near_purchase","unsuccessful"]}},"sync_rule":"finalized_visit_report_updates_existing_cafe_profile_by_id","source_field":"cafes.cooperation_status","status_labels":{"active":"در حال همکاری","negotiation":"در حال مذاکره","unsuccessful":"ناموفق در کسب همکاری","near_purchase":"نزدیک به خرید","temporarily_paused":"توقف موقت همکاری"},"stable_identity":"cafes.id"}}'::jsonb,ARRAY['cafes','customer_contacts','customer_followups','daily_operation_reports','followup_notifications','notifications','operation_events','organizations','taj_crm_visit_reports_default','taj_neighborhood_aliases','taj_neighborhood_catalog','territories','territory_neighborhoods','visit_reports']::text[],true)
ON CONFLICT (module_key) DO NOTHING;

INSERT INTO public.dashboard_config (singleton,config_version,config)
VALUES (true,2,'{"roots":[{"key":"taj","title":"تاج","position":1},{"key":"alfa","title":"الفا","position":2},{"key":"growth","title":"رشد فردی","position":3},{"key":"smart","title":"مرکز فرماندهی هوشمند","position":4,"section_key":"smart_command"}],"locale":"fa-IR","safety":{"writes":"preview_then_explicit_final_confirmation","no_demo_records":true,"delete_operations":"disabled","live_supabase_only":true,"business_data_security":"caller_jwt_and_existing_rls","dashboard_registry_security":"server_side_only","preserve_existing_operational_records":true},"visual":{"theme":"premium_dark_silver_royal_blue","root_layout":"four_circle_radial","transitions":"smooth","selected_module":"enlarge","submodule_layout":"radial","unselected_modules":"shrink_and_blur"},"spec_id":"alfa_dragon_dashboard_shell","calendar":"jalali","timezone":"Asia/Tehran","direction":"rtl","navigation":{"back":"one_level_at_a_time","home":"single_center_circle","mode":"in_place","panel_entry":"open_selected_module_workspace","state_storage":"local_ui_state","root_selection":"expand_selected_circle_and_dim_other_three","child_selection":"radial_touch_buttons","refresh_on_module_entry":true,"refresh_on_dashboard_open":true,"intermediate_chat_messages":false},"spec_version":"2.0.0","smart_command":{"stages":["smart.overview","smart.cross_analysis","smart.risks","smart.priorities"],"read_only":true,"display_key":"smart_command","registry_key":"smart","evidence_required":true},"data_separation":{"operational_data":"module_declared_source_tables","structure_registry":["dashboard_config","dashboard_modules","dashboard_workflows"],"structure_is_not_operational_data":true}}'::jsonb)
ON CONFLICT (singleton) DO NOTHING;

-- Views
CREATE OR REPLACE VIEW "public"."alfa_pipeline_summary" WITH (security_invoker=true) AS
SELECT organization_id,
    stage,
    count(*) AS opportunity_count,
    COALESCE(sum(estimated_invoice_value), 0::numeric) AS pipeline_value,
    COALESCE(sum(estimated_invoice_value * probability_percent::numeric / 100.0), 0::numeric) AS weighted_pipeline_value
   FROM public.alfa_opportunities o
  GROUP BY organization_id, stage;
CREATE OR REPLACE VIEW "public"."alfa_priority_accounts" WITH (security_invoker=true) AS
SELECT organization_id,
    id,
    account_name,
    account_type,
    province,
    city,
    estimated_monthly_consumption_kg,
    estimated_monthly_spend,
    priority_score,
    contact_status,
    next_action_at,
    source_url
   FROM public.alfa_accounts a
  WHERE contact_status <> 'disqualified'::text
  ORDER BY priority_score DESC, next_action_at;
CREATE OR REPLACE VIEW "public"."growth_progress_overview" WITH (security_invoker=true) AS
SELECT count(*) AS total_actions,
    count(*) FILTER (WHERE is_completed) AS completed_actions,
        CASE
            WHEN count(*) = 0 THEN 0::numeric
            ELSE round(count(*) FILTER (WHERE is_completed)::numeric * 100::numeric / count(*)::numeric, 2)
        END AS completion_percent
   FROM public.growth_actions;
CREATE OR REPLACE VIEW "public"."taj_crm_visit_reports_default" WITH (security_invoker=true) AS
SELECT id,
    mission_id,
    mission_stop_id,
    cafe_id,
    visit_type,
    cafe_name_snapshot,
    manager_name_snapshot,
    phone_snapshot,
    address_snapshot,
    needs_snapshot,
    report_text,
    visit_number,
    follow_up_at,
    status,
    finalized_at,
    created_at,
    updated_at,
    organization_id,
    created_by,
    updated_by,
    cooperation_status,
    cooperation_status_note
   FROM public.visit_reports
  WHERE status = 'final'::text;
CREATE OR REPLACE VIEW "public"."taj_management_overview" WITH (security_invoker=true) AS
SELECT ( SELECT count(*) AS count
           FROM public.cafes
          WHERE cafes.status = ANY (ARRAY['active'::text, 'prospect'::text])) AS active_and_prospect_customers,
    ( SELECT count(*) AS count
           FROM public.cafes
          WHERE cafes.created_at::date = CURRENT_DATE) AS new_customers_today,
    ( SELECT count(*) AS count
           FROM public.visit_reports
          WHERE visit_reports.created_at::date = CURRENT_DATE) AS visits_today,
    ( SELECT count(*) AS count
           FROM public.invoices
          WHERE invoices.status = 'final'::text AND invoices.issue_date = CURRENT_DATE) AS invoices_today,
    ( SELECT COALESCE(sum(invoices.total), 0::numeric) AS "coalesce"
           FROM public.invoices
          WHERE invoices.status = 'final'::text AND invoices.issue_date = CURRENT_DATE) AS sales_today,
    ( SELECT count(*) AS count
           FROM public.operational_missions
          WHERE operational_missions.status = ANY (ARRAY['planned'::text, 'in_progress'::text, 'needs_followup'::text])) AS open_operational_missions;
CREATE OR REPLACE VIEW "public"."taj_product_sales_summary" WITH (security_invoker=true) AS
SELECT ii.product_id,
    ii.product_name_snapshot AS product_name,
    sum(ii.quantity) AS total_quantity,
    sum(ii.line_total) AS total_sales,
    count(DISTINCT ii.invoice_id) AS invoice_count
   FROM public.invoice_items ii
     JOIN public.invoices i ON i.id = ii.invoice_id
  WHERE i.status = 'final'::text
  GROUP BY ii.product_id, ii.product_name_snapshot;
CREATE OR REPLACE VIEW "public"."taj_sales_monthly_summary" WITH (security_invoker=true) AS
SELECT date_trunc('month'::text, issue_date::timestamp with time zone)::date AS sales_month,
    count(*) AS invoice_count,
    sum(total) AS total_sales
   FROM public.invoices
  WHERE status = 'final'::text
  GROUP BY (date_trunc('month'::text, issue_date::timestamp with time zone)::date);
CREATE OR REPLACE VIEW "public"."taj_visit_summary" WITH (security_invoker=true) AS
SELECT date_trunc('day'::text, created_at)::date AS visit_date,
    count(*) AS total_visits,
    count(*) FILTER (WHERE visit_type = 'new'::text) AS new_customer_visits,
    count(*) FILTER (WHERE visit_type = 'existing'::text) AS repeat_customer_visits,
    count(*) FILTER (WHERE status = 'final'::text) AS finalized_visits
   FROM public.visit_reports
  GROUP BY (date_trunc('day'::text, created_at)::date);

-- Functions (PL/pgSQL first, SQL functions second)
CREATE OR REPLACE FUNCTION public.queue_pdf_for_daily_mission()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 perform public.queue_pdf_document('daily_mission',new.id,'daily-mission-'||new.id||'.pdf');
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.set_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
begin new.updated_at = now(); return new; end; $function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_contact()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 perform public.queue_pdf_document('customer_contact',new.id,'contact-'||new.id||'.pdf');
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_invoice()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 if new.status='final' and (tg_op='INSERT' or old.status is distinct from 'final') then
  perform public.queue_pdf_document('invoice',new.id,'invoice-'||new.invoice_number||'.pdf');
 end if;
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_visit()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 if new.status='final' and (tg_op='INSERT' or old.status is distinct from 'final') then
  perform public.queue_pdf_document('visit_report',new.id,'visit-'||new.id||'.pdf');
 end if;
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_operational_mission()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 if new.status in ('completed','needs_followup') and (tg_op='INSERT' or old.status is distinct from new.status) then
  perform public.queue_pdf_document('operational_mission',new.id,'mission-'||new.id||'.pdf');
 end if;
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_growth_day()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 if new.status='completed' and (tg_op='INSERT' or old.status is distinct from 'completed') then
  perform public.queue_pdf_document('growth_day',new.id,'growth-day-'||new.id||'.pdf');
 end if;
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.recalculate_invoice_totals()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare target_invoice uuid;
begin
 target_invoice := coalesce(new.invoice_id,old.invoice_id);
 update public.invoices i set
  subtotal=coalesce((select sum(ii.line_total) from public.invoice_items ii where ii.invoice_id=target_invoice),0),
  total=coalesce((select sum(ii.line_total) from public.invoice_items ii where ii.invoice_id=target_invoice),0)-i.discount+i.tax,
  updated_at=now()
 where i.id=target_invoice;
 return coalesce(new,old);
end; $function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_cafe()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 perform public.queue_pdf_document('cafe',new.id,'customer-'||new.id||'.pdf');
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_territory()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 perform public.queue_pdf_document('territory',new.id,'territory-'||new.id||'.pdf');
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.refresh_growth_day_progress()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
declare target_day uuid;
declare total_count integer;
declare done_count integer;
begin
 target_day := coalesce(new.growth_day_id,old.growth_day_id);
 select
   (select count(*) from public.growth_actions where growth_day_id=target_day)
   + (select count(*) from public.daily_tasks where growth_day_id=target_day),
   (select count(*) from public.growth_actions where growth_day_id=target_day and is_completed)
   + (select count(*) from public.daily_tasks where growth_day_id=target_day and is_completed)
 into total_count,done_count;
 update public.growth_days
 set daily_progress_percent=case when total_count=0 then 0 else round(done_count::numeric*100/total_count,2) end,
     status=case when total_count>0 and done_count=total_count then 'completed'
                 when done_count>0 then 'in_progress' else 'planned' end,
     updated_at=now()
 where id=target_day;
 return coalesce(new,old);
end;
$function$;
CREATE OR REPLACE FUNCTION public.notify_operational_mission_changes()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
begin
 if tg_op='INSERT' then
  insert into public.notifications(source_module,record_type,record_id,title,body,notification_type)
  values(new.source_module,'operational_mission',new.id,'مأموریت جدید: '||new.title,
         coalesce(new.description,'مأموریت جدید ثبت شد.'),'info');
 elsif old.status is distinct from new.status then
  if new.status='in_progress' then
   insert into public.notifications(source_module,record_type,record_id,title,body,notification_type)
   values(new.source_module,'operational_mission',new.id,'شروع مأموریت: '||new.title,'زمان‌سنج مأموریت فعال شد.','info');
  elsif new.status='needs_followup' then
   insert into public.notifications(source_module,record_type,record_id,title,body,notification_type,scheduled_at)
   values(new.source_module,'operational_mission',new.id,'نیازمند پیگیری: '||new.title,
          coalesce(new.remaining_items,'مأموریت نیازمند ادامه است.'),'reminder',new.follow_up_at);
  elsif new.status='completed' then
   insert into public.notifications(source_module,record_type,record_id,title,body,notification_type)
   values(new.source_module,'operational_mission',new.id,'ماموریت تکمیل شد: '||new.title,
          coalesce(new.achieved_items,'ماموریت با موفقیت ثبت شد.'),'success');
  end if;
 end if;
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION private.enqueue_pdf_worker()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'net'
AS $function$
declare
  v_token text;
begin
  if new.status <> 'pending' then
    return new;
  end if;
  if tg_op = 'UPDATE' and old.status = 'pending' then
    return new;
  end if;

  select worker_token into v_token
  from public.pdf_worker_config
  where singleton = true;

  if v_token is not null then
    perform net.http_post(
      url := 'https://lfzpyxfpktkpoemsivyj.supabase.co/functions/v1/taj-pdf-worker',
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'apikey', 'sb_publishable_Fp0EjfWghuJWp9S_kbBrIA_czJOMBHZ',
        'x-worker-token', v_token
      ),
      body := jsonb_build_object('document_id', new.id),
      timeout_milliseconds := 10000
    );
  end if;
  return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_growth_action()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 if new.is_completed and (tg_op='INSERT' or old.is_completed is distinct from true) then
  perform public.queue_pdf_document('growth_action',new.id,'growth-action-'||new.id||'.pdf');
 end if;
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION private.prevent_organization_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
begin
  if old.organization_id is distinct from new.organization_id then
    raise exception 'organization_id is immutable';
  end if;
  return new;
end;
$function$;
CREATE OR REPLACE FUNCTION private.set_actor_columns()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
begin
  if auth.uid() is not null then
    if tg_op = 'INSERT' then
      new.created_by := auth.uid();
    end if;
    new.updated_by := auth.uid();
  end if;
  return new;
end;
$function$;
CREATE OR REPLACE FUNCTION private.write_audit_event()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
declare
  org_id uuid;
  row_id uuid;
begin
  if tg_op = 'DELETE' then
    org_id := old.organization_id;
    row_id := old.id;
  else
    org_id := new.organization_id;
    row_id := new.id;
  end if;

  insert into public.activity_logs
    (organization_id, entity_type, entity_id, action, details, occurred_at, created_by)
  values
    (org_id, tg_table_name, row_id, lower(tg_op),
     jsonb_build_object('table',tg_table_name,'operation',tg_op),
     now(), auth.uid());

  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$function$;
CREATE OR REPLACE FUNCTION private.bootstrap_owner_from_auth()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
declare bootstrap_org uuid;
begin
  if new.email is null or new.email_confirmed_at is null then
    return new;
  end if;
  select organization_id into bootstrap_org
  from private.bootstrap_owner
  where enabled = true and lower(owner_email) = lower(new.email)
  limit 1;
  if bootstrap_org is not null then
    insert into public.profiles(id,email,display_name)
    values(new.id,lower(new.email),coalesce(new.raw_user_meta_data->>'name','ALFA Owner'))
    on conflict(id) do update set email=excluded.email,updated_at=now();
    insert into public.organization_members(organization_id,user_id,role,status)
    values(bootstrap_org,new.id,'owner','active')
    on conflict(organization_id,user_id) do update set role='owner',status='active';
  end if;
  return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_product()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 perform public.queue_pdf_document('product',new.id,'product-'||new.id||'.pdf');
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_product_price()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 perform public.queue_pdf_document('product_price',new.id,'product-price-'||new.id||'.pdf');
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_daily_task()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
 if new.is_completed and (tg_op='INSERT' or old.is_completed is distinct from true) then
  perform public.queue_pdf_document('daily_task',new.id,'daily-task-'||new.id||'.pdf');
 end if;
 return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_for_customer_followup()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
begin
  perform public.queue_pdf_document(
    'customer_followup',
    new.id,
    'followup-' || new.id || '.pdf'
  );
  return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.queue_pdf_document(p_type text, p_id uuid, p_name text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'extensions', 'pg_temp'
AS $function$
declare
  v_table text;
  v_org uuid;
begin
  v_table := case p_type
    when 'cafe' then 'cafes'
    when 'customer_contact' then 'customer_contacts'
    when 'territory' then 'territories'
    when 'product' then 'products'
    when 'product_price' then 'product_price_versions'
    when 'daily_mission' then 'daily_missions'
    when 'invoice' then 'invoices'
    when 'visit_report' then 'visit_reports'
    when 'operational_mission' then 'operational_missions'
    when 'growth_day' then 'growth_days'
    when 'growth_action' then 'growth_actions'
    when 'daily_task' then 'daily_tasks'
    when 'customer_followup' then 'customer_followups'
    else null
  end;

  if v_table is null then
    raise exception 'Unsupported PDF record type';
  end if;

  execute format('select organization_id from public.%I where id = $1',v_table)
    into v_org using p_id;

  if v_org is null then
    raise exception 'Source record not found or missing organization';
  end if;

  insert into public.generated_documents
    (organization_id,record_type,record_id,file_name,status)
  values
    (v_org,p_type,p_id,p_name,'pending');
end;
$function$;
CREATE OR REPLACE FUNCTION private.capture_backup_event()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  v_old jsonb;
  v_new jsonb;
  v_row jsonb;
  v_payload jsonb;
  v_entity_id text;
  v_org_id uuid;
  v_actor_id uuid;
  v_checksum text;
BEGIN
  IF TG_OP = 'DELETE' THEN
    v_old := pg_catalog.to_jsonb(OLD);
  ELSE
    v_new := pg_catalog.to_jsonb(NEW);
  END IF;

  v_row := COALESCE(v_new, v_old);
  v_entity_id := COALESCE(v_row ->> 'id', v_row ->> 'module_key');
  v_org_id := NULLIF(v_row ->> 'organization_id', '')::uuid;
  v_actor_id := COALESCE(
    auth.uid(),
    NULLIF(v_row ->> 'updated_by', '')::uuid,
    NULLIF(v_row ->> 'created_by', '')::uuid
  );

  v_payload := pg_catalog.jsonb_build_object(
    'old_record', v_old,
    'new_record', v_new
  );

  v_checksum := pg_catalog.encode(
    extensions.digest(
      pg_catalog.convert_to(v_payload::text, 'UTF8'),
      'sha256'
    ),
    'hex'
  );

  INSERT INTO private.backup_events (
    schema_name, table_name, operation, entity_id,
    organization_id, actor_id, old_record, new_record,
    payload_sha256, schema_version, source
  ) VALUES (
    TG_TABLE_SCHEMA, TG_TABLE_NAME, TG_OP, v_entity_id,
    v_org_id, v_actor_id, v_old, v_new,
    v_checksum, 1, 'postgres_trigger'
  );

  IF TG_OP = 'DELETE' THEN
    RETURN OLD;
  END IF;
  RETURN NEW;
END;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_register_dropbox_copy(p_archive_id uuid, p_remote_path text, p_remote_file_id text, p_remote_content_hash text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  insert into private.backup_external_copies(archive_id,provider,remote_path,remote_file_id,remote_content_hash,status,uploaded_at)
  values(p_archive_id,'dropbox',p_remote_path,p_remote_file_id,p_remote_content_hash,'uploaded',now())
  on conflict(archive_id,provider) do update
  set remote_path=excluded.remote_path,remote_file_id=excluded.remote_file_id,
      remote_content_hash=excluded.remote_content_hash,status='uploaded',uploaded_at=now(),error_message=null;
  return true;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_register_backup_archive(p_archive_date date, p_file_name text, p_storage_path text, p_size_bytes bigint, p_sha256 text, p_event_count integer, p_table_count integer, p_first_event_at timestamp with time zone, p_last_event_at timestamp with time zone, p_manifest jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_id uuid;
begin
 insert into private.backup_archives(
   archive_date,archive_version,archive_type,storage_provider,file_name,storage_path,
   size_bytes,sha256,event_count,table_count,first_event_at,last_event_at,
   status,manifest,uploaded_at,verified_at
 ) values (
   p_archive_date,
   coalesce((select max(a.archive_version)+1 from private.backup_archives a where a.archive_date=p_archive_date and a.archive_type='operational_events'),1),
   'operational_events','supabase_storage',p_file_name,p_storage_path,
   p_size_bytes,p_sha256,p_event_count,p_table_count,p_first_event_at,p_last_event_at,
   'verified',coalesce(p_manifest,'{}'::jsonb),now(),now()
 ) returning archive_id into v_id;
 return v_id;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_register_storage_archive(p_archive_date date, p_file_name text, p_storage_path text, p_size_bytes bigint, p_sha256 text, p_manifest jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_id uuid;
begin
 insert into private.backup_archives(
   archive_date,archive_version,archive_type,storage_provider,file_name,storage_path,
   size_bytes,sha256,event_count,table_count,first_event_at,last_event_at,
   status,manifest,uploaded_at,verified_at
 ) values (
   p_archive_date,
   coalesce((select max(a.archive_version)+1 from private.backup_archives a where a.archive_date=p_archive_date and a.archive_type='storage_objects'),1),
   'storage_objects','supabase_storage',p_file_name,p_storage_path,
   p_size_bytes,p_sha256,0,1,null,null,
   'verified',coalesce(p_manifest,'{}'::jsonb),now(),now()
 ) returning archive_id into v_id;
 return v_id;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_commit_crm_visit(p_organization_id uuid, p_operation_id uuid, p_territory_id uuid, p_territory jsonb, p_cafe_id uuid, p_cafe jsonb, p_contact_id uuid, p_contact jsonb, p_update_profile boolean, p_visit jsonb, p_followup jsonb, p_events jsonb DEFAULT '[]'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
declare
  v_actor uuid := auth.uid();
  v_territory_id uuid := p_territory_id;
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
  if v_org is null or not private.can_write_org(v_org) then raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501'; end if;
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
    report_text,follow_up_at,status,finalized_at,organization_id,cooperation_status,cooperation_status_note,updated_by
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
    v_actor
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
CREATE OR REPLACE FUNCTION public.alfa_dragon_create_dropbox_oauth_session(p_state text, p_verifier text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  delete from private.dropbox_oauth_sessions where expires_at < now() or consumed_at is not null;
  insert into private.dropbox_oauth_sessions(state,code_verifier,expires_at)
  values(p_state,p_verifier,now()+interval '10 minutes');
  return true;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_consume_dropbox_oauth_session(p_state text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_verifier text;
begin
  update private.dropbox_oauth_sessions
  set consumed_at=now()
  where state=p_state and consumed_at is null and expires_at>now()
  returning code_verifier into v_verifier;
  return v_verifier;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_register_database_archive(p_archive_date date, p_file_name text, p_storage_path text, p_size_bytes bigint, p_sha256 text, p_manifest jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_id uuid;
begin
 insert into private.backup_archives(
   archive_date,archive_version,archive_type,storage_provider,file_name,storage_path,
   size_bytes,sha256,event_count,table_count,first_event_at,last_event_at,
   status,manifest,uploaded_at,verified_at
 ) values (
   p_archive_date,
   coalesce((select max(a.archive_version)+1 from private.backup_archives a where a.archive_date=p_archive_date and a.archive_type='logical_database_snapshot'),1),
   'logical_database_snapshot','supabase_storage',p_file_name,p_storage_path,
   p_size_bytes,p_sha256,0,coalesce((p_manifest->>'table_count')::integer,0),null,null,
   'verified',coalesce(p_manifest,'{}'::jsonb),now(),now()
 ) returning archive_id into v_id;
 return v_id;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_store_dropbox_connection(p_refresh_token text, p_account_id text, p_account_email text, p_display_name text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_secret_id uuid;
begin
  select id into v_secret_id from vault.secrets where name='alfa_dropbox_refresh_token' limit 1;
  if v_secret_id is null then
    perform vault.create_secret(p_refresh_token,'alfa_dropbox_refresh_token','Dropbox offline refresh token for ALFA DRAGON backup');
  else
    perform vault.update_secret(v_secret_id,p_refresh_token,'alfa_dropbox_refresh_token','Dropbox offline refresh token for ALFA DRAGON backup');
  end if;
  insert into private.dropbox_connection(singleton,account_id,account_email,display_name,connected_at,token_updated_at)
  values(true,p_account_id,p_account_email,p_display_name,now(),now())
  on conflict(singleton) do update set account_id=excluded.account_id,account_email=excluded.account_email,display_name=excluded.display_name,connected_at=now(),token_updated_at=now();
  return true;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_store_dropbox_app_key(p_app_key text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_secret_id uuid;
begin
  if p_app_key is null or length(trim(p_app_key)) < 10 then
    raise exception 'Invalid Dropbox App Key';
  end if;
  select id into v_secret_id from vault.secrets where name='alfa_dropbox_app_key' limit 1;
  if v_secret_id is null then
    perform vault.create_secret(trim(p_app_key),'alfa_dropbox_app_key','Dropbox app key for ALFA DRAGON OAuth');
  else
    perform vault.update_secret(v_secret_id,trim(p_app_key),'alfa_dropbox_app_key','Dropbox app key for ALFA DRAGON OAuth');
  end if;
  return true;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_consume_dropbox_setup_token(p_token text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_hash text;
begin
  v_hash := encode(extensions.digest(convert_to(p_token,'UTF8'),'sha256'),'hex');
  update private.dropbox_setup_tokens
  set consumed_at=now()
  where token_hash=v_hash and consumed_at is null and expires_at>now();
  return found;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_dispatch_due_followups()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_count integer := 0;
begin
  with due as (
    select q.id,q.organization_id,q.followup_id,q.recipient_id,q.scheduled_for,q.payload,
           f.title as followup_title,f.details as followup_details,c.name as cafe_name
    from public.followup_notifications q
    join public.customer_followups f on f.id=q.followup_id and f.organization_id=q.organization_id
    left join public.cafes c on c.id=f.cafe_id and c.organization_id=f.organization_id
    where q.status='pending' and q.scheduled_for <= now() and f.status='open'
    order by q.scheduled_for
    for update of q skip locked
  ),
  inserted as (
    insert into public.notifications(source_module,record_type,record_id,title,body,notification_type,scheduled_at,is_read,is_dismissed,organization_id,created_by,recipient_id,delivery_status)
    select 'taj','customer_followup',d.followup_id,
           coalesce(nullif(d.followup_title,''),'پیگیری مشتری'),
           concat_ws(E'\n',nullif(d.cafe_name,''),nullif(d.followup_details,'')),
           'reminder',d.scheduled_for,false,false,d.organization_id,d.recipient_id,d.recipient_id,'queued'
    from due d
    on conflict (record_type,record_id,recipient_id,notification_type)
      where record_type='customer_followup' and notification_type='reminder' and recipient_id is not null
    do nothing
    returning id,record_id,recipient_id
  ),
  updated as (
    update public.followup_notifications q
    set status='delivered',delivered_at=now(),
        payload=q.payload || jsonb_build_object('notification_id',
          (select i.id from inserted i where i.record_id=q.followup_id and i.recipient_id=q.recipient_id limit 1))
    from due d
    where q.id=d.id
    returning q.id
  )
  select count(*) into v_count from updated;
  return v_count;
end;
$function$;
CREATE OR REPLACE FUNCTION public.crm_sync_cafe_cooperation_status()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
begin
  if new.status = 'final' and new.cafe_id is not null and new.cooperation_status is not null
     and (tg_op = 'INSERT' or old.status is distinct from 'final'
          or old.cooperation_status is distinct from new.cooperation_status) then
    update public.cafes
       set cooperation_status = new.cooperation_status,
           cooperation_status_note = new.cooperation_status_note,
           cooperation_status_updated_at = coalesce(new.finalized_at, now()),
           updated_at = now(),
           updated_by = coalesce(new.updated_by, auth.uid())
     where id = new.cafe_id
       and organization_id = new.organization_id;
  end if;
  return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_check_daily_backup_health()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_date date;
  v_events integer;
  v_database integer;
  v_storage integer;
  v_dropbox_missing integer;
  v_missing text[] := '{}';
  v_status text;
begin
  select max(archive_date) into v_date
  from private.backup_archives
  where status='verified';

  if v_date is null then
    v_date := (now() at time zone 'Asia/Tehran')::date;
  end if;

  select count(*) into v_events
  from private.backup_archives
  where archive_date=v_date and archive_type='operational_events' and status='verified';

  select count(*) into v_database
  from private.backup_archives
  where archive_date=v_date and archive_type='logical_database_snapshot' and status='verified';

  select count(*) into v_storage
  from private.backup_archives
  where archive_date=v_date and archive_type='storage_objects' and status='verified';

  select count(*) into v_dropbox_missing
  from private.backup_archives a
  where a.archive_date=v_date
    and a.status='verified'
    and not exists (
      select 1
      from private.backup_external_copies c
      where c.archive_id=a.archive_id
        and c.provider='dropbox'
        and c.status='uploaded'
        and nullif(c.remote_content_hash,'') is not null
    );

  if v_events=0 then v_missing := array_append(v_missing,'operational_events'); end if;
  if v_database=0 then v_missing := array_append(v_missing,'logical_database_snapshot'); end if;
  if v_storage=0 then v_missing := array_append(v_missing,'storage_objects'); end if;
  if v_dropbox_missing>0 then v_missing := array_append(v_missing,'dropbox_copies_or_hash_verification'); end if;

  v_status := case when cardinality(v_missing)=0 then 'complete' else 'partial' end;

  insert into private.backup_daily_health(
    archive_date,operational_event_archives,logical_database_archives,
    storage_object_archives,missing_types,status,checked_at
  )
  values(v_date,v_events,v_database,v_storage,v_missing,v_status,now())
  on conflict(archive_date) do update set
    operational_event_archives=excluded.operational_event_archives,
    logical_database_archives=excluded.logical_database_archives,
    storage_object_archives=excluded.storage_object_archives,
    missing_types=excluded.missing_types,
    status=excluded.status,
    checked_at=now();

  return jsonb_build_object(
    'archive_date',v_date,
    'status',v_status,
    'operational_event_archives',v_events,
    'logical_database_archives',v_database,
    'storage_object_archives',v_storage,
    'dropbox_missing_count',v_dropbox_missing,
    'missing_types',v_missing,
    'checked_at',now()
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_export_database_snapshot()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  r record;
  v_rows jsonb;
  v_columns jsonb;
  v_tables jsonb := '[]'::jsonb;
  v_views jsonb := '[]'::jsonb;
  v_module_coverage jsonb;
  v_taj text[] := ARRAY['cafes','customer_contacts','customer_followups','daily_missions','mission_requirements','mission_stops','products','product_price_versions','territories','visit_reports','invoices','invoice_items','taj_neighborhood_catalog','taj_neighborhood_aliases','territory_neighborhoods'];
  v_alfa text[] := ARRAY['alfa_accounts','alfa_contracts','alfa_evidence','alfa_followups','alfa_opportunities','alfa_proposals','alfa_requirements','alfa_strategy_settings','alfa_supplier_quotes','alfa_suppliers','invoices','invoice_items'];
  v_growth text[] := ARRAY['growth_actions','growth_days','growth_finance_entries','growth_goals','growth_habit_logs','growth_habits','growth_health_logs','growth_learning_sessions','growth_workouts','daily_tasks'];
  v_shared text[] := ARRAY['activity_logs','operation_events','operational_missions','notifications','followup_notifications','generated_documents'];
  v_taj_views text[] := ARRAY['taj_crm_visit_reports_default','taj_management_overview','taj_product_sales_summary','taj_sales_monthly_summary','taj_visit_summary'];
  v_alfa_views text[] := ARRAY['alfa_priority_accounts','alfa_pipeline_summary'];
  v_growth_views text[] := ARRAY['growth_progress_overview'];
  v_smart text[];
  v_smart_views text[];
begin
  for r in
    select t.table_schema,t.table_name
    from information_schema.tables t
    where t.table_type='BASE TABLE'
      and (
        (t.table_schema='public' and t.table_name <> 'pdf_worker_config')
        or (t.table_schema='private' and t.table_name in ('backup_events','backup_archives','backup_external_copies','backup_daily_health'))
      )
    order by t.table_schema,t.table_name
  loop
    execute pg_catalog.format('select coalesce(jsonb_agg(to_jsonb(x)), ''[]''::jsonb) from %I.%I x',r.table_schema,r.table_name) into v_rows;
    select coalesce(jsonb_agg(jsonb_build_object('column',c.column_name,'ordinal',c.ordinal_position,'type',c.data_type,'nullable',c.is_nullable,'default',c.column_default) order by c.ordinal_position),'[]'::jsonb)
    into v_columns from information_schema.columns c where c.table_schema=r.table_schema and c.table_name=r.table_name;
    v_tables := v_tables || jsonb_build_array(jsonb_build_object('schema',r.table_schema,'table',r.table_name,'columns',v_columns,'row_count',jsonb_array_length(v_rows),'rows',v_rows));
  end loop;

  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'schema',n.nspname,
    'view',c.relname,
    'definition',pg_catalog.pg_get_viewdef(c.oid,true),
    'options',coalesce(to_jsonb(c.reloptions),'[]'::jsonb)
  ) ORDER BY n.nspname,c.relname),'[]'::jsonb)
  INTO v_views
  FROM pg_catalog.pg_class c
  JOIN pg_catalog.pg_namespace n ON n.oid=c.relnamespace
  WHERE n.nspname IN ('public','private') AND c.relkind IN ('v','m');

  v_smart := ARRAY(SELECT DISTINCT x FROM unnest(v_taj || v_alfa || v_growth || v_shared) AS x ORDER BY x);
  v_smart_views := ARRAY(SELECT DISTINCT x FROM unnest(v_taj_views || v_alfa_views || v_growth_views) AS x ORDER BY x);

  v_module_coverage := jsonb_build_object(
    'schema_version',1,
    'captured_at',clock_timestamp(),
    'modules',jsonb_build_object(
      'taj',jsonb_build_object(
        'mode','operational',
        'source_tables',to_jsonb(v_taj),
        'derived_views',to_jsonb(v_taj_views),
        'table_row_counts',(SELECT coalesce(jsonb_object_agg(t->>'table',(t->>'row_count')::integer),'{}'::jsonb) FROM jsonb_array_elements(v_tables) t WHERE t->>'schema'='public' AND t->>'table'=ANY(v_taj))
      ),
      'alfa',jsonb_build_object(
        'mode','operational',
        'source_tables',to_jsonb(v_alfa),
        'derived_views',to_jsonb(v_alfa_views),
        'table_row_counts',(SELECT coalesce(jsonb_object_agg(t->>'table',(t->>'row_count')::integer),'{}'::jsonb) FROM jsonb_array_elements(v_tables) t WHERE t->>'schema'='public' AND t->>'table'=ANY(v_alfa))
      ),
      'growth',jsonb_build_object(
        'mode','operational',
        'source_tables',to_jsonb(v_growth),
        'derived_views',to_jsonb(v_growth_views),
        'table_row_counts',(SELECT coalesce(jsonb_object_agg(t->>'table',(t->>'row_count')::integer),'{}'::jsonb) FROM jsonb_array_elements(v_tables) t WHERE t->>'schema'='public' AND t->>'table'=ANY(v_growth))
      ),
      'smart',jsonb_build_object(
        'mode','read_only_derived',
        'source_modules',jsonb_build_array('taj','alfa','growth'),
        'source_tables',to_jsonb(v_smart),
        'derived_views',to_jsonb(v_smart_views),
        'table_row_counts',(SELECT coalesce(jsonb_object_agg(t->>'table',(t->>'row_count')::integer),'{}'::jsonb) FROM jsonb_array_elements(v_tables) t WHERE t->>'schema'='public' AND t->>'table'=ANY(v_smart)),
        'independent_write_tables',jsonb_build_array(),
        'note','SMART is read-only. Source rows and view definitions are preserved from their owning modules; no duplicate SMART records are fabricated.'
      )
    )
  );

  return jsonb_build_object(
    'product','ALFA DRAGON',
    'format','alfa_dragon_logical_snapshot_v1',
    'exported_at',clock_timestamp(),
    'excluded_objects',jsonb_build_array('public.pdf_worker_config (contains worker_token)','private.bootstrap_owner (sensitive bootstrap metadata)','auth schema and credentials','vault secrets and service keys','storage object bytes (backed up separately)','private.dropbox_oauth_sessions and setup tokens (temporary authorization state)'),
    'module_coverage',v_module_coverage,
    'tables',v_tables,
    'views',v_views,
    'constraints',coalesce((
      select jsonb_agg(jsonb_build_object('schema',n.nspname,'table',c.relname,'name',con.conname,'type',con.contype,'definition',pg_catalog.pg_get_constraintdef(con.oid,true)) order by n.nspname,c.relname,con.conname)
      from pg_catalog.pg_constraint con join pg_catalog.pg_class c on c.oid=con.conrelid join pg_catalog.pg_namespace n on n.oid=c.relnamespace
      where n.nspname in ('public','private')
    ),'[]'::jsonb),
    'indexes',coalesce((
      select jsonb_agg(jsonb_build_object('schema',schemaname,'table',tablename,'name',indexname,'definition',indexdef))
      from pg_catalog.pg_indexes where schemaname in ('public','private')
    ),'[]'::jsonb),
    'triggers',coalesce((
      select jsonb_agg(jsonb_build_object('schema',n.nspname,'table',c.relname,'name',t.tgname,'definition',pg_catalog.pg_get_triggerdef(t.oid,true)))
      from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid=t.tgrelid join pg_catalog.pg_namespace n on n.oid=c.relnamespace
      where n.nspname in ('public','private') and not t.tgisinternal
    ),'[]'::jsonb),
    'policies',coalesce((
      select jsonb_agg(to_jsonb(p)) from pg_catalog.pg_policies p where p.schemaname in ('public','private','storage')
    ),'[]'::jsonb),
    'functions',coalesce((
      select jsonb_agg(jsonb_build_object('schema',n.nspname,'name',p.proname,'identity_arguments',pg_catalog.pg_get_function_identity_arguments(p.oid),'definition',pg_catalog.pg_get_functiondef(p.oid)))
      from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid=p.pronamespace
      where n.nspname in ('public','private') and p.prokind='f'
    ),'[]'::jsonb),
    'extensions',coalesce((
      select jsonb_agg(jsonb_build_object('name',e.extname,'version',e.extversion,'schema',n.nspname))
      from pg_catalog.pg_extension e join pg_catalog.pg_namespace n on n.oid=e.extnamespace
    ),'[]'::jsonb)
  );
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_prevent_duplicate_cafe()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'extensions'
AS $function$
declare
  v_match_id uuid;
  v_match_name text;
  v_match_code text;
begin
  select c.id, c.name, c.cafe_code
    into v_match_id, v_match_name, v_match_code
  from public.cafes c
  where c.organization_id = new.organization_id
    and c.archived_at is null
    and c.id is distinct from new.id
    and (
      (
        nullif(regexp_replace(coalesce(new.phone,''),'[^0-9]','','g'),'') is not null
        and nullif(regexp_replace(coalesce(c.phone,''),'[^0-9]','','g'),'') =
            nullif(regexp_replace(coalesce(new.phone,''),'[^0-9]','','g'),'')
      )
      or (
        public.alfa_dragon_normalize_cafe_identity(new.name) is not null
        and public.alfa_dragon_normalize_cafe_identity(c.name) is not null
        and extensions.similarity(
          public.alfa_dragon_normalize_cafe_identity(c.name),
          public.alfa_dragon_normalize_cafe_identity(new.name)
        ) >= 0.45
        and (
          public.alfa_dragon_normalize_cafe_identity(c.name) =
            public.alfa_dragon_normalize_cafe_identity(new.name)
          or public.alfa_dragon_normalize_cafe_identity(c.address) =
            public.alfa_dragon_normalize_cafe_identity(new.address)
          or public.alfa_dragon_normalize_cafe_identity(c.neighborhood) =
            public.alfa_dragon_normalize_cafe_identity(new.neighborhood)
          or c.neighborhood is null
          or new.neighborhood is null
        )
      )
    )
  limit 1;

  if v_match_id is not null then
    raise exception 'POSSIBLE_DUPLICATE_CAFE: existing cafe % (%)', v_match_name, coalesce(v_match_code, v_match_id::text)
      using errcode = '23505',
            hint = 'Select the existing cafe profile instead of creating another one.';
  end if;
  return new;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_find_cafe_candidates(p_organization_id uuid, p_name text DEFAULT NULL::text, p_phone text DEFAULT NULL::text, p_address text DEFAULT NULL::text, p_territory_id uuid DEFAULT NULL::uuid)
 RETURNS TABLE(cafe_id uuid, cafe_name text, phone text, address text, territory_id uuid, similarity_score real, match_reason text)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'private', 'extensions'
AS $function$
declare
  v_name text := public.alfa_dragon_normalize_cafe_identity(p_name);
  v_phone text := nullif(regexp_replace(coalesce(p_phone,''),'[^0-9]','','g'),'');
  v_address text := public.alfa_dragon_normalize_cafe_identity(p_address);
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode='28000'; end if;
  if p_organization_id is null or not private.can_write_org(p_organization_id) then
    raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501';
  end if;
  if v_name is null and v_phone is null and v_address is null then
    raise exception 'SEARCH_IDENTITY_REQUIRED' using errcode='22023';
  end if;

  return query
  select c.id, c.name, c.phone, c.address, c.territory_id,
    greatest(
      case when v_name is not null then similarity(public.alfa_dragon_normalize_cafe_identity(c.name),v_name) else 0 end,
      case when v_address is not null then similarity(public.alfa_dragon_normalize_cafe_identity(c.address),v_address) else 0 end,
      case when v_phone is not null and nullif(regexp_replace(coalesce(c.phone,''),'[^0-9]','','g'),'') = v_phone then 1 else 0 end
    )::real,
    case
      when v_phone is not null and nullif(regexp_replace(coalesce(c.phone,''),'[^0-9]','','g'),'') = v_phone then 'phone_exact'
      when v_name is not null and public.alfa_dragon_normalize_cafe_identity(c.name)=v_name
           and v_address is not null and public.alfa_dragon_normalize_cafe_identity(c.address)=v_address then 'name_address_exact'
      when v_name is not null and public.alfa_dragon_normalize_cafe_identity(c.name)=v_name then 'name_exact'
      else 'similar'
    end
  from public.cafes c
  where c.organization_id=p_organization_id
    and c.archived_at is null
    and (
      (v_phone is not null and nullif(regexp_replace(coalesce(c.phone,''),'[^0-9]','','g'),'')=v_phone)
      or (v_name is not null and public.alfa_dragon_normalize_cafe_identity(c.name)=v_name)
      or (v_name is not null and similarity(public.alfa_dragon_normalize_cafe_identity(c.name),v_name)>=0.25)
      or (v_address is not null and similarity(public.alfa_dragon_normalize_cafe_identity(c.address),v_address)>=0.35)
    )
  order by
    case
      when v_phone is not null and nullif(regexp_replace(coalesce(c.phone,''),'[^0-9]','','g'),'')=v_phone then 0
      when v_name is not null and public.alfa_dragon_normalize_cafe_identity(c.name)=v_name
           and v_address is not null and public.alfa_dragon_normalize_cafe_identity(c.address)=v_address then 1
      when v_name is not null and public.alfa_dragon_normalize_cafe_identity(c.name)=v_name then 2
      else 3
    end,
    greatest(
      case when v_name is not null then similarity(public.alfa_dragon_normalize_cafe_identity(c.name),v_name) else 0 end,
      case when v_address is not null then similarity(public.alfa_dragon_normalize_cafe_identity(c.address),v_address) else 0 end
    ) desc,
    c.name
  limit 20;
end;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_finalize_crm_draft(p_organization_id uuid, p_operation_id uuid, p_visit_report_id uuid, p_territory_id uuid, p_territory jsonb, p_cafe jsonb, p_contact jsonb, p_update_profile boolean DEFAULT false, p_followup jsonb DEFAULT NULL::jsonb, p_events jsonb DEFAULT '[]'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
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
  if v_org is null or not private.can_write_org(v_org) then raise exception 'ORG_WRITE_FORBIDDEN' using errcode='42501'; end if;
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
$function$;
CREATE OR REPLACE FUNCTION public.assign_taj_cafe_code()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
begin
  if tg_op = 'INSERT' then
    if new.cafe_code is null then
      new.cafe_code := 'TAJ-' || lpad(nextval('private.cafe_code_seq')::text, 6, '0');
    end if;
  elsif new.cafe_code is distinct from old.cafe_code then
    raise exception 'CAFE_CODE_IMMUTABLE: cafe code cannot be changed';
  end if;
  return new;
end;
$function$;
CREATE OR REPLACE FUNCTION private.is_org_member(target_org uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
  select exists (
    select 1 from public.organization_members m
    where m.organization_id = target_org
      and m.user_id = auth.uid()
      and m.status = 'active'
  );
$function$;
CREATE OR REPLACE FUNCTION private.can_write_org(target_org uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
  select exists (
    select 1 from public.organization_members m
    where m.organization_id = target_org
      and m.user_id = auth.uid()
      and m.status = 'active'
      and m.role in ('owner','admin','member')
  );
$function$;
CREATE OR REPLACE FUNCTION private.can_manage_org(target_org uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
  select exists (
    select 1 from public.organization_members m
    where m.organization_id = target_org
      and m.user_id = auth.uid()
      and m.status = 'active'
      and m.role in ('owner','admin')
  );
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_export_backup_events(p_from timestamp with time zone, p_to timestamp with time zone, p_limit integer DEFAULT 1000, p_offset integer DEFAULT 0)
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  WITH filtered AS MATERIALIZED (
    SELECT e.*
    FROM private.backup_events e
    WHERE e.occurred_at >= p_from
      AND e.occurred_at < p_to
  ),
  page AS (
    SELECT *
    FROM filtered
    ORDER BY occurred_at, event_id
    LIMIT LEAST(GREATEST(COALESCE(p_limit,1000),1),5000)
    OFFSET GREATEST(COALESCE(p_offset,0),0)
  )
  SELECT pg_catalog.jsonb_build_object(
    'from', p_from,
    'to', p_to,
    'total_count', (SELECT count(*) FROM filtered),
    'page_count', (SELECT count(*) FROM page),
    'limit', LEAST(GREATEST(COALESCE(p_limit,1000),1),5000),
    'offset', GREATEST(COALESCE(p_offset,0),0),
    'events', COALESCE(
      (SELECT pg_catalog.jsonb_agg(pg_catalog.to_jsonb(page) ORDER BY page.occurred_at,page.event_id)
       FROM page),
      '[]'::jsonb
    )
  );
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_validate_backup_token(p_token text)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
 select coalesce(
   p_token = (select decrypted_secret from vault.decrypted_secrets where name='alfa_backup_cron_token'),
   false
 );
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_latest_backup_cursor()
 RETURNS timestamp with time zone
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select max((manifest->>'range_to')::timestamptz)
  from private.backup_archives
  where archive_type='operational_events'
    and status='verified'
    and manifest ? 'range_to';
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_get_dropbox_credentials()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jsonb_build_object(
    'app_key',(select decrypted_secret from vault.decrypted_secrets where name='alfa_dropbox_app_key' limit 1),
    'refresh_token',(select decrypted_secret from vault.decrypted_secrets where name='alfa_dropbox_refresh_token' limit 1),
    'account_id',(select account_id from private.dropbox_connection where singleton=true),
    'account_email',(select account_email from private.dropbox_connection where singleton=true),
    'display_name',(select display_name from private.dropbox_connection where singleton=true)
  );
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_get_dropbox_status()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jsonb_build_object(
    'connected',exists(select 1 from vault.secrets where name='alfa_dropbox_refresh_token'),
    'app_key_configured',exists(select 1 from vault.secrets where name='alfa_dropbox_app_key'),
    'account_id',(select account_id from private.dropbox_connection where singleton=true),
    'account_email',(select account_email from private.dropbox_connection where singleton=true),
    'display_name',(select display_name from private.dropbox_connection where singleton=true),
    'connected_at',(select connected_at from private.dropbox_connection where singleton=true)
  );
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_get_dropbox_app_key()
 RETURNS text
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select decrypted_secret from vault.decrypted_secrets where name='alfa_dropbox_app_key' limit 1;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_list_pending_dropbox_archives()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object(
    'archive_id',a.archive_id,'archive_date',a.archive_date,'archive_type',a.archive_type,
    'file_name',a.file_name,'storage_path',a.storage_path,'size_bytes',a.size_bytes,'sha256',a.sha256
  ) order by a.archive_date,a.archive_type,a.created_at),'[]'::jsonb)
  from private.backup_archives a
  where a.status='verified'
    and not exists(
      select 1 from private.backup_external_copies c
      where c.archive_id=a.archive_id and c.provider='dropbox' and c.status='uploaded'
    );
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_list_unverified_dropbox_archives()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object(
    'archive_id',a.archive_id,
    'archive_date',a.archive_date,
    'archive_type',a.archive_type,
    'file_name',a.file_name,
    'storage_path',a.storage_path,
    'size_bytes',a.size_bytes,
    'sha256',a.sha256
  ) order by a.archive_date,a.archive_type,a.created_at),'[]'::jsonb)
  from private.backup_archives a
  join private.backup_external_copies c on c.archive_id=a.archive_id and c.provider='dropbox'
  where a.status='verified'
    and c.status='uploaded'
    and nullif(c.remote_content_hash,'') is null;
$function$;
CREATE OR REPLACE FUNCTION public.alfa_dragon_normalize_cafe_identity(p_value text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
 SET search_path TO 'pg_catalog'
AS $function$
  select nullif(
    regexp_replace(
      translate(lower(coalesce(p_value,'')), 'يىك‌ـ', 'ییک'),
      '[[:space:]‌ـ[:punct:]]+', '', 'g'
    ),
    ''
  );
$function$;

-- Triggers
CREATE TRIGGER invoice_items_recalculate AFTER INSERT OR DELETE OR UPDATE ON public.invoice_items FOR EACH ROW EXECUTE FUNCTION public.recalculate_invoice_totals();
CREATE TRIGGER dashboard_modules_set_updated_at BEFORE UPDATE ON public.dashboard_modules FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER territories_set_updated_at BEFORE UPDATE ON public.territories FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER products_set_updated_at BEFORE UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER cafes_set_updated_at BEFORE UPDATE ON public.cafes FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER customer_contacts_set_updated_at BEFORE UPDATE ON public.customer_contacts FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER daily_missions_set_updated_at BEFORE UPDATE ON public.daily_missions FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER visit_reports_set_updated_at BEFORE UPDATE ON public.visit_reports FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER customer_followups_set_updated_at BEFORE UPDATE ON public.customer_followups FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER invoices_set_updated_at BEFORE UPDATE ON public.invoices FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER operational_missions_set_updated_at BEFORE UPDATE ON public.operational_missions FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER growth_days_set_updated_at BEFORE UPDATE ON public.growth_days FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER growth_actions_set_updated_at BEFORE UPDATE ON public.growth_actions FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER cafes_queue_pdf AFTER INSERT OR UPDATE ON public.cafes FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_cafe();
CREATE TRIGGER customer_contacts_queue_pdf AFTER INSERT OR UPDATE ON public.customer_contacts FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_contact();
CREATE TRIGGER territories_queue_pdf AFTER INSERT OR UPDATE ON public.territories FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_territory();
CREATE TRIGGER products_queue_pdf AFTER INSERT OR UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_product();
CREATE TRIGGER product_prices_queue_pdf AFTER INSERT OR UPDATE ON public.product_price_versions FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_product_price();
CREATE TRIGGER daily_missions_queue_pdf AFTER INSERT OR UPDATE ON public.daily_missions FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_daily_mission();
CREATE TRIGGER invoices_queue_pdf AFTER INSERT OR UPDATE ON public.invoices FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_invoice();
CREATE TRIGGER visit_reports_queue_pdf AFTER INSERT OR UPDATE ON public.visit_reports FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_visit();
CREATE TRIGGER operational_missions_queue_pdf AFTER INSERT OR UPDATE ON public.operational_missions FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_operational_mission();
CREATE TRIGGER growth_days_queue_pdf AFTER INSERT OR UPDATE ON public.growth_days FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_growth_day();
CREATE TRIGGER growth_actions_queue_pdf AFTER INSERT OR UPDATE ON public.growth_actions FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_growth_action();
CREATE TRIGGER growth_actions_refresh_progress AFTER INSERT OR DELETE OR UPDATE ON public.growth_actions FOR EACH ROW EXECUTE FUNCTION public.refresh_growth_day_progress();
CREATE TRIGGER operational_missions_notify AFTER INSERT OR UPDATE OF status ON public.operational_missions FOR EACH ROW EXECUTE FUNCTION public.notify_operational_mission_changes();
CREATE TRIGGER daily_tasks_refresh_progress AFTER INSERT OR DELETE OR UPDATE ON public.daily_tasks FOR EACH ROW EXECUTE FUNCTION public.refresh_growth_day_progress();
CREATE TRIGGER daily_tasks_queue_pdf AFTER INSERT OR UPDATE ON public.daily_tasks FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_daily_task();
CREATE TRIGGER trg_generated_documents_enqueue_pdf AFTER INSERT OR UPDATE OF status ON public.generated_documents FOR EACH ROW EXECUTE FUNCTION private.enqueue_pdf_worker();
CREATE TRIGGER customer_followups_queue_pdf AFTER INSERT OR UPDATE ON public.customer_followups FOR EACH ROW EXECUTE FUNCTION public.queue_pdf_for_customer_followup();
CREATE TRIGGER territories_org_immutable BEFORE UPDATE OF organization_id ON public.territories FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER territories_set_actor BEFORE INSERT OR UPDATE ON public.territories FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER products_org_immutable BEFORE UPDATE OF organization_id ON public.products FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER products_set_actor BEFORE INSERT OR UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER product_price_versions_org_immutable BEFORE UPDATE OF organization_id ON public.product_price_versions FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER product_price_versions_set_actor BEFORE INSERT OR UPDATE ON public.product_price_versions FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER cafes_org_immutable BEFORE UPDATE OF organization_id ON public.cafes FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER cafes_set_actor BEFORE INSERT OR UPDATE ON public.cafes FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER customer_contacts_org_immutable BEFORE UPDATE OF organization_id ON public.customer_contacts FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER customer_contacts_set_actor BEFORE INSERT OR UPDATE ON public.customer_contacts FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER daily_missions_org_immutable BEFORE UPDATE OF organization_id ON public.daily_missions FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER daily_missions_set_actor BEFORE INSERT OR UPDATE ON public.daily_missions FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER mission_stops_org_immutable BEFORE UPDATE OF organization_id ON public.mission_stops FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER mission_stops_set_actor BEFORE INSERT OR UPDATE ON public.mission_stops FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER visit_reports_org_immutable BEFORE UPDATE OF organization_id ON public.visit_reports FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER visit_reports_set_actor BEFORE INSERT OR UPDATE ON public.visit_reports FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER customer_followups_org_immutable BEFORE UPDATE OF organization_id ON public.customer_followups FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER customer_followups_set_actor BEFORE INSERT OR UPDATE ON public.customer_followups FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER invoices_org_immutable BEFORE UPDATE OF organization_id ON public.invoices FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER invoices_set_actor BEFORE INSERT OR UPDATE ON public.invoices FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER invoice_items_org_immutable BEFORE UPDATE OF organization_id ON public.invoice_items FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER invoice_items_set_actor BEFORE INSERT OR UPDATE ON public.invoice_items FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER operational_missions_org_immutable BEFORE UPDATE OF organization_id ON public.operational_missions FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER operational_missions_set_actor BEFORE INSERT OR UPDATE ON public.operational_missions FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER mission_requirements_org_immutable BEFORE UPDATE OF organization_id ON public.mission_requirements FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER mission_requirements_set_actor BEFORE INSERT OR UPDATE ON public.mission_requirements FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER notifications_org_immutable BEFORE UPDATE OF organization_id ON public.notifications FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER notifications_set_actor BEFORE INSERT OR UPDATE ON public.notifications FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER growth_days_org_immutable BEFORE UPDATE OF organization_id ON public.growth_days FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER growth_days_set_actor BEFORE INSERT OR UPDATE ON public.growth_days FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER growth_actions_org_immutable BEFORE UPDATE OF organization_id ON public.growth_actions FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER growth_actions_set_actor BEFORE INSERT OR UPDATE ON public.growth_actions FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER generated_documents_org_immutable BEFORE UPDATE OF organization_id ON public.generated_documents FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER generated_documents_set_actor BEFORE INSERT OR UPDATE ON public.generated_documents FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER activity_logs_org_immutable BEFORE UPDATE OF organization_id ON public.activity_logs FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER activity_logs_set_actor BEFORE INSERT OR UPDATE ON public.activity_logs FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER daily_tasks_org_immutable BEFORE UPDATE OF organization_id ON public.daily_tasks FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER daily_tasks_set_actor BEFORE INSERT OR UPDATE ON public.daily_tasks FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER territories_audit AFTER INSERT OR DELETE OR UPDATE ON public.territories FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER products_audit AFTER INSERT OR DELETE OR UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER product_price_versions_audit AFTER INSERT OR DELETE OR UPDATE ON public.product_price_versions FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER cafes_audit AFTER INSERT OR DELETE OR UPDATE ON public.cafes FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER customer_contacts_audit AFTER INSERT OR DELETE OR UPDATE ON public.customer_contacts FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER daily_missions_audit AFTER INSERT OR DELETE OR UPDATE ON public.daily_missions FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER mission_stops_audit AFTER INSERT OR DELETE OR UPDATE ON public.mission_stops FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER visit_reports_audit AFTER INSERT OR DELETE OR UPDATE ON public.visit_reports FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER customer_followups_audit AFTER INSERT OR DELETE OR UPDATE ON public.customer_followups FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER invoices_audit AFTER INSERT OR DELETE OR UPDATE ON public.invoices FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER invoice_items_audit AFTER INSERT OR DELETE OR UPDATE ON public.invoice_items FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER operational_missions_audit AFTER INSERT OR DELETE OR UPDATE ON public.operational_missions FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER mission_requirements_audit AFTER INSERT OR DELETE OR UPDATE ON public.mission_requirements FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER notifications_audit AFTER INSERT OR DELETE OR UPDATE ON public.notifications FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER growth_days_audit AFTER INSERT OR DELETE OR UPDATE ON public.growth_days FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER growth_actions_audit AFTER INSERT OR DELETE OR UPDATE ON public.growth_actions FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER generated_documents_audit AFTER INSERT OR DELETE OR UPDATE ON public.generated_documents FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER daily_tasks_audit AFTER INSERT OR DELETE OR UPDATE ON public.daily_tasks FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER alfa_accounts_actor BEFORE INSERT OR UPDATE ON public.alfa_accounts FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER alfa_accounts_org_immutable BEFORE UPDATE ON public.alfa_accounts FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER alfa_accounts_audit AFTER INSERT OR DELETE OR UPDATE ON public.alfa_accounts FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER alfa_opportunities_actor BEFORE INSERT OR UPDATE ON public.alfa_opportunities FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER alfa_opportunities_org_immutable BEFORE UPDATE ON public.alfa_opportunities FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER alfa_opportunities_audit AFTER INSERT OR DELETE OR UPDATE ON public.alfa_opportunities FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER alfa_requirements_actor BEFORE INSERT OR UPDATE ON public.alfa_requirements FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER alfa_requirements_org_immutable BEFORE UPDATE ON public.alfa_requirements FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER alfa_requirements_audit AFTER INSERT OR DELETE OR UPDATE ON public.alfa_requirements FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER alfa_evidence_actor BEFORE INSERT OR UPDATE ON public.alfa_evidence FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER alfa_evidence_org_immutable BEFORE UPDATE ON public.alfa_evidence FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER alfa_evidence_audit AFTER INSERT OR DELETE OR UPDATE ON public.alfa_evidence FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER alfa_suppliers_actor BEFORE INSERT OR UPDATE ON public.alfa_suppliers FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER alfa_suppliers_org_immutable BEFORE UPDATE ON public.alfa_suppliers FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER alfa_suppliers_audit AFTER INSERT OR DELETE OR UPDATE ON public.alfa_suppliers FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER alfa_supplier_quotes_actor BEFORE INSERT OR UPDATE ON public.alfa_supplier_quotes FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER alfa_supplier_quotes_org_immutable BEFORE UPDATE ON public.alfa_supplier_quotes FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER alfa_supplier_quotes_audit AFTER INSERT OR DELETE OR UPDATE ON public.alfa_supplier_quotes FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER alfa_proposals_actor BEFORE INSERT OR UPDATE ON public.alfa_proposals FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER alfa_proposals_org_immutable BEFORE UPDATE ON public.alfa_proposals FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER alfa_proposals_audit AFTER INSERT OR DELETE OR UPDATE ON public.alfa_proposals FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER alfa_followups_actor BEFORE INSERT OR UPDATE ON public.alfa_followups FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER alfa_followups_org_immutable BEFORE UPDATE ON public.alfa_followups FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER alfa_followups_audit AFTER INSERT OR DELETE OR UPDATE ON public.alfa_followups FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER alfa_contracts_actor BEFORE INSERT OR UPDATE ON public.alfa_contracts FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER alfa_contracts_org_immutable BEFORE UPDATE ON public.alfa_contracts FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER alfa_contracts_audit AFTER INSERT OR DELETE OR UPDATE ON public.alfa_contracts FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER alfa_strategy_settings_actor BEFORE INSERT OR UPDATE ON public.alfa_strategy_settings FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER alfa_strategy_settings_org_immutable BEFORE UPDATE ON public.alfa_strategy_settings FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER alfa_strategy_settings_audit AFTER INSERT OR DELETE OR UPDATE ON public.alfa_strategy_settings FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER growth_health_logs_set_actor BEFORE INSERT OR UPDATE ON public.growth_health_logs FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER growth_health_logs_set_updated_at BEFORE UPDATE ON public.growth_health_logs FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER growth_health_logs_org_immutable BEFORE UPDATE ON public.growth_health_logs FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER growth_health_logs_audit AFTER INSERT OR DELETE OR UPDATE ON public.growth_health_logs FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER growth_workouts_set_actor BEFORE INSERT OR UPDATE ON public.growth_workouts FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER growth_workouts_set_updated_at BEFORE UPDATE ON public.growth_workouts FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER growth_workouts_org_immutable BEFORE UPDATE ON public.growth_workouts FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER growth_workouts_audit AFTER INSERT OR DELETE OR UPDATE ON public.growth_workouts FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER growth_finance_entries_set_actor BEFORE INSERT OR UPDATE ON public.growth_finance_entries FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER growth_finance_entries_set_updated_at BEFORE UPDATE ON public.growth_finance_entries FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER growth_finance_entries_org_immutable BEFORE UPDATE ON public.growth_finance_entries FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER growth_finance_entries_audit AFTER INSERT OR DELETE OR UPDATE ON public.growth_finance_entries FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER growth_learning_sessions_set_actor BEFORE INSERT OR UPDATE ON public.growth_learning_sessions FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER growth_learning_sessions_set_updated_at BEFORE UPDATE ON public.growth_learning_sessions FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER growth_learning_sessions_org_immutable BEFORE UPDATE ON public.growth_learning_sessions FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER growth_learning_sessions_audit AFTER INSERT OR DELETE OR UPDATE ON public.growth_learning_sessions FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER growth_habits_set_actor BEFORE INSERT OR UPDATE ON public.growth_habits FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER growth_habits_set_updated_at BEFORE UPDATE ON public.growth_habits FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER growth_habits_org_immutable BEFORE UPDATE ON public.growth_habits FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER growth_habits_audit AFTER INSERT OR DELETE OR UPDATE ON public.growth_habits FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER growth_habit_logs_set_actor BEFORE INSERT OR UPDATE ON public.growth_habit_logs FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER growth_habit_logs_set_updated_at BEFORE UPDATE ON public.growth_habit_logs FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER growth_habit_logs_org_immutable BEFORE UPDATE ON public.growth_habit_logs FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER growth_habit_logs_audit AFTER INSERT OR DELETE OR UPDATE ON public.growth_habit_logs FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER growth_goals_set_actor BEFORE INSERT OR UPDATE ON public.growth_goals FOR EACH ROW EXECUTE FUNCTION private.set_actor_columns();
CREATE TRIGGER growth_goals_set_updated_at BEFORE UPDATE ON public.growth_goals FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER growth_goals_org_immutable BEFORE UPDATE ON public.growth_goals FOR EACH ROW EXECUTE FUNCTION private.prevent_organization_change();
CREATE TRIGGER growth_goals_audit AFTER INSERT OR DELETE OR UPDATE ON public.growth_goals FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.activity_logs FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.alfa_accounts FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.alfa_contracts FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.alfa_evidence FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.alfa_followups FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.alfa_opportunities FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.alfa_proposals FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.alfa_requirements FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.alfa_strategy_settings FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.alfa_supplier_quotes FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.alfa_suppliers FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.cafes FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.customer_contacts FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.customer_followups FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.daily_missions FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.daily_tasks FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.generated_documents FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.growth_actions FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.growth_days FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.growth_finance_entries FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.growth_goals FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.growth_habit_logs FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.growth_habits FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.growth_health_logs FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.growth_learning_sessions FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.growth_workouts FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.invoice_items FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.invoices FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.mission_requirements FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.mission_stops FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.notifications FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.operational_missions FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.product_price_versions FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.territories FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.visit_reports FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER trg_backup_event AFTER INSERT OR DELETE OR UPDATE ON public.dashboard_modules FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER trg_backup_event AFTER INSERT OR DELETE OR UPDATE ON public.dashboard_workflows FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER trg_backup_event AFTER INSERT OR DELETE OR UPDATE ON public.organizations FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER trg_backup_event AFTER INSERT OR DELETE OR UPDATE ON public.organization_members FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER trg_backup_event AFTER INSERT OR DELETE OR UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER trg_crm_sync_cafe_cooperation_status AFTER INSERT OR UPDATE OF status, cooperation_status, cooperation_status_note, cafe_id ON public.visit_reports FOR EACH ROW EXECUTE FUNCTION public.crm_sync_cafe_cooperation_status();
CREATE TRIGGER alfa_dragon_cafe_duplicate_guard BEFORE INSERT OR UPDATE OF name, phone, address, organization_id ON public.cafes FOR EACH ROW EXECUTE FUNCTION public.alfa_dragon_prevent_duplicate_cafe();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.operation_events FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER alfa_dragon_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.followup_notifications FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER cafes_assign_taj_code BEFORE INSERT OR UPDATE OF cafe_code ON public.cafes FOR EACH ROW EXECUTE FUNCTION public.assign_taj_cafe_code();
CREATE TRIGGER taj_neighborhood_catalog_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.taj_neighborhood_catalog FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER taj_neighborhood_aliases_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.taj_neighborhood_aliases FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER territory_neighborhoods_backup_capture AFTER INSERT OR DELETE OR UPDATE ON public.territory_neighborhoods FOR EACH ROW EXECUTE FUNCTION private.capture_backup_event();
CREATE TRIGGER territory_neighborhoods_audit AFTER INSERT OR DELETE OR UPDATE ON public.territory_neighborhoods FOR EACH ROW EXECUTE FUNCTION private.write_audit_event();
CREATE TRIGGER territory_neighborhoods_set_updated_at BEFORE UPDATE ON public.territory_neighborhoods FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- RLS and policies
ALTER TABLE "private"."backup_archives" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "private"."backup_archives" FORCE ROW LEVEL SECURITY;
ALTER TABLE "private"."backup_daily_health" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "private"."backup_events" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "private"."backup_events" FORCE ROW LEVEL SECURITY;
ALTER TABLE "private"."backup_external_copies" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."activity_logs" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."activity_logs" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_accounts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_accounts" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_contracts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_contracts" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_evidence" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_evidence" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_followups" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_followups" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_opportunities" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_opportunities" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_password_recovery" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_password_recovery_attempts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_proposals" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_proposals" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_requirements" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_requirements" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_strategy_settings" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_strategy_settings" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_supplier_quotes" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_supplier_quotes" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_suppliers" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."alfa_suppliers" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."cafes" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."cafes" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."customer_contacts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."customer_contacts" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."customer_followups" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."customer_followups" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."daily_missions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."daily_missions" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."daily_operation_reports" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."daily_tasks" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."daily_tasks" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."dashboard_config" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."dashboard_config" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."dashboard_modules" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."dashboard_workflows" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."followup_notifications" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."generated_documents" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."generated_documents" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_actions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_actions" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_days" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_days" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_finance_entries" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_finance_entries" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_goals" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_goals" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_habit_logs" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_habit_logs" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_habits" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_habits" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_health_logs" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_health_logs" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_learning_sessions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_learning_sessions" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_workouts" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."growth_workouts" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."invoice_items" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."invoice_items" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."invoices" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."invoices" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."mission_requirements" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."mission_requirements" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."mission_stops" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."mission_stops" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."notifications" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."notifications" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."operation_events" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."operational_missions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."operational_missions" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."organization_members" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."organization_members" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."organizations" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."organizations" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."product_price_versions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."product_price_versions" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."products" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."products" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."profiles" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."profiles" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."push_subscriptions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."taj_neighborhood_aliases" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."taj_neighborhood_catalog" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."territories" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."territories" FORCE ROW LEVEL SECURITY;
ALTER TABLE "public"."territory_neighborhoods" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."visit_reports" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."visit_reports" FORCE ROW LEVEL SECURITY;
ALTER TABLE "private"."bootstrap_owner" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "private"."dropbox_connection" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "private"."dropbox_oauth_sessions" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "private"."dropbox_setup_tokens" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."pdf_worker_config" ENABLE ROW LEVEL SECURITY;
CREATE POLICY "organizations_member_read" ON "public"."organizations" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(id));
CREATE POLICY "territories_org_select" ON "public"."territories" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "territories_org_insert" ON "public"."territories" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "territories_org_update" ON "public"."territories" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "territories_org_delete" ON "public"."territories" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "products_org_select" ON "public"."products" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "products_org_insert" ON "public"."products" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "products_org_update" ON "public"."products" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "products_org_delete" ON "public"."products" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "product_price_versions_org_select" ON "public"."product_price_versions" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "product_price_versions_org_insert" ON "public"."product_price_versions" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "product_price_versions_org_update" ON "public"."product_price_versions" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "product_price_versions_org_delete" ON "public"."product_price_versions" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "cafes_org_select" ON "public"."cafes" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "cafes_org_insert" ON "public"."cafes" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "cafes_org_update" ON "public"."cafes" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "cafes_org_delete" ON "public"."cafes" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "customer_contacts_org_select" ON "public"."customer_contacts" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "customer_contacts_org_insert" ON "public"."customer_contacts" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "customer_contacts_org_update" ON "public"."customer_contacts" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "customer_contacts_org_delete" ON "public"."customer_contacts" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "daily_missions_org_select" ON "public"."daily_missions" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "daily_missions_org_insert" ON "public"."daily_missions" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "daily_missions_org_update" ON "public"."daily_missions" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "daily_missions_org_delete" ON "public"."daily_missions" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "mission_stops_org_select" ON "public"."mission_stops" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "mission_stops_org_insert" ON "public"."mission_stops" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "mission_stops_org_update" ON "public"."mission_stops" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "mission_stops_org_delete" ON "public"."mission_stops" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "visit_reports_org_select" ON "public"."visit_reports" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "visit_reports_org_insert" ON "public"."visit_reports" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "visit_reports_org_update" ON "public"."visit_reports" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "visit_reports_org_delete" ON "public"."visit_reports" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "customer_followups_org_select" ON "public"."customer_followups" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "customer_followups_org_insert" ON "public"."customer_followups" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "customer_followups_org_update" ON "public"."customer_followups" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "customer_followups_org_delete" ON "public"."customer_followups" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "invoices_org_select" ON "public"."invoices" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "invoices_org_insert" ON "public"."invoices" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "invoices_org_update" ON "public"."invoices" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "invoices_org_delete" ON "public"."invoices" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "invoice_items_org_select" ON "public"."invoice_items" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "invoice_items_org_insert" ON "public"."invoice_items" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "invoice_items_org_update" ON "public"."invoice_items" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "invoice_items_org_delete" ON "public"."invoice_items" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "operational_missions_org_select" ON "public"."operational_missions" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "operational_missions_org_insert" ON "public"."operational_missions" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "operational_missions_org_update" ON "public"."operational_missions" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "mission_requirements_org_select" ON "public"."mission_requirements" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "mission_requirements_org_insert" ON "public"."mission_requirements" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "mission_requirements_org_update" ON "public"."mission_requirements" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "notifications_org_delete" ON "public"."notifications" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "generated_documents_org_select" ON "public"."generated_documents" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "generated_documents_org_insert" ON "public"."generated_documents" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "generated_documents_org_update" ON "public"."generated_documents" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "generated_documents_org_delete" ON "public"."generated_documents" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "activity_logs_org_select" ON "public"."activity_logs" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "profiles_self_read" ON "public"."profiles" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((id = ( SELECT auth.uid() AS uid)));
CREATE POLICY "members_self_or_admin_read" ON "public"."organization_members" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) OR private.can_manage_org(organization_id)));
CREATE POLICY "dashboard_modules_deny_client" ON "public"."dashboard_modules" AS PERMISSIVE FOR ALL TO "anon", "authenticated" USING (false) WITH CHECK (false);
CREATE POLICY "pdf_worker_config_deny_client" ON "public"."pdf_worker_config" AS PERMISSIVE FOR ALL TO "anon", "authenticated" USING (false) WITH CHECK (false);
REVOKE ALL ON TABLE "public"."pdf_worker_config" FROM "anon", "authenticated";
GRANT ALL ON TABLE "public"."pdf_worker_config" TO "service_role";
CREATE POLICY "alfa_accounts_org_select" ON "public"."alfa_accounts" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "alfa_accounts_org_insert" ON "public"."alfa_accounts" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_accounts_org_update" ON "public"."alfa_accounts" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_accounts_org_delete" ON "public"."alfa_accounts" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "alfa_opportunities_org_select" ON "public"."alfa_opportunities" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "alfa_opportunities_org_insert" ON "public"."alfa_opportunities" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_opportunities_org_update" ON "public"."alfa_opportunities" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_opportunities_org_delete" ON "public"."alfa_opportunities" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "alfa_requirements_org_select" ON "public"."alfa_requirements" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "alfa_requirements_org_insert" ON "public"."alfa_requirements" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_requirements_org_update" ON "public"."alfa_requirements" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_requirements_org_delete" ON "public"."alfa_requirements" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "alfa_evidence_org_select" ON "public"."alfa_evidence" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "alfa_evidence_org_insert" ON "public"."alfa_evidence" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_evidence_org_update" ON "public"."alfa_evidence" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_evidence_org_delete" ON "public"."alfa_evidence" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "alfa_suppliers_org_select" ON "public"."alfa_suppliers" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "alfa_suppliers_org_insert" ON "public"."alfa_suppliers" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_suppliers_org_update" ON "public"."alfa_suppliers" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_suppliers_org_delete" ON "public"."alfa_suppliers" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "alfa_supplier_quotes_org_select" ON "public"."alfa_supplier_quotes" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "alfa_supplier_quotes_org_insert" ON "public"."alfa_supplier_quotes" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_supplier_quotes_org_update" ON "public"."alfa_supplier_quotes" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_supplier_quotes_org_delete" ON "public"."alfa_supplier_quotes" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "alfa_proposals_org_select" ON "public"."alfa_proposals" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "alfa_proposals_org_insert" ON "public"."alfa_proposals" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_proposals_org_update" ON "public"."alfa_proposals" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_proposals_org_delete" ON "public"."alfa_proposals" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "alfa_followups_org_select" ON "public"."alfa_followups" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "alfa_followups_org_insert" ON "public"."alfa_followups" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_followups_org_update" ON "public"."alfa_followups" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_followups_org_delete" ON "public"."alfa_followups" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "alfa_contracts_org_select" ON "public"."alfa_contracts" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "alfa_contracts_org_insert" ON "public"."alfa_contracts" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_contracts_org_update" ON "public"."alfa_contracts" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "alfa_contracts_org_delete" ON "public"."alfa_contracts" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "alfa_strategy_settings_org_select" ON "public"."alfa_strategy_settings" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "alfa_strategy_settings_org_insert" ON "public"."alfa_strategy_settings" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_manage_org(organization_id));
CREATE POLICY "alfa_strategy_settings_org_update" ON "public"."alfa_strategy_settings" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_manage_org(organization_id)) WITH CHECK (private.can_manage_org(organization_id));
CREATE POLICY "alfa_strategy_settings_org_delete" ON "public"."alfa_strategy_settings" AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.can_manage_org(organization_id));
CREATE POLICY "bootstrap_owner_deny_all" ON "private"."bootstrap_owner" AS PERMISSIVE FOR ALL TO "anon", "authenticated" USING (false) WITH CHECK (false);
CREATE POLICY "operation_events_org_read" ON "public"."operation_events" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "growth_health_logs_owner_select" ON "public"."growth_health_logs" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "growth_health_logs_owner_insert" ON "public"."growth_health_logs" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_health_logs_owner_update" ON "public"."growth_health_logs" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_health_logs_owner_delete" ON "public"."growth_health_logs" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_manage_org(organization_id)));
CREATE POLICY "territory_neighborhoods_org_read" ON "public"."territory_neighborhoods" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "growth_workouts_owner_select" ON "public"."growth_workouts" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "growth_workouts_owner_insert" ON "public"."growth_workouts" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_workouts_owner_update" ON "public"."growth_workouts" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_workouts_owner_delete" ON "public"."growth_workouts" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_manage_org(organization_id)));
CREATE POLICY "territory_neighborhoods_org_insert" ON "public"."territory_neighborhoods" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "growth_finance_entries_owner_select" ON "public"."growth_finance_entries" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "growth_finance_entries_owner_insert" ON "public"."growth_finance_entries" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_finance_entries_owner_update" ON "public"."growth_finance_entries" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_finance_entries_owner_delete" ON "public"."growth_finance_entries" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_manage_org(organization_id)));
CREATE POLICY "growth_learning_sessions_owner_select" ON "public"."growth_learning_sessions" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "growth_learning_sessions_owner_insert" ON "public"."growth_learning_sessions" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_learning_sessions_owner_update" ON "public"."growth_learning_sessions" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_learning_sessions_owner_delete" ON "public"."growth_learning_sessions" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_manage_org(organization_id)));
CREATE POLICY "growth_habits_owner_select" ON "public"."growth_habits" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "growth_habits_owner_insert" ON "public"."growth_habits" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_habits_owner_update" ON "public"."growth_habits" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_habits_owner_delete" ON "public"."growth_habits" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_manage_org(organization_id)));
CREATE POLICY "growth_habit_logs_owner_select" ON "public"."growth_habit_logs" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "growth_habit_logs_owner_insert" ON "public"."growth_habit_logs" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_habit_logs_owner_update" ON "public"."growth_habit_logs" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_habit_logs_owner_delete" ON "public"."growth_habit_logs" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_manage_org(organization_id)));
CREATE POLICY "growth_goals_owner_select" ON "public"."growth_goals" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "growth_goals_owner_insert" ON "public"."growth_goals" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_goals_owner_update" ON "public"."growth_goals" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_goals_owner_delete" ON "public"."growth_goals" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_manage_org(organization_id)));
CREATE POLICY "growth_days_owner_select" ON "public"."growth_days" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "growth_days_owner_insert" ON "public"."growth_days" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_days_owner_update" ON "public"."growth_days" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_days_owner_delete" ON "public"."growth_days" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_manage_org(organization_id)));
CREATE POLICY "growth_actions_owner_select" ON "public"."growth_actions" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "growth_actions_owner_insert" ON "public"."growth_actions" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_actions_owner_update" ON "public"."growth_actions" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "growth_actions_owner_delete" ON "public"."growth_actions" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_manage_org(organization_id)));
CREATE POLICY "daily_tasks_owner_select" ON "public"."daily_tasks" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "daily_tasks_owner_insert" ON "public"."daily_tasks" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "daily_tasks_owner_update" ON "public"."daily_tasks" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "daily_tasks_owner_delete" ON "public"."daily_tasks" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_manage_org(organization_id)));
CREATE POLICY "daily_operation_reports_org_read" ON "public"."daily_operation_reports" AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.is_org_member(organization_id));
CREATE POLICY "operation_events_org_insert" ON "public"."operation_events" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK ((private.can_write_org(organization_id) AND (actor_id = ( SELECT auth.uid() AS uid))));
CREATE POLICY "territory_neighborhoods_org_update" ON "public"."territory_neighborhoods" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.can_write_org(organization_id)) WITH CHECK (private.can_write_org(organization_id));
CREATE POLICY "followup_notifications_recipient_read" ON "public"."followup_notifications" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((recipient_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "followup_notifications_recipient_insert" ON "public"."followup_notifications" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((recipient_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "notifications_org_select" ON "public"."notifications" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((private.is_org_member(organization_id) AND ((recipient_id IS NULL) OR (recipient_id = ( SELECT auth.uid() AS uid)))));
CREATE POLICY "notifications_org_insert" ON "public"."notifications" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK ((private.can_write_org(organization_id) AND ((recipient_id IS NULL) OR (recipient_id = ( SELECT auth.uid() AS uid)))));
CREATE POLICY "notifications_org_update" ON "public"."notifications" AS PERMISSIVE FOR UPDATE TO "authenticated" USING ((private.can_write_org(organization_id) AND ((recipient_id IS NULL) OR (recipient_id = ( SELECT auth.uid() AS uid))))) WITH CHECK ((private.can_write_org(organization_id) AND ((recipient_id IS NULL) OR (recipient_id = ( SELECT auth.uid() AS uid)))));
CREATE POLICY "dashboard_config_deny_client" ON "public"."dashboard_config" AS PERMISSIVE FOR ALL TO "anon", "authenticated" USING (false) WITH CHECK (false);
CREATE POLICY "push_subscriptions_owner_select" ON "public"."push_subscriptions" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));
CREATE POLICY "push_subscriptions_owner_insert" ON "public"."push_subscriptions" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "push_subscriptions_owner_update" ON "public"."push_subscriptions" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "push_subscriptions_owner_delete" ON "public"."push_subscriptions" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));
CREATE POLICY "taj_neighborhood_catalog_authenticated_read" ON "public"."taj_neighborhood_catalog" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);
CREATE POLICY "taj_neighborhood_aliases_authenticated_read" ON "public"."taj_neighborhood_aliases" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

-- Schema grants
GRANT USAGE ON SCHEMA "public" TO "pg_database_owner";
GRANT USAGE ON SCHEMA "private" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "private" TO "service_role";
GRANT USAGE ON SCHEMA "public" TO "service_role";
GRANT USAGE ON SCHEMA "private" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO PUBLIC;

-- Table and view grants
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."taj_sales_monthly_summary" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."taj_product_sales_summary" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."taj_visit_summary" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."daily_missions" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."daily_missions" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."mission_stops" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."mission_stops" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."customer_followups" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."customer_followups" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."invoices" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."invoices" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."invoice_items" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."invoice_items" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."dashboard_modules" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."taj_management_overview" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."growth_progress_overview" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."generated_documents" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."generated_documents" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."activity_logs" TO "service_role";
GRANT SELECT ON TABLE "public"."activity_logs" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."customer_contacts" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."customer_contacts" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."organizations" TO "service_role";
GRANT SELECT ON TABLE "public"."organizations" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."territories" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."territories" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."products" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."products" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."product_price_versions" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."product_price_versions" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."cafes" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."cafes" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."profiles" TO "service_role";
GRANT SELECT ON TABLE "public"."profiles" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."organization_members" TO "service_role";
GRANT SELECT ON TABLE "public"."organization_members" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_supplier_quotes" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_supplier_quotes" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_suppliers" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_suppliers" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_accounts" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_accounts" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_evidence" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_evidence" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_followups" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_followups" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_opportunities" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_opportunities" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_proposals" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_proposals" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_requirements" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_requirements" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_strategy_settings" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_strategy_settings" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_contracts" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_contracts" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_pipeline_summary" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_pipeline_summary" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."dashboard_workflows" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_priority_accounts" TO "service_role";
GRANT SELECT ON TABLE "public"."alfa_priority_accounts" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."growth_health_logs" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."growth_health_logs" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."growth_workouts" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."growth_workouts" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."growth_finance_entries" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."growth_finance_entries" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."growth_days" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."growth_days" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."growth_learning_sessions" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."growth_learning_sessions" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."growth_actions" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."growth_actions" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."growth_habits" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."growth_habits" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."daily_tasks" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."daily_tasks" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."growth_habit_logs" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."growth_habit_logs" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."growth_goals" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."growth_goals" TO "authenticated";
GRANT SELECT ON TABLE "private"."backup_events" TO "service_role";
GRANT INSERT, SELECT, UPDATE ON TABLE "private"."backup_archives" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."operation_events" TO "service_role";
GRANT INSERT, SELECT ON TABLE "public"."operation_events" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_password_recovery" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."alfa_password_recovery_attempts" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."daily_operation_reports" TO "service_role";
GRANT SELECT ON TABLE "public"."daily_operation_reports" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."followup_notifications" TO "service_role";
GRANT INSERT, SELECT ON TABLE "public"."followup_notifications" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."notifications" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."notifications" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."push_subscriptions" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."push_subscriptions" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."taj_crm_visit_reports_default" TO "service_role";
GRANT SELECT ON TABLE "public"."taj_crm_visit_reports_default" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."mission_requirements" TO "service_role";
GRANT INSERT, SELECT, UPDATE ON TABLE "public"."mission_requirements" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."visit_reports" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE ON TABLE "public"."visit_reports" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."taj_neighborhood_catalog" TO "service_role";
GRANT SELECT ON TABLE "public"."taj_neighborhood_catalog" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."taj_neighborhood_aliases" TO "service_role";
GRANT SELECT ON TABLE "public"."taj_neighborhood_aliases" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."territory_neighborhoods" TO "service_role";
GRANT INSERT, SELECT, UPDATE ON TABLE "public"."territory_neighborhoods" TO "authenticated";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."dashboard_config" TO "service_role";
GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."operational_missions" TO "service_role";
GRANT INSERT, SELECT, UPDATE ON TABLE "public"."operational_missions" TO "authenticated";

GRANT INSERT, SELECT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER ON TABLE "public"."pdf_worker_config" TO "service_role";

-- Function execution grants
REVOKE ALL ON FUNCTION queue_pdf_for_daily_mission() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_daily_mission() TO "service_role";
REVOKE ALL ON FUNCTION set_updated_at() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION set_updated_at() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_for_contact() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_contact() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_for_invoice() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_invoice() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_for_visit() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_visit() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_for_operational_mission() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_operational_mission() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_for_growth_day() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_growth_day() TO "service_role";
REVOKE ALL ON FUNCTION recalculate_invoice_totals() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION recalculate_invoice_totals() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_for_cafe() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_cafe() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_for_territory() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_territory() TO "service_role";
REVOKE ALL ON FUNCTION refresh_growth_day_progress() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION refresh_growth_day_progress() TO "service_role";
REVOKE ALL ON FUNCTION notify_operational_mission_changes() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION notify_operational_mission_changes() TO "service_role";
REVOKE ALL ON FUNCTION private.enqueue_pdf_worker() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION private.enqueue_pdf_worker() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_for_growth_action() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_growth_action() TO "service_role";
REVOKE ALL ON FUNCTION private.is_org_member(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION private.is_org_member(uuid) TO "authenticated";
REVOKE ALL ON FUNCTION private.can_write_org(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION private.can_write_org(uuid) TO "authenticated";
REVOKE ALL ON FUNCTION private.can_manage_org(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION private.can_manage_org(uuid) TO "authenticated";
REVOKE ALL ON FUNCTION private.prevent_organization_change() FROM PUBLIC;
REVOKE ALL ON FUNCTION private.set_actor_columns() FROM PUBLIC;
REVOKE ALL ON FUNCTION private.write_audit_event() FROM PUBLIC;
REVOKE ALL ON FUNCTION private.bootstrap_owner_from_auth() FROM PUBLIC;
REVOKE ALL ON FUNCTION queue_pdf_for_product() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_product() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_for_product_price() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_product_price() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_for_daily_task() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_daily_task() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_for_customer_followup() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_for_customer_followup() TO "service_role";
REVOKE ALL ON FUNCTION queue_pdf_document(text,uuid,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION queue_pdf_document(text,uuid,text) TO "service_role";
REVOKE ALL ON FUNCTION private.capture_backup_event() FROM PUBLIC;
REVOKE ALL ON FUNCTION alfa_dragon_export_backup_events(timestamp with time zone,timestamp with time zone,integer,integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_export_backup_events(timestamp with time zone,timestamp with time zone,integer,integer) TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_register_dropbox_copy(uuid,text,text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_register_dropbox_copy(uuid,text,text,text) TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_register_backup_archive(date,text,text,bigint,text,integer,integer,timestamp with time zone,timestamp with time zone,jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_register_backup_archive(date,text,text,bigint,text,integer,integer,timestamp with time zone,timestamp with time zone,jsonb) TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_register_storage_archive(date,text,text,bigint,text,jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_register_storage_archive(date,text,text,bigint,text,jsonb) TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_validate_backup_token(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_validate_backup_token(text) TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_latest_backup_cursor() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_latest_backup_cursor() TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_commit_crm_visit(uuid,uuid,uuid,jsonb,uuid,jsonb,uuid,jsonb,boolean,jsonb,jsonb,jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_commit_crm_visit(uuid,uuid,uuid,jsonb,uuid,jsonb,uuid,jsonb,boolean,jsonb,jsonb,jsonb) TO "service_role";
GRANT EXECUTE ON FUNCTION alfa_dragon_commit_crm_visit(uuid,uuid,uuid,jsonb,uuid,jsonb,uuid,jsonb,boolean,jsonb,jsonb,jsonb) TO "authenticated";
REVOKE ALL ON FUNCTION alfa_dragon_create_dropbox_oauth_session(text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_create_dropbox_oauth_session(text,text) TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_consume_dropbox_oauth_session(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_consume_dropbox_oauth_session(text) TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_register_database_archive(date,text,text,bigint,text,jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_register_database_archive(date,text,text,bigint,text,jsonb) TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_store_dropbox_connection(text,text,text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_store_dropbox_connection(text,text,text,text) TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_get_dropbox_credentials() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_get_dropbox_credentials() TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_store_dropbox_app_key(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_store_dropbox_app_key(text) TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_get_dropbox_status() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_get_dropbox_status() TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_consume_dropbox_setup_token(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_consume_dropbox_setup_token(text) TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_get_dropbox_app_key() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_get_dropbox_app_key() TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_list_pending_dropbox_archives() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_list_pending_dropbox_archives() TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_list_unverified_dropbox_archives() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_list_unverified_dropbox_archives() TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_dispatch_due_followups() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_dispatch_due_followups() TO "service_role";
GRANT EXECUTE ON FUNCTION crm_sync_cafe_cooperation_status() TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_check_daily_backup_health() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_check_daily_backup_health() TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_export_database_snapshot() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_export_database_snapshot() TO "service_role";
GRANT EXECUTE ON FUNCTION alfa_dragon_prevent_duplicate_cafe() TO "service_role";
REVOKE ALL ON FUNCTION alfa_dragon_find_cafe_candidates(uuid,text,text,text,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_find_cafe_candidates(uuid,text,text,text,uuid) TO "service_role";
GRANT EXECUTE ON FUNCTION alfa_dragon_find_cafe_candidates(uuid,text,text,text,uuid) TO "authenticated";
REVOKE ALL ON FUNCTION alfa_dragon_normalize_cafe_identity(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_normalize_cafe_identity(text) TO "service_role";
GRANT EXECUTE ON FUNCTION alfa_dragon_normalize_cafe_identity(text) TO "authenticated";
REVOKE ALL ON FUNCTION alfa_dragon_finalize_crm_draft(uuid,uuid,uuid,uuid,jsonb,jsonb,jsonb,boolean,jsonb,jsonb) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION alfa_dragon_finalize_crm_draft(uuid,uuid,uuid,uuid,jsonb,jsonb,jsonb,boolean,jsonb,jsonb) TO "service_role";
GRANT EXECUTE ON FUNCTION alfa_dragon_finalize_crm_draft(uuid,uuid,uuid,uuid,jsonb,jsonb,jsonb,boolean,jsonb,jsonb) TO "authenticated";
REVOKE ALL ON FUNCTION assign_taj_cafe_code() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION assign_taj_cafe_code() TO "service_role";
