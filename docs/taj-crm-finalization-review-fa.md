# TAJ CRM finalization — implementation and QA status

Status: implementation is on the isolated review branch and draft PR #46 only. No live database migration, production deployment, merge, or live data mutation has been performed.

## Confirmed product decisions
- A visit report may be independent, linked to an existing customer profile, or create a new profile.
- Product and sales price basis is kilogram (kg).
- Final confirmation uses the in-app report preview; PDF export remains available from report history.
- New visit date is system-generated from the database clock in Asia/Tehran, displayed as Jalali, read-only, inside the area/boundaries card.
- Existing report history, profile snapshots, 20-row entry layout, RLS, explicit final confirmation, and read-after-write verification remain required.

## Live schema observations (read-only)
- `public.visit_reports.cafe_id` is nullable; reports already contain customer and territory snapshot columns.
- There was no dedicated `visit_date` column in the production schema when inspected.
- Production counts at inspection: cafes=5, visit_reports=10, territories=0, taj_neighborhood_catalog=369.
- The original commit RPC created a cafe whenever `cafe_id` was null; nullable schema alone did not provide standalone reporting.
- Product unit inspection: all 29 `products.default_unit` rows and all 29 `product_price_versions.unit` rows were `kg`. No `invoice_items` rows existed to validate yet.
- Production data/schema has not been changed by this review.

## Branch implementation (not deployed)
- Added authenticated database-time RPC `alfa_dragon_server_time`; the Edge Function reads it through the authenticated user client. The UI displays its timestamp as Jalali/Tehran and blocks preview/commit if it cannot be loaded.
- The commit path carries the date used in the preview; the database rejects finalization if Tehran's date crossed midnight before confirmation. The database trigger remains the authoritative source and prevents later date edits.
- Added `visit_reports.visit_date`, backfill from the original report creation timestamp in Asia/Tehran, immutable insert/update trigger, and an organization-scoped operation ID with a unique index for idempotent retries.
- Reworked both `alfa_dragon_commit_crm_visit` and `alfa_dragon_finalize_crm_draft`:
  - linked mode validates organization ownership; existing customer/contact records are not changed when `update_profile=false`;
  - optional profile creation is explicit;
  - standalone mode leaves `cafe_id` null and writes customer/contact details to report snapshots without inserting a cafe or contact;
  - follow-ups for standalone reports attach to `visit_report_id` with `cafe_id` null, so they do not create orphan customer references;
  - retries with the same organization + operation ID return the original report instead of duplicating it.
- CRM row UI now has an explicit profile-link/create checkbox. It defaults off for a new customer, turns on when an existing profile is selected, and can be turned off to save a standalone snapshot.
- History month grouping, filtering, timeline ordering, and latest-report selection now prefer `visit_date`.
- PDF worker labels `visit_date` as the Tehran Jalali visit date.
- Read-after-write verification checks the report's actual `cafe_id` and `visit_date`; it checks a cafe row only when the report was meant to link/create a profile.
- PWA cache versions and the static PWA validator were updated for the branch assets.

## QA status
- An earlier iteration of the migration passed the isolated Supabase migration reset and RLS smoke test. The later addition of draft-finalization support and the date-bound confirmation guard still requires a fresh isolated run.
- At commit `77d6481`, backend type-check, PWA validation, dashboard validation, demo validation, and isolated database validation completed successfully. The browser test run was cancelled because newer commits were pushed while it was running.
- A PWA validation failure on an earlier commit was traced to stale expected asset versions in `scripts/validate_pwa.py`; the validator was updated. The next run must confirm the fix on the latest head.
- Latest branch commits after `77d6481` have not yet completed a full CI/browser pass. Do not treat the current branch as release-ready until those runs finish.
- PDF export, desktop/Android journeys, midnight date guard, linked/standalone follow-up paths, and no-duplicate retry behavior still need final end-to-end evidence.

## Remaining QA gates
- Standalone report: cafe count unchanged; `cafe_id=NULL`; customer/contact/territory snapshots complete.
- Existing profile linked: correct cafe and organization; no cross-organization references.
- New profile checkbox: exactly one cafe and optional contact created only when explicitly selected.
- `update_profile=false`: no existing cafe/contact mutation.
- Standalone and linked follow-up paths: no orphan notification; standalone follow-up keeps `cafe_id=NULL` and a valid `visit_report_id`.
- Date: compare database RPC timestamp, `visit_date`, and Jalali UI at Tehran midnight; test device timezone Europe/Berlin and an intentionally offset device clock; verify date remains non-editable and stale preview date is rejected.
- History: 20-row layout, month grouping/filtering, timeline order, snapshots, and PDF export use `visit_date`.
- Units: keep kg defaults and historical price versions; validate invoice creation once invoice-item fixtures exist.
- Security: anon rejected; authenticated organization membership enforced; TAJ operator writes only through the controlled RPC; no service-role key exposed to the client.
- Failure/retry: partial multi-row commit stops safely, exact committed IDs are reported, reload recovers state, and same operation ID cannot duplicate.
- Desktop and Android browser journeys, PWA cache behavior, PDF worker and manual-save fallback.
- Run the full migration set against a disposable schema snapshot after the latest migration edit.

## Release gate
No production SQL, merge to `main`, or deployment until the latest migration, backend, PWA, browser, PDF, and visual QA results are reviewed and the user explicitly approves final integration and release.
