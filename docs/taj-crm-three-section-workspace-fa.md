# TAJ CRM — Three-Section Live Workspace

- Version: 1.0.0
- Canonical module: `taj.crm`
- Runtime workflow: Supabase `dashboard_workflows.workflow_version = 15`
- UI source: `public/app.js` and `public/styles.css`
- Business source of truth: Supabase, queried with the authenticated user's JWT and existing RLS.

## 1. CRM entry behavior

When the authenticated dashboard opens the TAJ CRM module, it must immediately read the declared source tables and render the workspace. No typed command or extra navigation step is required inside the CRM module.

Required source data:
- `visit_reports` — report detail and historical insight.
- `taj_crm_visit_reports_default` — default finalized-report list.
- `cafes` — stable customer identities and profile.
- `customer_contacts` — contact and manager identity.
- `customer_followups` — follow-up details.
- `taj_neighborhood_catalog` and `taj_neighborhood_aliases` — live neighborhood lookup.
- `territories` — previously committed visit areas.

Only authenticated, RLS-visible records may be rendered. An inaccessible table must be shown as an error, not as an empty table. Draft reports remain hidden in the default history view.

## 2. Section one — previous reports

- Display finalized reports automatically on CRM entry.
- Source: `taj_crm_visit_reports_default`; details from `visit_reports`.
- Group by the existing persisted customer classification, then month and visit date.
- Filters: customer category, month/date range, customer, visit type and status.
- Read-only; no editing or deletion from history.
- Drafts are excluded from default lists and are only shown on explicit request.

## 3. Section two — new visit area

- Area name is a text field with immediate filtering against the live-loaded neighborhood catalog.
- Suggestions show canonical neighborhood name, municipality district and validation status.
- A user may enter a custom area name when no catalog suggestion is appropriate.
- Current date is displayed automatically in the `Asia/Tehran` timezone.
- North, south, east and west boundaries are always blank on a new form, regardless of selected area.
- The four boundaries are user-entered only. Neighborhood selection must never populate or infer a boundary.
- A territory is created only as part of a confirmed report commit. If the first report creates it, subsequent rows in the same confirmed batch reuse the returned territory ID.

## 4. Section three — twenty customer/report rows

Exactly 20 independent rows are displayed. Every row contains:
- Customer name search.
- Customer profile block.
- Visit report block.

### Existing customer
- Search filters the five currently known customer profiles as the user types.
- A candidate must be explicitly selected before its stable `cafes.id` can be used.
- The profile shows the stored cafe code and UUID, address, phone, monthly consumption, current supplier, needs/product line, primary contact and latest finalized report insight.
- Missing source values stay blank or are labelled unavailable; they are never inferred.
- Existing profile fields are read-only during report entry unless a separate approved profile-update workflow is introduced.

### New customer
- If no existing profile is selected, the row is treated as a new-customer draft.
- A temporary client UUID identifies the draft row only. It is not represented as a persisted customer ID.
- Profile fields begin blank and are entered manually by the user.
- The permanent database ID and cafe code are generated only during the confirmed CRM commit.
- Before commit, the API's duplicate-candidate guard must run. A possible match requires explicit selection; it must not silently create a duplicate.

### Visit report
Each row includes report text, cooperation status, follow-up date/time and follow-up details. Empty rows are not submitted.

## 5. Preview and final confirmation

- The user previews the area, all four manually entered boundaries, date, customer identities and all completed reports.
- No database write occurs during typing, autocomplete, profile selection or preview.
- A separate explicit final confirmation is required.
- The existing `crm_commit` API is one customer/report per authenticated RPC call. A multi-row confirmation processes non-empty rows sequentially, stops on the first error, reuses the first committed territory ID, and reads each saved cafe/report back by its returned ID.
- If a commit succeeds but read-back fails, the UI must report an uncertain state and must not retry automatically.
- No physical deletion is permitted. Existing records and report history must be preserved.

## 6. Database alignment

The existing schema already contains the required tables and columns:
- `cafes` for stable customer identity and profile.
- `customer_contacts` for manager/contact details.
- `visit_reports` for visit history and report snapshots.
- `customer_followups` for dated next actions.
- `territories` for area names and four manual boundaries.
- `taj_neighborhood_catalog` / `taj_neighborhood_aliases` for autocomplete.

No extra 20-row table is created: the 20 rows are UI draft slots. Each completed row becomes its own normal `visit_reports` record after confirmation. The workflow registry is the persistent contract for this interface.

## 7. Security and integrity

- All business reads and writes use the caller's authenticated JWT and existing RLS.
- No service-role key may enter the browser.
- Do not weaken RLS or create public/anonymous access to customer data.
- Existing customer records are not modified by visit submission unless an explicit profile-update workflow is later authorized.
- Final writes use the existing `alfa_dragon_commit_crm_visit` SECURITY INVOKER path.
- Read-back verification is mandatory.
- Never claim success without a successful API response and matching read-back.

## 8. Implementation note

The standalone authenticated dashboard source now renders the three-section CRM workspace and 20 report rows. The ChatGPT conversation can reconstruct and operate the conversational draft, but DIL controls do not directly invoke arbitrary Supabase endpoints; direct persistence remains tied to the authenticated dashboard/API session.


## 9. Additive case-file presentation update (2026-12-19)

- The CRM case-file visual layer is additive. Existing source tables, fields, customer profile fields, report fields, preview/confirmation flow, and RLS-backed operations are retained.
- The twenty report rows now place all customer/profile/report details inside each row collapsible body. Rows start closed; opening one row closes the others. The row heading can show the selected customer name.
- The history/archive is collapsed by default and opens on explicit user action. Topic filters are provided for Jalali month/date, product/blend text, activity/status, and visit goal/need text. Filters operate on already loaded RLS-visible report data; no new data is fabricated.
- Layout uses responsive case-file cards for Android/mobile, tablet, and desktop web. No database schema or existing customer data is removed or overwritten.
- This update is being prepared on branch feature/taj-crm-casework-responsive; it must not be merged into main before user review.
