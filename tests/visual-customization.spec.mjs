import { test, expect } from "@playwright/test";

const png = Buffer.from('<svg xmlns="http://www.w3.org/2000/svg" width="8" height="8"><rect width="8" height="8" fill="#26a6c8"/></svg>');
const file = name => ({ name, mimeType: "image/svg+xml", buffer: png });

async function mountEditor(page) {
  await page.route("**/app.js*", route => route.abort());
  await page.route("**/products-mobile.js*", route => route.abort());
  await page.route("**/visual-customization.js*", route => route.abort());
  await page.goto("http://127.0.0.1:4173/");
  await page.unroute("**/visual-customization.js*");
  await page.setContent(`
    <header><div class="top-actions"></div></header>
    <main>
      <div class="root-grid">
        <article class="dashboard-module-card" data-module-key="alfa"><h2>ALFA</h2><p>ماژول اصلی</p></article>
      </div>
      <div class="module-content" data-module-key="alfa">
        <article class="module-card" data-submodule-key="crm"><h3>CRM</h3></article>
      </div>
      <section class="taj-products-panel">
        <div class="taj-products-grid">
          <article class="taj-products-card" data-product-id="qa-product" data-product-name="قهوه تست" data-product-sku="QA-01">
            <button class="taj-products-card-open"><span class="taj-products-card-image"><img class="taj-products-card-photo" src="/assets/products.svg"></span><strong>قهوه تست</strong></button>
            <div class="taj-products-card-actions"><button class="taj-products-icon-button" type="button" aria-label="ویرایش محصول">✎</button><button class="taj-products-icon-button taj-products-disable" type="button">⏻</button></div>
          </article>
          <article class="taj-products-card" data-product-id="qa-product-2" data-product-name="قهوه تست دوم" data-product-sku="QA-02">
            <button class="taj-products-card-open"><span class="taj-products-card-image"><img class="taj-products-card-photo" src="/assets/products.svg"></span><strong>قهوه تست دوم</strong></button>
            <div class="taj-products-card-actions"><button class="taj-products-icon-button" type="button" aria-label="ویرایش محصول دوم">✎</button><button class="taj-products-icon-button taj-products-disable" type="button">⏻</button></div>
          </article>
        </div>
      </section>
      <section class="crm-customer-directory">
        <article class="crm-customer-card" data-customer-id="qa-customer">
          <div class="crm-customer-avatar"><span>ک</span><img hidden alt="تصویر مشتری"></div>
          <div class="crm-customer-card-main"><div class="crm-customer-card-title"><strong>کافه تست</strong><span class="crm-customer-status">فعال</span></div><div class="crm-customer-card-meta"><span>مدیر: تست</span><span>تماس: 09120000000</span><span>نیازها: اسپرسو</span><span>آدرس: تهران</span></div></div>
          <div class="crm-customer-card-footer"><button class="crm-customer-edit" type="button">✎</button></div>
        </article>
        <article class="crm-customer-card" data-customer-id="qa-customer-2">
          <div class="crm-customer-avatar"><span>د</span><img hidden alt="تصویر مشتری دوم"></div>
          <div class="crm-customer-card-main"><div class="crm-customer-card-title"><strong>کافه تست دوم</strong><span class="crm-customer-status">فعال</span></div><div class="crm-customer-card-meta"><span>مدیر: تست دوم</span><span>تماس: 09120000001</span><span>نیازها: قهوه</span><span>آدرس: تهران</span></div></div>
          <div class="crm-customer-card-footer"><button class="crm-customer-edit" type="button">✎</button></div>
        </article>
      </section>
      <form class="operational-workspace" data-entry-table="products">
        <input name="name" value="قهوه جدید">
        <input name="sku" value="NEW-01">
      </form>
      <div id="global-message" role="status"></div>
    </main>
  `);
  await page.addStyleTag({ url: "http://127.0.0.1:4173/visual-customization.css" });
  await page.addStyleTag({ url: "http://127.0.0.1:4173/quality-overrides.css" });
  await page.addScriptTag({ url: "http://127.0.0.1:4173/visual-customization.js" });
  await expect(page.locator(".dashboard-module-card .ad-visual-quick-control")).toBeVisible();
  await expect(page.locator(".module-card .ad-visual-quick-control")).toBeVisible();
  await expect(page.locator(".taj-products-panel .ad-card-visual-toolbar")).toBeVisible();
  await expect(page.locator(".crm-customer-directory .ad-card-visual-toolbar")).toBeVisible();
  await expect(page.locator(".ad-card-visual-action").filter({hasText:"شخصی‌سازی متن کارت‌ها"}).first()).toBeVisible();
  await expect(page.locator(".ad-product-draft-image")).toBeVisible();
}

test("catalog typography previews live and applies to selected product cards", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".taj-products-panel .ad-card-visual-action").filter({hasText:"شخصی‌سازی متن کارت‌ها"}).click();
  await expect(page.locator(".ad-visual-editor-modal")).toBeVisible();
  await expect(page.locator(".ad-visual-editor-text-sample")).toBeVisible();
  await expect(page.locator(".ad-visual-target-check")).toHaveCount(2);
  await page.locator('[data-control="font"]').selectOption("estedad");
  await page.locator('[data-control="size"]').fill("18");
  await page.locator('[data-control="color"]').evaluate(el => { el.value = "#123456"; el.dispatchEvent(new Event("input", { bubbles: true })); el.dispatchEvent(new Event("change", { bubbles: true })); });
  await expect(page.locator(".ad-visual-editor-text-sample")).toHaveCSS("font-size","18px");
  await expect(page.locator(".ad-visual-editor-text-sample")).toHaveCSS("color","rgb(18, 52, 86)");
  await page.getByRole("button", { name: "ذخیره تنظیمات" }).click();
  await expect(page.locator(".ad-visual-editor-modal")).toBeHidden();
  expect(await page.locator(".taj-products-card").first().evaluate(node => getComputedStyle(node).getPropertyValue("--ad-user-font"))).toContain("Estedad");
  const saved = await page.evaluate(() => new Promise(resolve => {
    const req = indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess = () => {
      const tx = req.result.transaction("visual-assets", "readonly");
      const a=tx.objectStore("visual-assets").get("text:product:qa-product");
      const b=tx.objectStore("visual-assets").get("text:product:qa-product-2");
      Promise.all([new Promise(r=>a.onsuccess=()=>r(a.result)),new Promise(r=>b.onsuccess=()=>r(b.result))]).then(resolve);
    };
  }));
  expect(saved[0].font).toBe("estedad");expect(saved[0].size).toBe(18);
  expect(saved[1].font).toBe("estedad");expect(saved[1].size).toBe(18);
});

test("module background supports neutral zero and negative fade appearance control", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".ad-visual-quick-control").first().click();
  const picker = page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]");
  await picker.setInputFiles(file("module.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src", /^blob:/, { timeout: 15000 });
  const appearance = page.locator('[data-control="appearance"]');
  await expect(appearance).toHaveAttribute("min", "-100");
  await expect(appearance).toHaveValue("0");
  await appearance.evaluate(el => { el.value = "-30"; el.dispatchEvent(new Event("input", { bubbles: true })); });
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveCSS("opacity", "0.865");
  await page.locator('[data-control="zoom"]').evaluate(el => { el.value = "130"; el.dispatchEvent(new Event("input", { bubbles: true })); });
  await page.getByRole("button", { name: "ذخیره تنظیمات" }).click();
  await expect(page.locator(".dashboard-module-card")).toHaveClass(/ad-has-user-image/);
  const saved = await page.evaluate(() => new Promise(resolve => {
    const req = indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess = () => {
      const get = req.result.transaction("visual-assets", "readonly").objectStore("visual-assets").get("image:module:alfa");
      get.onsuccess = () => resolve(get.result);
    };
  }));
  expect(saved.appearance).toBe(-30);
  expect(saved.blur).toBe(30);
  expect(saved.zoom).toBe(130);
});

test("positive appearance setting increases image clarity and removes shadow styling", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".ad-visual-quick-control").first().click();
  await expect(page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]")).toBeEnabled();
  await page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]").setInputFiles(file("vivid.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src", /^blob:/, { timeout: 15000 });
  const appearance = page.locator('[data-control="appearance"]');
  await appearance.evaluate(el => { el.value = "60"; el.dispatchEvent(new Event("input", { bubbles: true })); });
  const preview = page.locator(".ad-visual-editor-preview img");
  await expect(preview).toHaveCSS("opacity", "1");
  await expect(preview).toHaveCSS("box-shadow", "none");
  await expect(preview).toHaveCSS("filter", /brightness\(/);
  await page.getByRole("button", { name: "ذخیره تنظیمات" }).click();
  await expect(page.locator("#global-message")).toContainText("ذخیره شد");
  const saved = await page.evaluate(() => new Promise(resolve => {
    const req = indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess = () => {
      const get = req.result.transaction("visual-assets", "readonly").objectStore("visual-assets").get("image:module:alfa");
      get.onsuccess = () => resolve(get.result || null);
    };
  }));
  expect(saved).toBeTruthy();
  expect(saved.appearance).toBe(60);
  expect(saved.appearanceAxis).toBe("enhance-positive-v2");
  expect(saved.blur).toBe(0);
});


test("product profile photo and card background are independently editable", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".taj-products-panel .ad-card-visual-action").filter({hasText:"تصویر پروفایل کارت‌ها"}).click();
  await expect(page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]")).toBeEnabled();
  await page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]").setInputFiles(file("profile.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src", /^blob:/, { timeout: 15000 });
  await page.getByRole("button", { name: "ذخیره تنظیمات" }).click();
  await expect(page.locator(".taj-products-card-photo").nth(0)).toHaveAttribute("src", /^blob:/, { timeout: 15000 });
  await expect(page.locator(".taj-products-card-photo").nth(1)).toHaveAttribute("src", /^blob:/, { timeout: 15000 });

  await page.locator(".taj-products-panel .ad-card-visual-action").filter({hasText:"پس‌زمینه کارت‌ها"}).click();
  await expect(page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]")).toBeEnabled();
  await page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]").setInputFiles(file("card-bg.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src", /^blob:/, { timeout: 15000 });
  await page.getByRole("button", { name: "ذخیره تنظیمات" }).click();
  await expect(page.locator(".ad-visual-editor-modal")).toBeHidden();
  const profileAndBackground = await page.evaluate(() => new Promise(resolve => {
    const req = indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess = () => {
      const tx = req.result.transaction("visual-assets", "readonly");
      const store = tx.objectStore("visual-assets");
      const a = store.get("image:product:qa-product");
      const b = store.get("image:product:qa-product:card");
      Promise.all([new Promise(r => a.onsuccess = () => r(a.result)), new Promise(r => b.onsuccess = () => r(b.result))]).then(resolve);
    };
  }));
  expect(profileAndBackground[0].blob).toBeTruthy();
  expect(profileAndBackground[1].blob).toBeTruthy();
  expect(profileAndBackground[0].key).not.toBe(profileAndBackground[1].key);
  const secondBackground=await page.evaluate(()=>new Promise(resolve=>{
    const req=indexedDB.open("alfa-dragon-visual-customization");req.onsuccess=()=>{
      const get=req.result.transaction("visual-assets","readonly").objectStore("visual-assets").get("image:product:qa-product-2:card");
      get.onsuccess=()=>resolve(get.result);
    };
  }));
  expect(secondBackground.blob).toBeTruthy();
});


test("new product form accepts a separate draft profile image", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".ad-product-draft-image input[type=file]").setInputFiles(file("new-product.png"));
  await expect(page.locator(".ad-product-draft-preview")).toBeVisible();
  const draft = await page.evaluate(() => new Promise(resolve => {
    const req = indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess = () => {
      const get = req.result.transaction("visual-assets", "readonly").objectStore("visual-assets").get("image:product-draft");
      get.onsuccess = () => resolve(get.result);
    };
  }));
  expect(draft.sku).toBe("NEW-01");
  expect(draft.productName).toBe("قهوه جدید");
});


test("product card actions are compact and split into consistent image and data groups", async ({ page }) => {
  await mountEditor(page);
  const actions = page.locator(".taj-products-card-actions").first();
  await expect(actions.locator("button")).toHaveCount(1);
  await expect(actions.locator(".taj-products-disable")).toHaveCount(0);
  const pencil=actions.locator("button").first();
  await expect(pencil).toBeVisible();
  await expect(pencil).toHaveAttribute("aria-label",/ویرایش اطلاعات/);
  await expect(pencil).toHaveCSS("visibility","visible");
});

test("customer profile cards match the product catalog card geometry", async ({ page }) => {
  await mountEditor(page);
  const product=page.locator(".taj-products-card").first();
  const customer=page.locator(".crm-customer-card").first();
  await expect(product).toBeVisible();
  await expect(customer).toBeVisible();
  const productStyle=await product.evaluate(node=>({aspect:getComputedStyle(node).aspectRatio,minHeight:getComputedStyle(node).minHeight}));
  const customerStyle=await customer.evaluate(node=>({aspect:getComputedStyle(node).aspectRatio,minHeight:getComputedStyle(node).minHeight}));
  expect(customerStyle.aspect).toBe(productStyle.aspect);
  expect(customerStyle.minHeight).toBe(productStyle.minHeight);
  await expect(customer.locator(".crm-customer-avatar")).toBeVisible();
  await expect(customer.locator(".crm-customer-card-title strong")).toBeVisible();
  await expect(customer.locator(".crm-customer-card-meta span")).toHaveCount(4);
  await expect(customer.locator(".crm-customer-card-footer button")).toHaveCount(1);
});

test("customer profile photo control stores a separate local image", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".crm-customer-directory .ad-card-visual-action").filter({hasText:"تصویر پروفایل مشتریان"}).click();
  await expect(page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]")).toBeEnabled();
  await page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]").setInputFiles(file("customer.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src", /^blob:/, { timeout: 15000 });
  await expect(page.locator(".ad-visual-target-check")).toHaveCount(2);
  await page.getByRole("button", { name: "ذخیره تنظیمات" }).click();
  await expect(page.locator(".crm-customer-avatar img").nth(0)).toHaveAttribute("src", /^blob:/, { timeout: 15000 });
  await expect(page.locator(".crm-customer-avatar img").nth(1)).toHaveAttribute("src", /^blob:/, { timeout: 15000 });
  await page.locator(".crm-customer-directory .ad-card-visual-action").filter({hasText:"پس‌زمینه کارت‌های مشتری"}).click();
  await expect(page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]")).toBeEnabled();
  await page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]").setInputFiles(file("background.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src", /^blob:/, { timeout: 15000 });
  await page.getByRole("button", { name: "ذخیره تنظیمات" }).click();
  await expect(page.locator(".crm-customer-card").nth(0)).toHaveClass(/ad-has-user-image/);
  await expect(page.locator(".crm-customer-card").nth(1)).toHaveClass(/ad-has-user-image/);
});


test("customer card backgrounds remain separate from customer profile photos", async ({ page }) => {
  await mountEditor(page);
  const toolbar=page.locator(".crm-customer-directory .ad-card-visual-toolbar");
  const modal=page.locator(".ad-visual-editor-modal");
  await toolbar.getByRole("button",{name:"پس‌زمینه کارت‌های مشتری"}).click();
  await modal.locator(".ad-visual-editor-file input[type=file]").setInputFiles(file("customer-background.png"));
  await page.getByRole("button",{name:"ذخیره تنظیمات"}).click();
  await expect(modal).toBeHidden();
  await expect(page.locator("#global-message")).toContainText("تنظیمات این بخش روی همین دستگاه ذخیره شد");
  const saved=await page.evaluate(()=>new Promise(resolve=>{
    const req=indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess=()=>{
      const store=req.result.transaction("visual-assets","readonly").objectStore("visual-assets");
      Promise.all([
        "image:customer:qa-customer:card",
        "image:customer:qa-customer-2:card",
        "image:customer:qa-customer",
        "image:customer:qa-customer-2"
      ].map(key=>new Promise(r=>{const q=store.get(key);q.onsuccess=()=>r(q.result||null);}))).then(resolve);
    };
  }));
  expect(saved[0]?.blob).toBeTruthy();
  expect(saved[1]?.blob).toBeTruthy();
  expect(saved[2]).toBeNull();
  expect(saved[3]).toBeNull();
  await expect(page.locator(".crm-customer-card").first()).toHaveClass(/ad-has-user-image/);
});


test("submodule image picker stores and reapplies a device-local image", async ({ page }) => {
  await mountEditor(page);
  const card=page.locator(".module-card[data-submodule-key='crm']");
  await expect(card).toBeVisible();
  const control=card.locator(".ad-visual-quick-control");
  await expect(control).toBeVisible();
  await control.click();
  const picker=page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]");
  await picker.setInputFiles(file("crm-submodule.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src",/^blob:/,{timeout:15000});
  await page.getByRole("button",{name:"ذخیره تنظیمات"}).click();
  await expect(card).toHaveClass(/ad-has-user-image/);
  const saved=await page.evaluate(()=>new Promise(resolve=>{
    const req=indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess=()=>{
      const get=req.result.transaction("visual-assets","readonly").objectStore("visual-assets").get("image:submodule:alfa:crm");
      get.onsuccess=()=>resolve(get.result||null);
      get.onerror=()=>resolve(null);
    };
    req.onerror=()=>resolve(null);
  }));
  expect(saved?.blob).toBeTruthy();
});
