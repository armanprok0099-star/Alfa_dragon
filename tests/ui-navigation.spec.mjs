import { test, expect } from "@playwright/test";

const moduleRows = [
  ["taj","TAJ",null,1], ["alfa","ALFA",null,2], ["growth","GROWTH",null,3], ["smart","SMART",null,4],
  ["taj.products","محصولات","taj",1], ["taj.crm","مشتریان و CRM","taj",2], ["taj.sales","فروش و سفارش","taj",3], ["taj.missions","مأموریت و ویزیت روزانه","taj",4], ["taj.reports","گزارش مدیریتی","taj",5],
  ["alfa.accounts","سازمان‌ها و پیمانکاران","alfa",1], ["alfa.opportunities","فرصت‌های قرارداد","alfa",2], ["alfa.requirements","نیازسنجی و برآورد مصرف","alfa",3], ["alfa.evidence","سوابق خرید و اسناد تأمین","alfa",4], ["alfa.suppliers","تأمین‌کنندگان و شبکه تأمین","alfa",5], ["alfa.quotes","قیمت‌گیری و پیشنهاد تأمین","alfa",6], ["alfa.proposals","پیشنهادهای تجاری و قراردادها","alfa",7], ["alfa.followups","مذاکرات و پیگیری‌ها","alfa",8], ["alfa.analytics","تحلیل و اولویت‌بندی","alfa",9],
  ["growth.health","سلامت و انرژی روزانه","growth",1], ["growth.fitness","ورزش و آمادگی جسمانی","growth",2], ["growth.routine","برنامه روزانه و نظم شخصی","growth",3], ["growth.finance","امور مالی و پس‌انداز","growth",4], ["growth.learning","یادگیری و توسعه مهارت","growth",5], ["growth.habits","عادت‌ها و پیگیری پیشرفت","growth",6],
  ["smart.overview","نمای کلان مدیریتی","smart",1], ["smart.cross_analysis","تحلیل بین‌ماژولی","smart",2], ["smart.risks","ریسک‌ها و فرصت‌ها","smart",3], ["smart.priorities","مأموریت‌های اولویت‌دار","smart",4]
];
const modules = moduleRows.map(([module_key,title,parent_key,sort_order]) => ({
  module_key,title,parent_key,sort_order,is_enabled:true
}));
const workflows = modules.filter(module => module.parent_key).map(module => ({
  module_key:module.module_key,
  is_enabled:true,
  workflow_version:1,
  write_policy:module.module_key==="alfa.accounts"?"confirm":"read_only",
  source_tables:module.module_key==="alfa.accounts"?["organizations","alfa_accounts"]:[],
  workflow:{
    stages:[
      {id:"history",label:"تاریخچه"},
      {id:"new_visit",label:"گزارش جدید"}
    ],
    specialized_flow:{
      contract_version:"1.0.0",
      purpose:"آزمون گردش‌کار "+module.title,
      execution_sequence:["مشاهده سوابق","آماده‌سازی عملیات"],
      validation_rules:[],
      outputs:[]
    },
    operational_contract:module.module_key==="alfa.accounts"?{entry_table:"alfa_accounts",write_tables:["alfa_accounts"]}:{entry_table:null,write_tables:[]}
  }
}));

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
                if (action === "read") {\n                  const table = options.body?.table;\n                  const rows = table === "organizations" ? [{ id: "test-org", name: "سازمان آزمایشی" }] : [];\n                  return { data: { rows, total_count: rows.length }, error: null };\n                }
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
  await expect(page.locator("#module-title")).toHaveText("مشتریان و CRM");

  const guide = page.locator("details.workspace-category-guide");
  await expect(guide).toBeVisible();
  await guide.locator(":scope > summary").click();
  const flowPanel = guide.locator(":scope > .workspace-category-body > details.workspace-subcategory");
  await flowPanel.locator(":scope > summary").click();
  const stageSection = flowPanel.locator(":scope > .workspace-subcategory-body > .specialized-flow > .workspace-internal-sections > details.workspace-subcategory").filter({
    has: page.locator(".workflow-stage-navigator")
  });
  await expect(stageSection).toHaveCount(1);
  await stageSection.locator(":scope > summary").click();
  await expect(page.locator(".workflow-stage-navigator")).toBeVisible();
  const stages = page.locator(".workflow-stage-chip");
  await expect(stages).toHaveCount(2);
  await stages.nth(1).click();
  await expect(page.locator(".workflow-stage-detail > b")).toHaveText("گزارش جدید");

  await page.locator(".orbit-back").click();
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


test("all 24 enabled submodules open, expand, navigate stages, and return correctly on mobile", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await expect(page.locator("#app-view")).toBeVisible();

  const roots = modules.filter(module => !module.parent_key);
  const childrenByRoot = new Map(roots.map(root => [
    root.module_key,
    modules.filter(module => module.parent_key === root.module_key)
  ]));
  expect(roots).toHaveLength(4);
  expect(modules.filter(module => module.parent_key)).toHaveLength(24);

  for (const root of roots) {
    await page.locator('.dashboard-root-card[data-module-key="' + root.module_key + '"]').click();
    const children = childrenByRoot.get(root.module_key);
    await expect(page.locator(".dashboard-child-card")).toHaveCount(children.length);

    for (const child of children) {
      await page.locator('.dashboard-child-card[data-module-key="' + child.module_key + '"]').click();
      await expect(page.locator("#module-panel")).toBeVisible();
      await expect(page.locator("#module-title")).toHaveText(child.title);

      const guide = page.locator("details.workspace-category-guide");
      await expect(guide).toBeVisible();
      await guide.locator(":scope > summary").click();
      const flowPanel = guide.locator(":scope > .workspace-category-body > details.workspace-subcategory");
      await flowPanel.locator(":scope > summary").click();
      const stageSection = flowPanel.locator(":scope > .workspace-subcategory-body > .specialized-flow > .workspace-internal-sections > details.workspace-subcategory").filter({
        has: page.locator(".workflow-stage-navigator")
      });
      await expect(stageSection).toHaveCount(1);
      await stageSection.locator(":scope > summary").click();
      await expect(page.locator(".workflow-stage-navigator")).toBeVisible();
      const stages = page.locator(".workflow-stage-chip");
      await expect(stages).toHaveCount(2);
      await stages.nth(1).click();
      await expect(page.locator(".workflow-stage-detail > b")).toHaveText("گزارش جدید");

      await stageSection.locator(":scope > summary").click();
      await expect(page.locator(".workflow-stage-navigator")).toBeHidden();
      await stageSection.locator(":scope > summary").click();
      await expect(page.locator(".workflow-stage-navigator")).toBeVisible();
      await guide.locator(":scope > summary").click();
      await expect(page.locator(".workflow-stage-navigator")).toBeHidden();
      await guide.locator(":scope > summary").click();
      await expect(page.locator(".workflow-stage-navigator")).toBeVisible();

      await expectNoHorizontalOverflow(page);
      await page.locator(".orbit-back").click();
      await expect(page.locator('.dashboard-child-card[data-module-key="' + child.module_key + '"]')).toBeVisible();
    }

    await page.locator(".dashboard-level-back").click();
    await expect(page.locator('.dashboard-root-card[data-module-key="' + root.module_key + '"]')).toBeVisible();
  }
});


test("operational form fields use stacked RTL labels and padded controls", async ({ page }) => {
  await installSupabaseMock(page, true);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");
  await page.locator('.dashboard-root-card[data-module-key="alfa"]').click();
  await page.locator('.dashboard-child-card[data-module-key="alfa.accounts"]').click();

  const operations = page.locator("details.workspace-category-operations");
  await expect(operations).toBeVisible();
  await operations.locator(":scope > summary").click();
  const formPanel = operations.locator(":scope > .workspace-category-body > details.workspace-subcategory").filter({
    has: page.locator(".operational-form")
  });
  await expect(formPanel).toHaveCount(1);
  await formPanel.locator(":scope > summary").click();
  const innerFormPanel = formPanel.locator(".workspace-internal-sections > details.workspace-subcategory").filter({
    has: page.locator(".operational-form")
  });
  await expect(innerFormPanel).toHaveCount(1);
  await innerFormPanel.locator(":scope > summary").click();
  const form = formPanel.locator(".operational-form");
  await expect(form).toBeVisible();
  const field = form.locator(".form-field").first();
  const control = field.locator("input,select,textarea").first();
  await expect(field).toBeVisible();
  await expect(control).toBeVisible();

  const layout = await field.evaluate(el => {
    const control = el.querySelector("input,select,textarea");
    const style = getComputedStyle(el);
    const inputStyle = getComputedStyle(control);
    const fieldBox = el.getBoundingClientRect();
    const controlBox = control.getBoundingClientRect();
    return {
      display: style.display,
      direction: style.direction,
      flexDirection: style.flexDirection,
      inputDirection: inputStyle.direction,
      paddingLeft: parseFloat(inputStyle.paddingLeft),
      paddingRight: parseFloat(inputStyle.paddingRight),
      inputInsideField: controlBox.left >= fieldBox.left - 1 && controlBox.right <= fieldBox.right + 1
    };
  });
  expect(layout.display).toBe("flex");
  expect(layout.direction).toBe("rtl");
  expect(layout.flexDirection).toBe("column");
  expect(layout.inputDirection).toBe("rtl");
  expect(layout.paddingLeft).toBeGreaterThanOrEqual(10);
  expect(layout.paddingRight).toBeGreaterThanOrEqual(10);
  expect(layout.inputInsideField).toBe(true);
  await expectNoHorizontalOverflow(page);
});
