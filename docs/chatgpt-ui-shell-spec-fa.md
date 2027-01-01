# ALFA DRAGON — ChatGPT UI Shell & Bootstrap Specification

- Spec ID: `alfa_dragon_chat_shell`
- Version: `1.3.0`
- Canonical runtime source: Supabase project `lfzpyxfpktkpoemsivyj`, `dashboard_modules` and `dashboard_workflows`.
- This repository copy is a versioned specification/backup reference, not a deployed frontend or an automatic runtime hook.

## Approved root navigation

Exactly four root panels are approved:

1. `taj` — TAJ
2. `alfa` — ALFA
3. `growth` — GROWTH
4. `smart` — ANALYSIS (تحلیل یکپارچه؛ مرکز تحلیل بین‌ماژولی و فرماندهی)

## Complete module registry

### TAJ (5)
- `taj.products` — محصولات
- `taj.crm` — مشتریان و CRM
- `taj.sales` — فروش و سفارش
- `taj.missions` — مأموریت و ویزیت روزانه
- `taj.reports` — گزارش مدیریتی
- `taj.actions` — اقدامات و پیگیری‌ها

### ALFA (9)
- `alfa.accounts` — سازمان‌ها و پیمانکاران
- `alfa.opportunities` — فرصت‌های قرارداد
- `alfa.requirements` — نیازسنجی و برآورد مصرف
- `alfa.evidence` — سوابق خرید و اسناد تأمین
- `alfa.suppliers` — تأمین‌کنندگان و شبکه تأمین
- `alfa.quotes` — قیمت‌گیری و پیشنهاد تأمین
- `alfa.proposals` — پیشنهادهای تجاری و قراردادها
- `alfa.followups` — مذاکرات و پیگیری‌ها
- `alfa.analytics` — تحلیل و اولویت‌بندی

### GROWTH (6)
- `growth.health` — سلامت و انرژی روزانه
- `growth.fitness` — ورزش و آمادگی جسمانی
- `growth.routine` — برنامه روزانه و نظم شخصی
- `growth.finance` — امور مالی و پس‌انداز
- `growth.learning` — یادگیری و توسعه مهارت
- `growth.habits` — عادت‌ها و پیگیری پیشرفت

Total in the newer registry snapshot: 4 root panels + 25 child modules = 29 navigation entries.

### ANALYSIS (1)
- `smart` — تحلیل یکپارچه، KPI بین‌ماژولی، ریسک‌ها، فرصت‌ها، اولویت‌بندی و مأموریت بعدی؛ فقط خواندنی و مستند به ردیف‌های منبع.

`alfa.analytics` remains the ALFA business-analysis child module; it is not the cross-module ANALYSIS root.

## Interaction rules

- All 24 workflows use `navigation_mode=in_place`.
- Root-to-module navigation and one-level back navigation are local UI state transitions.
- Root/module shortcut clicks use `GenUI.issueNewTurn` with a canonical module command; users do not need to type navigation messages. Local view changes may remain in-message where supported.
- Drafts are not persisted until the final confirmation step.
- History is read-only by default.
- 18 workflows use `write_policy=confirm`; 6 workflows are read-only.
- Delete operations remain disabled.
- Existing module keys, workflow definitions, business records, and other projects must be preserved.

## Startup / bootstrap contract (required on every dashboard-open request)

The dashboard must not render a data-dependent operational view until a fresh bootstrap read has completed.

1. Read all enabled rows from `dashboard_modules`, ordered by `sort_order`; validate exactly four root keys (`taj`, `alfa`, `growth`, `smart`) and the expected 25 child module keys.
2. Read all enabled rows from `dashboard_workflows`; require one workflow for every enabled module, validate `module_key`, `navigation_mode`, `write_policy`, `entry_stage`, `stages`, and `source_tables`.
3. Resolve the selected root panel and its enabled children from the database registry; do not reconstruct a stale hard-coded navigation list when the live registry is available.
4. On module entry, read only the module's declared `source_tables` through the authenticated user-scoped client. RLS must remain in force. Never use service-role access to return customer/business rows to the UI.
5. For the TAJ CRM module, load `cafes`, `customer_contacts`, `customer_followups`, `visit_reports`, and `territories`; apply user-selected area/customer filters to those live results.
6. Return a bootstrap receipt containing timestamp, module-registry count, workflow count, selected module, per-table result counts, and validation errors/warnings.
7. If registry validation fails, show a safe diagnostic state; do not silently fall back to fabricated data or overwrite records.
8. Do not restore ZIP snapshots during ordinary dashboard opening. Supabase is the live source of truth. ZIP restore is a separate recovery workflow requiring archive checksum/manifest validation, a restore preview, and explicit confirmation.
9. A successful write must be followed by a fresh read of the affected record/table before reporting it as saved.
10. No deletion is permitted through the dashboard.

### Bootstrap API contract

The authenticated backend should expose a bootstrap/read flow that:
- requires a valid user JWT;
- reads the navigation catalog and workflow definitions using a narrowly scoped server-side administrative read only where needed;
- reads business records with the caller's JWT so existing RLS and organization membership checks apply;
- returns only records declared by the selected workflow's `source_tables`;
- never returns secrets, service-role keys, backup tokens, OAuth refresh tokens, or internal setup metadata;
- distinguishes empty tables from inaccessible tables and query failures;
- supports pagination and stable ordering for large datasets.

The current `alfa-dragon-api` v15 has authenticated `modules`, `bootstrap`, `workflow`, `read`, and confirmed `write` actions. Bootstrap validates the four root modules and workflow registry; business rows are read with the caller JWT and existing RLS. Do not claim end-to-end operational access until tested with a real authenticated user session.

## Visual system

- Mood: premium pearl-white executive workspace with restrained cinematic local artwork.
- Base: white `#FFFFFF`; primary text/icons `#111111`.
- Accent lines/surfaces: sky-cyan `#65CFF2` to `#B5E8F7` with silver reflection.
- Premium cards: continuous silver/champagne gradient `#C5CDD5`, `#DED2B9`, `#D8B477`, `#E5D9C2`.
- Mint success accents: `#55D6A4` to `#9BE8C7`; red only for serious warnings/risk.
- Materials: controlled ceramic gloss, brushed silver depth and black borders; avoid a dominant navy/dark canvas.
- Typography: clean, high-contrast Persian RTL.
- Layout: one consistent shell with panel-specific content; root modules and child modules use square/rectangular card grids. Circular/radial module navigation, a central hub with four surrounding circles, and fanning submodule circles are cancelled and must not be reintroduced.

### Panel art direction

- TAJ: photorealistic premium coffee roastery, roasting machine, beans, professional barista, V60 brewing.
- ALFA: photorealistic B2B negotiation, contract documents, supplier dossiers, formal historic executive room.
- GROWTH: photorealistic focused workspace, planning, learning and restrained fitness cues.

## Runtime limitations — do not misrepresent

- ChatGPT DIL can provide local in-message navigation and local view state.
- DIL click callbacks cannot directly invoke arbitrary Supabase, Dropbox, or GitLab backend functions.
- Direct authenticated backend execution still requires an assistant/tool turn or a supported authenticated client that can provide a verified user JWT. The retired MCP endpoints are not an available execution path.
- A single interactive message cannot guarantee a persistent global panel across all future chat messages or conversations.
- On ChatGPT Free, the supported low-cost pattern is a chat-native command launcher: each shortcut click submits a canonical assistant turn, and the assistant reconstructs the requested module view from this versioned specification. This is not a persistent embedded app or direct backend callback.
- This specification is the persistent reference; the rendered chat UI must be reconstructed from it when requested.
- The bootstrap endpoint is implemented in API v15, but ChatGPT does not automatically execute it before every UI render; an authenticated tool/client turn is still required.

## Verified infrastructure state — 2026-12-09

- Supabase project is `ACTIVE_HEALTHY`, PostgreSQL 17.
- Historical infrastructure check dated 2026-12-09: `dashboard_modules` had 24 rows (4 roots + 20 children). The newer 2026-12-24 repository snapshot has 29 enabled entries (4 roots + 25 children); this is a later snapshot, not a fresh live Production query.
- `dashboard_workflows`: 24 rows; all 24 are enabled and use in-place navigation.
- Workflow write policies: 18 confirm / 6 read-only.
- The shared `ui_shell` specification version 1.3.0 is registered on all four root workflows.
- `alfa-dragon-api` v15 is active, requires JWT validation, and implements the unified `bootstrap` action. Registry metadata is read server-side; business rows are queried with the caller JWT and existing RLS.
- Latest live check: `cafes` 5, `customer_contacts` 4, `visit_reports` 10, `daily_missions` 1; `alfa_accounts` and `growth_days` currently 0. These counts do not prove that every historical chat-entered record has been reconciled.
- Backup catalog currently contains 12 archive records and 12 Dropbox external-copy records. The latest logical database snapshot is marked verified and reports 45 tables / 417 rows. The latest operational-events archive reports zero events. Archive manifests indicate that the existing snapshot contains a database snapshot, but does not by itself prove that missing CRM rows exist.
- Storage backup contains 88 document objects in its latest verified archive.
- All 48 public tables inspected in the project have RLS enabled. The Supabase security advisor currently reports 8 RLS-enabled/no-policy findings in private backup/OAuth tables and `public.dashboard_workflows`; these are not to be “fixed” by granting public access.
- Supabase Auth leaked-password protection is disabled; this requires a separate security setting change and is not part of bootstrap implementation.

## Current implementation status and gates

- Persistent navigation registry: implemented in Supabase.
- Per-module workflow registry: implemented in Supabase.
- Persistent ChatGPT-rendered panel: not guaranteed by ordinary DIL.
- Live customer data is present: 5 cafes, 4 contacts and 10 visit reports; reconciliation of all historical chat-entered records remains incomplete.
- Unified bootstrap endpoint: implemented in `alfa-dragon-api` v15; authenticated end-to-end execution with a real user JWT remains pending.
- Authenticated end-to-end bootstrap test: pending a real user session/client that supplies a verified JWT; no token should be pasted into chat.
- No separate website or frontend hosting project is authorized by this specification.
- Do not modify the separate ALFA BUSINESS / ALFA COMPANY / Floot projects.


## Free ChatGPT runtime plan — v1.2.0

### Purpose
Deliver one-click access to every approved panel without requiring the user to type navigation commands, while keeping the ChatGPT conversation as the primary interface and avoiding a separate hosted dashboard.

### Supported interaction model
1. Render exactly four root shortcuts: TAJ, ALFA, GROWTH, ANALYSIS (`smart`).
2. Render the approved child-module shortcuts under the selected root.
3. Each shortcut invokes `GenUI.issueNewTurn` with a stable canonical command such as `Open ALFA DRAGON module: alfa.crm`.
4. The assistant responds by reconstructing the requested module panel in the chat. The user does not need to type a command.
5. A module panel exposes consistent actions: Overview, Records, New draft, History, and Report where relevant. Module-specific fields and stages come from this specification and the workflow registry.
6. A draft remains conversational/temporary until an authenticated backend write path is available and a final write is explicitly confirmed.
7. Never report a record as saved unless a permitted write has succeeded and a fresh read confirms it.

### Standard module panel contract
Every module view should contain:
- Module title and stable module key.
- Current data-connection status (Live / Not connected / Read-only / Error); never infer Live.
- Primary action area and module-specific fields.
- Workflow stages with current stage clearly indicated.
- Temporary draft area, with edit/review before finalization.
- History area, read-only unless a permitted action is explicitly supported.
- A clear diagnostic if required source data cannot be read.

### Module operation templates
- `taj.products`: product catalog, roast/profile details, pack sizes, price list, samples, product status.
- `taj.crm`: customer/cafe directory, contact, area, current supplier, consumption, product line, visit notes, follow-up.
- `taj.sales`: sales opportunity, requested products/quantity, quote, order status, delivery and payment follow-up.
- `taj.missions`: daily route, stops, visit objective, visit outcome, next action, completion status.
- `taj.reports`: date range, visits, qualified leads, follow-ups, sales outcomes, exceptions and summary.
- `alfa.accounts`: organization/contractor profile, relationship owner, contact channels, account status.
- `alfa.opportunities`: opportunity, contracting entity, scope, estimated value, stage, next milestone.
- `alfa.requirements`: requested goods/services, quantities, technical specifications, delivery location and timing.
- `alfa.evidence`: purchase records, tender documents, source, date, verification status and file references.
- `alfa.suppliers`: supplier profile, capability, coverage, lead time, reliability and contact.
- `alfa.quotes`: supplier, item, quantity, unit price, validity, delivery and payment terms.
- `alfa.proposals`: commercial offer, scope, pricing, assumptions, exclusions, validity and approval stage.
- `alfa.followups`: contact log, last discussion, objection, commitment, next contact date and owner.
- `alfa.analytics`: pipeline stage, weighted/unweighted value, bottlenecks, evidence gaps and priority.
- `growth.health`: energy, sleep, hydration, symptoms/notes and daily health check.
- `growth.fitness`: session plan, mobility, strength/cardio, sets/reps/time, effort and recovery.
- `growth.routine`: time blocks, priorities, work schedule, completion and rollover.
- `growth.finance`: income, expenses, liabilities, savings, targets and period summary.
- `growth.learning`: topic, learning objective, material, session, practice and review.
- `growth.habits`: habit, target frequency, daily completion, streak and review.

### Backend and security boundary on the Free path
- ChatGPT Free does not provide the custom MCP connection needed for a persistent, directly embedded Supabase application.
- DIL shortcut callbacks can submit assistant turns; they cannot directly call Supabase, Dropbox or GitLab tools from the client.
- The connected Supabase management tools can inspect project metadata and infrastructure, but privileged SQL must not be used as a substitute for a user-scoped operational data API.
- The existing `alfa-dragon-api` requires JWT validation, but this ChatGPT runtime does not currently provide a verified end-user JWT to invoke its operational read/write actions.
- Therefore the Free path can complete the click-to-open navigation and standardized module panels, but live customer-row reads and durable operational writes remain blocked until a supported user-authenticated tool path exists.
- Do not use a service-role key in client code, do not weaken RLS, do not create public policies to bypass missing auth, and do not move customer data into GitLab as a workaround.
- No security weakening, unauthenticated business-data access, or service-role exposure is allowed. Business reads and writes require a caller JWT and existing RLS.

### Completion criteria for the Free path
- Exactly 4 root panels and 25 child modules are represented in the newer registry snapshot (29 total entries).
- Every root/module shortcut has a canonical click action.
- Every module has a defined operation template.
- The assistant can reconstruct the selected module from the canonical command without requiring typed navigation.
- UI labels distinguish temporary drafts from confirmed persistent records.
- No action falsely claims live data access or persistence.


### ANALYSIS source and access validation — 2026-12-09
- The `smart` workflow declares 38 source objects; all declared names exist in the live public schema.
- Every view referenced by the ANALYSIS source contract has `security_invoker=true`; underlying RLS remains in effect for caller-JWT reads.
- ANALYSIS is read-only. It may summarize only rows returned through the authenticated user-scoped API and must cite the underlying records in each recommendation.
