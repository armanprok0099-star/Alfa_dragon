-- Branch-only release candidate. Do not apply to production until final user approval.
-- Adds a dedicated read-only TAJ action submodule, personal monthly sales targets,
-- idempotent Jalali month reminders, and an invoice-specific PDF request RPC.

-- TAJ CRM reads all related records needed by the customer profile and target gauge.
UPDATE public.dashboard_workflows w
SET source_tables = ARRAY(
      SELECT DISTINCT t
      FROM unnest(COALESCE(w.source_tables, ARRAY[]::text[]) ||
        ARRAY['cafes','customer_contacts','customer_followups','visit_reports','invoices','invoice_items',
              'operational_missions','daily_missions','mission_stops','territories','notifications']::text[]) AS t
      ORDER BY t
    ),
    workflow = jsonb_set(
      COALESCE(w.workflow, '{}'::jsonb),
      '{operational_contract,read_tables}',
      (
        SELECT to_jsonb(array_agg(DISTINCT t ORDER BY t))
        FROM unnest(
          COALESCE(ARRAY(SELECT jsonb_array_elements_text(COALESCE(w.workflow #> '{operational_contract,read_tables}', '[]'::jsonb))), ARRAY[]::text[])
          || ARRAY['cafes','customer_contacts','customer_followups','visit_reports','invoices','invoice_items',
                   'operational_missions','daily_missions','mission_stops','territories','notifications']::text[]
        ) AS t
      ),
      true
    ),
    workflow_version = workflow_version + 1,
    updated_at = now()
WHERE w.module_key = 'taj.crm' AND w.is_enabled = true;

-- A dedicated submodule appears under TAJ. It is intentionally read-only:
-- users open the source CRM/mission workspace to complete the owning record.
INSERT INTO public.dashboard_modules(module_key,title,is_enabled,sort_order,parent_key)
VALUES ('taj.actions','اقدامات و پیگیری‌ها',true,6,'taj')
ON CONFLICT (module_key) DO UPDATE
SET title=EXCLUDED.title,is_enabled=true,sort_order=6,parent_key='taj',updated_at=now();

INSERT INTO public.dashboard_workflows(module_key,workflow_version,navigation_mode,write_policy,workflow,source_tables,is_enabled,updated_at)
VALUES (
  'taj.actions',1,'in_place','read_only',
  jsonb_build_object(
    'operational_contract',jsonb_build_object(
      'entry_table',NULL,
      'read_tables',jsonb_build_array('cafes','customer_followups','operational_missions','daily_missions','mission_stops','territories','notifications','organizations'),
      'write_tables',jsonb_build_array()
    ),
    'specialized_flow',jsonb_build_object(
      'contract_version','1.0.0',
      'purpose','مرکز واحد اقدامات و پیگیری‌های TAJ با تمرکز بر موعدهای گذشته و گزارش‌های تکمیل‌نشده.',
      'execution_sequence',jsonb_build_array(
        'خواندن موعدها و وضعیت‌های واقعی',
        'تشخیص پیگیری و مأموریت باز با موعد گذشته',
        'گروه‌بندی بر اساس محدوده و مشتری',
        'نمایش جزئیات در پنجره شناور',
        'ارجاع به CRM یا مأموریت برای ثبت گزارش نهایی'
      ),
      'validation_rules',jsonb_build_array(
        'فقط رکوردهای واقعی و قابل‌دسترسی با RLS',
        'موارد بسته‌شده یا لغوشده نمایش داده نشوند',
        'این زیرماژول منبع اصلی را تغییر نمی‌دهد'
      )
    )
  ),
  ARRAY['cafes','customer_followups','operational_missions','daily_missions','mission_stops','territories','notifications','organizations']::text[],
  true,now()
)
ON CONFLICT (module_key) DO UPDATE
SET workflow_version=public.dashboard_workflows.workflow_version+1,
    navigation_mode='in_place',
    write_policy='read_only',
    workflow=EXCLUDED.workflow,
    source_tables=EXCLUDED.source_tables,
    is_enabled=true,
    updated_at=now();

CREATE TABLE IF NOT EXISTS public.taj_sales_targets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  jalali_year integer NOT NULL CHECK (jalali_year BETWEEN 1300 AND 1600),
  jalali_month integer NOT NULL CHECK (jalali_month BETWEEN 1 AND 12),
  month_start date NOT NULL,
  next_month_start date NOT NULL,
  target_amount_toman numeric(18,2) NOT NULL CHECK (target_amount_toman > 0),
  is_enabled boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT taj_sales_targets_month_range_check CHECK (next_month_start > month_start),
  CONSTRAINT taj_sales_targets_owner_month_unique UNIQUE (organization_id,user_id,jalali_year,jalali_month)
);

ALTER TABLE public.taj_sales_targets ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.taj_sales_targets FROM anon;
GRANT SELECT,INSERT,UPDATE ON public.taj_sales_targets TO authenticated;

DROP POLICY IF EXISTS taj_sales_targets_select_own ON public.taj_sales_targets;
CREATE POLICY taj_sales_targets_select_own ON public.taj_sales_targets
FOR SELECT TO authenticated
USING (user_id=auth.uid() AND private.is_org_member(organization_id));

DROP POLICY IF EXISTS taj_sales_targets_insert_own ON public.taj_sales_targets;
CREATE POLICY taj_sales_targets_insert_own ON public.taj_sales_targets
FOR INSERT TO authenticated
WITH CHECK (user_id=auth.uid() AND private.is_org_member(organization_id));

DROP POLICY IF EXISTS taj_sales_targets_update_own ON public.taj_sales_targets;
CREATE POLICY taj_sales_targets_update_own ON public.taj_sales_targets
FOR UPDATE TO authenticated
USING (user_id=auth.uid() AND private.is_org_member(organization_id))
WITH CHECK (user_id=auth.uid() AND private.is_org_member(organization_id));

CREATE TABLE IF NOT EXISTS public.taj_sales_target_notification_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  target_id uuid NOT NULL REFERENCES public.taj_sales_targets(id) ON DELETE CASCADE,
  organization_id uuid NOT NULL REFERENCES public.organizations(id) ON DELETE CASCADE,
  recipient_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  local_date date NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT taj_sales_target_notification_log_once_per_day UNIQUE(target_id,local_date)
);
ALTER TABLE public.taj_sales_target_notification_log ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.taj_sales_target_notification_log FROM anon,authenticated,public;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.taj_sales_target_notification_log TO service_role;

CREATE OR REPLACE FUNCTION public.alfa_dragon_enqueue_taj_sales_target_reminders()
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_local_date date := (pg_catalog.clock_timestamp() AT TIME ZONE 'Asia/Tehran')::date;
  v_local_time time := (pg_catalog.clock_timestamp() AT TIME ZONE 'Asia/Tehran')::time;
  v_target record;
  v_actual numeric(18,2);
  v_remaining numeric(18,2);
  v_remaining_percent numeric(6,2);
  v_days_remaining integer;
  v_day_of_month integer;
  v_log_id uuid;
  v_body text;
  v_count integer := 0;
BEGIN
  -- Send at 09:00 Tehran time; the first three minutes allow a retry window.
  IF extract(hour FROM v_local_time) <> 9 OR extract(minute FROM v_local_time) > 2 THEN
    RETURN 0;
  END IF;

  FOR v_target IN
    SELECT id,organization_id,user_id,month_start,next_month_start,target_amount_toman
    FROM public.taj_sales_targets
    WHERE is_enabled=true
      AND month_start <= v_local_date
      AND next_month_start > v_local_date
  LOOP
    v_days_remaining := greatest(0,(v_target.next_month_start-v_local_date)-1);
    v_day_of_month := v_local_date-v_target.month_start+1;
    IF v_day_of_month <> 20 AND v_days_remaining NOT BETWEEN 1 AND 5 THEN
      CONTINUE;
    END IF;

    SELECT COALESCE(SUM(
      CASE
        WHEN upper(COALESCE(currency,'TOMAN'))='IRR' THEN total/10
        WHEN upper(COALESCE(currency,'TOMAN')) IN ('TOMAN','IRT') THEN total
        ELSE 0
      END
    ),0)
    INTO v_actual
    FROM public.invoices
    WHERE organization_id=v_target.organization_id
      AND status='final'
      AND issue_date >= v_target.month_start
      AND issue_date < v_target.next_month_start;

    v_remaining := greatest(0,v_target.target_amount_toman-v_actual);
    IF v_remaining <= 0 THEN
      CONTINUE;
    END IF;
    v_remaining_percent := round((v_remaining/nullif(v_target.target_amount_toman,0))*100,1);

    INSERT INTO public.taj_sales_target_notification_log(target_id,organization_id,recipient_id,local_date)
    VALUES(v_target.id,v_target.organization_id,v_target.user_id,v_local_date)
    ON CONFLICT(target_id,local_date) DO NOTHING
    RETURNING id INTO v_log_id;
    IF v_log_id IS NULL THEN
      CONTINUE;
    END IF;

    IF v_day_of_month=20 THEN
      v_body := 'فقط '||v_days_remaining||' روز تا پایان ماه مانده و هنوز '||
        to_char(v_remaining,'FM999G999G999G999G990')||' تومان ('||
        to_char(v_remaining_percent,'FM990D0')||'٪) تا تکمیل چالش فروش محصولات TAJ باقی مانده. نیاز به برنامه‌ریزی و بررسی مأموریت‌ها و پیگیری‌ها داری؟';
    ELSE
      v_body := 'فقط '||v_days_remaining||' روز تا سر ماه مانده و هنوز '||
        to_char(v_remaining,'FM999G999G999G999G990')||' تومان معادل '||
        to_char(v_remaining_percent,'FM990D0')||'٪ تا تکمیل چالش فروش باقی مانده. پرقدرت ادامه بده؛ تو می‌تونی!';
    END IF;

    INSERT INTO public.notifications(
      source_module,record_type,record_id,title,body,notification_type,scheduled_at,
      is_read,is_dismissed,organization_id,created_by,recipient_id,delivery_status
    ) VALUES (
      'taj','taj_sales_target',v_target.id,
      CASE WHEN v_day_of_month=20 THEN 'یادآوری تارگت فروش TAJ — روز بیستم' ELSE 'یادآوری روزشمار تارگت فروش TAJ' END,
      v_body,'reminder',pg_catalog.now(),false,false,v_target.organization_id,NULL,v_target.user_id,'queued'
    );
    v_count := v_count+1;
    v_log_id := NULL;
  END LOOP;
  RETURN v_count;
END;
$function$;

REVOKE ALL ON FUNCTION public.alfa_dragon_enqueue_taj_sales_target_reminders() FROM public,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.alfa_dragon_enqueue_taj_sales_target_reminders() TO service_role;

DO $schedule$
BEGIN
  IF NOT EXISTS(SELECT 1 FROM cron.job WHERE jobname='alfa-dragon-taj-sales-target-reminders') THEN
    PERFORM cron.schedule(
      'alfa-dragon-taj-sales-target-reminders',
      '* * * * *',
      'SELECT public.alfa_dragon_enqueue_taj_sales_target_reminders();'
    );
  END IF;
END;
$schedule$;

CREATE OR REPLACE FUNCTION public.request_taj_invoice_pdf(p_invoice_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path='pg_catalog','public','auth','private','pg_temp'
AS $function$
DECLARE
  v_invoice public.invoices%rowtype;
  v_document_id uuid := gen_random_uuid();
  v_file_name text;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'AUTH_REQUIRED'; END IF;
  SELECT * INTO v_invoice
  FROM public.invoices
  WHERE id=p_invoice_id AND status='final'
  FOR SHARE;
  IF NOT FOUND THEN RAISE EXCEPTION 'FINAL_INVOICE_NOT_FOUND'; END IF;
  IF NOT private.is_org_member(v_invoice.organization_id) THEN RAISE EXCEPTION 'ORGANIZATION_ACCESS_DENIED'; END IF;
  IF v_invoice.cafe_id IS NULL OR NOT EXISTS(
    SELECT 1 FROM public.cafes c
    WHERE c.id=v_invoice.cafe_id AND c.organization_id=v_invoice.organization_id
  ) THEN RAISE EXCEPTION 'INVOICE_CUSTOMER_REQUIRED'; END IF;
  IF NOT EXISTS(
    SELECT 1 FROM public.dashboard_workflows w
    WHERE w.is_enabled AND w.module_key IN ('taj.crm','taj.sales')
      AND 'invoices'=ANY(w.source_tables)
  ) THEN RAISE EXCEPTION 'INVOICE_PDF_SOURCE_NOT_ALLOWED'; END IF;

  v_file_name := 'TAJ-invoice-'||v_invoice.invoice_number||'.pdf';
  INSERT INTO public.generated_documents(
    id,organization_id,record_type,record_id,file_name,status,created_by
  ) VALUES(
    v_document_id,v_invoice.organization_id,'invoice',v_invoice.id,v_file_name,'pending',auth.uid()
  );
  RETURN jsonb_build_object('document_id',v_document_id,'status','pending','file_name',v_file_name);
END;
$function$;

REVOKE ALL ON FUNCTION public.request_taj_invoice_pdf(uuid) FROM public,anon;
GRANT EXECUTE ON FUNCTION public.request_taj_invoice_pdf(uuid) TO authenticated;
