(() => {
  "use strict";
  const root=document.getElementById("module-content");
  if(!root)return;
  let activeProductTable=null,activeProductRows="";
  const norm=s=>String(s??"").trim();
  const normalizeSearch=value=>String(value??"").normalize("NFKC").toLocaleLowerCase("fa")
    .replace(/[يى]/g,"ی").replace(/[ك]/g,"ک").replace(/[ئ]/g,"ی").replace(/[ؤ]/g,"و")
    .replace(/[أإآٱ]/g,"ا").replace(/[ةۀ]/g,"ه").replace(/[\u064B-\u065F\u0670]/g,"")
    .replace(/[\u200c\u200f\u200eـ]/g,"").replace(/\s+/g," ").trim();
  const jalaliDate=value=>{if(!value)return "تاریخ نامشخص";const raw=String(value);const date=new Date(/^\d{4}-\d{2}-\d{2}$/.test(raw)?raw+"T12:00:00+03:30":raw);return Number.isNaN(date.getTime())?raw:new Intl.DateTimeFormat("fa-IR-u-ca-persian",{year:"numeric",month:"long",day:"numeric",timeZone:"Asia/Tehran"}).format(date);};
  const make=(tag,cls,txt)=>{const el=document.createElement(tag);if(cls)el.className=cls;if(txt!==undefined)el.textContent=txt;return el;};
  const add=(parent,tag,cls,txt)=>{const el=make(tag,cls,txt);parent.append(el);return el;};
  const rowsFrom=card=>{try{return JSON.parse(card?.dataset?.rows||"[]");}catch(_){return[];}};
  const enhance=()=>{
    if(root.dataset.tajProductsHub==="ready"){
      const liveTable=root.querySelector('.data-table-card[data-table-name="products"]');
      const liveRows=liveTable?.dataset.rows||"";
      if(activeProductTable===liveTable&&activeProductRows===liveRows&&liveTable?.isConnected)return;
      const previousShell=root.querySelector(":scope > .taj-products-shell");
      const previousBack=previousShell?.querySelector(":scope > .orbit-back");
      if(previousBack)root.prepend(previousBack);
      previousShell?.remove();
      root.querySelectorAll(".taj-products-auxiliary-hidden").forEach(node=>node.classList.remove("taj-products-auxiliary-hidden"));
      root.dataset.tajProductsHub="";
    }
    if(root.dataset.workspaceModule!=="taj.products"&&!root.querySelector('[data-module-key="taj.products"]')) {
      // The module content itself is scoped by its active workspace; wait until product sources exist.
    }
    const productTable=root.querySelector('.data-table-card[data-table-name="products"]');
    const priceTable=root.querySelector('.data-table-card[data-table-name="product_price_versions"]');
    const productForm=root.querySelector('.operational-workspace[data-entry-table="products"]');
    const priceForm=root.querySelector('.operational-workspace[data-entry-table="product_price_versions"]');
    const missionForm=root.querySelector('.operational-workspace[data-entry-table="operational_missions"]');
    const executionReport=root.querySelector('.operation-event-workspace');
    const notificationCenter=root.querySelector('.module-notification-center');
    if(!productTable||!productForm)return;
    activeProductTable=productTable;activeProductRows=productTable.dataset.rows||"";
    root.dataset.tajProductsHub="ready";
    const products=rowsFrom(productTable);
    const prices=rowsFrom(priceTable);
    const shell=make("section","taj-products-shell taj-products-hub");
    const moduleBack=root.querySelector(":scope > .orbit-back");
    if(moduleBack)shell.append(moduleBack);
    const hero=add(shell,"header","taj-products-top");
    const heroText=add(hero,"div","taj-products-brand");
    add(heroText,"span","taj-products-kicker","TAJ  /  PRODUCT INTELLIGENCE");
    add(heroText,"h2","","مدیریت محصولات");
    add(heroText,"p","","کاتالوگ و مشخصات، پرونده محصول، قیمت‌گذاری و کنترل نسخه‌ها");
    add(hero,"span","taj-products-live","● اتصال داده زنده");
    const metrics=add(shell,"div","taj-products-metrics");
    const currentPrices=prices.filter(p=>p.is_current===true||/true|بله/i.test(String(p.is_current||""))).length;
    [[products.length,"محصول ثبت‌شده"],[prices.length,"نسخه قیمت"],[currentPrices,"قیمت جاری"]].forEach(([v,l])=>{
      const card=add(metrics,"article","taj-products-metric");add(card,"strong","",String(v));add(card,"span","",l);
    });
    const relatedBlock=root.querySelector(".specialized-flow-related");
    if(relatedBlock){relatedBlock.classList.add("taj-products-related");shell.append(relatedBlock);}
    const menu=add(shell,"div","taj-products-action-grid");
    const view=add(shell,"section","taj-products-active-view hidden");
    const back=add(view,"button","ghost taj-products-back","← بازگشت به همه بخش‌های محصولات");
    back.type="button";
    const body=add(view,"div","taj-products-active-body");
    const panels=[];
    const definitions=[
      ["catalog","▦","کاتالوگ محصولات","جست‌وجو، فیلتر و مشاهده کارت محصولات"],
      ["dossier","▤","پرونده محصول","مشخصات کامل، وضعیت و اطلاعات هر محصول"],
      ["specs","◈","مشخصات فنی","ترکیب دانه، خاستگاه، درجه و واحد"],
      ["history","↻","تاریخچه قیمت","مشاهده نسخه‌های قبلی و قیمت جاری"],
      ["create","＋","ثبت محصول جدید","ایجاد محصول با پیش‌نمایش و تأیید نهایی"],
      ["edit","✎","ویرایش مشخصات محصول","ویرایش دقیق مشخصات با کنترل فیلدها"],
      ["variants","◇","تنوع‌ساز محصول","پیش‌نمایش نوع عرضه، آسیاب و بسته‌بندی"],
      ["prices","₮","ثبت نسخه قیمت","ثبت قیمت جدید و حفظ تاریخچه نسخه‌ها"],
      ["missions","⌖","برنامه‌ریزی مأموریت","ساخت مأموریت، تعیین مهلت و یادآور"],
      ["execution","↻","گزارش اجرا و پیگیری","ثبت پیشرفت، مانع، نتیجه و اقدام بعدی"]
    ];
    const catalog=add(body,"section","taj-products-panel hidden");
    const dossier=add(body,"section","taj-products-panel hidden");
    const specs=add(body,"section","taj-products-panel hidden");
    const history=add(body,"section","taj-products-panel hidden");
    const create=add(body,"section","taj-products-panel hidden");
    const edit=add(body,"section","taj-products-panel hidden");
    const variants=add(body,"section","taj-products-panel hidden");
    const priceVersions=add(body,"section","taj-products-panel hidden");
    const missionPanel=add(body,"section","taj-products-panel hidden");
    const executionPanel=add(body,"section","taj-products-panel hidden");
    panels.push(catalog,dossier,specs,history,create,edit,variants,priceVersions,missionPanel,executionPanel);
    const panelTitle=(panel,title,desc)=>{
      const head=add(panel,"div","taj-products-panel-head");
      add(head,"h3","",title);
      if(desc)add(head,"span","taj-products-count",desc);
    };
    let selected=products[0]||null;
    const show=(index)=>{
      menu.classList.add("hidden");
      view.classList.remove("hidden");
      panels.forEach((p,i)=>p.classList.toggle("hidden",i!==index));
      view.dataset.activeAction=definitions[index][0];
      const active=panels[index];
      active.querySelectorAll(".taj-products-panel-toolbar,.taj-products-quick-links").forEach(el=>el.remove());
      const title=add(active,"div","taj-products-panel-toolbar");
      title.append(make("span","taj-products-panel-symbol",definitions[index][1]),make("strong","",definitions[index][2]));
      const quick=make("div","taj-products-quick-links");
      const related=index===0||index===1||index===2||index===3?[4,5,7]:index===4?[0,7]:index===5?[0,1,2]:index===6?[0,2]:[0,1,3,4];
      related.slice(0,3).forEach(i=>{
        const b=make("button","ghost taj-products-quick",definitions[i][1]+" "+definitions[i][2]);b.type="button";b.addEventListener("click",()=>show(i));quick.append(b);
      });
      active.prepend(title);
      if(quick.childElementCount)active.append(quick);
    };
    back.addEventListener("click",()=>{
      if(view.dataset.activeAction==="edit"&&edit.querySelector(".operational-editor")){
        edit.replaceChildren();
        panelTitle(edit,"ویرایش مشخصات محصول","انتخاب محصول و سپس ویرایش با مداد");
        edit.append(editSearch,editList);
        renderEditList();
      }
      view.classList.add("hidden");menu.classList.remove("hidden");view.dataset.activeAction="";
    });
    definitions.forEach((item,index)=>{
      const button=add(menu,"button","taj-products-action-card");
      button.type="button";
      add(button,"span","taj-products-action-icon",item[1]);
      add(button,"strong","",item[2]);
      add(button,"small","",item[3]);
      button.addEventListener("click",()=>show(index));
    });

    // Catalog and searchable product cards.
    panelTitle(catalog,"کاتالوگ محصولات",products.length+" محصول");
    const search=add(catalog,"input","taj-products-search");search.type="search";search.placeholder="جست‌وجوی نام، کد یا ترکیب محصول…";
    const filters=add(catalog,"div","taj-products-filter-row");
    const group=add(filters,"select","");group.add(new Option("همه گروه‌ها",""));[["coffee","قهوه"],["powder","پودر"],["tea","چای"]].forEach(([v,l])=>group.add(new Option(l,v)));
    const kind=add(filters,"select","");kind.add(new Option("همه انواع",""));[["blend","ترکیبی"],["single_origin","تک‌خاستگاه"],["powder","پودر"],["tea","چای"]].forEach(([v,l])=>kind.add(new Option(l,v)));
    const list=add(catalog,"div","taj-products-grid");
    const renderCatalog=()=>{
      list.replaceChildren();
      const q=normalizeSearch(search.value);
      const filtered=products.filter(p=>{
        const text=normalizeSearch(Object.values(p).join(" "));
        return (!q||text.includes(q))&&(!group.value||p.group_code===group.value)&&(!kind.value||p.product_type===kind.value);
      });
      if(!filtered.length){add(list,"div","taj-products-empty","محصولی با این فیلتر پیدا نشد.");return;}
      filtered.forEach(p=>{
        const article=add(list,"article","taj-products-card");
        article.dataset.productId=String(p.id ?? p.sku ?? p.name ?? "");
        article.dataset.productName=String(p.name || "");
        article.dataset.productSku=String(p.sku || "");
        const open=add(article,"button","taj-products-card-open");
        open.type="button";
        add(open,"strong","taj-products-card-name",p.name||"محصول بدون نام");
        const imageFrame=add(open,"span","taj-products-card-image");
        const imageValue=p.image_url||p.product_image_url||p.photo_url||p.image_path||p.image_uri||p.image||p.photo||"";
        const image=add(imageFrame,"img","taj-products-card-photo");
        image.loading="lazy";image.alt="تصویر "+(p.name||"محصول");
        const fallbackPhoto="./assets/products.svg";
        if(typeof imageValue==="string"&&imageValue.trim()&&!/^javascript:/i.test(imageValue)){
          image.src=imageValue;
          image.addEventListener("error",()=>{image.src=fallbackPhoto;image.classList.add("is-fallback-photo");},{once:true});
        }else{image.src=fallbackPhoto;image.classList.add("is-fallback-photo");}
        const specs=add(open,"span","taj-products-card-specs");
        const blend=[p.arabica_percent!=null?p.arabica_percent+"٪ عربیکا":null,p.robusta_percent!=null?p.robusta_percent+"٪ روبوستا":null].filter(Boolean).join(" / ");
        [["گروه",p.group_code],["نوع",p.product_type],["ترکیب",blend||"ثبت نشده"],["کد",p.sku]].filter(x=>x[1]).forEach(([label,value])=>{
          const line=add(specs,"span","taj-products-card-spec-line");add(line,"small","",label);add(line,"b","",String(value));
        });
        const currentPrice=prices.filter(price=>String(price.product_id)===String(p.id)&&(price.is_current===true||/true|بله/i.test(String(price.is_current||"")))).sort((x,y)=>String(y.effective_from||"").localeCompare(String(x.effective_from||"")))[0];
        const priceLabel=currentPrice?Number(currentPrice.price||0).toLocaleString("fa-IR")+" "+(currentPrice.currency||""):"قیمت ثبت نشده";
        add(open,"span","taj-products-card-price",priceLabel);
        open.addEventListener("click",()=>{selected=p;renderDossier();renderSpecs();renderHistory();show(1);});
        const actions=add(article,"div","taj-products-card-actions");
        const pencil=add(actions,"button","ghost taj-products-icon-button","✎");pencil.type="button";pencil.title="ویرایش مشخصات همین محصول";pencil.setAttribute("aria-label","ویرایش "+(p.name||"محصول"));pencil.addEventListener("click",()=>openEditor(p,false));
        const disable=add(actions,"button","ghost taj-products-icon-button taj-products-disable","◐");disable.type="button";disable.title="ویرایش وضعیت محصول";disable.setAttribute("aria-label","ویرایش وضعیت "+(p.name||"محصول"));disable.addEventListener("click",()=>openEditor(p,true));

      });
    };
    [search,group,kind].forEach(el=>el.addEventListener(el===search?"input":"change",renderCatalog));
    renderCatalog();

    const facts=(p)=>[
      ["نام محصول",p?.name],["کد محصول",p?.sku],["گروه",p?.group_code],["نوع",p?.product_type],
      ["گونه",p?.species],["خاستگاه",p?.origin_name],["کشور مبدأ",p?.origin_country],
      ["عربیکا",p?.arabica_percent==null?"":p.arabica_percent+"٪"],["روبوستا",p?.robusta_percent==null?"":p.robusta_percent+"٪"],
      ["درجه",p?.grade],["واحد",p?.default_unit],["وضعیت",p?.is_active===false?"غیرفعال":"فعال"],["توضیحات",p?.description]
    ].filter(x=>x[1]!==null&&x[1]!==undefined&&x[1]!=="");
    const renderDossier=()=>{
      dossier.replaceChildren();panelTitle(dossier,"پرونده محصول",selected?.sku||"بدون کد");
      if(!selected){add(dossier,"p","taj-products-empty","ابتدا محصولی را از کاتالوگ انتخاب کن.");return;}
      const hero=add(dossier,"div","taj-products-detail-title");
      const productPhoto=add(hero,"img","taj-products-card-photo taj-products-detail-photo");
      productPhoto.alt="تصویر "+(selected.name||"محصول");
      const productImageValue=selected.image_url||selected.product_image_url||selected.photo_url||selected.image_path||selected.image_uri||selected.image||selected.photo||"";
      productPhoto.src=typeof productImageValue==="string"&&productImageValue.trim()&&!/^javascript:/i.test(productImageValue)?productImageValue:"./assets/products.svg";
      productPhoto.addEventListener("error",()=>{productPhoto.src="./assets/products.svg";productPhoto.classList.add("is-fallback-photo");},{once:true});
      hero.dataset.productId=String(selected.id||"");
      hero.dataset.visualKey="product:"+String(selected.id||selected.sku||selected.name||"");
      const info=add(hero,"div","");add(info,"h3","",selected.name||"محصول");add(info,"p","","شناسه: "+selected.id);
      const grid=add(dossier,"div","taj-products-facts");
      facts(selected).forEach(([k,v])=>{const f=add(grid,"div","taj-products-fact");add(f,"span","",k);add(f,"b","",String(v));});
      const actions=add(dossier,"div","taj-products-card-actions");
      const editBtn=add(actions,"button","primary","✎ ویرایش مشخصات");editBtn.type="button";editBtn.addEventListener("click",()=>openEditor(selected,false));
      const disableBtn=add(actions,"button","ghost taj-products-disable","⏻ غیرفعال‌کردن محصول");disableBtn.type="button";disableBtn.addEventListener("click",()=>openEditor(selected,true));
    };
    const renderSpecs=()=>{
      specs.replaceChildren();panelTitle(specs,"مشخصات فنی محصول");
      if(!selected){add(specs,"p","taj-products-empty","ابتدا محصولی از کاتالوگ انتخاب کن.");return;}
      const grid=add(specs,"div","taj-products-facts");
      facts(selected).filter(([k])=>!["نام محصول","کد محصول","توضیحات","وضعیت"].includes(k)).forEach(([k,v])=>{const f=add(grid,"div","taj-products-fact");add(f,"span","",k);add(f,"b","",String(v));});
    };
    panelTitle(edit,"ویرایش مشخصات محصول","انتخاب محصول و سپس ویرایش با مداد");
    const editSearch=add(edit,"input","taj-products-search");editSearch.type="search";editSearch.placeholder="جست‌وجوی محصول برای ویرایش…";
    const editList=add(edit,"div","taj-products-edit-list");
    const renderEditList=()=>{
      editList.replaceChildren();
      const q=normalizeSearch(editSearch.value);
      const matches=products.filter(p=>normalizeSearch(Object.values(p).join(" ")).includes(q));
      if(!matches.length){add(editList,"p","taj-products-empty","محصولی برای ویرایش پیدا نشد.");return;}
      matches.forEach(p=>{
        const item=add(editList,"article","taj-products-edit-item");
        const details=add(item,"div","");
        add(details,"strong","",p.name||"محصول بدون نام");
        add(details,"small","",(p.sku||"بدون کد")+" · "+(p.group_code||"—")+" · "+(p.product_type||"—"));
        const pencil=add(item,"button","ghost taj-products-icon-button","✎");
        pencil.type="button";pencil.title="ویرایش مشخصات این محصول";
        pencil.addEventListener("click",()=>openEditor(p,false));
      });
    };
    editSearch.addEventListener("input",renderEditList);
    renderEditList();

    const renderHistory=()=>{
      history.replaceChildren();panelTitle(history,"تاریخچه قیمت",selected?.name||"تمام محصولات");
      const relevant=selected?prices.filter(p=>String(p.product_id)===String(selected.id)):prices;
      if(!relevant.length){add(history,"p","taj-products-empty","نسخه قیمتی برای این محصول ثبت نشده است.");return;}
      relevant.slice().sort((a,b)=>String(b.effective_from||"").localeCompare(String(a.effective_from||""))).forEach(p=>{
        const row=add(history,"article","taj-products-price-row");
        add(row,"b","",Number(p.price||0).toLocaleString("fa-IR")+" "+(p.currency||""));
        add(row,"span","",(p.price_label||"قیمت")+" · "+(p.unit||"")+" · "+jalaliDate(p.effective_from));
        if(p.is_current===true||/true|بله/i.test(String(p.is_current||"")))add(row,"em","","قیمت جاری");
      });
      add(history,"p","taj-products-safety","سوابق قیمت نگهداری می‌شوند؛ قیمت قبلی بازنویسی یا حذف نمی‌شود.");
    };
    renderDossier();renderSpecs();renderHistory();

    // Move the existing confirmed-create form into the selected in-place view.
    panelTitle(create,"ثبت محصول جدید","فرم ثبت در همین صفحه");
    create.append(productForm);
    // Keep source tables available for data-backed editing, but out of the user's normal flow.
    productTable.classList.add("taj-products-source-table");
    if(priceTable)priceTable.classList.remove("taj-products-source-table");
    if(priceForm){panelTitle(priceVersions,"ثبت نسخه جدید قیمت");priceVersions.append(priceForm);}
    if(priceTable)priceVersions.append(priceTable);
    panelTitle(missionPanel,"برنامه‌ریزی مأموریت و یادآورها","مهلت، خروجی مورد انتظار و پیگیری");
    if(missionForm)missionPanel.append(missionForm);
    if(notificationCenter)missionPanel.append(notificationCenter);
    if(!missionForm)add(missionPanel,"p","taj-products-safety","فرم مأموریت در این نشست قابل دسترسی نیست؛ هیچ داده‌ای ساخته نمی‌شود.");
    panelTitle(executionPanel,"ثبت گزارش اجرا و پیگیری","پیشرفت، مانع، نتیجه و اقدام بعدی");
    if(executionReport)executionPanel.append(executionReport);
    if(!executionReport)add(executionPanel,"p","taj-products-safety","فرم گزارش اجرا در این نشست قابل دسترسی نیست.");
    if(priceForm?.querySelector("h3"))priceForm.querySelector("h3").textContent="فرم ثبت نسخه جدید قیمت";
    if(priceTable?.querySelector("h3"))priceTable.querySelector("h3").textContent="فهرست نسخه‌های قیمت";

    const openEditor=(product,deactivate)=>{
      edit.replaceChildren();panelTitle(edit,deactivate?"غیرفعال‌کردن محصول":"ویرایش مشخصات محصول",product?.name||"");
      const buttons=[...productTable.querySelectorAll("button")];
      const index=products.findIndex(p=>String(p.id)===String(product.id));
      const trigger=buttons.find(b=>b.textContent.trim()==="ویرایش ردیف "+(index+1));
      if(!trigger){add(edit,"p","taj-products-safety","ویرایش از مسیر امن برای این حساب فعال نیست یا مجوز ویرایش محصولات در Workflow وجود ندارد.");show(5);return;}
      productTable.querySelector(".operational-editor")?.remove();
      trigger.click();
      const editor=productTable.querySelector(".operational-editor");
      if(!editor){add(edit,"p","taj-products-safety","فرم ویرایش ساخته نشد؛ عملیات ذخیره اجرا نشده است.");show(5);return;}
      edit.append(editor);
      const form=editor.querySelector("form");
      const statusField=form?.querySelector('input[name="is_active"]')?.closest(".form-field");
      if(deactivate){
        form?.querySelectorAll(".form-field").forEach(field=>{field.style.display=field===statusField?"grid":"none";});
        const heading=editor.querySelector("h3");if(heading)heading.textContent="ویرایش وضعیت محصول";
        const note=editor.querySelector(".message");if(note)note.textContent="وضعیت فعلی را فعال یا غیرفعال کن. ابتدا پیش‌نمایش را ببین و سپس تأیید نهایی را بزن.";
      }
      show(5);
    };
    // Variant builder remains preview-only until a dedicated, verified persistence contract exists.
    panelTitle(variants,"سازنده تنوع محصول","پیش‌نمایش بدون ذخیره");
    add(variants,"p","taj-products-safety","تنوع‌ساز در این مرحله فقط سازگاری محصول پایه، روش دم‌آوری، دانه/آسیاب و بسته‌بندی را بررسی می‌کند. ذخیرهٔ تنوع تا وجود قرارداد دیتابیس تأییدشده غیرفعال است.");
    const variantForm=add(variants,"div","taj-products-variant-form");
    const productSelect=add(variantForm,"select","");productSelect.add(new Option("انتخاب محصول پایه",""));products.forEach(p=>productSelect.add(new Option(p.name||"محصول",p.id)));
    const offer=add(variantForm,"select","");[["","نوع عرضه"],["special","ویژه"],["economy","اقتصادی"]].forEach(([v,l])=>offer.add(new Option(l,v)));
    const brewer=add(variantForm,"select","");[["","روش دم‌آوری"],["semi_espresso","اسپرسو نیمه‌صنعتی"],["industrial_espresso","اسپرسو صنعتی"],["moka","موکاپات"],["v60","V60"]].forEach(([v,l])=>brewer.add(new Option(l,v)));
    const form=add(variantForm,"select","");[["","حالت محصول"],["whole","دانه"],["ground","آسیاب‌شده"]].forEach(([v,l])=>form.add(new Option(l,v)));
    const weight=add(variantForm,"input","");weight.placeholder="وزن و بسته‌بندی";
    const preview=add(variants,"pre","operational-preview hidden","");
    const previewBtn=add(variants,"button","ghost","پیش‌نمایش تنوع");previewBtn.type="button";
    previewBtn.addEventListener("click",()=>{
      const p=products.find(x=>String(x.id)===String(productSelect.value));
      if(!p||!offer.value||!brewer.value||!form.value||!weight.value.trim()){preview.textContent="همه گزینه‌های لازم را تکمیل کن.";preview.classList.remove("hidden");return;}
      const allowed=offer.value==="special"?["semi_espresso","moka","v60"]:["industrial_espresso","semi_espresso","moka","v60"];
      let error=!allowed.includes(brewer.value)?"روش دم‌آوری با نوع عرضه سازگار نیست.":brewer.value==="v60"&&(Number(p.arabica_percent)!==100||form.value!=="whole")?"V60 فقط برای ۱۰۰٪ عربیکا و به‌صورت دانه کامل مجاز است.":null;
      preview.textContent=error||JSON.stringify({product_id:p.id,product_name:p.name,offer_type:offer.value,brewer:brewer.value,form:form.value,packaging:weight.value.trim(),persistence:"preview_only"},null,2);
      preview.classList.remove("hidden");
    });
    // The top-level cards are the only default view. No form is left underneath the menu.
    panels.forEach(p=>p.classList.add("hidden"));
    menu.classList.remove("hidden");
    for(const node of [...root.children]){
      if(node===shell||node===productTable)continue;
      node.classList.add("taj-products-auxiliary-hidden");
    }
    root.dataset.workspaceNavigation="single-surface-v2";
    root.prepend(shell);
  };
  const observer=new MutationObserver(enhance);
  observer.observe(root,{childList:true,subtree:true,attributes:true,attributeFilter:["data-rows"]});
  enhance();
})();