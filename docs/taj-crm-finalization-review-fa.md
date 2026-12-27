# TAJ CRM finalization — technical review and acceptance plan

Status: review branch only. No live database migration, production deployment, merge, or data mutation is authorized by this artifact.

## Confirmed product decisions
- A visit report may optionally link to a customer profile.
- Product and sales price basis is kilogram (kg).
- PDF confirmation may happen in either the in-app preview or the PDF itself.
- New visit date is system-generated, Asia/Tehran local date, Jalali in the UI, read-only, shown inside the geographic area/boundary card.
- Existing report history, profile snapshots, 20-row entry layout, RLS, explicit final confirmation, and read-after-write verification must remain.

## Live schema observations (read-only inspection)
- public.visit_reports exists; cafe_id is nullable.
- visit_reports stores report snapshots and territory boundary snapshots; finalized_at and created_at are timestamptz.
- There is no visit_date column in the inspected schema.
- public.cafes has 5 rows; public.visit_reports has 10 rows; public.territories has 0 rows; public.taj_neighborhood_catalog has 369 rows.
- The current client displays a Jalali date in Asia/Tehran, but derives the instant from the browser clock.
- The current CRM client labels 20 report rows as profile + report and requires a profile match for safe association.
- The current client sends update_profile:false, but the inspected RPC creates a cafe row whenever cafe_id is null. Thus optional report-to-profile linkage is not yet implemented.
- The current RPC requires a territory and resolves visit snapshots from cafe/contact rows; independent report support needs a deliberate snapshot-only branch.
- The current API is authenticated and routes CRM commits through alfa_dragon_commit_crm_visit; preserve SECURITY INVOKER, RLS, organization scoping, confirmation gate, and audit events.

## Branch implementation status (not deployed)
- Added authenticated read-only `server_time` API action returning the Edge Function server timestamp.
- CRM area panel now displays the Jalali Tehran date derived from that server timestamp, labels it read-only, and blocks preview/commit if the authoritative clock cannot be loaded.
- PWA shell, app asset version, and PWA validator were updated for the branch.
- Browser-test mock now returns the server timestamp; the Jalali date assertion verifies the expected Tehran date and read-only presentation.
- These code changes exist only on this review branch; the Edge Function has not been deployed and the branch has not been merged.
- GitHub Actions workflow-run lookup returned no runs for the latest branch commit, so CI execution is not yet verified.

## Remaining implementation design (not applied)
1. Add visit_reports.visit_date DATE with a database-owned default derived from transaction time in Asia/Tehran. Backfill existing rows using (finalized_at or created_at) AT TIME ZONE 'Asia/Tehran'. Keep created_at/finalized_at unchanged.
2. Return an authoritative server timestamp from an authenticated read-only API action. Render it in the area panel using fa-IR-u-ca-persian + Asia/Tehran. Never accept a client-supplied date as authoritative. Keep the date non-editable. On API failure, show an unavailable state and block final commit rather than silently trusting the device clock.
3. Refactor the CRM commit RPC with two explicit modes:
   - linked: cafe_id supplied; validate organization ownership and optional contact linkage; update customer profile only when update_profile=true.
   - standalone: cafe_id null; require a non-empty cafe_name_snapshot; do not insert cafes or contacts; persist all report details in visit_reports snapshots; leave cafe_id null.
4. Ensure territory association remains valid without forcing a customer profile. Create/reuse a territory only under authenticated organization authorization; do not silently create customer profiles.
5. For standalone reports, either disable customer-specific follow-up records or represent follow-up in report fields/a separate supported entity that does not require cafe_id. Do not fabricate a cafe ID.
6. Verify all sales quantities/prices/invoice lines use kg consistently; normalize defaults and labels without rewriting historical values.
7. PDF preview and PDF confirmation must both bind to the exact report IDs/content and require an explicit final confirmation. Prevent duplicate commits with stable operation IDs/idempotency checks.
8. Preserve snapshot fields so later profile edits do not rewrite historical report content.

## Required automated and manual QA
- New report without selecting/creating a customer profile: saved visit_reports row has cafe_id NULL and complete snapshots; cafes count unchanged.
- New report linked to an existing cafe: correct cafe_id and organization; no cross-organization link.
- Profile edits: update_profile=false leaves cafe/contact unchanged; true updates only permitted fields.
- Contact optional/invalid/cross-cafe contact handling.
- Date: compare API timestamp, DB visit_date, and UI Jalali display at Tehran midnight boundaries; test device timezone set to Europe/Berlin and device clock offset; input remains read-only.
- History: 20-row list, month grouping/filtering, timeline order, snapshots, and PDF exports use visit_date consistently.
- Follow-up: linked and standalone paths; no orphan notifications or fabricated cafe references.
- Product and invoice unit tests: kg default, conversion/validation, historical price versions retained.
- Security: anon rejected; authenticated organization membership enforced; TAJ operator writes only through the controlled RPC; no service-role bypass exposed to client.
- Failure handling: partial multi-row commit stops safely, reports exact committed IDs, reloads state, and does not invite blind duplicate retries.
- Desktop and Android browser journeys; offline/cache regression checks; PDF worker and manual-save fallback.
- SQL migration tested against a disposable schema snapshot before any production application.

## Release gate
No production SQL, merge to main, or deployment until the migration diff, RPC diff, QA evidence, and visual preview are presented and explicitly approved.
