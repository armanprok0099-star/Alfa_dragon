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
products_mobile = (PUBLIC / "products-mobile.js").read_text(encoding="utf-8")
for action_label in ("کاتالوگ محصولات", "پرونده محصول", "مشخصات فنی", "تاریخچه قیمت", "ثبت محصول جدید", "ویرایش مشخصات محصول", "تنوع‌ساز محصول", "ثبت نسخه قیمت"):
    assert action_label in products_mobile, f"TAJ Products action is missing: {action_label}"
for foreign_workflow in ("operational_missions", "operation-event-workspace", "module-notification-center", "برنامه‌ریزی مأموریت", "گزارش اجرا و پیگیری"):
    assert foreign_workflow not in products_mobile, f"TAJ Products must not duplicate the separate Missions workflow: {foreign_workflow}"
assert "workspace-action-grid" in app and "single-surface-v2" in app, "Submodules must expose single-surface action-card navigation"
assert "function renderGrowthDomainWorkspace" in app and "function renderSmartInsightsWorkspace" in app, "Growth and SMART specialist workspaces are missing"
assert 'alfa_contracts:{title:"ثبت قرارداد و تعهدات"' in app, "ALFA proposal workflow must expose contract creation"
assert "is_active" in products_mobile and "preview_only" in products_mobile, "Product editing/deactivation and preview-only variant safeguards are missing"
reports_start = app.index("function renderTajReportsWorkspace(")
reports_end = app.find("\nfunction ", reports_start + 1)
reports_renderer = app[reports_start:reports_end if reports_end >= 0 else len(app)]
assert 'const fmt=n=>new Intl.NumberFormat("fa-IR",{maximumFractionDigits:0})' in reports_renderer, "TAJ reports renderer must define its local fa-IR number formatter"
specialized_renderer_start = app.index("function renderSpecializedFlow(")
specialized_renderer_end = app.find("\nfunction ", specialized_renderer_start + 1)
specialized_renderer = app[specialized_renderer_start:specialized_renderer_end if specialized_renderer_end >= 0 else len(app)]
assert 'content.querySelectorAll(".specialized-flow").forEach(node => node.remove())' in specialized_renderer, "Specialized workflow rendering must replace prior panels instead of duplicating them"
edge_api = (ROOT / "supabase" / "functions" / "alfa-dragon-api" / "index.ts").read_text(encoding="utf-8")
assert "Authorization: `Bearer ${token}`" in app, "Frontend must explicitly send the active user JWT"
assert "apikey: SUPABASE_PUBLISHABLE_KEY" in app, "Frontend must explicitly send the publishable API key"
assert 'email:"alfazeus161@gmail.com"' in app, "Dedicated-password login must use the confirmed project owner account"
assert "armanprok0099@gmail.com" not in app, "Legacy owner email must not remain in the frontend"
assert "await userDb.auth.getUser()" in edge_api, "Edge Function must validate the user session"
assert 'userDb.rpc("alfa_dragon_commit_crm_visit"' in edge_api, "CRM writes must use the user-scoped client"
assert 'userDb.rpc("alfa_dragon_server_time")' in edge_api, "CRM report date must use the authenticated database clock"
assert "visit_date" in app and "crm-profile-link-toggle" in app, "CRM must support authoritative visit dates and optional profile linkage"
daily_lock_start = app.index('const dailyStatus = await api({')
daily_lock_end = app.index('});', daily_lock_start)
daily_lock_query = app[daily_lock_start:daily_lock_end]
assert 'organization_id:orgId' in daily_lock_query, "Daily CRM finalization lock must be scoped to the active organization"
assert 'actor_id:userId' not in daily_lock_query, "Daily CRM finalization lock must not be scoped to the current actor"
assert 'filters:{entity_table:"taj_crm_daily_forms",event_type:"taj_crm_daily_form_finalized",organization_id:orgId}' in daily_lock_query
crm_identity_start = app.index('let pendingIdentityMatchRow=null')
crm_identity_end = app.index('section.append(customerActionBar,customerListDialog,customerRegisterDialog,profileChooserDialog,identityMatchDialog)', crm_identity_start)
crm_identity_flow = app[crm_identity_start:crm_identity_end]
assert 'آیا منظورتان این کافه است؟' in crm_identity_flow
assert 'تأیید؛ همین کافه است' in crm_identity_flow
assert 'عدم تأیید؛ کافه جدید است' in crm_identity_flow
assert 'pendingIdentityMatchRow.selectExistingCafe(cafe)' in crm_identity_flow
assert 'pendingIdentityMatchRow.setNew({preserveIdentity:true})' in crm_identity_flow
assert 'row.identityNeedsDecision=true' in crm_identity_flow
assert '["نام کافه",cafe.name]' in crm_identity_flow
assert '["شناسه مشتری",cafe.cafe_code||cafe.id]' in crm_identity_flow
assert '["نام مدیر",manager?.full_name||"ثبت نشده"]' in crm_identity_flow
assert '["آدرس",cafe.address||"ثبت نشده"]' in crm_identity_flow
assert '["شماره‌های تماس",allPhones.length?' in crm_identity_flow
assert '["لاین مصرفی",cafe.needs_summary||"ثبت نشده"]' in crm_identity_flow
assert 'const unresolvedIdentity = active.filter(r=>r.identityNeedsDecision||r.knownWithoutProfile||(!r.cafe&&!r.linkProfile.checked))' in app
assert 'هویت کافه در ردیف‌های' in app
assert 'const storedNumbers=[...new Set([c.phone,...storedContacts.map(item=>item.phone)].filter(Boolean))]' in app
assert 'storedNumbers.find(number=>number!==phone.value)' in app
assert 'for (const f of [address,phone,consumption,supplier,needs,contactName,contactPhone]) f.readOnly = true' in app
assert 'linkProfile.checked = true' in app
assert 'cafe_id:r.linkProfile.checked ? (r.cafe?.id || null) : null' in app
assert 'create_profile:r.linkProfile.checked && !r.cafe && !r.knownWithoutProfile' in app
assert 'followupDetails:row.followupDetails.value' in app, "CRM follow-up details must be saved in local drafts"
assert 'row.followupDetails.value=saved.followupDetails||""' in app, "CRM follow-up details must be restored from local drafts"
assert 'syncFollowupDetailsVisibility' in app, "CRM follow-up details must become visible when a next-visit date is entered"
assert 'follow_up_at:r.followupDate.value && r.followupRegistered ?' in app, "A mission date must be sent only after the user registers it"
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
assert "img-src 'self' https://lfzpyxfpktkpoemsivyj.supabase.co data: blob:" in headers, "Verified module photographs are blocked by image CSP"
assert "X-Frame-Options: DENY" in headers

print("PWA static integrity checks passed.")

sw = (PUBLIC / "sw.js").read_text(encoding="utf-8")
assert 'const CACHE = "alfa-dragon-shell-v' in sw and 'alfa-dragon-shell-v93-mobile-back-20261225-12' not in sw, "Service worker cache version was not bumped"
cached_artwork = re.findall(r'''["']\./assets/([^"']+)["']''', sw.split("const OPTIONAL_PHOTO_ASSETS =")[0])
for artwork in cached_artwork:
    assert (PUBLIC / "assets" / artwork).is_file(), f"Service worker caches missing artwork: {artwork}"
assert len(cached_artwork) == len(set(cached_artwork)), "Service worker artwork cache contains duplicate paths"
app_artwork = set(re.findall(r'''["']\./assets/([^"']+\.svg)["']''', app))
assert app_artwork.issubset(set(cached_artwork)), "Application references artwork missing from the offline shell"

stylesheet_links = re.findall(r'<link\s+rel="stylesheet"\s+href="([^"]+)"', index.read_text(encoding="utf-8"))
assert "./luminous-refresh.css?v=20261228-taj-operations-fix-13" in stylesheet_links and stylesheet_links[-1].startswith("./quality-overrides.css?"), "Quality overrides must load after the luminous visual system"

quality_css = (PUBLIC / "quality-overrides.css").read_text(encoding="utf-8")
assert quality_css.count("{") == quality_css.count("}"), "Quality override CSS has unbalanced blocks"
for module_key in ("taj", "alfa", "growth", "smart"):
    assert f'.module-orbit-circle.has-photo::before' in quality_css, "Module photos must use dynamic local image styling"
    assert f'#module-panel.has-module-backdrop::before' in quality_css and "var(--module-backdrop-image,none)" in quality_css, "Module panel must use its local photo variable"
assert "var(--orbit-photo-url)" in quality_css, "Orbit cards must load their own module photo"
assert "images.unsplash.com" not in app + quality_css + products_mobile, "Runtime must not reference Unsplash"
photo_keys = ("taj", "alfa", "growth", "smart", "crm", "history", "newvisit", "products", "sales", "missions", "reports", "accounts", "opportunities", "requirements", "evidence", "suppliers", "quotes", "proposals", "followups", "analytics", "health", "fitness", "routine", "finance", "learning", "habits", "overview", "cross_analysis", "risks", "priorities")
photo_paths = {
    "taj": "products.jpg", "alfa": "reports.jpg", "growth": "health.jpg", "smart": "reports.jpg",
    "crm": "reports.jpg", "history": "reports.jpg", "newvisit": "reports.jpg",
    "products": "products.jpg", "sales": "products.jpg", "missions": "reports.jpg", "reports": "reports.jpg",
    "accounts": "reports.jpg", "opportunities": "reports.jpg", "requirements": "reports.jpg", "evidence": "reports.jpg",
    "suppliers": "products.jpg", "quotes": "products.jpg", "proposals": "reports.jpg", "followups": "reports.jpg",
    "analytics": "reports.jpg", "health": "health.jpg", "fitness": "fitness.jpg", "routine": "fitness.jpg",
    "finance": "reports.jpg", "learning": "reports.jpg", "habits": "fitness.jpg", "overview": "reports.jpg",
    "cross_analysis": "reports.jpg", "risks": "reports.jpg", "priorities": "reports.jpg",
}
photo_map_start = app.index("const MODULE_PHOTOS = {")
photo_map_end = app.index("\n};", photo_map_start)
photo_map = app[photo_map_start:photo_map_end]
for key in photo_keys:
    filename = photo_paths.get(key, f"{key}.webp")
    assert f'./assets/photos/{filename}' in photo_map, f"Local photo slot is missing: {key}"
assert "const MODULE_ART" in app and "img.dataset.fallback" in app, "Inline local SVG fallback artwork must remain available"
assert "https://" not in photo_map, "Remote module image URLs are not allowed"
photo_dir = PUBLIC / "assets" / "photos"
if photo_dir.exists():
    for key in photo_keys:
        filename = photo_paths.get(key, f"{key}.webp")
        photo_path = photo_dir / filename
        if photo_path.exists():
            photo_bytes = photo_path.read_bytes()
            valid_webp = filename.endswith(".webp") and len(photo_bytes) >= 64 and photo_bytes[:4] == b"RIFF" and photo_bytes[8:12] == b"WEBP"
            valid_jpeg = filename.endswith(".jpg") and len(photo_bytes) >= 64 and photo_bytes[:3] == b"\xff\xd8\xff"
            assert valid_webp or valid_jpeg, f"Invalid local photo: {photo_path.name}"
sw_photo_paths = sorted({f'./assets/photos/{photo_paths.get(key, f"{key}.webp")}' for key in photo_keys})
for path in sw_photo_paths:
    assert f'"{path}"' in sw, f"Service worker optional-photo cache is missing: {path}"
assert "taj-product-coffee-beans.jpg" not in products_mobile + sw, "Legacy downloaded coffee image must be removed"
assert '"./assets/products.svg"' in products_mobile, "Product cards must use local SVG fallback artwork"

for asset in (
    "./styles.css?v=20261228-taj-operations-fix-13",
    "./products-mobile.css?v=20261228-taj-operations-fix-13",
    "./visual-system.css?v=20261228-taj-operations-fix-13",
    "./design-system.css?v=20261228-taj-operations-fix-13",
    "./professional-layout.css?v=20261228-taj-operations-fix-13",
    "./luminous-refresh.css?v=20261228-taj-operations-fix-13",
    "./quality-overrides.css?v=20261230-customer-hit-test-1",
    "./visual-customization.js?v=20261229-visual-2",
    "./app.js?v=20261229-final-2",
    "./products-mobile.js?v=20261229-products-1",
):
    assert asset in sw, f"Service worker offline shell is missing: {asset}"
assert 'fetch(request, { cache: "no-store" })' in sw, "Service worker must prefer network updates"
assert "PRODUCTION_AUTH_REDIRECT" in app, "Canonical auth redirect fallback is missing"
assert 'const AUTH_REDIRECT_ORIGINS = new Set([' in app, "Auth callback origin allowlist is missing"
assert 'emailRedirectTo: resolveAuthRedirectUrl()' in app, "Magic links must return to the validated current deployment origin"
assert "return PRODUCTION_AUTH_REDIRECT;" in app, "Unknown origins must fall back to the canonical production URL"
assert "resetPasswordForEmail" in app, "Supabase password recovery request is missing"
assert 'event==="PASSWORD_RECOVERY"' in app, "Password recovery callback is missing"
assert "updateUser({password})" in app, "Password update handler is missing"
assert 'id="forgot-owner-password"' in index.read_text(encoding="utf-8"), "Password recovery entry point is missing"
assert 'id="password-recovery-form"' in index.read_text(encoding="utf-8"), "Password recovery form is missing"
assert 'const CACHE = "alfa-dragon-shell-v' in sw and 'alfa-dragon-shell-v93-mobile-back-20261225-12' not in sw, "PWA cache version was not bumped for password recovery"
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
assert all(
    f'"./assets/photos/{filename}"' in app_module_art
    for filename in (photo_paths.get(key, f"{key}.webp") for key in photo_keys)
), "Every module must have a repository-local photo slot"
assert 'default:"./assets/default.svg"' in app_module_art and "img.onerror=" in app, "Local SVG fallback artwork must remain available"

design_system = (PUBLIC / "design-system.css").read_text(encoding="utf-8")
assert design_system.count("{") == design_system.count("}"), "Design system CSS has unbalanced blocks"
professional_layout = (PUBLIC / "professional-layout.css").read_text(encoding="utf-8")
assert professional_layout.count("{") == professional_layout.count("}"), "Professional layout CSS has unbalanced blocks"
for token in ("--ad-ink:", "--ad-cyan:", "--ad-radius-md:", "--ad-shadow-md:", "prefers-reduced-motion"):
    assert token in design_system, f"Unified design system is missing required token or behavior: {token}"
assert "./design-system.css?v=20261228-taj-operations-fix-13" in index.read_text(encoding="utf-8"), "Design system stylesheet is not loaded by the app shell"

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
    matches = [
        line.split(":", 1)[1].split(";", 1)[0].strip()
        for line in design_system.splitlines()
        if line.strip().startswith(name + ":")
    ]
    if not matches:
        raise AssertionError(f"Missing design token: {name}")
    return matches[-1]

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


assert 'const CACHE = "alfa-dragon-shell-v' in sw and 'alfa-dragon-shell-v93-mobile-back-20261225-12' not in sw, "Service worker cache version was not bumped after removing local AI"
for source in (app, index.read_text(encoding="utf-8"), sw, headers):
    assert "./ai/" not in source, "Local AI asset reference remains in the PWA"
    assert "Qwen2.5-0.5B-Instruct" not in source, "Local Qwen model reference remains in the PWA"
assert not (PUBLIC / "ai").exists(), "Local AI runtime directory must be removed"
assert "wasm-unsafe-eval" not in headers and "huggingface.co" not in headers, "Model-specific CSP permissions must be removed"


# Ultra-silver visual regression guards: release token, contrast and mobile interaction sizing.
assert "20261228-taj-operations-fix-13" in (PUBLIC / "index.html").read_text(encoding="utf-8")
assert 'const CACHE = "alfa-dragon-shell-v' in sw and 'alfa-dragon-shell-v93-mobile-back-20261225-12' not in sw, "Service worker cache version check failed"
assert "prefers-reduced-motion:reduce" in (PUBLIC / "design-system.css").read_text(encoding="utf-8")
assert "min-height:44px" in (PUBLIC / "design-system.css").read_text(encoding="utf-8")
assert "مدل محلی درخواست فارسی" not in (PUBLIC / "index.html").read_text(encoding="utf-8")


# Audit every shipped stylesheet for remote background dependencies and verify local artwork.
for stylesheet in ("styles.css", "visual-system.css", "design-system.css", "products-mobile.css", "professional-layout.css", "luminous-refresh.css"):
    css_text = (PUBLIC / stylesheet).read_text(encoding="utf-8")
    assert not re.search(r'''url\(\s*["']?https?://''', css_text, re.IGNORECASE), f"Remote image/background URL remains in {stylesheet}"
for artwork in ("login-future.svg", "default.svg", "taj.svg", "alfa.svg", "growth.svg", "smart.svg"):
    assert (PUBLIC / "assets" / artwork).is_file(), f"Bundled artwork is missing: {artwork}"


# Final light-surface regression guards for formerly dark workspace regions.
design_system = (PUBLIC / "design-system.css").read_text(encoding="utf-8")
for selector in (
    "#module-panel.module-panel.has-module-backdrop",
    "#module-panel :where(.crm-workspace",
    ".learning-hero,.learning-stat-card",
    "#module-panel .learning-orb.learning-progress-orb:before",
    "#module-panel :where(.crm-history-item",
):
    assert selector in design_system, f"Missing pearl-silver visual override: {selector}"
assert "color-scheme:light!important" in design_system
assert "background:linear-gradient(145deg,rgba(255,255,255,.99)" in design_system


assert ".dashboard-grid-heading h2{color:#17232c!important}" in design_system
assert ".dashboard-quick-card" in design_system and "dashboard-quick-card>small{color:#53636d!important}" in design_system


# Back navigation must restore the correct parent workspace, never leave an empty dashboard shell.
index_html = index.read_text(encoding="utf-8")
assert 'id="back-home" class="ghost" type="button">بازگشت یک مرحله</button>' in index_html
assert "function navigateBackOneLevel(" in app
assert '$("back-home").addEventListener("click", () => navigateBackOneLevel());' in app
assert 'backButton.addEventListener("click", () => navigateBackOneLevel(module.module_key));' in app
assert 'if(!children.length){openModule(module).catch(error=>showMessage(' in app


# Consolidated branch: navigation persistence and cache-busted TAJ target shortcut.
assert "if(!restoreNavigationState()) renderRoots();" in app, "Last authenticated workspace must restore after dashboard bootstrap"
assert "function openTajTargetWorkspace()" in app and "dashboard-target-create" in app, "Home target creation shortcut is missing"
assert "state.accessProfile===\"taj_operator\"" in app, "TAJ operators must not receive manager target controls"
assert "20261228-taj-operations-fix-13" in index.read_text(encoding="utf-8"), "App shell cache-bust version was not updated"
assert 'const CACHE = "alfa-dragon-shell-v-final-20261230-1"' in sw, "Service worker cache was not invalidated for the customer interaction and consolidated build"
