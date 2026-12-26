# ALFA DRAGON local visual assets

All module photos are loaded from this repository. No Unsplash, CDN, or other remote image host is used.

## Upload folder

Upload image files into `public/assets/photos/` on branch `fix/taj-crm-forms-product-cards-visual-audit-2026-12-25`.

Recommended format: WebP, landscape 4:3 or 16:9, ideally 1200 px or wider. JPEG originals are also supported where already mapped. Keep each file reasonably compressed (target 150–350 KB). The application falls back to the existing local SVG artwork until a matching photo is uploaded.

## Exact filenames and module mapping

| Module key | Upload filename | Application path |
|---|---|---|
| `taj` | `taj.webp` | `./assets/photos/taj.webp` |
| `alfa` | `alfa.webp` | `./assets/photos/alfa.webp` |
| `growth` | `growth.webp` | `./assets/photos/growth.webp` |
| `smart` | `smart.webp` | `./assets/photos/smart.webp` |
| `crm` | `crm.webp` | `./assets/photos/crm.webp` |
| `history` | `history.webp` | `./assets/photos/history.webp` |
| `newvisit` | `newvisit.webp` | `./assets/photos/newvisit.webp` |
| `products` | `products.jpg` | `./assets/photos/products.jpg` |
| `sales` | `sales.webp` | `./assets/photos/sales.webp` |
| `missions` | `missions.webp` | `./assets/photos/missions.webp` |
| `reports` | `reports.jpg` | `./assets/photos/reports.jpg` |
| `accounts` | `accounts.webp` | `./assets/photos/accounts.webp` |
| `opportunities` | `opportunities.webp` | `./assets/photos/opportunities.webp` |
| `requirements` | `requirements.webp` | `./assets/photos/requirements.webp` |
| `evidence` | `evidence.webp` | `./assets/photos/evidence.webp` |
| `suppliers` | `suppliers.webp` | `./assets/photos/suppliers.webp` |
| `quotes` | `quotes.webp` | `./assets/photos/quotes.webp` |
| `proposals` | `proposals.webp` | `./assets/photos/proposals.webp` |
| `followups` | `followups.webp` | `./assets/photos/followups.webp` |
| `analytics` | `analytics.webp` | `./assets/photos/analytics.webp` |
| `health` | `health.jpg` | `./assets/photos/health.jpg` |
| `fitness` | `fitness.jpg` | `./assets/photos/fitness.jpg` |
| `routine` | `routine.webp` | `./assets/photos/routine.webp` |
| `finance` | `finance.webp` | `./assets/photos/finance.webp` |
| `learning` | `learning.webp` | `./assets/photos/learning.webp` |
| `habits` | `habits.webp` | `./assets/photos/habits.webp` |
| `overview` | `overview.webp` | `./assets/photos/overview.webp` |
| `cross_analysis` | `cross_analysis.webp` | `./assets/photos/cross_analysis.webp` |
| `risks` | `risks.webp` | `./assets/photos/risks.webp` |
| `priorities` | `priorities.webp` | `./assets/photos/priorities.webp` |

The first four keys are the main dashboard modules. The remaining keys map to their individual submodules. Keep filenames exactly as listed (lowercase; `cross_analysis.webp` includes the underscore).

## Notes

- Do not use external image URLs in module configuration.
- Keep existing SVG files in this folder; they are the offline fallback artwork.
- After uploading, the GitHub Pages build serves the files under `/Alfa_dragon/assets/photos/`.
