# Android per-device background sync consent

## User control
- Background sync is opt-in. A fresh login does not open a consent dialog or enable a worker.
- The user opens **تنظیم همگام‌سازی این دستگاه** inside the app and explicitly enables or disables sync.
- The settings view identifies the current install by manufacturer/model and the first eight characters of its installation UUID.
- Consent is scoped to the authenticated user and this installation. A second phone/tablet must be configured separately.
- Revoking consent is sent to the API before local state is changed; the unique periodic worker is cancelled.

## Device identity and persistence
- SecureSessionStore.deviceIdentity() creates and retains a random installation UUID in encrypted app preferences.
- ApiClient.registerDevice() sends the UUID with the authenticated user's session to device_register.
- The API upserts public.user_devices by organization, user, and installation identity.
- The database records consent, consent/revocation timestamps, setup completion, notification permission, background restriction state, battery-optimization exemption state, and the last background status check.
- The client validates the API's returned device row before scheduling work.
- The migration and Edge Function changes are branch-only until the release is explicitly approved.

## Android execution checks
- ActivityManager.isBackgroundRestricted() is checked on app start/resume, before scheduling, and again inside the worker.
- If Android reports background restriction, the app records restricted, cancels the periodic worker, and directs the user to this app's Android settings. Returning to the app triggers a fresh check.
- PowerManager.isIgnoringBatteryOptimizations() is recorded for diagnostics only. A battery-optimization exemption is not required for WorkManager and is not requested.
- POST_NOTIFICATIONS is separate and optional. Denying notifications does not disable background synchronization; it only prevents visible reminders.
- If WorkManager enqueue/read-back fails, the app does not report the worker as scheduled and cancels the work.

## Scheduling limits
- WorkManager periodic sync is configured at its minimum supported interval of 15 minutes and requires network connectivity.
- Android may defer execution because of Doze, battery optimization, vendor power management, lack of network, or force-stop. The interval is not an exact execution promise.
- If a worker detects the explicit Android background-restricted state, it updates the server status and cancels the unique periodic work. Opening the app rechecks the state and can schedule it again after the restriction is removed.

## Release verification
- Static contract validation checks manual consent, no automatic consent prompt, device identity, Android restriction checks, API/database fields, worker cancellation, and WorkManager read-back.
- CI must also pass Kotlin compilation, unit tests, fresh-install emulator smoke tests, isolated database migration tests, and browser/backend checks.
- A green login-screen smoke test alone is not evidence that every business workflow or UI control is complete.