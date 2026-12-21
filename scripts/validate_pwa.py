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

app = (PUBLIC / "app.js").read_text(encoding="utf-8")
embedded = (PUBLIC / "ai" / "embedded.js").read_text(encoding="utf-8")
worker = (PUBLIC / "ai" / "model-worker.js").read_text(encoding="utf-8")
assert "quick-command-form" in index.read_text(encoding="utf-8")
assert "./ai/embedded.css?v=embedded-ai-20261221-6" in index.read_text(encoding="utf-8")
assert "ai-workspace-launch" not in index.read_text(encoding="utf-8")
assert "function runQuickCommand" in app
assert "alfa-dragon-api" in app
assert 'from "./ai/embedded.js"' in app
assert "mountEmbeddedAssistant(grid" in app
assert "mountEmbeddedAssistant(content" in app
assert 'message.type === "summarized"' in embedded
assert 'type: "summarize"' in embedded
assert "پیش‌نمایش فیلدهای استخراج‌شده" in embedded
assert 'const MODEL_DTYPE_WASM = "q4"' in worker
assert "sb_publishable_" in app
assert "service_role" not in app.lower()
assert "SUPABASE_SERVICE_ROLE_KEY" not in app
assert "OPENAI_API_KEY" not in app
assert "chat-link" not in index.read_text(encoding="utf-8")
assert not re.search(r"eyJ[a-zA-Z0-9_-]{30,}\.[a-zA-Z0-9_-]{20,}\.[a-zA-Z0-9_-]{20,}", app), "JWT-like secret found in frontend"

headers = (PUBLIC / "_headers").read_text(encoding="utf-8")
assert "Content-Security-Policy" in headers
assert "X-Frame-Options: DENY" in headers

print("PWA static integrity checks passed.")

sw = (PUBLIC / "sw.js").read_text(encoding="utf-8")
assert 'alfa-dragon-shell-v54-ai-response' in sw, "Service worker cache version was not bumped"
for asset in (
    "./styles.css?v=alfa-full-release-20261220-1",
    "./products-mobile.css?v=alfa-full-release-20261220-1",
    "./visual-system.css?v=pearl-light-20261221-1",
    "./ai/embedded.css?v=embedded-ai-20261221-6",
    "./app.js?v=embedded-ai-20261221-6",
    "./products-mobile.js?v=alfa-full-release-20261220-1",
):
    assert asset in sw, f"Service worker offline shell is missing: {asset}"
assert '"./ai/embedded.js"' in sw, "Service worker cache is missing embedded AI module"
assert '"./ai/embedded.css"' in sw, "Service worker cache is missing embedded AI styles"
assert 'fetch(request, { cache: "no-store" })' in sw, "Service worker must prefer network updates"
assert "PRODUCTION_AUTH_REDIRECT" in app, "Canonical auth redirect is missing"
assert 'emailRedirectTo: PRODUCTION_AUTH_REDIRECT' in app, "Magic links must return to the canonical production URL"
