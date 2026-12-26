# ALFA DRAGON local visual assets

All module artwork is loaded from this repository. No Unsplash, CDN, or other remote image host is used. Each module has its own local SVG fallback; the current photographic inventory contains four verified JPEG files.

## Upload folder

Upload image files into `public/assets/photos/` on branch `fix/taj-crm-forms-product-cards-visual-audit-2026-12-25`.

Recommended format: WebP, landscape 4:3 or 16:9, ideally 1200 px or wider. JPEG originals are also supported where already mapped. Keep each file reasonably compressed (target 150–350 KB). The application falls back to the existing local SVG artwork until a matching photo is uploaded.

## Current verified photographic inventory

Only these four files currently exist and pass the local JPEG signature check:

| Image | Current use |
|---|---|
| `products.jpg` | TAJ root, Products, Sales and supplier/quote contexts |
| `reports.jpg` | ALFA, SMART, CRM, reports, accounts, opportunities and document workflows |
| `health.jpg` | GROWTH root and Health |
| `fitness.jpg` | Fitness, Routine and Habits |

The remaining module-specific photo names previously referenced by the application did not exist and caused failed asset requests. They have been removed from runtime mapping and offline photo cache. Do not upload empty placeholder files under those names. Each module continues to have its own bundled SVG artwork. Unique photography for every module/submodule remains a separate visual asset task.


## Notes

- Do not use external image URLs in module configuration.
- Keep existing SVG files in this folder; they are the offline fallback artwork.
- After uploading, the GitHub Pages build serves the files under `/Alfa_dragon/assets/photos/`.
