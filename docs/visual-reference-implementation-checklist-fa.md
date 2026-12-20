# ALFA DRAGON — Visual Reference & Workflow Acceptance Specification

Date: 2026-12-20
Target branch: feature/shared-identity-profile-cards-alfa-accounts

## Source reference
The supplied 3x3 collage is a visual and operational reference, not nine independent source assets. It must not be used as a single page background. Individual panel images are not extracted from the collage.

## Approved product scope
- Four root modules only: TAJ, ALFA, GROWTH, SMART.
- Persian RTL interface, Jalali dates, Asia/Tehran time.
- Desktop web and responsive mobile web are in scope.
- Native Android app packaging and APK delivery are explicitly out of scope for this implementation pass.
- Existing records, fields, workflows, permissions, and histories must be preserved. Add capabilities; do not remove or overwrite existing data.
- No fake/demo records. No destructive actions.
- CRM writes require preview and explicit final confirmation. Unauthenticated users remain read-only.
- Production must not be changed without explicit final approval.

## Reference-to-product mapping
1. Circular futuristic control visual (collage cells 1 and 9): use as restrained identity language for the dashboard/home screen; do not replace the four-module navigation or obscure operational controls.
2. Coffee roastery photograph (cell 2): use only as a contextual TAJ/coffee visual where appropriate. It is not a generic background for unrelated modules.
3. Dark analytics and prediction panel (cell 3): adapt to SMART and analytical summaries; display only metrics backed by live data.
4. Contracts and filterable tables (cell 4): adapt to operational registers, contracts, searchable/filterable lists and status chips.
5. Trend and KPI panels (cell 5): adapt to sales, activity, goals and period comparisons; preserve source definitions and units.
6. Blue executive dashboard (cell 6): adapt to alert center, risk/status overview and multi-dimensional analytics; avoid fabricated heatmaps.
7. Compact operations overview (cell 7): adapt to module landing pages and executive summaries with drill-down to source records.
8. Premium dark metric cards (cell 8): use black/graphite surfaces, silver-to-champagne-gold gradients and restrained mint/neon-green accents.

## UI implementation rules
- Preserve the existing four-module hierarchy and every enabled workflow.
- Use compact horizontal customer/profile cards with initials avatars; expand to full detail panels.
- Keep histories collapsed by default, expandable on demand, with topic/date filters.
- Use drawers, modals and floating panels for detail-heavy workflows to reduce long scrolling.
- Tables, charts and KPI cards must be backed by actual source data and label missing/unavailable data honestly.
- Keep module-specific workflow and navigation; shared card components must not flatten specialized behavior.
- Keep green for success/confirmation and red for serious warnings or risky operations.
- Keep accessibility, touch targets and narrow-screen layout usable.

## Completion gates (web scope)
- [ ] Audit all 28 enabled workflows and their module metadata; map every workflow to the approved visual patterns without losing fields or actions.
- [ ] Audit and correct all 28 external background-image URLs; use local, licensed/approved assets and a suitable fallback. Never use UI screenshots as generic backgrounds.
- [ ] Implement the responsive shared visual system and reusable card, table, KPI, chart, drawer and history patterns.
- [ ] Implement module-specific layouts for TAJ, ALFA, GROWTH and SMART.
- [ ] Preserve authentication, RLS, access-profile gating and owner-only invite behavior.
- [ ] Preserve CRM preview/confirm gate and all existing write safety controls.
- [ ] Verify desktop and mobile layouts, navigation, empty/error/loading states and cache invalidation.
- [ ] Run repository CI and inspect the deployed Preview.
- [ ] Verify data-backed metrics and charts; no fabricated sample values.
- [ ] Record evidence and remaining blockers before requesting production approval.

## Explicitly deferred
- [ ] Native Android app packaging.
- [ ] APK generation/signing/distribution.

## Current evidence
- The source branch app entry point and index shell were inspected.
- The current shell still uses the four root module container and existing module panel.
- The collage has been visually inspected. It is a single composite image; individual source images are not available as separate files from this upload.
- No UI code, database records, workflows, or production deployment were changed by this specification capture.
