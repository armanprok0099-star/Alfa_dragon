from pathlib import Path
from html.parser import HTMLParser
import json
import re

ROOT = Path(__file__).resolve().parents[1]
PUBLIC = ROOT / "public"

class AssetParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.assets = []
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "script" and attrs.get("src"):
            self.assets.append(attrs["src"])
        if tag == "link" and attrs.get("href"):
            self.assets.append(attrs["href"])

index = PUBLIC / "index.html"
assert index.is_file(), "public/index.html is missing"
parser = AssetParser()
parser.feed(index.read_text(encoding="utf-8"))
for asset in parser.assets:
    if asset.startswith("/") and not (PUBLIC / asset.lstrip("/")).is_file():
        raise SystemExit(f"Missing PWA asset: {asset}")

manifest = json.loads((PUBLIC / "manifest.webmanifest").read_text(encoding="utf-8"))
assert manifest.get("name") == "ALFA DRAGON"
assert manifest.get("display") == "standalone"
assert manifest.get("dir") == "rtl"

app = (PUBLIC / "app.js").read_text(encoding="utf-8")
assert "alfa-dragon-api" in app
assert "sb_publishable_" in app
assert "service_role" not in app.lower()
assert "SUPABASE_SERVICE_ROLE_KEY" not in app
assert not re.search(r"eyJ[a-zA-Z0-9_-]{30,}\.[a-zA-Z0-9_-]{20,}\.[a-zA-Z0-9_-]{20,}", app), "JWT-like secret found in frontend"

headers = (PUBLIC / "_headers").read_text(encoding="utf-8")
assert "Content-Security-Policy" in headers
assert "X-Frame-Options: DENY" in headers

print("PWA static integrity checks passed.")
