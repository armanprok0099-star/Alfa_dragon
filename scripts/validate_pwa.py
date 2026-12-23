from pathlib import Path
from html.parser import HTMLParser
import json
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
PUBLIC = ROOT / "public"

class AssetParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.assets = []
        self.buttons = []
        self.forms = []
        self.inputs = []
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "button" and attrs.get("id"):
            self.buttons.append(attrs["id"])
        if tag == "form" and attrs.get("id"):
            self.forms.append(attrs["id"])
        if tag in ("input", "select", "textarea") and attrs.get("id"):
            self.inputs.append(attrs["id"])
        if tag == "script" and attrs.get("src"):
            self.assets.append(attrs["src"])
        if tag == "link" and attrs.get("href"):
            self.assets.append(attrs["href"])

index = PUBLIC / "index.html"
assert index.is_file(), "public/index.html is missing"
parser = AssetParser()
parser.feed(index.read_text(encoding="utf-8"))
for asset in parser.assets:
    if asset.startswith(("http://", "https://", "data:")):
        continue
    local_asset = asset.split("?", 1)[0].removeprefix("./").lstrip("/")
    if not (PUBLIC / local_asset).is_file():
        raise SystemExit(f"Missing PWA asset: {asset}")

app = (PUBLIC / "app.js").read_text(encoding="utf-8")
edge_api = (ROOT / "supabase" / "functions" / "alfa-dragon-api" / "index.ts").read_text(encoding="utf-8")
assert "Authorization: `Bearer ${token}`" in app, "Frontend must explicitly send the active user JWT"
assert "apikey: SUPABASE_PUBLISHABLE_KEY" in app, "Frontend must explicitly send the publishable API key"
assert 'email:"alfazeus161@gmail.com"' in app, "Dedicated-password login must use the confirmed project owner account"
assert "armanprok0099@gmail.com" not in app, "Legacy owner email must not remain in the frontend"
assert "await userDb.auth.getUser()" in edge_api, "Edge Function must validate the user session"
assert 'userDb.rpc("alfa_dragon_commit_crm_visit"' in edge_api, "CRM writes must use the user-scoped client"
assert "quick-command-form" in index.read_text(encoding="utf-8")
for control_id in parser.buttons:
    assert f'$("{control_id}").addEventListener(' in app, f"Static button is missing an event handler: {control_id}"
for form_id in parser.forms:
    assert f'$("{form_id}").addEventListener("submit"' in app, f"Static form is missing a submit handler: {form_id}"
for input_id in parser.inputs:
    assert f'$("{input_id}")' in app, f"Static input is not wired to application logic: {input_id}"
assert "function runQuickCommand" in app
assert "alfa-dragon-api" in app
assert "sb_publishable_" in app
assert "service_role" not in app.lower()
assert "SUPABASE_SERVICE_ROLE_KEY" not in app
assert "OPENAI_API_KEY" not in app
assert "chat-link" not in index.read_text(encoding="utf-8")
assert not re.search(r"eyJ[a-zA-Z0-9_-]{30,}\.[a-zA-Z0-9_-]{20,}\.[a-zA-Z0-9_-]{20,}", app), "JWT-like secret found in frontend"

headers = (PUBLIC / "_headers").read_text(encoding="utf-8")
assert "Content-Security-Policy" in headers
assert "X-Frame-Options: DENY" in headers
assert "'wasm-unsafe-eval'" in headers, "CSP must permit the local WASM model runtime"
assert "https://huggingface.co" in headers and "https://cdn-lfs.huggingface.co" in headers, "CSP must permit model weight downloads"
assert "worker-src 'self' blob:" in headers, "CSP must permit local ONNX worker blobs"

print("PWA static integrity checks passed.")

sw = (PUBLIC / "sw.js").read_text(encoding="utf-8")
assert 'alfa-dragon-shell-v57-alfa-dragon-release-20261222-3' in sw, "Service worker cache version was not bumped"
for asset in (
    "./styles.css?v=alfa-dragon-release-20261222-3",
    "./products-mobile.css?v=alfa-dragon-release-20261222-3",
    "./visual-system.css?v=alfa-dragon-release-20261222-3",
    "./design-system.css?v=alfa-dragon-release-20261222-3",
    "./app.js?v=alfa-dragon-release-20261222-3",
    "./ai/embedded.css?v=alfa-dragon-release-20261222-3",
    "./products-mobile.js?v=alfa-dragon-release-20261222-3",
):
    assert asset in sw, f"Service worker offline shell is missing: {asset}"
assert 'fetch(request, { cache: "no-store" })' in sw, "Service worker must prefer network updates"
assert "PRODUCTION_AUTH_REDIRECT" in app, "Canonical auth redirect fallback is missing"
assert 'const AUTH_REDIRECT_ORIGINS = new Set([' in app, "Auth callback origin allowlist is missing"
assert 'emailRedirectTo: resolveAuthRedirectUrl()' in app, "Magic links must return to the validated current deployment origin"
assert "return PRODUCTION_AUTH_REDIRECT;" in app, "Unknown origins must fall back to the canonical production URL"
canonical_origin = "https://armanprok0099-star.github.io"
assert canonical_origin in app, "Canonical GitHub Pages origin must be allowlisted"
for legacy_origin in (
    "https://alfa-dragon.armanprok0099.workers.dev",
    "https://alfa-dragon--dragon-preview-21b83ivn.web.app",
    "https://alfa-dragon.web.app",
    "https://alfa-dragon.firebaseapp.com",
):
    assert legacy_origin not in app, f"Legacy hosting origin must be removed: {legacy_origin}"

api = (ROOT / "supabase" / "functions" / "alfa-dragon-api" / "index.ts").read_text(encoding="utf-8")
assert canonical_origin.removeprefix("https://") in api, "Canonical GitHub Pages host must be allowed by API CORS"
for legacy_host in (
    "alfa-dragon.armanprok0099.workers.dev",
    "alfa-dragon--dragon-preview-21b83ivn.web.app",
    "alfa-dragon.web.app",
    "alfa-dragon.firebaseapp.com",
):
    assert legacy_host not in api, f"Legacy API CORS host must be removed: {legacy_host}"

assert not (ROOT / "firebase.json").exists(), "Firebase Hosting config must be removed"
assert not (ROOT / ".firebaserc").exists(), "Firebase project binding must be removed"
assert not (ROOT / ".github" / "workflows" / "firebase-hosting-preview.yml").exists(), "Firebase preview workflow must be removed"

for asset in ("./assets/taj.svg", "./assets/alfa.svg", "./assets/growth.svg", "./assets/smart.svg", "./assets/crm.svg", "./assets/history.svg", "./assets/newvisit.svg", "./assets/products.svg", "./assets/sales.svg", "./assets/missions.svg", "./assets/reports.svg", "./assets/accounts.svg", "./assets/opportunities.svg", "./assets/requirements.svg", "./assets/evidence.svg", "./assets/suppliers.svg", "./assets/quotes.svg", "./assets/proposals.svg", "./assets/followups.svg", "./assets/analytics.svg", "./assets/health.svg", "./assets/fitness.svg", "./assets/routine.svg", "./assets/finance.svg", "./assets/learning.svg", "./assets/habits.svg", "./assets/overview.svg", "./assets/cross_analysis.svg", "./assets/risks.svg", "./assets/priorities.svg", "./assets/default.svg",):
    assert (PUBLIC / asset.removeprefix("./")).is_file(), f"Missing local module artwork: {asset}"

app_module_art = app[app.index("const MODULE_PHOTOS = {"):app.index("\n};", app.index("const MODULE_PHOTOS = {"))]
assert all(f'"./assets/{key}.svg"' in app_module_art for key in ("taj", "alfa", "growth", "smart", "crm", "history", "newvisit", "products", "sales", "missions", "reports", "accounts", "opportunities", "requirements", "evidence", "suppliers", "quotes", "proposals", "followups", "analytics", "health", "fitness", "routine", "finance", "learning", "habits", "overview", "cross_analysis", "risks", "priorities", "default")), "Every module must use bundled local artwork"
assert "https://" not in app_module_art, "Remote module artwork URL must not be used"

design_system = (PUBLIC / "design-system.css").read_text(encoding="utf-8")
assert design_system.count("{") == design_system.count("}"), "Design system CSS has unbalanced blocks"
for token in ("--ad-ink:", "--ad-cyan:", "--ad-radius-md:", "--ad-shadow-md:", "prefers-reduced-motion"):
    assert token in design_system, f"Unified design system is missing required token or behavior: {token}"
assert "./design-system.css?v=alfa-dragon-release-20261222-3" in index.read_text(encoding="utf-8"), "Design system stylesheet is not loaded by the app shell"

for key in ("taj", "alfa", "growth", "smart", "crm", "history", "newvisit", "products", "sales", "missions", "reports", "accounts", "opportunities", "requirements", "evidence", "suppliers", "quotes", "proposals", "followups", "analytics", "health", "fitness", "routine", "finance", "learning", "habits", "overview", "cross_analysis", "risks", "priorities", "default"):
    asset = PUBLIC / "assets" / f"{key}.svg"
    svg_root = ET.parse(asset).getroot()
    assert svg_root.tag.endswith("svg"), f"Invalid SVG root element: {asset.name}"
    for element in svg_root.iter():
        for value in element.attrib.values():
            assert not value.startswith(("http://", "https://")), f"Remote SVG resource is not allowed: {asset.name}"
    assert f'"./assets/{key}.svg"' in sw, f"Service worker offline shell is missing module artwork: {key}"

login_art = PUBLIC / "assets" / "login-future.svg"
login_root = ET.parse(login_art).getroot()
assert login_root.tag.endswith("svg"), "Login artwork is not a valid SVG"
assert '"./assets/login-future.svg"' in sw, "Service worker offline shell is missing login artwork"
assert 'url("./assets/login-future.svg")' in design_system, "Future login artwork is not wired into the design system"

manifest = json.loads((PUBLIC / "manifest.webmanifest").read_text(encoding="utf-8"))
assert manifest.get("theme_color") == "#f5f8fa", "PWA theme color must match the unified pearl shell"
assert manifest.get("background_color") == "#f5f8fa", "PWA background color must match the unified pearl shell"

for selector in (".alfa-profile-dialog", ".alfa-opportunity-dialog", ".mission-hub-dialog", ".history-edit-panel", ".crm-history-item"):
    assert selector in design_system, f"Unified dialog/CRM styling is missing: {selector}"

for selector in (".learning-stat-card", ".learning-mission-card", ".alfa-opportunity-stage-card", ".alfa-module-record"):
    assert selector in design_system, f"Unified workspace styling is missing: {selector}"

def get_design_token(name):
    for line in design_system.splitlines():
        if line.strip().startswith(name + ":"):
            return line.split(":", 1)[1].split(";", 1)[0].strip()
    raise AssertionError(f"Missing design token: {name}")

def channel_value(value):
    value = int(value, 16) / 255
    return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4

def relative_luminance(color):
    values = [channel_value(color[i:i+2]) for i in (1, 3, 5)]
    return 0.2126 * values[0] + 0.7152 * values[1] + 0.0722 * values[2]

def contrast_ratio(foreground, background):
    first = relative_luminance(foreground)
    second = relative_luminance(background)
    return (max(first, second) + 0.05) / (min(first, second) + 0.05)

assert contrast_ratio(get_design_token("--ad-ink"), "#ffffff") >= 4.5, "Primary text contrast is below WCAG AA"
assert contrast_ratio(get_design_token("--ad-muted"), get_design_token("--ad-surface-soft")) >= 4.5, "Muted text contrast is below WCAG AA"
assert contrast_ratio(get_design_token("--ad-cyan-strong"), get_design_token("--ad-cyan-soft")) >= 4.5, "Accent text contrast is below WCAG AA"
assert contrast_ratio(get_design_token("--ad-mint"), get_design_token("--ad-mint-soft")) >= 4.5, "Success text contrast is below WCAG AA"
assert contrast_ratio(get_design_token("--ad-danger"), get_design_token("--ad-danger-soft")) >= 4.5, "Danger text contrast is below WCAG AA"


ai_embedded = (PUBLIC / "ai" / "embedded.js").read_text(encoding="utf-8")
ai_worker = (PUBLIC / "ai" / "model-worker.js").read_text(encoding="utf-8")
ai_engine = (PUBLIC / "ai" / "engine.js").read_text(encoding="utf-8")
ai_operations = (PUBLIC / "ai" / "operations.js").read_text(encoding="utf-8")
assert 'from "./ai/embedded.js"' in app, "Main dashboard must import the embedded local AI"
assert "mountEmbeddedAssistant(grid" in app, "Dashboard root must mount the local assistant"
assert "mountEmbeddedAssistant(content" in app, "Module workspaces must mount the local assistant"
assert "./ai/embedded.css?v=alfa-dragon-release-20261222-3" in index.read_text(encoding="utf-8")
assert 'alfa-dragon-shell-v57-alfa-dragon-release-20261222-3' in sw
for asset in ("./ai/embedded.js", "./ai/embedded.css", "./ai/model-worker.js", "./ai/operations.js", "./ai/engine.js", "./ai/engine.css", "./ai/index.html"):
    assert f'"{asset}"' in sw, f"Service worker must precache {asset}"
assert "Qwen2.5-0.5B-Instruct" in ai_worker
assert 'const MODEL_DTYPE_WEBGPU = "q4f16"' in ai_worker
assert 'const MODEL_DTYPE_WASM = "q4"' in ai_worker
assert "mountEmbeddedAssistant" in ai_embedded
assert "allowedTables.includes(table)" in ai_embedded
assert "limit: 25" in ai_embedded
assert "workflow.source_tables" in ai_embedded or "source_tables" in ai_embedded
assert "getOperationsForModule" in ai_operations
assert "sb_publishable_" in ai_engine
assert not re.search(r"service_role|SUPABASE_SERVICE_ROLE_KEY|OPENAI_API_KEY", ai_worker + ai_embedded + ai_engine, re.I), "Private credential reference found in AI frontend"
