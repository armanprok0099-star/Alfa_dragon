# ALFA DRAGON — Native Component Ecosystem Roadmap

- Version: 1.0
- Date: 2027-01-01
- Working branch: `experiment/native-component-ecosystem-20270101`
- Baseline: `feature/native-four-panel-parity-20261229` at the PR #69 merge result
- Design foundation: [ALFA DRAGON — Native Design System](https://www.figma.com/design/Roudg5gf5rVRy3Sy1QOuD2)
- Status: staged plan; no third-party runtime dependency has been added yet.

## 1. Objective

Improve the Android Native app by selecting mature, reusable Android/Kotlin/Jetpack Compose components, interaction patterns, visual references and domain-specific UI building blocks rather than implementing every common control from scratch.

The app remains a native Kotlin + Jetpack Compose application. The web/PWA is a behavioral and workflow reference, not an Android runtime dependency.

## 2. Non-negotiable boundaries

- Work only on this experiment branch until the user separately approves a later integration.
- Do not merge to `main`, publish, create a release APK, or change production.
- Supabase remains the sole Auth/API/Database authority. Keep caller JWT and RLS.
- Do not add a service-role key, fake records, destructive actions, or unapproved production writes.
- No Cloudflare, Firebase, Netlify, Workers, or replacement backend.
- Preserve the four square/rectangular roots: TAJ, ALFA, GROWTH and SMART. No radial/circle navigation.
- Preserve the existing TAJ visual customization as a local module-level treatment; do not silently make orange the global app background.
- Third-party code is not copied into the app until license, dependency compatibility, maintenance, size, performance and API fit are checked.
- No dependency upgrade solely to accommodate a showcase library without a separate compatibility and regression assessment.

## 3. Current native baseline

The current branch is Kotlin 2.0.21, Android Gradle Plugin 8.7.3, Compose BOM 2024.12.01, compile/target SDK 35, min SDK 26 and Java 17. The existing app already uses Material 3, Material Icons Extended, Lifecycle, WorkManager, OkHttp, AndroidSVG and coroutines.

The current implementation contains native login/session handling, the four-root workspace, specialist TAJ/ALFA/GROWTH/SMART screens, CRM forms, mission planning, sales archive, PDF, notifications/deep links, local profile images and appearance/layout customization. Existing implementation must be inspected before replacing any of it.

PR #69 is already merged into the Native development baseline (merge commit `c1502a9204aedc157437f5e655350249057a6983`). It is not a main-branch release.

## 4. Resource catalogue and preliminary screening

| Source | Intended use | License / compatibility screen | Initial decision |
|---|---|---|---|
| [Android Compose Samples](https://github.com/android/compose-samples) | Official reference implementations for navigation, adaptive layouts, lists, forms, state and architecture | Apache-2.0; official Android examples. Each sample still needs version and behavior review. | Primary reference source; adapt patterns, not entire sample apps. |
| [Material 3 Design Kit](https://www.figma.com/community/file/) | Visual reference for buttons, fields, cards, dialogs, app bars and navigation | Figma library is a design reference; Android behavior must use native Compose components. | Reuse as visual reference and compare with existing tokens. |
| [KwikUI](https://github.com/isakaro/kwik-ui-android) | Possible reusable Compose component library | Apache-2.0. Its current catalog uses Kotlin 2.2.21, Compose 1.9.5, AGP 8.12.3 and newer AndroidX versions; this does not match the current project toolchain. | Do not add as a dependency yet; selectively inspect source/API after compatibility testing. |
| [KomoUI](https://github.com/derangga/komoui) | Possible shadcn-inspired Compose component reference | Repository license metadata is NOASSERTION; current project is a newer Kotlin Multiplatform stack. | No code reuse until license is clarified; visual/API study only. |
| [Forma UI](https://github.com/devsnackio/forma-ui) | Candidate finished Material 3 components and chart patterns | Apache-2.0, but current build uses a substantially newer Kotlin/Compose Multiplatform stack. | Reference only; do not import the project or upgrade the app to fit it. |
| [Vico](https://github.com/patrykandpatrick/vico) | Native charts for SMART, ALFA analytics and TAJ sales | Apache-2.0. Current repository uses a newer Kotlin/Compose stack than this app. | Evaluate API and compatible release separately before adding. |

The Figma file is on a Starter plan. The foundation therefore uses one mode per collection; do not attempt to add Light/Dark modes without a plan capability change.

## 5. Component inventory to source and evaluate

### Shared shell and navigation
- App header, one-level back, module cards, module/submodule identity, notification and mission controls.
- Dialog/modal shell, floating window, close affordance, focus return and background scroll lock.
- Loading, empty, error, unauthorized, offline and read-only states.

### Design primitives
- Buttons (primary, secondary, outlined, danger, icon-only, loading and disabled).
- Text fields (single-line, multiline, numeric, phone, search, validation and helper text).
- Cards, badges, chips, dividers, tabs, menus, tooltips and confirmation dialogs.
- Touch feedback, reduced motion, accessibility semantics and RTL.

### Specialist domain components
- CRM customer/profile cards, contact rows, customer status, visit history and daily visit form.
- Mission planner, date selection, calendar and follow-up controls.
- Product catalog, product/profile imagery, price displays and sales invoice rows.
- ALFA account/opportunity/requirement/evidence/supplier/quote/proposal/follow-up forms.
- GROWTH daily routine, habit, learning, health and finance entry panels.
- SMART KPI cards, evidence-linked risk/priority views and cross-module charts.

### Data and reliability components
- Encrypted user-scoped draft autosave and resume.
- Image picker, local image storage, crop/preview and file validation.
- PDF export, notification/deep-link entry, offline/error/retry feedback.
- Reusable confirmation preview and read-after-write state.

## 6. Evaluation scorecard

Every candidate is scored before adoption:

1. Native Compose fit and compatibility with the current toolchain.
2. License clarity and redistribution permissions.
3. Maintenance activity, release quality and issue history.
4. Accessibility, RTL, localization and touch target quality.
5. Visual fit with ALFA DRAGON's approved system.
6. Runtime performance, memory, APK size and startup impact.
7. API flexibility and ease of theming.
8. Test coverage and ease of isolated verification.
9. Security/privacy implications and network requirements.
10. Cost: prefer free, local, offline-capable dependencies.

A candidate must pass license, compatibility and security gates before visual score is considered. A high visual score cannot override a failed hard gate.

## 7. Staged execution

| Stage | Work | Exit evidence |
|---|---|---|
| 0 — Baseline | Inspect current branch, Gradle/toolchain, screens, tests, open PRs and recent work branches. | Baseline SHA, dependency inventory, conflict map. |
| 1 — Resource catalogue | Inspect official samples and shortlisted libraries; record license, compatibility, API and candidate components. | Evidence-backed candidate matrix. |
| 2 — Foundations | Align Figma variables, typography, spacing, shape, elevation and code naming with actual Kotlin theme. | Figma foundation sheet and token audit. |
| 3 — Shared components | Build a small shared Compose component layer for buttons, cards, fields, badges, dialogs and feedback. | Preview/screenshot checks and Compose tests. |
| 4 — Shell | Improve four-root home, module cards, header, back, missions/notifications and one-level navigation. | Native navigation tests; no radial layout. |
| 5 — Domain panels | Upgrade TAJ first, then ALFA, GROWTH and SMART using specialist patterns. | Workflow-by-workflow functional parity. |
| 6 — Reliability | Draft autosave/resume, image/file handling, PDF, offline states, notification and security behavior. | Process-death, offline, role and permission tests. |
| 7 — Acceptance | Run unit, Compose UI, emulator, browser regression and real-device acceptance. | Latest-SHA CI, test logs, artifact signature evidence. |
| 8 — Integration proposal | Prepare duplicate/conflict table and PR against the approved Native branch. | Explicit user review before any merge or release. |

## 8. Branch reconciliation warning

Recent work branches are not clean fast-forwards of the current Native baseline. The visual-customization and daily-form branches each have unique commits and have diverged substantially from the current baseline. Their patches must be reviewed file-by-file and compared against PR #69 before selective cherry-pick or reimplementation. Do not merge those branches wholesale.

The open PR #68 is explicitly a HOLD/Draft release-to-main proposal and is superseded by the Native-only workflow. Do not merge it.

## 9. First implementation target

Start with the shared shell and TAJ CRM component family, because TAJ exercises the widest range of app patterns: profile cards, editable forms, dates/Jalali calendar, visit history, mission handoff, drafts, image customization and read-after-write.

Do not rewrite the 411 KB main activity as one operation. Extract small, testable Compose components behind existing behavior and preserve API contracts.


## 11. Work completed in the first implementation pass

### Figma foundations
- Created [ALFA DRAGON — Native Design System](https://www.figma.com/design/Roudg5gf5rVRy3Sy1QOuD2).
- Added 4 Starter-compatible single-mode collections: Primitives (22), Color (26), Spacing (9), Shape (7): 64 variables total.
- Added 5 text styles: Persian Display/Heading/Body/Label and Latin Code.
- Added 2 effect styles: Card elevation and TAJ glow.
- Added a foundations specimen page with 16 semantic color swatches, 9 spacing samples and 7 shape samples.
- Added a Button component set with 18 variants: Small/Medium × Primary/Secondary/Outline × Default/Pressed/Disabled. The label is an editable component property. Each variant has a minimum 96 px width and 40/48 px height in the Figma specimen.

### Native source foundation
- Added `AlfaDragonTokens.kt`: centralized color, spacing and shape constants, no new dependency.
- Added `AlfaDragonComponents.kt`: reusable primary/outlined buttons, rectangular action card, status pill, section header, text field and confirmation dialog.
- These components are intentionally not wired into existing screens yet. The first integration must be isolated and tested before replacing existing production behavior.

### Current evidence
- Android permissions/consent validation passed on the first experiment CI run.
- Latest experiment CI run is compiling the Native app; final compile, emulator, APK signing and smoke-test results are not yet available.
- Figma Button visual review shows the intended three-column state matrix and distinct Primary/Secondary/Outline treatments.

## 10. CI

The Native build workflow is configured to run on this experiment branch when Android source/config paths change. CI success is evidence for that commit only; it is not proof of real-account RLS, device behavior or release acceptance.

## 12. Second implementation pass — mobile data table and library audit

### Native components added
- `AlfaDragonDataTable.kt`: native Compose data table with intentional horizontal scrolling, fixed readable column widths, alternating rows, safe missing-cell fallback, and configurable empty state.
- `AlfaDragonEmptyState`: reusable empty state for tables, search results and specialist panels.
- `AlfaDragonDataTableTest.kt`: three UI tests covering populated tables, missing cells, empty data and empty headers.

### Third-party library audit
The app currently uses Android Gradle Plugin 8.7.3, Kotlin 2.0.21, Compose BOM 2024.12.01, compileSdk 35 and minSdk 26. Candidate selection must respect this baseline unless an explicit platform-upgrade stage is approved.

| Candidate | License / evidence | Decision |
|---|---|---|
| Vico charts | Apache-2.0; active upstream, 3.2k+ stars at review | Shortlist for analytics after checking the exact release's Kotlin/Compose compatibility and chart accessibility. Do not add a dependency yet. |
| Coil 3 | Apache-2.0; active upstream; current README shows 3.7.0 | Defer until a concrete native remote-image workflow needs it. Existing assets and Android SVG support are already present. |
| Compose Rich Editor | Apache-2.0; current README requires Kotlin 2.4.20 / Compose 1.12.1 | Reject for the current baseline. A platform upgrade solely for rich text is not justified for CRM notes/forms. |
| Compose Table (ryinex) | Apache-2.0; upstream last pushed 2025-05-18 in repository metadata | Do not adopt yet; current native table covers the immediate need with no added dependency. Reassess only if advanced resizing/editing becomes a proven requirement. |
| ComposeDataGrid (MelihcanSrky) | No repository license declared; last pushed 2023-12-05 | Reject: license and maintenance risk. |
| Gregorian calendar libraries | Not a fit for Persian/Jalali CRM dates | Keep the existing JalaliCalendar implementation as the date authority; do not replace it with a Gregorian-first calendar widget. |

No new external runtime dependency was introduced in this pass. This reduces compatibility, APK-size, supply-chain and maintenance risk.

### Validation gate
- Run the Android CI again after the data-table component and tests.
- Require compile, emulator install, instrumentation tests, APK signing and signature verification to pass before integrating the table into any live CRM screen.
