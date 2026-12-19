(() => {
  "use strict";
  const root = document.getElementById("module-content");
  if (!root) return;
  const norm = s => String(s || "").trim();
  const cellRows = card => [...(card.querySelectorAll("tbody tr") || [])].map(tr => [...tr.cells].map(td => norm(td.textContent)));
  const headers = card => [...(card.querySelectorAll("thead th") || [])].map(th => norm(th.textContent));
  const readRows = card => {
    const keys = headers(card);
    return cellRows(card).map(cells => Object.fromEntries(keys.map((k,i)=>[k,cells[i] || ""])));
  };
  const make = (tag, cls, txt) => { const el=document.createElement(tag); if(cls)el.className=cls; if(txt!==undefined)el.textContent=txt; return el; };
  const add = (parent,tag,cls,txt) => { const el=make(tag,cls,txt); parent.append(el); return el; };
  const enhance = () => {
    const productTable = root.querySelector('.data-table-card[data-table-name="products"]');
    const priceTable = root.querySelector('.data-table-card[data-table-name="product_price_versions"]');
    const workspace = root.querySelector('.operational-workspace[data-entry-table="products"]');
    if (!productTable || !workspace || workspace.dataset.mobileEnhanced === "1") return;
    workspace.dataset.mobileEnhanced = "1";
    const products = readRows(productTable);
    const prices = priceTable ? readRows(priceTable) : [];
    const shell = make("section","taj-products-shell");
    const top = add(shell,"div","taj-products-top");
    const brand = add(top,"div","taj-products-brand");
    add(brand,"span","taj-products-kicker","TAJ / PRODUCT INTELLIGENCE");
    add(brand,"h2","","مدیریت محصولات");
    add(brand,"p","","کاتالوگ، پرونده محصول و کنترل نسخه‌های قیمت");
    add(top,"span","taj-products-live","● داده زنده");
    const metrics = add(shell,"div","taj-products-metrics");
    const currentPrices = prices.filter(p => /true|بله/i.test(String(p.is_current || ""))).length;
    [[products.length,"محصول ثبت‌شده"],[prices.length,"نسخه قیمت"],[currentPrices,"قیمت جاری"]].forEach(([v,l])=>{
      const m=add(metrics,"div","taj-products-metric"); add(m,"strong","",String(v)); add(m,"span","",l);
    });
    const nav = add(shell,"nav","taj-products-tabs");
    const catalogBtn=add(nav,"button","is-active","کاتالوگ");
    const dossierBtn=add(nav,"button","","پرونده محصول");
    const createBtn=add(nav,"button","","ثبت محصول");
    const priceBtn=add(nav,"button","","مدیریت قیمت");
    [catalogBtn,dossierBtn,createBtn,priceBtn].forEach(b=>b.type="button");
    const panels=add(shell,"div","taj-products-panels");
    const catalog=add(panels,"section","taj-products-panel");
    const catalogHead=add(catalog,"div","taj-products-panel-head");
    add(catalogHead,"h3","","فهرست محصولات");
    add(catalogHead,"span","",products.length+" مورد");
    const search=add(catalog,"input","taj-products-search");
    search.type="search"; search.placeholder="جست‌وجوی نام، کد یا ترکیب محصول…"; search.setAttribute("aria-label","جست‌وجوی محصولات");
    const filterRow=add(catalog,"div","taj-products-filter-row");
    const group=add(filterRow,"select",""); group.setAttribute("aria-label","فیلتر گروه");
    [["","همه گروه‌ها"],["coffee","قهوه"],["powder","پودر"],["tea","چای"]].forEach(([v,l])=>group.add(new Option(l,v)));
    const kind=add(filterRow,"select",""); kind.setAttribute("aria-label","فیلتر نوع محصول");
    [["","همه انواع"],["blend","ترکیبی"],["single_origin","تک‌خاستگاه"],["powder","پودر"],["tea","چای"]].forEach(([v,l])=>kind.add(new Option(l,v)));
    const list=add(catalog,"div","taj-products-grid");
    const dossier=add(panels,"section","taj-products-panel hidden");
    const dossierHead=add(dossier,"div","taj-products-panel-head"); add(dossierHead,"h3","","پرونده محصول");
    const detail=add(dossier,"div","taj-products-detail-empty","برای مشاهده پرونده، یک محصول را از کاتالوگ انتخاب کن.");
    const createPanel=add(panels,"section","taj-products-panel hidden");
    const pricePanel=add(panels,"section","taj-products-panel hidden");
    const sections=[catalog,dossier,createPanel,pricePanel];
    const originalSections=[workspace,priceTable].filter(Boolean);
    const formTitle=workspace.querySelector("h3");
    const priceTitle=priceTable?.querySelector("h3");
    if(formTitle)formTitle.textContent="فرم ثبت محصول";
    if(priceTitle)priceTitle.textContent="ثبت نسخه جدید قیمت";
    createPanel.append(workspace);
    if(priceTable)pricePanel.append(priceTable);
    const show = index => {
      sections.forEach((p,i)=>p.classList.toggle("hidden",i!==index));
      [catalogBtn,dossierBtn,createBtn,priceBtn].forEach((b,i)=>b.classList.toggle("is-active",i===index));
    };
    catalogBtn.addEventListener("click",()=>show(0)); dossierBtn.addEventListener("click",()=>show(1)); createBtn.addEventListener("click",()=>show(2)); priceBtn.addEventListener("click",()=>show(3));
    let selected=null;
    const fieldLabels={name:"نام محصول",sku:"کد محصول",group_code:"گروه",product_type:"نوع",species:"گونه",origin_name:"خاستگاه",origin_country:"کشور مبدأ",arabica_percent:"عربیکا ٪",robusta_percent:"روبوستا ٪",grade:"درجه",default_unit:"واحد",description:"توضیحات",is_active:"وضعیت"};
    const showDossier = product => {
      selected=product; detail.replaceChildren(); detail.className="taj-products-detail";
      const title=add(detail,"div","taj-products-detail-title");
      add(title,"div","taj-products-product-mark","☕");
      const titleText=add(title,"div",""); add(titleText,"h3","",product.name||"محصول بدون نام"); add(titleText,"p","","پرونده محصول · "+(product.sku||"بدون کد"));
      const facts=add(detail,"div","taj-products-facts");
      Object.entries(fieldLabels).forEach(([key,label])=>{
        if(product[key]===undefined || product[key]===null || product[key]==="")return;
        const item=add(facts,"div","taj-products-fact"); add(item,"span","",label);
        let value=String(product[key]);
        if(key==="is_active")value=/true|فعال/i.test(value)?"فعال":"غیرفعال";
        add(item,"b","",value);
      });
      const related=prices.filter(p=>p.product_id===product.id);
      const priceBox=add(detail,"section","taj-products-price-history");
      add(priceBox,"h4","","تاریخچه قیمت");
      if(!related.length)add(priceBox,"p","", "برای این محصول نسخه قیمت قابل مشاهده‌ای وجود ندارد.");
      else related.forEach(p=>{
        const row=add(priceBox,"div","taj-products-price-row");
        add(row,"b","",Number(p.price||0).toLocaleString("fa-IR")+" "+(p.currency||""));
        add(row,"span","",(p.price_label||"قیمت")+" · "+(p.unit||"")+" · "+(p.effective_from||"تاریخ نامشخص"));
        if(/true|بله/i.test(String(p.is_current||"")))add(row,"em","","جاری");
      });
      add(detail,"p","taj-products-safety","تغییر قیمت به‌صورت نسخه جدید ثبت می‌شود؛ سابقه قبلی حذف یا بازنویسی نمی‌شود.");
      show(1);
    };
    const renderCards=()=>{
      list.replaceChildren();
      const q=search.value.trim().toLocaleLowerCase("fa");
      const filtered=products.filter(p=>{
        const text=Object.values(p).join(" ").toLocaleLowerCase("fa");
        return (!q||text.includes(q))&&(!group.value||p.group_code===group.value)&&(!kind.value||p.product_type===kind.value);
      });
      if(!filtered.length){add(list,"div","taj-products-empty","محصولی با این فیلتر پیدا نشد.");return;}
      filtered.forEach(p=>{
        const card=add(list,"button","taj-products-card"); card.type="button";
        add(card,"span","taj-products-card-icon","☕");
        add(card,"strong","",p.name||"بدون نام");
        add(card,"small","",(p.group_code||"—")+" · "+(p.product_type||"—"));
        const blend=[p.arabica_percent!==""?p.arabica_percent+"٪ عربیکا":null,p.robusta_percent!==""?p.robusta_percent+"٪ روبوستا":null].filter(Boolean).join(" / ");
        add(card,"span","taj-products-card-blend",blend||"ترکیب ثبت نشده");
        card.addEventListener("click",()=>showDossier(p));
      });
    };
    [search,group,kind].forEach(el=>el.addEventListener(el===search?"input":"change",renderCards));
    renderCards();
    shell.prepend(top,metrics,nav,panels);
    workspace.parentElement.insertBefore(shell,workspace);
    productTable.classList.add("taj-products-source-table");
    if(priceTable)priceTable.classList.add("taj-products-source-table");
    show(0);
  };
  const observer=new MutationObserver(enhance);
  observer.observe(root,{childList:true,subtree:true});
  enhance();
})();