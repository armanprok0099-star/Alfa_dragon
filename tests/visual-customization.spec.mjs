import { test, expect } from "@playwright/test";

const png = Buffer.from(
  "iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91JpzAAAAFklEQVR4nGO8o6HBwMDAxMDAwMDAAAAO7gEwnDTINgAAAABJRU5ErkJggg==",
  "base64"
);
const file = name => ({ name, mimeType: "image/png", buffer: png });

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
      <div class="module-content">
        <article class="module-card" data-submodule-key="crm"><h3>CRM</h3></article>
      </div>
      <section class="taj-products-panel">
        <div class="taj-products-grid">
          <article class="taj-products-card" data-product-id="qa-product" data-product-name="قهوه تست" data-product-sku="QA-01">
            <button class="taj-products-card-open"><span class="taj-products-card-image"><img class="taj-products-card-photo" src="/assets/products.svg"></span><strong class="taj-products-card-name">قهوه تست</strong></button>
            <div class="taj-products-card-actions"><button class="taj-products-icon-button" type="button">✎</button><button class="taj-products-icon-button taj-products-disable" type="button">⏻</button></div>
          </article>
          <article class="taj-products-card" data-product-id="qa-product-2" data-product-name="قهوه دوم" data-product-sku="QA-02">
            <button class="taj-products-card-open"><span class="taj-products-card-image"><img class="taj-products-card-photo" src="/assets/products.svg"></span><strong class="taj-products-card-name">قهوه دوم</strong></button>
            <div class="taj-products-card-actions"><button class="taj-products-icon-button" type="button">✎</button><button class="taj-products-icon-button taj-products-disable" type="button">⏻</button></div>
          </article>
        </div>
      </section>
      <section class="crm-customer-directory">
        <article class="crm-customer-card" data-customer-id="qa-customer"><div class="crm-customer-avatar">ک<img hidden alt="تصویر مشتری"></div><div class="crm-customer-card-title"><strong>کافه تست</strong></div></article>
        <article class="crm-customer-card" data-customer-id="qa-customer-2"><div class="crm-customer-avatar">د<img hidden alt="تصویر مشتری"></div><div class="crm-customer-card-title"><strong>کافه دوم</strong></div></article>
      </section>
      <form class="operational-workspace" data-entry-table="products">
        <input name="name" value="قهوه جدید">
        <input name="sku" value="NEW-01">
      </form>
      <div id="global-message" role="status"></div>
    </main>
  `);
  await page.addStyleTag({ url: "http://127.0.0.1:4173/visual-customization.css" });
  await page.addScriptTag({ url: "http://127.0.0.1:4173/visual-customization.js" });
  await expect(page.locator(".root-grid .dashboard-module-card .ad-visual-quick-control")).toBeVisible();
  await expect(page.locator(".module-content .module-card .ad-visual-quick-control")).toBeVisible();
  await expect(page.locator(".taj-products-panel > .ad-card-visual-toolbar")).toBeVisible();
  await expect(page.locator(".crm-customer-directory > .ad-card-visual-toolbar")).toBeVisible();
  await expect(page.locator(".ad-product-draft-image")).toBeVisible();
}

test("text customization previews live and applies to all selected product cards", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".taj-products-panel .ad-card-visual-action").filter({hasText:"شخصی‌سازی متن کارت‌ها"}).click();
  const modal=page.locator(".ad-visual-editor-modal");
  await expect(modal).toBeVisible();
  await expect(modal.locator(".ad-visual-editor-targets .ad-visual-target-check")).toHaveCount(2);
  await modal.locator('[data-control="font"]').selectOption("estedad");
  await modal.locator('[data-control="size"]').fill("18");
  await modal.locator('[data-control="color"]').evaluate(el => { el.value="#123456";el.dispatchEvent(new Event("input",{bubbles:true})); });
  await expect(modal.locator(".ad-visual-editor-text-sample")).toHaveCSS("color","rgb(18, 52, 86)");
  await page.getByRole("button",{name:"ذخیره تنظیمات"}).click();
  const saved=await page.evaluate(()=>new Promise(resolve=>{
    const req=indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess=()=>{
      const store=req.result.transaction("visual-assets","readonly").objectStore("visual-assets");
      Promise.all(["text:product:qa-product","text:product:qa-product-2"].map(key=>new Promise(r=>{const q=store.get(key);q.onsuccess=()=>r(q.result);}))).then(resolve);
    };
  }));
  expect(saved[0].font).toBe("estedad");
  expect(saved[1].font).toBe("estedad");
});

test("module background supports neutral zero and negative fade appearance control", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".ad-visual-quick-control").first().click();
  const picker=page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]");
  await picker.setInputFiles(file("module.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src",/^blob:/,{timeout:15000});
  const appearance=page.locator('[data-control="appearance"]');
  await expect(appearance).toHaveAttribute("min","-100");
  await expect(appearance).toHaveValue("0");
  await appearance.evaluate(el=>{el.value="-30";el.dispatchEvent(new Event("input",{bubbles:true}));});
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveCSS("opacity","0.865");
  await page.locator('[data-control="zoom"]').evaluate(el=>{el.value="130";el.dispatchEvent(new Event("input",{bubbles:true}));});
  await page.getByRole("button",{name:"ذخیره تنظیمات"}).click();
  await expect(page.locator(".dashboard-module-card")).toHaveClass(/ad-has-user-image/);
  const saved=await page.evaluate(()=>new Promise(resolve=>{
    const req=indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess=()=>{const q=req.result.transaction("visual-assets","readonly").objectStore("visual-assets").get("image:module:alfa");q.onsuccess=()=>resolve(q.result);};
  }));
  expect(saved.appearance).toBe(-30);
  expect(saved.blur).toBe(30);
  expect(saved.zoom).toBe(130);
});

test("positive appearance setting increases image clarity and removes shadow styling", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".ad-visual-quick-control").first().click();
  await page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]").setInputFiles(file("vivid.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src",/^blob:/,{timeout:15000});
  const appearance=page.locator('[data-control="appearance"]');
  await appearance.evaluate(el=>{el.value="60";el.dispatchEvent(new Event("input",{bubbles:true}));});
  const preview=page.locator(".ad-visual-editor-preview img");
  await expect(preview).toHaveCSS("opacity","1");
  await expect(preview).toHaveCSS("box-shadow","none");
  await expect(preview).toHaveCSS("filter",/brightness\(/);
  await page.getByRole("button",{name:"ذخیره تنظیمات"}).click();
  await expect(page.locator("#global-message")).toContainText("ذخیره شد");
  const saved=await page.evaluate(()=>new Promise(resolve=>{
    const req=indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess=()=>{const q=req.result.transaction("visual-assets","readonly").objectStore("visual-assets").get("image:module:alfa");q.onsuccess=()=>resolve(q.result||null);};
  }));
  expect(saved).toBeTruthy();
  expect(saved.appearance).toBe(60);
  expect(saved.appearanceAxis).toBe("enhance-positive-v2");
  expect(saved.blur).toBe(0);
});

test("bulk product profile and background images remain independently editable", async ({ page }) => {
  await mountEditor(page);
  const toolbar=page.locator(".taj-products-panel .ad-card-visual-toolbar");
  await toolbar.getByRole("button",{name:"تصویر پروفایل کارت‌ها"}).click();
  const modal=page.locator(".ad-visual-editor-modal");
  await expect(modal.locator(".ad-visual-editor-targets .ad-visual-target-check")).toHaveCount(2);
  await modal.locator(".ad-visual-editor-file input[type=file]").setInputFiles(file("profile.png"));
  await expect(modal.locator(".ad-visual-editor-preview img")).toHaveAttribute("src",/^blob:/,{timeout:15000});
  await page.getByRole("button",{name:"ذخیره تنظیمات"}).click();
  await expect(page.locator(".taj-products-card-photo").first()).toHaveAttribute("src",/^blob:/,{timeout:15000});
  await expect(page.locator(".taj-products-card-photo").nth(1)).toHaveAttribute("src",/^blob:/,{timeout:15000});

  await toolbar.getByRole("button",{name:"پس‌زمینه کارت‌ها"}).click();
  await modal.locator(".ad-visual-editor-file input[type=file]").setInputFiles(file("card-bg.png"));
  await page.getByRole("button",{name:"ذخیره تنظیمات"}).click();
  const saved=await page.evaluate(()=>new Promise(resolve=>{
    const req=indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess=()=>{
      const store=req.result.transaction("visual-assets","readonly").objectStore("visual-assets");
      Promise.all(["image:product:qa-product","image:product:qa-product:card"].map(key=>new Promise(r=>{const q=store.get(key);q.onsuccess=()=>r(q.result);}))).then(resolve);
    };
  }));
  expect(saved[0].blob).toBeTruthy();
  expect(saved[1].blob).toBeTruthy();
  expect(saved[0].key).not.toBe(saved[1].key);
});

test("customer profile and background images are applied to all selected customer cards", async ({ page }) => {
  await mountEditor(page);
  const toolbar=page.locator(".crm-customer-directory .ad-card-visual-toolbar");
  await toolbar.getByRole("button",{name:"تصویر پروفایل مشتریان"}).click();
  const modal=page.locator(".ad-visual-editor-modal");
  await modal.locator(".ad-visual-editor-file input[type=file]").setInputFiles(file("customer.png"));
  await page.getByRole("button",{name:"ذخیره تنظیمات"}).click();
  await expect(page.locator(".crm-customer-avatar img").first()).toHaveAttribute("src",/^blob:/,{timeout:15000});
  await expect(page.locator(".crm-customer-avatar img").nth(1)).toHaveAttribute("src",/^blob:/,{timeout:15000});
  await toolbar.getByRole("button",{name:"پس‌زمینه کارت‌های مشتری"}).click();
  await modal.locator(".ad-visual-editor-file input[type=file]").setInputFiles(file("customer-bg.png"));
  await page.getByRole("button",{name:"ذخیره تنظیمات"}).click();
  await expect(page.locator(".crm-customer-card").first()).toHaveClass(/ad-has-user-image/);
  const background=await page.evaluate(()=>new Promise(resolve=>{
    const req=indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess=()=>{const q=req.result.transaction("visual-assets","readonly").objectStore("visual-assets").get("image:customer:qa-customer:card");q.onsuccess=()=>resolve(q.result);};
  }));
  expect(background.blob).toBeTruthy();
});

test("product card keeps only its identity edit pencil while shared visual controls stay in catalog", async ({ page }) => {
  await mountEditor(page);
  const actions=page.locator(".taj-products-card-actions").first();
  await expect(actions.locator("button")).toHaveCount(1);
  await expect(actions.locator("button svg")).toBeVisible();
  await expect(page.locator(".taj-products-panel .ad-card-visual-toolbar .ad-card-visual-action")).toHaveCount(3);
  await expect(page.locator(".crm-customer-directory .ad-card-visual-toolbar .ad-card-visual-action")).toHaveCount(3);
});

test("new product form accepts a separate draft profile image", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".ad-product-draft-image input[type=file]").setInputFiles(file("new-product.png"));
  await expect(page.locator(".ad-product-draft-preview")).toBeVisible();
  const draft=await page.evaluate(()=>new Promise(resolve=>{
    const req=indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess=()=>{const q=req.result.transaction("visual-assets","readonly").objectStore("visual-assets").get("image:product-draft");q.onsuccess=()=>resolve(q.result);};
  }));
  expect(draft.sku).toBe("NEW-01");
  expect(draft.productName).toBe("قهوه جدید");
});
