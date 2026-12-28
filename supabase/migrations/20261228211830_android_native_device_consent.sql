-- Native Android app registration and one-time per-device background-sync consent.
-- WorkManager is used for scheduled sync; no overlay or battery-optimization exemption is requested.
alter table public.user_devices
  drop constraint if exists user_devices_device_type_check;

alter table public.user_devices
  add constraint user_devices_device_type_check
  check (device_type in ('android_native','android_pwa','android_browser','desktop_pwa','desktop_web','other'));

alter table public.user_devices
  add column if not exists app_version text,
  add column if not exists os_version text,
  add column if not exists permission_setup_completed boolean not null default false,
  add column if not exists permission_setup_completed_at timestamptz,
  add column if not exists background_sync_consent boolean not null default false,
  add column if not exists background_sync_consent_at timestamptz,
  add column if not exists background_sync_revoked_at timestamptz,
  add column if not exists background_sync_status text not null default 'not_configured',
  add column if not exists background_sync_checked_at timestamptz,
  add column if not exists background_execution_allowed boolean not null default false,
  add column if not exists background_restricted boolean not null default false,
  add column if not exists battery_optimization_exempt boolean not null default false;

alter table public.user_devices
  drop constraint if exists user_devices_background_sync_status_check;

alter table public.user_devices
  add constraint user_devices_background_sync_status_check
  check (background_sync_status in ('not_configured','scheduled','restricted','disabled','unsupported','error'));

comment on column public.user_devices.permission_setup_completed is
  'True after the one-time setup/consent flow has been completed on this specific device.';
comment on column public.user_devices.background_sync_consent is
  'User consent for scheduled background synchronization on this specific device; not an Android OS permission.';
comment on column public.user_devices.background_sync_status is
  'Last device-reported WorkManager/background scheduling state; the OS state must be rechecked locally on every app launch.';

comment on column public.user_devices.background_execution_allowed is 'Device-reported Android background restriction check; this is not a guarantee of exact execution time.';
comment on column public.user_devices.background_restricted is 'True when Android reports the app is background-restricted on this device.';
comment on column public.user_devices.battery_optimization_exempt is 'Informational only; WorkManager does not require battery-optimization exemption.';
