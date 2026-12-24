import { test, expect } from "@playwright/test";

const modules = [
  { module_key: "taj", title: "TAJ", parent_key: null, is_enabled: true, sort_order: 1 },
  { module_key: "alfa", title: "ALFA", parent_key: null, is_enabled: true, sort_order: 2 },
  { module_key: "growth", title: "GROWTH", parent_key: null, is_enabled: true, sort_order: 3 },
  { module_key: "smart", title: "SMART", parent_key: null, is_enabled: true, sort_order: 4 },
  { module_key: "taj.crm", title: "CRM", parent_key: "taj", is_enabled: true, sort_order: 1 }
];

const workflows = [{
  module_key: "taj.crm",
  is_enabled: true,
  workflow_version: 1,
  write_policy: "read_only",
  source_tables: [],
  workflow: {
    stages: [
      { id: "history", label: "تاریخچه" },
      { id: "new_visit", label: "گزارش جدید" }
    ],
    specialized_flow: {
      contract_version: "1.0.0",
      purpose: "آزمون گردش‌کار CRM",
      execution_sequence: ["مشاهده سوابق", "آماده‌سازی گزارش جدید"],
      validation_rules: [],
      outputs: []
    },
    operational_contract: { entry_table: null, write_tables: [] }
  }
}];

async function installSupabaseMock(page, authenticated = false) {
  await page.route("https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0/+esm", route =>
    route.fulfill({
      status: 200,
      contentType: "text/javascript",
      headers: { "access-control-allow-origin": "*" },
      body: `
        export function createClient() {
          const session = ${JSON.stringify(authenticated ? {
            user: { id: "test-user", email: "qa@example.invalid", app_metadata: {} },
            access_token: "test-access-token"
          } : null)};
          return {
            auth: {
              getSession: async () => ({ data: { session }, error: null }),
              onAuthStateChange: () => ({ data: { subscription: { unsubscribe() {} } } }),
              signOut: async () => ({ error: null }),
              signInWithOtp: async () => ({ error: null }),
              signInWithPassword: async () => ({ data: { session }, error: null }),
              resetPasswordForEmail: async () => ({ error: null }),
              updateUser: async () => ({ error: null })
            },
            functions: {
              invoke: async (_name, options = {}) => {
                const action = options.body?.action;
                if (action === "bootstrap") {
                  return { data: { modules: ${JSON.stringify(modules)}, workflows: ${JSON.stringify(workflows)}, ready: true, table_checks: [] }, error: null };
                }
                if (action === "device_register") return { data: { registered: false, count: 0 }, error: null };
                if (action === "read") return { data: { rows: [], total_count: 0 }, error: null };
                return { data: {}, error: null };
              }
            },
            from: () => {
              const query = {
                select() { return this; },
                eq() { return this; },
                limit: async () => ({ data: [], error: null })
              };
              return query;
            },
            rpc: async () => ({ data: {}, error: null })
          };
        }
      `
    })
  );
}

async function expectNoHorizontalOverflow(page) {
  const dimensions = await page.evaluate(() => ({
    viewport: document.documentElement.clientWidth,
    document: document.documentElement.scrollWidth,
    body: document.body.scrollWidth
  }));
  expect(dimensions.document, JSON.stringify(dimensions)).toBeLessThanOrEqual(dimensions.viewport + 1);
  expect(dimensions.body, JSON.stringify(dimensions)).toBeLessThanOrEqual(dimensions.viewport + 1);
}

test("signed-out desktop login preserves RTL and contained controls", async ({ page }) => {
  await installSupabaseMock(page, false);
  await page.setViewportSize({ width: 1440, height: 1000 });
  await page.goto("/");
  await expect(page.locator("#login-view")).toBeVisible();
  await expect(page.locator("#login-form")).toBeVisible();
  expect(await page.locator("html").getAttribute("dir")).toBe("rtl");
  const card = await page.locator("#login-form").boundingBox();
  const email = await page.locator("#email").boundingBox();
  const submit = await page.locator('#login-form button[type="submit"]').boundingBox();
  expect(card).not.toBeNull();
  expect(email).not.toBeNull();
  expect(submit).not.toBeNull();
  expect(email.x).toBeGreaterThanOrEqual(card.x);
  expect(email.x + email.width).toBeLessThanOrEqual(card.x + card.width + 1);
  expect(submit.x).toBeGreaterThanOrEqual(card.x);
  expect(submit.x + submit.width).toBeLessThanOrEqual(card.x + card.width + 1);
  await expectNoHorizontalOverflow(page);
});

test("authenticated TAJ navigation opens accordion workflow and returns one level", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 1440, height: 1000 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();
  await page.locator('.dashboard-module-card[data-module-key="taj"]').click();
  await expect(page.locator('.dashboard-child-card[data-module-key="taj.crm"]')).toBeVisible();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  await expect(page.locator("#module-panel")).toBeVisible();
  await expect(page.locator("#module-title")).toHaveText("CRM");

  const guide = page.locator("details.workspace-category-guide");
  await expect(guide).toBeVisible();
  await guide.locator(":scope > summary").click();
  const workflowAccordion = guide.locator("details.workspace-subcategory").filter({
    has: page.locator(".workflow-stage-navigator")
  });
  await workflowAccordion.locator(":scope > summary").click();
  await expect(page.locator(".workflow-stage-navigator")).toBeVisible();
  const stages = page.locator(".workflow-stage-chip");
  await expect(stages).toHaveCount(2);
  await stages.nth(1).click();
  await expect(page.locator(".workflow-stage-detail > b")).toHaveText("گزارش جدید");

  await page.locator("#back-home").click();
  await expect(page.locator("#module-panel")).toBeHidden();
  await expect(page.locator('.dashboard-child-card[data-module-key="taj.crm"]')).toBeVisible();

  await page.locator(".dashboard-level-back").click();
  await expect(page.locator('.dashboard-root-card[data-module-key="taj"]')).toBeVisible();
  await expectNoHorizontalOverflow(page);
});

test("authenticated workspace fits a 390px mobile viewport", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();
  await expect(page.locator('.dashboard-root-card[data-module-key="taj"]')).toBeVisible();
  await expectNoHorizontalOverflow(page);

  await page.locator('.dashboard-root-card[data-module-key="taj"]').click();
  await page.locator('.dashboard-child-card[data-module-key="taj.crm"]').click();
  await expect(page.locator("#module-panel")).toBeVisible();
  await expectNoHorizontalOverflow(page);
});
