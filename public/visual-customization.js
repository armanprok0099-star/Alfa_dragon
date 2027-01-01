(() => {
  "use strict";
  if (window.__alfaVisualEditorInstalled) return;
  window.__alfaVisualEditorInstalled = true;

  const DB_NAME = "alfa-dragon-visual-customization";
  const DB_VERSION = 1;
  const STORE = "visual-assets";
  const FONT_STACKS = {
    vazirmatn: '"Vazirmatn","Segoe UI",Tahoma,sans-serif',
    estedad: '"Estedad","Vazirmatn",Tahoma,sans-serif',
    shabnam: '"Shabnam","Vazirmatn",Tahoma,sans-serif',
    iransans: '"IRANSansX","Vazirmatn",Tahoma,sans-serif',
    noto: '"Noto Sans Arabic","Vazirmatn",Tahoma,sans-serif',
    inter: 'Inter,Arial,sans-serif',
    roboto: 'Roboto,Arial,sans-serif',
    system: 'system-ui,"Segoe UI",Tahoma,sans-serif'
  };
  const $ = (tag, cls, text) => {
    const node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined) node.textContent = text;
    return node;
  };
  const setProductActionIcon = (button, kind) => {
    if (!button) return;
    const ns = "http://www.w3.org/2000/svg";
    const svg = document.createElementNS(ns, "svg");
    svg.setAttribute("viewBox", "0 0 24 24");
    svg.setAttribute("width", "16");
    svg.setAttribute("height", "16");
    svg.setAttribute("aria-hidden", "true");
    svg.setAttribute("focusable", "false");
    svg.setAttribute("fill", "none");
    svg.setAttribute("stroke", "currentColor");
    svg.setAttribute("stroke-width", "2");
    svg.setAttribute("stroke-linecap", "round");
    svg.setAttribute("stroke-linejoin", "round");
    const add = (tag, attrs) => {
      const element = document.createElementNS(ns, tag);
      Object.entries(attrs).forEach(([name, value]) => element.setAttribute(name, String(value)));
      svg.append(element);
    };
    if (kind === "profile") {
      add("rect", { x: 3, y: 3, width: 18, height: 18, rx: 2 });
      add("circle", { cx: 8.5, cy: 8.5, r: 1.5 });
      add("path", { d: "M21 15l-5-5L5 21" });
    } else if (kind === "background") {
      add("rect", { x: 3, y: 3, width: 18, height: 18, rx: 2 });
      add("path", { d: "M3 16l5-5 4 4 3-3 6 6M3 19h18" });
    } else if (kind === "status") {
      add("circle", { cx: 12, cy: 12, r: 9 });
      add("path", { d: "M12 3v18M12 3a9 9 0 0 0 0 18" });
    } else {
      add("path", { d: "M12 20h9" });
      add("path", { d: "M16.5 3.5a2.12 2.12 0 0 1 3 3L8 18l-4 1 1-4Z" });
    }
    button.replaceChildren(svg);
  };
  const slug = value => String(value || "").normalize("NFKC").toLowerCase()
    .replace(/[^\p{L}\p{N}]+/gu, "-").replace(/^-|-$/g, "").slice(0, 90) || "section";
  const dbOpen = () => new Promise((resolve, reject) => {
    const request = indexedDB.open(DB_NAME, DB_VERSION);
    request.onupgradeneeded = () => {
      if (!request.result.objectStoreNames.contains(STORE)) request.result.createObjectStore(STORE, { keyPath: "key" });
    };
    request.onsuccess = () => resolve(request.result);
    request.onerror = () => reject(request.error);
  });
  const dbGet = async key => {
    const db = await dbOpen();
    return new Promise((resolve, reject) => {
      const request = db.transaction(STORE, "readonly").objectStore(STORE).get(key);
      request.onsuccess = () => resolve(request.result || null);
      request.onerror = () => reject(request.error);
    });
  };
  const dbPut = async value => {
    const db = await dbOpen();
    return new Promise((resolve, reject) => {
      const request = db.transaction(STORE, "readwrite").objectStore(STORE).put(value);
      request.onsuccess = () => resolve(true);
      request.onerror = () => reject(request.error);
    });
  };
  const dbDelete = async key => {
    const db = await dbOpen();
    return new Promise((resolve, reject) => {
      const request = db.transaction(STORE, "readwrite").objectStore(STORE).delete(key);
      request.onsuccess = () => resolve(true);
      request.onerror = () => reject(request.error);
    });
  };
  const decodeImage = async blob => {
    try {
      if (typeof createImageBitmap === "function") return await createImageBitmap(blob);
    } catch (_) {}
    const url = URL.createObjectURL(blob);
    try {
      const image = new Image();
      image.src = url;
      if (typeof image.decode === "function") await image.decode();
      else await new Promise((resolve, reject) => {
        image.onload = resolve;
        image.onerror = () => reject(new Error("IMAGE_DECODE_FAILED"));
      });
      return image;
    } finally {
      URL.revokeObjectURL(url);
    }
  };
  const objectUrls = new Map();
  const urlFor = (key, blob) => {
    if (objectUrls.has(key)) URL.revokeObjectURL(objectUrls.get(key));
    const url = URL.createObjectURL(blob);
    objectUrls.set(key, url);
    return url;
  };
  const getTextStyle = async key => (await dbGet("text:" + key)) || (await dbGet("text:global")) || null;
  const applyTextStyle = (node, settings) => {
    if (!node || !settings) return;
    const font=FONT_STACKS[settings.font]||FONT_STACKS.vazirmatn;
    const size=Math.max(11,Math.min(32,Number(settings.size)||15))+"px";
    const color=settings.color||"#202a31";
    const outline=settings.outline||"transparent";
    const outlineWidth=Math.max(0,Math.min(3,Number(settings.outlineWidth)||0))+"px";
    node.style.setProperty("--ad-user-font",font);
    node.style.setProperty("--ad-user-font-size",size);
    node.style.setProperty("--ad-user-text-color",color);
    node.style.setProperty("--ad-user-text-stroke",outline);
    node.style.setProperty("--ad-user-text-stroke-width",outlineWidth);
    node.style.fontFamily=font;node.style.fontSize=size;node.style.color=color;
    node.style.webkitTextStroke=outlineWidth+" "+outline;
    node.dataset.visualTypographyApplied = "true";
  };
  const applySaved = async (node, keyOverride, kindOverride) => {
    const key = keyOverride || node.dataset.visualKey;
    const kind = kindOverride || (node.matches(".taj-products-card") ? "profile" : "background");
    if (!key) return;
    const asset = await dbGet("image:" + key);
    if (asset?.blob) {
      const url = urlFor("image:" + key, asset.blob);
      if (kind === "profile" && node.matches(".taj-products-card,.taj-products-detail-title")) {
        const image = node.querySelector(".taj-products-card-photo,.taj-products-detail-photo");
        if (image) { image.src = url; image.classList.remove("is-fallback-photo"); }
      } else if (kind === "profile" && node.matches(".crm-customer-card")) {
        const image = node.querySelector(".crm-customer-avatar img");
        if (image) { image.src = url; image.hidden = false; image.classList.remove("is-fallback-photo"); }
      } else {
        node.style.setProperty("--ad-user-image", 'url("' + url + '")');
        node.classList.add("ad-has-user-image");
      }
    }
    const textKey=key.endsWith(":card")?key.slice(0,-5):key;
    const text = await getTextStyle(textKey);
    if (text) applyTextStyle(node, text);
  };

  let modal, activeKey = "", activeTarget = null, activeTargets = [], activeKind = "background", sourceImage = null;
  let currentBlob = null;
  const ensureModal = () => {
    if (modal) return modal;
    modal = $("section", "ad-visual-editor-modal");
    modal.hidden = true;
    modal.setAttribute("role", "dialog");
    modal.setAttribute("aria-modal", "true");
    modal.setAttribute("aria-labelledby", "ad-visual-editor-title");
    const panel = $("div", "ad-visual-editor-panel");
    const head = $("header", "ad-visual-editor-head");
    const heading = $("h2", "", "شخصی‌سازی ظاهر");
    heading.id = "ad-visual-editor-title";
    const close = $("button", "ghost", "بستن");
    close.type = "button"; close.addEventListener("click", closeModal);
    head.append(heading, close);
    const note = $("p", "ad-visual-editor-note", "ابتدا کارت‌های مقصد را انتخاب کن؛ پیش‌نمایش تصویر و متن زنده است و تا ذخیره، تغییری اعمال نمی‌شود.");
    const targetList = $("section", "ad-visual-editor-targets");targetList.hidden=true;
    const fileLabel = $("label", "ad-visual-editor-file", "＋ انتخاب تصویر از گالری یا فایل‌ها");
    const file = $("input", ""); file.type = "file"; file.accept = "image/*"; file.setAttribute("aria-label", "انتخاب تصویر");
    fileLabel.append(file);
    const preview = $("div", "ad-visual-editor-preview");
    const previewImage = $("img", ""); previewImage.alt = "پیش‌نمایش تصویر قابل ویرایش";
    preview.append(previewImage);
    const controls = $("div", "ad-visual-editor-controls");
    const makeRange = (name, label, min, max, value, step) => {
      const wrap = $("label", "ad-visual-editor-range");
      const title = $("span", "", label);
      const input = $("input", ""); input.type = "range"; input.min = min; input.max = max; input.value = value; input.step = step || 1; input.dataset.control = name;
      const valueText = $("output", "", String(value));
      input.addEventListener("input", () => { valueText.value = input.value; updatePreview(); });
      wrap.append(title, input, valueText); controls.append(wrap); return input;
    };
    makeRange("appearance", "کم‌رنگی و محوشدگی (−)  ↔  برجستگی و غنا (+)", -100, 100, 0, 1);
    makeRange("zoom", "بزرگ‌نمایی / کادر برش", 100, 220, 100, 1);
    makeRange("x", "جابه‌جایی افقی کادر", 0, 100, 50, 1);
    makeRange("y", "جابه‌جایی عمودی کادر", 0, 100, 50, 1);
    const typography = $("section", "ad-visual-editor-typography");
    typography.append($("h3", "", "تنظیم نوشتار"));
    const font = $("select", ""); font.dataset.control = "font";
    [["vazirmatn","Vazirmatn"],["estedad","Estedad"],["shabnam","Shabnam"],["iransans","IRANSansX"],["noto","Noto Sans Arabic"],["inter","Inter"],["roboto","Roboto"],["system","System UI"]].forEach(([v,l])=>font.add(new Option(l,v)));
    const fontLabel = $("label", "", "فونت"); fontLabel.append(font);
    const size = $("input", ""); size.type = "number"; size.min = 11; size.max = 32; size.value = 15; size.dataset.control = "size";
    const sizeLabel = $("label", "", "اندازه متن"); sizeLabel.append(size);
    const color = $("input", ""); color.type = "color"; color.value = "#202a31"; color.dataset.control = "color";
    const colorLabel = $("label", "", "رنگ متن"); colorLabel.append(color);
    const outline = $("input", ""); outline.type = "color"; outline.value = "#ffffff"; outline.dataset.control = "outline";
    const outlineLabel = $("label", "", "رنگ حاشیه متن"); outlineLabel.append(outline);
    const outlineWidth = $("input", ""); outlineWidth.type = "range"; outlineWidth.min = 0; outlineWidth.max = 3; outlineWidth.step = .25; outlineWidth.value = 0; outlineWidth.dataset.control = "outlineWidth";
    const outlineWidthLabel = $("label", "", "ضخامت حاشیه"); outlineWidthLabel.append(outlineWidth);
    const textSample=$("div","ad-visual-editor-text-sample","کافه نمونه • ۵۰/۵۰ عربیکا و روبوستا");
    typography.append(fontLabel, sizeLabel, colorLabel, outlineLabel, outlineWidthLabel, textSample);
    ["font","size","color","outline","outlineWidth"].forEach(name=>{
      const field=typography.querySelector('[data-control="'+name+'"]');
      field?.addEventListener("input",updatePreview);field?.addEventListener("change",updatePreview);
    });
    const actions = $("footer", "ad-visual-editor-actions");
    const reset = $("button", "ghost", "پاک‌کردن تنظیمات تصویر");
    reset.type = "button"; reset.addEventListener("click", resetImage);
    const save = $("button", "primary", "ذخیره تنظیمات");
    save.type = "button"; save.addEventListener("click", saveSettings);
    actions.append(reset, save);
    panel.append(head, note, targetList, fileLabel, preview, controls, typography, actions);
    modal.append(panel);
    modal.addEventListener("click", event => { if (event.target === modal) closeModal(); });
    file.addEventListener("change", async () => {
      const chosen = file.files?.[0];
      if (!chosen) return;
      if (!chosen.type.startsWith("image/")) { alert("فقط فایل تصویری انتخاب کن."); file.value = ""; return; }
      if (chosen.size > 12 * 1024 * 1024) { alert("حجم تصویر باید کمتر از ۱۲ مگابایت باشد."); file.value = ""; return; }
      const saveButton = modal.querySelector(".ad-visual-editor-actions .primary");
      if (saveButton) saveButton.disabled = true;
      try {
        sourceImage = await decodeImage(chosen);
        currentBlob = chosen;
        previewImage.src = URL.createObjectURL(chosen);
        preview.hidden = false;
        updatePreview();
      } catch (_) {
        currentBlob = null;
        sourceImage = null;
        alert("خواندن تصویر ممکن نشد. یک فایل تصویری دیگر انتخاب کن.");
      } finally {
        if (saveButton) saveButton.disabled = false;
      }
    });
    document.body.append(modal);
    return modal;
  };
  const control = name => modal.querySelector('[data-control="' + name + '"]');
  const appearanceStyle = value => {
    const amount = Math.min(100, Math.abs(Number(value) || 0)) / 100;
    if (Number(value) > 0) return { filter: "brightness(" + (1 + amount * .08) + ") contrast(" + (1 + amount * .18) + ") saturate(" + (1 + amount * .28) + ")", opacity: 1 };
    return { filter: "blur(" + (amount * 20) + "px)", opacity: 1 - amount * .45 };
  };
  const updatePreview = () => {
    if(!modal)return;
    const sample=modal.querySelector(".ad-visual-editor-text-sample");
    if(sample)applyTextStyle(sample,{font:control("font")?.value,size:control("size")?.value,color:control("color")?.value,outline:control("outline")?.value,outlineWidth:control("outlineWidth")?.value});
    if (!sourceImage) return;
    const zoom = Number(control("zoom").value) / 100;
    const x = Number(control("x").value) / 100;
    const y = Number(control("y").value) / 100;
    const frame = modal.querySelector(".ad-visual-editor-preview img");
    frame.style.objectPosition = (x * 100) + "% " + (y * 100) + "%";
    frame.style.transform = "scale(" + zoom + ")";
    const appearance = appearanceStyle(control("appearance").value);
    frame.style.filter = appearance.filter;
    frame.style.opacity = String(appearance.opacity);
    frame.style.boxShadow = Number(control("appearance").value) > 0 ? "none" : "";
  };
  const makeCroppedBlob = async () => {
    if (!sourceImage) return currentBlob;
    const width = activeKind === "profile" ? 1100 : 1600;
    const height = activeKind === "profile" ? 1100 : 900;
    const canvas = document.createElement("canvas"); canvas.width = width; canvas.height = height;
    const ctx = canvas.getContext("2d", { willReadFrequently: true });
    const baseScale = Math.max(width / sourceImage.width, height / sourceImage.height);
    const scale = baseScale * (Number(control("zoom").value) / 100);
    const sw = width / scale, sh = height / scale;
    const sx = Math.max(0, Math.min(sourceImage.width - sw, (sourceImage.width - sw) * Number(control("x").value) / 100));
    const sy = Math.max(0, Math.min(sourceImage.height - sh, (sourceImage.height - sh) * Number(control("y").value) / 100));
    const rawAppearance = Number(control("appearance").value) || 0;
    const appearance = appearanceStyle(rawAppearance);
    if (rawAppearance <= 0) {
      ctx.filter = appearance.filter;
      ctx.globalAlpha = appearance.opacity;
      ctx.drawImage(sourceImage, sx, sy, sw, sh, 0, 0, width, height);
    } else {
      ctx.filter = "none";
      ctx.drawImage(sourceImage, sx, sy, sw, sh, 0, 0, width, height);
      const amount = Math.min(1, Math.abs(rawAppearance) / 100);
      const brightness = 1 + amount * .08;
      const contrast = 1 + amount * .18;
      const saturation = 1 + amount * .28;
      const shadowLift = amount * 24;
      const pixels = ctx.getImageData(0, 0, width, height);
      const data = pixels.data;
      for (let i = 0; i < data.length; i += 4) {
        const r = data[i], g = data[i + 1], b = data[i + 2];
        const gray = .2126 * r + .7152 * g + .0722 * b;
        for (let channel = 0; channel < 3; channel++) {
          const original = channel === 0 ? r : channel === 1 ? g : b;
          const vivid = gray + (original - gray) * saturation;
          const lifted = ((vivid - 128) * contrast + 128) * brightness + shadowLift * (1 - gray / 255);
          data[i + channel] = Math.max(0, Math.min(255, lifted));
        }
      }
      ctx.putImageData(pixels, 0, 0);
    }
    return new Promise((resolve, reject) => canvas.toBlob(blob => blob ? resolve(blob) : reject(new Error("IMAGE_EXPORT_FAILED")), "image/webp", .86));
  };
  const closeModal = () => { if (modal) modal.hidden = true; sourceImage?.close?.(); sourceImage = null; currentBlob = null; activeTarget = null; activeTargets=[]; };
  const selectedTargets = () => {
    const checks=[...modal.querySelectorAll(".ad-visual-target-check")];
    return checks.length?checks.filter(item=>item.checked).map(item=>activeTargets[Number(item.value)]).filter(Boolean):activeTargets.filter(Boolean);
  };
  const renderTargetChoices = () => {
    const list=modal?.querySelector(".ad-visual-editor-targets");if(!list)return;
    list.replaceChildren();
    if(activeTargets.length<2){list.hidden=true;return;}
    list.hidden=false;list.append($("b","","کارت‌های مقصد"));
    activeTargets.forEach((node,index)=>{
      const label=$("label","ad-visual-target-choice");
      const check=$("input","");check.type="checkbox";check.className="ad-visual-target-check";check.value=String(index);check.checked=true;
      const name=node.dataset.productName||node.querySelector(".crm-customer-card-title strong,.taj-products-card-name,h3")?.textContent?.trim()||"کارت "+(index+1);
      label.append(check,$("span","",name));list.append(label);
    });
  };
  const openEditor = async (key, target, kind) => {
    activeTargets=(Array.isArray(target)?target:[target]).filter(Boolean);
    activeTarget=activeTargets[0]||null;
    activeKey = key; activeKind = kind || "background";
    ensureModal();renderTargetChoices();
    const textOnly=activeKind==="typography";
    [".ad-visual-editor-file",".ad-visual-editor-preview",".ad-visual-editor-controls"].forEach(selector=>{
      const section=modal.querySelector(selector);if(section)section.hidden=textOnly;
    });
    const typographyPanel=modal.querySelector(".ad-visual-editor-typography");
    if(typographyPanel)typographyPanel.hidden=!textOnly;
    const fileInput = modal.querySelector(".ad-visual-editor-file input[type=file]");
    if (fileInput) fileInput.disabled = true;
    modal.hidden = false;
    modal.setAttribute("aria-busy", "true");
    try {
      const existing = await dbGet("image:" + key);
      sourceImage = existing?.blob ? await decodeImage(existing.blob) : null;
      currentBlob = existing?.blob || null;
      const preview = modal.querySelector(".ad-visual-editor-preview img");
      if (existing?.blob) preview.src = urlFor("editor-preview", existing.blob);
      else preview.removeAttribute("src");
      const settings = await getTextStyle(key);
      control("font").value = settings?.font || "vazirmatn";
      control("size").value = settings?.size || 15;
      control("color").value = settings?.color || "#202a31";
      control("outline").value = settings?.outline || "#ffffff";
      control("outlineWidth").value = settings?.outlineWidth || 0;
      const savedAppearance=existing?.appearance ?? existing?.blur ?? 0;
      control("appearance").value = existing?.appearanceAxis==="enhance-positive-v2" ? savedAppearance : -Number(savedAppearance);
      control("zoom").value = existing?.zoom || 100;
      control("x").value = existing?.x ?? 50;
      control("y").value = existing?.y ?? 50;
      updatePreview();
    } catch (error) {
      console.error("ALFA visual editor load failed", error);
      announce("بارگذاری تنظیمات تصویر انجام نشد؛ دوباره تلاش کن.");
    } finally {
      if (fileInput) fileInput.disabled = false;
      modal.removeAttribute("aria-busy");
    }
  };
  const saveSettings = async () => {
    const saveButton = modal?.querySelector(".ad-visual-editor-actions .primary");
    if(!selectedTargets().length){announce("حداقل یک کارت مقصد انتخاب کن.");return;}
    if(activeKind!=="typography"&&!currentBlob){announce("ابتدا تصویر موردنظر را انتخاب کن.");return;}
    if (saveButton?.disabled) return;
    if (saveButton) saveButton.disabled = true;
    modal?.setAttribute("aria-busy", "true");
    try {
      if (currentBlob && activeKind !== "typography") {
        const blob = sourceImage ? await makeCroppedBlob() : currentBlob;
        if (!blob) throw new Error("تصویر خروجی ساخته نشد.");
        const appearance = Number(control("appearance").value);
        for(const target of selectedTargets()){
          const key=stableKey(target)+(activeKind==="background"&&target.matches(".taj-products-card,.crm-customer-card")?":card":"");
          await dbPut({ key: "image:" + key, blob, type: blob.type || "image/webp", appearance, appearanceAxis:"enhance-positive-v2", blur: Math.max(0, -appearance), zoom: Number(control("zoom").value), x: Number(control("x").value), y: Number(control("y").value), updatedAt: new Date().toISOString() });
          await applySaved(target,key,activeKind);
        }
      }
      if(activeKind==="typography"){
        const typography = { font: control("font").value, size: Number(control("size").value), color: control("color").value, outline: control("outline").value, outlineWidth: Number(control("outlineWidth").value) };
        for(const target of selectedTargets()){
          await dbPut({ key: "text:" + stableKey(target), ...typography, updatedAt: new Date().toISOString() });
          applyTextStyle(target,typography);
        }
      }
      closeModal();
      announce("تنظیمات این بخش روی همین دستگاه ذخیره شد.");
    } catch (error) {
      console.error("ALFA visual editor save failed", error);
      announce("ذخیره انجام نشد؛ فضای ذخیره‌سازی دستگاه یا دسترسی مرورگر را بررسی کن.");
    } finally {
      if (saveButton) saveButton.disabled = false;
      modal?.removeAttribute("aria-busy");
    }
  };
  const resetImage = async () => {
    await dbDelete("image:" + activeKey);
    currentBlob = null;
    sourceImage?.close?.();
    sourceImage = null;
    modal?.querySelector(".ad-visual-editor-preview img")?.removeAttribute("src");
    if (activeKind==="typography"){
      for(const target of selectedTargets()){
        await dbDelete("text:"+stableKey(target));
        ["--ad-user-font","--ad-user-font-size","--ad-user-text-color","--ad-user-text-stroke","--ad-user-text-stroke-width"].forEach(name=>target.style.removeProperty(name));
      }
      announce("شخصی‌سازی متن کارت‌های انتخاب‌شده پاک شد.");return;
    }
    for(const target of selectedTargets()){
      const key=stableKey(target)+(activeKind==="background"&&target.matches(".taj-products-card,.crm-customer-card")?":card":"");
      await dbDelete("image:"+key);
      if (activeKind === "profile") {
        const image = target.querySelector?.(".taj-products-card-photo,.taj-products-detail-photo");
        const customerImage = target.querySelector?.(".crm-customer-avatar img");
        if (image) { image.src = "./assets/products.svg"; image.classList.add("is-fallback-photo"); }
        if (customerImage) { customerImage.removeAttribute("src"); customerImage.hidden = true; }
      } else {
        target.style.removeProperty("--ad-user-image");
        target.classList.remove("ad-has-user-image");
      }
    }
    announce("تصویر سفارشی این بخش حذف شد.");
  };
  const announce = text => {
    const node = document.getElementById("global-message");
    if (node) node.textContent = text;
  };
  const stableKey = node => {
    if (node.dataset.visualKey) return node.dataset.visualKey;
    const explicit = node.dataset.moduleKey || node.dataset.workflowKey || node.dataset.submoduleKey || node.dataset.module || "";
    const title = node.querySelector("h1,h2,h3,b,strong")?.textContent || node.getAttribute("aria-label") || node.textContent || "";
    const parent = node.closest("[data-module-key],[data-workflow-key]")?.dataset.moduleKey || node.closest("[data-workflow-key]")?.dataset.workflowKey || "";
    const kind = node.matches(".taj-products-card") ? "product" : node.matches(".crm-customer-card") ? "customer" : node.matches(".dashboard-module-card,.root-card") ? "module" : "submodule";
    const id = node.dataset.productId || node.dataset.customerId || node.dataset.recordId || node.getAttribute("data-id") || "";
    node.dataset.visualKey = kind === "product"
      ? "product:" + (id || slug(title))
      : kind === "customer"
        ? "customer:" + (id || slug(title))
        : kind === "module"
          ? "module:" + (explicit || slug(title))
          : "submodule:" + (parent || "workspace") + ":" + (explicit || slug(title));
    return node.dataset.visualKey;
  };
  const makeQuickControl = (host, className, label, glyph, onActivate) => {
    const nestedInButton = host.matches("button") || Boolean(host.closest("button"));
    const control = $(nestedInButton ? "span" : "button", className, glyph || "＋");
    if (nestedInButton) { control.setAttribute("role", "button"); control.tabIndex = 0; }
    else control.type = "button";
    control.title = label; control.setAttribute("aria-label", label);
    control.addEventListener("click", event => { event.preventDefault(); event.stopPropagation(); onActivate(); });
    if (nestedInButton) control.addEventListener("keydown", event => {
      if (event.key === "Enter" || event.key === " ") { event.preventDefault(); event.stopPropagation(); onActivate(); }
    });
    return control;
  };
  const addControl = (target, kind, label, glyph) => {
    const key = stableKey(target);
    const control = makeQuickControl(target, "ad-visual-quick-control", label, glyph, () => openEditor(key, target, kind));
    target.append(control);
    target.classList.add("ad-visual-editable");
    applySaved(target, key, kind);
  };
  const enhanceCard = card => {
    if (!card || card.dataset.visualEditorReady === "true") return;
    card.dataset.visualEditorReady = "true";
    const kind = card.matches(".taj-products-card") ? "product" : card.matches(".crm-customer-card") ? "customer" : "background";
    const key = stableKey(card);
    card.classList.add("ad-visual-editable");
    if (kind === "product") {
      dbGet("image:product-draft").then(draft => {
        if (!draft || (!draft.sku && !draft.productName)) return;
        const sameSku = draft.sku && String(draft.sku) === String(card.dataset.productSku || "");
        const sameName = draft.productName && slug(draft.productName) === slug(card.dataset.productName || "");
        if (sameSku || sameName) {
          dbPut({ ...draft, key: "image:" + key }).then(() => dbDelete("image:product-draft")).then(() => applySaved(card, key, "profile"));
        }
      }).catch(() => {});
    }
    card.querySelectorAll(".ad-visual-quick-control,.ad-visual-image-edit,.ad-visual-background-edit").forEach(control=>control.remove());
    if (kind === "product") {
      const actions=card.querySelector(".taj-products-card-actions");
      if(actions){
        const pencil=[...actions.querySelectorAll("button")].find(button=>!button.classList.contains("taj-products-disable"));
        actions.querySelectorAll(".taj-products-disable").forEach(button=>button.remove());
        if(pencil){pencil.title="ویرایش اطلاعات محصول";pencil.setAttribute("aria-label","ویرایش اطلاعات "+(card.dataset.productName||"محصول"));}
        actions.replaceChildren(...(pencil?[pencil]:[]));
      }
    } else if (kind === "customer") {
      card.querySelectorAll(".ad-visual-customer-profile-control").forEach(control=>control.remove());
    } else {
      addControl(card, "background", "افزودن یا ویرایش تصویر پس‌زمینه", "＋");
    }
    applySaved(card, key, "profile");
    if (kind === "product" || kind === "customer") applySaved(card, key + ":card", "background");
  };
  const addGlobalTypography = () => {
    document.querySelector(".top-actions .ad-global-typography")?.remove();
  };
  const addVisualToolbar = (host,kind) => {
    if(!host||host.querySelector(":scope > .ad-card-visual-toolbar"))return;
    const toolbar=$("div","ad-card-visual-toolbar");
    const definitions=kind==="product"
      ? [["profile","تصویر پروفایل کارت‌ها"],["background","پس‌زمینه کارت‌ها"],["typography","شخصی‌سازی متن کارت‌ها"]]
      : [["profile","تصویر پروفایل مشتریان"],["background","پس‌زمینه کارت‌های مشتری"],["typography","شخصی‌سازی متن کارت‌ها"]];
    definitions.forEach(([action,label])=>{
      const button=$("button","ghost ad-card-visual-action",label);button.type="button";
      button.addEventListener("click",()=>{
        const nodes=[...host.querySelectorAll(kind==="product"?".taj-products-card":".crm-customer-card")];
        if(!nodes.length){announce("در این بخش کارتی برای انتخاب وجود ندارد.");return;}
        const key=stableKey(nodes[0])+(action==="background"&&(kind==="product"||kind==="customer")?":card":"");
        openEditor(key,nodes,action);
      });
      toolbar.append(button);
    });
    host.prepend(toolbar);
  };
  const enhanceCreateProductForm = () => {
    const form = document.querySelector('.operational-workspace[data-entry-table="products"]');
    if (!form || form.querySelector(".ad-product-draft-image")) return;
    const box = $("section", "ad-product-draft-image");
    box.append($("h3", "", "تصویر پروفایل محصول جدید"));
    const picker = $("label", "ad-visual-editor-file", "＋ افزودن تصویر محصول از دستگاه");
    const input = $("input", ""); input.type = "file"; input.accept = "image/*";
    const preview = $("img", "ad-product-draft-preview"); preview.alt = "پیش‌نمایش تصویر محصول جدید"; preview.hidden = true;
    input.addEventListener("change", async () => {
      const file = input.files?.[0]; if (!file) return;
      if (!file.type.startsWith("image/") || file.size > 12 * 1024 * 1024) { announce("فایل باید تصویر و حداکثر ۱۲ مگابایت باشد."); input.value = ""; return; }
      const url = URL.createObjectURL(file); preview.src = url; preview.hidden = false;
      const name = form.querySelector('[name="name"]')?.value || "";
      const sku = form.querySelector('[name="sku"]')?.value || "";
      try { await dbPut({ key: "image:product-draft", blob: file, type: file.type, productName: name, sku, updatedAt: new Date().toISOString() }); announce("تصویر پیش‌نویس محصول روی همین دستگاه ذخیره شد؛ پس از ثبت محصول از کنترل تصویر کارت آن را به پروفایل نهایی متصل کن."); }
      catch (_) { announce("ذخیره تصویر پیش‌نویس انجام نشد."); }
    });
    const syncDraftIdentity = async () => {
      const draft = await dbGet("image:product-draft");
      if (!draft) return;
      draft.productName = form.querySelector('[name="name"]')?.value || draft.productName || "";
      draft.sku = form.querySelector('[name="sku"]')?.value || draft.sku || "";
      await dbPut(draft);
    };
    form.querySelectorAll('[name="name"],[name="sku"]').forEach(field => field.addEventListener("input", syncDraftIdentity));
    picker.append(input); box.append(picker, preview);
    form.prepend(box);
  };
  const enhance = () => {
    addGlobalTypography();
    document.querySelectorAll(".root-grid .dashboard-module-card,.root-grid .root-card,.module-content .module-card,.module-content .dashboard-module-card").forEach(enhanceCard);
    document.querySelectorAll(".taj-products-card,.crm-customer-card").forEach(enhanceCard);
    document.querySelectorAll(".taj-products-panel").forEach(panel=>{
      if(panel.querySelector(".taj-products-grid,.taj-products-card"))addVisualToolbar(panel,"product");
    });
    document.querySelectorAll(".crm-customer-directory").forEach(directory=>addVisualToolbar(directory,"customer"));
    document.querySelectorAll(".taj-products-detail-title[data-product-id]").forEach(hero=>applySaved(hero,"product:"+hero.dataset.productId,"profile"));
    enhanceCreateProductForm();
  };
  const observer = new MutationObserver(enhance);
  const start = () => {
    ensureModal();
    enhance();
    observer.observe(document.body, { childList: true, subtree: true });
    document.addEventListener("keydown", event => { if (event.key === "Escape" && modal && !modal.hidden) closeModal(); });
    document.addEventListener("click", event => {
      const target = event.target.closest(".taj-products-card");
      if (target && !event.target.closest("button")) applySaved(target, target.dataset.visualKey, "profile");
    });
  };
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", start, { once: true });
  else start();
})();