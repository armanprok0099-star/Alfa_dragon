import { test, expect } from "@playwright/test";

const png = Buffer.from(
  "iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAYAAACp8Z5+AAAAEklEQVR4nGOo2HLnPzJmIF0AAGGWMHGCSiYmAAAAAElFTkSuQmCC",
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
      <article class="taj-products-card" data-product-id="qa-product" data-product-name="قهوه تست" data-product-sku="QA-01">
        <button class="taj-products-card-open"><span class="taj-products-card-image"><img class="taj-products-card-photo" src="/assets/products.svg"></span><strong>قهوه تست</strong></button>
        <div class="taj-products-card-actions"></div>
      </article>
      <form class="operational-workspace" data-entry-table="products">
        <input name="name" value="قهوه جدید">
        <input name="sku" value="NEW-01">
      </form>
      <div id="global-message" role="status"></div>
    </main>
  `);
  await page.addStyleTag({ url: "http://127.0.0.1:4173/visual-customization.css" });
  await page.addScriptTag({ url: "http://127.0.0.1:4173/visual-customization.js" });
  await expect(page.locator(".ad-global-typography")).toBeVisible();
  await expect(page.locator(".dashboard-module-card .ad-visual-quick-control")).toBeVisible();
  await expect(page.locator(".ad-visual-profile-control")).toBeVisible();
  await expect(page.locator(".module-card .ad-visual-quick-control")).toBeVisible();
  await expect(page.locator(".ad-product-draft-image")).toBeVisible();
}

test("global typography settings persist on this device", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".ad-global-typography").click();
  await expect(page.locator(".ad-visual-editor-modal")).toBeVisible();
  await page.locator('[data-control="font"]').selectOption("estedad");
  await page.locator('[data-control="size"]').fill("18");
  await page.locator('[data-control="color"]').evaluate(el => { el.value = "#123456"; el.dispatchEvent(new Event("input", { bubbles: true })); el.dispatchEvent(new Event("change", { bubbles: true })); });
  await page.getByRole("button", { name: "ذخیره تنظیمات" }).click();
  await expect.poll(() => page.locator("body").evaluate(node => getComputedStyle(node).getPropertyValue("--ad-user-font"))).toContain("Estedad");
  const saved = await page.evaluate(() => new Promise(resolve => {
    const req = indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess = () => {
      const tx = req.result.transaction("visual-assets", "readonly");
      const get = tx.objectStore("visual-assets").get("text:global");
      get.onsuccess = () => resolve(get.result);
    };
  }));
  expect(saved.font).toBe("estedad");
  expect(saved.size).toBe(18);
});

test("module background supports image selection, crop and blur", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".ad-visual-quick-control").first().click();
  const picker = page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]");
  await expect(picker).toBeEnabled();
  await picker.setInputFiles(file("module.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src", /^blob:/);
  await page.locator('[data-control="blur"]').evaluate(el => { el.value = "6"; el.dispatchEvent(new Event("input", { bubbles: true })); });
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
  expect(saved.blur).toBe(6);
  expect(saved.zoom).toBe(130);
});

test("submodule background has its own independent image settings", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".module-card .ad-visual-quick-control").click();
  await expect(page.locator(".ad-visual-editor-modal")).toBeVisible();
  const picker = page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]");
  await expect(picker).toBeEnabled();
  await picker.setInputFiles(file("submodule.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src", /^blob:/);
  await page.locator('[data-control="blur"]').evaluate(el => { el.value = "9"; el.dispatchEvent(new Event("input", { bubbles: true })); });
  await page.getByRole("button", { name: "ذخیره تنظیمات" }).click();
  await expect(page.locator(".ad-visual-editor-modal")).toBeHidden();
  await expect(page.locator(".module-card")).toHaveClass(/ad-has-user-image/);
  const saved = await page.evaluate(() => new Promise(resolve => {
    const req = indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess = () => {
      const get = req.result.transaction("visual-assets", "readonly").objectStore("visual-assets").get("image:submodule:workspace:crm");
      get.onsuccess = () => resolve(get.result);
    };
  }));
  expect(saved.blob).toBeTruthy();
  expect(saved.blur).toBe(9);
});

test("product profile photo and card background are independently editable", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".ad-visual-profile-control").click();
  const profilePicker = page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]");
  await expect(profilePicker).toBeEnabled();
  await profilePicker.setInputFiles(file("profile.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src", /^blob:/);
  await expect(profilePicker).toBeEnabled();
  await page.getByRole("button", { name: "ذخیره تنظیمات" }).click();
  await expect(page.locator(".ad-visual-editor-modal")).toBeHidden();
  await expect(page.locator(".taj-products-card-photo")).toHaveAttribute("src", /^blob:/);

  await page.locator(".ad-visual-background-edit").click();
  await expect(page.locator(".ad-visual-editor-modal")).toBeVisible();
  const backgroundPicker = page.locator(".ad-visual-editor-modal .ad-visual-editor-file input[type=file]");
  await expect(backgroundPicker).toBeEnabled();
  await backgroundPicker.setInputFiles(file("card-bg.png"));
  await expect(page.locator(".ad-visual-editor-preview img")).toHaveAttribute("src", /^blob:/);
  await expect(backgroundPicker).toBeEnabled();
  await page.getByRole("button", { name: "ذخیره تنظیمات" }).click();
  await expect(page.locator(".ad-visual-editor-modal")).toBeHidden();
  await expect(page.locator(".taj-products-card")).toHaveClass(/ad-has-user-image/);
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
  expect(profileAndBackground[0]?.blob).toBeTruthy();
  expect(profileAndBackground[1]?.blob).toBeTruthy();
  expect(profileAndBackground[0].key).not.toBe(profileAndBackground[1].key);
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

test("saved new-product draft image attaches to the matching created product card", async ({ page }) => {
  await mountEditor(page);
  await page.locator(".ad-product-draft-image input[type=file]").setInputFiles(file("created-product.png"));
  await expect(page.locator(".ad-product-draft-preview")).toBeVisible();
  await page.evaluate(() => {
    const card = document.createElement("article");
    card.className = "taj-products-card";
    card.dataset.productId = "created-qa-product";
    card.dataset.productName = "قهوه جدید";
    card.dataset.productSku = "NEW-01";
    const open = document.createElement("button");
    open.className = "taj-products-card-open";
    const frame = document.createElement("span");
    frame.className = "taj-products-card-image";
    const photo = document.createElement("img");
    photo.className = "taj-products-card-photo";
    photo.src = "/assets/products.svg";
    frame.append(photo);
    open.append(frame, document.createElement("strong"));
    const actions = document.createElement("div");
    actions.className = "taj-products-card-actions";
    card.append(open, actions);
    document.querySelector("main").append(card);
  });
  const photo = page.locator('.taj-products-card[data-product-id="created-qa-product"] .taj-products-card-photo');
  await expect(photo).toHaveAttribute("src", /^blob:/);
  const stored = await page.evaluate(() => new Promise(resolve => {
    const req = indexedDB.open("alfa-dragon-visual-customization");
    req.onsuccess = () => {
      const tx = req.result.transaction("visual-assets", "readonly");
      const store = tx.objectStore("visual-assets");
      const attached = store.get("image:product:created-qa-product");
      const draft = store.get("image:product-draft");
      Promise.all([
        new Promise(r => attached.onsuccess = () => r(attached.result)),
        new Promise(r => draft.onsuccess = () => r(draft.result))
      ]).then(([image, remainingDraft]) => resolve({ image, remainingDraft }));
    };
  }));
  expect(stored.image?.blob).toBeTruthy();
  expect(stored.remainingDraft).toBeUndefined();
});
