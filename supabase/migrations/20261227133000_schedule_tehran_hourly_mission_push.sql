-- Repeat same-day mission prompts to active managers on the Tehran hourly schedule.
-- This migration is intentionally branch-only until the user approves production rollout.
ALTER TABLE public.operational_missions
  ADD COLUMN IF NOT EXISTS hourly_reminder_last_sent_at timestamptz;

CREATE INDEX IF NOT EXISTS operational_missions_tehran_day_pending_idx
  ON public.operational_missions (((deadline_at AT TIME ZONE 'Asia/Tehran')::date), status)
  WHERE deadline_at IS NOT NULL AND status NOT IN ('completed','cancelled');

CREATE OR REPLACE FUNCTION public.alfa_dragon_dispatch_operational_mission_alerts()
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_row record;
  v_count integer := 0;
  v_recipient uuid;
  v_local_now timestamp without time zone;
  v_hour_slot timestamptz;
  v_module_label text;
  v_prompt text;
BEGIN
  v_local_now := pg_catalog.now() AT TIME ZONE 'Asia/Tehran';
  v_hour_slot := pg_catalog.date_trunc('hour', v_local_now) AT TIME ZONE 'Asia/Tehran';

  -- One reminder per mission per Tehran clock-hour, 10:00 through 22:59.
  -- Each active owner/admin/manager receives their own in-app + push queue item.
  IF pg_catalog.extract(hour FROM v_local_now)::integer BETWEEN 10 AND 22 THEN
    FOR v_row IN
      SELECT m.id, m.organization_id, m.source_module, m.title, m.deadline_at,
             m.hourly_reminder_last_sent_at
      FROM public.operational_missions AS m
      WHERE m.status NOT IN ('completed','cancelled')
        AND m.deadline_at IS NOT NULL
        AND (m.deadline_at AT TIME ZONE 'Asia/Tehran')::date = v_local_now::date
        AND (m.hourly_reminder_last_sent_at IS NULL OR m.hourly_reminder_last_sent_at < v_hour_slot)
      ORDER BY m.deadline_at
      FOR UPDATE OF m SKIP LOCKED
    LOOP
      v_module_label := CASE v_row.source_module
        WHEN 'taj' THEN 'TAJ'
        WHEN 'alfa' THEN 'ALFA'
        WHEN 'growth' THEN 'GROWTH'
        WHEN 'smart' THEN 'SMART'
        ELSE pg_catalog.upper(v_row.source_module)
      END;
      IF pg_catalog.extract(hour FROM v_local_now)::integer % 2 = 0 THEN
        v_prompt := 'ماموریت «' || v_row.title || '» ماژول ' || v_module_label || ' رو انجام دادی؟';
      ELSE
        v_prompt := 'ماموریت «' || v_row.title || '» ماژول ' || v_module_label || ' اگه تکمیلش کردی بیا ثبتش بزن.';
      END IF;

      FOR v_recipient IN
        SELECT DISTINCT om.user_id
        FROM public.organization_members AS om
        WHERE om.organization_id = v_row.organization_id
          AND om.status = 'active'
          AND om.role IN ('owner','admin','manager')
      LOOP
        INSERT INTO public.notifications(
          source_module, record_type, record_id, title, body, notification_type,
          scheduled_at, is_read, is_dismissed, organization_id, created_by,
          recipient_id, delivery_status
        ) VALUES (
          v_row.source_module, 'operational_mission_hourly', v_row.id,
          'یادآوری مأموریت', v_prompt, 'reminder',
          v_hour_slot, false, false, v_row.organization_id, NULL,
          v_recipient, 'queued'
        );
        v_count := v_count + 1;
      END LOOP;

      UPDATE public.operational_missions
      SET hourly_reminder_last_sent_at = v_hour_slot,
          updated_at = pg_catalog.now()
      WHERE id = v_row.id;
    END LOOP;
  END IF;

  -- Preserve the existing start, overdue and escalation alerts.
  FOR v_row IN
    SELECT m.id, m.organization_id, m.source_module, m.title, m.description,
           m.deadline_at, m.planned_start_at, m.assigned_to,
           m.overdue_alerted_at, m.escalated_alerted_at, m.start_reminder_sent_at,
           (SELECT om.user_id
            FROM public.organization_members AS om
            WHERE om.organization_id = m.organization_id
              AND om.role = 'owner' AND om.status = 'active'
            ORDER BY om.created_at LIMIT 1) AS manager_id
    FROM public.operational_missions AS m
    WHERE m.status NOT IN ('completed','cancelled')
      AND (
        (m.deadline_at IS NOT NULL AND m.deadline_at <= pg_catalog.now() AND m.overdue_alerted_at IS NULL)
        OR (m.deadline_at IS NOT NULL AND m.deadline_at <= pg_catalog.now() - interval '6 hours' AND m.escalated_alerted_at IS NULL)
        OR (m.planned_start_at IS NOT NULL AND m.planned_start_at <= pg_catalog.now() + interval '30 minutes' AND m.start_reminder_sent_at IS NULL)
      )
    ORDER BY pg_catalog.coalesce(m.planned_start_at,m.deadline_at)
    FOR UPDATE OF m SKIP LOCKED
  LOOP
    v_recipient := pg_catalog.coalesce(v_row.assigned_to,v_row.manager_id);
    IF v_row.planned_start_at IS NOT NULL
       AND v_row.planned_start_at <= pg_catalog.now() + interval '30 minutes'
       AND v_row.start_reminder_sent_at IS NULL THEN
      INSERT INTO public.notifications(
        source_module,record_type,record_id,title,body,notification_type,scheduled_at,
        is_read,is_dismissed,organization_id,created_by,recipient_id,delivery_status
      ) VALUES (
        v_row.source_module,'operational_mission_start',v_row.id,
        CASE WHEN v_row.planned_start_at > pg_catalog.now()
          THEN 'یادآوری شروع مأموریت: ' || v_row.title
          ELSE 'زمان شروع مأموریت فرا رسیده: ' || v_row.title END,
        CASE WHEN v_row.planned_start_at > pg_catalog.now()
          THEN 'کمتر از ۳۰ دقیقه تا شروع برنامه‌ریزی‌شده باقی مانده است.'
          ELSE 'زمان شروع برنامه‌ریزی‌شده فرا رسیده است.' END,
        'reminder',v_row.planned_start_at,false,false,v_row.organization_id,NULL,v_recipient,'queued'
      );
      UPDATE public.operational_missions
      SET start_reminder_sent_at = pg_catalog.now()
      WHERE id = v_row.id;
      v_count := v_count + 1;
    END IF;
    IF v_row.deadline_at IS NOT NULL
       AND v_row.deadline_at <= pg_catalog.now()
       AND v_row.overdue_alerted_at IS NULL THEN
      INSERT INTO public.notifications(
        source_module,record_type,record_id,title,body,notification_type,scheduled_at,
        is_read,is_dismissed,organization_id,created_by,recipient_id,delivery_status
      ) VALUES (
        v_row.source_module,'operational_mission_overdue',v_row.id,
        'مهلت مأموریت به پایان رسید: ' || v_row.title,
        pg_catalog.coalesce(v_row.description,'برای این مأموریت هنوز نتیجه نهایی ثبت نشده است.'),
        'warning',v_row.deadline_at,false,false,v_row.organization_id,NULL,v_recipient,'queued'
      );
      UPDATE public.operational_missions
      SET overdue_alerted_at = pg_catalog.now()
      WHERE id = v_row.id;
      v_count := v_count + 1;
    END IF;
    IF v_row.deadline_at IS NOT NULL
       AND v_row.deadline_at <= pg_catalog.now() - interval '6 hours'
       AND v_row.escalated_alerted_at IS NULL THEN
      INSERT INTO public.notifications(
        source_module,record_type,record_id,title,body,notification_type,scheduled_at,
        is_read,is_dismissed,organization_id,created_by,recipient_id,delivery_status
      ) VALUES (
        v_row.source_module,'operational_mission_escalated',v_row.id,
        'هشدار مدیریتی: مأموریت بیش از ۶ ساعت معوق است — ' || v_row.title,
        'برای این مأموریت نتیجه نهایی ثبت نشده است. لطفاً وضعیت و اقدام بعدی را بررسی کنید.',
        'warning',v_row.deadline_at,false,false,v_row.organization_id,NULL,
        pg_catalog.coalesce(v_row.manager_id,v_row.assigned_to),'queued'
      );
      UPDATE public.operational_missions
      SET escalated_alerted_at = pg_catalog.now()
      WHERE id = v_row.id;
      v_count := v_count + 1;
    END IF;
  END LOOP;
  RETURN v_count;
END;
$function$;

REVOKE ALL ON FUNCTION public.alfa_dragon_dispatch_operational_mission_alerts() FROM PUBLIC, anon, authenticated;
