#!/usr/bin/env python3
"""Download licensed photographic assets into the static site before validation/deploy.

Sources are free-to-use Unsplash photographs. The published site and service worker
use the resulting same-origin files; browsers do not fetch Unsplash at runtime.
"""
from hashlib import sha256
from pathlib import Path
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[1]
ASSET_DIR = ROOT / "public" / "assets"
ASSET_DIR.mkdir(parents=True, exist_ok=True)

ASSETS = {
    # Haberdoedas — cozy coffee shop interior, BOON Specialty Coffee, Unsplash License.
    "taj-cafe-photo.jpg": "https://images.unsplash.com/photo-1752757257738-9a4f136b3f87?fit=crop&w=1600&q=82&fm=jpg",
    # Zoshua Colah — industrial coffee roasting machine, Unsplash License.
    "alfa-roastery-photo.jpg": "https://images.unsplash.com/photo-1741994042737-ff46b01b8d51?fit=crop&w=1600&q=82&fm=jpg",
    # Gorilla ROI Data Connector — laptop with data spreadsheet, Unsplash License.
    "growth-analytics-photo.jpg": "https://images.unsplash.com/photo-1783115259399-3a5a3e0e4592?fit=crop&w=1600&q=82&fm=jpg",
    # Eric Stoynov — blue technology cabinets, Unsplash License.
    "smart-technology-photo.jpg": "https://images.unsplash.com/photo-1775519520494-d12d91797a01?fit=crop&w=1600&q=82&fm=jpg",
    # Ahmet Yüksek — close-up roasted coffee beans, Unsplash License.
    "taj-product-coffee-beans.jpg": "https://images.unsplash.com/photo-1789355147243-f66e36a0356f?fit=crop&w=1200&q=84&fm=jpg",
}

for filename, url in ASSETS.items():
    request = Request(url, headers={"User-Agent": "ALFA-DRAGON-static-asset-builder/1.0"})
    with urlopen(request, timeout=45) as response:
        if response.status != 200:
            raise SystemExit(f"Image download failed for {filename}: HTTP {response.status}")
        content_type = response.headers.get_content_type()
        if content_type not in ("image/jpeg", "image/jpg"):
            raise SystemExit(f"Unexpected image type for {filename}: {content_type}")
        data = response.read(12 * 1024 * 1024 + 1)
    if len(data) < 2048 or len(data) > 12 * 1024 * 1024:
        raise SystemExit(f"Unexpected image size for {filename}: {len(data)} bytes")
    if not data.startswith(b"\xff\xd8\xff"):
        raise SystemExit(f"Downloaded asset is not a valid JPEG: {filename}")
    destination = ASSET_DIR / filename
    destination.write_bytes(data)
    print(f"{filename}: {len(data)} bytes sha256={sha256(data).hexdigest()}")

print(f"Downloaded {len(ASSETS)} local photographic assets.")
