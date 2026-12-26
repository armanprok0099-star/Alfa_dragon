#!/usr/bin/env python3
"""Validate optional repository-local WebP photos. Never downloads images or accesses a CDN."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PHOTO_DIR = ROOT / "public" / "assets" / "photos"
NAMES = ["taj.webp","alfa.webp","growth.webp","smart.webp","crm.webp","history.webp","newvisit.webp","products.jpg","sales.webp","missions.webp","reports.jpg","accounts.webp","opportunities.webp","requirements.webp","evidence.webp","suppliers.webp","quotes.webp","proposals.webp","followups.webp","analytics.webp","health.jpg","fitness.jpg","routine.webp","finance.webp","learning.webp","habits.webp","overview.webp","cross_analysis.webp","risks.webp","priorities.webp"]

if not PHOTO_DIR.exists():
    print("No user photos uploaded yet; local SVG fallbacks remain active.")
    raise SystemExit(0)

for name in NAMES:
    path = PHOTO_DIR / name
    if not path.exists():
        continue
    data = path.read_bytes()
    is_webp = path.suffix.lower() == ".webp" and len(data) >= 64 and data[:4] == b"RIFF" and data[8:12] == b"WEBP"
    is_jpeg = path.suffix.lower() in (".jpg", ".jpeg") and len(data) >= 64 and data[:3] == b"\xff\xd8\xff"
    if not (is_webp or is_jpeg):
        raise SystemExit(f"Invalid image file: {path}")
    if len(data) > 8 * 1024 * 1024:
        raise SystemExit(f"Photo is larger than 8 MB: {path}")
    print(f"OK {name}: {len(data)} bytes")

unexpected = [p.name for p in PHOTO_DIR.iterdir() if p.is_file() and p.suffix.lower() not in (".webp", ".jpg", ".jpeg", ".md")]
if unexpected:
    raise SystemExit("Unsupported photo files (use WebP or JPEG): " + ", ".join(sorted(unexpected)))
print("Local photo audit complete; no remote image download performed.")
