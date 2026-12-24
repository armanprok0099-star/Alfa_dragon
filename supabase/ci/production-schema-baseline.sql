-- Schema-only CI baseline generated from verified ALFA DRAGON logical snapshot metadata (2026-12-23).
-- No table rows, user records, tokens, worker secrets, or auth credentials are included.
-- This fixture is for isolated CI schema validation only; never apply to production.
CREATE SCHEMA IF NOT EXISTS private;
CREATE SCHEMA IF NOT EXISTS extensions;
CREATE SCHEMA IF NOT EXISTS vault;

CREATE SCHEMA IF NOT EXISTS "pg_catalog";
CREATE EXTENSION IF NOT EXISTS "pg_cron" WITH SCHEMA "pg_catalog";

CREATE SCHEMA IF NOT EXISTS "extensions";
CREATE EXTENSION IF NOT EXISTS "pg_net" WITH SCHEMA "extensions";

CREATE SCHEMA IF NOT EXISTS "extensions";
CREATE EXTENSION IF NOT EXISTS "pg_trgm" WITH SCHEMA "extensions";

CREATE SCHEMA IF NOT EXISTS "extensions";
CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";

CREATE SCHEMA IF NOT EXISTS "extensions";
CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";

CREATE SCHEMA IF NOT EXISTS "extensions";
CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";

CREATE SCHEMA IF NOT EXISTS "vault";
CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";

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
  "estimated_monthly_consumption_kg" numeric,
  "estimated_monthly_spend" numeric,
  "contact_status" text DEFAULT 'uncontacted'::text NOT NULL,
  "source_url" text,
  "source_notes" text,
  "priority_score" integer DEFAULT 0 NOT NULL,
  "next_action_at" timestamp with time zone,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "primary_contact_name" text,
  "primary_contact_role" text,
  "primary_contact_phone" text,
  "primary_contact_email" text
);

CREATE TABLE "public"."alfa_contracts" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "opportunity_id" uuid NOT NULL,
  "contract_code" text,
  "contract_title" text NOT NULL,
  "counterparty_reference" text,
  "status" text DEFAULT 'draft'::text NOT NULL,
  "contract_value" numeric,
  "currency" text DEFAULT 'TOMAN'::text NOT NULL,
  "signed_at" date,
  "starts_at" date,
  "ends_at" date,
  "renewal_notice_days" integer,
  "delivery_schedule" text,
  "payment_schedule" text,
  "performance_guarantee" numeric,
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
  "observed_quantity" numeric,
  "observed_value" numeric,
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
  "estimated_invoice_value" numeric,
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
  "id" bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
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
  "total_value" numeric,
  "currency" text DEFAULT 'TOMAN'::text NOT NULL,
  "gross_margin_percent" numeric,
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
  "estimated_monthly_quantity" numeric,
  "unit" text DEFAULT 'kg'::text NOT NULL,
  "estimated_unit_price" numeric,
  "target_unit_price" numeric,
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
  "geography" text DEFAULT 'Ú©Ù Ø§ÛØ±Ø§Ù'::text NOT NULL,
  "target_invoice_min" numeric DEFAULT 500000000 NOT NULL,
  "target_invoice_max" numeric DEFAULT 1000000000 NOT NULL,
  "currency" text DEFAULT 'TOMAN'::text NOT NULL,
  "customer_definition" text DEFAULT 'Ø³Ø§Ø²ÙØ§ÙâÙØ§Ø Ù¾ÛÙØ§ÙÚ©Ø§Ø±Ø§Ù Ù ÙØ¬ÙÙØ¹ÙâÙØ§Û Ø¯Ø§Ø±Ø§Û ÙØµØ±Ù Ø¨Ø§ÙØ§'::text NOT NULL,
  "sourcing_model" text DEFAULT 'ØªØ£ÙÛÙ Ø§Ø² Ø´Ø¨Ú©Ù ØªØ£ÙÛÙâÚ©ÙÙØ¯Ú¯Ø§Ù ØªØ£ÛÛØ¯Ø´Ø¯Ù'::text NOT NULL,
  "product_scope" text[] DEFAULT ARRAY['ÙÙÙÙ Ø±Ø³ØªâØ´Ø¯Ù'::text, 'ÙØ§ØªâÚØ§Ú©ÙØª Ù Ú©Ø§Ù¾ÙÚÛÙÙ'::text, 'ÙØ§Ø³Ø§ÙØ§ Ù ÚØ§Û Ú©Ø±Ú©'::text, 'ÙÙÙÙ ÙÙØ±Û Ù Ú©Ø§ÙÛâÙÛÚ©Ø³'::text, 'Ù¾ÙØ¯Ø±ÙØ§Û Ø§Ø®ØªØµØ§ØµÛ ÙÙØ´ÛØ¯ÙÛ'::text] NOT NULL,
  "qualification_rule" text DEFAULT 'ÙØ¬ÙØ¯ Ø´ÙØ§ÙØ¯ Ø®Ø±ÛØ¯/ÙØµØ±ÙØ ÙÛØ§Ø² ÙØ§Ø¨ÙâØªØ£ÙÛÙØ ÙØ³ÛØ± Ø¯Ø³ØªØ±Ø³Û Ø¨Ù ØªØµÙÛÙâÚ¯ÛØ±ÙØ¯Ù Ù Ø§ÙÚ©Ø§Ù Ø±Ø³ÛØ¯Ù Ø¨Ù ÙØ¨ÙØº ÙØ¯Ù'::text NOT NULL,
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
  "unit_price" numeric NOT NULL,
  "currency" text DEFAULT 'TOMAN'::text NOT NULL,
  "minimum_order_quantity" numeric,
  "lead_time_days" integer,
  "quote_valid_until" date,
  "shipping_cost" numeric,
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
  "monthly_consumption_kg" numeric,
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
  "updated_by" uuid,
  "report_payload" jsonb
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
  "daily_progress_percent" numeric DEFAULT 0 NOT NULL,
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
  "amount" numeric NOT NULL,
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
  "target_value" numeric,
  "current_value" numeric DEFAULT 0 NOT NULL,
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
  "sleep_hours" numeric,
  "water_ml" integer,
  "morning_mobility_done" boolean DEFAULT false NOT NULL,
  "exercise_done" boolean DEFAULT false NOT NULL,
  "notes" text,
  "created_by" uuid,
  "updated_by" uuid,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE "public"."growth_learning_mission_steps" (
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

CREATE TABLE "public"."growth_learning_missions" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid NOT NULL,
  "title" text NOT NULL,
  "skill" text NOT NULL,
  "current_level" text,
  "expected_result" text NOT NULL,
  "starts_on" date NOT NULL,
  "duration_days" integer NOT NULL,
  "deadline_on" date GENERATED ALWAYS AS ((starts_on + duration_days) - 1) STORED,
  "status" text DEFAULT 'active'::text NOT NULL,
  "created_by" uuid NOT NULL,
  "updated_by" uuid NOT NULL,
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
  "quantity" numeric NOT NULL,
  "unit" text DEFAULT 'kg'::text NOT NULL,
  "unit_price" numeric NOT NULL,
  "line_total" numeric GENERATED ALWAYS AS (round((quantity * unit_price), 2)) STORED,
  "sort_order" integer DEFAULT 0 NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "organization_id" uuid NOT NULL,
  "created_by" uuid,
  "updated_by" uuid
);

CREATE TABLE "public"."invoices" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "invoice_number" bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
  "cafe_id" uuid,
  "customer_name_snapshot" text NOT NULL,
  "manager_name_snapshot" text,
  "phone_snapshot" text,
  "issue_date" date DEFAULT CURRENT_DATE NOT NULL,
  "delivery_date" date DEFAULT CURRENT_DATE NOT NULL,
  "status" text DEFAULT 'draft'::text NOT NULL,
  "currency" text,
  "subtotal" numeric DEFAULT 0 NOT NULL,
  "discount" numeric DEFAULT 0 NOT NULL,
  "tax" numeric DEFAULT 0 NOT NULL,
  "total" numeric DEFAULT 0 NOT NULL,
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
  "allocated_minutes" integer,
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
  "updated_by" uuid,
  "source_submodule" text,
  "source_record_type" text,
  "source_record_id" uuid,
  "assigned_to" uuid DEFAULT auth.uid(),
  "completion_outcome" text,
  "completion_confirmed_by" uuid,
  "completion_confirmed_at" timestamp with time zone,
  "overdue_alerted_at" timestamp with time zone,
  "escalated_alerted_at" timestamp with time zone,
  "planned_start_at" timestamp with time zone,
  "start_reminder_sent_at" timestamp with time zone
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
  "price_label" text DEFAULT 'ÙÛÙØª ÙØ±ÙØ´'::text NOT NULL,
  "unit" text DEFAULT 'kg'::text NOT NULL,
  "currency" text,
  "price" numeric NOT NULL,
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
  "arabica_percent" numeric,
  "robusta_percent" numeric,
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

CREATE TABLE "public"."push_worker_config" (
  "singleton" boolean DEFAULT true NOT NULL,
  "worker_token" text NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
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

CREATE TABLE "public"."user_devices" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid NOT NULL,
  "identity" text NOT NULL,
  "device_type" text DEFAULT 'other'::text NOT NULL,
  "device_label" text,
  "browser_name" text,
  "notification_permission" text DEFAULT 'default'::text NOT NULL,
  "push_enabled" boolean DEFAULT false NOT NULL,
  "file_picker_supported" boolean DEFAULT false NOT NULL,
  "directory_picker_supported" boolean DEFAULT false NOT NULL,
  "last_seen_at" timestamp with time zone DEFAULT now() NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL,
  "device_model" text
);

CREATE TABLE "public"."user_files" (
  "id" uuid DEFAULT gen_random_uuid() NOT NULL,
  "organization_id" uuid NOT NULL,
  "user_id" uuid NOT NULL,
  "device_identity" text NOT NULL,
  "file_name" text NOT NULL,
  "object_path" text NOT NULL,
  "mime_type" text,
  "size_bytes" bigint DEFAULT 0 NOT NULL,
  "uploaded_at" timestamp with time zone DEFAULT now() NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL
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
  "cooperation_status_note" text,
  "cafe_grade_snapshot" text,
  "territory_id" uuid,
  "territory_name_snapshot" text,
  "north_boundary_snapshot" text,
  "south_boundary_snapshot" text,
  "east_boundary_snapshot" text,
  "west_boundary_snapshot" text,
  "no_cooperation_followup_days" smallint
);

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

ALTER TABLE "private"."backup_archives" ADD CONSTRAINT "backup_archives_archive_date_archive_version_archive_type_key" UNIQUE (archive_date, archive_version, archive_type);

ALTER TABLE "private"."backup_archives" ADD CONSTRAINT "backup_archives_archive_type_check" CHECK (archive_type = ANY (ARRAY['operational_events'::text, 'logical_database_snapshot'::text, 'full_database'::text, 'storage_objects'::text]));

ALTER TABLE "private"."backup_archives" ADD CONSTRAINT "backup_archives_archive_version_check" CHECK (archive_version > 0);

ALTER TABLE "private"."backup_archives" ADD CONSTRAINT "backup_archives_event_count_check" CHECK (event_count >= 0);

ALTER TABLE "private"."backup_archives" ADD CONSTRAINT "backup_archives_pkey" PRIMARY KEY (archive_id);

ALTER TABLE "private"."backup_archives" ADD CONSTRAINT "backup_archives_size_bytes_check" CHECK (size_bytes IS NULL OR size_bytes >= 0);

ALTER TABLE "private"."backup_archives" ADD CONSTRAINT "backup_archives_status_check" CHECK (status = ANY (ARRAY['prepared'::text, 'uploaded'::text, 'verified'::text, 'failed'::text]));

ALTER TABLE "private"."backup_archives" ADD CONSTRAINT "backup_archives_table_count_check" CHECK (table_count >= 0);

ALTER TABLE "private"."backup_daily_health" ADD CONSTRAINT "backup_daily_health_pkey" PRIMARY KEY (archive_date);

ALTER TABLE "private"."backup_daily_health" ADD CONSTRAINT "backup_daily_health_status_check" CHECK (status = ANY (ARRAY['complete'::text, 'partial'::text]));

ALTER TABLE "private"."backup_events" ADD CONSTRAINT "backup_events_operation_check" CHECK (operation = ANY (ARRAY['INSERT'::text, 'UPDATE'::text, 'DELETE'::text, 'BASELINE'::text]));

ALTER TABLE "private"."backup_events" ADD CONSTRAINT "backup_events_pkey" PRIMARY KEY (event_id);

ALTER TABLE "private"."backup_external_copies" ADD CONSTRAINT "backup_external_copies_archive_id_fkey" FOREIGN KEY (archive_id) REFERENCES private.backup_archives(archive_id) ON DELETE CASCADE;

ALTER TABLE "private"."backup_external_copies" ADD CONSTRAINT "backup_external_copies_pkey" PRIMARY KEY (archive_id, provider);

ALTER TABLE "private"."backup_external_copies" ADD CONSTRAINT "backup_external_copies_provider_check" CHECK (provider = 'dropbox'::text);

ALTER TABLE "private"."backup_external_copies" ADD CONSTRAINT "backup_external_copies_status_check" CHECK (status = ANY (ARRAY['uploaded'::text, 'failed'::text]));

ALTER TABLE "private"."bootstrap_owner" ADD CONSTRAINT "bootstrap_owner_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "private"."bootstrap_owner" ADD CONSTRAINT "bootstrap_owner_owner_email_key" UNIQUE (owner_email);

ALTER TABLE "private"."bootstrap_owner" ADD CONSTRAINT "bootstrap_owner_pkey" PRIMARY KEY (organization_id);

ALTER TABLE "private"."dropbox_connection" ADD CONSTRAINT "dropbox_connection_pkey" PRIMARY KEY (singleton);

ALTER TABLE "private"."dropbox_connection" ADD CONSTRAINT "dropbox_connection_singleton_check" CHECK (singleton);

ALTER TABLE "private"."dropbox_oauth_sessions" ADD CONSTRAINT "dropbox_oauth_sessions_pkey" PRIMARY KEY (state);

ALTER TABLE "private"."dropbox_setup_tokens" ADD CONSTRAINT "dropbox_setup_tokens_pkey" PRIMARY KEY (token_hash);

ALTER TABLE "public"."activity_logs" ADD CONSTRAINT "activity_logs_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."activity_logs" ADD CONSTRAINT "activity_logs_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."activity_logs" ADD CONSTRAINT "activity_logs_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."activity_logs" ADD CONSTRAINT "activity_logs_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_account_type_check" CHECK (account_type = ANY (ARRAY['organization'::text, 'contractor'::text, 'distributor'::text, 'hotel_group'::text, 'catering'::text, 'government'::text, 'private_company'::text, 'other'::text]));

ALTER TABLE "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_contact_status_check" CHECK (contact_status = ANY (ARRAY['uncontacted'::text, 'identified'::text, 'contacted'::text, 'qualified'::text, 'disqualified'::text, 'active_customer'::text]));

ALTER TABLE "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);

ALTER TABLE "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_organization_id_id_key" UNIQUE (organization_id, id);

ALTER TABLE "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_organization_id_national_id_key" UNIQUE (organization_id, national_id);

ALTER TABLE "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."alfa_accounts" ADD CONSTRAINT "alfa_accounts_priority_score_check" CHECK (priority_score >= 0 AND priority_score <= 100);

ALTER TABLE "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_check" CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at >= starts_at);

ALTER TABLE "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);

ALTER TABLE "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_organization_id_id_key" UNIQUE (organization_id, id);

ALTER TABLE "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);

ALTER TABLE "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."alfa_contracts" ADD CONSTRAINT "alfa_contracts_status_check" CHECK (status = ANY (ARRAY['draft'::text, 'internal_approval'::text, 'submitted'::text, 'awarded'::text, 'signed'::text, 'active'::text, 'suspended'::text, 'completed'::text, 'terminated'::text, 'expired'::text]));

ALTER TABLE "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_evidence_type_check" CHECK (evidence_type = ANY (ARRAY['purchase_order'::text, 'invoice'::text, 'tender_notice'::text, 'contract_award'::text, 'supplier_record'::text, 'product_catalog'::text, 'website'::text, 'public_statement'::text, 'other'::text]));

ALTER TABLE "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_organization_id_account_id_fkey" FOREIGN KEY (organization_id, account_id) REFERENCES public.alfa_accounts(organization_id, id);

ALTER TABLE "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);

ALTER TABLE "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_organization_id_id_key" UNIQUE (organization_id, id);

ALTER TABLE "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);

ALTER TABLE "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."alfa_evidence" ADD CONSTRAINT "alfa_evidence_verification_status_check" CHECK (verification_status = ANY (ARRAY['unverified'::text, 'partially_verified'::text, 'verified'::text, 'rejected'::text]));

ALTER TABLE "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_channel_check" CHECK (channel = ANY (ARRAY['call'::text, 'email'::text, 'meeting'::text, 'visit'::text, 'messaging'::text, 'tender_portal'::text, 'other'::text]));

ALTER TABLE "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_organization_id_account_id_fkey" FOREIGN KEY (organization_id, account_id) REFERENCES public.alfa_accounts(organization_id, id);

ALTER TABLE "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);

ALTER TABLE "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_organization_id_id_key" UNIQUE (organization_id, id);

ALTER TABLE "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);

ALTER TABLE "public"."alfa_followups" ADD CONSTRAINT "alfa_followups_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_evidence_quality_check" CHECK (evidence_quality = ANY (ARRAY['unverified'::text, 'secondary'::text, 'documented'::text, 'confirmed'::text]));

ALTER TABLE "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_opportunity_type_check" CHECK (opportunity_type = ANY (ARRAY['supply_contract'::text, 'tender'::text, 'framework_agreement'::text, 'private_label'::text, 'recurring_supply'::text, 'other'::text]));

ALTER TABLE "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_organization_id_account_id_fkey" FOREIGN KEY (organization_id, account_id) REFERENCES public.alfa_accounts(organization_id, id);

ALTER TABLE "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);

ALTER TABLE "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_organization_id_id_key" UNIQUE (organization_id, id);

ALTER TABLE "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_probability_percent_check" CHECK (probability_percent >= 0 AND probability_percent <= 100);

ALTER TABLE "public"."alfa_opportunities" ADD CONSTRAINT "alfa_opportunities_stage_check" CHECK (stage = ANY (ARRAY['research'::text, 'qualified'::text, 'discovery'::text, 'supplier_check'::text, 'costing'::text, 'proposal'::text, 'negotiation'::text, 'won'::text, 'lost'::text, 'on_hold'::text]));

ALTER TABLE "public"."alfa_password_recovery" ADD CONSTRAINT "alfa_password_recovery_hash_iterations_check" CHECK (hash_iterations >= 200000);

ALTER TABLE "public"."alfa_password_recovery" ADD CONSTRAINT "alfa_password_recovery_pkey" PRIMARY KEY (user_id);

ALTER TABLE "public"."alfa_password_recovery" ADD CONSTRAINT "alfa_password_recovery_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."alfa_password_recovery_attempts" ADD CONSTRAINT "alfa_password_recovery_attempts_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);

ALTER TABLE "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_organization_id_id_key" UNIQUE (organization_id, id);

ALTER TABLE "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);

ALTER TABLE "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_proposal_type_check" CHECK (proposal_type = ANY (ARRAY['commercial'::text, 'technical'::text, 'final_offer'::text, 'contract_draft'::text]));

ALTER TABLE "public"."alfa_proposals" ADD CONSTRAINT "alfa_proposals_status_check" CHECK (status = ANY (ARRAY['draft'::text, 'internal_review'::text, 'approved'::text, 'sent'::text, 'revised'::text, 'accepted'::text, 'rejected'::text, 'expired'::text]));

ALTER TABLE "public"."alfa_requirements" ADD CONSTRAINT "alfa_requirements_certainty_check" CHECK (certainty = ANY (ARRAY['estimated'::text, 'customer_stated'::text, 'documented'::text, 'confirmed'::text]));

ALTER TABLE "public"."alfa_requirements" ADD CONSTRAINT "alfa_requirements_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);

ALTER TABLE "public"."alfa_requirements" ADD CONSTRAINT "alfa_requirements_organization_id_id_key" UNIQUE (organization_id, id);

ALTER TABLE "public"."alfa_requirements" ADD CONSTRAINT "alfa_requirements_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);

ALTER TABLE "public"."alfa_requirements" ADD CONSTRAINT "alfa_requirements_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."alfa_strategy_settings" ADD CONSTRAINT "alfa_strategy_settings_check" CHECK (target_invoice_max >= target_invoice_min);

ALTER TABLE "public"."alfa_strategy_settings" ADD CONSTRAINT "alfa_strategy_settings_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);

ALTER TABLE "public"."alfa_strategy_settings" ADD CONSTRAINT "alfa_strategy_settings_organization_id_id_key" UNIQUE (organization_id, id);

ALTER TABLE "public"."alfa_strategy_settings" ADD CONSTRAINT "alfa_strategy_settings_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);

ALTER TABLE "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_organization_id_id_key" UNIQUE (organization_id, id);

ALTER TABLE "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_organization_id_opportunity_id_fkey" FOREIGN KEY (organization_id, opportunity_id) REFERENCES public.alfa_opportunities(organization_id, id);

ALTER TABLE "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_organization_id_supplier_id_fkey" FOREIGN KEY (organization_id, supplier_id) REFERENCES public.alfa_suppliers(organization_id, id);

ALTER TABLE "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_quote_status_check" CHECK (quote_status = ANY (ARRAY['requested'::text, 'received'::text, 'under_review'::text, 'approved'::text, 'rejected'::text, 'expired'::text]));

ALTER TABLE "public"."alfa_supplier_quotes" ADD CONSTRAINT "alfa_supplier_quotes_unit_price_check" CHECK (unit_price >= 0::numeric);

ALTER TABLE "public"."alfa_suppliers" ADD CONSTRAINT "alfa_suppliers_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id);

ALTER TABLE "public"."alfa_suppliers" ADD CONSTRAINT "alfa_suppliers_organization_id_id_key" UNIQUE (organization_id, id);

ALTER TABLE "public"."alfa_suppliers" ADD CONSTRAINT "alfa_suppliers_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."alfa_suppliers" ADD CONSTRAINT "alfa_suppliers_supplier_type_check" CHECK (supplier_type = ANY (ARRAY['manufacturer'::text, 'roaster'::text, 'wholesaler'::text, 'importer'::text, 'distributor'::text, 'logistics'::text, 'other'::text]));

ALTER TABLE "public"."alfa_suppliers" ADD CONSTRAINT "alfa_suppliers_verification_status_check" CHECK (verification_status = ANY (ARRAY['unverified'::text, 'contacted'::text, 'verified'::text, 'approved'::text, 'blocked'::text]));

ALTER TABLE "public"."cafes" ADD CONSTRAINT "cafes_cooperation_status_check" CHECK (cooperation_status = ANY (ARRAY['active'::text, 'negotiation'::text, 'near_purchase'::text, 'temporarily_paused'::text, 'unsuccessful'::text]));

ALTER TABLE "public"."cafes" ADD CONSTRAINT "cafes_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."cafes" ADD CONSTRAINT "cafes_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."cafes" ADD CONSTRAINT "cafes_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."cafes" ADD CONSTRAINT "cafes_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."cafes" ADD CONSTRAINT "cafes_status_check" CHECK (status = ANY (ARRAY['active'::text, 'prospect'::text, 'inactive'::text, 'archived'::text]));

ALTER TABLE "public"."cafes" ADD CONSTRAINT "cafes_territory_id_fkey" FOREIGN KEY (territory_id) REFERENCES public.territories(id) ON DELETE SET NULL;

ALTER TABLE "public"."cafes" ADD CONSTRAINT "cafes_territory_org_fkey" FOREIGN KEY (territory_id, organization_id) REFERENCES public.territories(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."cafes" ADD CONSTRAINT "cafes_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_cafe_id_fkey" FOREIGN KEY (cafe_id) REFERENCES public.cafes(id) ON DELETE CASCADE;

ALTER TABLE "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_cafe_org_fkey" FOREIGN KEY (cafe_id, organization_id) REFERENCES public.cafes(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_contact_role_check" CHECK (contact_role = ANY (ARRAY['manager'::text, 'purchasing'::text, 'other'::text]));

ALTER TABLE "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."customer_contacts" ADD CONSTRAINT "customer_contacts_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."customer_followups" ADD CONSTRAINT "customer_followups_cafe_id_fkey" FOREIGN KEY (cafe_id) REFERENCES public.cafes(id) ON DELETE CASCADE;

ALTER TABLE "public"."customer_followups" ADD CONSTRAINT "customer_followups_cafe_org_fkey" FOREIGN KEY (cafe_id, organization_id) REFERENCES public.cafes(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."customer_followups" ADD CONSTRAINT "customer_followups_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."customer_followups" ADD CONSTRAINT "customer_followups_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."customer_followups" ADD CONSTRAINT "customer_followups_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."customer_followups" ADD CONSTRAINT "customer_followups_status_check" CHECK (status = ANY (ARRAY['open'::text, 'done'::text, 'cancelled'::text]));

ALTER TABLE "public"."customer_followups" ADD CONSTRAINT "customer_followups_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."customer_followups" ADD CONSTRAINT "customer_followups_visit_report_id_fkey" FOREIGN KEY (visit_report_id) REFERENCES public.visit_reports(id) ON DELETE SET NULL;

ALTER TABLE "public"."customer_followups" ADD CONSTRAINT "customer_followups_visit_report_org_fkey" FOREIGN KEY (visit_report_id, organization_id) REFERENCES public.visit_reports(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."daily_missions" ADD CONSTRAINT "daily_missions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."daily_missions" ADD CONSTRAINT "daily_missions_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."daily_missions" ADD CONSTRAINT "daily_missions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."daily_missions" ADD CONSTRAINT "daily_missions_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."daily_missions" ADD CONSTRAINT "daily_missions_status_check" CHECK (status = ANY (ARRAY['planned'::text, 'in_progress'::text, 'completed'::text, 'cancelled'::text]));

ALTER TABLE "public"."daily_missions" ADD CONSTRAINT "daily_missions_territory_id_fkey" FOREIGN KEY (territory_id) REFERENCES public.territories(id) ON DELETE SET NULL;

ALTER TABLE "public"."daily_missions" ADD CONSTRAINT "daily_missions_territory_org_fkey" FOREIGN KEY (territory_id, organization_id) REFERENCES public.territories(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."daily_missions" ADD CONSTRAINT "daily_missions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."daily_operation_reports" ADD CONSTRAINT "daily_operation_reports_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."daily_operation_reports" ADD CONSTRAINT "daily_operation_reports_organization_id_report_date_key" UNIQUE (organization_id, report_date);

ALTER TABLE "public"."daily_operation_reports" ADD CONSTRAINT "daily_operation_reports_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."daily_operation_reports" ADD CONSTRAINT "daily_operation_reports_status_check" CHECK (status = ANY (ARRAY['queued'::text, 'processing'::text, 'complete'::text, 'partial'::text, 'failed'::text]));

ALTER TABLE "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_growth_day_id_fkey" FOREIGN KEY (growth_day_id) REFERENCES public.growth_days(id) ON DELETE CASCADE;

ALTER TABLE "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_growth_day_org_fkey" FOREIGN KEY (growth_day_id, organization_id) REFERENCES public.growth_days(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_growth_day_org_user_fk" FOREIGN KEY (growth_day_id, organization_id, user_id) REFERENCES public.growth_days(id, organization_id, user_id) ON DELETE CASCADE;

ALTER TABLE "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."daily_tasks" ADD CONSTRAINT "daily_tasks_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."dashboard_config" ADD CONSTRAINT "dashboard_config_config_check" CHECK (jsonb_typeof(config) = 'object'::text);

ALTER TABLE "public"."dashboard_config" ADD CONSTRAINT "dashboard_config_config_version_check" CHECK (config_version > 0);

ALTER TABLE "public"."dashboard_config" ADD CONSTRAINT "dashboard_config_pkey" PRIMARY KEY (singleton);

ALTER TABLE "public"."dashboard_config" ADD CONSTRAINT "dashboard_config_singleton_check" CHECK (singleton);

ALTER TABLE "public"."dashboard_config" ADD CONSTRAINT "dashboard_config_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id);

ALTER TABLE "public"."dashboard_modules" ADD CONSTRAINT "dashboard_modules_module_key_key" UNIQUE (module_key);

ALTER TABLE "public"."dashboard_modules" ADD CONSTRAINT "dashboard_modules_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_module_key_fkey" FOREIGN KEY (module_key) REFERENCES public.dashboard_modules(module_key) ON UPDATE CASCADE ON DELETE CASCADE;

ALTER TABLE "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_navigation_mode_check" CHECK (navigation_mode = 'in_place'::text);

ALTER TABLE "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_pkey" PRIMARY KEY (module_key);

ALTER TABLE "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_workflow_check" CHECK (jsonb_typeof(workflow) = 'object'::text);

ALTER TABLE "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_workflow_version_check" CHECK (workflow_version > 0);

ALTER TABLE "public"."dashboard_workflows" ADD CONSTRAINT "dashboard_workflows_write_policy_check" CHECK (write_policy = ANY (ARRAY['confirm'::text, 'read_only'::text]));

ALTER TABLE "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_followup_id_fkey" FOREIGN KEY (followup_id) REFERENCES public.customer_followups(id) ON DELETE CASCADE;

ALTER TABLE "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_followup_id_recipient_id_scheduled_f_key" UNIQUE (followup_id, recipient_id, scheduled_for);

ALTER TABLE "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_recipient_id_fkey" FOREIGN KEY (recipient_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."followup_notifications" ADD CONSTRAINT "followup_notifications_status_check" CHECK (status = ANY (ARRAY['pending'::text, 'delivered'::text, 'dismissed'::text, 'failed'::text]));

ALTER TABLE "public"."generated_documents" ADD CONSTRAINT "generated_documents_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."generated_documents" ADD CONSTRAINT "generated_documents_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."generated_documents" ADD CONSTRAINT "generated_documents_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."generated_documents" ADD CONSTRAINT "generated_documents_record_type_check" CHECK (record_type = ANY (ARRAY['cafe'::text, 'customer_contact'::text, 'territory'::text, 'product'::text, 'product_price'::text, 'daily_mission'::text, 'invoice'::text, 'visit_report'::text, 'operational_mission'::text, 'growth_day'::text, 'growth_action'::text, 'daily_task'::text, 'customer_followup'::text, 'section_report'::text]));

ALTER TABLE "public"."generated_documents" ADD CONSTRAINT "generated_documents_status_check" CHECK (status = ANY (ARRAY['pending'::text, 'ready'::text, 'failed'::text]));

ALTER TABLE "public"."generated_documents" ADD CONSTRAINT "generated_documents_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_actions" ADD CONSTRAINT "growth_actions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_actions" ADD CONSTRAINT "growth_actions_growth_day_id_fkey" FOREIGN KEY (growth_day_id) REFERENCES public.growth_days(id) ON DELETE CASCADE;

ALTER TABLE "public"."growth_actions" ADD CONSTRAINT "growth_actions_growth_day_org_fkey" FOREIGN KEY (growth_day_id, organization_id) REFERENCES public.growth_days(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_actions" ADD CONSTRAINT "growth_actions_growth_day_org_user_fk" FOREIGN KEY (growth_day_id, organization_id, user_id) REFERENCES public.growth_days(id, organization_id, user_id) ON DELETE CASCADE;

ALTER TABLE "public"."growth_actions" ADD CONSTRAINT "growth_actions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_actions" ADD CONSTRAINT "growth_actions_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."growth_actions" ADD CONSTRAINT "growth_actions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_actions" ADD CONSTRAINT "growth_actions_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."growth_days" ADD CONSTRAINT "growth_days_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_days" ADD CONSTRAINT "growth_days_daily_progress_percent_check" CHECK (daily_progress_percent >= 0::numeric AND daily_progress_percent <= 100::numeric);

ALTER TABLE "public"."growth_days" ADD CONSTRAINT "growth_days_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."growth_days" ADD CONSTRAINT "growth_days_id_org_user_unique" UNIQUE (id, organization_id, user_id);

ALTER TABLE "public"."growth_days" ADD CONSTRAINT "growth_days_org_user_date_unique" UNIQUE (organization_id, user_id, growth_date);

ALTER TABLE "public"."growth_days" ADD CONSTRAINT "growth_days_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_days" ADD CONSTRAINT "growth_days_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."growth_days" ADD CONSTRAINT "growth_days_status_check" CHECK (status = ANY (ARRAY['planned'::text, 'in_progress'::text, 'completed'::text]));

ALTER TABLE "public"."growth_days" ADD CONSTRAINT "growth_days_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_days" ADD CONSTRAINT "growth_days_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_amount_check" CHECK (amount > 0::numeric);

ALTER TABLE "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_currency_check" CHECK (length(btrim(currency)) > 0);

ALTER TABLE "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_entry_type_check" CHECK (entry_type = ANY (ARRAY['income'::text, 'expense'::text, 'saving'::text, 'debt_payment'::text]));

ALTER TABLE "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_finance_entries" ADD CONSTRAINT "growth_finance_entries_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."growth_goals" ADD CONSTRAINT "growth_goals_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_goals" ADD CONSTRAINT "growth_goals_dates_check" CHECK (target_date IS NULL OR target_date >= starts_on);

ALTER TABLE "public"."growth_goals" ADD CONSTRAINT "growth_goals_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."growth_goals" ADD CONSTRAINT "growth_goals_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_goals" ADD CONSTRAINT "growth_goals_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."growth_goals" ADD CONSTRAINT "growth_goals_status_check" CHECK (status = ANY (ARRAY['active'::text, 'paused'::text, 'completed'::text, 'abandoned'::text]));

ALTER TABLE "public"."growth_goals" ADD CONSTRAINT "growth_goals_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_goals" ADD CONSTRAINT "growth_goals_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_habit_day_unique" UNIQUE (habit_id, log_date);

ALTER TABLE "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_habit_user_org_fk" FOREIGN KEY (habit_id, organization_id, user_id) REFERENCES public.growth_habits(id, organization_id, user_id) ON DELETE CASCADE;

ALTER TABLE "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_status_check" CHECK (status = ANY (ARRAY['done'::text, 'partial'::text, 'skipped'::text]));

ALTER TABLE "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_habit_logs" ADD CONSTRAINT "growth_habit_logs_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."growth_habits" ADD CONSTRAINT "growth_habits_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_habits" ADD CONSTRAINT "growth_habits_dates_check" CHECK (ends_on IS NULL OR ends_on >= starts_on);

ALTER TABLE "public"."growth_habits" ADD CONSTRAINT "growth_habits_id_org_user_unique" UNIQUE (id, organization_id, user_id);

ALTER TABLE "public"."growth_habits" ADD CONSTRAINT "growth_habits_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_habits" ADD CONSTRAINT "growth_habits_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."growth_habits" ADD CONSTRAINT "growth_habits_target_per_week_check" CHECK (target_per_week >= 1 AND target_per_week <= 7);

ALTER TABLE "public"."growth_habits" ADD CONSTRAINT "growth_habits_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_habits" ADD CONSTRAINT "growth_habits_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_energy_score_check" CHECK (energy_score >= 1 AND energy_score <= 10);

ALTER TABLE "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_sleep_hours_check" CHECK (sleep_hours >= 0::numeric AND sleep_hours <= 24::numeric);

ALTER TABLE "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_user_day_unique" UNIQUE (organization_id, user_id, log_date);

ALTER TABLE "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."growth_health_logs" ADD CONSTRAINT "growth_health_logs_water_ml_check" CHECK (water_ml >= 0 AND water_ml <= 20000);

ALTER TABLE "public"."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_acceptance_criteria_check" CHECK (length(btrim(acceptance_criteria)) >= 3 AND length(btrim(acceptance_criteria)) <= 2000);

ALTER TABLE "public"."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_check" CHECK (status <> 'rejected'::text OR length(btrim(COALESCE(rejection_reason, ''::text))) >= 3);

ALTER TABLE "public"."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_mission_id_fkey" FOREIGN KEY (mission_id) REFERENCES public.growth_learning_missions(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_mission_id_step_order_key" UNIQUE (mission_id, step_order);

ALTER TABLE "public"."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_reviewed_by_fkey" FOREIGN KEY (reviewed_by) REFERENCES auth.users(id);

ALTER TABLE "public"."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_status_check" CHECK (status = ANY (ARRAY['pending'::text, 'in_progress'::text, 'submitted'::text, 'accepted'::text, 'rejected'::text]));

ALTER TABLE "public"."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_step_order_check" CHECK (step_order > 0);

ALTER TABLE "public"."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_title_check" CHECK (length(btrim(title)) >= 2 AND length(btrim(title)) <= 240);

ALTER TABLE "public"."growth_learning_mission_steps" ADD CONSTRAINT "growth_learning_mission_steps_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id);

ALTER TABLE "public"."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_duration_days_check" CHECK (duration_days >= 1 AND duration_days <= 3650);

ALTER TABLE "public"."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_expected_result_check" CHECK (length(btrim(expected_result)) >= 5 AND length(btrim(expected_result)) <= 3000);

ALTER TABLE "public"."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_skill_check" CHECK (length(btrim(skill)) >= 2 AND length(btrim(skill)) <= 120);

ALTER TABLE "public"."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_status_check" CHECK (status = ANY (ARRAY['active'::text, 'paused'::text, 'completed'::text, 'abandoned'::text]));

ALTER TABLE "public"."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_title_check" CHECK (length(btrim(title)) >= 3 AND length(btrim(title)) <= 180);

ALTER TABLE "public"."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id);

ALTER TABLE "public"."growth_learning_missions" ADD CONSTRAINT "growth_learning_missions_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_duration_minutes_check" CHECK (duration_minutes > 0);

ALTER TABLE "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_learning_sessions" ADD CONSTRAINT "growth_learning_sessions_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_duration_minutes_check" CHECK (duration_minutes > 0);

ALTER TABLE "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_exercises_check" CHECK (jsonb_typeof(exercises) = 'array'::text);

ALTER TABLE "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_intensity_check" CHECK (intensity = ANY (ARRAY['light'::text, 'moderate'::text, 'high'::text]));

ALTER TABLE "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."growth_workouts" ADD CONSTRAINT "growth_workouts_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."invoice_items" ADD CONSTRAINT "invoice_items_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."invoice_items" ADD CONSTRAINT "invoice_items_invoice_id_fkey" FOREIGN KEY (invoice_id) REFERENCES public.invoices(id) ON DELETE CASCADE;

ALTER TABLE "public"."invoice_items" ADD CONSTRAINT "invoice_items_invoice_org_fkey" FOREIGN KEY (invoice_id, organization_id) REFERENCES public.invoices(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."invoice_items" ADD CONSTRAINT "invoice_items_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."invoice_items" ADD CONSTRAINT "invoice_items_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."invoice_items" ADD CONSTRAINT "invoice_items_product_id_fkey" FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;

ALTER TABLE "public"."invoice_items" ADD CONSTRAINT "invoice_items_product_org_fkey" FOREIGN KEY (product_id, organization_id) REFERENCES public.products(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."invoice_items" ADD CONSTRAINT "invoice_items_quantity_check" CHECK (quantity > 0::numeric);

ALTER TABLE "public"."invoice_items" ADD CONSTRAINT "invoice_items_unit_price_check" CHECK (unit_price >= 0::numeric);

ALTER TABLE "public"."invoice_items" ADD CONSTRAINT "invoice_items_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."invoices" ADD CONSTRAINT "invoices_cafe_id_fkey" FOREIGN KEY (cafe_id) REFERENCES public.cafes(id) ON DELETE SET NULL;

ALTER TABLE "public"."invoices" ADD CONSTRAINT "invoices_cafe_org_fkey" FOREIGN KEY (cafe_id, organization_id) REFERENCES public.cafes(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."invoices" ADD CONSTRAINT "invoices_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."invoices" ADD CONSTRAINT "invoices_discount_check" CHECK (discount >= 0::numeric);

ALTER TABLE "public"."invoices" ADD CONSTRAINT "invoices_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."invoices" ADD CONSTRAINT "invoices_invoice_number_key" UNIQUE (invoice_number);

ALTER TABLE "public"."invoices" ADD CONSTRAINT "invoices_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."invoices" ADD CONSTRAINT "invoices_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."invoices" ADD CONSTRAINT "invoices_status_check" CHECK (status = ANY (ARRAY['draft'::text, 'final'::text, 'void'::text]));

ALTER TABLE "public"."invoices" ADD CONSTRAINT "invoices_tax_check" CHECK (tax >= 0::numeric);

ALTER TABLE "public"."invoices" ADD CONSTRAINT "invoices_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_mission_org_fkey" FOREIGN KEY (operational_mission_id, organization_id) REFERENCES public.operational_missions(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_operational_mission_id_fkey" FOREIGN KEY (operational_mission_id) REFERENCES public.operational_missions(id) ON DELETE CASCADE;

ALTER TABLE "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."mission_requirements" ADD CONSTRAINT "mission_requirements_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_cafe_id_fkey" FOREIGN KEY (cafe_id) REFERENCES public.cafes(id) ON DELETE SET NULL;

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_cafe_org_fkey" FOREIGN KEY (cafe_id, organization_id) REFERENCES public.cafes(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_mission_id_fkey" FOREIGN KEY (mission_id) REFERENCES public.daily_missions(id) ON DELETE CASCADE;

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_mission_id_stop_number_key" UNIQUE (mission_id, stop_number);

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_mission_org_fkey" FOREIGN KEY (mission_id, organization_id) REFERENCES public.daily_missions(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_status_check" CHECK (status = ANY (ARRAY['pending'::text, 'visited'::text, 'skipped'::text]));

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_stop_number_check" CHECK (stop_number >= 1 AND stop_number <= 20);

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_stop_type_check" CHECK (stop_type = ANY (ARRAY['new'::text, 'existing'::text]));

ALTER TABLE "public"."mission_stops" ADD CONSTRAINT "mission_stops_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."notifications" ADD CONSTRAINT "notifications_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."notifications" ADD CONSTRAINT "notifications_notification_type_check" CHECK (notification_type = ANY (ARRAY['info'::text, 'reminder'::text, 'warning'::text, 'success'::text]));

ALTER TABLE "public"."notifications" ADD CONSTRAINT "notifications_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."notifications" ADD CONSTRAINT "notifications_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."notifications" ADD CONSTRAINT "notifications_recipient_id_fkey" FOREIGN KEY (recipient_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."notifications" ADD CONSTRAINT "notifications_source_module_check" CHECK (source_module = ANY (ARRAY['taj'::text, 'alfa'::text, 'growth'::text, 'system'::text]));

ALTER TABLE "public"."notifications" ADD CONSTRAINT "notifications_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."operation_events" ADD CONSTRAINT "operation_events_actor_id_fkey" FOREIGN KEY (actor_id) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."operation_events" ADD CONSTRAINT "operation_events_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."operation_events" ADD CONSTRAINT "operation_events_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."operation_events" ADD CONSTRAINT "operation_events_result_status_check" CHECK (result_status = ANY (ARRAY['recorded'::text, 'succeeded'::text, 'failed'::text, 'cancelled'::text]));

ALTER TABLE "public"."operational_missions" ADD CONSTRAINT "operational_missions_allocated_minutes_check" CHECK (allocated_minutes IS NULL OR allocated_minutes > 0);

ALTER TABLE "public"."operational_missions" ADD CONSTRAINT "operational_missions_assigned_to_fkey" FOREIGN KEY (assigned_to) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."operational_missions" ADD CONSTRAINT "operational_missions_completion_confirmed_by_fkey" FOREIGN KEY (completion_confirmed_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."operational_missions" ADD CONSTRAINT "operational_missions_completion_outcome_check" CHECK (completion_outcome IS NULL OR (completion_outcome = ANY (ARRAY['success'::text, 'failure'::text])));

ALTER TABLE "public"."operational_missions" ADD CONSTRAINT "operational_missions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."operational_missions" ADD CONSTRAINT "operational_missions_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."operational_missions" ADD CONSTRAINT "operational_missions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."operational_missions" ADD CONSTRAINT "operational_missions_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."operational_missions" ADD CONSTRAINT "operational_missions_source_module_check" CHECK (source_module = ANY (ARRAY['taj'::text, 'alfa'::text, 'growth'::text]));

ALTER TABLE "public"."operational_missions" ADD CONSTRAINT "operational_missions_status_check" CHECK (status = ANY (ARRAY['planned'::text, 'in_progress'::text, 'awaiting_review'::text, 'completed'::text, 'needs_followup'::text, 'cancelled'::text]));

ALTER TABLE "public"."operational_missions" ADD CONSTRAINT "operational_missions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."organization_members" ADD CONSTRAINT "organization_members_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."organization_members" ADD CONSTRAINT "organization_members_organization_id_user_id_key" UNIQUE (organization_id, user_id);

ALTER TABLE "public"."organization_members" ADD CONSTRAINT "organization_members_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."organization_members" ADD CONSTRAINT "organization_members_role_check" CHECK (role = ANY (ARRAY['owner'::text, 'admin'::text, 'member'::text, 'viewer'::text]));

ALTER TABLE "public"."organization_members" ADD CONSTRAINT "organization_members_status_check" CHECK (status = ANY (ARRAY['active'::text, 'invited'::text, 'suspended'::text]));

ALTER TABLE "public"."organization_members" ADD CONSTRAINT "organization_members_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."organizations" ADD CONSTRAINT "organizations_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."organizations" ADD CONSTRAINT "organizations_slug_key" UNIQUE (slug);

ALTER TABLE "public"."organizations" ADD CONSTRAINT "organizations_status_check" CHECK (status = ANY (ARRAY['active'::text, 'suspended'::text]));

ALTER TABLE "public"."pdf_worker_config" ADD CONSTRAINT "pdf_worker_config_pkey" PRIMARY KEY (singleton);

ALTER TABLE "public"."pdf_worker_config" ADD CONSTRAINT "pdf_worker_config_singleton_check" CHECK (singleton);

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_currency_nonempty_chk" CHECK (currency IS NULL OR length(btrim(currency)) > 0);

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_dates_check" CHECK (effective_to IS NULL OR effective_to >= effective_from);

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_effective_range_chk" CHECK (effective_to IS NULL OR effective_to >= effective_from);

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_label_nonempty_chk" CHECK (length(btrim(price_label)) > 0);

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_unit_nonempty_chk" CHECK (length(btrim(unit)) > 0);

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_price_check" CHECK (price >= 0::numeric);

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_product_id_fkey" FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_product_org_fkey" FOREIGN KEY (product_id, organization_id) REFERENCES public.products(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."product_price_versions" ADD CONSTRAINT "product_price_versions_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."products" ADD CONSTRAINT "products_blend_percent_check" CHECK (product_type <> 'blend'::text OR arabica_percent IS NOT NULL AND robusta_percent IS NOT NULL AND arabica_percent >= 0::numeric AND arabica_percent <= 100::numeric AND robusta_percent >= 0::numeric AND robusta_percent <= 100::numeric AND (arabica_percent + robusta_percent) = 100::numeric);

ALTER TABLE "public"."products" ADD CONSTRAINT "products_coffee_group_type_check" CHECK (group_code = 'coffee'::text AND (product_type = ANY (ARRAY['single_origin'::text, 'blend'::text])) OR group_code = 'powder'::text AND product_type = 'powder'::text OR group_code = 'tea'::text AND product_type = 'tea'::text);

ALTER TABLE "public"."products" ADD CONSTRAINT "products_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."products" ADD CONSTRAINT "products_grade_check" CHECK (grade = ANY (ARRAY['A'::text, 'B'::text, 'AB'::text]));

ALTER TABLE "public"."products" ADD CONSTRAINT "products_group_code_check" CHECK (group_code = ANY (ARRAY['coffee'::text, 'powder'::text, 'tea'::text]));

ALTER TABLE "public"."products" ADD CONSTRAINT "products_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."products" ADD CONSTRAINT "products_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."products" ADD CONSTRAINT "products_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."products" ADD CONSTRAINT "products_product_type_check" CHECK (product_type = ANY (ARRAY['single_origin'::text, 'blend'::text, 'powder'::text, 'tea'::text]));

ALTER TABLE "public"."products" ADD CONSTRAINT "products_sku_key" UNIQUE (sku);

ALTER TABLE "public"."products" ADD CONSTRAINT "products_species_check" CHECK (species = ANY (ARRAY['arabica'::text, 'robusta'::text]));

ALTER TABLE "public"."products" ADD CONSTRAINT "products_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."profiles" ADD CONSTRAINT "profiles_email_key" UNIQUE (email);

ALTER TABLE "public"."profiles" ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."profiles" ADD CONSTRAINT "profiles_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."push_subscriptions" ADD CONSTRAINT "push_subscriptions_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."push_subscriptions" ADD CONSTRAINT "push_subscriptions_organization_id_user_id_identity_key" UNIQUE (organization_id, user_id, identity);

ALTER TABLE "public"."push_subscriptions" ADD CONSTRAINT "push_subscriptions_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."push_subscriptions" ADD CONSTRAINT "push_subscriptions_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."push_worker_config" ADD CONSTRAINT "push_worker_config_pkey" PRIMARY KEY (singleton);

ALTER TABLE "public"."push_worker_config" ADD CONSTRAINT "push_worker_config_singleton_check" CHECK (singleton);

ALTER TABLE "public"."taj_neighborhood_aliases" ADD CONSTRAINT "taj_neighborhood_aliases_neighborhood_id_fkey" FOREIGN KEY (neighborhood_id) REFERENCES public.taj_neighborhood_catalog(id) ON DELETE RESTRICT;

ALTER TABLE "public"."taj_neighborhood_aliases" ADD CONSTRAINT "taj_neighborhood_aliases_neighborhood_id_normalized_alias_key" UNIQUE (neighborhood_id, normalized_alias);

ALTER TABLE "public"."taj_neighborhood_aliases" ADD CONSTRAINT "taj_neighborhood_aliases_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."taj_neighborhood_aliases" ADD CONSTRAINT "taj_neighborhood_aliases_validation_status_check" CHECK (validation_status = ANY (ARRAY['verified'::text, 'needs_review'::text, 'unverified'::text]));

ALTER TABLE "public"."taj_neighborhood_catalog" ADD CONSTRAINT "taj_neighborhood_catalog_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."taj_neighborhood_catalog" ADD CONSTRAINT "taj_neighborhood_catalog_source_key_key" UNIQUE (source_key);

ALTER TABLE "public"."taj_neighborhood_catalog" ADD CONSTRAINT "taj_neighborhood_catalog_validation_status_check" CHECK (validation_status = ANY (ARRAY['verified'::text, 'needs_review'::text, 'unverified'::text]));

ALTER TABLE "public"."territories" ADD CONSTRAINT "territories_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."territories" ADD CONSTRAINT "territories_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."territories" ADD CONSTRAINT "territories_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."territories" ADD CONSTRAINT "territories_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."territories" ADD CONSTRAINT "territories_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_neighborhood_id_fkey" FOREIGN KEY (neighborhood_id) REFERENCES public.taj_neighborhood_catalog(id) ON DELETE RESTRICT;

ALTER TABLE "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_org_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_organization_id_territory_id_neighb_key" UNIQUE (organization_id, territory_id, neighborhood_id);

ALTER TABLE "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_territory_id_fkey" FOREIGN KEY (territory_id) REFERENCES public.territories(id) ON DELETE RESTRICT;

ALTER TABLE "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_territory_org_fkey" FOREIGN KEY (territory_id, organization_id) REFERENCES public.territories(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."territory_neighborhoods" ADD CONSTRAINT "territory_neighborhoods_validation_status_check" CHECK (validation_status = ANY (ARRAY['verified'::text, 'needs_review'::text, 'unverified'::text]));

ALTER TABLE "public"."user_devices" ADD CONSTRAINT "user_devices_device_type_check" CHECK (device_type = ANY (ARRAY['android_pwa'::text, 'android_browser'::text, 'desktop_pwa'::text, 'desktop_web'::text, 'other'::text]));

ALTER TABLE "public"."user_devices" ADD CONSTRAINT "user_devices_notification_permission_check" CHECK (notification_permission = ANY (ARRAY['default'::text, 'granted'::text, 'denied'::text, 'unsupported'::text]));

ALTER TABLE "public"."user_devices" ADD CONSTRAINT "user_devices_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."user_devices" ADD CONSTRAINT "user_devices_organization_id_user_id_identity_key" UNIQUE (organization_id, user_id, identity);

ALTER TABLE "public"."user_devices" ADD CONSTRAINT "user_devices_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."user_devices" ADD CONSTRAINT "user_devices_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."user_files" ADD CONSTRAINT "user_files_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."user_files" ADD CONSTRAINT "user_files_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."user_files" ADD CONSTRAINT "user_files_user_id_fkey" FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_cafe_grade_snapshot_check" CHECK (cafe_grade_snapshot IS NULL OR (cafe_grade_snapshot = ANY (ARRAY['A+'::text, 'A'::text, 'B+'::text, 'B'::text, 'C'::text])));

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_cafe_id_fkey" FOREIGN KEY (cafe_id) REFERENCES public.cafes(id) ON DELETE SET NULL;

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_cafe_org_fkey" FOREIGN KEY (cafe_id, organization_id) REFERENCES public.cafes(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_cooperation_status_check" CHECK (cooperation_status IS NULL OR (cooperation_status = ANY (ARRAY['active'::text, 'negotiation'::text, 'near_purchase'::text, 'temporarily_paused'::text, 'unsuccessful'::text])));

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_created_by_fkey" FOREIGN KEY (created_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_id_org_unique" UNIQUE (id, organization_id);

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_mission_id_fkey" FOREIGN KEY (mission_id) REFERENCES public.daily_missions(id) ON DELETE SET NULL;

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_mission_org_fkey" FOREIGN KEY (mission_id, organization_id) REFERENCES public.daily_missions(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_mission_stop_id_fkey" FOREIGN KEY (mission_stop_id) REFERENCES public.mission_stops(id) ON DELETE SET NULL;

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_no_cooperation_followup_days_check" CHECK (no_cooperation_followup_days IS NULL OR no_cooperation_followup_days >= 1 AND no_cooperation_followup_days <= 365);

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_pkey" PRIMARY KEY (id);

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_status_check" CHECK (status = ANY (ARRAY['draft'::text, 'final'::text]));

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_stop_org_fkey" FOREIGN KEY (mission_stop_id, organization_id) REFERENCES public.mission_stops(id, organization_id) ON DELETE RESTRICT;

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_territory_id_fkey" FOREIGN KEY (territory_id) REFERENCES public.territories(id);

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_updated_by_fkey" FOREIGN KEY (updated_by) REFERENCES auth.users(id) ON DELETE SET NULL;

ALTER TABLE "public"."visit_reports" ADD CONSTRAINT "visit_reports_visit_type_check" CHECK (visit_type = ANY (ARRAY['new'::text, 'existing'::text]));

ALTER TABLE "private"."bootstrap_owner" ADD CONSTRAINT "bootstrap_owner_organization_id_fkey" FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE RESTRICT;

ALTER TABLE "private"."bootstrap_owner" ADD CONSTRAINT "bootstrap_owner_owner_email_key" UNIQUE (owner_email);

ALTER TABLE "private"."bootstrap_owner" ADD CONSTRAINT "bootstrap_owner_pkey" PRIMARY KEY (organization_id);

ALTER TABLE "private"."dropbox_connection" ADD CONSTRAINT "dropbox_connection_pkey" PRIMARY KEY (singleton);

ALTER TABLE "private"."dropbox_connection" ADD CONSTRAINT "dropbox_connection_singleton_check" CHECK (singleton);

ALTER TABLE "private"."dropbox_oauth_sessions" ADD CONSTRAINT "dropbox_oauth_sessions_pkey" PRIMARY KEY (state);

ALTER TABLE "private"."dropbox_setup_tokens" ADD CONSTRAINT "dropbox_setup_tokens_pkey" PRIMARY KEY (token_hash);

ALTER TABLE "public"."pdf_worker_config" ADD CONSTRAINT "pdf_worker_config_pkey" PRIMARY KEY (singleton);

ALTER TABLE "public"."pdf_worker_config" ADD CONSTRAINT "pdf_worker_config_singleton_check" CHECK (singleton);

CREATE INDEX daily_missions_date_idx ON public.daily_missions USING btree (mission_date DESC);

CREATE INDEX daily_missions_territory_idx ON public.daily_missions USING btree (territory_id);

CREATE INDEX daily_missions_organization_id_idx ON public.daily_missions USING btree (organization_id);

CREATE INDEX daily_missions_created_by_idx ON public.daily_missions USING btree (created_by);

CREATE INDEX daily_missions_updated_by_idx ON public.daily_missions USING btree (updated_by);

CREATE INDEX daily_missions_territory_org_idx ON public.daily_missions USING btree (territory_id, organization_id);

CREATE INDEX mission_stops_cafe_idx ON public.mission_stops USING btree (cafe_id);

CREATE INDEX mission_stops_organization_id_idx ON public.mission_stops USING btree (organization_id);

CREATE INDEX mission_stops_created_by_idx ON public.mission_stops USING btree (created_by);

CREATE INDEX mission_stops_updated_by_idx ON public.mission_stops USING btree (updated_by);

CREATE INDEX mission_stops_cafe_org_idx ON public.mission_stops USING btree (cafe_id, organization_id);

CREATE INDEX mission_stops_mission_org_idx ON public.mission_stops USING btree (mission_id, organization_id);

CREATE INDEX customer_followups_due_idx ON public.customer_followups USING btree (due_at) WHERE (status = 'open'::text);

CREATE INDEX customer_followups_cafe_idx ON public.customer_followups USING btree (cafe_id);

CREATE INDEX customer_followups_visit_report_idx ON public.customer_followups USING btree (visit_report_id);

CREATE INDEX customer_followups_organization_id_idx ON public.customer_followups USING btree (organization_id);

CREATE INDEX customer_followups_created_by_idx ON public.customer_followups USING btree (created_by);

CREATE INDEX customer_followups_updated_by_idx ON public.customer_followups USING btree (updated_by);

CREATE INDEX customer_followups_cafe_org_idx ON public.customer_followups USING btree (cafe_id, organization_id);

CREATE INDEX customer_followups_visit_report_org_idx ON public.customer_followups USING btree (visit_report_id, organization_id);

CREATE INDEX invoices_cafe_date_idx ON public.invoices USING btree (cafe_id, issue_date DESC);

CREATE INDEX invoices_date_idx ON public.invoices USING btree (issue_date DESC);

CREATE INDEX invoices_organization_id_idx ON public.invoices USING btree (organization_id);

CREATE INDEX invoices_created_by_idx ON public.invoices USING btree (created_by);

CREATE INDEX invoices_updated_by_idx ON public.invoices USING btree (updated_by);

CREATE INDEX invoices_cafe_org_idx ON public.invoices USING btree (cafe_id, organization_id);

CREATE INDEX invoice_items_invoice_idx ON public.invoice_items USING btree (invoice_id);

CREATE INDEX invoice_items_product_idx ON public.invoice_items USING btree (product_id);

CREATE INDEX invoice_items_organization_id_idx ON public.invoice_items USING btree (organization_id);

CREATE INDEX invoice_items_created_by_idx ON public.invoice_items USING btree (created_by);

CREATE INDEX invoice_items_updated_by_idx ON public.invoice_items USING btree (updated_by);

CREATE INDEX invoice_items_invoice_org_idx ON public.invoice_items USING btree (invoice_id, organization_id);

CREATE INDEX invoice_items_product_org_idx ON public.invoice_items USING btree (product_id, organization_id);

CREATE INDEX generated_documents_record_idx ON public.generated_documents USING btree (record_type, record_id, created_at DESC);

CREATE INDEX generated_documents_organization_id_idx ON public.generated_documents USING btree (organization_id);

CREATE INDEX generated_documents_created_by_idx ON public.generated_documents USING btree (created_by);

CREATE INDEX generated_documents_updated_by_idx ON public.generated_documents USING btree (updated_by);

CREATE INDEX activity_logs_entity_idx ON public.activity_logs USING btree (entity_type, entity_id, occurred_at DESC);

CREATE INDEX activity_logs_organization_id_idx ON public.activity_logs USING btree (organization_id);

CREATE INDEX activity_logs_created_by_idx ON public.activity_logs USING btree (created_by);

CREATE INDEX activity_logs_updated_by_idx ON public.activity_logs USING btree (updated_by);

CREATE INDEX customer_contacts_cafe_idx ON public.customer_contacts USING btree (cafe_id);

CREATE UNIQUE INDEX customer_contacts_one_primary_manager_idx ON public.customer_contacts USING btree (cafe_id) WHERE (is_primary AND (contact_role = 'manager'::text));

CREATE INDEX customer_contacts_organization_id_idx ON public.customer_contacts USING btree (organization_id);

CREATE INDEX customer_contacts_created_by_idx ON public.customer_contacts USING btree (created_by);

CREATE INDEX customer_contacts_updated_by_idx ON public.customer_contacts USING btree (updated_by);

CREATE INDEX customer_contacts_cafe_org_idx ON public.customer_contacts USING btree (cafe_id, organization_id);

CREATE INDEX territories_organization_id_idx ON public.territories USING btree (organization_id);

CREATE INDEX territories_created_by_idx ON public.territories USING btree (created_by);

CREATE INDEX territories_updated_by_idx ON public.territories USING btree (updated_by);

CREATE INDEX products_group_active_sort_idx ON public.products USING btree (group_code, is_active, sort_order);

CREATE INDEX products_organization_id_idx ON public.products USING btree (organization_id);

CREATE INDEX products_created_by_idx ON public.products USING btree (created_by);

CREATE INDEX products_updated_by_idx ON public.products USING btree (updated_by);

CREATE UNIQUE INDEX product_price_one_current_idx ON public.product_price_versions USING btree (product_id, price_label, unit, COALESCE(currency, ''::text)) WHERE is_current;

CREATE INDEX product_price_history_idx ON public.product_price_versions USING btree (product_id, effective_from DESC);

CREATE INDEX product_price_versions_organization_id_idx ON public.product_price_versions USING btree (organization_id);

CREATE INDEX product_price_versions_created_by_idx ON public.product_price_versions USING btree (created_by);

CREATE INDEX product_price_versions_updated_by_idx ON public.product_price_versions USING btree (updated_by);

CREATE INDEX product_price_versions_product_org_idx ON public.product_price_versions USING btree (product_id, organization_id);

CREATE INDEX cafes_name_idx ON public.cafes USING btree (name);

CREATE INDEX cafes_territory_idx ON public.cafes USING btree (territory_id);

CREATE INDEX cafes_organization_id_idx ON public.cafes USING btree (organization_id);

CREATE INDEX cafes_created_by_idx ON public.cafes USING btree (created_by);

CREATE INDEX cafes_updated_by_idx ON public.cafes USING btree (updated_by);

CREATE INDEX cafes_territory_org_idx ON public.cafes USING btree (territory_id, organization_id);

CREATE INDEX cafes_org_cooperation_status_territory_idx ON public.cafes USING btree (organization_id, cooperation_status, territory_id, name);

CREATE UNIQUE INDEX cafes_org_cafe_code_unique ON public.cafes USING btree (organization_id, cafe_code) WHERE (cafe_code IS NOT NULL);

CREATE INDEX organization_members_user_id_idx ON public.organization_members USING btree (user_id);

CREATE INDEX alfa_quotes_org_supplier_idx ON public.alfa_supplier_quotes USING btree (organization_id, supplier_id, quote_valid_until);

CREATE INDEX alfa_quotes_org_opportunity_idx ON public.alfa_supplier_quotes USING btree (organization_id, opportunity_id);

CREATE INDEX alfa_accounts_org_priority_idx ON public.alfa_accounts USING btree (organization_id, priority_score DESC);

CREATE INDEX alfa_accounts_org_next_action_idx ON public.alfa_accounts USING btree (organization_id, next_action_at);

CREATE INDEX alfa_evidence_org_account_date_idx ON public.alfa_evidence USING btree (organization_id, account_id, evidence_date DESC);

CREATE INDEX alfa_evidence_org_opportunity_idx ON public.alfa_evidence USING btree (organization_id, opportunity_id);

CREATE INDEX alfa_followups_org_next_action_idx ON public.alfa_followups USING btree (organization_id, next_action_at);

CREATE INDEX alfa_followups_org_account_idx ON public.alfa_followups USING btree (organization_id, account_id);

CREATE INDEX alfa_followups_org_opportunity_idx ON public.alfa_followups USING btree (organization_id, opportunity_id);

CREATE INDEX alfa_opportunities_org_stage_idx ON public.alfa_opportunities USING btree (organization_id, stage, next_action_at);

CREATE INDEX alfa_opportunities_org_account_idx ON public.alfa_opportunities USING btree (organization_id, account_id);

CREATE INDEX alfa_proposals_org_opportunity_idx ON public.alfa_proposals USING btree (organization_id, opportunity_id);

CREATE INDEX alfa_requirements_org_opportunity_idx ON public.alfa_requirements USING btree (organization_id, opportunity_id);

CREATE INDEX alfa_contracts_org_status_dates_idx ON public.alfa_contracts USING btree (organization_id, status, ends_at);

CREATE INDEX alfa_contracts_org_opportunity_idx ON public.alfa_contracts USING btree (organization_id, opportunity_id);

CREATE INDEX growth_health_logs_org_date_idx ON public.growth_health_logs USING btree (organization_id, user_id, log_date DESC);

CREATE INDEX growth_workouts_org_date_idx ON public.growth_workouts USING btree (organization_id, user_id, workout_date DESC);

CREATE INDEX growth_finance_entries_org_date_idx ON public.growth_finance_entries USING btree (organization_id, user_id, entry_date DESC);

CREATE INDEX growth_days_organization_id_idx ON public.growth_days USING btree (organization_id);

CREATE INDEX growth_days_created_by_idx ON public.growth_days USING btree (created_by);

CREATE INDEX growth_days_updated_by_idx ON public.growth_days USING btree (updated_by);

CREATE INDEX growth_days_owner_date_idx ON public.growth_days USING btree (organization_id, user_id, growth_date DESC);

CREATE INDEX growth_learning_sessions_org_date_idx ON public.growth_learning_sessions USING btree (organization_id, user_id, session_date DESC);

CREATE INDEX growth_actions_day_idx ON public.growth_actions USING btree (growth_day_id, sort_order);

CREATE INDEX growth_actions_organization_id_idx ON public.growth_actions USING btree (organization_id);

CREATE INDEX growth_actions_created_by_idx ON public.growth_actions USING btree (created_by);

CREATE INDEX growth_actions_updated_by_idx ON public.growth_actions USING btree (updated_by);

CREATE INDEX growth_actions_growth_day_org_idx ON public.growth_actions USING btree (growth_day_id, organization_id);

CREATE INDEX growth_actions_owner_day_idx ON public.growth_actions USING btree (organization_id, user_id, growth_day_id, sort_order);

CREATE INDEX growth_habits_owner_active_idx ON public.growth_habits USING btree (organization_id, user_id, is_active, sort_order);

CREATE INDEX daily_tasks_growth_day_idx ON public.daily_tasks USING btree (growth_day_id, sort_order);

CREATE INDEX daily_tasks_date_idx ON public.daily_tasks USING btree (task_date DESC);

CREATE INDEX daily_tasks_organization_id_idx ON public.daily_tasks USING btree (organization_id);

CREATE INDEX daily_tasks_created_by_idx ON public.daily_tasks USING btree (created_by);

CREATE INDEX daily_tasks_updated_by_idx ON public.daily_tasks USING btree (updated_by);

CREATE INDEX daily_tasks_growth_day_org_idx ON public.daily_tasks USING btree (growth_day_id, organization_id);

CREATE INDEX daily_tasks_owner_date_idx ON public.daily_tasks USING btree (organization_id, user_id, task_date DESC, sort_order);

CREATE INDEX growth_habit_logs_owner_date_idx ON public.growth_habit_logs USING btree (organization_id, user_id, log_date DESC);

CREATE INDEX growth_goals_owner_status_idx ON public.growth_goals USING btree (organization_id, user_id, status, target_date);

CREATE INDEX backup_events_occurred_at_idx ON private.backup_events USING btree (occurred_at DESC);

CREATE INDEX backup_events_org_time_idx ON private.backup_events USING btree (organization_id, occurred_at DESC);

CREATE INDEX backup_events_entity_idx ON private.backup_events USING btree (table_name, entity_id, occurred_at DESC);

CREATE INDEX backup_archives_date_idx ON private.backup_archives USING btree (archive_date DESC, archive_type);

CREATE INDEX backup_archives_status_idx ON private.backup_archives USING btree (status, archive_date DESC);

CREATE INDEX operation_events_org_time_idx ON public.operation_events USING btree (organization_id, occurred_at DESC);

CREATE INDEX operation_events_operation_idx ON public.operation_events USING btree (operation_id, occurred_at);

CREATE INDEX operation_events_module_time_idx ON public.operation_events USING btree (module_key, occurred_at DESC);

CREATE INDEX operation_events_actor_id_idx ON public.operation_events USING btree (actor_id);

CREATE INDEX alfa_recovery_attempts_lookup_idx ON public.alfa_password_recovery_attempts USING btree (email_fingerprint, ip_fingerprint, attempted_at DESC);

CREATE INDEX daily_operation_reports_date_idx ON public.daily_operation_reports USING btree (report_date DESC);

CREATE INDEX daily_operation_reports_org_idx ON public.daily_operation_reports USING btree (organization_id);

CREATE INDEX followup_notifications_due_idx ON public.followup_notifications USING btree (recipient_id, scheduled_for, status);

CREATE INDEX followup_notifications_org_idx ON public.followup_notifications USING btree (organization_id);

CREATE INDEX notifications_active_idx ON public.notifications USING btree (scheduled_at, created_at DESC) WHERE (is_dismissed = false);

CREATE INDEX notifications_organization_id_idx ON public.notifications USING btree (organization_id);

CREATE INDEX notifications_created_by_idx ON public.notifications USING btree (created_by);

CREATE INDEX notifications_updated_by_idx ON public.notifications USING btree (updated_by);

CREATE INDEX notifications_recipient_schedule_idx ON public.notifications USING btree (recipient_id, scheduled_at) WHERE (recipient_id IS NOT NULL);

CREATE UNIQUE INDEX notifications_followup_recipient_unique ON public.notifications USING btree (record_type, record_id, recipient_id, notification_type) WHERE ((record_type = 'customer_followup'::text) AND (notification_type = 'reminder'::text) AND (recipient_id IS NOT NULL));

CREATE INDEX push_subscriptions_user_idx ON public.push_subscriptions USING btree (user_id, organization_id);

CREATE INDEX mission_requirements_mission_idx ON public.mission_requirements USING btree (operational_mission_id);

CREATE INDEX mission_requirements_organization_id_idx ON public.mission_requirements USING btree (organization_id);

CREATE INDEX mission_requirements_created_by_idx ON public.mission_requirements USING btree (created_by);

CREATE INDEX mission_requirements_updated_by_idx ON public.mission_requirements USING btree (updated_by);

CREATE INDEX mission_requirements_mission_org_idx ON public.mission_requirements USING btree (operational_mission_id, organization_id);

CREATE INDEX visit_reports_cafe_history_idx ON public.visit_reports USING btree (cafe_id, created_at DESC);

CREATE INDEX visit_reports_mission_idx ON public.visit_reports USING btree (mission_id);

CREATE INDEX visit_reports_stop_idx ON public.visit_reports USING btree (mission_stop_id);

CREATE INDEX visit_reports_organization_id_idx ON public.visit_reports USING btree (organization_id);

CREATE INDEX visit_reports_created_by_idx ON public.visit_reports USING btree (created_by);

CREATE INDEX visit_reports_updated_by_idx ON public.visit_reports USING btree (updated_by);

CREATE INDEX visit_reports_cafe_org_idx ON public.visit_reports USING btree (cafe_id, organization_id);

CREATE INDEX visit_reports_mission_org_idx ON public.visit_reports USING btree (mission_id, organization_id);

CREATE INDEX visit_reports_stop_org_idx ON public.visit_reports USING btree (mission_stop_id, organization_id);

CREATE INDEX visit_reports_cafe_status_created_idx ON public.visit_reports USING btree (organization_id, cafe_id, status, created_at DESC);

CREATE INDEX visit_reports_org_cafe_finalized_idx ON public.visit_reports USING btree (organization_id, cafe_id, finalized_at DESC) WHERE (status = 'final'::text);

CREATE INDEX growth_learning_missions_owner_deadline_idx ON public.growth_learning_missions USING btree (user_id, deadline_on, status);

CREATE INDEX growth_learning_steps_mission_order_idx ON public.growth_learning_mission_steps USING btree (mission_id, step_order);

CREATE INDEX taj_neighborhood_catalog_norm_idx ON public.taj_neighborhood_catalog USING btree (normalized_name);

CREATE INDEX taj_neighborhood_catalog_district_idx ON public.taj_neighborhood_catalog USING btree (municipality_district);

CREATE INDEX taj_neighborhood_aliases_norm_idx ON public.taj_neighborhood_aliases USING btree (normalized_alias);

CREATE INDEX territory_neighborhoods_org_territory_idx ON public.territory_neighborhoods USING btree (organization_id, territory_id);

CREATE INDEX territory_neighborhoods_neighborhood_idx ON public.territory_neighborhoods USING btree (neighborhood_id);

CREATE INDEX operational_missions_status_idx ON public.operational_missions USING btree (status, created_at DESC);

CREATE INDEX operational_missions_followup_idx ON public.operational_missions USING btree (follow_up_at) WHERE (status = 'needs_followup'::text);

CREATE INDEX operational_missions_organization_id_idx ON public.operational_missions USING btree (organization_id);

CREATE INDEX operational_missions_created_by_idx ON public.operational_missions USING btree (created_by);

CREATE INDEX operational_missions_updated_by_idx ON public.operational_missions USING btree (updated_by);

CREATE UNIQUE INDEX operational_missions_source_record_unique ON public.operational_missions USING btree (source_record_type, source_record_id) WHERE ((source_record_type IS NOT NULL) AND (source_record_id IS NOT NULL));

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

CREATE OR REPLACE FUNCTION public.notify_operational_mission_changes()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public', 'extensions', 'pg_temp'
AS $function$
begin
  if tg_op='INSERT' then
    insert into public.notifications(source_module,record_type,record_id,title,body,notification_type,organization_id,created_by,recipient_id,delivery_status)
    values(new.source_module,'operational_mission',new.id,'ÙØ£ÙÙØ±ÛØª Ø¬Ø¯ÛØ¯: '||new.title,
      coalesce(new.description,'ÙØ£ÙÙØ±ÛØª Ø¬Ø¯ÛØ¯ Ø«Ø¨Øª Ø´Ø¯.'),'info',new.organization_id,auth.uid(),new.assigned_to,'queued');
  elsif old.status is distinct from new.status then
    if new.status='in_progress' then
      insert into public.notifications(source_module,record_type,record_id,title,body,notification_type,organization_id,created_by,recipient_id,delivery_status)
      values(new.source_module,'operational_mission',new.id,'Ø´Ø±ÙØ¹ ÙØ£ÙÙØ±ÛØª: '||new.title,'Ø²ÙØ§ÙâØ³ÙØ¬ ÙØ£ÙÙØ±ÛØª ÙØ¹Ø§Ù Ø´Ø¯.','info',new.organization_id,auth.uid(),new.assigned_to,'queued');
    elsif new.status='needs_followup' then
      insert into public.notifications(source_module,record_type,record_id,title,body,notification_type,scheduled_at,organization_id,created_by,recipient_id,delivery_status)
      values(new.source_module,'operational_mission',new.id,'ÙÛØ§Ø²ÙÙØ¯ Ù¾ÛÚ¯ÛØ±Û: '||new.title,
        coalesce(new.remaining_items,new.result_text,'ÙØ£ÙÙØ±ÛØª ÙÛØ§Ø²ÙÙØ¯ Ø§Ø¯Ø§ÙÙ Ø§Ø³Øª.'),'reminder',new.follow_up_at,new.organization_id,auth.uid(),new.assigned_to,'queued');
    elsif new.status='completed' then
      insert into public.notifications(source_module,record_type,record_id,title,body,notification_type,organization_id,created_by,recipient_id,delivery_status)
      values(new.source_module,'operational_mission',new.id,'ÙØ§ÙÙØ±ÛØª ØªÚ©ÙÛÙ Ø´Ø¯: '||new.title,
        coalesce(new.achieved_items,new.result_text,'ÙØ§ÙÙØ±ÛØª Ø¨Ø§ ÙÙÙÙÛØª Ø«Ø¨Øª Ø´Ø¯.'),'success',new.organization_id,auth.uid(),new.assigned_to,'queued');
    end if;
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

CREATE OR REPLACE FUNCTION public.alfa_dragon_commit_crm_visit(p_organization_id uuid, p_operation_id uuid, p_territory_id uuid, p_territory jsonb, p_cafe_id uuid, p_cafe jsonb, p_contact_id uuid, p_contact jsonb, p_update_profile boolean, p_visit jsonb, p_followup jsonb, p_events jsonb DEFAULT '[]'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
declare
  v_actor uuid := auth.uid();
  v_territory_id uuid := p_territory_id;
  v_territory public.territories%rowtype;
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
  if nullif(p_visit->>'cafe_grade','') is not null
     and p_visit->>'cafe_grade' not in ('A+','A','B+','B','C') then
    raise exception 'INVALID_CAFE_GRADE' using errcode='22023';
  end if;
  if nullif(p_visit->>'no_cooperation_followup_days','') is not null
     and (p_visit->>'no_cooperation_followup_days')::integer not between 1 and 365 then
    raise exception 'INVALID_NO_COOPERATION_FOLLOWUP_DAYS' using errcode='22023';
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

  select * into v_territory
    from public.territories
   where id=v_territory_id and organization_id=v_org;
  if not found then raise exception 'TERRITORY_NOT_FOUND' using errcode='P0002'; end if;

  if v_cafe_id is null then
    insert into public.cafes(
      name,territory_id,address,neighborhood,city,phone,needs_summary,monthly_consumption_kg,
      current_supplier,notes,organization_id,cooperation_status,cooperation_status_updated_at,cooperation_status_note
    )
    values (
      v_cafe_name,v_territory_id,nullif(p_cafe->>'address',''),nullif(p_cafe->>'neighborhood',''),
      coalesce(nullif(p_cafe->>'city',''),'ØªÙØ±Ø§Ù'),nullif(p_cafe->>'phone',''),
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
    report_text,follow_up_at,status,finalized_at,organization_id,cooperation_status,cooperation_status_note,updated_by,
    cafe_grade_snapshot,territory_id,territory_name_snapshot,north_boundary_snapshot,south_boundary_snapshot,
    east_boundary_snapshot,west_boundary_snapshot,no_cooperation_followup_days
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
    v_actor,
    nullif(p_visit->>'cafe_grade',''),v_territory_id,v_territory.name,v_territory.north_boundary,
    v_territory.south_boundary,v_territory.east_boundary,v_territory.west_boundary,
    nullif(p_visit->>'no_cooperation_followup_days','')::smallint
  )
  returning id into v_visit_id;

  if p_followup is not null and nullif(p_followup->>'due_at','') is not null then
    insert into public.customer_followups(cafe_id,visit_report_id,due_at,title,details,status,organization_id,created_by,updated_by)
    values (
      v_cafe_id,v_visit_id,(p_followup->>'due_at')::timestamptz,
      coalesce(nullif(p_followup->>'title',''),'Ù¾ÛÚ¯ÛØ±Û ÙØ´ØªØ±Û'),
      nullif(p_followup->>'details',''),'open',v_org,v_actor,v_actor
    )
    returning id into v_followup_id;
    insert into public.followup_notifications(organization_id,followup_id,recipient_id,scheduled_for,payload)
    values (
      v_org,v_followup_id,v_actor,(p_followup->>'due_at')::timestamptz,
      jsonb_build_object('cafe_name',v_cafe.name,'title',coalesce(nullif(p_followup->>'title',''),'Ù¾ÛÚ¯ÛØ±Û ÙØ´ØªØ±Û'))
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
           coalesce(nullif(d.followup_title,''),'Ù¾ÛÚ¯ÛØ±Û ÙØ´ØªØ±Û'),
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

CREATE OR REPLACE FUNCTION public.alfa_dragon_normalize_cafe_identity(p_value text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
 SET search_path TO 'pg_catalog'
AS $function$
  select nullif(
    regexp_replace(
      translate(lower(coalesce(p_value,'')), 'ÙÙÙâÙ', 'ÛÛÚ©'),
      '[[:space:]âÙ[:punct:]]+', '', 'g'
    ),
    ''
  );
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
    values (v_cafe_name,v_territory_id,nullif(p_cafe->>'address',''),nullif(p_cafe->>'neighborhood',''),coalesce(nullif(p_cafe->>'city',''),'ØªÙØ±Ø§Ù'),nullif(p_cafe->>'phone',''),nullif(p_cafe->>'needs_summary',''),nullif(p_cafe->>'monthly_consumption_kg','')::numeric,nullif(p_cafe->>'current_supplier',''),nullif(p_cafe->>'notes',''),v_org,v_status,now(),v_report.cooperation_status_note)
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
    values(v_cafe_id,p_visit_report_id,(p_followup->>'due_at')::timestamptz,coalesce(nullif(p_followup->>'title',''),'Ù¾ÛÚ¯ÛØ±Û ÙØ´ØªØ±Û'),nullif(p_followup->>'details',''),'open',v_org,v_actor,v_actor)
    returning id into v_followup_id;
    insert into public.followup_notifications(organization_id,followup_id,recipient_id,scheduled_for,payload)
    values(v_org,v_followup_id,v_actor,(p_followup->>'due_at')::timestamptz,jsonb_build_object('cafe_name',v_cafe_name,'title',coalesce(nullif(p_followup->>'title',''),'Ù¾ÛÚ¯ÛØ±Û ÙØ´ØªØ±Û')))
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

CREATE OR REPLACE FUNCTION public.growth_learning_create_mission(p_organization_id uuid, p_title text, p_skill text, p_current_level text, p_expected_result text, p_starts_on date, p_duration_days integer, p_steps jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
declare
  v_user_id uuid := auth.uid();
  v_mission_id uuid;
  v_step jsonb;
  v_index integer := 0;
begin
  if v_user_id is null then raise exception 'AUTH_REQUIRED' using errcode = '42501'; end if;
  if not private.can_write_org(p_organization_id) then raise exception 'ORG_WRITE_FORBIDDEN' using errcode = '42501'; end if;
  if p_duration_days is null or p_duration_days < 1 or p_duration_days > 3650 then raise exception 'INVALID_DURATION'; end if;
  if jsonb_typeof(p_steps) <> 'array' or jsonb_array_length(p_steps) < 1 or jsonb_array_length(p_steps) > 40 then raise exception 'INVALID_STEPS'; end if;

  insert into public.growth_learning_missions
    (organization_id,user_id,title,skill,current_level,expected_result,starts_on,duration_days,status,created_by,updated_by)
  values
    (p_organization_id,v_user_id,btrim(p_title),btrim(p_skill),nullif(btrim(p_current_level),''),btrim(p_expected_result),p_starts_on,p_duration_days,'active',v_user_id,v_user_id)
  returning id into v_mission_id;

  for v_step in select value from jsonb_array_elements(p_steps) loop
    v_index := v_index + 1;
    if length(btrim(coalesce(v_step->>'title',''))) < 2 or length(btrim(coalesce(v_step->>'acceptance_criteria',''))) < 3 then
      raise exception 'INVALID_STEP_CONTENT';
    end if;
    insert into public.growth_learning_mission_steps
      (mission_id,organization_id,user_id,step_order,title,acceptance_criteria)
    values
      (v_mission_id,p_organization_id,v_user_id,v_index,btrim(v_step->>'title'),btrim(v_step->>'acceptance_criteria'));
  end loop;

  return v_mission_id;
end;
$function$;

CREATE OR REPLACE FUNCTION public.growth_learning_update_step(p_step_id uuid, p_action text, p_rejection_reason text DEFAULT NULL::text)
 RETURNS public.growth_learning_mission_steps
 LANGUAGE plpgsql
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
declare
  v_step public.growth_learning_mission_steps;
begin
  if auth.uid() is null then raise exception 'AUTH_REQUIRED' using errcode = '42501'; end if;
  select * into v_step
    from public.growth_learning_mission_steps
    where id = p_step_id and user_id = auth.uid()
    for update;
  if not found or not private.can_write_org(v_step.organization_id) then
    raise exception 'STEP_NOT_FOUND_OR_FORBIDDEN' using errcode = '42501';
  end if;

  if p_action = 'start' and v_step.status in ('pending','rejected') then
    update public.growth_learning_mission_steps
      set status='in_progress', rejection_reason=null, submitted_at=null, reviewed_at=null, reviewed_by=null, updated_at=now()
      where id=p_step_id returning * into v_step;
  elsif p_action = 'submit' and v_step.status = 'in_progress' then
    update public.growth_learning_mission_steps
      set status='submitted', submitted_at=now(), updated_at=now()
      where id=p_step_id returning * into v_step;
  elsif p_action = 'accept' and v_step.status = 'submitted' then
    update public.growth_learning_mission_steps
      set status='accepted', rejection_reason=null, reviewed_at=now(), reviewed_by=auth.uid(), completed_at=now(), updated_at=now()
      where id=p_step_id returning * into v_step;
  elsif p_action = 'reject' and v_step.status = 'submitted' and length(btrim(coalesce(p_rejection_reason,''))) >= 3 then
    update public.growth_learning_mission_steps
      set status='rejected', rejection_reason=btrim(p_rejection_reason), reviewed_at=now(), reviewed_by=auth.uid(), completed_at=null, updated_at=now()
      where id=p_step_id returning * into v_step;
  else
    raise exception 'INVALID_STEP_TRANSITION';
  end if;

  update public.growth_learning_missions m
    set status='completed', updated_at=now(), updated_by=auth.uid()
    where m.id=v_step.mission_id
      and not exists (
        select 1 from public.growth_learning_mission_steps s
        where s.mission_id=m.id and s.status <> 'accepted'
      )
      and exists (select 1 from public.growth_learning_mission_steps s where s.mission_id=m.id);

  return v_step;
end;
$function$;

CREATE OR REPLACE FUNCTION public.mission_hub_confirm_completion(p_mission_id uuid, p_outcome text, p_explanation text, p_confirm boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'auth', 'pg_temp'
AS $function$
declare
  v_row public.operational_missions%rowtype;
begin
  if auth.uid() is null then
    raise exception 'AUTH_REQUIRED';
  end if;
  if p_confirm is distinct from true then
    raise exception 'FINAL_CONFIRMATION_REQUIRED';
  end if;
  if p_outcome not in ('success','failure') then
    raise exception 'INVALID_COMPLETION_OUTCOME';
  end if;
  if length(trim(coalesce(p_explanation,''))) < 3 then
    raise exception 'COMPLETION_EXPLANATION_REQUIRED';
  end if;

  update public.operational_missions
  set status = case when p_outcome='success' then 'completed' else 'needs_followup' end,
      finished_at = now(),
      actual_duration_seconds = case
        when started_at is not null then greatest(0, floor(extract(epoch from (now()-started_at)))::integer)
        else null
      end,
      result_text = trim(p_explanation),
      completion_outcome = p_outcome,
      completion_confirmed_by = auth.uid(),
      completion_confirmed_at = now(),
      updated_by = auth.uid()
  where id = p_mission_id
    and status not in ('completed','cancelled')
  returning * into v_row;

  if not found then
    raise exception 'MISSION_NOT_FOUND_OR_ALREADY_FINAL';
  end if;

  return jsonb_build_object(
    'id',v_row.id,
    'status',v_row.status,
    'completion_outcome',v_row.completion_outcome,
    'completion_confirmed_at',v_row.completion_confirmed_at,
    'completion_confirmed_by',v_row.completion_confirmed_by
  );
end;
$function$;

CREATE OR REPLACE FUNCTION private.assign_taj_operator_role()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'auth', 'pg_temp'
AS $function$
declare v_target_email text;
begin
 select decrypted_secret into v_target_email from vault.decrypted_secrets where name='alfa_taj_operator_invite_email';
 if v_target_email is not null and lower(coalesce(new.email,''))=lower(v_target_email) then
  new.raw_app_meta_data:=coalesce(new.raw_app_meta_data,'{}'::jsonb)||jsonb_build_object('dashboard_role','taj_operator');
 end if;
 return new;
end;
$function$;

CREATE OR REPLACE FUNCTION public.get_push_vapid_config()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'vault', 'pg_temp'
AS $function$
declare v jsonb;
begin
  select jsonb_build_object(
    'worker_token',(select worker_token from public.push_worker_config where singleton=true),
    'public_key',(select decrypted_secret from vault.decrypted_secrets where name='alfa_push_vapid_public'),
    'private_key',(select decrypted_secret from vault.decrypted_secrets where name='alfa_push_vapid_private'),
    'subject',(select decrypted_secret from vault.decrypted_secrets where name='alfa_push_vapid_subject')
  ) into v;
  return v;
end;
$function$;

CREATE OR REPLACE FUNCTION public.alfa_dragon_dispatch_operational_mission_alerts()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_row record;v_count integer:=0;v_recipient uuid;
begin
 for v_row in
  select m.id,m.organization_id,m.source_module,m.title,m.description,m.deadline_at,m.planned_start_at,m.assigned_to,
         m.overdue_alerted_at,m.escalated_alerted_at,m.start_reminder_sent_at,
         (select om.user_id from public.organization_members om where om.organization_id=m.organization_id and om.role='owner' and om.status='active' order by om.created_at limit 1) as manager_id
  from public.operational_missions m
  where m.status not in ('completed','cancelled')
   and (
    (m.deadline_at is not null and m.deadline_at<=pg_catalog.now() and m.overdue_alerted_at is null)
    or (m.deadline_at is not null and m.deadline_at<=pg_catalog.now()-interval '6 hours' and m.escalated_alerted_at is null)
    or (m.planned_start_at is not null and m.planned_start_at<=pg_catalog.now()+interval '30 minutes' and m.start_reminder_sent_at is null)
   )
  order by coalesce(m.planned_start_at,m.deadline_at)
  for update of m skip locked
 loop
  v_recipient:=coalesce(v_row.assigned_to,v_row.manager_id);
  if v_row.planned_start_at is not null and v_row.planned_start_at<=pg_catalog.now()+interval '30 minutes' and v_row.start_reminder_sent_at is null then
   insert into public.notifications(source_module,record_type,record_id,title,body,notification_type,scheduled_at,is_read,is_dismissed,organization_id,created_by,recipient_id,delivery_status)
   values(v_row.source_module,'operational_mission_start',v_row.id,
    case when v_row.planned_start_at>pg_catalog.now() then 'ÛØ§Ø¯Ø¢ÙØ±Û Ø´Ø±ÙØ¹ ÙØ£ÙÙØ±ÛØª: '||v_row.title else 'Ø²ÙØ§Ù Ø´Ø±ÙØ¹ ÙØ£ÙÙØ±ÛØª ÙØ±Ø§ Ø±Ø³ÛØ¯Ù: '||v_row.title end,
    case when v_row.planned_start_at>pg_catalog.now() then 'Ú©ÙØªØ± Ø§Ø² Û³Û° Ø¯ÙÛÙÙ ØªØ§ Ø´Ø±ÙØ¹ Ø¨Ø±ÙØ§ÙÙâØ±ÛØ²ÛâØ´Ø¯Ù Ø¨Ø§ÙÛ ÙØ§ÙØ¯Ù Ø§Ø³Øª.' else 'Ø²ÙØ§Ù Ø´Ø±ÙØ¹ Ø¨Ø±ÙØ§ÙÙâØ±ÛØ²ÛâØ´Ø¯Ù ÙØ±Ø§ Ø±Ø³ÛØ¯Ù Ø§Ø³Øª.' end,
    'reminder',v_row.planned_start_at,false,false,v_row.organization_id,null,v_recipient,'queued') on conflict do nothing;
   update public.operational_missions set start_reminder_sent_at=pg_catalog.now() where id=v_row.id;
   v_count:=v_count+1;
  end if;
  if v_row.deadline_at is not null and v_row.deadline_at<=pg_catalog.now() and v_row.overdue_alerted_at is null then
   insert into public.notifications(source_module,record_type,record_id,title,body,notification_type,scheduled_at,is_read,is_dismissed,organization_id,created_by,recipient_id,delivery_status)
   values(v_row.source_module,'operational_mission_overdue',v_row.id,'ÙÙÙØª ÙØ£ÙÙØ±ÛØª Ø¨Ù Ù¾Ø§ÛØ§Ù Ø±Ø³ÛØ¯: '||v_row.title,
    coalesce(v_row.description,'Ø¨Ø±Ø§Û Ø§ÛÙ ÙØ£ÙÙØ±ÛØª ÙÙÙØ² ÙØªÛØ¬Ù ÙÙØ§ÛÛ Ø«Ø¨Øª ÙØ´Ø¯Ù Ø§Ø³Øª.'),'warning',v_row.deadline_at,false,false,v_row.organization_id,null,v_recipient,'queued') on conflict do nothing;
   update public.operational_missions set overdue_alerted_at=pg_catalog.now() where id=v_row.id;
   v_count:=v_count+1;
  end if;
  if v_row.deadline_at is not null and v_row.deadline_at<=pg_catalog.now()-interval '6 hours' and v_row.escalated_alerted_at is null then
   insert into public.notifications(source_module,record_type,record_id,title,body,notification_type,scheduled_at,is_read,is_dismissed,organization_id,created_by,recipient_id,delivery_status)
   values(v_row.source_module,'operational_mission_escalated',v_row.id,'ÙØ´Ø¯Ø§Ø± ÙØ¯ÛØ±ÛØªÛ: ÙØ£ÙÙØ±ÛØª Ø¨ÛØ´ Ø§Ø² Û¶ Ø³Ø§Ø¹Øª ÙØ¹ÙÙ Ø§Ø³Øª â '||v_row.title,
    'Ø¨Ø±Ø§Û Ø§ÛÙ ÙØ£ÙÙØ±ÛØª ÙØªÛØ¬Ù ÙÙØ§ÛÛ Ø«Ø¨Øª ÙØ´Ø¯Ù Ø§Ø³Øª. ÙØ·ÙØ§Ù ÙØ¶Ø¹ÛØª Ù Ø§ÙØ¯Ø§Ù Ø¨Ø¹Ø¯Û Ø±Ø§ Ø¨Ø±Ø±Ø³Û Ú©ÙÛØ¯.','warning',v_row.deadline_at,false,false,v_row.organization_id,null,coalesce(v_row.manager_id,v_row.assigned_to),'queued') on conflict do nothing;
   update public.operational_missions set escalated_alerted_at=pg_catalog.now() where id=v_row.id;
   v_count:=v_count+1;
  end if;
 end loop;
 return v_count;
end;$function$;

CREATE OR REPLACE FUNCTION private.can_export_module_table(p_module text, p_table text, p_organization_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'private', 'auth', 'pg_temp'
AS $function$
declare v_allowed boolean;
begin
 if auth.uid() is null or not private.is_org_member(p_organization_id) then return false;end if;
 if coalesce(auth.jwt()->'app_metadata'->>'dashboard_role','')='taj_operator' and p_module not like 'taj.%' then return false;end if;
 select exists(select 1 from public.dashboard_workflows w where w.module_key=p_module and w.is_enabled and p_table=any(w.source_tables)) into v_allowed;
 return coalesce(v_allowed,false);
end;
$function$;

CREATE OR REPLACE FUNCTION public.request_pdf_section_report(p_organization_id uuid, p_table_name text, p_title text, p_module text, p_confirm boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'auth', 'private', 'pg_temp'
AS $function$
declare v_rows jsonb;v_id uuid:=gen_random_uuid();v_has_created_at boolean;v_file_name text;
begin
 if auth.uid() is null then raise exception 'AUTH_REQUIRED';end if;
 if p_confirm is distinct from true then raise exception 'FINAL_CONFIRMATION_REQUIRED';end if;
 if not private.is_org_member(p_organization_id) then raise exception 'ORGANIZATION_ACCESS_DENIED';end if;
 if length(trim(coalesce(p_title,'')))<2 or length(p_title)>160 then raise exception 'INVALID_REPORT_TITLE';end if;
 if not private.can_export_module_table(p_module,p_table_name,p_organization_id) then raise exception 'REPORT_SOURCE_NOT_ALLOWED_FOR_MODULE';end if;
 if not exists(select 1 from information_schema.columns where table_schema='public' and table_name=p_table_name and column_name='organization_id') then raise exception 'REPORT_SOURCE_HAS_NO_ORGANIZATION_SCOPE';end if;
 select exists(select 1 from information_schema.columns where table_schema='public' and table_name=p_table_name and column_name='created_at') into v_has_created_at;
 if v_has_created_at then execute format('select coalesce(jsonb_agg(to_jsonb(x)), ''[]''::jsonb) from (select * from public.%I where organization_id=$1 order by created_at desc nulls last limit 100) x',p_table_name) into v_rows using p_organization_id;
 else execute format('select coalesce(jsonb_agg(to_jsonb(x)), ''[]''::jsonb) from (select * from public.%I where organization_id=$1 limit 100) x',p_table_name) into v_rows using p_organization_id;end if;
 if jsonb_array_length(coalesce(v_rows,'[]'::jsonb))=0 then raise exception 'NO_VISIBLE_ROWS_TO_EXPORT';end if;
 v_file_name:='alfa-dragon-'||replace(p_module,'.','-')||'-'||p_table_name||'-'||to_char(now() at time zone 'Asia/Tehran','YYYYMMDD-HH24MISS')||'.pdf';
 insert into public.generated_documents(id,organization_id,record_type,record_id,file_name,status,created_by,report_payload)
 values(v_id,p_organization_id,'section_report',v_id,v_file_name,'pending',auth.uid(),jsonb_build_object('title',p_title,'module',p_module,'table_name',p_table_name,'requested_at',now(),'requested_by',auth.uid(),'rows',v_rows));
 return jsonb_build_object('document_id',v_id,'status','pending','row_count',jsonb_array_length(v_rows),'file_name',v_file_name);
end;$function$;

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
 v_title:=coalesce(nullif(v->>'title',''),nullif(v->>'name',''),nullif(v->>'account_name',''),nullif(v->>'contract_title',''),nullif(v->>'next_action',''),nullif(v->>'product_or_service',''),nullif(v->>'customer_name_snapshot',''),nullif(v->>'proposal_code',''),case when v_table='daily_missions' then 'ÙØ£ÙÙØ±ÛØª Ø±ÙØ²Ø§ÙÙ â '||coalesce(v->>'territory_name_snapshot','Ø¨Ø¯ÙÙ ÙØ­Ø¯ÙØ¯Ù') end,case when v_table='invoices' then 'ØªØ­ÙÛÙ ÙØ§Ú©ØªÙØ± Ø´ÙØ§Ø±Ù '||coalesce(v->>'invoice_number','') end,case when v_table='product_price_versions' then 'Ù¾Ø§ÛØ§Ù Ø§Ø¹ØªØ¨Ø§Ø± ÙÛÙØª ÙØ­ØµÙÙ' end,'Ø¹ÙÙÛØ§Øª Ø²ÙØ§ÙâØ¯Ø§Ø± â '||v_table);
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

CREATE OR REPLACE FUNCTION private.sync_taj_operator_membership()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'auth', 'pg_temp'
AS $function$
declare v_org uuid;v_status text;v_target_email text;
begin
 select decrypted_secret into v_target_email from vault.decrypted_secrets where name='alfa_taj_operator_invite_email';
 if v_target_email is null or lower(coalesce(new.email,''))<>lower(v_target_email) then return new;end if;
 select id into v_org from public.organizations order by created_at limit 1;
 if v_org is null then return new;end if;
 v_status:=case when new.email_confirmed_at is not null then 'active' else 'invited' end;
 insert into public.organization_members(organization_id,user_id,role,status)
 values(v_org,new.id,'member',v_status)
 on conflict(organization_id,user_id) do update
 set role='member',status=case when excluded.status='active' then 'active' else public.organization_members.status end;
 return new;
end;
$function$;

CREATE OR REPLACE FUNCTION public.provision_taj_operator_membership(p_email text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'auth', 'pg_temp'
AS $function$
declare v_user auth.users%rowtype;v_org uuid;v_status text;v_target_email text;
begin
 select decrypted_secret into v_target_email from vault.decrypted_secrets where name='alfa_taj_operator_invite_email';
 if v_target_email is null or lower(coalesce(p_email,''))<>lower(v_target_email) then raise exception 'EMAIL_NOT_ALLOWED';end if;
 select * into v_user from auth.users where lower(email)=lower(p_email) limit 1;
 if not found then return jsonb_build_object('status','not_registered');end if;
 update auth.users set raw_app_meta_data=coalesce(raw_app_meta_data,'{}'::jsonb)||jsonb_build_object('dashboard_role','taj_operator') where id=v_user.id;
 select id into v_org from public.organizations order by created_at limit 1;
 if v_org is null then raise exception 'ORGANIZATION_NOT_FOUND';end if;
 v_status:=case when v_user.email_confirmed_at is not null then 'active' else 'invited' end;
 insert into public.organization_members(organization_id,user_id,role,status)
 values(v_org,v_user.id,'member',v_status)
 on conflict(organization_id,user_id) do update
 set role='member',status=case when excluded.status='active' then 'active' else public.organization_members.status end;
 return jsonb_build_object('status',v_status,'organization_id',v_org);
end;
$function$;

CREATE OR REPLACE FUNCTION public.get_taj_operator_invite_config()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'vault', 'pg_temp'
AS $function$
begin
 return jsonb_build_object('email',(select decrypted_secret from vault.decrypted_secrets where name='alfa_taj_operator_invite_email'));
end;
$function$;

CREATE OR REPLACE FUNCTION public.alfa_dragon_commit_product_price_version(p_organization_id uuid, p_product_id uuid, p_price_label text, p_unit text, p_currency text, p_price numeric, p_effective_from date, p_notes text, p_confirm_final_write boolean)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public', 'private'
AS $function$
declare v_price_id uuid;
begin
  if auth.uid() is null then raise exception 'AUTHENTICATED_SESSION_REQUIRED'; end if;
  if coalesce(p_confirm_final_write,false) is not true then raise exception 'FINAL_CONFIRMATION_REQUIRED'; end if;
  if p_organization_id is null or not private.can_write_org(p_organization_id) then raise exception 'ORGANIZATION_WRITE_ACCESS_DENIED'; end if;
  if p_product_id is null or nullif(btrim(p_price_label),'') is null
     or nullif(btrim(p_unit),'') is null or nullif(btrim(p_currency),'') is null
     or p_effective_from is null or p_price is null or p_price <= 0 then
    raise exception 'INVALID_PRODUCT_PRICE_INPUT';
  end if;
  if not exists (
    select 1 from public.products p
    where p.id=p_product_id and p.organization_id=p_organization_id and p.is_active=true
  ) then raise exception 'PRODUCT_NOT_FOUND_OR_INACTIVE'; end if;

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(
      p_organization_id::text || '|' || p_product_id::text || '|' ||
      lower(btrim(p_price_label)) || '|' || lower(btrim(p_unit)) || '|' || upper(btrim(p_currency)),0
    )
  );

  if exists (
    select 1 from public.product_price_versions v
    where v.organization_id=p_organization_id and v.product_id=p_product_id
      and lower(v.price_label)=lower(btrim(p_price_label))
      and lower(v.unit)=lower(btrim(p_unit))
      and upper(coalesce(v.currency,''))=upper(btrim(p_currency))
      and v.effective_from >= p_effective_from
  ) then raise exception 'EFFECTIVE_DATE_MUST_FOLLOW_PREVIOUS_VERSION'; end if;

  update public.product_price_versions v
  set is_current=false,effective_to=p_effective_from-1,updated_by=auth.uid()
  where v.organization_id=p_organization_id and v.product_id=p_product_id
    and lower(v.price_label)=lower(btrim(p_price_label))
    and lower(v.unit)=lower(btrim(p_unit))
    and upper(coalesce(v.currency,''))=upper(btrim(p_currency))
    and v.is_current=true;

  insert into public.product_price_versions(
    organization_id,product_id,price_label,unit,currency,price,effective_from,effective_to,is_current,notes,created_by,updated_by
  ) values (
    p_organization_id,p_product_id,btrim(p_price_label),btrim(p_unit),upper(btrim(p_currency)),p_price,
    p_effective_from,null,true,nullif(btrim(p_notes),''),auth.uid(),auth.uid()
  ) returning id into v_price_id;
  return v_price_id;
end;
$function$;

CREATE OR REPLACE VIEW "public"."alfa_pipeline_summary" WITH (security_invoker=true) AS SELECT organization_id,
    stage,
    count(*) AS opportunity_count,
    COALESCE(sum(estimated_invoice_value), 0::numeric) AS pipeline_value,
    COALESCE(sum(estimated_invoice_value * probability_percent::numeric / 100.0), 0::numeric) AS weighted_pipeline_value
   FROM public.alfa_opportunities o
  GROUP BY organization_id, stage;

CREATE OR REPLACE VIEW "public"."alfa_priority_accounts" WITH (security_invoker=true) AS SELECT organization_id,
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

CREATE OR REPLACE VIEW "public"."growth_learning_mission_progress" WITH (security_invoker=true) AS SELECT m.id,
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

CREATE OR REPLACE VIEW "public"."growth_progress_overview" WITH (security_invoker=true) AS SELECT count(*) AS total_actions,
    count(*) FILTER (WHERE is_completed) AS completed_actions,
        CASE
            WHEN count(*) = 0 THEN 0::numeric
            ELSE round(count(*) FILTER (WHERE is_completed)::numeric * 100::numeric / count(*)::numeric, 2)
        END AS completion_percent
   FROM public.growth_actions;

CREATE OR REPLACE VIEW "public"."taj_crm_visit_reports_default" WITH (security_invoker=true) AS SELECT id,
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

CREATE OR REPLACE VIEW "public"."taj_management_overview" WITH (security_invoker=true) AS SELECT ( SELECT count(*) AS count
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

CREATE OR REPLACE VIEW "public"."taj_product_sales_summary" WITH (security_invoker=true) AS SELECT ii.product_id,
    ii.product_name_snapshot AS product_name,
    sum(ii.quantity) AS total_quantity,
    sum(ii.line_total) AS total_sales,
    count(DISTINCT ii.invoice_id) AS invoice_count
   FROM public.invoice_items ii
     JOIN public.invoices i ON i.id = ii.invoice_id
  WHERE i.status = 'final'::text
  GROUP BY ii.product_id, ii.product_name_snapshot;

CREATE OR REPLACE VIEW "public"."taj_sales_monthly_summary" WITH (security_invoker=true) AS SELECT date_trunc('month'::text, issue_date::timestamp with time zone)::date AS sales_month,
    count(*) AS invoice_count,
    sum(total) AS total_sales
   FROM public.invoices
  WHERE status = 'final'::text
  GROUP BY (date_trunc('month'::text, issue_date::timestamp with time zone)::date);

CREATE OR REPLACE VIEW "public"."taj_visit_summary" WITH (security_invoker=true) AS SELECT date_trunc('day'::text, created_at)::date AS visit_date,
    count(*) AS total_visits,
    count(*) FILTER (WHERE visit_type = 'new'::text) AS new_customer_visits,
    count(*) FILTER (WHERE visit_type = 'existing'::text) AS repeat_customer_visits,
    count(*) FILTER (WHERE status = 'final'::text) AS finalized_visits
   FROM public.visit_reports
  GROUP BY (date_trunc('day'::text, created_at)::date);

ALTER TABLE private.backup_archives ENABLE ROW LEVEL SECURITY;

ALTER TABLE private.backup_daily_health ENABLE ROW LEVEL SECURITY;

ALTER TABLE private.backup_events ENABLE ROW LEVEL SECURITY;

ALTER TABLE private.backup_external_copies ENABLE ROW LEVEL SECURITY;

ALTER TABLE private.bootstrap_owner ENABLE ROW LEVEL SECURITY;

ALTER TABLE private.dropbox_connection ENABLE ROW LEVEL SECURITY;

ALTER TABLE private.dropbox_oauth_sessions ENABLE ROW LEVEL SECURITY;

ALTER TABLE private.dropbox_setup_tokens ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.activity_logs ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_accounts ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_contracts ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_evidence ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_followups ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_opportunities ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_password_recovery ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_password_recovery_attempts ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_proposals ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_requirements ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_strategy_settings ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_supplier_quotes ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_suppliers ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.cafes ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.customer_contacts ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.customer_followups ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.daily_missions ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.daily_operation_reports ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.daily_tasks ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.dashboard_config ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.dashboard_modules ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.dashboard_workflows ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.followup_notifications ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.generated_documents ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.growth_actions ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.growth_days ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.growth_finance_entries ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.growth_goals ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.growth_habit_logs ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.growth_habits ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.growth_health_logs ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.growth_learning_mission_steps ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.growth_learning_missions ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.growth_learning_sessions ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.growth_workouts ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.invoice_items ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.invoices ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.mission_requirements ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.mission_stops ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.operation_events ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.operational_missions ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.organization_members ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.organizations ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.pdf_worker_config ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.product_price_versions ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.push_subscriptions ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.push_worker_config ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.taj_neighborhood_aliases ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.taj_neighborhood_catalog ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.territories ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.territory_neighborhoods ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.user_devices ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.user_files ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.visit_reports ENABLE ROW LEVEL SECURITY;

ALTER TABLE private.backup_archives FORCE ROW LEVEL SECURITY;

ALTER TABLE private.backup_events FORCE ROW LEVEL SECURITY;

ALTER TABLE public.activity_logs FORCE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_accounts FORCE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_contracts FORCE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_evidence FORCE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_followups FORCE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_opportunities FORCE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_proposals FORCE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_requirements FORCE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_strategy_settings FORCE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_supplier_quotes FORCE ROW LEVEL SECURITY;

ALTER TABLE public.alfa_suppliers FORCE ROW LEVEL SECURITY;

ALTER TABLE public.cafes FORCE ROW LEVEL SECURITY;

ALTER TABLE public.customer_contacts FORCE ROW LEVEL SECURITY;

ALTER TABLE public.customer_followups FORCE ROW LEVEL SECURITY;

ALTER TABLE public.daily_missions FORCE ROW LEVEL SECURITY;

ALTER TABLE public.daily_tasks FORCE ROW LEVEL SECURITY;

ALTER TABLE public.dashboard_config FORCE ROW LEVEL SECURITY;

ALTER TABLE public.generated_documents FORCE ROW LEVEL SECURITY;

ALTER TABLE public.growth_actions FORCE ROW LEVEL SECURITY;

ALTER TABLE public.growth_days FORCE ROW LEVEL SECURITY;

ALTER TABLE public.growth_finance_entries FORCE ROW LEVEL SECURITY;

ALTER TABLE public.growth_goals FORCE ROW LEVEL SECURITY;

ALTER TABLE public.growth_habit_logs FORCE ROW LEVEL SECURITY;

ALTER TABLE public.growth_habits FORCE ROW LEVEL SECURITY;

ALTER TABLE public.growth_health_logs FORCE ROW LEVEL SECURITY;

ALTER TABLE public.growth_learning_sessions FORCE ROW LEVEL SECURITY;

ALTER TABLE public.growth_workouts FORCE ROW LEVEL SECURITY;

ALTER TABLE public.invoice_items FORCE ROW LEVEL SECURITY;

ALTER TABLE public.invoices FORCE ROW LEVEL SECURITY;

ALTER TABLE public.mission_requirements FORCE ROW LEVEL SECURITY;

ALTER TABLE public.mission_stops FORCE ROW LEVEL SECURITY;

ALTER TABLE public.notifications FORCE ROW LEVEL SECURITY;

ALTER TABLE public.operational_missions FORCE ROW LEVEL SECURITY;

ALTER TABLE public.organization_members FORCE ROW LEVEL SECURITY;

ALTER TABLE public.organizations FORCE ROW LEVEL SECURITY;

ALTER TABLE public.product_price_versions FORCE ROW LEVEL SECURITY;

ALTER TABLE public.products FORCE ROW LEVEL SECURITY;

ALTER TABLE public.profiles FORCE ROW LEVEL SECURITY;

ALTER TABLE public.territories FORCE ROW LEVEL SECURITY;

ALTER TABLE public.visit_reports FORCE ROW LEVEL SECURITY;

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

CREATE POLICY "taj_neighborhood_catalog_authenticated_read" ON "public"."taj_neighborhood_catalog" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "taj_neighborhood_aliases_authenticated_read" ON "public"."taj_neighborhood_aliases" AS PERMISSIVE FOR SELECT TO "authenticated" USING (true);

CREATE POLICY "growth_learning_missions_owner_select" ON "public"."growth_learning_missions" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));

CREATE POLICY "growth_learning_missions_owner_insert" ON "public"."growth_learning_missions" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND (created_by = ( SELECT auth.uid() AS uid)) AND (updated_by = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));

CREATE POLICY "growth_learning_missions_owner_update" ON "public"."growth_learning_missions" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));

CREATE POLICY "growth_learning_steps_owner_select" ON "public"."growth_learning_mission_steps" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));

CREATE POLICY "growth_learning_steps_owner_insert" ON "public"."growth_learning_mission_steps" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));

CREATE POLICY "growth_learning_steps_owner_update" ON "public"."growth_learning_mission_steps" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.can_write_org(organization_id)));

CREATE POLICY "taj_operator_scope_guard" ON "public"."activity_logs" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_supplier_quotes" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_proposals" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_followups" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_accounts" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_opportunities" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_requirements" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_evidence" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_suppliers" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_contracts" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_strategy_settings" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."growth_goals" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."growth_actions" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."growth_health_logs" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."daily_tasks" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."growth_workouts" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."growth_finance_entries" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."growth_learning_sessions" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."growth_habits" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."growth_habit_logs" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."growth_days" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_password_recovery" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."alfa_password_recovery_attempts" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."mission_requirements" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."growth_learning_missions" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."growth_learning_mission_steps" AS RESTRICTIVE FOR ALL TO "authenticated" USING ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text)) WITH CHECK ((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text));

CREATE POLICY "taj_operator_scope_guard" ON "public"."operation_events" AS RESTRICTIVE FOR ALL TO "authenticated" USING (((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text) OR (module_key = 'taj'::text) OR (module_key ~~ 'taj.%'::text))) WITH CHECK (((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text) OR (module_key = 'taj'::text) OR (module_key ~~ 'taj.%'::text)));

CREATE POLICY "taj_operator_scope_guard" ON "public"."organization_members" AS RESTRICTIVE FOR ALL TO "authenticated" USING (((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text) OR (user_id = ( SELECT auth.uid() AS uid)))) WITH CHECK (((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text) OR (user_id = ( SELECT auth.uid() AS uid))));

CREATE POLICY "taj_operator_module_scope_guard" ON "public"."dashboard_modules" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text) OR (module_key = 'taj'::text) OR (module_key ~~ 'taj.%'::text)));

CREATE POLICY "taj_operator_workflow_scope_guard" ON "public"."dashboard_workflows" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text) OR (module_key = 'taj'::text) OR (module_key ~~ 'taj.%'::text)));

CREATE POLICY "taj_operator_scope_guard" ON "public"."operational_missions" AS RESTRICTIVE FOR ALL TO "authenticated" USING (((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text) OR (source_module = 'taj'::text))) WITH CHECK (((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text) OR (source_module = 'taj'::text)));

CREATE POLICY "generated_documents_member_report_insert" ON "public"."generated_documents" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((record_type = 'section_report'::text) AND private.is_org_member(organization_id) AND (created_by = ( SELECT auth.uid() AS uid))));

CREATE POLICY "user_devices_member_select" ON "public"."user_devices" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) OR private.can_write_org(organization_id)));

CREATE POLICY "user_devices_owner_insert" ON "public"."user_devices" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));

CREATE POLICY "user_devices_owner_update" ON "public"."user_devices" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));

CREATE POLICY "push_subscriptions_owner_insert" ON "public"."push_subscriptions" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));

CREATE POLICY "push_subscriptions_owner_update" ON "public"."push_subscriptions" AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));

CREATE POLICY "push_subscriptions_owner_delete" ON "public"."push_subscriptions" AS PERMISSIVE FOR DELETE TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));

CREATE POLICY "user_files_member_select" ON "public"."user_files" AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) OR private.can_write_org(organization_id)));

CREATE POLICY "user_files_owner_insert" ON "public"."user_files" AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.is_org_member(organization_id)));

CREATE POLICY "generated_documents_taj_operator_section_scope" ON "public"."generated_documents" AS RESTRICTIVE FOR SELECT TO "authenticated" USING (((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text) OR (record_type <> 'section_report'::text) OR (COALESCE((report_payload ->> 'module'::text), ''::text) ~~ 'taj.%'::text)));

CREATE POLICY "generated_documents_taj_operator_section_insert_scope" ON "public"."generated_documents" AS RESTRICTIVE FOR INSERT TO "authenticated" WITH CHECK (((COALESCE(((auth.jwt() -> 'app_metadata'::text) ->> 'dashboard_role'::text), ''::text) <> 'taj_operator'::text) OR (record_type <> 'section_report'::text) OR (COALESCE((report_payload ->> 'module'::text), ''::text) ~~ 'taj.%'::text)));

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

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.customer_followups FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.daily_missions FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.invoices FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.product_price_versions FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.alfa_accounts FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.alfa_opportunities FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.alfa_followups FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.alfa_proposals FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.alfa_supplier_quotes FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.alfa_contracts FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.growth_actions FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.daily_tasks FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.growth_days FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.growth_learning_missions FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.growth_learning_sessions FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.growth_workouts FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.growth_goals FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();

CREATE TRIGGER sync_operational_mission_from_source AFTER INSERT OR UPDATE ON public.growth_habits FOR EACH ROW EXECUTE FUNCTION private.sync_operational_mission_from_source();
