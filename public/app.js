import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0/+esm";

const SUPABASE_URL = "https://lfzpyxfpktkpoemsivyj.supabase.co";
const SUPABASE_PUBLISHABLE_KEY = "sb_publishable_Fp0EjfWghuJWp9S_kbBrIA_czJOMBHZ";
const API_FUNCTION = "alfa-dragon-api";
const PRODUCTION_AUTH_REDIRECT = "https://armanprok0099-star.github.io/Alfa_dragon/";
const AUTH_REDIRECT_ORIGINS = new Set([
  "https://armanprok0099-star.github.io"
]);
function resolveAuthRedirectUrl() {
  const current = new URL(window.location.href);
  if (!AUTH_REDIRECT_ORIGINS.has(current.origin)) return PRODUCTION_AUTH_REDIRECT;
  current.search = "";
  current.hash = "";
  return new URL("./", current).href;
}
const EXPECTED_ROOTS = ["taj", "alfa", "growth", "smart"];
const REGISTRY_CACHE_KEY = "alfa-dragon-registry-2026-12-20-r1";
const NAVIGATION_STATE_KEY = "alfa-dragon-navigation-state-v1";
const TAJ_VISUAL_DEFAULTS={background:"#FF7417",silver:"#777F89",pink:"#FF168D",font:"condensed",outline:"thick",glow:"high",mark:"dragon"};
const TAJ_VISUAL_STORAGE_KEY="alfa-dragon-taj-visual-v1";
function readTajVisualSettings(){
  try{return {...TAJ_VISUAL_DEFAULTS,...JSON.parse(localStorage.getItem(TAJ_VISUAL_STORAGE_KEY)||"{}")};}
  catch(_){return {...TAJ_VISUAL_DEFAULTS};}
}
function applyTajVisualSettings(settings=readTajVisualSettings()){
  const root=document.documentElement;
  root.style.setProperty("--taj-bg",settings.background);
  root.style.setProperty("--taj-silver",settings.silver);
  root.style.setProperty("--taj-pink",settings.pink);
  root.dataset.tajFont=settings.font;
  root.dataset.tajOutline=settings.outline;
  root.dataset.tajGlow=settings.glow;
  root.dataset.tajMark=settings.mark;
}
function renderTajVisualSettingsControl(content){
  if(!content||content.querySelector(".taj-visual-settings-trigger"))return;
  const trigger=make("button","ghost taj-visual-settings-trigger","تنظیم ظاهر و نشان");
  trigger.type="button";
  trigger.addEventListener("click",()=>{
    const current=readTajVisualSettings();
    const dialog=document.createElement("dialog");
    dialog.className="taj-visual-settings-dialog";
    dialog.dir="rtl";
    const choices=[
      ["background","پس‌زمینه",[["#FFFFFF","سفید"],["#F5F1EA","مرواریدی"],["#FFD0A3","نارنجی ملایم"],["#FF9B35","نارنگی"],["#FF7417","نارنگی درخشان"],["#C94E16","نارنجی سوخته"]]],
      ["silver","کارت نقره‌ای",[["#E8EDF2","کروم روشن"],["#DCE8EF","یخی"],["#C8C9CE","پلاتینی"],["#AEB7C1","نقره‌ای مایع"],["#777F89","نقره‌ای دودی"]]],
      ["pink","حاشیه نئونی",[["#FF36C7","صورتی نئونی"],["#FF168D","صورتی داغ"],["#D85C9B","رز متالیک"],["#FFA6D8","صورتی یخی"],["#D000A8","سرخابی"]]],
      ["font","فونت",[["condensed","فشرده"],["heavy","سنگین"],["modern","مدرن"],["classic","کلاسیک"]]],
      ["outline","دورخط مشکی",[["thin","نازک"],["medium","متوسط"],["thick","ضخیم"]]],
      ["glow","شدت نئون",[["low","کم"],["medium","متوسط"],["high","زیاد"]]],
      ["mark","نشان",[["dragon","اژدهای نمادین"],["monogram","مونوگرام AD"],["geometric","اژدهای هندسی"]]]
    ];
    const heading=document.createElement("header");heading.innerHTML="<strong>شخصی‌سازی ظاهر TAJ</strong><button type=\"button\" class=\"ghost\" data-close>×</button>";dialog.append(heading);
    const form=document.createElement("form");form.className="taj-visual-settings-form";
    choices.forEach(([key,label,options])=>{const wrap=document.createElement("label");wrap.textContent=label;const select=document.createElement("select");select.name=key;options.forEach(([value,text])=>{const option=document.createElement("option");option.value=value;option.textContent=text;select.append(option)});select.value=current[key];select.addEventListener("change",()=>{const next={...current,[key]:select.value};Object.assign(current,next);applyTajVisualSettings(next)});wrap.append(select);form.append(wrap)});
    const actions=document.createElement("div");actions.className="taj-visual-settings-actions";
    const save=document.createElement("button");save.type="submit";save.className="primary";save.textContent="ذخیره تنظیمات";
    const reset=document.createElement("button");reset.type="button";reset.className="ghost";reset.textContent="بازنشانی پیش‌فرض";
    actions.append(reset,save);form.append(actions);dialog.append(form);document.body.append(dialog);
    dialog.querySelector("[data-close]").addEventListener("click",()=>dialog.close());
    reset.addEventListener("click",()=>{Object.assign(current,TAJ_VISUAL_DEFAULTS);form.querySelectorAll("select").forEach(el=>el.value=current[el.name]);applyTajVisualSettings(current)});
    form.addEventListener("submit",event=>{event.preventDefault();form.querySelectorAll("select").forEach(el=>current[el.name]=el.value);localStorage.setItem(TAJ_VISUAL_STORAGE_KEY,JSON.stringify(current));applyTajVisualSettings(current);dialog.close();showMessage("تنظیمات ظاهری TAJ روی همین دستگاه ذخیره شد.")});
    dialog.addEventListener("close",()=>dialog.remove());dialog.showModal();
  });
  const back=content.querySelector(":scope > .orbit-back");
  if(back)back.after(trigger);else content.prepend(trigger);
}
applyTajVisualSettings();

const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, {
  auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true }
});

const $ = (id) => document.getElementById(id);
const state = { modules: [], workflows: [], session: null, bootstrap: null, requestId: 0, accessProfile: "full", isOrgOwner: false, passwordRecovery: false, focusMissionId: null, navigationPath: [], pendingTargetDialog: false, tajSalesFeaturesReady: false };


const CRM_DRAFT_DB_NAME = "alfa-dragon-local-workspace";
const CRM_DRAFT_STORE = "taj-crm-report-drafts";
const PDF_PERMISSION_STORE = "device-permissions";
let crmDraftDbPromise;
const workspaceSnapshotId=moduleKey=>"workspace:"+String(state.session?.user?.id||"anonymous")+":"+moduleKey;
function openCrmDraftDb() {
  if (!("indexedDB" in window)) return Promise.reject(new Error("INDEXEDDB_UNAVAILABLE"));
  if (crmDraftDbPromise) return crmDraftDbPromise;
  crmDraftDbPromise = new Promise((resolve,reject) => {
    const request = indexedDB.open(CRM_DRAFT_DB_NAME,2);
    request.onupgradeneeded = () => {
      const db=request.result;
      if(!db.objectStoreNames.contains(CRM_DRAFT_STORE)) db.createObjectStore(CRM_DRAFT_STORE,{keyPath:"id"});
      if(!db.objectStoreNames.contains(PDF_PERMISSION_STORE)) db.createObjectStore(PDF_PERMISSION_STORE,{keyPath:"id"});
    };
    request.onsuccess=()=>resolve(request.result);
    request.onerror=()=>reject(request.error||new Error("INDEXEDDB_OPEN_FAILED"));
    request.onblocked=()=>reject(new Error("INDEXEDDB_BLOCKED"));
  });
  return crmDraftDbPromise;
}
async function saveLocalCrmDraft(draft) {
  const db=await openCrmDraftDb();
  return new Promise((resolve,reject)=>{
    const tx=db.transaction(CRM_DRAFT_STORE,"readwrite");
    tx.objectStore(CRM_DRAFT_STORE).put(draft);
    tx.oncomplete=()=>resolve(draft);
    tx.onerror=()=>reject(tx.error||new Error("CRM_DRAFT_SAVE_FAILED"));
    tx.onabort=()=>reject(tx.error||new Error("CRM_DRAFT_SAVE_ABORTED"));
  });
}
async function readLocalCrmDraft(id) {
  try{
    const db=await openCrmDraftDb();
    const record=await new Promise((resolve,reject)=>{
      const tx=db.transaction(CRM_DRAFT_STORE,"readonly");
      const request=tx.objectStore(CRM_DRAFT_STORE).get(id);
      request.onsuccess=()=>resolve(request.result||null);
      request.onerror=()=>reject(request.error||new Error("CRM_DRAFT_READ_FAILED"));
    });
    if(record)return record;
  }catch(error){console.warn("Local draft lookup failed",error);}
  try{return JSON.parse(localStorage.getItem("alfa-dragon-crm-drafts-fallback")||"[]").find(item=>item.id===id)||null;}catch(_){return null;}
}
async function listLocalCrmDrafts(organizationId) {
  let records=[];
  try{
    const db=await openCrmDraftDb();
    records=await new Promise((resolve,reject)=>{
      const tx=db.transaction(CRM_DRAFT_STORE,"readonly");
      const request=tx.objectStore(CRM_DRAFT_STORE).getAll();
      request.onsuccess=()=>resolve(request.result||[]);
      request.onerror=()=>reject(request.error||new Error("CRM_DRAFT_READ_FAILED"));
    });
  }catch(error){console.warn("IndexedDB unavailable; checking local fallback",error);}
  try{
    const fallback=JSON.parse(localStorage.getItem("alfa-dragon-crm-drafts-fallback")||"[]");
    records=[...records,...fallback.filter(item=>!records.some(existing=>existing.id===item.id))];
  }catch(_){}
  return records.filter(item=>item.kind!=="workspace"&&(!organizationId||!item.organization_id||item.organization_id===organizationId)&&(!item.user_id||item.user_id===state.session?.user?.id))
    .sort((a,b)=>String(b.updated_at||"").localeCompare(String(a.updated_at||"")));
}
async function deleteLocalCrmDraft(id) {
  if(!id)return;
  try{
    const db=await openCrmDraftDb();
    await new Promise((resolve,reject)=>{
      const tx=db.transaction(CRM_DRAFT_STORE,"readwrite");
      tx.objectStore(CRM_DRAFT_STORE).delete(id);
      tx.oncomplete=()=>resolve(true);
      tx.onerror=()=>reject(tx.error||new Error("CRM_DRAFT_DELETE_FAILED"));
    });
  }catch(error){console.warn("IndexedDB draft deletion failed",error);}
  try{
    const key="alfa-dragon-crm-drafts-fallback";
    localStorage.setItem(key,JSON.stringify(JSON.parse(localStorage.getItem(key)||"[]").filter(item=>item.id!==id)));
  }catch(_){}
}

function workspaceDraftMetadata(moduleKey,controls) {
  const values=controls.map(el=>({
    name:String(el.name||"").toLowerCase(),
    value:String(el.tagName==="SELECT"?(el.selectedOptions?.[0]?.textContent||el.value||""):el.value||"").trim(),
    label:String(el.closest("label")?.innerText||el.getAttribute("aria-label")||"").trim()
  })).filter(item=>item.value);
  const find=(pattern)=>values.find(item=>pattern.test(item.name+" "+item.label))?.value||"";
  const customer=find(/customer|cafe|client|مشتری|کافه/);
  const product=find(/product|sku|محصول|کد کالا/);
  const date=find(/date|تاریخ/);
  const fallback=find(/(^|\s)name|نام/);
  const title=customer||product||fallback||moduleKey.split(".").slice(-1)[0]||"فرم";
  return {title:String(title).slice(0,70),customer,product,date};
}
function renderWorkspaceDraftControl(moduleKey,root,record=null) {
  if(!root||moduleKey==="taj.crm")return;
  let wrap=root.querySelector(":scope > .workspace-draft-access");
  if(!wrap){wrap=document.createElement("div");wrap.className="workspace-draft-access";const back=root.querySelector(":scope > .orbit-back");if(back)back.after(wrap);else root.prepend(wrap);}
  wrap.replaceChildren();
  const button=document.createElement("button");
  button.type="button";button.className="workspace-draft-button";
  const meta=record?.metadata||{};
  const rawDate=meta.date||record?.updated_at||"";
  let dateLabel="";
  if(rawDate){
    const parsed=new Date(rawDate);
    dateLabel=Number.isNaN(parsed.getTime())?String(rawDate):new Intl.DateTimeFormat("fa-IR-u-ca-persian",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).format(parsed);
  }
  const label=record
    ? "پیش‌نویس • "+(meta.title||moduleKey)+(dateLabel?" • "+dateLabel:"")
    : "پیش‌نویس • ذخیره خودکار فعال";
  button.textContent=label;
  button.setAttribute("aria-label",record?"بازگردانی "+label:"ذخیره پیش‌نویس فرم");
  button.addEventListener("click",async()=>{
    if(record){
      const restored=await loadWorkspaceFormSnapshot(moduleKey,root);
      if(restored)showMessage("پیش‌نویس "+(meta.title||"فرم")+" بازیابی شد.");
      else showMessage("بازیابی پیش‌نویس ممکن نشد؛ فرم را بررسی کن.");
    }else{
      const saved=await saveWorkspaceFormSnapshot(moduleKey,root);
      showMessage(saved?"پیش‌نویس روی همین دستگاه ذخیره شد.":"هنوز فیلد قابل ذخیره‌ای در فرم وجود ندارد.");
    }
  });
  wrap.append(button);
}
async function saveWorkspaceFormSnapshot(moduleKey,root) {
  if(!moduleKey||moduleKey==="taj.crm"||!root?.querySelectorAll)return false;
  const controls=[...root.querySelectorAll("input[name],textarea[name],select[name]")]
    .filter(el=>!["password","file","hidden","submit","button","reset"].includes(String(el.type||"").toLowerCase()));
  if(!controls.length)return false;
  // Stable name/occurrence keys prevent inserted controls from shifting restored values.
  const occurrences=new Map();
  const fields=controls.map(el=>{
    const occurrence=occurrences.get(el.name)||0;
    occurrences.set(el.name,occurrence+1);
    return {
      key:el.name+"#"+occurrence,type:el.type||el.tagName.toLowerCase(),
      value:el.type==="checkbox"||el.type==="radio"?Boolean(el.checked):el.value
    };
  });
  const metadata=workspaceDraftMetadata(moduleKey,controls);
  const record={id:workspaceSnapshotId(moduleKey),kind:"workspace",module_key:moduleKey,field_key_version:2,updated_at:new Date().toISOString(),metadata,fields};
  try{
    await saveLocalCrmDraft(record);
    renderWorkspaceDraftControl(moduleKey,root,record);
    return true;
  }catch(error){console.warn("Workspace draft persistence failed",error);return false;}
}
async function deleteWorkspaceFormSnapshot(moduleKey) {
  if(!moduleKey)return;
  try{
    const db=await openCrmDraftDb();
    await new Promise((resolve,reject)=>{
      const tx=db.transaction(CRM_DRAFT_STORE,"readwrite");
      tx.objectStore(CRM_DRAFT_STORE).delete(workspaceSnapshotId(moduleKey));
      tx.oncomplete=()=>resolve(true);
      tx.onerror=()=>reject(tx.error||new Error("WORKSPACE_DRAFT_DELETE_FAILED"));
    });
  }catch(error){console.warn("Workspace draft cleanup failed",error);}
}
let workspaceRestoreSuppressedFor=null;
const restoredWorkspaceDraftControls=new WeakSet();
async function loadWorkspaceFormSnapshot(moduleKey,root) {
  if(!moduleKey||moduleKey==="taj.crm"||!root?.querySelectorAll)return false;
  try{
    const db=await openCrmDraftDb();
    const record=await new Promise((resolve,reject)=>{
      const tx=db.transaction(CRM_DRAFT_STORE,"readonly");
      const request=tx.objectStore(CRM_DRAFT_STORE).get(workspaceSnapshotId(moduleKey));
      request.onsuccess=()=>resolve(request.result||null);
      request.onerror=()=>reject(request.error);
    });
    if(!record)return false;
    const controls=[...root.querySelectorAll("input[name],textarea[name],select[name]")]
      .filter(el=>!["password","file","hidden","submit","button","reset"].includes(String(el.type||"").toLowerCase()));
    if(record.field_key_version===2){
      const byKey=new Map(),occurrences=new Map();
      controls.forEach(el=>{
        const occurrence=occurrences.get(el.name)||0;
        occurrences.set(el.name,occurrence+1);
        byKey.set(el.name+"#"+occurrence,el);
      });
      record.fields.forEach(saved=>{
        const el=byKey.get(saved.key);
        if(!el||restoredWorkspaceDraftControls.has(el))return;
        if(el.type==="checkbox"||el.type==="radio")el.checked=Boolean(saved.value);
        else el.value=saved.value??"";
        restoredWorkspaceDraftControls.add(el);
      });
    }else{
      record.fields.forEach(saved=>{
        const match=saved.key.match(/^(.*)#(\d+)$/);if(!match)return;
        const el=controls[Number(match[2])];
        if(!el||el.name!==match[1]||restoredWorkspaceDraftControls.has(el))return;
        if(el.type==="checkbox"||el.type==="radio")el.checked=Boolean(saved.value);
        else el.value=saved.value??"";
        restoredWorkspaceDraftControls.add(el);
      });
    }
    return true;
  }catch(error){console.warn("Workspace draft restore failed",error);return false;}
}
let workspaceSnapshotTimer=null;
function scheduleWorkspaceFormSnapshot(){
  const moduleKey=$("module-panel")?.dataset.moduleKey;
  const root=$("module-content");
  if(!moduleKey||moduleKey==="taj.crm"||!root)return;
  if(workspaceSnapshotTimer)clearTimeout(workspaceSnapshotTimer);
  workspaceSnapshotTimer=setTimeout(()=>{void saveWorkspaceFormSnapshot(moduleKey,root);},250);
}
document.addEventListener("input",event=>{if(event.target?.closest?.("#module-content"))scheduleWorkspaceFormSnapshot();});
document.addEventListener("change",event=>{if(event.target?.closest?.("#module-content"))scheduleWorkspaceFormSnapshot();});
document.addEventListener("visibilitychange",()=>{
  if(document.visibilityState==="hidden"){
    const moduleKey=$("module-panel")?.dataset.moduleKey;
    if(moduleKey&&moduleKey!=="taj.crm")void saveWorkspaceFormSnapshot(moduleKey,$("module-content"));
  }
});
window.addEventListener("pagehide",()=>{
  const moduleKey=$("module-panel")?.dataset.moduleKey;
  if(moduleKey&&moduleKey!=="taj.crm")void saveWorkspaceFormSnapshot(moduleKey,$("module-content"));
});


let pdfDirectoryHandleCache=null;
let pdfDirectoryPermissionCache="unknown";
async function readPdfDirectoryRecord(){
  try{
    const db=await openCrmDraftDb();
    return await new Promise(resolve=>{
      const tx=db.transaction(PDF_PERMISSION_STORE,"readonly");
      const req=tx.objectStore(PDF_PERMISSION_STORE).get("pdf-download-directory");
      req.onsuccess=()=>resolve(req.result||null);req.onerror=()=>resolve(null);
    });
  }catch(_){return null;}
}
async function savePdfDirectoryRecord(handle){
  const db=await openCrmDraftDb();
  return new Promise((resolve,reject)=>{
    const tx=db.transaction(PDF_PERMISSION_STORE,"readwrite");
    tx.objectStore(PDF_PERMISSION_STORE).put({id:"pdf-download-directory",handle,updated_at:new Date().toISOString()});
    tx.oncomplete=()=>resolve(true);tx.onerror=()=>reject(tx.error||new Error("ذخیره مجوز پوشه ناموفق بود."));
    tx.onabort=()=>reject(tx.error||new Error("ذخیره مجوز پوشه لغو شد."));
  });
}
async function refreshPdfDirectoryAccess(statusElement){
  const record=await readPdfDirectoryRecord();
  const handle=record?.handle||null;
  if(!handle){
    pdfDirectoryHandleCache=null;pdfDirectoryPermissionCache="missing";
    if(statusElement)statusElement.textContent=typeof window.showDirectoryPicker==="function"
      ?"برای ذخیره در یک پوشه ثابت، یک‌بار «تنظیم پوشه ذخیره» را انتخاب کن؛ در غیر این صورت مرورگر برای هر فایل مقصد جداگانه می‌پرسد."
      :"این مرورگر مجوز یک‌باره پوشه را پشتیبانی نمی‌کند؛ برای هر فایل از انتخاب‌گر دانلود یا نمایشگر PDF استفاده می‌شود.";
    return {handle:null,permission:"missing"};
  }
  try{
    const permission=typeof handle.queryPermission==="function"?await handle.queryPermission({mode:"readwrite"}):"prompt";
    pdfDirectoryHandleCache=handle;pdfDirectoryPermissionCache=permission;
    if(statusElement)statusElement.textContent=permission==="granted"
      ?"دسترسی این دستگاه به پوشه ذخیره فعال است؛ پیش از هر ذخیره، تأیید جداگانه نمایش داده می‌شود."
      :"پوشه ذخیره قبلاً انتخاب شده، اما مجوز نوشتن فعال نیست؛ هنگام ذخیره دوباره اجازه گرفته می‌شود.";
    return {handle,permission};
  }catch(_){
    pdfDirectoryHandleCache=null;pdfDirectoryPermissionCache="unavailable";
    if(statusElement)statusElement.textContent="وضعیت مجوز پوشه قابل بررسی نیست؛ از انتخاب‌گر ذخیره مرورگر استفاده کن.";
    return {handle:null,permission:"unavailable"};
  }
}
async function choosePdfDownloadDirectory(dialog){
  const status=dialog.querySelector("#ad-pdf-permission-status");
  if(typeof window.showDirectoryPicker!=="function"){
    status.textContent="این مرورگر دسترسی یک‌باره به پوشه را پشتیبانی نمی‌کند. برای هر فایل از انتخاب‌گر دانلود استفاده کن؛ اگر دانلود بی‌صدا مسدود شد، در تنظیمات مرورگر بخش Downloads گزینه Ask where to save files را فعال کن.";
    return;
  }
  try{
    const handle=await window.showDirectoryPicker({id:"alfa-dragon-pdf-downloads",mode:"readwrite"});
    const permission=await handle.requestPermission({mode:"readwrite"});
    if(permission!=="granted")throw new Error("مجوز نوشتن در پوشه داده نشد.");
    await savePdfDirectoryRecord(handle);
    pdfDirectoryHandleCache=handle;pdfDirectoryPermissionCache="granted";
    status.textContent="پوشه ذخیره برای همین دستگاه ثبت شد. هر بار دانلود، تأیید جداگانه می‌گیری.";
  }catch(error){
    if(error.name==="AbortError")status.textContent="انتخاب پوشه لغو شد؛ هیچ فایلی ذخیره نشد.";
    else status.textContent="دسترسی پوشه تنظیم نشد: "+(error.message||"خطای نامشخص")+"؛ می‌توانی از انتخاب‌گر دانلود استفاده کنی.";
  }
}
function safePdfFilename(value){
  const name=String(value||"alfa-dragon-report.pdf").replace(/[\\/:*?"<>|]+/g,"-").replace(/[. ]+$/g,"").slice(0,120);
  return name.toLowerCase().endsWith(".pdf")?name:name+".pdf";
}
async function uniquePdfFilename(directory,filename){
  const dot=filename.lastIndexOf(".");
  const stem=dot>0?filename.slice(0,dot):filename;
  const extension=dot>0?filename.slice(dot):".pdf";
  for(let i=0;i<1000;i++){
    const candidate=i===0?filename:`${stem} (${i})${extension}`;
    try{await directory.getFileHandle(candidate);}
    catch(error){if(error?.name==="NotFoundError")return candidate;throw error;}
  }
  return `${stem}-${Date.now()}${extension}`;
}
async function configurePdfDownload({dialog,signedUrl,filename,status,open,save}){
  const safeName=safePdfFilename(filename);
  const permissionStatus=dialog.querySelector("#ad-pdf-permission-status");
  const setFolder=dialog.querySelector("#ad-pdf-set-folder");
  setFolder.onclick=()=>void choosePdfDownloadDirectory(dialog);
  void refreshPdfDirectoryAccess(permissionStatus);
  save.onclick=async()=>{
    save.disabled=true;
    try{
      let directory=pdfDirectoryHandleCache;
      let permission=pdfDirectoryPermissionCache;
      if(directory&&permission!=="granted"&&typeof directory.requestPermission==="function"){
        permission=await directory.requestPermission({mode:"readwrite"});
        pdfDirectoryPermissionCache=permission;
        if(permission!=="granted"){pdfDirectoryHandleCache=null;directory=null;}
      }
      let fileHandle=null;
      if(typeof window.showSaveFilePicker==="function"){
        const dot=safeName.lastIndexOf(".");
        const uniqueSuffix=window.crypto?.randomUUID?.().slice(0,8)||Math.random().toString(36).slice(2,10);
        const uniqueName=directory&&permission==="granted"
          ? await uniquePdfFilename(directory,safeName)
          : (dot>0?safeName.slice(0,dot):safeName)+"-"+Date.now()+"-"+uniqueSuffix+".pdf";
        fileHandle=await window.showSaveFilePicker({
          suggestedName:uniqueName,
          ...(directory&&permission==="granted"?{startIn:directory}:{}),
          types:[{description:"سند PDF",accept:{"application/pdf":[".pdf"]}}]
        });
      }else if(directory&&permission==="granted"){
        if(!window.confirm("فایل «"+safeName+"» در پوشه‌ای که قبلاً برای این دستگاه انتخاب کرده‌ای ذخیره شود؟"))return;
        const uniqueName=await uniquePdfFilename(directory,safeName);
        fileHandle=await directory.getFileHandle(uniqueName,{create:true});
      }else{
        if(!window.confirm("برای دریافت فایل PDF، نمایشگر فایل در برگه جدید باز شود؟"))return;
        const viewer=window.open(signedUrl,"_blank");
        if(viewer){viewer.opener=null;status.textContent="نمایشگر PDF باز شد؛ از گزینه دانلود آن برای ذخیره در دستگاه استفاده کن.";}
        else status.textContent="مرورگر اجازه باز کردن برگه جدید را نداد؛ لینک بازکردن PDF را بزن و از نمایشگر ذخیره کن.";
        return;
      }
      const response=await fetch(signedUrl,{cache:"no-store",credentials:"omit"});
      if(!response.ok)throw new Error("دریافت فایل PDF ناموفق بود (HTTP "+response.status+").");
      const blob=await response.blob();
      const signature=new TextDecoder().decode(await blob.slice(0,5).arrayBuffer());
      if(signature!=="%PDF-")throw new Error("فایل دریافتی PDF معتبر نیست.");
      const writable=await fileHandle.createWritable();
      await writable.write(blob);await writable.close();
      status.textContent="فایل PDF با نام "+(fileHandle.name||safeName)+" در دستگاه ذخیره شد.";
    }catch(error){
      if(error.name==="AbortError")status.textContent="ذخیره‌سازی توسط کاربر لغو شد؛ هیچ فایل جدیدی ذخیره نشد.";
      else{
        open.hidden=false;
        status.textContent="ذخیره مستقیم انجام نشد. لینک بازکردن PDF را بزن و از نمایشگر گزینه دانلود را انتخاب کن. "+(error.message||"");
      }
    }finally{save.disabled=false;}
  };
}

function setConnection(label, ok = false) {
  $("connection").lastChild.textContent = " " + label;
  $("connection").querySelector("i").style.background = ok ? "#65b88b" : "#b58b52";
}
function showMessage(message) { $("global-message").textContent = message || ""; }
function safeText(value) { return typeof value === "string" ? value : ""; }

function isDateField(key) {
  const k=String(key).toLowerCase();
  return k==="date" || k.endsWith("_date") || k.endsWith("_at") || k.endsWith("_on") || k.endsWith("_until") || k.endsWith("_deadline") || k==="deadline";
}
function formatPersianDate(value, includeTime=null) {
  if(value===null || value===undefined || value==="") return "—";
  const raw=String(value).trim();
  const hasTime=includeTime===null ? raw.includes("T") && raw.includes(":") : includeTime;
  const dateOnly=raw.length===10 && raw[4]==="-" && raw[7]==="-";
  const date=new Date(dateOnly ? raw+"T12:00:00+03:30" : raw);
  if(Number.isNaN(date.getTime())) return "تاریخ نامعتبر";
  const options={timeZone:"Asia/Tehran",calendar:"persian",numberingSystem:"arabext",year:"numeric",month:"2-digit",day:"2-digit"};
  if(hasTime){options.hour="2-digit";options.minute="2-digit";options.hourCycle="h23";}
  return new Intl.DateTimeFormat("fa-IR-u-ca-persian",options).format(date);
}
function formatFieldForUi(key,value) {
  if(value===null || value===undefined) return "—";
  if(isDateField(key) && (typeof value==="string" || typeof value==="number")) return formatPersianDate(value);
  return typeof value==="object" ? JSON.stringify(formatNestedDateValues(value)) : String(value);
}
function isoToJalaliInput(iso) {
  if(!/^\d{4}-\d{2}-\d{2}$/.test(String(iso||""))) return "";
  const d=new Date(iso+"T12:00:00+03:30");
  if(Number.isNaN(d.getTime())) return "";
  const parts=new Intl.DateTimeFormat("en-US-u-ca-persian-nu-latn",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).formatToParts(d);
  const p=Object.fromEntries(parts.map(x=>[x.type,x.value]));
  return (String(p.year).padStart(4,"0")+"/"+String(p.month).padStart(2,"0")+"/"+String(p.day).padStart(2,"0")).replace(/\d/g,d=>"۰۱۲۳۴۵۶۷۸۹"[Number(d)]);
}
function jalaliInputToIso(value) {
  const normalized=String(value||"").replace(/[۰-۹]/g,d=>"۰۱۲۳۴۵۶۷۸۹".indexOf(d)).replace(/[٠-٩]/g,d=>"٠١٢٣٤٥٦٧٨٩".indexOf(d)).trim();
  const match=normalized.match(/^(\d{4})[\/.-](\d{1,2})[\/.-](\d{1,2})$/);
  if(!match) return "";
  const jy=Number(match[1]), jm=Number(match[2]), jd=Number(match[3]);
  if(jy<1200||jy>1600||jm<1||jm>12||jd<1||jd>(jm<=6?31:jm<=11?30:30)) return "";
  const formatter=new Intl.DateTimeFormat("en-US-u-ca-persian-nu-latn",{timeZone:"UTC",year:"numeric",month:"2-digit",day:"2-digit"});
  const center=jy+621;
  for(let offset=-1;offset<=1;offset++){
    const cursor=new Date(Date.UTC(center+offset,0,1));
    const end=new Date(Date.UTC(center+offset+1,0,1));
    while(cursor<end){
      const p=Object.fromEntries(formatter.formatToParts(cursor).map(x=>[x.type,x.value]));
      if(Number(p.year)===jy&&Number(p.month)===jm&&Number(p.day)===jd) return cursor.toISOString().slice(0,10);
      cursor.setUTCDate(cursor.getUTCDate()+1);
    }
  }
  return "";
}
function isoToJalaliDateTimeInput(value) {
  if(!value) return "";
  const d=new Date(value);
  if(Number.isNaN(d.getTime())) return "";
  const parts=new Intl.DateTimeFormat("en-US-u-ca-persian-nu-latn",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit",hour:"2-digit",minute:"2-digit",hourCycle:"h23"}).formatToParts(d);
  const p=Object.fromEntries(parts.map(x=>[x.type,x.value]));
  return (String(p.year).padStart(4,"0")+"/"+String(p.month).padStart(2,"0")+"/"+String(p.day).padStart(2,"0")+" "+p.hour+":"+p.minute).replace(/\d/g,d=>"۰۱۲۳۴۵۶۷۸۹"[Number(d)]);
}
function jalaliDateTimeInputToIso(value) {
  const normalized=String(value||"").replace(/[۰-۹]/g,d=>"۰۱۲۳۴۵۶۷۸۹".indexOf(d)).replace(/[٠-٩]/g,d=>"٠١٢٣٤٥٦٧٨٩".indexOf(d)).trim();
  const match=normalized.match(/^(\d{4})[\/.-](\d{1,2})[\/.-](\d{1,2})[ T](\d{1,2}):(\d{2})$/);
  if(!match) throw new Error("تاریخ و ساعت شمسی نامعتبر است؛ قالب: سال/ماه/روز ساعت:دقیقه");
  const isoDate=jalaliInputToIso(match[1]+"/"+match[2]+"/"+match[3]);
  const hour=Number(match[4]),minute=Number(match[5]);
  if(!isoDate||hour>23||minute>59) throw new Error("تاریخ یا ساعت شمسی معتبر نیست.");
  const [year,month,day]=isoDate.split("-").map(Number);
  return new Date(Date.UTC(year,month-1,day,hour-3,minute-30)).toISOString();
}
function createJalaliDateInput(type, initialValue="") {
  const input=make("input","");
  input.type="text";
  input.inputMode="text";
  input.autocomplete="off";
  input.dataset.dateKind=type;
  input.placeholder=type==="datetime-local"?"۱۴۰۵/۰۹/۲۸ ۱۴:۳۰":"۱۴۰۵/۰۹/۲۸";
  input.setAttribute("aria-label",type==="datetime-local"?"تاریخ و ساعت شمسی به وقت تهران":"تاریخ شمسی");
  input.value=type==="datetime-local"?isoToJalaliDateTimeInput(initialValue):isoToJalaliInput(String(initialValue||"").slice(0,10));
  input.addEventListener("input",()=>input.setCustomValidity(""));
  input.addEventListener("change",()=>{
    if(!input.value.trim()){input.setCustomValidity("");return;}
    try{parseJalaliDateInput(input,type);input.setCustomValidity("");}
    catch(error){input.setCustomValidity(error.message);}
  });
  return input;
}
function attachJalaliCalendarPicker(input,wrap){
  const button=make("button","jalali-calendar-trigger","تقویم شمسی");
  button.type="button";button.setAttribute("aria-haspopup","dialog");button.setAttribute("aria-expanded","false");
  const pop=make("div","jalali-calendar-popover hidden");pop.setAttribute("role","dialog");pop.setAttribute("aria-label","انتخاب تاریخ شمسی");
  const persianParts=date=>{
    const p=Object.fromEntries(new Intl.DateTimeFormat("en-US-u-ca-persian-nu-latn",{timeZone:"UTC",year:"numeric",month:"numeric",day:"numeric"}).formatToParts(date).map(x=>[x.type,x.value]));
    return {year:Number(p.year),month:Number(p.month),day:Number(p.day)};
  };
  const monthStartFor=date=>{
    const cursor=new Date(Date.UTC(date.getUTCFullYear(),date.getUTCMonth(),date.getUTCDate(),12));
    for(let i=0;i<32;i++){if(persianParts(cursor).day===1)return cursor;cursor.setUTCDate(cursor.getUTCDate()-1);}
    return cursor;
  };
  const todayParts=Object.fromEntries(new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).formatToParts(new Date()).map(x=>[x.type,x.value]));
  const todayIso=todayParts.year+"-"+todayParts.month+"-"+todayParts.day;
  const initialIso=jalaliInputToIso(input.value)||todayIso;
  let monthStart=monthStartFor(new Date(initialIso+"T12:00:00Z"));
  const faNumber=value=>String(value).replace(/\d/g,d=>"۰۱۲۳۴۵۶۷۸۹"[Number(d)]);
  const render=()=>{
    pop.replaceChildren();
    const monthParts=persianParts(monthStart);
    const heading=make("div","jalali-calendar-heading");
    const previous=make("button","ghost jalali-calendar-nav","ماه قبل");previous.type="button";
    const next=make("button","ghost jalali-calendar-nav","ماه بعد");next.type="button";
    const monthLabel=make("strong","",new Intl.DateTimeFormat("fa-IR-u-ca-persian",{timeZone:"UTC",year:"numeric",month:"long"}).format(monthStart));
    previous.addEventListener("click",()=>{const probe=new Date(monthStart);probe.setUTCDate(probe.getUTCDate()-5);monthStart=monthStartFor(probe);render();});
    next.addEventListener("click",()=>{const probe=new Date(monthStart);probe.setUTCDate(probe.getUTCDate()+35);monthStart=monthStartFor(probe);render();});
    heading.append(previous,monthLabel,next);pop.append(heading);
    const week=make("div","jalali-calendar-weekdays");
    ["ش","ی","د","س","چ","پ","ج"].forEach(day=>week.append(make("span","",day)));
    pop.append(week);
    const grid=make("div","jalali-calendar-grid");
    const offset=(monthStart.getUTCDay()+1)%7;
    const selected=jalaliInputToIso(input.value);
    for(let i=0;i<42;i++){
      const day=new Date(monthStart);day.setUTCDate(monthStart.getUTCDate()+i-offset);
      const iso=day.toISOString().slice(0,10),parts=persianParts(day);
      const cell=make("button","jalali-calendar-day"+(parts.month===monthParts.month&&parts.year===monthParts.year?"":" is-outside")+(iso===selected?" is-selected":"")+(iso===todayIso?" is-today":""),faNumber(parts.day));
      cell.type="button";cell.disabled=parts.month!==monthParts.month||parts.year!==monthParts.year;
      cell.setAttribute("aria-label",new Intl.DateTimeFormat("fa-IR-u-ca-persian",{timeZone:"UTC",dateStyle:"full"}).format(day));
      cell.addEventListener("click",()=>{
        input.value=isoToJalaliInput(iso);input.setCustomValidity("");input.dispatchEvent(new Event("change",{bubbles:true}));
        pop.classList.add("hidden");button.setAttribute("aria-expanded","false");
      });
      grid.append(cell);
    }
    pop.append(grid);
    const footer=make("div","jalali-calendar-footer");
    const today=make("button","ghost","امروز");today.type="button";
    today.addEventListener("click",()=>{input.value=isoToJalaliInput(todayIso);input.setCustomValidity("");input.dispatchEvent(new Event("change",{bubbles:true}));pop.classList.add("hidden");button.setAttribute("aria-expanded","false");});
    footer.append(today,make("small","muted","تقویم بر اساس ساعت رسمی تهران"));
    pop.append(footer);
  };
  const toggle=()=>{const opening=pop.classList.contains("hidden");if(opening)render();pop.classList.toggle("hidden",!opening);button.setAttribute("aria-expanded",String(opening));};
  button.addEventListener("click",toggle);
  input.addEventListener("click",()=>{if(pop.classList.contains("hidden"))toggle();});
  input.addEventListener("change",()=>{const iso=jalaliInputToIso(input.value);if(iso)monthStart=monthStartFor(new Date(iso+"T12:00:00Z"));});
  wrap.append(button,pop);
}
function tehranDateAfterDays(days){
  const parts=Object.fromEntries(new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).formatToParts(new Date()).map(x=>[x.type,x.value]));
  const date=new Date(parts.year+"-"+parts.month+"-"+parts.day+"T12:00:00Z");
  date.setUTCDate(date.getUTCDate()+Number(days||0));
  return isoToJalaliInput(date.toISOString().slice(0,10));
}
function formatRecordPreview(record,fields) {
  const view={...record};
  for(const [key,meta] of Object.entries(fields||{})){
    if((meta.type==="date"||meta.type==="datetime-local")&&view[key]) view[key]=formatPersianDate(view[key],meta.type==="datetime-local");
  }
  return view;
}
function formatNestedDateValues(value) {
  if(Array.isArray(value)) return value.map(formatNestedDateValues);
  if(value&&typeof value==="object") return Object.fromEntries(Object.entries(value).map(([key,item])=>[key,isDateField(key)&&(typeof item==="string"||typeof item==="number")?formatPersianDate(item):formatNestedDateValues(item)]));
  return value;
}
function parseJalaliDateInput(input,type) {
  const value=String(input.value||"").trim();
  if(!value) return "";
  if(type==="datetime-local") return jalaliDateTimeInputToIso(value);
  const iso=jalaliInputToIso(value);
  if(!iso) throw new Error("تاریخ شمسی معتبر نیست؛ قالب: سال/ماه/روز");
  return iso;
}
function tehranDateTimeAfterDays(days) {
  const p=tehranParts();
  const d=new Date(Date.UTC(Number(p.year),Number(p.month)-1,Number(p.day)+Number(days),Number(p.hour),Number(p.minute)));
  const isoLocal=d.toISOString().slice(0,10)+"T"+String(d.getUTCHours()).padStart(2,"0")+":"+String(d.getUTCMinutes()).padStart(2,"0")+":00+03:30";
  return isoToJalaliDateTimeInput(isoLocal);
}
function make(tag, className, text) {
  const el = document.createElement(tag);
  if (className) el.className = className;
  if (text !== undefined) el.textContent = String(text);
  return el;
}

async function api(body) {
  const { data: sessionData, error: sessionError } = await supabase.auth.getSession();
  if (sessionError) throw new Error(sessionError.message);
  const token = sessionData.session?.access_token;
  if (!token) throw new Error("نشست معتبر پیدا نشد؛ دوباره وارد شو.");
  const { data, error } = await supabase.functions.invoke(API_FUNCTION, {
    body,
    headers: {
      Authorization: `Bearer ${token}`,
      apikey: SUPABASE_PUBLISHABLE_KEY
    }
  });
  if (error) throw new Error(error.message || "خطا در ارتباط با API");
  if (data?.error) {
    const err = new Error(data.error);
    err.code = data.code || data.error;
    err.details = data;
    throw err;
  }
  return data;
}


function detectDeviceRegistration(){
  const ua=navigator.userAgent||"";
  const isAndroid=/Android/i.test(ua);
  const isStandalone=window.matchMedia?.("(display-mode: standalone)").matches||window.navigator.standalone===true;
  const deviceType=isAndroid?(isStandalone?"android_pwa":"android_browser"):(isStandalone?"desktop_pwa":"desktop_web");
  const browserName=/Edg\//.test(ua)?"Edge":/Firefox\//.test(ua)?"Firefox":/Chrome\//.test(ua)?"Chrome":/Safari\//.test(ua)?"Safari":"Other";
  let identity=localStorage.getItem("alfa-dragon-device-identity");
  if(!identity){identity=crypto.randomUUID();localStorage.setItem("alfa-dragon-device-identity",identity);}
  return {identity,device_type:deviceType,browser_name:browserName,device_label:isAndroid?"Android device":isStandalone?"Desktop app":"Desktop browser",
    notification_permission:("Notification" in window)?Notification.permission:"unsupported",
    push_enabled:false,file_picker_supported:typeof window.showSaveFilePicker==="function",
    directory_picker_supported:typeof window.showDirectoryPicker==="function",device_model:isAndroid?(ua.match(/Android[^;)]*/)?.[0]||"Android"):"Desktop"};
}
async function registerCurrentDeviceForActiveOrganizations(overrides={}){
  if(!state.session?.user?.id)return {registered:false,reason:"no_session"};
  const device={...detectDeviceRegistration(),...overrides};
  if(overrides.push_enabled===undefined&&"serviceWorker" in navigator&&"PushManager" in window){
    try{
      const registration=await navigator.serviceWorker.getRegistration();
      device.push_enabled=!!(registration?.pushManager&&await registration.pushManager.getSubscription());
      device.notification_permission=("Notification" in window)?Notification.permission:"unsupported";
    }catch(_){}
  }
  const result=await api({...device,action:"device_register",module_key:"taj.crm"});
  if(result.registered)console.info("ALFA DRAGON device registration completed:",result.count);
  return result;
}
function base64UrlToUint8Array(value){
  const padding="=".repeat((4-value.length%4)%4);
  const base64=(value+padding).replace(/-/g,"+").replace(/_/g,"/");
  const raw=atob(base64),output=new Uint8Array(raw.length);
  for(let i=0;i<raw.length;i++)output[i]=raw.charCodeAt(i);
  return output;
}
async function enablePushForCurrentDevice(button){
  if(!state.session?.user?.id)throw new Error("ابتدا وارد حساب مدیر شو.");
  if(!("Notification" in window)||!("serviceWorker" in navigator)||!("PushManager" in window))throw new Error("این مرورگر اعلان وب Push را پشتیبانی نمی‌کند؛ از Chrome یا Edge به‌روز استفاده کن.");
  const oldText=button.textContent;button.disabled=true;button.textContent="در حال فعال‌سازی اعلان…";
  try{
    let permission=Notification.permission;
    if(permission==="default")permission=await Notification.requestPermission();
    if(permission!=="granted")throw new Error(permission==="denied"?"مجوز اعلان برای این سایت در مرورگر مسدود است؛ ابتدا آن را در تنظیمات سایت فعال کن.":"مجوز اعلان داده نشد.");
    const sw=await navigator.serviceWorker.register("./sw.js");
    const registration=await navigator.serviceWorker.ready;
    if(!registration.pushManager)throw new Error("سرویس Push در این دستگاه در دسترس نیست.");
    const config=await api({action:"push_public_config",module_key:"taj.crm"});
    if(!config.public_key)throw new Error("کلید عمومی اعلان دریافت نشد.");
    const subscription=await registration.pushManager.getSubscription()||await registration.pushManager.subscribe({userVisibleOnly:true,applicationServerKey:base64UrlToUint8Array(config.public_key)});
    const device=await registerCurrentDeviceForActiveOrganizations({notification_permission:"granted"});
    if(!device.registered||!device.devices?.length)throw new Error("دستگاه به سازمان فعال متصل نشد.");
    let saved=0;
    for(const item of device.devices){
      try{
        const result=await api({action:"push_register",module_key:"taj.crm",organization_id:item.organization_id,identity:detectDeviceRegistration().identity,subscription:subscription.toJSON()});
        if(!result.saved)throw new Error("ثبت اشتراک اعلان برای سازمان انجام نشد.");
        saved++;
      }catch(error){
        if(error.code==="ACTIVE_MANAGER_MEMBERSHIP_REQUIRED")continue;
        throw error;
      }
    }
    if(!saved)throw new Error("برای هیچ سازمان فعالی نقش مدیر، مدیرکل یا مالک ثبت نشده است.");
    button.textContent="اعلان این دستگاه فعال است";
    showMessage("اعلان Push برای این دستگاه و "+saved+" سازمان فعال شد. اعلان‌های زمان‌بندی‌شده حتی با بسته بودن صفحه نیز به دستگاه ارسال می‌شوند.");
    return {enabled:true,count:saved};
  }catch(error){button.textContent=oldText;throw error;}
  finally{button.disabled=false;}
}
function showApp(session) {
  if(state.passwordRecovery)return;
  state.session = session;
  state.accessProfile = session.user?.app_metadata?.dashboard_role === "taj_operator" ? "taj_operator" : "full";
  $("login-view").classList.add("hidden");
  $("app-view").classList.remove("hidden");
  $("logout").classList.remove("hidden");
  $("user-label").textContent = session.user?.email || "کاربر تأییدشده";
  setConnection("نشست احراز هویت‌شده", true);
  refreshTajOperatorInviteControl(session).catch(()=>{});
}
function showLogin() {
  state.passwordRecovery = false;
  $("login-form").classList.remove("hidden");
  $("password-recovery-view").classList.add("hidden");
  state.session = null;
  state.modules = [];
  state.workflows = [];
  state.bootstrap = null;
  $("login-view").classList.remove("hidden");
  $("app-view").classList.add("hidden");
  $("logout").classList.add("hidden");
  $("taj-operator-invite")?.classList.add("hidden");
  state.isOrgOwner = false;
  state.navigationPath = [];
  state.pendingTargetDialog = false;
  state.tajSalesFeaturesReady = false;
  try { localStorage.removeItem(NAVIGATION_STATE_KEY); } catch (_) {}
  setConnection("در انتظار ورود");
}


function navigationPathFor(moduleKey) {
  const path=[];
  let current=state.modules.find(item=>item.module_key===moduleKey);
  const seen=new Set();
  while(current&&!seen.has(current.module_key)){
    seen.add(current.module_key);path.unshift(current.module_key);
    current=current.parent_key?state.modules.find(item=>item.module_key===current.parent_key):null;
  }
  return path;
}
function persistNavigationState() {
  if(!state.session?.user?.id)return;
  try{
    localStorage.setItem(NAVIGATION_STATE_KEY,JSON.stringify({
      version:1,userId:state.session.user.id,path:state.navigationPath,
      scrollY:Math.max(0,Math.round(window.scrollY||0)),savedAt:Date.now()
    }));
  }catch(error){console.warn("ذخیره مسیر بازگشت ناموفق بود:",error);}
}
function setNavigationPath(moduleKey) {
  state.navigationPath=moduleKey?navigationPathFor(moduleKey):[];
  persistNavigationState();
}
function restoreNavigationState() {
  try{
    const saved=JSON.parse(localStorage.getItem(NAVIGATION_STATE_KEY)||"null");
    if(!saved||saved.version!==1||saved.userId!==state.session?.user?.id||
       !Array.isArray(saved.path)||!saved.path.length||Date.now()-Number(saved.savedAt||0)>30*86400000)return false;
    const valid=[];
    let parentKey=null;
    for(const key of saved.path){
      const item=state.modules.find(entry=>entry.module_key===key&&entry.is_enabled&&
        (parentKey===null?!entry.parent_key:entry.parent_key===parentKey));
      if(!item)break;
      valid.push(key);parentKey=key;
    }
    if(!valid.length)return false;
    state.navigationPath=valid;
    const destination=state.modules.find(item=>item.module_key===valid[valid.length-1]);
    const children=state.modules.some(item=>item.parent_key===destination.module_key&&item.is_enabled);
    let routeReady;
    if(children){renderModules(destination);routeReady=Promise.resolve();}
    else routeReady=openModule(destination).catch(error=>showMessage("بازیابی آخرین بخش ناموفق بود: "+error.message));
    const scrollY=Math.max(0,Number(saved.scrollY)||0);
    Promise.resolve(routeReady).finally(()=>window.setTimeout(()=>window.scrollTo({top:scrollY,behavior:"instant"}),250));
    return true;
  }catch(error){console.warn("بازیابی مسیر قبلی ناموفق بود:",error);return false;}
}
let navigationSaveTimer=0;
window.addEventListener("scroll",()=>{
  if(navigationSaveTimer)window.clearTimeout(navigationSaveTimer);
  navigationSaveTimer=window.setTimeout(()=>{navigationSaveTimer=0;persistNavigationState();},250);
},{passive:true});
window.addEventListener("pagehide",persistNavigationState);
document.addEventListener("visibilitychange",()=>{if(document.visibilityState==="hidden")persistNavigationState();});

function normalizeCommand(value) {
  return String(value || "").normalize("NFKC").toLocaleLowerCase("fa")
    .replace(/[يى]/g, "ی").replace(/ك/g, "ک")
    .replace(/ئ/g, "ی").replace(/ؤ/g, "و").replace(/[أإآٱ]/g, "ا").replace(/[ةۀ]/g, "ه")
    .replace(/[\u064B-\u065F\u0670]/g, "")
    .replace(/[\u200c\u200d\u200e\u200fـ]/g, "")
    .replace(/[،؛.!؟?]/g, " ")
    .replace(/\s+/g, " ").trim();
}
async function runQuickCommand(raw) {
  const command = normalizeCommand(raw);
  const result = $("command-result");
  if (!state.session) { result.textContent = "برای اجرای فرمان ابتدا وارد سامانه شو."; return; }
  if (!command) { result.textContent = "یک فرمان از فهرست تعریف‌شده وارد کن."; return; }
  const aliases = new Map([
    ["داشبورد", "home"], ["خانه", "home"], ["بازگشت به داشبورد", "home"],
    ["تازه سازی", "refresh"], ["تازهسازی", "refresh"], ["بروزرسانی", "refresh"], ["به روز رسانی", "refresh"], ["رفرش", "refresh"],
    ["taj", "taj"], ["تاج", "taj"], ["باز کردن تاج", "taj"],
    ["crm", "crm"], ["باز کردن crm", "crm"], ["بازکردن crm", "crm"], ["تاج crm", "crm"], ["مدیریت مشتریان", "crm"],
    ["تاریخچه بازدید", "history"], ["نمایش تاریخچه بازدید", "history"],
    ["گزارش بازدید جدید", "newvisit"], ["ثبت گزارش بازدید جدید", "newvisit"],
    ["alfa", "alfa"], ["باز کردن alfa", "alfa"], ["آلفا", "alfa"],
    ["growth", "growth"], ["باز کردن growth", "growth"], ["رشد", "growth"],
    ["smart", "smart"], ["باز کردن smart", "smart"], ["تحلیل", "smart"]
  ]);
  const action = aliases.get(command);
  if (state.accessProfile === "taj_operator" && ["alfa","growth","smart"].includes(action)) {
    result.textContent = "این ماژول برای این حساب قفل است؛ فقط پنل TAJ مجاز است.";
    return;
  }
  if (!action) {
    result.textContent = "این فرمان تعریف نشده است. فرمان‌های مجاز: داشبورد، تازه‌سازی، TAJ، CRM، تاریخچه بازدید، گزارش بازدید جدید، ALFA، GROWTH و SMART.";
    return;
  }
  result.textContent = "در حال اجرای فرمان…";
  try {
    if (action === "home") {
      state.requestId++;
      renderRoots();
      result.textContent = "صفحه آغازین ALFA DRAGON باز شد.";
      return;
    }
    if (action === "refresh") {
      await loadDashboard({ forceRefresh: true });
      result.textContent = "ساختار نسخه به‌صورت دستی بازخوانی و در حافظهٔ محلی ذخیره شد.";
      return;
    }
    if (action === "crm" || action === "history" || action === "newvisit") {
      const crm = state.modules.find(m => m.module_key === "taj.crm" && m.is_enabled);
      if (!crm) throw new Error("زیرپنل taj.crm در ساختار زنده پیدا نشد.");
      await openModule(crm);
      if (action === "history") revealWorkspaceTarget(document.querySelector(".crm-history-panel"),{behavior:"smooth",block:"start"});
      if (action === "newvisit") revealWorkspaceTarget(document.querySelector(".crm-area-panel"),{behavior:"smooth",block:"start"});
      result.textContent = action === "history" ? "تاریخچه بازدید در CRM بارگذاری شد." : action === "newvisit" ? "فرم گزارش بازدید جدید در CRM باز شد." : "فضای CRM باز شد.";
      return;
    }
    const rootKey = action;
    const root = rootModules().find(m => m.module_key === rootKey);
    if (!root) throw new Error("ماژول " + rootKey.toUpperCase() + " در ساختار زنده فعال نیست.");
    renderModules(root);
    result.textContent = "ماژول " + rootKey.toUpperCase() + " باز شد.";
  } catch (error) {
    result.textContent = "اجرای فرمان ناموفق بود: " + error.message;
  }
}
$("quick-command-form").addEventListener("submit", event => {
  event.preventDefault();
  const input = $("quick-command");
  const command = input.value;
  input.value = "";
  runQuickCommand(command);
});

function rootModules() {
  return state.modules
    .filter(m => EXPECTED_ROOTS.includes(m.module_key) && m.is_enabled && !m.parent_key)
    .filter(m => state.accessProfile !== "taj_operator" || m.module_key === "taj")
    .sort((a, b) => a.sort_order - b.sort_order);
}
const MODULE_ART = {
  taj:["linear-gradient(145deg,#5b321e,#c18a51)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><circle cx="48" cy="48" r="44" fill="#ffffff" opacity=".12"/><path d="M22 35h43v27a14 14 0 0 1-14 14H36a14 14 0 0 1-14-14z" fill="#f3e7d4"/><path d="M65 42h7a10 10 0 0 1 0 20h-8" fill="none" stroke="#f3e7d4" stroke-width="6"/><path d="M33 25c-5-7 6-8 1-15m17 15c-5-7 6-8 1-15" fill="none" stroke="#fff1d9" stroke-width="4" stroke-linecap="round"/></svg>'],
  alfa:["linear-gradient(145deg,#183d58,#5798b5)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M48 8 87 48 48 88 9 48z" fill="#d8eaf2"/><path d="m48 24 24 24-24 24-24-24z" fill="#3c718e"/><path d="m48 36 12 12-12 12-12-12z" fill="#f4f8fa"/></svg>'],
  growth:["linear-gradient(145deg,#254c3d,#8cb98b)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M76 13C40 13 19 29 18 55c0 16 11 27 26 25 27-3 33-37 32-67Z" fill="#d8edcf"/><path d="M19 80c13-23 27-36 48-54" fill="none" stroke="#396b4c" stroke-width="5" stroke-linecap="round"/><path d="M42 54 32 41m23 0 12-13" stroke="#396b4c" stroke-width="4" stroke-linecap="round"/></svg>'],
  smart:["linear-gradient(145deg,#34245f,#9581d8)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><circle cx="48" cy="48" r="31" fill="#e5ddff"/><circle cx="48" cy="48" r="10" fill="#5b4b96"/><g stroke="#e5ddff" stroke-width="5" stroke-linecap="round"><path d="M48 8v14M48 74v14M8 48h14M74 48h14M20 20l10 10m36 36 10 10M76 20 66 30M30 66 20 76"/></g></svg>'],
  crm:["linear-gradient(145deg,#263b55,#7e9fbd)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><rect x="17" y="13" width="62" height="70" rx="12" fill="#edf4fb"/><circle cx="48" cy="36" r="12" fill="#7293b4"/><path d="M28 70c2-13 12-19 20-19s18 6 20 19" fill="#7293b4"/><path d="M25 22h10" stroke="#fff" stroke-width="4" stroke-linecap="round"/></svg>'],
  history:["linear-gradient(145deg,#34445b,#92a6bd)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><circle cx="48" cy="48" r="34" fill="#eaf1f8"/><path d="M48 26v23l16 10" fill="none" stroke="#45617f" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/><path d="M48 8v8M88 48h-8" stroke="#eaf1f8" stroke-width="5" stroke-linecap="round"/></svg>'],
  newvisit:["linear-gradient(145deg,#31564c,#83b8a0)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M48 10c-17 0-29 13-29 29 0 21 29 49 29 49s29-28 29-49C77 23 65 10 48 10Z" fill="#e5f5ec"/><circle cx="48" cy="39" r="10" fill="#538b72"/></svg>'],
  products:["linear-gradient(145deg,#563b2b,#bd8d5d)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M22 30h52l-5 52H27z" fill="#f3e7d4"/><path d="M34 30c0-20 28-20 28 0" fill="none" stroke="#f3e7d4" stroke-width="6"/><path d="M37 48h22M37 60h22" stroke="#9a6845" stroke-width="5" stroke-linecap="round"/></svg>'],
  sales:["linear-gradient(145deg,#31564c,#83b8a0)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M18 29h60l-6 52H24z" fill="#e5f5ec"/><path d="M33 29c0-18 30-18 30 0" fill="none" stroke="#e5f5ec" stroke-width="6"/><path d="M48 42v28m10-21c-3-7-19-7-20 1-1 9 21 5 20 14-1 8-17 9-21 1" fill="none" stroke="#4b856d" stroke-width="4" stroke-linecap="round"/></svg>'],
  missions:["linear-gradient(145deg,#31564c,#83b8a0)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M48 8c-18 0-30 14-30 31 0 21 30 49 30 49s30-28 30-49C78 22 66 8 48 8Z" fill="#e5f5ec"/><circle cx="48" cy="39" r="11" fill="#538b72"/></svg>'],
  reports:["linear-gradient(145deg,#273e61,#789bd1)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M17 76h64" stroke="#eaf1ff" stroke-width="5" stroke-linecap="round"/><rect x="23" y="49" width="12" height="27" rx="3" fill="#eaf1ff"/><rect x="43" y="34" width="12" height="42" rx="3" fill="#b9c9ed"/><rect x="63" y="17" width="12" height="59" rx="3" fill="#f2f5ff"/></svg>'],
  accounts:["linear-gradient(145deg,#183d58,#5798b5)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M16 82V25l32-14 32 14v57z" fill="#eaf4f8"/><path d="M30 35h9v10h-9zm27 0h9v10h-9zM30 55h9v10h-9zm27 0h9v10h-9z" fill="#4d7f99"/><path d="M42 82V67h12v15" fill="#4d7f99"/></svg>'],
  opportunities:["linear-gradient(145deg,#39435f,#8795c6)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><rect x="15" y="30" width="66" height="48" rx="8" fill="#eef0ff"/><path d="M34 30v-9h28v9M15 49h66" stroke="#7180b6" stroke-width="6" fill="none"/><path d="M41 49v9h14v-9" fill="#7180b6"/></svg>'],
  requirements:["linear-gradient(145deg,#455064,#a2afbf)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><rect x="22" y="12" width="52" height="72" rx="8" fill="#edf2f7"/><path d="M34 32h28M34 46h28M34 60h10m9 0h9" stroke="#6b8199" stroke-width="5" stroke-linecap="round"/><path d="M34 72h28" stroke="#6b8199" stroke-width="5" stroke-linecap="round"/></svg>'],
  evidence:["linear-gradient(145deg,#34445b,#92a6bd)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M19 18h39l19 19v41H19z" fill="#edf3f8"/><path d="M58 18v20h19" fill="#b8cadb"/><path d="m31 58 10 10 23-25" fill="none" stroke="#547b9d" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/></svg>'],
  suppliers:["linear-gradient(145deg,#4a4b54,#a0a5ae)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M10 28h48v38H10zM58 40h16l13 15v11H58z" fill="#eef1f5"/><circle cx="29" cy="70" r="9" fill="#687d92"/><circle cx="72" cy="70" r="9" fill="#687d92"/><path d="M66 45h9l8 10H66z" fill="#a8bacb"/></svg>'],
  quotes:["linear-gradient(145deg,#563b2b,#bd8d5d)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><rect x="20" y="12" width="56" height="72" rx="8" fill="#fff1df"/><path d="M32 32h32M32 46h32M32 60h17" stroke="#9a6845" stroke-width="5" stroke-linecap="round"/><circle cx="64" cy="68" r="8" fill="#bd8d5d"/></svg>'],
  proposals:["linear-gradient(145deg,#31564c,#83b8a0)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M15 47 37 29l13 10-19 20zM81 47 59 29 46 39l19 20z" fill="#e5f5ec"/><path d="m29 58 14 12a8 8 0 0 0 11 0l15-14" fill="none" stroke="#e5f5ec" stroke-width="7" stroke-linecap="round"/><path d="m38 46 20 18" stroke="#4b856d" stroke-width="5"/></svg>'],
  followups:["linear-gradient(145deg,#34445b,#92a6bd)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><rect x="15" y="21" width="66" height="60" rx="9" fill="#edf3f8"/><path d="M15 38h66M31 13v17m34-17v17" stroke="#edf3f8" stroke-width="6" stroke-linecap="round"/><path d="m32 58 10 10 22-23" fill="none" stroke="#547b9d" stroke-width="6" stroke-linecap="round"/></svg>'],
  analytics:["linear-gradient(145deg,#273e61,#789bd1)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M17 76h64" stroke="#eaf1ff" stroke-width="5" stroke-linecap="round"/><path d="m23 63 17-17 13 9 22-28" fill="none" stroke="#eaf1ff" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/><circle cx="75" cy="27" r="6" fill="#b9c9ed"/></svg>'],
  health:["linear-gradient(145deg,#28534b,#82bba8)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M48 80S13 60 13 35c0-18 23-27 35-8 12-19 35-10 35 8 0 25-35 45-35 45Z" fill="#e8f7ef"/><path d="M22 48h16l7-13 9 27 7-14h14" fill="none" stroke="#4e8d77" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/></svg>'],
  fitness:["linear-gradient(145deg,#4b3b56,#a38ab7)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M12 38h12v20H12zm60 0h12v20H72zM24 43h48v10H24zM7 32h5v32H7zm77 0h5v32h-5z" fill="#f1e8f7"/></svg>'],
  routine:["linear-gradient(145deg,#34445b,#92a6bd)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><rect x="15" y="21" width="66" height="60" rx="9" fill="#edf3f8"/><path d="M15 38h66M31 13v17m34-17v17" stroke="#edf3f8" stroke-width="6" stroke-linecap="round"/><path d="m31 59 10 10 23-24" fill="none" stroke="#547b9d" stroke-width="6" stroke-linecap="round"/></svg>'],
  finance:["linear-gradient(145deg,#365345,#8eb69b)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><rect x="14" y="24" width="68" height="50" rx="9" fill="#e8f5eb"/><path d="M14 37h68" stroke="#5d8a6a" stroke-width="6"/><rect x="55" y="45" width="27" height="18" rx="5" fill="#9cc5a6"/><circle cx="65" cy="54" r="3" fill="#365345"/></svg>'],
  learning:["linear-gradient(145deg,#3b4b69,#8da8ca)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M12 23c16-7 27-4 36 4v53c-9-8-20-11-36-4zm72 0c-16-7-27-4-36 4v53c9-8 20-11 36-4z" fill="#edf4ff"/><path d="M48 27v53" stroke="#7b96b9" stroke-width="4"/></svg>'],
  habits:["linear-gradient(145deg,#254c3d,#8cb98b)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M76 13C40 13 19 29 18 55c0 16 11 27 26 25 27-3 33-37 32-67Z" fill="#d8edcf"/><path d="M19 80c13-23 27-36 48-54" fill="none" stroke="#396b4c" stroke-width="5" stroke-linecap="round"/></svg>'],
  overview:["linear-gradient(145deg,#34245f,#9581d8)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M14 67a34 34 0 0 1 68 0" fill="none" stroke="#eee9ff" stroke-width="10" stroke-linecap="round"/><path d="m48 64 18-22" stroke="#eee9ff" stroke-width="6" stroke-linecap="round"/><circle cx="48" cy="64" r="7" fill="#c6b8f5"/></svg>'],
  cross_analysis:["linear-gradient(145deg,#34245f,#9581d8)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><g stroke="#e5ddff" stroke-width="5"><path d="M48 48 21 22m27 26 28-25M48 48 22 76m26-28 28 28"/></g><g fill="#e5ddff"><circle cx="48" cy="48" r="12"/><circle cx="19" cy="19" r="9"/><circle cx="77" cy="20" r="9"/><circle cx="19" cy="77" r="9"/><circle cx="77" cy="77" r="9"/></g></svg>'],
  risks:["linear-gradient(145deg,#5b3434,#b97878)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="M48 10 78 22v23c0 19-13 31-30 41C31 76 18 64 18 45V22z" fill="#f7e8e8"/><path d="M48 30v22m0 12v2" stroke="#a65c5c" stroke-width="7" stroke-linecap="round"/></svg>'],
  priorities:["linear-gradient(145deg,#4b3b56,#a38ab7)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><circle cx="48" cy="48" r="34" fill="none" stroke="#f1e8f7" stroke-width="8"/><circle cx="48" cy="48" r="21" fill="none" stroke="#f1e8f7" stroke-width="6"/><circle cx="48" cy="48" r="7" fill="#f1e8f7"/></svg>'],
  default:["linear-gradient(145deg,#283344,#8c9aaa)",'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96"><path d="m48 9 10 26 28 2-22 18 7 28-23-15-23 15 7-28L10 37l28-2z" fill="#e7edf3"/></svg>']
};
const MODULE_PHOTOS = {
  // All module cards and workspaces use the four verified local image files.
  taj:"./assets/photos/products.jpg",
  alfa:"./assets/photos/reports.jpg",
  growth:"./assets/photos/health.jpg",
  smart:"./assets/photos/reports.jpg",
  crm:"./assets/photos/reports.jpg",
  history:"./assets/photos/reports.jpg",
  newvisit:"./assets/photos/reports.jpg",
  products:"./assets/photos/products.jpg",
  sales:"./assets/photos/products.jpg",
  missions:"./assets/photos/reports.jpg",
  reports:"./assets/photos/reports.jpg",
  accounts:"./assets/photos/reports.jpg",
  opportunities:"./assets/photos/reports.jpg",
  requirements:"./assets/photos/reports.jpg",
  evidence:"./assets/photos/reports.jpg",
  suppliers:"./assets/photos/products.jpg",
  quotes:"./assets/photos/products.jpg",
  proposals:"./assets/photos/reports.jpg",
  followups:"./assets/photos/reports.jpg",
  analytics:"./assets/photos/reports.jpg",
  health:"./assets/photos/health.jpg",
  fitness:"./assets/photos/fitness.jpg",
  routine:"./assets/photos/fitness.jpg",
  finance:"./assets/photos/reports.jpg",
  learning:"./assets/photos/reports.jpg",
  habits:"./assets/photos/fitness.jpg",
  overview:"./assets/photos/reports.jpg",
  cross_analysis:"./assets/photos/reports.jpg",
  risks:"./assets/photos/reports.jpg",
  priorities:"./assets/photos/reports.jpg",
  default:"./assets/default.svg"
};
function moduleArt(module) {
  const key = module.module_key.split(".").pop().toLowerCase();
  const match = Object.keys(MODULE_ART).find(k=>key===k||key.includes(k));
  const art = MODULE_ART[match||"default"];
  const rootKey=module.module_key.split(".")[0].toLowerCase();
  const palettes={
    taj:"linear-gradient(145deg,#ffffff 0%,#e9fbfc 58%,#c8edf0 100%)",
    alfa:"linear-gradient(145deg,#ffffff 0%,#eef7fc 58%,#cfdfec 100%)",
    growth:"linear-gradient(145deg,#ffffff 0%,#effaf3 58%,#cfe9d9 100%)",
    smart:"linear-gradient(145deg,#ffffff 0%,#eff7fb 58%,#d6e5f1 100%)",
    default:"linear-gradient(145deg,#ffffff 0%,#eef9fa 58%,#d4ebee 100%)"
  };
  const workflow = state.workflows.find(item=>item.module_key===module.module_key);
  const requestedPhoto = (workflow?.workflow?.ui_presentation || workflow?.ui_presentation)?.background_image;
  const isBundled = value => typeof value === "string" && (/^\.\/assets\/photos\//.test(value) || /^\/assets\/photos\//.test(value));
  const uploadedPhotoKeys = new Set(["taj","alfa","growth","smart","products","reports","health","fitness"]);
  const uploadedPhotoPaths = new Set(["./assets/photos/products.jpg","./assets/photos/reports.jpg","./assets/photos/health.jpg","./assets/photos/fitness.jpg","/assets/photos/products.jpg","/assets/photos/reports.jpg","/assets/photos/health.jpg","/assets/photos/fitness.jpg"]);
  const requestedPhotoIsUploaded = uploadedPhotoPaths.has(requestedPhoto);
  const photo = requestedPhotoIsUploaded ? requestedPhoto : uploadedPhotoKeys.has(key) ? MODULE_PHOTOS[key] : "./assets/" + (MODULE_ART[match||"default"] ? key : "default") + ".svg";
  return [palettes[rootKey]||palettes.default,art[1],photo];
}
function makeModuleCircle(module, root=false) {
  const [gradient,svg,photo] = moduleArt(module);
  const button = make("button", root ? "module-orbit-circle root-orbit" : "module-orbit-circle child-orbit");
  button.type = "button";
  button.style.setProperty("--orbit-art", gradient);
  const img=make("img","orbit-art-img");
  img.alt="";
  img.dataset.fallback="data:image/svg+xml;charset=UTF-8,"+encodeURIComponent(svg);
  img.classList.add("orbit-photo");
  img.onerror=()=>{img.onerror=null;button.classList.remove("has-photo");img.classList.add("orbit-photo-fallback");img.src=img.dataset.fallback;};
  img.onload=()=>button.classList.add("has-photo");
  button.style.setProperty("--orbit-photo-url",'url("'+photo+'")');
  img.loading=root?"eager":"lazy";
  img.decoding="async";
  img.src=(photo.startsWith("./assets/")||photo.startsWith("/assets/"))?photo:img.dataset.fallback;
  const key=module.module_key.split(".").pop().toLowerCase();
  const markers={taj:"☕",alfa:"◇",growth:"✦",smart:"⌘",crm:"▤",products:"◈",sales:"↗",missions:"⌖",reports:"▤",accounts:"⌂",opportunities:"◇",requirements:"◌",evidence:"▧",suppliers:"⇄",quotes:"◈",proposals:"✧",followups:"↻",analytics:"⌁",health:"♡",fitness:"✚",routine:"◷",finance:"◉",learning:"⌑",habits:"✦",overview:"◉",cross_analysis:"⟷",risks:"△",priorities:"◎"};
  const marker=markers[key]||"✧";
  const title=make("b","orbit-title");
  title.append(make("span","orbit-title-mark",marker),document.createTextNode(module.title || module.module_key),make("span","orbit-title-mark",marker));
  button.append(img,title,make("small","orbit-code",root ? module.module_key.toUpperCase() : "ورود با لمس"));
  return button;
}
function moduleDashboardCard(module, kind="child") {
  const card=makeModuleCircle(module,kind==="root");
  card.classList.add("dashboard-module-card",kind==="root"?"dashboard-root-card":"dashboard-child-card");
  card.dataset.moduleKey=module.module_key;
  card.setAttribute("aria-label",(module.title||module.module_key)+" را باز کن");
  return card;
}
function renderRoots() {
  showRootChoices();
}
function restoreModulePanelPlacement() {
  const grid=$("root-grid"), panel=$("module-panel");
  if(panel.parentElement===grid && grid.parentElement) grid.parentElement.insertBefore(panel,grid.nextSibling);
  panel.classList.add("hidden");
  grid.classList.remove("dashboard-inplace-workspace");
}
function showRootChoices() {
  setNavigationPath(null);
  const grid=$("root-grid");
  restoreModulePanelPlacement();
  const roots=rootModules();
  const lockedRoots=state.accessProfile==="taj_operator"
    ? ["alfa","growth","smart"].map((key,index)=>({module_key:key,title:({alfa:"ALFA",growth:"GROWTH",smart:"SMART"})[key],is_enabled:true,sort_order:index+2}))
    : [];
  const displayRoots=[...roots,...lockedRoots].sort((a,b)=>a.sort_order-b.sort_order);
  grid.replaceChildren();
  grid.className="root-grid dashboard-card-grid dashboard-root-cards";
  grid.style.removeProperty("min-height");
  $("app-view").classList.add("dashboard-root-view");
  $("module-panel").classList.add("hidden");
  $("module-panel").classList.remove("has-module-backdrop");
  $("module-panel").removeAttribute("data-module-key");
  grid.classList.remove("hidden");
  document.querySelector(".command-dock")?.classList.add("hidden");

  const heading=make("div","dashboard-grid-heading");
  heading.append(make("span","eyebrow","ALFA DRAGON • EXECUTIVE WORKSPACE"),make("h2","","فضاهای کاری"),make("p","muted","یک مسیر واحد برای اجرا، سوابق، مأموریت‌ها و تحلیل."));
  grid.append(heading);

  displayRoots.forEach(root=>{
    const locked=state.accessProfile==="taj_operator"&&root.module_key!=="taj";
    const card=moduleDashboardCard(root,"root");
    if(locked){
      card.disabled=true;
      card.classList.add("dashboard-card-locked");
      card.append(make("span","dashboard-lock-label","🔒 دسترسی محدود"));
    }else{
      card.addEventListener("click",()=>renderModules(root));
    }
    grid.append(card);
  });

  const actions=make("div","dashboard-quick-actions");
  const missions=make("button","dashboard-quick-card dashboard-quick-card-missions","🎯");
  missions.type="button";
  missions.append(make("b","","مرکز مأموریت‌ها"),make("small","","برنامه‌ها، پیگیری‌ها و موعدها"));
  missions.addEventListener("click",()=>openMissionHub("missions"));
  const alerts=make("button","dashboard-quick-card dashboard-quick-card-alerts","🔔");
  alerts.type="button";
  alerts.append(make("b","","مرکز اعلان‌ها"),make("small","","هشدارها و یادآورها"));
  alerts.addEventListener("click",()=>openMissionHub("alerts"));
  const push=make("button","dashboard-quick-card dashboard-push-setup","◉");
  push.type="button";
  push.append(make("b","","فعال‌سازی اعلان این دستگاه"),make("small","","اعلان مأموریت‌ها حتی هنگام بسته بودن صفحه"));
  push.addEventListener("click",()=>enablePushForCurrentDevice(push).catch(error=>showMessage("فعال‌سازی اعلان ناموفق بود: "+error.message)));
  actions.append(missions,alerts,push);
  grid.append(actions);
  renderHomeTajSalesTarget(grid);
  grid.append(renderBootstrapDiagnostics(state.bootstrap?.table_checks || []));
}
function renderBootstrapDiagnostics(checks) {
  const known = new Set(["ok","empty","rls_filtered","rls_filtered_empty","empty_or_rls_filtered"]);
  const errors = checks.filter(item => !known.has(item.status));
  const panel = make("details","bootstrap-diagnostics");
  panel.open = errors.length > 0;
  const summary = make("summary","", "جزئیات بررسی جداول • " + errors.length + " خطا از " + checks.length + " جدول");
  panel.append(summary);
  if (!checks.length) {
    panel.append(make("p","diagnostic-note","جزئیات بررسی زندهٔ جدول‌ها در این نشست دریافت نشده است."));
    return panel;
  }
  if (!errors.length) {
    panel.append(make("p","diagnostic-note","در بررسی اولیه خطای دسترسی یا نبود جدول گزارش نشده است."));
    return panel;
  }
  const list = make("div","diagnostic-list");
  for (const item of errors) {
    const row = make("div","diagnostic-item");
    const heading = make("div","diagnostic-item-heading");
    heading.append(make("b","",safeText(item.table) || "جدول نامشخص"));
    const statusLabels = { missing:"جدول در API پیدا نشد", access_error:"خطای دسترسی/خواندن", invalid_name:"نام جدول نامعتبر" };
    heading.append(make("span","data-status status-error",statusLabels[item.status] || safeText(item.status) || "وضعیت ناشناخته"));
    row.append(heading);
    if (item.error_code) row.append(make("p","diagnostic-code","کد خطا: " + String(item.error_code)));
    list.append(row);
  }
  panel.append(list);
  return panel;
}
function openMissionHub(kind, missionId = null) {
  const key = kind === "alerts" ? "smart.risks" : "smart.priorities";
  state.focusMissionId = missionId || null;
  const target = state.modules.find(item => item.module_key === key && item.is_enabled);
  if (!target) {
    showMessage(kind === "alerts"
      ? "زیرماژول «رادار ریسک و هشدار عملیاتی» در رجیستری فعال پیدا نشد."
      : "زیرماژول «صف اولویت مأموریت‌ها» در رجیستری فعال پیدا نشد.");
    return;
  }
  openModule(target).catch(error => showMessage("باز کردن مرکز " + (kind === "alerts" ? "اعلان‌ها" : "مأموریت‌ها") + " ناموفق بود: " + error.message));
}
function renderModules(module) {
  if(state.accessProfile==="taj_operator"&&module.module_key!=="taj"&&!module.module_key.startsWith("taj.")){
    showMessage("دسترسی این ماژول برای حساب فعلی مجاز نیست.");
    return;
  }
  state.requestId++;
  setNavigationPath(module.module_key);
  const children=state.modules.filter(item=>item.parent_key===module.module_key&&item.is_enabled).sort((a,b)=>a.sort_order-b.sort_order);
  if(!children.length){openModule(module).catch(error=>showMessage("باز کردن ماژول ناموفق بود: "+error.message));return;}

  const grid=$("root-grid");
  restoreModulePanelPlacement();
  grid.replaceChildren();
  grid.className="root-grid dashboard-card-grid dashboard-child-cards";
  grid.style.removeProperty("min-height");
  grid.classList.remove("hidden");
  $("module-panel").classList.add("hidden");
  $("app-view").classList.add("dashboard-root-view");
  document.querySelector(".command-dock")?.classList.add("hidden");

  const heading=make("div","dashboard-grid-heading dashboard-child-heading");
  const back=make("button","ghost dashboard-level-back","← بازگشت یک مرحله");
  back.type="button";
  back.addEventListener("click",()=>{
    const parent=module.parent_key?state.modules.find(item=>item.module_key===module.parent_key):null;
    if(parent)renderModules(parent);else showRootChoices();
  });
  heading.append(back,make("span","eyebrow",(module.module_key||"").toUpperCase()),make("h2","",module.title||module.module_key),make("p","muted","زیرماژول موردنظر را انتخاب کن؛ سوابق و عملیات در پنل همان بخش باز می‌شوند."));
  grid.append(heading);

  const rootFlow=make("section","root-module-workflow");
  rootFlow.append(
    make("div","root-module-workflow-kicker","MODULE EXECUTION PATH"),
    make("h3","","مسیر اجرای ماژول "+(module.title||module.module_key)),
    make("p","","زیرماژول‌ها بر اساس ترتیب ثبت‌شده در رجیستری مرتب شده‌اند؛ هر گام مستقیماً به فضای کاری همان بخش می‌رود و انتقال‌های تخصصی از داخل گردش‌کار آن بخش انجام می‌شوند.")
  );
  const rootFlowRail=make("div","root-module-workflow-rail");
  children.forEach((child,index)=>{
    const step=make("button","root-module-workflow-step");
    step.type="button";
    step.append(make("small","","گام "+String(index+1).padStart(2,"0")),make("b","",child.title||child.module_key),make("span","","ورود به عملیات  ↗"));
    step.addEventListener("click",()=>openModule(child).catch(error=>showMessage("باز کردن زیرماژول ناموفق بود: "+error.message)));
    rootFlowRail.append(step);
  });
  rootFlow.append(rootFlowRail);
  grid.append(rootFlow);

  children.forEach(child=>{
    const card=moduleDashboardCard(child,"child");
    card.addEventListener("click",event=>{
      event.preventDefault();
      event.stopPropagation();
      // Resolve the destination from the clicked card's immutable module key.
      // This prevents a stale loop closure or overlapping navigation event from
      // opening a neighboring submodule.
      const clickedKey=event.currentTarget.dataset.moduleKey;
      const selected=state.modules.find(item=>
        item.module_key===clickedKey &&
        item.parent_key===module.module_key &&
        item.is_enabled
      );
      if(!selected){
        showMessage("زیرماژول انتخاب‌شده در ساختار فعال پیدا نشد؛ فهرست را تازه‌سازی کن.");
        return;
      }
      const nested=state.modules.some(item=>item.parent_key===selected.module_key&&item.is_enabled);
      if(nested)renderModules(selected);
      else openModule(selected).catch(error=>showMessage("باز کردن زیرماژول ناموفق بود: "+error.message));
    });
    grid.append(card);
  });

  // Mission and alert hubs remain available on the root dashboard only.
  // Keep the submodule chooser focused; do not append a second navigation dock below it.
}
function createOperationalEditor(card,module,tableName,row,allResults){
  const config=OPERATIONAL_FORMS[tableName];if(!config||!row?.id)return;
  card.querySelector(".operational-editor")?.remove();
  const rows=Object.fromEntries(allResults.map(x=>[x.table,x.result.rows||[]]));
  const panel=make("section","operational-workspace operational-editor");
  panel.append(make("h3","","ویرایش رکورد — "+config.title));
  panel.append(make("p","message","تغییرات فقط پس از پیش‌نمایش و تأیید نهایی اعمال می‌شوند؛ حذف غیرفعال است."));
  const form=make("form","operational-form"),fields={};
  config.fields.forEach(spec=>{
    const [key,label,type="text",required=false,opts,display]=spec;
    const wrap=make("label","form-field");wrap.append(make("span","",label));let input;
    if(type==="select"||type==="relation"){
      input=make("select","");input.append(new Option("انتخاب…",""));
      const choices=type==="select"?(opts||[]):(rows[opts]||[]).map(r=>[r.id,r[display]||r.name||r.title||r.id]);
      choices.forEach(([v,l])=>input.append(new Option(l,v)));
    }else if(type==="textarea"||type==="json"){input=make("textarea","");input.rows=type==="json"?4:2;}
    else if(type==="date"||type==="datetime-local"){input=createJalaliDateInput(type,row[key]||"");}
    else{input=make("input","");input.type=type==="array"?"text":type;}
    input.name=key;input.required=!!required;
    const v=row[key];
    if(type==="checkbox")input.checked=!!v;
    else if(v!==null&&v!==undefined&&type!=="date"&&type!=="datetime-local")input.value=type==="array"&&Array.isArray(v)?v.join(", "):type==="json"?JSON.stringify(v):String(v);
    wrap.append(input);form.append(wrap);fields[key]={input,type};
  });
  const msg=make("p","message",""),preview=make("pre","operational-preview hidden","");
  const review=make("button","ghost","پیش‌نمایش تغییرات");review.type="submit";
  const confirm=make("button","primary","تأیید نهایی و ذخیره تغییرات");confirm.type="button";confirm.disabled=true;
  form.append(review,msg,preview,confirm);let pending=null;
  form.addEventListener("submit",e=>{
    e.preventDefault();const record={organization_id:row.organization_id};
    try{for(const [key,meta] of Object.entries(fields)){
      const {input,type}=meta;let v=type==="checkbox"?input.checked:input.value.trim();
      if(v===""){if(input.required){msg.textContent="فیلد الزامی خالی است: "+key;return;}record[key]=null;continue;}
      if(type==="number"){v=Number(v);if(!Number.isFinite(v)||v<0){msg.textContent="عدد نامعتبر: "+key;return;}}
      if(type==="array")v=v.split(",").map(x=>x.trim()).filter(Boolean);
      if(type==="json")v=JSON.parse(v);
      if(type==="date"||type==="datetime-local")v=parseJalaliDateInput(input,type);
      record[key]=v;
    }}catch(err){msg.textContent="مقدار نامعتبر: "+err.message;return;}
    pending=record;preview.textContent=JSON.stringify(formatRecordPreview(record,fields),null,2);preview.classList.remove("hidden");confirm.disabled=false;msg.textContent="پیش‌نمایش آماده است.";
  });
  confirm.addEventListener("click",async()=>{
    if(!pending)return;confirm.disabled=true;review.disabled=true;msg.textContent="در حال ذخیره و بازخوانی…";
    try{
      await api({action:"write",module_key:module.module_key,table:tableName,operation:"update",filters:{id:row.id},record:pending,confirm_final_write:true});
      const check=await api({action:"read",module_key:module.module_key,table:tableName,filters:{id:row.id},limit:1});
      if(!check.rows?.length)throw new Error("بازخوانی رکورد ویرایش‌شده ناموفق بود.");
      msg.textContent="ویرایش و بازخوانی تأیید شد.";workspaceRestoreSuppressedFor=module.module_key;
      await openModule(module);
    }catch(err){msg.textContent="ویرایش انجام نشد: "+err.message;confirm.disabled=false;review.disabled=false;}
  });
  panel.append(form);card.append(panel);panel.scrollIntoView({behavior:"smooth",block:"center"});
}

const PDF_SECTION_TABLES=new Set([
  "cafes","customer_contacts","customer_followups","daily_missions","mission_stops","visit_reports","territories",
  "products","product_price_versions","invoices","invoice_items","daily_operation_reports",
  "alfa_accounts","alfa_opportunities","alfa_requirements","alfa_evidence","alfa_suppliers","alfa_supplier_quotes","alfa_proposals","alfa_contracts","alfa_followups","alfa_pipeline_summary",
  "growth_goals","growth_days","growth_actions","daily_tasks","growth_habits","growth_habit_logs","growth_health_logs","growth_workouts","growth_finance_entries","growth_learning_sessions","growth_learning_missions","growth_learning_mission_steps","growth_learning_mission_progress",
  "operational_missions","mission_requirements","notifications","operation_events","activity_logs",
  "alfa_priority_accounts","alfa_strategy_settings","followup_notifications","growth_goals","growth_habit_logs","growth_habits","growth_health_logs",
  "invoice_items","mission_stops","territory_neighborhoods"
]);
function ensurePdfDialog(){
  let dialog=document.getElementById("ad-pdf-dialog");
  if(dialog)return dialog;
  dialog=document.createElement("dialog");
  dialog.id="ad-pdf-dialog";
  dialog.className="ad-pdf-dialog";
  dialog.dir="rtl";
  dialog.innerHTML='<section class="ad-pdf-shell"><header><div><strong>پیش‌نمایش سند PDF</strong><small id="ad-pdf-filename"></small></div><button type="button" class="ghost" data-pdf-cancel>لغو و بستن</button></header><iframe title="پیش‌نمایش PDF" id="ad-pdf-preview"></iframe><footer><p id="ad-pdf-status" role="status" aria-live="polite">سند آماده است.</p><p id="ad-pdf-permission-status" class="ad-pdf-permission-status" role="status" aria-live="polite"></p><div class="ad-pdf-actions"><a class="ghost" id="ad-pdf-open" target="_blank" rel="noopener" hidden>بازکردن PDF برای ذخیره دستی</a><button type="button" class="ghost" id="ad-pdf-set-folder">تنظیم پوشه ذخیره (یک‌بار)</button><button type="button" class="ghost" data-pdf-cancel>لغو</button><button type="button" class="primary" id="ad-pdf-save">دانلود / ذخیره در دستگاه</button></div></footer></section>';
  document.body.append(dialog);
  dialog.querySelectorAll("[data-pdf-cancel]").forEach(button=>button.addEventListener("click",()=>dialog.close()));
  dialog.addEventListener("click",event=>{if(event.target===dialog)dialog.close();});
  return dialog;
}
async function generateSectionPdf(module,tableName,organizationId,button,message,confirmed=false) {
  if(!button.dataset.documentId&&!confirmed){
    openPdfScopeConfirmation("پیش‌نمایش PDF بخش",String(module)+" • "+String(tableName),()=>void generateSectionPdf(module,tableName,organizationId,button,message,true),"خروجی فقط شامل ردیف‌های مجاز همین جدول است؛ هیچ جدول یا شناسهٔ جانبی به سند اضافه نمی‌شود.");
    return;
  }
  button.disabled=true;
  const previous=button.textContent;
  try {
    let documentId=button.dataset.documentId||"";
    if(!documentId) {
      message.textContent="در حال ساخت گزارش از ردیف‌های قابل‌دسترسی با RLS…";
      const moduleKey=String(module.module_key||"").split(".")[0];
      const {data,error}=await supabase.rpc("request_pdf_section_report",{
        p_organization_id:organizationId,p_table_name:tableName,
        p_title:"گزارش "+(module.title||moduleKey)+" — "+tableName,
        p_module:String(module.module_key||moduleKey),p_confirm:true
      });
      if(error)throw error;
      documentId=data?.document_id;
      if(!documentId)throw new Error("شناسه سند PDF برنگشت.");
      button.dataset.documentId=documentId;
    }
    const {data:processResult,error:processError}=await supabase.functions.invoke("taj-pdf-worker",{body:{action:"process_one",document_id:documentId}});
    if(processError)throw processError;
    if(processResult?.status==="failed")throw new Error(processResult.error||"تولید PDF ناموفق بود.");
    let doc=null;
    for(let attempt=0;attempt<18;attempt++) {
      const {data,error}=await supabase.from("generated_documents").select("id,status,error_message,file_name").eq("id",documentId).maybeSingle();
      if(error)throw error;
      doc=data;
      if(doc?.status==="ready")break;
      if(doc?.status==="failed")throw new Error(doc.error_message||"تولید PDF ناموفق بود.");
      message.textContent="گزارش در حال تولید است؛ وضعیت: "+(doc?.status||"در صف")+"…";
      await new Promise(resolve=>setTimeout(resolve,1000));
    }
    if(!doc||doc.status!=="ready") {
      message.textContent="گزارش هنوز در صف تولید است؛ با همین دکمه وضعیت را دوباره بررسی کن.";
      button.textContent="بررسی وضعیت PDF";return;
    }
    const {data:signed,error:signedError}=await supabase.functions.invoke("taj-pdf-worker",{body:{action:"signed_url",document_id:documentId}});
    if(signedError)throw signedError;
    if(!signed?.signed_url)throw new Error(signed?.error||"لینک امن دریافت نشد.");
    const dialog=ensurePdfDialog();
    const frame=dialog.querySelector("#ad-pdf-preview");
    const save=dialog.querySelector("#ad-pdf-save");
    const status=dialog.querySelector("#ad-pdf-status");
    const open=dialog.querySelector("#ad-pdf-open");
    const filename=doc.file_name||"alfa-dragon-report.pdf";
    dialog.querySelector("#ad-pdf-filename").textContent=filename+" • نسخه خصوصی در حساب آماده است.";
    frame.src=signed.signed_url;
    open.href=signed.signed_url;
    open.textContent="بازکردن PDF (ذخیره دستی)";
    open.hidden=false;
    status.textContent="پیش‌نمایش آماده است. برای دریافت فایل، دکمه دانلود را بزن.";
        configurePdfDownload({dialog,signedUrl:signed.signed_url,filename,status,open,save});
    if(!dialog.open)dialog.showModal();
    message.textContent="PDF ساخته شد؛ پیش‌نمایش و گزینه ذخیره باز شد.";
    delete button.dataset.documentId;
    button.textContent="ساخت PDF جدید";
  } catch(error) {
    message.textContent="ساخت یا نمایش PDF ناموفق بود: "+(error.message||"خطای نامشخص");
    button.textContent=previous;delete button.dataset.documentId;
  } finally {button.disabled=false;}
}

async function generateInvoicePdf(module,invoice,button,message,confirmed=false){
  if(!invoice?.id||invoice.status!=="final")throw new Error("فقط فاکتور نهایی و تأییدشده امکان دریافت PDF دارد.");
  if(!button.dataset.documentId&&!confirmed){
    openPdfScopeConfirmation("پیش‌نمایش PDF فاکتور", "فاکتور شماره "+String(invoice.invoice_number??"—")+" • "+String(invoice.customer_name_snapshot||"مشتری")+" • "+formatPersianDate(invoice.issue_date,false),()=>void generateInvoicePdf(module,invoice,button,message,true),"مبلغ نهایی: "+formatFieldForUi("total",invoice.total)+" • فقط اقلام و مبالغ همین فاکتور وارد PDF می‌شوند.");
    return;
  }
  button.disabled=true;
  const previous=button.textContent;
  try{
    let documentId=button.dataset.documentId||"";
    if(!documentId){
      message.textContent="در حال درخواست PDF اختصاصی همین فاکتور…";
      const {data,error}=await supabase.rpc("request_taj_invoice_pdf",{p_invoice_id:invoice.id});
      if(error)throw error;
      documentId=data?.document_id||data?.id;
      if(!documentId)throw new Error("شناسه سند PDF برنگشت.");
      button.dataset.documentId=documentId;
    }else message.textContent="در حال بررسی وضعیت همان درخواست PDF…";
    const {data:processResult,error:processError}=await supabase.functions.invoke("taj-pdf-worker",{body:{action:"process_one",document_id:documentId}});
    if(processError)throw processError;
    if(processResult?.status==="failed")throw new Error(processResult.error||"تولید PDF ناموفق بود.");
    let doc=null;
    for(let attempt=0;attempt<24;attempt++){
      const {data:found,error:readError}=await supabase.from("generated_documents").select("id,status,error_message,file_name").eq("id",documentId).maybeSingle();
      if(readError)throw readError;
      doc=found;
      if(doc?.status==="ready")break;
      if(doc?.status==="failed")throw new Error(doc.error_message||"تولید PDF ناموفق بود.");
      message.textContent="فاکتور در حال آماده‌سازی PDF است…";
      await new Promise(resolve=>setTimeout(resolve,1000));
    }
    if(!doc||doc.status!=="ready"){message.textContent="PDF هنوز آماده نیست؛ دوباره وضعیت را بررسی کن.";button.textContent="بررسی وضعیت PDF";return;}
    const {data:signed,error:signedError}=await supabase.functions.invoke("taj-pdf-worker",{body:{action:"signed_url",document_id:documentId}});
    if(signedError)throw signedError;
    if(!signed?.signed_url)throw new Error(signed?.error||"لینک امن PDF دریافت نشد.");
    const dialog=ensurePdfDialog(),frame=dialog.querySelector("#ad-pdf-preview"),save=dialog.querySelector("#ad-pdf-save"),status=dialog.querySelector("#ad-pdf-status"),open=dialog.querySelector("#ad-pdf-open");
    const filename=doc.file_name||("invoice-"+invoice.invoice_number+".pdf");
    dialog.querySelector("#ad-pdf-filename").textContent=filename+" • فاکتور نهایی";
    frame.src=signed.signed_url;open.href=signed.signed_url;open.textContent="بازکردن PDF (ذخیره دستی)";open.hidden=false;
    status.textContent="فقط همین فاکتور در PDF قرار دارد. برای ذخیره، دانلود را بزن.";
        configurePdfDownload({dialog,signedUrl:signed.signed_url,filename,status,open,save});
    if(!dialog.open)dialog.showModal();
    delete button.dataset.documentId;
    button.textContent=previous;
    message.textContent="PDF اختصاصی فاکتور آماده شد.";
  }catch(error){message.textContent="ساخت PDF انجام نشد: "+(error.message||"خطای نامشخص");}
  finally{button.disabled=false;if(button.textContent===previous)button.textContent=previous;}
}

function openPdfScopeConfirmation(title,scope,onConfirm,details=""){
  const dialog=document.createElement("dialog");dialog.className="ad-pdf-confirm-dialog";dialog.dir="rtl";
  const panel=make("section","ad-pdf-confirm-shell");
  const head=make("header","ad-pdf-confirm-head");head.append(make("h3","",title));
  const close=make("button","ghost","×");close.type="button";close.setAttribute("aria-label","بستن پنجره");
  close.addEventListener("click",()=>{dialog.close();dialog.remove();});head.append(close);
  const preview=make("section","ad-pdf-confirm-preview");
  preview.append(make("b","","پیش‌نمایش محدوده خروجی"));
  preview.append(make("p","",scope));
  if(details)preview.append(make("p","ad-pdf-confirm-details",details));
  preview.append(make("small","muted","فقط داده‌های واقعی و قابل‌دسترسی در این محدوده وارد سند می‌شوند. پس از تأیید، یک درخواست پردازش PDF برای همین سند اجرا می‌شود."));
  const actions=make("footer","ad-pdf-confirm-actions");
  const cancel=make("button","ghost","بازگشت");cancel.type="button";
  cancel.addEventListener("click",()=>{dialog.close();dialog.remove();});
  const confirm=make("button","primary","تأیید نهایی و ساخت PDF");confirm.type="button";
  confirm.addEventListener("click",()=>{dialog.close();dialog.remove();onConfirm();});
  actions.append(cancel,confirm);panel.append(head,preview,actions);dialog.append(panel);document.body.append(dialog);dialog.showModal();
}
async function generateScopedPdf(rpcName,args,button,message){
  button.disabled=true;const previous=button.textContent;
  try{
    let documentId=button.dataset.documentId||"";
    if(!documentId){
      message.textContent="در حال ثبت درخواست PDF برای محدوده انتخاب‌شده…";
      const {data,error}=await supabase.rpc(rpcName,{...args,p_confirm:true});
      if(error)throw error;
      documentId=data?.document_id;
      if(!documentId)throw new Error("شناسه سند PDF برنگشت.");
      button.dataset.documentId=documentId;
    }
    const {data:processResult,error:processError}=await supabase.functions.invoke("taj-pdf-worker",{body:{action:"process_one",document_id:documentId}});
    if(processError)throw processError;
    if(processResult?.status==="failed")throw new Error(processResult.error||"تولید PDF ناموفق بود.");
    let doc=null;
    for(let attempt=0;attempt<30;attempt++){
      const {data,error}=await supabase.from("generated_documents").select("id,status,error_message,file_name").eq("id",documentId).maybeSingle();
      if(error)throw error;doc=data;
      if(doc?.status==="ready")break;
      if(doc?.status==="failed")throw new Error(doc.error_message||"تولید PDF ناموفق بود.");
      message.textContent="سند در حال تولید است؛ وضعیت: "+(doc?.status||"در صف")+"…";
      await new Promise(resolve=>setTimeout(resolve,1000));
    }
    if(!doc||doc.status!=="ready"){button.textContent="بررسی وضعیت PDF";message.textContent="پردازش هنوز کامل نشده؛ با همین دکمه وضعیت را دوباره بررسی کن.";return;}
    const {data:signed,error:signedError}=await supabase.functions.invoke("taj-pdf-worker",{body:{action:"signed_url",document_id:documentId}});
    if(signedError)throw signedError;
    if(!signed?.signed_url)throw new Error(signed?.error||"لینک امن PDF دریافت نشد.");
    const dialog=ensurePdfDialog(),frame=dialog.querySelector("#ad-pdf-preview"),save=dialog.querySelector("#ad-pdf-save"),status=dialog.querySelector("#ad-pdf-status"),open=dialog.querySelector("#ad-pdf-open");
    const filename=doc.file_name||"taj-report.pdf";
    dialog.querySelector("#ad-pdf-filename").textContent=filename+" • محدوده انتخاب‌شده";
    frame.src=signed.signed_url;open.href=signed.signed_url;open.textContent="بازکردن PDF (ذخیره دستی)";open.hidden=false;
    status.textContent="پیش‌نمایش گزارش آماده است.";
        configurePdfDownload({dialog,signedUrl:signed.signed_url,filename,status,open,save});
    if(!dialog.open)dialog.showModal();
    message.textContent="PDF محدوده انتخاب‌شده ساخته شد و پیش‌نمایش آن باز شد.";
    delete button.dataset.documentId;button.textContent=previous;
  }catch(error){
    message.textContent="ساخت PDF ناموفق بود: "+(error.message||"خطای نامشخص");
    delete button.dataset.documentId;button.textContent=previous;
  }finally{button.disabled=false;}
}

function renderProfileRecordCards(rows, keys, tableName, module=null, allResults=[]) {
  const section=make("section","record-profile-grid record-profile-grid-"+String(tableName||"records").replace(/[^a-z0-9_-]/gi,"-"));
  section.setAttribute("aria-label","کارت‌های پروفایل "+tableName);
  rows.slice(0,20).forEach((row,index)=>{
    const card=make("article","record-profile-card");
    const avatar=make("div","record-profile-avatar");
    const preferredIdentity=tableName==="cafes"?"name":tableName==="invoices"?"customer_name_snapshot":tableName==="products"?"name":tableName==="product_price_versions"?"price_label":null;
    const identityKey=(preferredIdentity&&keys.includes(preferredIdentity))?preferredIdentity:(keys.find(k=>!["id","organization_id","created_at","updated_at","user_id"].includes(k))||keys[0]);
    const identity=String(row[identityKey]??"رکورد "+(index+1));
    avatar.textContent=identity.trim().slice(0,1)||"•";
    const main=make("div","record-profile-main");
    const head=make("div","record-profile-head");
    head.append(make("b","record-profile-name",identity),make("small","record-profile-index","رکورد "+(index+1)));
    main.append(head);
    const meta=make("div","record-profile-meta");
    const preferredMeta=tableName==="invoices"?["invoice_number","issue_date","status","total","delivery_date"]:tableName==="cafes"?["phone","neighborhood","monthly_consumption_kg","current_supplier"]:tableName==="products"?["group_code","product_type","default_unit","is_active"]:null;
    const metaKeys=preferredMeta?preferredMeta.filter(k=>k!==identityKey&&keys.includes(k)).slice(0,3):keys.filter(k=>k!==identityKey&&!["id","organization_id","created_at","updated_at","user_id"].includes(k)).slice(0,3);
    metaKeys.forEach(k=>{
      const item=make("span","record-profile-chip");
      item.append(make("small","",k),make("b","",formatFieldForUi(k,row[k])));
      meta.append(item);
    });
    main.append(meta);
    const details=make("details","record-profile-details");
    const summary=make("summary","","مشاهده جزئیات و سوابق");
    details.append(summary);
    const body=make("div","record-profile-fields");
    keys.forEach(k=>{
      const field=make("div","record-profile-field");
      field.append(make("small","",k),make("span","",formatFieldForUi(k,row[k])));
      body.append(field);
    });
    details.append(body);
    card.append(avatar,main,details);
    if(tableName==="cafes") {
      const invoiceRows=allResults.find(item=>item.table==="invoices")?.result?.rows||[];
      const relatedInvoices=invoiceRows.filter(invoice=>invoice.cafe_id===row.id || (invoice.customer_name_snapshot&&invoice.customer_name_snapshot===row.name));
      const actions=make("div","record-profile-actions");
      const orders=make("details","record-profile-related");
      const ordersSummary=make("summary","","سفارش‌ها و فاکتورهای این مشتری • "+relatedInvoices.length);
      orders.append(ordersSummary);
      if(relatedInvoices.length) relatedInvoices.slice(0,8).forEach(invoice=>{
        const item=make("article","record-profile-related-row");
        item.append(make("b","","فاکتور "+(invoice.invoice_number??"—")),make("span","",formatPersianDate(invoice.issue_date,false)),make("small","",String(invoice.status||"وضعیت ثبت نشده")+" • "+formatFieldForUi("total",invoice.total)));
        orders.append(item);
      });
      else orders.append(make("small","muted","فاکتوری در منابع بارگذاری‌شده برای این مشتری پیدا نشد."));
      details.append(orders);
      const createOrder=make("button","ghost record-profile-action","ثبت سفارش جدید");
      createOrder.type="button";
      createOrder.addEventListener("click",()=>{
        const sales=state.modules.find(item=>item.module_key==="taj.sales"&&item.is_enabled);
        if(sales) openModule(sales); else showMessage("زیرماژول فروش در ساختار فعال پیدا نشد.");
      });
      actions.append(createOrder);
      card.append(actions);
    }
    if(tableName==="invoices") {
      const invoiceItems=allResults.find(item=>item.table==="invoice_items")?.result?.rows||[];
      const relatedItems=invoiceItems.filter(item=>item.invoice_id===row.id);
      const itemDetails=make("details","record-profile-related");
      itemDetails.append(make("summary","","اقلام فاکتور • "+relatedItems.length));
      if(relatedItems.length) relatedItems.forEach(item=>{
        const line=make("article","record-profile-related-row");
        line.append(make("b","",item.product_name_snapshot||item.product_name||item.product_id||"قلم فاکتور"),make("span","", "تعداد: "+(item.quantity??"—")),make("small","", "قیمت واحد: "+(item.unit_price??"—")+" • جمع: "+(item.line_total??"—")));
        itemDetails.append(line);
      });
      else itemDetails.append(make("small","muted","قلم فاکتوری برای این شناسه در منابع بارگذاری‌شده پیدا نشد."));
      details.append(itemDetails);
      const actions=make("div","record-profile-actions");
      const customer=make("button","ghost record-profile-action","باز کردن CRM مشتری");
      customer.type="button";
      customer.addEventListener("click",()=>{
        const crm=state.modules.find(item=>item.module_key==="taj.crm"&&item.is_enabled);
        if(crm) openModule(crm);
      });
      actions.append(customer);
      card.append(actions);
    }
    section.append(card);
  });
  return section;
}

function renderReadTable(tableName, result, module=null, workflow=null, allResults=[]) {
  const card = make("section", "data-table-card");
  card.dataset.tableName=tableName;
  const head = make("div", "data-table-head");
  head.append(make("h3", "", tableName));
  if (result.error) {
    head.append(make("span", "data-status status-error", "خطای دسترسی/خواندن"));
    card.append(head, make("p", "message", result.error + (result.code ? " • " + result.code : "")));
    return card;
  }
  const rows = Array.isArray(result.rows) ? result.rows : [];
  if (tableName === "products" || tableName === "product_price_versions") card.dataset.rows = JSON.stringify(rows);
  const accessCheck = (state.bootstrap?.table_checks || []).find(item => item.table === tableName);
  const status = rows.length === 0
    ? accessCheck?.status === "rls_filtered_empty"
      ? make("span", "data-status status-empty", "بدون ردیف قابل‌دسترسی با RLS")
      : accessCheck?.status === "empty_or_rls_filtered"
        ? make("span", "data-status status-empty", "بدون ردیف قابل‌مشاهده؛ خالی یا محدودشده با RLS")
        : accessCheck?.status === "empty"
          ? make("span", "data-status status-empty", "جدول واقعاً خالی")
          : make("span", "data-status status-empty", "بدون ردیف قابل‌نمایش")
    : accessCheck?.status === "rls_filtered"
      ? make("span", "data-status status-ok", "خواندن موفق؛ بخشی از داده‌ها با RLS محدود است")
      : make("span", "data-status status-ok", "خواندن موفق");
  head.append(status);
  const meta = make("p", "data-meta", "تعداد کل: " + (result.total_count ?? rows.length) + " • دریافت‌شده: " + rows.length + " • زمان: " + new Date().toLocaleString("fa-IR",{timeZone:"Asia/Tehran",calendar:"persian",numberingSystem:"arabext"}));
  card.append(head, meta);
  if (!rows.length) {
    card.append(make("p", "empty-state", "در این جدول رکوردی برای نمایش وجود ندارد."));
    return card;
  }
  const keys = [...new Set(rows.flatMap(row => Object.keys(row)))];
  card.append(renderProfileRecordCards(rows, keys, tableName, module, allResults));
  const archive=make("details","record-table-archive");
  archive.append(make("summary","","نمایش جدول کامل و فنی"));
  const wrap = make("div", "table-scroll");
  const table = make("table", "live-table");
  const thead = document.createElement("thead");
  const trh = document.createElement("tr");
  const archiveKeys = keys.slice(0, 8);
  for (const key of archiveKeys) trh.append(make("th", "", key));
  thead.append(trh);
  const tbody = document.createElement("tbody");
  for (const row of rows.slice(0, 20)) {
    const tr = document.createElement("tr");
    for (const key of archiveKeys) {
      let value = formatFieldForUi(key,row[key]);
      if (typeof value === "string" && value.length > 180) value = value.slice(0,177) + "…";
      tr.append(make("td","",value));
    }
    tbody.append(tr);
  }
  table.append(thead, tbody);
  wrap.append(table);
  archive.append(wrap);
  card.append(archive);
  if(module && workflow?.write_policy==="confirm" && workflow.workflow?.operational_contract?.write_tables?.includes(tableName) && !["visit_reports","invoices","invoice_items"].includes(tableName) && OPERATIONAL_FORMS[tableName]){
    rows.slice(0,20).forEach((row,index)=>{
      const edit=make("button","ghost","ویرایش ردیف "+(index+1));edit.type="button";
      edit.addEventListener("click",()=>createOperationalEditor(card,module,tableName,row,allResults));
      card.append(edit);
    });
  }
  if ((result.total_count ?? rows.length) > rows.length) {
    card.append(make("p", "data-meta", "برای جلوگیری از بارگذاری حجیم، فعلاً ۵۰ رکورد اول خوانده شده‌اند."));
  }
  if(module && rows.length && PDF_SECTION_TABLES.has(tableName)){
    const orgIds=[...new Set(rows.map(row=>row.organization_id).filter(Boolean))];
    if(orgIds.length===1){
      const exportButton=make("button","ghost section-pdf-button","ساخت PDF و ذخیره در حساب");
      exportButton.type="button";
      const exportMessage=make("p","data-meta section-pdf-message","");
      exportButton.addEventListener("click",()=>generateSectionPdf(module,tableName,orgIds[0],exportButton,exportMessage));
      card.append(exportButton,exportMessage);
    }
  }
  return card;
}


function addField(parent, labelText, name, type = "text", required = false, options = null) {
  const wrap = make("label", "crm-field");
  wrap.append(make("span", "", labelText));
  let input;
  if (type === "select") {
    input = document.createElement("select");
    input.append(new Option("انتخاب کن", ""));
    for (const option of (options || [])) input.append(new Option(option.label, option.value));
  } else if (type === "textarea") {
    input = document.createElement("textarea");
    input.rows = 3;
  } else if(type==="date" || type==="datetime-local") {
    input=createJalaliDateInput(type);
  } else {
    input = document.createElement("input");
    input.type = type;
  }
  input.name = name;
  input.required = required;
  wrap.append(input);
  if(type==="date")attachJalaliCalendarPicker(input,wrap);
  parent.append(wrap);
  return input;
}


function getTehranJalaliMonthInfo(now=new Date()){
  const gregorianFormatter=new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"});
  const jalaliFormatter=new Intl.DateTimeFormat("en-US-u-ca-persian-nu-latn",{timeZone:"Asia/Tehran",year:"numeric",month:"numeric",day:"numeric"});
  const parts=(formatter,date)=>Object.fromEntries(formatter.formatToParts(date).map(part=>[part.type,part.value]));
  const greg=parts(gregorianFormatter,now),base=Date.UTC(Number(greg.year),Number(greg.month)-1,Number(greg.day),12);
  const current=parts(jalaliFormatter,now),key=String(current.year)+"-"+String(current.month);
  let first=null,last=null;
  for(let offset=-35;offset<=35;offset++){
    const p=parts(jalaliFormatter,new Date(base+offset*86400000));
    if(String(p.year)+"-"+String(p.month)===key){if(first===null)first=offset;last=offset;}
  }
  const isoAt=offset=>{const p=parts(gregorianFormatter,new Date(base+offset*86400000));return p.year+"-"+p.month+"-"+p.day;};
  return {year:Number(current.year),month:Number(current.month),day:Number(current.day),daysInMonth:(last??0)-(first??0)+1,
    daysRemaining:Math.max(0,last??0),start:isoAt(first??0),next:isoAt((last??0)+1),today:isoAt(0),tomorrow:isoAt(1)};
}
function renderTajActionsWorkspace(content,module,results){
  const tables=Object.fromEntries(results.map(item=>[item.table,item.result.rows||[]]));
  const cafes=tables.cafes||[],cafeById=new Map(cafes.map(cafe=>[cafe.id,cafe]));
  const now=new Date(),dateInfo=getTehranJalaliMonthInfo(now);
  const section=make("section","taj-actions-workspace");
  section.append(make("div","card-kicker","TAJ • ACTION CONTROL"));
  section.append(make("h3","","اقدامات، پیگیری‌ها و مأموریت‌ها"));
  section.append(make("p","muted","فقط موارد باز با موعد گذشته نمایش داده می‌شوند؛ گروه‌بندی بر اساس محدوده و نام کافه است. این فهرست خواندنی است و وضعیت هیچ پرونده‌ای را خودکار تغییر نمی‌دهد."));
  const list=make("div","crm-overdue-list");
  const dialog=make("section","crm-overdue-dialog");dialog.hidden=true;dialog.setAttribute("role","dialog");dialog.setAttribute("aria-modal","true");
  const close=()=>{dialog.hidden=true;dialog.replaceChildren();};
  const items=[];
  const completedSourceKeys=new Set((tables.operational_missions||[]).filter(row=>
    ["completed","awaiting_review","cancelled","closed"].includes(String(row.status||"").toLowerCase())||
    Boolean(String(row.result_text||row.completion_outcome||"").trim())
  ).filter(row=>row.source_record_type&&row.source_record_id).map(row=>row.source_record_type+":"+row.source_record_id));
  (tables.customer_followups||[]).filter(row=>row.due_at&&new Date(row.due_at)<now&&!["done","completed","cancelled","closed"].includes(String(row.status||"open").toLowerCase())&&!completedSourceKeys.has("customer_followups:"+row.id)).forEach(row=>{
    const cafe=cafeById.get(row.cafe_id);
    items.push({kind:"پیگیری مشتری",title:row.title||"پیگیری بدون عنوان",date:row.due_at,area:cafe?.neighborhood||"محدوده ثبت‌نشده",cafe:cafe?.name||"مشتری نامشخص",details:row.details||"جزئیات ثبت نشده",source:row,cafeId:cafe?.id||row.cafe_id||null});
  });
  (tables.operational_missions||[]).filter(row=>row.deadline_at&&new Date(row.deadline_at)<now&&!["completed","awaiting_review","cancelled","closed","failed"].includes(String(row.status||"planned").toLowerCase())&&!String(row.result_text||row.completion_outcome||"").trim()&&String(row.source_module||"taj").startsWith("taj")&&!["customer_followups","daily_missions"].includes(row.source_record_type)).forEach(row=>{
    const sourceRecord=(tables[row.source_record_type]||[]).find(record=>record.id===row.source_record_id);
    const cafe=cafeById.get(sourceRecord?.cafe_id);
    items.push({kind:"مأموریت عملیاتی",title:row.title||"مأموریت بدون عنوان",date:row.deadline_at,area:cafe?.neighborhood||"مأموریت TAJ",cafe:cafe?.name||"—",details:row.description||row.remaining_items||"گزارش تکمیل ثبت نشده",source:row,cafeId:cafe?.id||null});
  });
  (tables.daily_missions||[]).filter(row=>row.mission_date&&row.mission_date<dateInfo.today).forEach(row=>{
    (tables.mission_stops||[]).filter(stop=>stop.mission_id===row.id&&stop.status==="pending").forEach(stop=>{
      const cafe=cafeById.get(stop.cafe_id);
      items.push({kind:"توقف انجام‌نشده مأموریت",title:"توقف "+(stop.stop_number||"")+" • "+(cafe?.name||"مشتری ثبت‌نشده"),date:row.mission_date,area:row.territory_name_snapshot||cafe?.neighborhood||"محدوده ثبت‌نشده",cafe:cafe?.name||"مشتری نامشخص",details:stop.notes||row.route_notes||"توقف هنوز به‌عنوان ویزیت‌شده ثبت نشده است",source:row,cafeId:cafe?.id||stop.cafe_id||null});
    });
  });
  items.sort((a,b)=>String(a.area).localeCompare(String(b.area),"fa")||String(a.date).localeCompare(String(b.date)));
  const groups=new Map();
  items.forEach(item=>{const key=item.area+"|"+item.cafe;if(!groups.has(key))groups.set(key,{area:item.area,cafe:item.cafe,items:[]});groups.get(key).items.push(item);});
  if(!items.length)list.append(make("p","empty-state","در منابع قابل‌دسترسی، اقدام باز و موعدگذشته‌ای پیدا نشد."));
  groups.forEach(group=>{
    const block=make("section","crm-overdue-group");block.append(make("h5","",group.area+" · "+group.cafe));
    group.items.forEach(item=>{
      const button=make("button","crm-overdue-item");button.type="button";
      button.append(make("b","",item.title),make("small","",item.kind+" • "+formatPersianDate(item.date,false)));
      button.addEventListener("click",()=>{
        const panel=make("section","crm-overdue-panel"),head=make("header","crm-customer-profile-head");
        head.append(make("h4","","جزئیات اقدام"));
        const closeButton=make("button","crm-customer-profile-close","×");closeButton.type="button";closeButton.setAttribute("aria-label","بستن پنجره");closeButton.addEventListener("click",close);
        head.append(closeButton);
        panel.append(head,make("b","",item.title),make("p","", "نوع: "+item.kind+" • محدوده: "+item.area+" • مشتری: "+item.cafe),
          make("p","", "موعد: "+formatPersianDate(item.date,true)),make("p","",item.details));
        if(item.kind==="مأموریت عملیاتی"&&item.source?.id){
          const go=make("button","primary","رفتن به تکمیل مأموریت");go.type="button";
          go.addEventListener("click",()=>openMissionHub("missions",item.source.id));panel.append(go);
        }
        if(item.cafeId){
          const customer=make("button","ghost","باز کردن پرونده مشتری در CRM");customer.type="button";
          customer.addEventListener("click",async()=>{
            const crm=state.modules.find(entry=>entry.module_key==="taj.crm"&&entry.is_enabled);
            if(!crm)return;
            close();await openModule(crm);
            const search=document.querySelector(".crm-customer-search");
            if(search){search.value=item.cafe;search.dispatchEvent(new Event("input",{bubbles:true}));}
            document.querySelector(".crm-customer-directory")?.scrollIntoView({behavior:"smooth",block:"start"});
          });
          panel.append(customer);
        }
        panel.append(make("small","muted","این پنجره فقط جزئیات منبع را نمایش می‌دهد؛ برای ثبت نتیجه از گردش‌کار اصلی استفاده کن."));
        dialog.replaceChildren(panel);dialog.hidden=false;
      });
      block.append(button);
    });
    list.append(block);
  });
  dialog.addEventListener("click",event=>{if(event.target===dialog)close();});
  section.append(make("div","taj-actions-summary",items.length+" اقدام باز و موعدگذشته"),list,dialog);
  content.append(section);
}
function openTajTargetWorkspace(){
  state.pendingTargetDialog=true;
  const crm=state.modules.find(entry=>entry.module_key==="taj.crm"&&entry.is_enabled);
  if(!crm){state.pendingTargetDialog=false;showMessage("زیرماژول CRM برای مدیریت تارگت در ساختار فعال نیست.");return;}
  setNavigationPath(crm.module_key);
  openModule(crm).catch(error=>{state.pendingTargetDialog=false;showMessage("باز کردن فرم تارگت ناموفق بود: "+error.message);});
}
async function renderHomeTajSalesTarget(grid){
  if(!state.session?.user?.id||state.accessProfile==="taj_operator")return;
  const card=make("section","dashboard-sales-target-card");
  card.append(make("h3","","عملکرد فروش TAJ"),make("p","muted","در حال محاسبه فروش و تارگت ماه شمسی…"));
  grid.append(card);
  try{
    const month=getTehranJalaliMonthInfo();
    const {data:members,error:memberError}=await supabase.from("organization_members").select("organization_id,role").eq("user_id",state.session.user.id).eq("status","active").limit(2);
    if(memberError)throw memberError;
    const orgIds=[...new Set((members||[]).map(row=>row.organization_id).filter(Boolean))];    if(orgIds.length!==1){card.querySelector("p").textContent=orgIds.length?"برای چند سازمان، جزئیات تارگت را از پنل TAJ/CRM ببین.":"سازمان فعال این حساب پیدا نشد.";return;}
    if(!["owner","admin"].includes(String(members?.[0]?.role||""))){card.querySelector("p").textContent="نمایش تارگت و جمع فروش برای حساب مدیر سازمان فعال است.";return;}
    const orgId=orgIds[0];
    const [targetResult,salesResult]=await Promise.all([
      supabase.from("taj_sales_targets").select("target_amount_toman,is_enabled").eq("organization_id",orgId).eq("user_id",state.session.user.id).eq("jalali_year",month.year).eq("jalali_month",month.month).maybeSingle(),
      supabase.rpc("get_taj_sales_target_progress",{p_organization_id:orgId,p_start_date:month.start,p_next_date:month.next,p_today:month.today})
    ]);
    if(targetResult.error)throw targetResult.error;if(salesResult.error)throw salesResult.error;
    const sold=Number(salesResult.data?.month_total_toman||0);
    const todaySold=Number(salesResult.data?.today_total_toman||0);
    const target=targetResult.data?.is_enabled?Number(targetResult.data.target_amount_toman||0):0;
    const percent=target>0?Math.min(100,sold/target*100):0;
    const remaining=Math.max(0,target-sold);
    const money=value=>new Intl.NumberFormat("fa-IR",{maximumFractionDigits:0}).format(Math.round(value))+" تومان";
    card.replaceChildren(make("div","dashboard-sales-target-head", "عملکرد فروش TAJ • "+new Intl.DateTimeFormat("fa-IR-u-ca-persian",{timeZone:"Asia/Tehran",year:"numeric",month:"long"}).format(new Date())));
    const ring=make("div","dashboard-sales-target-ring");
    ring.style.setProperty("--target-progress",percent+"%");
    ring.append(make("strong","",target>0?new Intl.NumberFormat("fa-IR",{maximumFractionDigits:1}).format(percent)+"٪":"—"),
      make("small","",month.daysRemaining+" روز تا پایان ماه"));
    const values=make("div","dashboard-sales-target-values");
    values.append(make("span","", "فروش قطعی ماه: "+money(sold)),make("span","", "فروش امروز: "+money(todaySold)),
      make("span","",target>0?"باقی‌مانده: "+money(remaining)+" از "+money(target):"برای شروع، تارگت ماه را در CRM ثبت کن."));
    const button=make("button","ghost","مدیریت تارگت در CRM");button.type="button";
    button.addEventListener("click",async()=>{
      const crm=state.modules.find(entry=>entry.module_key==="taj.crm"&&entry.is_enabled);
      if(!crm)return;await openModule(crm);
      document.querySelector(".crm-sales-target")?.scrollIntoView({behavior:"smooth",block:"center"});
    });
    const createButton=make("button","primary dashboard-target-create","ساخت تارگت جدید");createButton.type="button";
    createButton.addEventListener("click",()=>openTajTargetWorkspace());
    card.append(ring,values,button,createButton);
  }catch(error){
    card.replaceChildren(make("h3","","عملکرد فروش TAJ"),make("p","muted","اطلاعات تارگت در دسترس نیست؛ ثبت جدید از مسیر امن CRM قابل شروع است."));
    const createButton=make("button","primary dashboard-target-create","ساخت تارگت جدید");createButton.type="button";
    createButton.addEventListener("click",()=>openTajTargetWorkspace());
    card.append(createButton);
  }
}

function createCrmWorkspace(content, module, results, readiness = { ready: true, failures: [] }) {
  const tables = Object.fromEntries(results.map(x => [x.table, x.result.rows || []]));
  const cafes = tables.cafes || [];
  const invoices = tables.invoices || [];
  const invoiceItems = tables.invoice_items || [];
  const contacts = tables.customer_contacts || [];
  const allReports = tables.visit_reports || [];
  const operationEvents = tables.operation_events || [];
  const localDailyDraftByDate = new Map();
  const finalReports = (allReports.length ? allReports : (tables.taj_crm_visit_reports_default || []))
    .filter(r => r.status === undefined || r.status === "final");
  const historySchemaReady = allReports.length > 0
    && ["visit_date","cafe_grade_snapshot","territory_name_snapshot","north_boundary_snapshot","south_boundary_snapshot","east_boundary_snapshot","west_boundary_snapshot","no_cooperation_followup_days","conversion_probability","mobile_phone_snapshot","landline_phone_snapshot"].every(key=>Object.prototype.hasOwnProperty.call(allReports[0],key));
  const neighborhoods = tables.taj_neighborhood_catalog || [];
  const territories = tables.territories || [];
  const organizations = tables.organizations || [];
  const orgIds = [...new Set(cafes.map(c => c.organization_id).filter(Boolean))];
  const orgId = orgIds[0] || organizations[0]?.id || allReports.find(r => r.organization_id)?.organization_id;
  const org = organizations.find(x => x.id === orgId);
  const section = make("section", "crm-workspace crm-three-section");
  section.dataset.entryTable="cafes";
  section.append(make("div", "card-kicker", "TAJ CRM • LIVE WORKSPACE"));
  section.append(make("h3", "", "مشتریان و گزارش‌های ویزیت"));
  section.append(make("p", "muted", "گزارش‌های نهایی در ابتدای پنل نمایش داده می‌شوند. پیش‌نویس‌ها در فهرست عادی پنهان‌اند. هیچ اطلاعاتی بدون تأیید نهایی ثبت نمی‌شود."));
  if(!orgId)section.append(make("p","workflow-read-warning","سازمان مجاز از نشست احراز هویت‌شده و RLS دریافت نشد؛ تاریخچه و فرم کامل قابل مشاهده‌اند، اما ثبت نهایی تا دریافت سازمان معتبر قفل است."));
  const meta = make("div", "crm-live-meta");
  meta.append(make("span", "", "خواندن زنده: " + new Date().toLocaleString("fa-IR", { timeZone: "Asia/Tehran" })));
  meta.append(make("span", "", "مشتری: " + cafes.length));
  meta.append(make("span", "", "گزارش نهایی: " + finalReports.length));

  section.append(meta);

  const normalizeCustomerSearch=value=>String(value??"").normalize("NFKC").toLocaleLowerCase("fa")
    .replace(/[يى]/g,"ی").replace(/[ك]/g,"ک").replace(/[ئ]/g,"ی").replace(/[ؤ]/g,"و")
    .replace(/[أإآٱ]/g,"ا").replace(/[ةۀ]/g,"ه").replace(/[\u064B-\u065F\u0670]/g,"")
    .replace(/[\u200c\u200f\u200eـ]/g,"").replace(/\s+/g," ").trim();
  let pendingProfileRow=null;
  const editDistanceAtMostOne=(left,right)=>{
    const a=normalizeCustomerSearch(left),b=normalizeCustomerSearch(right);
    if(!a||!b||Math.abs(a.length-b.length)>1)return false;
    let i=0,j=0,edits=0;
    while(i<a.length&&j<b.length){
      if(a[i]===b[j]){i++;j++;continue;}
      if(++edits>1)return false;
      if(a.length>b.length)i++;else if(b.length>a.length)j++;else{i++;j++;}
    }
    if(i<a.length||j<b.length)edits++;
    return edits<=1;
  };
  const cafeIdentityKey=value=>normalizeCustomerSearch(value).replace(/[\s\p{P}،؛؟!…ـ]/gu,"");
  const cafeNameMatches=(typed,name)=>{
    const q=cafeIdentityKey(typed),candidate=cafeIdentityKey(name);
    if(q.length<3||!candidate)return false;
    if(q===candidate)return true;
    return editDistanceAtMostOne(q,candidate);
  };
  const customerVisitsFor=cafe=>finalReports.filter(report=>report.cafe_id===cafe.id||
    (!report.cafe_id&&normalizeCustomerSearch(report.cafe_name_snapshot)===normalizeCustomerSearch(cafe.name)));
  const customerInvoicesFor=cafe=>invoices.filter(invoice=>invoice.cafe_id===cafe.id);
  const primaryContactFor=cafe=>contacts.find(contact=>contact.cafe_id===cafe.id&&contact.is_primary)||
    contacts.find(contact=>contact.cafe_id===cafe.id&&contact.contact_role==="manager")||
    contacts.find(contact=>contact.cafe_id===cafe.id);
  const lastInteractionFor=cafe=>{
    const dates=[...customerVisitsFor(cafe).map(row=>row.visit_date||row.finalized_at||row.created_at),
      ...customerInvoicesFor(cafe).map(row=>row.issue_date)].filter(Boolean).sort((a,b)=>String(b).localeCompare(String(a)));
    return dates.length?formatPersianDate(dates[0],false):"ثبت نشده";
  };
  const customerStatusFor=cafe=>{
    const operational=String(cafe.cooperation_status||"").toLowerCase();
    const profile=String(cafe.status||"").toLowerCase();
    if(["inactive","archived"].includes(profile)||operational==="temporarily_paused")return {key:"inactive",label:"غیرفعال"};
    if(operational==="active")return {key:"active",label:"فعال"};
    if(profile==="prospect"||["negotiation","near_purchase","unsuccessful"].includes(operational))return {key:"semi",label:"نیمه‌فعال"};
    return {key:"active",label:"فعال"};
  };
  const customerDirectory=make("section","crm-customer-directory");
  const directoryHead=make("div","crm-customer-directory-head");
  const directoryToggle=make("button","crm-customer-directory-toggle","مشتریان");directoryToggle.type="button";directoryToggle.setAttribute("aria-expanded","true");directoryToggle.title="نمایش یا بستن فهرست مشتریان";
  directoryToggle.addEventListener("click",()=>{
    const expanded=directoryToggle.getAttribute("aria-expanded")==="true";
    directoryToggle.setAttribute("aria-expanded",String(!expanded));
    directoryTools.hidden=expanded;customerGrid.hidden=expanded;
  });
  directoryHead.append(directoryToggle,make("h4","","کارت‌های پروفایل مشتریان"));
  directoryHead.append(make("small","muted",cafes.length+" پرونده مشتری از دیتابیس"));
  const directoryTools=make("div","crm-customer-directory-tools");
  const customerSearch=make("input","crm-customer-search");customerSearch.type="search";customerSearch.placeholder="جست‌وجو بر اساس نام کافه، مدیر، محله یا شماره تماس…";
  const customerStatusFilter=make("select","crm-customer-status-filter");
  [["all","همه وضعیت‌ها"],["active","فعال"],["semi","نیمه‌فعال"],["inactive","غیرفعال"]].forEach(([value,label])=>customerStatusFilter.append(new Option(label,value)));
  directoryTools.append(customerSearch,customerStatusFilter);
  const customerPhotoStore="visual-assets";
  let customerPhotoDbPromise=null;
  const customerPhotoUrls=new Map();
  const customerPhotoKey=cafeId=>"image:customer:"+String(cafeId);
  const openCustomerPhotoDb=()=>{
    if(!("indexedDB" in window))return Promise.reject(new Error("INDEXEDDB_UNAVAILABLE"));
    if(customerPhotoDbPromise)return customerPhotoDbPromise;
    customerPhotoDbPromise=new Promise((resolve,reject)=>{
      const request=indexedDB.open("alfa-dragon-visual-customization",1);
      request.onupgradeneeded=()=>{
        if(!request.result.objectStoreNames.contains(customerPhotoStore))request.result.createObjectStore(customerPhotoStore,{keyPath:"key"});
      };
      request.onsuccess=()=>resolve(request.result);
      request.onerror=()=>reject(request.error||new Error("CUSTOMER_PHOTO_DB_OPEN_FAILED"));
      request.onblocked=()=>reject(new Error("CUSTOMER_PHOTO_DB_BLOCKED"));
    });
    return customerPhotoDbPromise;
  };
  const readCustomerPhoto=async cafeId=>{
    const db=await openCustomerPhotoDb();
    return new Promise((resolve,reject)=>{
      const request=db.transaction(customerPhotoStore,"readonly").objectStore(customerPhotoStore).get(customerPhotoKey(cafeId));
      request.onsuccess=()=>resolve(request.result||null);
      request.onerror=()=>reject(request.error||new Error("CUSTOMER_PHOTO_READ_FAILED"));
    });
  };
  const writeCustomerPhoto=async(cafeId,blob)=>{
    const db=await openCustomerPhotoDb();
    const record={key:customerPhotoKey(cafeId),blob,type:blob.type||"image/webp",appearance:0,appearanceAxis:"enhance-positive-v2",blur:0,zoom:100,x:50,y:50,updatedAt:new Date().toISOString()};
    return new Promise((resolve,reject)=>{
      const tx=db.transaction(customerPhotoStore,"readwrite");
      tx.objectStore(customerPhotoStore).put(record);
      tx.oncomplete=()=>resolve(record);
      tx.onerror=()=>reject(tx.error||new Error("CUSTOMER_PHOTO_SAVE_FAILED"));
      tx.onabort=()=>reject(tx.error||new Error("CUSTOMER_PHOTO_SAVE_ABORTED"));
    });
  };
  const decodeCustomerPhoto=async file=>{
    if(typeof createImageBitmap==="function"){
      try{const bitmap=await createImageBitmap(file);return {image:bitmap,dispose:()=>bitmap.close?.()};}
      catch(error){console.warn("createImageBitmap failed; using Image decoder",error);}
    }
    const url=URL.createObjectURL(file);
    try{
      const image=new Image();image.src=url;
      if(typeof image.decode==="function")await image.decode();
      else await new Promise((resolve,reject)=>{image.onload=resolve;image.onerror=()=>reject(new Error("CUSTOMER_PHOTO_DECODE_FAILED"));});
      return {image,dispose:()=>URL.revokeObjectURL(url)};
    }catch(error){URL.revokeObjectURL(url);throw error;}
  };
  const compressCustomerPhoto=async file=>{
    const decoded=await decodeCustomerPhoto(file),bitmap=decoded.image;
    const scale=Math.min(1,1100/Math.max(bitmap.width,bitmap.height));
    const canvas=document.createElement("canvas");
    canvas.width=Math.max(1,Math.round(bitmap.width*scale));canvas.height=Math.max(1,Math.round(bitmap.height*scale));
    const context=canvas.getContext("2d");
    try{if(!context)throw new Error("CUSTOMER_PHOTO_CANVAS_UNAVAILABLE");context.drawImage(bitmap,0,0,canvas.width,canvas.height);}
    finally{decoded.dispose();}
    const toBlob=type=>new Promise((resolve,reject)=>canvas.toBlob(blob=>blob?resolve(blob):reject(new Error("CUSTOMER_PHOTO_ENCODE_FAILED")),type,.84));
    try{return await toBlob("image/webp");}catch(_){return await toBlob("image/jpeg");}
  };
  const applyCustomerPhoto=(cafeId,image,initials,blob)=>{
    if(!blob)return;
    const visibleCard=Array.from(document.querySelectorAll(".crm-customer-card"))
      .find(card=>card.dataset.customerId===String(cafeId)&&card.getClientRects().length>0);
    const currentCard=visibleCard||Array.from(customerGrid.querySelectorAll(".crm-customer-card"))
      .find(card=>card.dataset.customerId===String(cafeId));
    const targetImage=currentCard?.querySelector(".crm-customer-avatar img")||(image?.isConnected?image:null);
    const targetInitials=currentCard?.querySelector(".crm-customer-avatar span")||(initials?.isConnected?initials:null);
    if(!targetImage)throw new Error("CUSTOMER_PHOTO_TARGET_CARD_NOT_FOUND");
    const key=customerPhotoKey(cafeId),previous=customerPhotoUrls.get(key);
    if(previous)URL.revokeObjectURL(previous);
    const url=URL.createObjectURL(blob);customerPhotoUrls.set(key,url);
    targetImage.src=url;targetImage.hidden=false;if(targetInitials)targetInitials.hidden=true;
  };
  const loadCustomerPhoto=async(cafeId,image,initials)=>{
    try{const record=await readCustomerPhoto(cafeId);if(record?.blob&&image?.isConnected)applyCustomerPhoto(cafeId,image,initials,record.blob);}
    catch(error){console.warn("Customer photo load failed",error);}
  };
  const customerGrid=make("div","crm-customer-grid");
  let canManageTarget=false,currentProfileCafe=null;
  const customerProfileDialog=make("section","crm-customer-profile-dialog");
  customerProfileDialog.hidden=true;customerProfileDialog.setAttribute("role","dialog");customerProfileDialog.setAttribute("aria-modal","true");
  const activeCustomerEditKey="alfa-dragon-taj-crm-active-customer-profile-v1";
  const closeCustomerProfile=()=>{
    customerProfileDialog.hidden=true;
    customerProfileDialog.replaceChildren();
    try{localStorage.removeItem(activeCustomerEditKey);}catch(_){}
  };
  const openCustomerIdentityEditor=(cafe,requestedStatus=null)=>{
    try{localStorage.setItem(activeCustomerEditKey,JSON.stringify({userId:state.session?.user?.id||null,cafeId:String(cafe.id),openedAt:Date.now()}));}catch(_){}
    const panel=make("section","crm-customer-profile-panel crm-customer-identity-editor");
    const head=make("header","crm-customer-profile-head");head.append(make("h4","","ویرایش اطلاعات هویتی مشتری"));
    const close=make("button","crm-customer-profile-close","×");close.type="button";close.addEventListener("click",closeCustomerProfile);head.append(close);panel.append(head);
    panel.append(make("p","muted","تغییرات ابتدا پیش‌نمایش می‌شوند؛ تا تأیید نهایی هیچ داده‌ای ذخیره نمی‌شود."));
    const form=make("form","crm-customer-edit-form"),fields={};
    const addEdit=(key,label,value,type="text")=>{
      const wrap=make("label","form-field");wrap.append(make("span","",label));
      const input=make(type==="textarea"?"textarea":"input","");
      if(type!=="textarea")input.type=type;
      input.name=key;input.value=String(value??"");wrap.append(input);form.append(wrap);fields[key]=input;return input;
    };
    addEdit("name","نام کافه",cafe.name);
    addEdit("neighborhood","محدوده",cafe.neighborhood);
    addEdit("address","آدرس",cafe.address,"textarea");
    addEdit("phone","شماره تماس",cafe.phone,"tel");
    addEdit("needs_summary","نیازها و لاین مصرفی",cafe.needs_summary,"textarea");
    addEdit("city","شهر",cafe.city);
    const monthlyConsumptionField=addEdit("monthly_consumption_kg","مصرف ماهانه تقریبی (کیلوگرم)",cafe.monthly_consumption_kg,"number");
    monthlyConsumptionField.min="0";monthlyConsumptionField.step="0.1";
    addEdit("current_supplier","تأمین‌کننده فعلی",cafe.current_supplier);
    addEdit("notes","توضیحات پرونده مشتری",cafe.notes,"textarea");
    const cooperationWrap=make("label","form-field");cooperationWrap.append(make("span","","وضعیت فعالیت مشتری"));
    const cooperationField=make("select","");cooperationField.name="cooperation_status";
    [
      {value:"active",label:"فعال"},
      {value:"negotiation",label:"نیمه‌فعال"},
      {value:"temporarily_paused",label:"غیرفعال"}
    ].forEach(option=>cooperationField.append(new Option(option.label,option.value)));
    cooperationField.value=["active","negotiation","near_purchase","unsuccessful","temporarily_paused"].includes(String(cafe.cooperation_status||""))
      ? (cafe.cooperation_status==="near_purchase"||cafe.cooperation_status==="unsuccessful"?"negotiation":cafe.cooperation_status)
      : (String(cafe.status||"")==="inactive"||String(cafe.status||"")==="archived"?"temporarily_paused":String(cafe.status||"")==="prospect"?"negotiation":"active");
    if(["active","negotiation","temporarily_paused"].includes(String(requestedStatus||"")))cooperationField.value=requestedStatus;
    cooperationWrap.append(cooperationField);form.append(cooperationWrap);fields.cooperation_status=cooperationField;
    const profileDraftId="customer-profile:"+String(state.session?.user?.id||"anonymous")+":"+String(cafe.id);
    const draftButton=make("button","ghost crm-customer-edit-draft","پیش‌نویس • ذخیره خودکار فعال");draftButton.type="button";
    const preview=make("pre","crm-customer-edit-preview hidden",""),message=make("p","message","");
    const review=make("button","ghost","پیش‌نمایش تغییرات");review.type="submit";
    const confirm=make("button","primary","تأیید نهایی و ذخیره");confirm.type="button";confirm.disabled=true;
    let pending=null,draftTimer=0;
    const profileDraftPayload=()=>Object.fromEntries(Object.entries(fields).map(([key,input])=>[key,input.value]));
    const saveProfileDraft=async()=>{
      if(!form.isConnected)return false;
      const payload=profileDraftPayload();
      if(!Object.values(payload).some(value=>String(value??"").length>0))return false;
      const now=new Date().toISOString();
      const record={id:profileDraftId,kind:"customer-profile",organization_id:orgId||null,user_id:state.session?.user?.id||null,title:"پروفایل "+(payload.name||cafe.name||"مشتری"),created_at:now,updated_at:now,payload};
      try{
        await saveLocalCrmDraft(record);
        const date=formatPersianDate(now,false);
        draftButton.textContent="پیش‌نویس • "+(payload.name||cafe.name||"مشتری")+" • "+date;
        return true;
      }catch(error){console.warn("Customer profile draft save failed",error);return false;}
    };
    const restoreProfileDraft=async()=>{
      try{
        const record=await readLocalCrmDraft(profileDraftId);
        if(!record?.payload)return false;
        Object.entries(fields).forEach(([key,input])=>{if(Object.prototype.hasOwnProperty.call(record.payload,key))input.value=record.payload[key]??"";});
        const date=formatPersianDate(record.updated_at||record.created_at,false);
        draftButton.textContent="پیش‌نویس • "+(record.payload.name||cafe.name||"مشتری")+" • "+date;
        message.textContent="پیش‌نویس پروفایل مشتری بازیابی شد.";
        return true;
      }catch(error){console.warn("Customer profile draft restore failed",error);return false;}
    };
    const scheduleProfileDraft=()=>{
      if(draftTimer)clearTimeout(draftTimer);
      draftTimer=setTimeout(()=>{void saveProfileDraft();},180);
    };
    form.addEventListener("input",scheduleProfileDraft);
    form.addEventListener("change",scheduleProfileDraft);
    document.addEventListener("visibilitychange",()=>{if(document.visibilityState==="hidden"&&form.isConnected)void saveProfileDraft();});
    window.addEventListener("pagehide",()=>{if(form.isConnected)void saveProfileDraft();});
    draftButton.addEventListener("click",async()=>{
      const restored=await restoreProfileDraft();
      if(!restored)showMessage(await saveProfileDraft()?"پیش‌نویس پروفایل روی همین دستگاه ذخیره شد.":"پیش‌نویس پروفایل قابل ذخیره نیست.");
    });
    form.append(draftButton,review,preview,confirm,message);
    void restoreProfileDraft();
    form.addEventListener("submit",event=>{
      event.preventDefault();
      pending=Object.fromEntries(Object.entries(fields).map(([key,input])=>[key,input.value.trim()||null]));
      if(!pending.name){message.textContent="نام کافه الزامی است.";confirm.disabled=true;return;}
      const monthlyRaw=String(pending.monthly_consumption_kg??"").trim();
      if(monthlyRaw!==""&&(!Number.isFinite(Number(monthlyRaw))||Number(monthlyRaw)<0)){
        message.textContent="مصرف ماهانه باید عددی معتبر و غیرمنفی باشد.";confirm.disabled=true;return;
      }
      pending.monthly_consumption_kg=monthlyRaw===""?null:Number(monthlyRaw);
      preview.textContent=JSON.stringify({مشتری:cafe.name,تغییرات:pending},null,2);
      preview.classList.remove("hidden");confirm.disabled=false;message.textContent="پیش‌نمایش آماده است.";
    });
    confirm.addEventListener("click",async()=>{
      if(!pending||confirm.disabled)return;
      confirm.disabled=true;review.disabled=true;message.textContent="در حال ذخیره و بازخوانی اطلاعات…";
      try{
        const {data,error}=await supabase.from("cafes").update({...pending,updated_at:new Date().toISOString()}).eq("id",cafe.id).eq("organization_id",orgId).select("id,name,city,neighborhood,address,phone,needs_summary,monthly_consumption_kg,current_supplier,notes,cooperation_status").single();
        if(error||!data)throw error||new Error("رکورد مشتری بازخوانی نشد.");
        Object.assign(cafe,data);message.textContent="اطلاعات مشتری ذخیره و بازخوانی شد.";
        await deleteLocalCrmDraft(profileDraftId);
        renderCustomerDirectory();closeCustomerProfile();
      }catch(error){message.textContent="ذخیره ناموفق بود: "+(error.message||"خطای نامشخص");confirm.disabled=false;review.disabled=false;}
    });
    panel.append(form);customerProfileDialog.replaceChildren(panel);customerProfileDialog.hidden=false;
  };
  const openSalesForCustomer=async cafeId=>{
    const salesModule=state.modules.find(item=>item.module_key==="taj.sales"&&item.is_enabled!==false);
    if(!salesModule){showMessage("زیرماژول فروش در ساختار فعال پیدا نشد.");return;}
    if(customerListDialog.open)customerListDialog.close();
    closeCustomerProfile();
    state.pendingSalesCafeId=String(cafeId);
    await openModule(salesModule);
    const customerSelect=document.querySelector('.taj-sales-workspace select[name="sales_cafe_id"]');
    if(customerSelect){
      customerSelect.value=String(cafeId);
      customerSelect.dispatchEvent(new Event("change",{bubbles:true}));
      state.pendingSalesCafeId=null;
    }
  };
  const openCustomerProfile=cafe=>{
    const contact=primaryContactFor(cafe);
    const visits=customerVisitsFor(cafe).slice().sort((a,b)=>String(b.visit_date||b.created_at||"").localeCompare(String(a.visit_date||a.created_at||"")));
    const orders=customerInvoicesFor(cafe).slice().sort((a,b)=>String(b.issue_date||"").localeCompare(String(a.issue_date||"")));
    const panel=make("section","crm-customer-profile-panel");
    const header=make("header","crm-customer-profile-head");
    header.append(make("h4","","کارت و پروفایل مشتری"));
    const close=make("button","crm-customer-profile-close","×");close.type="button";close.setAttribute("aria-label","بستن پنجره");close.addEventListener("click",closeCustomerProfile);
    header.append(close);panel.append(header);
    const identity=make("div","crm-customer-profile-block");
    identity.append(make("h5","","مشتریان · محدوده "+(cafe.neighborhood||"ثبت‌نشده")));
    identity.append(make("b","",cafe.name||"کافه بدون نام"));
    identity.append(make("small","data-meta","شناسه یکتای مشتری: "+cafe.id));
    identity.append(make("p","", "مدیر: "+(contact?.full_name||"ثبت نشده")+" • "+(contact?.role_title||contact?.contact_role||"سمت ثبت نشده")));
    identity.append(make("p","", "شماره تماس: "+(contact?.phone||cafe.phone||"ثبت نشده")));
    identity.append(make("p","", "نیازها: "+(cafe.needs_summary||"ثبت نشده")));
    identity.append(make("p","", "آدرس: "+(cafe.address||"ثبت نشده")));
    const status=customerStatusFor(cafe);identity.append(make("span","crm-customer-status is-"+status.key,"وضعیت مشتری: "+status.label));
    panel.append(identity);
    const profileActions=make("nav","crm-customer-profile-actions");
    const salesModule=state.modules.find(item=>item.module_key==="taj.sales"&&item.is_enabled!==false);
    if(canManageTarget&&salesModule){
      const newInvoice=make("button","primary crm-customer-new-invoice","＋ فاکتور جدید");newInvoice.type="button";
      newInvoice.addEventListener("click",async()=>{
        closeCustomerProfile();
        try{await openSalesForCustomer(cafe.id);}catch(error){state.pendingSalesCafeId=null;showMessage("باز کردن فرم فاکتور ناموفق بود: "+(error.message||"خطای نامشخص"));}
      });
      profileActions.append(newInvoice);
    }
    if(profileActions.childElementCount)panel.append(profileActions);
    const profileContent=make("div","crm-customer-profile-content");panel.append(profileContent);
    const invoiceBlock=make("section","crm-customer-profile-block");
    invoiceBlock.append(make("h5","","سوابق سفارشات و فاکتورها"+(canManageTarget?" • "+orders.length:"")));
    if(!canManageTarget)invoiceBlock.append(make("p","muted","سوابق فاکتور و خروجی PDF فقط برای حساب مدیر سازمان قابل‌دسترسی است."));
    else if(orders.length){
      const monthGroups=new Map();
      orders.forEach(invoice=>{
        const d=invoice.issue_date?new Date(invoice.issue_date+"T12:00:00+03:30"):null;
        const month=d&&!Number.isNaN(d.getTime())?new Intl.DateTimeFormat("fa-IR-u-ca-persian",{timeZone:"Asia/Tehran",year:"numeric",month:"long"}).format(d):"ماه نامشخص";
        if(!monthGroups.has(month))monthGroups.set(month,[]);
        monthGroups.get(month).push(invoice);
      });
      monthGroups.forEach((group,month)=>{
        const monthSection=make("div","crm-customer-profile-block");monthSection.append(make("h5","",month));
        group.forEach(invoice=>{
          const row=make("article","crm-customer-invoice-row");
          const title=make("div","");
          const invoiceStatusLabel=invoice.status==="final"?"نهایی":invoice.status==="void"?"ابطال‌شده":invoice.status==="draft"?"پیش‌نویس":String(invoice.status||"وضعیت نامشخص");
          title.append(make("b","", "فاکتور "+(invoice.invoice_number??"—")+" • "+formatPersianDate(invoice.issue_date,false)),make("small","",invoiceStatusLabel+" • "+formatFieldForUi("total",invoice.total)));
          const open=make("button","","نمایش فاکتور");open.type="button";
          const detail=make("div","crm-customer-invoice-detail");detail.hidden=true;
          const items=invoiceItems.filter(item=>item.invoice_id===invoice.id).sort((a,b)=>Number(a.sort_order||0)-Number(b.sort_order||0));
          detail.append(make("p","", "نام مشتری: "+(invoice.customer_name_snapshot||cafe.name)+" • تاریخ صدور: "+formatPersianDate(invoice.issue_date,false)));
          detail.append(make("p","", "مدیر: "+(invoice.manager_name_snapshot||contact?.full_name||"ثبت نشده")+" • تماس: "+(invoice.phone_snapshot||contact?.phone||cafe.phone||"ثبت نشده")));
          if(invoice.status==="void")detail.append(make("p","muted","علت ابطال: "+(invoice.void_reason||"ثبت نشده")+" • تاریخ ابطال: "+formatPersianDate(invoice.voided_at||invoice.updated_at,false)));
          const invoiceCurrency=invoice.currency==="TOMAN"||invoice.currency==="IRT"?" تومان":invoice.currency==="IRR"?" ریال":invoice.currency?" "+invoice.currency:"";
          const formatInvoiceAmount=value=>new Intl.NumberFormat("fa-IR",{maximumFractionDigits:0}).format(Number(value)||0)+invoiceCurrency;
          items.forEach(item=>{
            const line=make("div","crm-customer-invoice-line");
            line.append(make("b","",item.product_name_snapshot||"محصول"),make("span","",String(item.quantity??"—")+" "+(item.unit||"")),make("span","", "واحد: "+formatInvoiceAmount(item.unit_price)),make("span","", "جمع: "+formatInvoiceAmount(item.line_total??(Number(item.quantity||0)*Number(item.unit_price||0)))));
            detail.append(line);
          });
          detail.append(make("b","", "جمع نهایی: "+formatInvoiceAmount(invoice.total)));
          if(invoice.status==="final"){
            const pdf=make("button","ghost","ساخت PDF و دانلود همین فاکتور");pdf.type="button";
            const pdfMessage=make("small","data-meta","");
            pdf.addEventListener("click",()=>generateInvoicePdf(module,invoice,pdf,pdfMessage));
            detail.append(pdf,pdfMessage);
            if(canManageTarget){
              const voidButton=make("button","danger","ابطال کنترل‌شده فاکتور");voidButton.type="button";
              const voidMessage=make("small","data-meta","");
              voidButton.addEventListener("click",async()=>{
                const reason=window.prompt("علت ابطال فاکتور را وارد کن (حداقل ۵ نویسه):");
                if(!reason||reason.trim().length<5)return;
                if(!window.confirm("فاکتور حذف نمی‌شود؛ وضعیت آن به «ابطال‌شده» تغییر می‌کند و سابقه اقلام حفظ می‌شود. تأیید نهایی می‌کنی؟"))return;
                voidButton.disabled=true;
                try{
                  const {data,error}=await supabase.rpc("alfa_dragon_void_invoice",{p_invoice_id:invoice.id,p_reason:reason.trim(),p_confirm:true});
                  if(error)throw error;
                  invoice.status="void";invoice.void_reason=reason.trim();invoice.voided_at=data?.voided_at||new Date().toISOString();
                  await loadSalesTarget();openCustomerProfile(cafe);
                }catch(error){voidMessage.textContent="ابطال انجام نشد: "+(error.message||"خطای نامشخص");voidButton.disabled=false;}
              });
              detail.append(voidButton,voidMessage,make("small","muted","برای اصلاح، فاکتور جایگزین صادر کن و سپس فاکتور قبلی را با علت اصلاح ابطال کن."));
            }
          }else detail.append(make("small","muted","فاکتور پیش‌نویس یا ابطال‌شده است؛ خروجی رسمی PDF برای آن فعال نیست."));
          open.addEventListener("click",()=>{detail.hidden=!detail.hidden;open.textContent=detail.hidden?"نمایش فاکتور":"بستن جزئیات";});
          row.append(title,open);monthSection.append(row,detail);
        });
        invoiceBlock.append(monthSection);
      });
    }else invoiceBlock.append(make("p","empty-state","سفارشی برای این مشتری در فاکتورهای قابل‌دسترسی ثبت نشده است."));
    profileContent.append(invoiceBlock);
    customerProfileDialog.replaceChildren(panel);customerProfileDialog.hidden=false;
  };
  const renderCustomerDirectory=()=>{
    customerPhotoUrls.forEach(url=>URL.revokeObjectURL(url));customerPhotoUrls.clear();
    customerGrid.replaceChildren();
    const query=normalizeCustomerSearch(customerSearch.value);
    const filtered=cafes.filter(cafe=>{
      const contact=primaryContactFor(cafe),status=customerStatusFor(cafe);
      const searchable=normalizeCustomerSearch([cafe.name,cafe.neighborhood,cafe.address,cafe.phone,cafe.needs_summary,contact?.full_name,contact?.phone].filter(Boolean).join(" "));
      return (!query||searchable.includes(query))&&(customerStatusFilter.value==="all"||status.key===customerStatusFilter.value);
    });
    if(!filtered.length){customerGrid.append(make("p","empty-state",cafes.length?"مشتری‌ای با این جست‌وجو یا وضعیت پیدا نشد.":"هنوز پرونده مشتری واقعی در این منبع قابل‌دسترسی وجود ندارد."));return;}
    filtered.forEach(cafe=>{
      const contact=primaryContactFor(cafe),status=customerStatusFor(cafe);
      const card=make("article","crm-customer-card");card.dataset.customerId=String(cafe.id);
      const avatar=make("div","crm-customer-avatar");
      const initials=make("span","",String(cafe.name||"ک").trim().slice(0,1)||"ک");
      const image=make("img","");image.alt="تصویر "+(cafe.name||"مشتری");image.hidden=true;
      const photoButton=make("button","crm-customer-photo-add","＋");photoButton.type="button";photoButton.title="افزودن تصویر مشتری";photoButton.setAttribute("aria-label","افزودن تصویر "+(cafe.name||"مشتری"));
      const photoInput=make("input","crm-customer-photo-input");photoInput.type="file";photoInput.accept="image/*";photoInput.hidden=true;photoInput.tabIndex=-1;photoInput.setAttribute("aria-label","انتخاب تصویر مشتری");
      avatar.append(initials,image,photoButton,photoInput);
      photoButton.addEventListener("click",event=>{event.stopPropagation();photoInput.click();});
      photoInput.addEventListener("change",async()=>{
        const file=photoInput.files?.[0];photoInput.value="";if(!file)return;
        if(file.type&&!file.type.startsWith("image/")){showMessage("فقط فایل تصویری برای پروفایل مشتری انتخاب کن.");return;}
        if(file.size>12*1024*1024){showMessage("حجم تصویر مشتری باید کمتر از ۱۲ مگابایت باشد.");return;}
        photoButton.disabled=true;
        try{const blob=await compressCustomerPhoto(file);await writeCustomerPhoto(cafe.id,blob);applyCustomerPhoto(cafe.id,image,initials,blob);showMessage("تصویر "+(cafe.name||"مشتری")+" روی همین دستگاه ذخیره شد.");}
        catch(error){console.error("Customer photo save failed",error);showMessage("ذخیره تصویر مشتری ناموفق بود؛ فضای ذخیره‌سازی دستگاه را بررسی کن.");}
        finally{photoButton.disabled=false;}
      });
      void loadCustomerPhoto(cafe.id,image,initials);
      const main=make("div","crm-customer-card-main");
      const title=make("div","crm-customer-card-title");title.append(make("strong","",cafe.name||"کافه بدون نام"),make("span","crm-customer-status is-"+status.key,status.label));
      const meta=make("div","crm-customer-card-meta");
      meta.append(make("span","", "مدیر: "+(contact?.full_name||"ثبت نشده")));
      meta.append(make("span","", "تماس: "+(contact?.phone||cafe.phone||"ثبت نشده")));
      meta.append(make("span","", "نیازها: "+(cafe.needs_summary||"ثبت نشده")));
      meta.append(make("span","", "آدرس: "+(cafe.address||"ثبت نشده")));
      main.append(title,meta);
      const footer=make("div","crm-customer-card-footer");
      const statusStrip=make("div","crm-customer-status-strip");
      [["active","فعال","active"],["semi","نیمه‌فعال","negotiation"],["inactive","غیرفعال","temporarily_paused"]].forEach(([key,label,dbStatus])=>{
        const item=make("button","crm-customer-status-option is-"+key+(status.key===key?" is-selected":"")+(status.key===key?"":" is-muted"),label);
        item.type="button";item.setAttribute("aria-label","وضعیت "+label+(status.key===key?"، وضعیت فعلی مشتری":""));
        item.setAttribute("aria-pressed",String(status.key===key));item.title="بازکردن ویرایش وضعیت مشتری: "+label;
        item.addEventListener("click",event=>{event.stopPropagation();openCustomerIdentityEditor(cafe,dbStatus);});
        statusStrip.append(item);
      });
      // Keep edit independent of the clipped footer/status row for reliable taps.
      const edit=make("button","crm-customer-edit","✎");edit.type="button";edit.title="ویرایش اطلاعات هویتی مشتری";edit.setAttribute("aria-label","ویرایش اطلاعات "+(cafe.name||"مشتری"));
      edit.addEventListener("click",event=>{event.stopPropagation();openCustomerIdentityEditor(cafe);});
      footer.append(statusStrip);card.append(avatar,main,footer,edit);
      card.addEventListener("click",event=>{
        if(event.target.closest("button"))return;
        if(pendingProfileRow){
          pendingProfileRow.selectExistingCafe(cafe);
          pendingProfileRow=null;
          if(customerListDialog.open)customerListDialog.close();
          return;
        }
        openCustomerProfile(cafe);
      });
      customerGrid.append(card);
    });
  };
  customerSearch.addEventListener("input",renderCustomerDirectory);customerStatusFilter.addEventListener("change",renderCustomerDirectory);
  customerProfileDialog.addEventListener("click",event=>{if(event.target===customerProfileDialog)closeCustomerProfile();});
  customerDirectory.append(directoryHead,directoryTools,customerGrid,customerProfileDialog);
  renderCustomerDirectory();

  const customerActionBar=make("div","crm-customer-action-bar");
  const registerCustomerLaunch=make("button","primary crm-customer-register-launch","ثبت پروفایل مشتری جدید");
  registerCustomerLaunch.type="button";
  const customerListLaunch=make("button","ghost crm-customer-list-launch","مشاهده لیست مشتریان");
  customerListLaunch.type="button";
  customerActionBar.append(registerCustomerLaunch,customerListLaunch);

  const customerListDialog=document.createElement("dialog");
  customerListDialog.className="crm-customer-list-dialog";
  customerListDialog.setAttribute("aria-label","فهرست مشتریان TAJ");
  const customerListClose=make("button","crm-customer-profile-close crm-customer-list-close","×");
  customerListClose.type="button";customerListClose.setAttribute("aria-label","بستن فهرست مشتریان");
  directoryHead.append(customerListClose);
  customerListClose.addEventListener("click",()=>customerListDialog.close());
  customerListDialog.append(customerDirectory);
  customerListDialog.addEventListener("click",event=>{if(event.target===customerListDialog)customerListDialog.close();});
  customerListLaunch.addEventListener("click",()=>{
    if(!customerListDialog.open)customerListDialog.showModal();
    renderCustomerDirectory();
  });
  let activeCustomerEdit=null;
  try{activeCustomerEdit=JSON.parse(localStorage.getItem(activeCustomerEditKey)||"null");}catch(_){}

  const customerRegisterDialog=document.createElement("dialog");
  customerRegisterDialog.className="crm-customer-register-dialog";
  customerRegisterDialog.setAttribute("aria-label","ثبت پروفایل مشتری جدید");
  const registerPanel=make("section","crm-customer-register-panel");
  const registerHead=make("header","crm-customer-profile-head");
  registerHead.append(make("h4","","ثبت پروفایل مشتری جدید"));
  const registerClose=make("button","crm-customer-profile-close","×");registerClose.type="button";
  registerClose.setAttribute("aria-label","بستن فرم ثبت مشتری");
  registerClose.addEventListener("click",()=>customerRegisterDialog.close());
  registerHead.append(registerClose);
  const registerHint=make("p","muted","اطلاعات هویتی و راه‌های تماس مشتری را ثبت کن. ثبت گزارش ویزیت از این فرم انجام نمی‌شود.");
  const registerForm=make("form","crm-customer-register-form");
  const registerFields={};
  const addRegisterField=(key,label,type="text",required=false)=>{
    const wrap=make("label","form-field");wrap.append(make("span","",label));
    const input=make(type==="textarea"?"textarea":"input","");
    if(type!=="textarea")input.type=type;
    input.name=key;input.required=required;
    if(type==="textarea")input.rows=2;
    wrap.append(input);registerForm.append(wrap);registerFields[key]=input;
    return input;
  };
  addRegisterField("name","نام کافه / مشتری","text",true);
  addRegisterField("phone","شماره تماس کافه","tel");
  addRegisterField("neighborhood","محله / محدوده");
  const territoryWrap=make("label","form-field");territoryWrap.append(make("span","","محدوده عملیاتی"));
  const territorySelect=make("select","");territorySelect.name="territory_id";
  territorySelect.append(new Option("بدون محدوده مشخص",""));
  territories.forEach(territory=>territorySelect.append(new Option(territory.name,territory.id)));
  territoryWrap.append(territorySelect);registerForm.append(territoryWrap);registerFields.territory_id=territorySelect;
  addRegisterField("address","آدرس کامل","textarea");
  addRegisterField("city","شهر");
  registerFields.city.value="تهران";
  addRegisterField("monthly_consumption_kg","مصرف ماهانه تقریبی (کیلوگرم)","number");
  registerFields.monthly_consumption_kg.min="0";
  registerFields.monthly_consumption_kg.step="0.1";
  addRegisterField("current_supplier","تأمین‌کننده فعلی");
  addRegisterField("needs_summary","نیازها و لاین مصرفی","textarea");
  addRegisterField("notes","توضیحات پرونده مشتری","textarea");
  registerForm.append(make("h5","crm-customer-register-subtitle","اطلاعات مدیر / مخاطب اصلی"));
  addRegisterField("manager_name","نام مدیر یا مخاطب اصلی");
  addRegisterField("manager_role","سمت");
  addRegisterField("manager_phone","شماره تماس مدیر");
  addRegisterField("manager_notes","توضیحات مخاطب","textarea");
  const registerPreview=make("pre","crm-customer-register-preview hidden","");
  const registerMessage=make("p","message","");
  const registerPreviewButton=make("button","ghost","پیش‌نمایش اطلاعات");registerPreviewButton.type="submit";
  const registerConfirm=make("button","primary","تأیید نهایی و ثبت پروفایل");registerConfirm.type="button";registerConfirm.disabled=true;
  registerForm.append(registerPreviewButton,registerPreview,registerConfirm,registerMessage);
  const registerDraftId="customer-register:"+String(state.session?.user?.id||"anonymous");
  const registerDraftStatus=make("p","muted crm-customer-register-draft-status","پیش‌نویس این فرم فقط روی همین دستگاه ذخیره می‌شود.");
  registerForm.insertBefore(registerDraftStatus,registerPreviewButton);
  let registerDraftTimer=0;
  const registerDraftPayload=()=>Object.fromEntries(Object.entries(registerFields).map(([key,input])=>[key,input.value]));
  const saveCustomerRegisterDraft=async()=>{
    if(!registerForm.isConnected)return false;
    const payload=registerDraftPayload();
    const hasContent=Object.entries(payload).some(([key,value])=>key!=="city"&&String(value??"").trim()!=="");
    if(!hasContent)return false;
    const now=new Date().toISOString();
    const record={id:registerDraftId,kind:"customer-register",organization_id:orgId||null,user_id:state.session?.user?.id||null,title:"ثبت پروفایل "+(payload.name||"مشتری جدید"),created_at:now,updated_at:now,payload};
    try{
      await saveLocalCrmDraft(record);
      registerDraftStatus.textContent="پیش‌نویس خودکار ذخیره شد؛ با بازکردن همین فرم ادامه بده.";
      registerCustomerLaunch.textContent="ادامه پیش‌نویس پروفایل مشتری";
      return true;
    }catch(error){console.warn("Customer registration draft save failed",error);registerDraftStatus.textContent="ذخیره پیش‌نویس ناموفق بود.";return false;}
  };
  const restoreCustomerRegisterDraft=async()=>{
    try{
      const record=await readLocalCrmDraft(registerDraftId);
      if(!record?.payload)return false;
      Object.entries(registerFields).forEach(([key,input])=>{if(Object.prototype.hasOwnProperty.call(record.payload,key))input.value=record.payload[key]??"";});
      registerDraftStatus.textContent="پیش‌نویس پروفایل مشتری بازیابی شد؛ پس از بازبینی می‌توانی ادامه بدهی.";
      registerCustomerLaunch.textContent="ادامه پیش‌نویس پروفایل مشتری";
      return true;
    }catch(error){console.warn("Customer registration draft restore failed",error);return false;}
  };
  const scheduleCustomerRegisterDraft=()=>{
    if(registerDraftTimer)clearTimeout(registerDraftTimer);
    registerDraftTimer=setTimeout(()=>{void saveCustomerRegisterDraft();},180);
  };
  registerForm.addEventListener("input",scheduleCustomerRegisterDraft);
  registerForm.addEventListener("change",scheduleCustomerRegisterDraft);
  document.addEventListener("visibilitychange",()=>{if(document.visibilityState==="hidden"&&customerRegisterDialog.open)void saveCustomerRegisterDraft();});
  window.addEventListener("pagehide",()=>{if(customerRegisterDialog.open)void saveCustomerRegisterDraft();});
  void readLocalCrmDraft(registerDraftId).then(record=>{if(record)registerCustomerLaunch.textContent="ادامه پیش‌نویس پروفایل مشتری";});
  const clearCustomerRegisterDraft=async()=>{
    if(registerDraftTimer)clearTimeout(registerDraftTimer);
    registerDraftTimer=0;
    await deleteLocalCrmDraft(registerDraftId);
    registerDraftStatus.textContent="پیش‌نویس ثبت‌شده‌ای وجود ندارد.";
    registerCustomerLaunch.textContent="ثبت پروفایل مشتری جدید";
  };
  const manualIdentityDialog=document.createElement("dialog");
  manualIdentityDialog.className="crm-row-profile-chooser crm-manual-identity-dialog";
  manualIdentityDialog.setAttribute("aria-label","تأیید هویت مشتری مشابه");
  const manualIdentityPanel=make("section","crm-row-profile-chooser-panel");
  const manualIdentityTitle=make("h4","","آیا این کافه از قبل ثبت شده است؟");
  const manualIdentityChoices=make("div","crm-row-profile-choices");
  const manualIdentityDetails=make("div","crm-row-profile-details");
  const manualIdentityActions=make("div","crm-row-profile-actions");
  const manualIdentityConfirm=make("button","primary","تأیید؛ همین کافه است");
  const manualIdentityReject=make("button","ghost","عدم تأیید؛ کافه جدید است");
  manualIdentityConfirm.type="button";manualIdentityReject.type="button";
  manualIdentityActions.append(manualIdentityConfirm,manualIdentityReject);
  manualIdentityPanel.append(manualIdentityTitle,manualIdentityChoices,manualIdentityDetails,manualIdentityActions);
  manualIdentityDialog.append(manualIdentityPanel);
  customerRegisterDialog.append(manualIdentityDialog);
  let pendingManualRegistration=null,manualIdentityCandidates=[],selectedManualIdentityIndex=0,rejectedManualIdentityQuery="";
  const showManualRegistrationPreview=(cafe,contact)=>{
    const previewData={پروفایل_مشتری:cafe,مخاطب_اصلی:contact?.full_name?contact:null};
    registerPreview.textContent=JSON.stringify(previewData,null,2);
    registerPreview.classList.remove("hidden");
    registerConfirm.disabled=!(!!orgId&&!!state.session?.user?.id);
    registerMessage.textContent=registerConfirm.disabled
      ?"نشست احراز‌شده یا سازمان معتبر در دسترس نیست؛ ثبت قفل است."
      :"پیش‌نمایش آماده است. برای ذخیره در دیتابیس، تأیید نهایی را بزن.";
    registerForm.dataset.pending=JSON.stringify({cafe,contact:contact?.full_name?contact:null});
  };
  const renderManualIdentityDialog=()=>{
    manualIdentityChoices.replaceChildren();
    manualIdentityDetails.replaceChildren();
    if(manualIdentityCandidates.length>1){
      manualIdentityChoices.append(make("p","muted","چند کافه با نام دقیق یا بسیار مشابه پیدا شد؛ شناسه درست را انتخاب کن."));
      manualIdentityCandidates.forEach((candidate,index)=>{
        const choice=make("button",index===selectedManualIdentityIndex?"selected":"ghost",candidate.name+" • "+(candidate.cafe_code||candidate.id));
        choice.type="button";
        choice.addEventListener("click",()=>{selectedManualIdentityIndex=index;renderManualIdentityDialog();});
        manualIdentityChoices.append(choice);
      });
    }
    const candidate=manualIdentityCandidates[selectedManualIdentityIndex];
    if(!candidate)return;
    const candidateContacts=contacts.filter(contact=>String(contact.cafe_id)===String(candidate.id));
    const manager=candidateContacts.find(contact=>contact.is_primary)||candidateContacts[0];
    const numbers=[candidate.phone,...candidateContacts.map(contact=>contact.phone)].filter(Boolean).map(String);
    [
      "شناسه مشتری: "+(candidate.cafe_code||candidate.id),
      "نام کافه: "+(candidate.name||"ثبت نشده"),
      "نام مدیر: "+(manager?.full_name||"ثبت نشده"),
      "آدرس: "+(candidate.address||"ثبت نشده"),
      "شماره‌های تماس: "+([...new Set(numbers)].join("، ")||"ثبت نشده"),
      "لاین مصرفی: "+(candidate.needs_summary||"ثبت نشده"),
      "مصرف ماهانه: "+(candidate.monthly_consumption_kg??"ثبت نشده")+" کیلوگرم",
      "تأمین‌کننده فعلی: "+(candidate.current_supplier||"ثبت نشده")
    ].forEach(line=>manualIdentityDetails.append(make("p","",line)));
  };
  manualIdentityDialog.addEventListener("cancel",event=>event.preventDefault());
  manualIdentityDialog.addEventListener("click",event=>{if(event.target===manualIdentityDialog)event.preventDefault();});
  manualIdentityConfirm.addEventListener("click",()=>{
    const candidate=manualIdentityCandidates[selectedManualIdentityIndex];
    if(!candidate)return;
    manualIdentityDialog.close();
    customerRegisterDialog.close();
    pendingManualRegistration=null;
    if(pendingProfileRow){pendingProfileRow.selectExistingCafe(candidate);pendingProfileRow=null;}
    else openCustomerProfile(candidate);
  });
  manualIdentityReject.addEventListener("click",()=>{
    if(!pendingManualRegistration)return;
    rejectedManualIdentityQuery=normalizeCustomerSearch(pendingManualRegistration.cafe.name);
    manualIdentityDialog.close();
    showManualRegistrationPreview(pendingManualRegistration.cafe,pendingManualRegistration.contact);
    pendingManualRegistration=null;
  });
  const prepareManualRegistration=(cafe,contact)=>{
    const query=normalizeCustomerSearch(cafe.name);
    const matches=query===rejectedManualIdentityQuery?[]:cafes.filter(candidate=>cafeNameMatches(cafe.name,candidate.name)).slice(0,12);
    if(matches.length){
      pendingManualRegistration={cafe,contact};
      manualIdentityCandidates=matches;
      selectedManualIdentityIndex=0;
      renderManualIdentityDialog();
      if(!manualIdentityDialog.open)manualIdentityDialog.showModal();
      return;
    }
    showManualRegistrationPreview(cafe,contact);
  };
  registerForm.addEventListener("submit",event=>{
    event.preventDefault();
    const cafe={
      name:registerFields.name.value.trim(),
      phone:registerFields.phone.value.trim()||null,
      neighborhood:registerFields.neighborhood.value.trim()||null,
      territory_id:registerFields.territory_id.value||null,
      address:registerFields.address.value.trim()||null,
      city:registerFields.city.value.trim()||"تهران",
      monthly_consumption_kg:registerFields.monthly_consumption_kg.value.trim()||null,
      current_supplier:registerFields.current_supplier.value.trim()||null,
      needs_summary:registerFields.needs_summary.value.trim()||null,
      notes:registerFields.notes.value.trim()||null,
      cooperation_status:"negotiation"
    };
    const contact={
      full_name:registerFields.manager_name.value.trim(),
      role_title:registerFields.manager_role.value.trim()||null,
      phone:registerFields.manager_phone.value.trim()||null,
      contact_role:"purchasing",
      is_decision_maker:true,
      notes:registerFields.manager_notes.value.trim()||null
    };
    if(!cafe.name){registerMessage.textContent="نام کافه الزامی است.";registerConfirm.disabled=true;return;}
    if(cafe.monthly_consumption_kg!==null&&(!Number.isFinite(Number(cafe.monthly_consumption_kg))||Number(cafe.monthly_consumption_kg)<0)){
      registerMessage.textContent="مصرف ماهانه باید عددی معتبر و غیرمنفی باشد.";registerConfirm.disabled=true;return;
    }
    prepareManualRegistration(cafe,contact);
  });
  registerConfirm.addEventListener("click",async()=>{
    if(registerConfirm.disabled||!registerForm.dataset.pending)return;
    let pending;
    try{pending=JSON.parse(registerForm.dataset.pending);}catch(_){return;}
    registerConfirm.disabled=true;registerPreviewButton.disabled=true;registerMessage.textContent="در حال ثبت اتمیک پروفایل با نشست کاربر و RLS…";
    let profileSaved=false;
    try{
      const {data,error}=await supabase.rpc("alfa_dragon_create_customer_profile",{
        p_organization_id:orgId,p_cafe:pending.cafe,p_contact:pending.contact
      });
      if(error)throw error;
      if(!data?.saved||!data?.cafe_id)throw new Error("پاسخ تأییدشدهٔ ثبت پروفایل دریافت نشد.");
      profileSaved=true;
      await clearCustomerRegisterDraft();
      const [cafeResult,contactResult]=await Promise.all([
        supabase.from("cafes").select("*").eq("organization_id",orgId),
        supabase.from("customer_contacts").select("*").eq("organization_id",orgId)
      ]);
      if(cafeResult.error||contactResult.error)throw cafeResult.error||contactResult.error;
      cafes.splice(0,cafes.length,...(cafeResult.data||[]));
      contacts.splice(0,contacts.length,...(contactResult.data||[]));
      customerRegisterDialog.close();
      registerForm.reset();registerFields.city.value="تهران";registerForm.dataset.pending="";
      registerPreview.classList.add("hidden");registerConfirm.disabled=true;
      renderCustomerDirectory();
      const createdCafe=cafes.find(item=>String(item.id)===String(data.cafe_id));
      if(pendingProfileRow&&createdCafe){
        pendingProfileRow.selectExistingCafe(createdCafe);
        pendingProfileRow=null;
      }else if(!customerListDialog.open)customerListDialog.showModal();
      registerMessage.textContent="پروفایل مشتری ثبت و از دیتابیس بازخوانی شد.";
    }catch(error){
      registerMessage.textContent=profileSaved
        ?"پروفایل ثبت شده است، اما بازخوانی فهرست کامل نشد. فرم را دوباره ثبت نکن؛ صفحه را تازه‌سازی کن."
        :"ثبت پروفایل انجام نشد: "+(error.message||"خطای نامشخص");
      registerConfirm.disabled=profileSaved;
    }finally{registerPreviewButton.disabled=false;}
  });
  registerPanel.append(registerHead,registerHint,registerForm);
  customerRegisterDialog.append(registerPanel);
  customerRegisterDialog.addEventListener("click",event=>{if(event.target===customerRegisterDialog)customerRegisterDialog.close();});
  registerCustomerLaunch.addEventListener("click",async()=>{
    rejectedManualIdentityQuery="";
    registerForm.reset();registerFields.city.value="تهران";registerForm.dataset.pending="";
    registerPreview.classList.add("hidden");registerConfirm.disabled=true;registerMessage.textContent="";
    if(!state.session?.user?.id||!orgId)registerMessage.textContent="برای ثبت، نشست احراز‌شده و سازمان مجاز لازم است.";
    if(!customerRegisterDialog.open)customerRegisterDialog.showModal();
    await restoreCustomerRegisterDraft();
  });
  const profileChooserDialog=document.createElement("dialog");
  profileChooserDialog.className="crm-row-profile-chooser";
  profileChooserDialog.setAttribute("aria-label","انتخاب یا ثبت پروفایل مشتری");
  const profileChooserPanel=make("section","crm-row-profile-chooser-panel");
  const profileChooserHead=make("header","crm-customer-profile-head");
  profileChooserHead.append(make("h4","","انتخاب مسیر پروفایل مشتری"));
  const profileChooserClose=make("button","crm-customer-profile-close","×");
  profileChooserClose.type="button";profileChooserClose.setAttribute("aria-label","بستن انتخاب پروفایل");
  profileChooserClose.addEventListener("click",()=>{pendingProfileRow=null;profileChooserDialog.close();});
  profileChooserHead.append(profileChooserClose);
  const profileChooserExisting=make("button","primary crm-row-choose-existing","انتخاب مشتری موجود");
  profileChooserExisting.type="button";
  profileChooserExisting.addEventListener("click",()=>{
    if(!pendingProfileRow)return;
    profileChooserDialog.close();
    customerSearch.value="";
    renderCustomerDirectory();
    if(!customerListDialog.open)customerListDialog.showModal();
    customerSearch.focus();
  });
  const profileChooserNew=make("button","ghost crm-row-create-new","ثبت اطلاعات اولیه مشتری جدید");
  profileChooserNew.type="button";
  profileChooserNew.addEventListener("click",async()=>{
    if(!pendingProfileRow)return;
    profileChooserDialog.close();
    registerForm.reset();registerFields.city.value="تهران";registerForm.dataset.pending="";
    registerPreview.classList.add("hidden");registerConfirm.disabled=true;registerMessage.textContent="";
    if(!state.session?.user?.id||!orgId)registerMessage.textContent="برای ثبت، نشست احراز‌شده و سازمان مجاز لازم است.";
    if(!customerRegisterDialog.open)customerRegisterDialog.showModal();
    await restoreCustomerRegisterDraft();
  });
  profileChooserPanel.append(profileChooserHead,profileChooserExisting,profileChooserNew);
  profileChooserDialog.append(profileChooserPanel);
  profileChooserDialog.addEventListener("click",event=>{if(event.target===profileChooserDialog){pendingProfileRow=null;profileChooserDialog.close();}});

  let pendingIdentityMatchRow=null;
  let pendingIdentityCandidates=[];
  const identityMatchDialog=document.createElement("dialog");
  identityMatchDialog.className="crm-row-profile-chooser";
  identityMatchDialog.setAttribute("aria-label","تأیید هویت کافه مشابه");
  const identityMatchPanel=make("section","crm-row-profile-chooser-panel");
  const identityMatchHead=make("header","crm-customer-profile-head");
  const identityMatchTitle=make("h4","","آیا منظورتان این کافه است؟");
  const identityMatchClose=make("button","crm-customer-profile-close","×");
  identityMatchClose.type="button";
  identityMatchClose.setAttribute("aria-label","بستن پنجره تشابه نام");
  identityMatchClose.hidden=true;
  identityMatchHead.append(identityMatchTitle,identityMatchClose);
  const identityMatchSelect=make("select","crm-customer-status-filter");
  identityMatchSelect.setAttribute("aria-label","انتخاب پروفایل مشابه");
  const identityMatchDetails=make("div","crm-row-profile-chooser-panel");
  const identityMatchActions=make("footer","crm-pdf-actions");
  const identityMatchConfirm=make("button","primary","تأیید؛ همین کافه است");
  identityMatchConfirm.type="button";
  const identityMatchReject=make("button","ghost","عدم تأیید؛ کافه جدید است");
  identityMatchReject.type="button";
  const renderIdentityMatchDetails=()=>{
    const cafe=pendingIdentityCandidates[Number(identityMatchSelect.value)]||null;
    identityMatchDetails.replaceChildren();
    if(!cafe)return;
    const cafeContacts=contacts.filter(item=>item.cafe_id===cafe.id);
    const manager=primaryContact(cafe.id);
    const allPhones=[cafe.phone,...cafeContacts.map(item=>item.phone)].filter(Boolean);
    const values=[
      ["نام کافه",cafe.name],
      ["شناسه مشتری",cafe.cafe_code||cafe.id],
      ["نام مدیر",manager?.full_name||"ثبت نشده"],
      ["آدرس",cafe.address||"ثبت نشده"],
      ["شماره‌های تماس",allPhones.length?[...new Set(allPhones)].join("، "):"ثبت نشده"],
      ["لاین مصرفی",cafe.needs_summary||"ثبت نشده"],
      ["مصرف ماهانه",cafe.monthly_consumption_kg==null?"ثبت نشده":String(cafe.monthly_consumption_kg)+" کیلوگرم"],
      ["تأمین‌کننده فعلی",cafe.current_supplier||"ثبت نشده"]
    ];
    values.forEach(([label,value])=>{
      const line=make("p","crm-identity-match-field");
      line.append(make("b","",label+" : "),document.createTextNode(String(value)));
      identityMatchDetails.append(line);
    });
    if(cafeContacts.length>1){
      identityMatchDetails.append(make("small","muted","مخاطبان و شماره‌های ثبت‌شده: "+cafeContacts.map(item=>(item.full_name||"مخاطب")+" — "+(item.phone||"بدون شماره")).join(" | ")));
    }
  };
  identityMatchSelect.addEventListener("change",renderIdentityMatchDetails);
  identityMatchConfirm.addEventListener("click",()=>{
    const cafe=pendingIdentityCandidates[Number(identityMatchSelect.value)];
    if(!pendingIdentityMatchRow||!cafe)return;
    pendingIdentityMatchRow.selectExistingCafe(cafe);
    pendingIdentityMatchRow.identityNeedsDecision=false;
    pendingIdentityMatchRow=null;pendingIdentityCandidates=[];
    identityMatchDialog.close();
  });
  identityMatchReject.addEventListener("click",()=>{
    if(!pendingIdentityMatchRow)return;
    pendingIdentityMatchRow.setNew({preserveIdentity:true});
    pendingIdentityMatchRow.identityNeedsDecision=false;
    pendingIdentityMatchRow=null;pendingIdentityCandidates=[];
    identityMatchDialog.close();
  });
  identityMatchActions.append(identityMatchReject,identityMatchConfirm);
  identityMatchPanel.append(identityMatchHead,make("p","muted","اطلاعات هویتی ذخیره‌شده را بررسی کن. با تأیید، گزارش به همان شناسه متصل می‌شود؛ با عدم تأیید، اطلاعات واردشده حفظ و برای کافه جدید شناسه مستقل ساخته می‌شود."),identityMatchSelect,identityMatchDetails,identityMatchActions);
  identityMatchDialog.append(identityMatchPanel);
  identityMatchDialog.addEventListener("click",event=>{if(event.target===identityMatchDialog)event.preventDefault();});
  identityMatchDialog.addEventListener("cancel",event=>event.preventDefault());
  const showIdentityMatch= (row,candidates)=>{
    pendingIdentityMatchRow=row;
    pendingIdentityCandidates=candidates.slice();
    row.identityNeedsDecision=true;
    identityMatchSelect.replaceChildren();
    pendingIdentityCandidates.forEach((cafe,index)=>identityMatchSelect.append(new Option((cafe.name||"کافه")+" • "+(cafe.cafe_code||cafe.id),String(index))));
    identityMatchTitle.textContent=pendingIdentityCandidates.length===1?"آیا منظورتان کافه "+(pendingIdentityCandidates[0].name||"")+" است؟":"چند پروفایل مشابه برای «"+row.name.value.trim()+"» پیدا شد؛ شناسه درست را انتخاب کن.";
    identityMatchSelect.value="0";
    renderIdentityMatchDetails();
    if(!identityMatchDialog.open)identityMatchDialog.showModal();
  };
  section.append(customerActionBar,customerListDialog,customerRegisterDialog,profileChooserDialog,identityMatchDialog);
  if(activeCustomerEdit?.userId===state.session?.user?.id&&Date.now()-Number(activeCustomerEdit.openedAt||0)<30*86400000){
    const activeCafe=cafes.find(item=>String(item.id)===String(activeCustomerEdit.cafeId));
    if(activeCafe){
      let restoreAttempts=0;
      const restoreActiveCustomerEditor=()=>{
        if(!customerListDialog.isConnected){
          if(restoreAttempts++<40)setTimeout(restoreActiveCustomerEditor,50);
          return;
        }
        if(!customerListDialog.open)customerListDialog.showModal();
        openCustomerIdentityEditor(activeCafe);
      };
      setTimeout(restoreActiveCustomerEditor,0);
    }else{
      try{localStorage.removeItem(activeCustomerEditKey);}catch(_){}
    }
  }

  const tehranGregorianParts=date=>Object.fromEntries(new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).formatToParts(date).map(part=>[part.type,part.value]));
  const tehranJalaliParts=date=>Object.fromEntries(new Intl.DateTimeFormat("en-US-u-ca-persian",{timeZone:"Asia/Tehran",year:"numeric",month:"numeric",day:"numeric"}).formatToParts(date).map(part=>[part.type,part.value]));
  const currentJalaliMonth=()=>{
    const now=new Date(),greg=tehranGregorianParts(now),base=Date.UTC(Number(greg.year),Number(greg.month)-1,Number(greg.day),12);
    const current=tehranJalaliParts(now),key=String(current.year)+"-"+String(current.month);
    let first=null,last=null;
    for(let offset=-35;offset<=35;offset++){
      const date=new Date(base+offset*86400000),parts=tehranJalaliParts(date);
      if(String(parts.year)+"-"+String(parts.month)===key){if(first===null)first=offset;last=offset;}
    }
    const isoAt=offset=>{const p=tehranGregorianParts(new Date(base+offset*86400000));return p.year+"-"+p.month+"-"+p.day;};
    return {year:Number(current.year),month:Number(current.month),day:Number(current.day),key,start:isoAt(first??0),next:isoAt((last??0)+1),daysRemaining:Math.max(0,last??0),today:isoAt(0)};
  };
  const salesTargetSection=make("section","crm-sales-target");
  const targetHead=make("div","crm-sales-target-head");
  targetHead.append(make("h4","","تارگت فروش ماهانه TAJ"));
  targetHead.append(make("small","muted","مبنای محاسبه: فاکتورهای نهایی ماه شمسی تهران"));
  const gaugeWrap=make("div","crm-sales-gauge-wrap");
  const gauge=make("div","crm-sales-gauge");
  const gaugeSvg=document.createElementNS("http://www.w3.org/2000/svg","svg");
  gaugeSvg.setAttribute("viewBox","0 0 240 240");gaugeSvg.setAttribute("role","img");gaugeSvg.setAttribute("aria-label","درجه‌نمای دایره کامل پیشرفت تارگت فروش");
  const svgEl=(tag,attrs)=>{const el=document.createElementNS("http://www.w3.org/2000/svg",tag);Object.entries(attrs||{}).forEach(([key,value])=>el.setAttribute(key,String(value)));return el;};
  const arc=(from,to,color)=>{
    const angle=value=>-Math.PI/2+(Math.PI*2*value/100),r=96,cx=120,cy=120;
    const a=angle(from),b=angle(to),x1=cx+r*Math.cos(a),y1=cy+r*Math.sin(a),x2=cx+r*Math.cos(b),y2=cy+r*Math.sin(b);
    const large=to-from>50?1:0;
    gaugeSvg.append(svgEl("path",{d:"M "+x1+" "+y1+" A "+r+" "+r+" 0 "+large+" 1 "+x2+" "+y2,fill:"none",stroke:color,"stroke-width":15,"stroke-linecap":"butt"}));
  };
  arc(0,30,"#d84a4a");arc(30,70,"#e7b934");arc(70,90,"#2f9c68");arc(90,100,"#d5a12b");
  const needle=svgEl("line",{x1:120,y1:120,x2:120,y2:35,stroke:"#173846","stroke-width":4,"stroke-linecap":"round"});
  const hub=svgEl("circle",{cx:120,cy:120,r:7,fill:"#173846",stroke:"#fff","stroke-width":2});
  gaugeSvg.append(needle,hub);
  const gaugeCenter=make("div","crm-sales-gauge-center");
  const gaugePercent=make("strong","","—");const gaugeDays=make("span","","ثبت تارگت برای شروع");
  gaugeCenter.append(gaugePercent,gaugeDays);
  gauge.append(gaugeSvg,gaugeCenter);
  const gaugeNumbers=make("div","crm-sales-gauge-values");
  const salesActual=make("b","","فروش ماه: در حال محاسبه…");
  const salesRemaining=make("span","","باقی‌مانده: —");
  gaugeNumbers.append(salesActual,salesRemaining);
  const targetButton=make("button","crm-sales-target-button","ثبت تارگت فروش");targetButton.type="button";
  const pushButton=make("button","ghost crm-sales-push-button","فعال‌سازی اعلان روی این دستگاه");pushButton.type="button";
  const targetMessage=make("p","data-meta crm-sales-target-message","");
  gaugeWrap.append(gauge,gaugeNumbers,targetButton,pushButton,targetMessage);
  salesTargetSection.append(targetHead,gaugeWrap);
  const targetDialog=make("section","crm-target-dialog");targetDialog.hidden=true;targetDialog.setAttribute("role","dialog");targetDialog.setAttribute("aria-modal","true");
  const targetPanel=make("div","crm-target-panel");
  const targetDialogHead=make("header","crm-target-dialog-head");targetDialogHead.append(make("h4","","ثبت تارگت فروش ماهانه"));
  const targetClose=make("button","crm-customer-profile-close","×");targetClose.type="button";targetClose.addEventListener("click",()=>targetDialog.hidden=true);targetDialogHead.append(targetClose);
  const targetMonthLabel=make("p","muted","ماه جاری: "+new Intl.DateTimeFormat("fa-IR-u-ca-persian",{timeZone:"Asia/Tehran",year:"numeric",month:"long"}).format(new Date()));
  const targetInput=make("input","crm-target-amount");targetInput.type="text";targetInput.inputMode="numeric";targetInput.autocomplete="off";targetInput.placeholder="مثلاً ۵۰۰٬۰۰۰٬۰۰۰";
  const targetPreview=make("pre","crm-target-preview hidden","");
  const targetDraftButton=make("button","ghost","ذخیره پیش‌نویس");targetDraftButton.type="button";
  const targetPreviewButton=make("button","ghost","پیش‌نمایش تارگت");targetPreviewButton.type="button";
  const targetConfirm=make("button","primary","تأیید نهایی و ثبت تارگت");targetConfirm.type="button";targetConfirm.disabled=true;
  const targetDialogMessage=make("p","message","");
  targetPanel.append(targetDialogHead,targetMonthLabel,make("label","form-field","مبلغ تارگت به تومان"),targetInput,targetDraftButton,targetPreviewButton,targetPreview,targetConfirm,targetDialogMessage);
  targetDraftButton.addEventListener("click",()=>{
    const amount=parseTomanAmount(targetInput.value);
    if(!Number.isFinite(amount)||amount<=0){targetDialogMessage.textContent="برای پیش‌نویس، مبلغی بیشتر از صفر وارد کن.";return;}
    const month=currentJalaliMonth();
    localStorage.setItem("alfa-dragon-taj-target-draft",JSON.stringify({amount,year:month.year,month:month.month,savedAt:new Date().toISOString()}));
    targetDialogMessage.textContent="پیش‌نویس تارگت روی همین دستگاه ذخیره شد؛ هنوز در دیتابیس ثبت نشده است.";
  });
  const savedTargetDraft=(()=>{try{return JSON.parse(localStorage.getItem("alfa-dragon-taj-target-draft")||"null");}catch(_){return null;}})();
  if(savedTargetDraft)targetInput.value=String(savedTargetDraft.amount||"");
  targetDialog.append(targetPanel);
  targetDialog.addEventListener("click",event=>{if(event.target===targetDialog)targetDialog.hidden=true;});
  $("module-panel").append(targetDialog);
  let targetSetting=null,monthInvoices=[],monthlyActual=0;
  const parseTomanAmount=value=>Number(String(value??"").replace(/[۰-۹]/g,d=>String("۰۱۲۳۴۵۶۷۸۹".indexOf(d))).replace(/[٠-٩]/g,d=>String("٠١٢٣٤٥٦٧٨٩".indexOf(d))).replace(/[٬,،\s]/g,"").replace(/٫/g,"."));
  const moneyToman=value=>new Intl.NumberFormat("fa-IR",{maximumFractionDigits:0}).format(Math.max(0,Number(value)||0))+" تومان";
  const updateGauge=()=>{
    const month=currentJalaliMonth();
    const target=Number(targetSetting?.target_amount_toman||0);
    const percent=target>0?Math.max(0,Math.min(100,monthlyActual/target*100)):0;
    const needleAngle=90-percent*3.6;
    needle.setAttribute("x2",120+78*Math.cos(needleAngle*Math.PI/180));
    needle.setAttribute("y2",120-78*Math.sin(needleAngle*Math.PI/180));
    needle.setAttribute("stroke",percent<30?"#d84a4a":percent<70?"#c5961e":percent<90?"#258b5d":"#b98512");
    gaugePercent.textContent=target>0?new Intl.NumberFormat("fa-IR",{maximumFractionDigits:1}).format(percent)+"٪":"—";
    gaugeDays.textContent=target>0?(month.daysRemaining+" روز تا پایان ماه"):"ابتدا مبلغ تارگت را ثبت کن";
    salesActual.textContent="فروش قطعی: "+moneyToman(monthlyActual);
    salesRemaining.textContent="باقی‌مانده: "+(target>0?moneyToman(Math.max(0,target-monthlyActual)):"—");
    targetButton.textContent=target>0?"ویرایش تارگت فروش":"ثبت تارگت فروش";
    salesTargetSection.dataset.progress=String(percent);
  };
  const openTargetDialog=()=>{
    document.querySelectorAll('[role="dialog"][aria-modal="true"]').forEach(other=>{
      if(other===targetDialog||other.hidden||other.classList.contains("hidden"))return;
      const close=other.querySelector('button[aria-label^="بستن"],.crm-new-report-window-close,.crm-customer-profile-close,.ad-visual-editor-close,.modal-close');
      if(close)close.click();else other.hidden=true;
    });
    targetInput.value=targetSetting?.target_amount_toman||"";
    targetPreview.classList.add("hidden");targetConfirm.disabled=true;targetDialogMessage.textContent="";
    targetDialog.hidden=false;targetDialog.setAttribute("aria-hidden","false");targetInput.focus();
  };
  const loadSalesTarget=async()=>{
    state.tajSalesFeaturesReady=false;
    try{
      const memberResult=await supabase.from("organization_members").select("role").eq("organization_id",orgId).eq("user_id",state.session?.user?.id||"").eq("status","active").maybeSingle();
      if(memberResult.error)throw memberResult.error;
      canManageTarget=["owner","admin"].includes(String(memberResult.data?.role||""));
      targetButton.hidden=!canManageTarget;pushButton.hidden=!canManageTarget;
      if(!customerProfileDialog.hidden&&currentProfileCafe)openCustomerProfile(currentProfileCafe);
      if(!canManageTarget){
        state.pendingTargetDialog=false;
        state.tajSalesFeaturesReady=false;
        targetSetting=null;monthlyActual=0;updateGauge();
        targetMessage.textContent="تنظیم و مشاهده تارگت فروش فقط برای مدیر سازمان فعال است.";
        return;
      }
      const month=currentJalaliMonth();
      const [targetResult,salesResult]=await Promise.all([
        supabase.from("taj_sales_targets").select("id,target_amount_toman,is_enabled,jalali_year,jalali_month").eq("organization_id",orgId).eq("user_id",state.session?.user?.id||"").eq("jalali_year",month.year).eq("jalali_month",month.month).maybeSingle(),
        supabase.rpc("get_taj_sales_target_progress",{p_organization_id:orgId,p_start_date:month.start,p_next_date:month.next,p_today:month.today})
      ]);
      if(targetResult.error)throw targetResult.error;
      if(salesResult.error)throw salesResult.error;
      state.tajSalesFeaturesReady=true;
      targetSetting=targetResult.data||null;
      monthlyActual=Number(salesResult.data?.month_total_toman||0);
      const unsupported=Number(salesResult.data?.unsupported_currency_count||0);
      updateGauge();
      if(unsupported)targetMessage.textContent="تعداد "+unsupported+" فاکتور با ارز غیرتومانی از جمع تارگت کنار گذاشته شد.";
      else targetMessage.textContent=targetSetting?.is_enabled?"تارگت فعال است؛ فروش از فاکتورهای نهایی و بازخوانی زنده محاسبه می‌شود.":"برای فعال‌سازی، مبلغ تارگت این ماه را ثبت کن.";
      if(state.pendingTargetDialog&&canManageTarget){state.pendingTargetDialog=false;openTargetDialog();}
    }catch(error){
      state.tajSalesFeaturesReady=false;
      updateGauge();
      targetConfirm.disabled=true;
      targetMessage.textContent="دریافت تارگت/فروش ممکن نشد: "+(error.message||"خطای دسترسی")+" • ثبت نهایی تا آماده‌شدن منبع دیتابیس قفل است.";
      if(state.pendingTargetDialog&&canManageTarget){state.pendingTargetDialog=false;openTargetDialog();targetConfirm.disabled=true;targetDialogMessage.textContent="ثبت نهایی تا آماده‌شدن جدول و مجوزهای دیتابیس قفل است."}
    }
  };
  targetButton.addEventListener("click",()=>{
    if(!canManageTarget)return;
    openTargetDialog();
  });
  targetInput.addEventListener("input",()=>{targetConfirm.disabled=true;targetPreview.classList.add("hidden");targetDialogMessage.textContent="مبلغ تغییر کرده؛ ابتدا پیش‌نمایش جدید بگیر.";});
  targetPreviewButton.addEventListener("click",()=>{
    const amount=parseTomanAmount(targetInput.value),month=currentJalaliMonth();
    if(!Number.isFinite(amount)||amount<=0){targetDialogMessage.textContent="مبلغ تارگت باید بیشتر از صفر باشد.";targetConfirm.disabled=true;return;}
    targetPreview.textContent="ماه شمسی: "+month.year+"/"+month.month+"\nتارگت: "+moneyToman(amount)+"\nفروش قطعی ثبت‌شده: "+moneyToman(monthlyActual)+"\nدرصد تکمیل فعلی: "+new Intl.NumberFormat("fa-IR",{maximumFractionDigits:1}).format(Math.min(100,monthlyActual/amount*100))+"٪\nروز باقی‌مانده: "+month.daysRemaining+"\n\nاین مقدار فقط تارگت همین ماه و همین حساب را تغییر می‌دهد.";
    targetPreview.classList.remove("hidden");targetConfirm.disabled=!(!!orgId&&!!state.session?.user?.id&&state.tajSalesFeaturesReady);
    targetDialogMessage.textContent=targetConfirm.disabled?"منبع تارگت/فروش یا نشست مجاز آماده نیست؛ ثبت نهایی قفل است.":"برای ذخیره، تأیید نهایی را بزن.";
  });
  targetConfirm.addEventListener("click",async()=>{
    const amount=parseTomanAmount(targetInput.value),month=currentJalaliMonth();
    if(targetConfirm.disabled||!Number.isFinite(amount)||amount<=0)return;
    targetConfirm.disabled=true;targetPreviewButton.disabled=true;targetDialogMessage.textContent="در حال ذخیره با نشست کاربر و RLS…";
    try{
      const {data,error}=await supabase.from("taj_sales_targets").upsert({
        organization_id:orgId,user_id:state.session.user.id,jalali_year:month.year,jalali_month:month.month,
        month_start:month.start,next_month_start:month.next,target_amount_toman:amount,is_enabled:true,updated_at:new Date().toISOString()
      },{onConflict:"organization_id,user_id,jalali_year,jalali_month"}).select("id,target_amount_toman,is_enabled,jalali_year,jalali_month").single();
      if(error||!data)throw error||new Error("رکورد تأیید نشد.");
      targetSetting=data;localStorage.removeItem("alfa-dragon-taj-target-draft");targetDialog.hidden=true;updateGauge();targetMessage.textContent="تارگت ماهانه ذخیره و بازخوانی شد.";
    }catch(error){
      targetDialogMessage.textContent="ذخیره تارگت ناموفق بود: "+(error?.message||"خطای نامشخص")+" • پیش‌نویس محلی حفظ شده و هیچ موفقیتی ثبت نشده است.";
      targetConfirm.disabled=false;
    }finally{
      targetPreviewButton.disabled=false;
    }
  });
  pushButton.addEventListener("click",async()=>{
    if(!canManageTarget)return;
    try{const result=await enablePushForCurrentDevice(pushButton);targetMessage.textContent="اعلان Push برای این دستگاه فعال شد. یادآورهای سروری پس از راه‌اندازی زمان‌بند ارسال می‌شوند.";}
    catch(error){targetMessage.textContent=error.message||"فعال‌سازی اعلان ناموفق بود.";}
  });
  if(orgId&&state.session?.user?.id)loadSalesTarget();
  else targetMessage.textContent="برای محاسبه و ثبت تارگت، نشست احراز‌شده و سازمان مجاز لازم است.";
  section.append(salesTargetSection);

  if(!historySchemaReady){
    section.append(make("p","message","ستون مستقل «احتمال تبدیل مشتری» هنوز در ساختار دیتابیس قابل‌تأیید نیست. پیش‌نمایش فعال است، اما ثبت نهایی تا اعمال و راستی‌آزمایی مهاجرت تأییدشده غیرفعال می‌ماند تا این داده از بین نرود."));
  }
  if (!readiness.ready) {
    section.append(make("p","message","برخی منابع ضروری موقتاً در دسترس نیستند؛ تاریخچه و اطلاعات سالم همچنان قابل مشاهده‌اند، اما ثبت نهایی قفل است. منابع ناموفق: " + (readiness.failures || []).join("، ")));
  }

  // History navigation: landing -> Persian month -> day/territory -> cafe -> selected visit + longitudinal history.
  const history = document.createElement("dialog");
  history.className="crm-history-panel crm-history-navigation crm-history-dialog";
  history.setAttribute("aria-label","سوابق گزارش‌های ویزیت");
  const historyHead = make("div","crm-history-heading");
  const historyToggle = make("button","crm-history-toggle ghost","بستن آرشیو ×");
  historyToggle.type = "button";
  historyHead.append(historyToggle);
  history.append(historyHead);
  const historyBody = make("div","crm-history-body hidden");
  history.append(historyBody);
  const historyLaunch=make("button","primary crm-history-launch","مشاهده سوابق گزارشات");
  historyLaunch.type="button";
  historyLaunch.addEventListener("click",()=>{
    history.hidden=false;
    if(!history.open)history.showModal();
    historyBody.classList.remove("hidden");
    showHistoryMonths();
  });
  history.addEventListener("close",()=>{history.hidden=true;});
  historyToggle.addEventListener("click",()=>history.close());
  const historyFilters = make("div","crm-history-filterbar");
  const historyYearFilter = addField(historyFilters,"سال شمسی","history_filter_year","select",false,[{value:"all",label:"همه سال‌ها"}]);
  const historyMonthFilter = addField(historyFilters,"بازه تاریخ","history_filter_date","select",false,[{value:"all",label:"تمام تاریخ‌ها"}]);
  const historyProductFilter = addField(historyFilters,"محصول / ترکیب","history_filter_product","text");
  historyProductFilter.placeholder = "مثلاً ۵۰/۵۰ یا عربیکا";
  const historyActivityFilter = addField(historyFilters,"فعالیت","history_filter_activity","text");
  historyActivityFilter.placeholder = "مثلاً نمونه، تماس، بازدید";
  const historyGoalFilter = addField(historyFilters,"هدف مراجعه","history_filter_goal","text");
  historyGoalFilter.placeholder = "مثلاً تست محصول یا پیگیری";
  const historyTerritoryFilter = addField(historyFilters,"محدوده / محله","history_filter_territory","select",false,[{value:"all",label:"تمام محدوده‌ها"}]);
  historyMonthFilter.value = "all";
  historyTerritoryFilter.value = "all";
  historyBody.append(historyFilters);
  const getFilteredHistoryReports = () => {
    const monthKey = historyMonthFilter.value;
    const productQuery = historyProductFilter.value.trim().toLocaleLowerCase("fa");
    const activityQuery = historyActivityFilter.value.trim().toLocaleLowerCase("fa");
    const goalQuery = historyGoalFilter.value.trim().toLocaleLowerCase("fa");
    const territoryQuery = historyTerritoryFilter.value;
    return finalReports.filter(r => {
      const j = jalali(r.visit_date||r.finalized_at||r.created_at);
      const yearMatch = historyYearFilter.value === "all" || j.year === historyYearFilter.value;
      const dateMatch = yearMatch && (monthKey === "all" || (j.year+"-"+j.month) === monthKey);
      const productText = [r.product_snapshot,r.product_name_snapshot,r.needs_snapshot,r.report_text].filter(Boolean).join(" ").toLocaleLowerCase("fa");
      const activityText = [r.visit_type,r.cooperation_status,r.cooperation_status_note,r.report_text].filter(Boolean).join(" ").toLocaleLowerCase("fa");
      const goalText = [r.goal_snapshot,r.visit_goal_snapshot,r.needs_snapshot,r.report_text].filter(Boolean).join(" ").toLocaleLowerCase("fa");
      const territoryMatch = territoryQuery === "all" || territoryNameFor(r) === territoryQuery;
      return dateMatch && territoryMatch && (!productQuery || productText.includes(productQuery)) && (!activityQuery || activityText.includes(activityQuery)) && (!goalQuery || goalText.includes(goalQuery));
    });
  };
  const historyFilterChanged = () => { if (!historyBody.classList.contains("hidden")) showHistoryMonths(); };
  historyYearFilter.addEventListener("change",()=>{historyMonthFilter.value="all";historyFilterChanged();});
  for (const control of [historyMonthFilter,historyProductFilter,historyActivityFilter,historyGoalFilter,historyTerritoryFilter]) {
    control.addEventListener("input",historyFilterChanged);
    control.addEventListener("change",historyFilterChanged);
  }

  const historyPdfExports=make("div","crm-pdf-exports");
  historyPdfExports.append(make("h5","","خروجی و بایگانی PDF"));
  const historyPdfScopeButton=make("button","primary crm-history-pdf-scope-launch","PDF");
  historyPdfScopeButton.type="button";historyPdfScopeButton.setAttribute("aria-label","ساخت PDF گزارش ویزیت بر اساس ماه یا بازه");historyPdfScopeButton.disabled=!orgId;
  const historyPdfScopeNote=make("p","data-meta crm-history-pdf-scope-note","");
  const historyPdfScopeDialog=document.createElement("dialog");historyPdfScopeDialog.className="crm-history-pdf-scope-dialog";historyPdfScopeDialog.setAttribute("aria-label","انتخاب محدوده PDF گزارش ویزیت");
  const historyPdfScopePanel=make("section","crm-history-pdf-scope-panel");
  const historyPdfScopeHead=make("header","crm-history-pdf-scope-head");historyPdfScopeHead.append(make("h4","","انتخاب محدوده گزارش ویزیت"));
  const historyPdfScopeClose=make("button","ghost","×");historyPdfScopeClose.type="button";historyPdfScopeClose.addEventListener("click",()=>historyPdfScopeDialog.close());historyPdfScopeHead.append(historyPdfScopeClose);
  const historyPdfScopeMode=make("select","crm-history-pdf-scope-mode");historyPdfScopeMode.append(new Option("یک ماه شمسی","month"),new Option("بازه دلخواه","range"));
  const historyPdfScopeYear=make("select","crm-history-pdf-scope-year");
  const historyPdfScopeMonth=make("select","crm-history-pdf-scope-month");
  const historyPdfMonths=["فروردین","اردیبهشت","خرداد","تیر","مرداد","شهریور","مهر","آبان","آذر","دی","بهمن","اسفند"];
  const refreshHistoryPdfMonths=()=>{
    const year=historyPdfScopeYear.value;
    historyPdfScopeMonth.replaceChildren();
    historyPdfMonths.forEach((name,index)=>historyPdfScopeMonth.append(new Option(name+" "+year,String(index+1))));
  };
  historyPdfScopeYear.addEventListener("change",refreshHistoryPdfMonths);
  const historyPdfScopeFromWrap=make("label","form-field");historyPdfScopeFromWrap.append(make("span","","از تاریخ شمسی"));
  const historyPdfScopeFrom=createJalaliDateInput("date");historyPdfScopeFrom.setAttribute("aria-label","از تاریخ");attachJalaliCalendarPicker(historyPdfScopeFrom,historyPdfScopeFromWrap);historyPdfScopeFromWrap.append(historyPdfScopeFrom);
  const historyPdfScopeToWrap=make("label","form-field");historyPdfScopeToWrap.append(make("span","","تا تاریخ شمسی"));
  const historyPdfScopeTo=createJalaliDateInput("date");historyPdfScopeTo.setAttribute("aria-label","تا تاریخ");attachJalaliCalendarPicker(historyPdfScopeTo,historyPdfScopeToWrap);historyPdfScopeToWrap.append(historyPdfScopeTo);
  const historyPdfScopePreview=make("p","crm-history-pdf-scope-preview","");
  const historyPdfScopeMessage=make("p","message","");
  const historyPdfScopePreviewButton=make("button","ghost","پیش‌نمایش محدوده");historyPdfScopePreviewButton.type="button";
  const historyPdfScopeConfirm=make("button","primary","تأیید نهایی و ساخت PDF");historyPdfScopeConfirm.type="button";historyPdfScopeConfirm.disabled=true;
  const historyPdfScopeCancel=make("button","ghost","انصراف");historyPdfScopeCancel.type="button";historyPdfScopeCancel.addEventListener("click",()=>historyPdfScopeDialog.close());
  const historyPdfScopeFields=make("div","crm-history-pdf-scope-fields");
  historyPdfScopeFields.append(historyPdfScopeMode,historyPdfScopeYear,historyPdfScopeMonth,historyPdfScopeFromWrap,historyPdfScopeToWrap);
  historyPdfScopeMode.addEventListener("change",()=>{
    const monthMode=historyPdfScopeMode.value==="month";
    historyPdfScopeYear.hidden=!monthMode;historyPdfScopeMonth.hidden=!monthMode;historyPdfScopeFromWrap.hidden=monthMode;historyPdfScopeToWrap.hidden=monthMode;
    historyPdfScopeConfirm.disabled=true;historyPdfScopePreview.textContent="";historyPdfScopeMessage.textContent="";
  });
  historyPdfScopeMode.dispatchEvent(new Event("change"));
  historyPdfScopePreviewButton.addEventListener("click",()=>{
    let fromIso="",toIso="";
    if(historyPdfScopeMode.value==="month"){
      const month=Number(historyPdfScopeMonth.value);
      const year=String(historyPdfScopeYear.value).replace(/[۰-۹]/g,d=>"۰۱۲۳۴۵۶۷۸۹".indexOf(d));
      if(!year||!month){historyPdfScopeMessage.textContent="ابتدا سال و ماه معتبر را انتخاب کن.";historyPdfScopeConfirm.disabled=true;return;}
      fromIso=jalaliInputToIso(year+"/"+String(month).padStart(2,"0")+"/01");
      for(let day=1;day<=31;day++){const candidate=jalaliInputToIso(year+"/"+String(month).padStart(2,"0")+"/"+String(day).padStart(2,"0"));if(!candidate)break;toIso=candidate;}
    }else{
      try{fromIso=parseJalaliDateInput(historyPdfScopeFrom,"date");toIso=parseJalaliDateInput(historyPdfScopeTo,"date");}
      catch(error){historyPdfScopeMessage.textContent=error.message;historyPdfScopeConfirm.disabled=true;return;}
    }
    if(!fromIso||!toIso||toIso<fromIso){historyPdfScopeMessage.textContent="محدوده تاریخ معتبر نیست.";historyPdfScopeConfirm.disabled=true;return;}
    const matchingReports=allReports.filter(row=>row.status==="final"&&String(row.visit_date||"").slice(0,10)>=fromIso&&String(row.visit_date||"").slice(0,10)<=toIso);
    historyPdfScopeDialog.dataset.from=fromIso;historyPdfScopeDialog.dataset.to=toIso;
    const customerNames=[...new Set(matchingReports.map(row=>row.cafe_name_snapshot||"مشتری"))].slice(0,5).join("، ");
    historyPdfScopePreview.textContent="محدوده انتخاب‌شده: "+formatPersianDate(fromIso,false)+" تا "+formatPersianDate(toIso,false)+" • تعداد گزارش نهایی: "+matchingReports.length+" • مشتریان نمونه: "+(customerNames||"—");
    historyPdfScopeMessage.textContent=matchingReports.length?"پیش‌نمایش داده‌های واقعی آماده است. تأیید نهایی فقط همین بازه را صادر می‌کند.":"برای این محدوده گزارش نهایی قابل‌دسترسی وجود ندارد؛ ساخت PDF قفل است.";
    historyPdfScopeConfirm.disabled=!matchingReports.length;
  });
  historyPdfScopeConfirm.addEventListener("click",()=>{
    const fromIso=historyPdfScopeDialog.dataset.from,toIso=historyPdfScopeDialog.dataset.to;
    if(!fromIso||!toIso)return;
    historyPdfScopeDialog.close();
    void generateScopedPdf("request_taj_crm_report_pdf",{p_organization_id:orgId,p_from_date:fromIso,p_to_date:toIso},historyPdfScopeButton,historyPdfScopeNote);
  });
  historyPdfScopePanel.append(historyPdfScopeHead,historyPdfScopeFields,historyPdfScopePreviewButton,historyPdfScopePreview,historyPdfScopeMessage,historyPdfScopeConfirm,historyPdfScopeCancel);
  historyPdfScopeDialog.append(historyPdfScopePanel);
  historyPdfScopeButton.addEventListener("click",()=>{
    const years=historyYearsFromData();
    historyPdfScopeYear.replaceChildren();
    years.forEach(year=>historyPdfScopeYear.append(new Option(year,year)));
    historyPdfScopeYear.disabled=!years.length;
    historyPdfScopeMode.options[0].disabled=!years.length;
    if(years.length){historyPdfScopeYear.value=years[0];refreshHistoryPdfMonths();}
    if(!years.length)historyPdfScopeMode.value="range";
    historyPdfScopeMode.dispatchEvent(new Event("change"));
    historyPdfScopePreview.textContent="";historyPdfScopeMessage.textContent="";historyPdfScopeConfirm.disabled=true;
    if(!historyPdfScopeDialog.open)historyPdfScopeDialog.showModal();
  });
  historyPdfExports.append(historyPdfScopeButton,historyPdfScopeNote);
  [["visit_reports","گزارش‌های ویزیت"],["cafes","پرونده مشتریان"],["customer_contacts","مخاطبان مشتریان"],["customer_followups","پیگیری‌های مشتریان"]].forEach(([tableName,label])=>{
    const button=make("button","ghost section-pdf-button","ساخت PDF: "+label);button.type="button";
    const note=make("p","data-meta section-pdf-message","");
    button.disabled=!orgId;
    button.addEventListener("click",()=>generateSectionPdf(module,tableName,orgId,button,note));
    historyPdfExports.append(button,note);
  });
  history.append(historyPdfExports,historyPdfScopeDialog);
  const jalali = value => {
    if(!value) return {year:"نامشخص",month:"تاریخ نامشخص",day:"نامشخص",label:"تاریخ نامشخص"};
    const d=new Date(value);
    const parts=new Intl.DateTimeFormat("fa-IR-u-ca-persian",{timeZone:"Asia/Tehran",year:"numeric",month:"long",day:"numeric"}).formatToParts(d);
    const p=Object.fromEntries(parts.map(x=>[x.type,x.value]));
    return {year:p.year||"",month:p.month||"",day:p.day||"",label:new Intl.DateTimeFormat("fa-IR-u-ca-persian",{timeZone:"Asia/Tehran",year:"numeric",month:"long",day:"numeric"}).format(d)};
  };
  const territoryFor = r => { const cafe=cafes.find(c=>c.id===r.cafe_id); return territories.find(t=>t.id===r.territory_id || t.id===cafe?.territory_id) || null; };
  const territoryNameFor = r => r.territory_name_snapshot || territoryFor(r)?.name || r.neighborhood_snapshot || cafes.find(c=>c.id===r.cafe_id)?.neighborhood || "محدوده ثبت‌نشده";
  const boundaryFor = (r,side) => r[side+"_boundary_snapshot"] || territoryFor(r)?.[side+"_boundary"] || null;
  const reportDateKey = r => {
    const d=new Date(r.visit_date||r.finalized_at||r.created_at||0);
    return Number.isNaN(d.getTime()) ? "unknown" : new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).format(d);
  };
  const primaryForHistory = id => contacts.find(c=>c.cafe_id===id&&c.is_primary)||contacts.find(c=>c.cafe_id===id);
  const showHistoryHome = () => {
    historyBody.replaceChildren();
    const launch=make("button","history-launch-circle");
    launch.type="button";
    launch.append(make("span","history-launch-icon","◷"),make("b","","مشاهده سوابق گزارشات"),make("small","","ورود به آرشیو ویزیت‌ها"));
    launch.addEventListener("click",showHistoryMonths);
    historyBody.append(launch);
  };
  const historyMonths=["فروردین","اردیبهشت","خرداد","تیر","مرداد","شهریور","مهر","آبان","آذر","دی","بهمن","اسفند"];
  const historyYearsFromData = () => [...new Set([
    new Intl.DateTimeFormat("fa-IR-u-ca-persian",{timeZone:"Asia/Tehran",year:"numeric"}).format(new Date()),
    ...allReports.map(row=>jalali(row.visit_date||row.finalized_at||row.created_at).year),
    ...[...localDailyDraftByDate.keys()].map(date=>jalali(date+"T12:00:00+03:30").year)
  ].filter(year=>/^\d{4}$/.test(String(year).replace(/[۰-۹]/g,d=>"۰۱۲۳۴۵۶۷۸۹".indexOf(d)))))]
    .sort((a,b)=>Number(String(b).replace(/[۰-۹]/g,d=>"۰۱۲۳۴۵۶۷۸۹".indexOf(d)))-Number(String(a).replace(/[۰-۹]/g,d=>"۰۱۲۳۴۵۶۷۸۹".indexOf(d))));
  const historyYearToAscii = year => String(year).replace(/[۰-۹]/g,d=>"۰۱۲۳۴۵۶۷۸۹".indexOf(d));
  const showHistoryMonths = () => {
    historyBody.replaceChildren(historyFilters);
    const back=make("button","ghost orbit-back","← بازگشت");
    back.type="button";back.addEventListener("click",showHistoryHome);
    const years=historyYearsFromData();
    historyBody.append(back,make("h5","","انتخاب ماه • ابتدا سال"));
    const selectedYear=historyYearFilter.value||"all";
    historyYearFilter.replaceChildren(new Option("همه سال‌ها","all"));
    years.forEach(year=>historyYearFilter.append(new Option(year,year)));
    if(years.includes(selectedYear))historyYearFilter.value=selectedYear;
    else historyYearFilter.value="all";
    const activeYear=historyYearFilter.value;
    const previousMonth=historyMonthFilter.value;
    const monthPlaceholder=new Option("انتخاب کن","");monthPlaceholder.disabled=true;
    historyMonthFilter.replaceChildren(monthPlaceholder,new Option("تمام تاریخ‌ها","all"));
    years.filter(year=>activeYear==="all"||year===activeYear).forEach(year=>{
      historyMonths.forEach(name=>historyMonthFilter.append(new Option(name+" "+year,year+"-"+name)));
    });
    if([...historyMonthFilter.options].some(option=>option.value===previousMonth))historyMonthFilter.value=previousMonth;
    else historyMonthFilter.value="all";
    [...new Set(allReports.map(territoryNameFor).filter(Boolean))].sort((a,b)=>a.localeCompare(b,"fa")).forEach(name=>{
      if(![...historyTerritoryFilter.options].some(option=>option.value===name))historyTerritoryFilter.append(new Option(name,name));
    });
    const filteredReports=getFilteredHistoryReports();
    const groups=new Map(), monthReportsByKey=new Map();
    years.filter(year=>selectedYear==="all"||year===selectedYear).forEach(year=>{
      historyMonths.forEach((name,index)=>{
        const key=year+"-"+name;
        const reports=allReports.filter(row=>{
          const date=jalali(row.visit_date||row.finalized_at||row.created_at);
          return date.year===year&&date.month===name;
        });
        const matched=filteredReports.filter(row=>{
          const date=jalali(row.visit_date||row.finalized_at||row.created_at);
          return date.year===year&&date.month===name;
        });
        groups.set(key,{year,month:name,monthNumber:index+1,reports});
        monthReportsByKey.set(key,matched);
      });
    });
    const grid=make("div","history-choice-grid history-month-grid");
    const selectedMonth=historyMonthFilter.value;
    const hasFilters=!!historyProductFilter.value.trim()||!!historyActivityFilter.value.trim()||!!historyGoalFilter.value.trim()||historyTerritoryFilter.value!=="all";
    const visibleGroups=[...groups.entries()].filter(([key])=>(selectedMonth==="all"||key===selectedMonth)&&(!hasFilters||monthReportsByKey.get(key).length>0));
    visibleGroups.forEach(([key,g])=>{
      const monthReports=monthReportsByKey.get(key)||[];
      const btn=make("button","history-choice history-month-choice");
      btn.type="button";btn.append(make("b","",g.month),make("small","",g.year+" • "+monthReports.length.toLocaleString("fa-IR")+" گزارش"));
      btn.addEventListener("click",()=>showHistoryDays(key,g));grid.append(btn);
    });
    if(!visibleGroups.length)grid.append(make("p","empty-state","برای سال و ماه انتخاب‌شده گزارشی در آرشیو وجود ندارد."));
    historyBody.append(grid);
  };
  const dailyFormEventFor = dateKey => operationEvents.find(event =>
    event.entity_table === "taj_crm_daily_forms" &&
    event.event_type === "taj_crm_daily_form_finalized" &&
    event.payload?.report_date === dateKey
  );
  const showHistoryDayEditor = async (rows,dateKey,area,monthKey,group) => {
    if(!canManageTarget){showHistoryDay(rows,dateKey,area,monthKey,group);return;}
    if(rows.length){
      const headerResult=await supabase.from("operation_events").select("*")
        .eq("organization_id",orgId).eq("entity_table","taj_crm_daily_forms")
        .eq("event_type","taj_crm_daily_form_finalized").order("created_at",{ascending:false}).limit(500);
      if(headerResult.error){historyBody.replaceChildren(make("p","message","خواندن سربرگ فرم روزانه ناموفق بود: "+(headerResult.error.message||"خطای نامشخص")));return;}
      operationEvents.splice(0,operationEvents.length,...(headerResult.data||[]));
    }
    historyBody.replaceChildren();
    const back=make("button","ghost orbit-back","← بازگشت به مشاهده گزارش روز");
    back.type="button";back.addEventListener("click",()=>rows.length?showHistoryDay(rows,dateKey,area,monthKey,group):showHistoryEmptyDay(dateKey,monthKey,group));
    historyBody.append(back,make("h5","","ویرایش فرم روزانه • "+jalali(dateKey+"T12:00:00+03:30").label));
    const first=rows[0]||null;
    const localDraft=localDailyDraftByDate.get(dateKey)||null;
    const draftPayload=localDraft?.payload||{};
    const event=dailyFormEventFor(dateKey);
    const formId=event?.entity_id||event?.payload?.form_id||localDraft?.id||crypto.randomUUID();
    const territoryId=first?.territory_id||event?.payload?.territory_id||localDraft?.territory_id||null;
    const territoryPanel=make("section","history-territory history-manager-territory");
    const areaInput=addField(territoryPanel,"نام محدوده ویزیت","history_manager_area","text",true);
    areaInput.value=first?.territory_name_snapshot||draftPayload.area||area||event?.payload?.territory_name||"";
    const boundaryFields={};
    [["north","مرز شمالی"],["south","مرز جنوبی"],["east","مرز شرقی"],["west","مرز غربی"]].forEach(([key,label])=>{
      const input=addField(territoryPanel,label,"history_manager_"+key,"text");
      input.value=boundaryFor(first||{},key)||draftPayload.boundaries?.[key]||"";
      boundaryFields[key]=input;
    });
    historyBody.append(territoryPanel);
    const ordered=rows.length?rows.slice().sort((x,y)=>Number(x.visit_number||0)-Number(y.visit_number||0)||String(x.created_at||"").localeCompare(String(y.created_at||""))):
      (draftPayload.rows||[]).map(row=>({
        cafe_name_snapshot:row.name,manager_name_snapshot:row.contactName,address_snapshot:row.address,
        phone_snapshot:row.phone,mobile_phone_snapshot:row.phone,landline_phone_snapshot:row.landlinePhone||null,
        needs_snapshot:row.needs,report_text:row.report,conversion_probability:row.conversionProbability||"unknown",
        cafe_id:row.cafeId,operation_id:row.operationId,cooperation_status:row.cooperation,
        cafe_grade_snapshot:row.cafeGrade
      }));
    const editorList=make("div","history-manager-rows");
    const editors=[];
    for(let index=0;index<20;index++){
      const original=ordered[index]||null;
      const card=make("section","history-manager-row");
      card.append(make("b","","ردیف "+String(index+1).toLocaleString("fa-IR")));
      const name=addField(card,"نام کافه","history_manager_cafe_"+index,"text");
      const manager=addField(card,"نام مدیر","history_manager_contact_"+index,"text");
      const address=addField(card,"آدرس","history_manager_address_"+index,"textarea");
      const mobilePhone=addField(card,"شماره موبایل","history_manager_mobile_"+index,"tel");
      const landlinePhone=addField(card,"شماره ثابت","history_manager_landline_"+index,"tel");
      const needs=addField(card,"لاین‌های مصرفی","history_manager_needs_"+index,"textarea");
      const report=addField(card,"خلاصه مذاکره و نتیجه ویزیت","history_manager_report_"+index,"textarea");
      const conversionProbability=addField(card,"احتمال تبدیل مشتری","history_manager_probability_"+index,"select",true,[
        {value:"near_purchase",label:"نزدیک به خرید"},
        {value:"low_interest",label:"تمایل کم"},
        {value:"unknown",label:"نامشخص"}
      ]);
      name.value=original?.cafe_name_snapshot||"";
      manager.value=original?.manager_name_snapshot||"";
      address.value=original?.address_snapshot||"";
      mobilePhone.value=original?.mobile_phone_snapshot||original?.phone_snapshot||"";
      landlinePhone.value=original?.landline_phone_snapshot||"";
      needs.value=original?.needs_snapshot||"";
      report.value=original?.report_text||"";
      conversionProbability.value=original?.conversion_probability||"unknown";
      [name,manager,address,mobilePhone,landlinePhone,needs,report,conversionProbability].forEach(input=>input.addEventListener("input",()=>{
        confirm.disabled=true;preview.classList.add("hidden");message.textContent="تغییرات جدید انجام شد؛ پیش‌نمایش را دوباره بساز.";
      }));
      editors.push({original,name,manager,address,mobilePhone,landlinePhone,needs,report,conversionProbability});
      editorList.append(card);
    }
    historyBody.append(editorList);
    const preview=make("pre","history-edit-preview hidden","");
    const message=make("p","message","");
    const previewButton=make("button","ghost","پیش‌نمایش فرم روزانه");
    previewButton.type="button";
    const confirm=make("button","primary","تأیید نهایی و ذخیره فرم روزانه");
    confirm.type="button";confirm.disabled=true;
    [areaInput,...Object.values(boundaryFields)].forEach(input=>input.addEventListener("input",()=>{
      confirm.disabled=true;preview.classList.add("hidden");message.textContent="تغییرات محدوده انجام شد؛ پیش‌نمایش را دوباره بساز.";
    }));
    previewButton.addEventListener("click",()=>{
      if(!historySchemaReady){message.textContent="ساختار جدید احتمال تبدیل و شماره‌های جداگانه هنوز در دیتابیس فعال نیست؛ ذخیره تاریخی قفل است.";return;}
      const rowsPayload=editors.map(item=>({
        report_id:item.original?.id||null,
        operation_id:item.original?.operation_id||crypto.randomUUID(),
        cafe_id:item.original?.cafe_id||null,
        cafe_name_snapshot:item.name.value.trim(),
        manager_name_snapshot:item.manager.value.trim(),
        address_snapshot:item.address.value.trim(),
        phone_snapshot:item.mobilePhone.value.trim()||item.landlinePhone.value.trim(),
          mobile_phone_snapshot:item.mobilePhone.value.trim(),
          landline_phone_snapshot:item.landlinePhone.value.trim(),
        needs_snapshot:item.needs.value.trim(),
        report_text:item.report.value.trim(),
          conversion_probability:item.conversionProbability.value,
        cooperation_status:item.original?.cooperation_status||"negotiation",
        cafe_grade_snapshot:item.original?.cafe_grade_snapshot||null
      })).filter(item=>item.report_id||item.cafe_name_snapshot||item.report_text||item.phone_snapshot||item.address_snapshot);
      preview.textContent="تاریخ: "+jalali(dateKey+"T12:00:00+03:30").label+
        "\nمحدوده: "+areaInput.value+
        "\nتعداد ردیف‌های دارای اطلاعات: "+rowsPayload.length+
        "\n\n"+rowsPayload.map((row,index)=>(index+1)+". "+row.cafe_name_snapshot+" • "+row.manager_name_snapshot+
          " • موبایل: "+(row.mobile_phone_snapshot||"—")+" • ثابت: "+(row.landline_phone_snapshot||"—")+
          " • احتمال تبدیل: "+({near_purchase:"نزدیک به خرید",low_interest:"تمایل کم",unknown:"نامشخص"}[row.conversion_probability]||"—")+
          " • "+row.report_text).join("\n");
      preview.classList.remove("hidden");
      const invalidNewRow=rowsPayload.some(item=>!item.report_id&&(!item.cafe_name_snapshot||!item.report_text||item.report_text.length<3||!item.conversion_probability));
      confirm.disabled=!areaInput.value.trim()||rowsPayload.length===0||invalidNewRow;
      message.textContent=invalidNewRow?"هر ردیف جدید باید نام کافه، خلاصه مذاکره و احتمال تبدیل داشته باشد.":confirm.disabled?"نام محدوده و حداقل یک ردیف معتبر لازم است.":"پیش‌نمایش آماده است؛ ذخیره فقط با مجوز مدیر انجام می‌شود.";
    });
    confirm.addEventListener("click",async()=>{
      if(confirm.disabled)return;
      confirm.disabled=true;previewButton.disabled=true;message.textContent="در حال ذخیره فرم روزانه با مجوز مدیر…";
      try{
        const rowsPayload=editors.map(item=>({
          report_id:item.original?.id||null,
          operation_id:item.original?.operation_id||crypto.randomUUID(),
          cafe_id:item.original?.cafe_id||null,
          cafe_name_snapshot:item.name.value.trim(),
          manager_name_snapshot:item.manager.value.trim(),
          address_snapshot:item.address.value.trim(),
          phone_snapshot:item.mobilePhone.value.trim()||item.landlinePhone.value.trim(),
          mobile_phone_snapshot:item.mobilePhone.value.trim(),
          landline_phone_snapshot:item.landlinePhone.value.trim(),
          needs_snapshot:item.needs.value.trim(),
          report_text:item.report.value.trim(),
          conversion_probability:item.conversionProbability.value,
          cooperation_status:item.original?.cooperation_status||"negotiation",
          cafe_grade_snapshot:item.original?.cafe_grade_snapshot||null
        })).filter(item=>item.report_id||item.cafe_name_snapshot||item.report_text||item.phone_snapshot||item.address_snapshot);
        const {data,error}=await supabase.rpc("taj_crm_manager_daily_form_commit",{
          p_organization_id:orgId,
          p_form_id:formId,
          p_report_date:dateKey,
          p_territory_id:territoryId,
          p_territory:{name:areaInput.value.trim(),north_boundary:boundaryFields.north.value.trim(),south_boundary:boundaryFields.south.value.trim(),east_boundary:boundaryFields.east.value.trim(),west_boundary:boundaryFields.west.value.trim()},
          p_rows:rowsPayload,
          p_confirm:true
        });
        if(error)throw error;
        if(!data?.saved)throw new Error("تأیید ذخیره فرم روزانه از سرور دریافت نشد.");
        const reread=await supabase.from("visit_reports").select("*").eq("organization_id",orgId).eq("visit_date",dateKey).order("created_at",{ascending:true});
        if(reread.error)throw reread.error;
        const refreshed=reread.data||[];
        const eventReread=await supabase.from("operation_events").select("*")
          .eq("organization_id",orgId)
          .eq("entity_table","taj_crm_daily_forms").eq("event_type","taj_crm_daily_form_finalized");
        if(eventReread.error)throw eventReread.error;
        const refreshedEvent=(eventReread.data||[]).find(item=>item.payload?.report_date===dateKey);
        if(!refreshedEvent)throw new Error("بازخوانی سربرگ فرم روزانه تأیید نشد.");
        const retained=allReports.filter(report=>reportDateKey(report)!==dateKey);
        allReports.splice(0,allReports.length,...retained,...refreshed);
        const retainedEvents=operationEvents.filter(item=>item.payload?.report_date!==dateKey);
        operationEvents.splice(0,operationEvents.length,...retainedEvents,refreshedEvent);
        message.textContent="فرم روزانه ذخیره و از دیتابیس بازخوانی شد.";
        showHistoryDay(refreshed,dateKey,areaInput.value.trim(),monthKey,group);
      }catch(error){
        message.textContent="ذخیره فرم روزانه ناموفق بود: "+(error.message||"خطای نامشخص");
        confirm.disabled=false;previewButton.disabled=false;
      }
    });
    historyBody.append(previewButton,preview,confirm,message);
  };
  const showHistoryDraftDay = (draft,iso,monthKey,group) => {
    const payload=draft?.payload||{};
    historyBody.replaceChildren();
    const back=make("button","ghost orbit-back","← بازگشت به روزها");
    back.type="button";back.addEventListener("click",()=>showHistoryDays(monthKey,group));
    historyBody.append(back,make("h5","", "پیش‌نویس گزارش ویزیت • "+jalali(iso+"T12:00:00+03:30").label));
    const area=make("section","history-territory");
    area.append(make("b","","محدوده: "+(payload.area||"ثبت نشده")));
    const bounds=payload.boundaries||{};
    area.append(make("p","",["north","south","east","west"].map((side,index)=>["شمال","جنوب","شرق","غرب"][index]+": "+(bounds[side]||"")).join("  |  ")));
    historyBody.append(area);
    const list=make("div","history-cafe-list");
    const rows=payload.rows||[];
    for(let index=0;index<20;index++){
      const row=rows[index]||{};
      const card=make("article","history-visit-row");
      card.append(make("b","","ردیف "+String(index+1).toLocaleString("fa-IR")));
      [["نام کافه",row.name],["نام مدیر",row.contactName],["آدرس",row.address],["شماره تماس",row.phone],["لاین‌های مصرفی",row.needs],["گزارش مذاکره",row.report]].forEach(([label,value])=>{
        const line=make("p","history-visit-field");line.append(make("strong","",label+" / "),make("span","",value||""));card.append(line);
      });
      list.append(card);
    }
    historyBody.append(list);
    if(canManageTarget){
      const edit=make("button","primary","✎ ویرایش پیش‌نویس در فرم ۲۰ ردیفی");edit.type="button";
      edit.addEventListener("click",()=>showHistoryDayEditor([],iso,"",monthKey,group));
      historyBody.append(edit);
    }else if(iso===serverTodayIso){
      const resume=make("button","primary","ادامه پیش‌نویس");resume.type="button";
      resume.addEventListener("click",async()=>{await restoreDraft(draft);reportDialog.hidden=false;if(!reportDialog.open)reportDialog.showModal();});
      historyBody.append(resume);
    }
    const draftPdfButton=make("button","primary history-day-pdf","PDF");
    draftPdfButton.type="button";draftPdfButton.disabled=true;
    draftPdfButton.setAttribute("aria-label","PDF پیش‌نویس؛ پس از نهایی‌سازی فعال می‌شود");
    historyBody.append(draftPdfButton,make("p","data-meta history-day-pdf-message","این مورد پیش‌نویس است؛ خروجی PDF نهایی فقط پس از ثبت نهایی گزارش فعال می‌شود."));
  };
  const showHistoryDays = (monthKey,group) => {
    historyBody.replaceChildren();
    const back=make("button","ghost orbit-back","← بازگشت به ماه‌ها");
    back.type="button";back.addEventListener("click",showHistoryMonths);
    historyBody.append(back,make("h5","","ماه "+group.month+" "+group.year));
    const list=make("div","history-choice-grid history-day-grid");
    list.setAttribute("dir","rtl");
    let dayCount=0;
    for(let day=1;day<=31;day++){
      const iso=jalaliInputToIso(historyYearToAscii(group.year)+"/"+String(group.monthNumber).padStart(2,"0")+"/"+String(day).padStart(2,"0"));
      if(!iso)break;
      dayCount++;
      const dayRows=group.reports.filter(row=>reportDateKey(row)===iso);
      const localDraft=localDailyDraftByDate.get(iso)||null;
      const dailyEvent=dailyFormEventFor(iso);
      const finalRows=dayRows.filter(row=>row.status===undefined||row.status==="final");
      const draftRows=dayRows.filter(row=>row.status==="draft");
      const state=finalRows.length||dailyEvent?"final":(draftRows.length||localDraft)?"draft":"empty";
      const areas=[...new Set(dayRows.map(territoryNameFor).filter(Boolean))];
      const area=areas.length===1?areas[0]:areas.length>1?"چند محدوده (سوابق قدیمی)":
        (localDraft?.payload?.area||dailyEvent?.payload?.territory_name||"");
      const date=jalali(iso+"T12:00:00+03:30");
      const wrap=make("div","history-day-cell history-day-"+state);
      wrap.setAttribute("dir","rtl");
      const button=make("button","history-choice history-day-choice history-day-button");
      button.type="button";button.setAttribute("dir","rtl");
      button.append(make("b","",date.day+" "+date.month+" • "),make("small","",state==="empty"?"":area));
      button.addEventListener("click",()=>{
        if(dayRows.length)showHistoryDay(dayRows,iso,area,monthKey,group);
        else if(localDraft)showHistoryDraftDay(localDraft,iso,monthKey,group);
        else showHistoryEmptyDay(iso,monthKey,group);
      });
      if(state!=="empty"&&canManageTarget){
        const edit=make("button","history-day-edit","✎");edit.type="button";
        edit.setAttribute("aria-label","ویرایش فرم روزانه "+date.label);
        edit.addEventListener("click",()=>showHistoryDayEditor(dayRows,iso,area,monthKey,group));wrap.append(button,edit);
      }else if(state==="empty"&&canManageTarget){
        const add=make("button","history-day-add","＋");add.type="button";
        add.setAttribute("aria-label","افزودن گزارش برای "+date.label);
        add.addEventListener("click",()=>showHistoryDayEditor([],iso,area,monthKey,group));wrap.append(button,add);
      }else wrap.append(button);
      list.append(wrap);
    }
    historyBody.append(list);
    if(!dayCount)historyBody.append(make("p","empty-state","روزهای این ماه قابل محاسبه نیستند."));
  };
  const showHistoryEmptyDay=(iso,monthKey,group)=>{
    historyBody.replaceChildren();
    const back=make("button","ghost orbit-back","← بازگشت به روزها");
    back.type="button";back.addEventListener("click",()=>showHistoryDays(monthKey,group));
    historyBody.append(back,make("h5","",jalali(iso+"T12:00:00+03:30").label));
    historyBody.append(make("p","empty-state","هیچ موردی برای تاریخ انتخابی ثبت نشده است"));
  };
  const showHistoryDay = (rows,dateKey,area,monthKey,group) => {
    historyBody.replaceChildren();
    const back=make("button","ghost orbit-back","← بازگشت به روزها");
    back.type="button";back.addEventListener("click",()=>showHistoryDays(monthKey,group));
    historyBody.append(back,make("h5","","گزارش‌های "+jalali(rows[0].visit_date||rows[0].finalized_at||rows[0].created_at).label));
    const bounds=make("div","history-territory");
    bounds.append(make("b","","محدوده: "+area));
    const sides=["north","south","east","west"];
    const labels={north:"شمال",south:"جنوب",east:"شرق",west:"غرب"};
    bounds.append(make("p","",sides.map(side=>labels[side]+": "+(boundaryFor(rows[0],side)||"ثبت نشده")).join("  |  ")));
    if(!rows[0].territory_name_snapshot) bounds.append(make("small","muted","مرزهای تاریخی این گزارش در ساختار فعلی ذخیره نشده‌اند؛ پس از تکمیل مهاجرت CRM، مرزها برای گزارش‌های جدید ثابت می‌مانند."));
    historyBody.append(bounds);
    const list=make("div","history-cafe-list");
    const orderedRows=rows.slice().sort((x,y)=>Number(x.visit_number||0)-Number(y.visit_number||0)||String(x.cafe_name_snapshot||"").localeCompare(String(y.cafe_name_snapshot||""),"fa"));
    for(let index=0;index<20;index++){
      const selected=orderedRows[index]||null;
      const card=make("article","history-visit-row history-cafe-choice");
      card.append(make("b","","ردیف "+String(index+1).toLocaleString("fa-IR")));
      const fields=[
        ["نام کافه",selected?.cafe_name_snapshot||""],
        ["نام مدیر",selected?.manager_name_snapshot||""],
        ["آدرس",selected?.address_snapshot||""],
        ["شماره تماس",selected?.phone_snapshot||""],
        ["لاین‌های مصرفی",selected?.needs_snapshot||""],
        ["گزارش مذاکره",selected?.report_text||""]
      ];
      fields.forEach(([label,value])=>{
        const line=make("p","history-visit-field");
        line.append(make("strong","",label+" / "));
        line.append(make("span","",value));
        card.append(line);
      });
      list.append(card);
    }
    historyBody.append(list);
    const dayPdfButton=make("button","primary history-day-pdf","PDF");
    dayPdfButton.type="button";dayPdfButton.disabled=!orgId||!rows.some(row=>row.status==="final"||row.status===undefined);
    const dayPdfMessage=make("p","data-meta history-day-pdf-message","");
    dayPdfButton.addEventListener("click",()=>{
      openPdfScopeConfirmation("پیش‌نمایش PDF گزارش روزانه",formatPersianDate(dateKey,false),()=>{
        void generateScopedPdf("request_taj_crm_report_pdf",{p_organization_id:orgId,p_from_date:dateKey,p_to_date:dateKey},dayPdfButton,dayPdfMessage);
      },"تعداد گزارش‌های نهایی: "+rows.filter(row=>row.status==="final").length+" • مشتریان: "+rows.map(row=>row.cafe_name_snapshot||"مشتری").filter(Boolean).slice(0,5).join("، "));
    });
    historyBody.append(dayPdfButton,dayPdfMessage);
  };
  const showHistoryCafe = async (cafe,selected,dayRows,dateKey,area,monthKey,group) => {
    historyBody.replaceChildren();
    const back=make("button","ghost orbit-back","← بازگشت به فهرست کافه‌ها");
    back.type="button";back.addEventListener("click",()=>showHistoryDay(dayRows,dateKey,area,monthKey,group));
    historyBody.append(back,make("h5","",cafe ? "پروفایل کافه و گزارش ویزیت" : "گزارش مستقل ویزیت"));
    if(!cafe){
      const standalone=make("section","history-selected-report history-standalone-report");
      standalone.append(make("h6","",selected.cafe_name_snapshot||"گزارش بدون نام"));
      standalone.append(make("p","", "تاریخ ثبت: "+jalali(selected.visit_date||selected.created_at).label+" • محدوده: "+territoryNameFor(selected)));
      standalone.append(make("p","", "مرزها: "+["north","south","east","west"].map(side=>({north:"شمال",south:"جنوب",east:"شرق",west:"غرب"}[side])+": "+(boundaryFor(selected,side)||"ثبت نشده")).join(" | ")));
      standalone.append(make("p","", "مدیر / مخاطب: "+(selected.manager_name_snapshot||"ثبت نشده")+" • تماس: "+(selected.phone_snapshot||"ثبت نشده")));
      standalone.append(make("p","", "آدرس: "+(selected.address_snapshot||"ثبت نشده")+" • نیاز: "+(selected.needs_snapshot||"ثبت نشده")));
      standalone.append(make("p","", "سطح کافه: "+(selected.cafe_grade_snapshot||"ثبت نشده")+" • وضعیت: "+(selected.cooperation_status||"ثبت نشده")));
      const body=make("p","","");body.textContent=selected.report_text||"شرح گزارش ثبت نشده است.";standalone.append(body);
      if(selected.follow_up_at)standalone.append(make("p","","پیگیری بعدی: "+jalali(selected.follow_up_at).label));
      const related=dayRows.filter(r=>!r.cafe_id&&r.cafe_name_snapshot===selected.cafe_name_snapshot)
        .slice().sort((a,b)=>String(b.visit_date||b.created_at||"").localeCompare(String(a.visit_date||a.created_at||"")));
      if(related.length>1){
        standalone.append(make("h6","","گزارش‌های مستقل دیگر با همین نام"));
        related.filter(r=>r.id!==selected.id).forEach(r=>{
          const item=make("article","history-timeline-item");
          item.append(make("b","",jalali(r.visit_date||r.created_at).label),make("p","",r.report_text||"بدون شرح"));
          standalone.append(item);
        });
      }
      historyBody.append(standalone);
      return;
    }
    let profile=cafe, reports=finalReports.filter(r=>r.cafe_id===cafe.id);
    try{
      const detail=await api({action:"crm_profile_history",module_key:"taj.crm",organization_id:orgId,cafe_id:cafe.id});
      profile=detail.cafe||cafe; reports=(detail.reports||reports).filter(r=>r.status==="final");
    }catch(error){historyBody.append(make("p","message","دریافت تاریخچه کامل ممکن نشد؛ گزارش‌های بارگذاری‌شده نمایش داده می‌شوند. "+error.message));}
    const contact=primaryForHistory(cafe.id);
    const profileCard=make("section","history-profile-card");
    profileCard.append(make("h6","",profile.name||cafe.name));
    profileCard.append(make("p","", "مدیر: "+(contact?.full_name||"ثبت نشده")+" • تماس: "+(contact?.phone||profile.phone||"ثبت نشده")));
    profileCard.append(make("p","", "آدرس: "+(profile.address||"ثبت نشده")+" • مصرف ماهانه: "+(profile.monthly_consumption_kg??"—")+" کیلو"));
    profileCard.append(make("p","", "تأمین‌کننده فعلی: "+(profile.current_supplier||"ثبت نشده")));
    const latestGrade=reports.slice().sort((a,b)=>String(b.visit_date||b.finalized_at||b.created_at||"").localeCompare(String(a.visit_date||a.finalized_at||a.created_at||"")))[0]?.cafe_grade_snapshot;
    profileCard.append(make("p","", "سطح کافه: "+(selected.cafe_grade_snapshot||latestGrade||"در گزارش‌های قبلی ثبت نشده")));
    const customerOrders=invoices.filter(invoice=>invoice.cafe_id===cafe.id || (invoice.customer_name_snapshot&&invoice.customer_name_snapshot===(profile.name||cafe.name)));
    const latestOrder=customerOrders.slice().sort((a,b)=>String(b.issue_date||"").localeCompare(String(a.issue_date||"")))[0];
    if(latestOrder?.issue_date){
      const lastOrderDate=new Date(String(latestOrder.issue_date).slice(0,10)+"T12:00:00+03:30");
      const elapsedDays=Number.isNaN(lastOrderDate.getTime())?"نامشخص":Math.max(0,Math.floor((Date.now()-lastOrderDate.getTime())/86400000));
      profileCard.append(make("p","history-last-order","آخرین سفارش: "+formatPersianDate(latestOrder.issue_date,false)+" • فاصله از آخرین سفارش: "+elapsedDays+" روز • فاکتور "+(latestOrder.invoice_number??"—")));
    }else{
      profileCard.append(make("p","history-last-order","آخرین سفارش ثبت‌شده: ندارد"));
    }
    const ordersPanel=make("details","history-orders-panel");
    ordersPanel.append(make("summary","","سوابق سفارش و فاکتور • "+customerOrders.length));
    if(customerOrders.length){
      customerOrders.slice().sort((a,b)=>String(b.issue_date||"").localeCompare(String(a.issue_date||""))).forEach(invoice=>{
        const order=make("article","history-order-row");
        order.append(make("b","","فاکتور "+(invoice.invoice_number??"—")));
        order.append(make("span","",formatPersianDate(invoice.issue_date,false)+" • "+(invoice.status||"وضعیت ثبت نشده")));
        order.append(make("strong","",String(invoice.total??"—")+" "+(invoice.currency||"")));
        const items=invoiceItems.filter(item=>item.invoice_id===invoice.id);
        const itemList=make("details","history-order-items");
        itemList.append(make("summary","","اقلام فاکتور • "+items.length));
        if(items.length)items.forEach(item=>itemList.append(make("p","",String(item.product_name_snapshot||"محصول")+" • "+(item.quantity??"—")+" "+(item.unit||"")+" • "+(item.line_total??"—"))));
        else itemList.append(make("small","muted","اقلامی در داده‌های قابل‌دسترسی برای این فاکتور پیدا نشد."));
        order.append(itemList);
        ordersPanel.append(order);
      });
    }else ordersPanel.append(make("small","muted","در سوابق قابل‌دسترسی فاکتوری برای این مشتری ثبت نشده است."));
    profileCard.append(ordersPanel);
    const orderAction=make("button","ghost history-order-action","ثبت سفارش جدید");
    orderAction.type="button";
    orderAction.addEventListener("click",()=>{void openSalesForCustomer(cafe.id);});
    profileCard.append(orderAction);
    historyBody.append(profileCard);
    const reportCard=make("section","history-selected-report");
    reportCard.append(make("h6","","گزارش انتخاب‌شده • "+jalali(selected.visit_date||selected.created_at).label));
    const selectedArea=territoryFor(selected);
    reportCard.append(make("p","", "محدوده: "+(territoryNameFor(selected)||selectedArea?.name||area)));
    reportCard.append(make("p","", "نوع ویزیت: "+(selected.visit_type==="new"?"مشتری جدید":"مشتری قبلی")));
    reportCard.append(make("p","", "مدیر هنگام ثبت: "+(selected.manager_name_snapshot||"ثبت نشده")+" • تماس: "+(selected.phone_snapshot||"ثبت نشده")));
    reportCard.append(make("p","", "آدرس هنگام ثبت: "+(selected.address_snapshot||"ثبت نشده")));
    reportCard.append(make("p","", "نیاز و لاین مصرفی: "+(selected.needs_snapshot||"ثبت نشده")));
    reportCard.append(make("p","", "سطح کافه: "+(selected.cafe_grade_snapshot||"ثبت نشده")));
    const reportBody=make("p","","");
    reportBody.textContent=selected.report_text||"شرح گزارش ثبت نشده است.";
    reportCard.append(reportBody);
    reportCard.append(make("p","muted","وضعیت پیگیری: "+(selected.cooperation_status||"ثبت نشده")+" • "+(selected.cooperation_status_note||"")));
    if(selected.follow_up_at) reportCard.append(make("p","", "پیگیری بعدی: "+jalali(selected.follow_up_at).label));
    if(canManageTarget){
    const edit=make("button","ghost history-edit-button","ویرایش گزارش");
    edit.type="button";
    const editPanel=make("section","history-edit-panel hidden");
    const editText=addField(editPanel,"شرح گزارش","history_edit_report","textarea");
    editText.value=selected.report_text||"";
    const editStatus=addField(editPanel,"وضعیت پیگیری","history_edit_status","select",true,[
      {value:"active",label:"مشتری فعال"},
      {value:"near_purchase",label:"نزدیک به خرید • پیگیری خیلی جدی"},
      {value:"negotiation",label:"در حال مذاکره • پیگیری نامشخص"},
      {value:"unsuccessful",label:"عدم همکاری"}
    ]);
    editStatus.value=selected.cooperation_status||"negotiation";
    let editGrade=null;
    if("cafe_grade_snapshot" in selected){
      editGrade=addField(editPanel,"سطح کافه","history_edit_grade","select",false,["A+","A","B+","B","C"].map(x=>({value:x,label:x})));
      editGrade.value=selected.cafe_grade_snapshot||"";
    }
    const editNote=addField(editPanel,"یادداشت وضعیت / زمان پیگیری بعدی","history_edit_note","textarea");
    editNote.value=selected.cooperation_status_note||"";
    const previewEdit=make("button","ghost","پیش‌نمایش ویرایش");
    previewEdit.type="button";
    const editPreview=make("pre","history-edit-preview hidden","");
    const confirmEdit=make("button","primary","تأیید نهایی و ذخیره ویرایش");
    confirmEdit.type="button";confirmEdit.disabled=true;
    const editMessage=make("p","message","");
    previewEdit.addEventListener("click",()=>{
      editPreview.textContent="گزارش قبلی:\n"+(selected.report_text||"—")+"\n\nگزارش جدید:\n"+editText.value+"\n\nوضعیت جدید: "+editStatus.value+"\nسطح کافه: "+(editGrade?.value||"بدون تغییر") +"\nیادداشت: "+editNote.value+"\n\nفقط همین گزارش ویرایش می‌شود؛ هیچ رکورد دیگری تغییر نمی‌کند.";
      editPreview.classList.remove("hidden");confirmEdit.disabled=false;
      editMessage.textContent="پیش‌نمایش آماده است. برای ذخیره باید دکمه تأیید نهایی را بزنی.";
    });
    confirmEdit.addEventListener("click",async()=>{
      if(confirmEdit.disabled||!editText.value.trim())return;
      confirmEdit.disabled=true;previewEdit.disabled=true;
      editMessage.textContent="در حال ذخیره با نشست کاربر و سیاست RLS…";
      const {data,error}=await supabase.from("visit_reports").update({
        report_text:editText.value.trim(),
        cooperation_status:editStatus.value,
        cooperation_status_note:editNote.value.trim()||null,
        ...(editGrade ? {cafe_grade_snapshot:editGrade.value||null} : {}),
        updated_at:new Date().toISOString(),
        updated_by:state.session?.user?.id
      }).eq("id",selected.id).eq("organization_id",orgId).select("id").single();
      if(error||!data){
        editMessage.textContent="ذخیره انجام نشد: "+(error?.message||"گزارش قابل‌ویرایش پیدا نشد.");
        confirmEdit.disabled=false;previewEdit.disabled=false;return;
      }
      selected.report_text=editText.value.trim();selected.cooperation_status=editStatus.value;selected.cooperation_status_note=editNote.value.trim()||null;
      if(editGrade) selected.cafe_grade_snapshot=editGrade.value||null;
      reportBody.textContent=selected.report_text;
      editMessage.textContent="ویرایش با موفقیت ذخیره شد.";
      edit.classList.add("hidden");
      editPanel.classList.add("hidden");
      showMessage("ویرایش گزارش با RLS ذخیره شد.");
    });
    edit.addEventListener("click",()=>{editPanel.classList.toggle("hidden");edit.scrollIntoView({behavior:"smooth",block:"center"});});
    editPanel.append(previewEdit,editPreview,confirmEdit,editMessage);
    editPanel.prepend(editText,editStatus,...(editGrade?[editGrade]:[]),editNote);
    reportCard.append(edit,editPanel);
    }else{
      reportCard.append(make("p","muted","ویرایش گزارش نهایی فقط برای مدیر سازمان مجاز است."));
    }
    historyBody.append(reportCard);
    const olderNewer=make("section","history-timeline");
    olderNewer.append(make("h6","","سوابق دیگر همین کافه"));
    const timeline=reports.filter(r=>r.id!==selected.id).sort((a,b)=>String(b.visit_date||b.created_at||"").localeCompare(String(a.visit_date||a.created_at||"")));
    if(!timeline.length) olderNewer.append(make("p","empty-state","گزارش دیگری برای این کافه ثبت نشده است."));
    timeline.forEach(r=>{
      const item=make("article","history-timeline-item");
      item.append(make("b","",jalali(r.visit_date||r.finalized_at||r.created_at).label),make("small","",territoryNameFor(r)),make("p","",r.report_text||"بدون شرح"));
      olderNewer.append(item);
    });
    historyBody.append(olderNewer);
  };
  showHistoryHome();
  void listLocalCrmDrafts(orgId).then(drafts=>{
    localDailyDraftByDate.clear();
    drafts.forEach(draft=>{
      const date=draft.payload?.visit_date;
      if(date&&jalali(String(date).slice(0,10)+"T12:00:00+03:30").year==="۱۴۰۵")localDailyDraftByDate.set(String(date).slice(0,10),draft);
    });
    if(history.open)showHistoryMonths();
  }).catch(error=>console.warn("TAJ CRM local daily draft archive read failed",error));
  section.append(historyLaunch,history);

  // Section 2 — area name and always-empty user-entered boundaries.
  const areaPanel = make("section", "crm-area-panel");
  areaPanel.append(make("h4", "", "۲. محدوده ویزیت جدید"));
  let today = "در حال دریافت تاریخ رسمی تهران…";
  let todayIso = "";
  let serverTodayIso = "";
  let serverTodayLabel = "";
  let restoredVisitDateIso = null;
  let visitDateReady = false;
  let dailyFormStatusReady = false;
  let dailyFormLockedToday = false;
  let dailyFormStatusError = "";
  let dailyFormHeader = null;
  const dateLine = make("div", "crm-live-meta");
  const dateValue = make("span", "", "تاریخ گزارش: " + today);
  dateLine.append(dateValue);
  dateLine.append(make("span", "", "منطقه زمانی: تهران • فقط خواندنی"));
  areaPanel.append(dateLine);
  api({action:"server_time",module_key:"taj.crm"}).then(async clock => {
    if (!clock?.server_now) throw new Error("SERVER_TIME_UNAVAILABLE");
    const databaseInstant = new Date(clock.server_now);
    serverTodayLabel = new Intl.DateTimeFormat("fa-IR-u-ca-persian", { timeZone:"Asia/Tehran", year:"numeric", month:"2-digit", day:"2-digit" }).format(databaseInstant);
    serverTodayIso = new Intl.DateTimeFormat("en-CA", { timeZone:"Asia/Tehran", year:"numeric", month:"2-digit", day:"2-digit" }).format(databaseInstant);
    if(!restoredVisitDateIso){today=serverTodayLabel;todayIso=serverTodayIso;}
    visitDateReady = true;
    dateValue.textContent = "تاریخ گزارش: " + today;
    if(restoredVisitDateIso && restoredVisitDateIso !== serverTodayIso) {
      throw new Error("پیش‌نویس بازیابی‌شده متعلق به تاریخ دیگری است؛ برای جلوگیری از ثبت روی روز اشتباه، فقط تاریخچه قابل بازبینی است.");
    }
    const userId = state.session?.user?.id;
    if(!userId) throw new Error("نشست کاربر برای بررسی فرم روزانه معتبر نیست.");
    const dailyStatus = await api({
      action:"read",
      module_key:"taj.crm",
      table:"operation_events",
      filters:{entity_table:"taj_crm_daily_forms",event_type:"taj_crm_daily_form_finalized",organization_id:orgId},
      limit:500
    });
    dailyFormHeader = (dailyStatus.rows || []).find(event => event.payload?.report_date === serverTodayIso) || null;
    dailyFormLockedToday = Boolean(dailyFormHeader);
    dailyFormStatusReady = true;
    newReportLaunch.disabled = dailyFormLockedToday;
    if(dailyFormLockedToday) {
      const count = Number(dailyFormHeader.payload?.row_count || 0);
      dailyFormNotice.hidden = false;
      dailyFormNotice.textContent = "فرم روزانه امروز با " + count + " ردیف نهایی شده است؛ فقط بازبینی از تاریخچه مجاز است.";
      formMessage.textContent = dailyFormNotice.textContent;
    } else {
      dailyFormNotice.hidden = true;
    }
  }).catch(error => {
    dailyFormStatusReady = false;
    dailyFormStatusError = error?.message || "وضعیت فرم روزانه از سرور تأیید نشد.";
    newReportLaunch.disabled = true;
    dailyFormNotice.hidden = false;
    dailyFormNotice.textContent = "وضعیت فرم روزانه تأیید نشد؛ برای جلوگیری از ثبت تکراری، فرم جدید قفل است. " + dailyFormStatusError;
    dateValue.classList.add("workflow-read-warning");
    console.error("TAJ CRM daily form status unavailable:", error);
  });
  const areaName = addField(areaPanel, "نام محدوده / محله", "crm_area_name", "text", true);
  areaName.placeholder = "نام محله را تایپ کن؛ پیشنهادها با هر حرف فیلتر می‌شوند";
  const areaSuggestions = make("div", "crm-suggestions");
  areaPanel.append(areaSuggestions);
  const boundaryGrid = make("div", "crm-boundary-grid");
  const north = addField(boundaryGrid, "مرز شمالی", "north_boundary");
  const south = addField(boundaryGrid, "مرز جنوبی", "south_boundary");
  const east = addField(boundaryGrid, "مرز شرقی", "east_boundary");
  const west = addField(boundaryGrid, "مرز غربی", "west_boundary");
  for (const field of [north,south,east,west]) field.value = "";
  areaPanel.append(boundaryGrid);
  const areaHint = make("small", "muted", "چهار مرز عمداً خالی‌اند و فقط با ورود دستی تو تکمیل می‌شوند؛ انتخاب محله هیچ مرزی را پر نمی‌کند.");
  areaPanel.append(areaHint);
  areaName.addEventListener("input", () => {
    const q = areaName.value.trim().replace(/[يى]/g,"ی").replace(/ك/g,"ک");
    areaSuggestions.replaceChildren();
    if (!q) return;
    const matches = neighborhoods.filter(n => (n.canonical_name || "").includes(q) || (n.normalized_name || "").includes(q))
      .slice(0, 12);
    for (const n of matches) {
      const b = make("button", "crm-suggestion", n.canonical_name + " • منطقه " + (n.municipality_district ?? "نامشخص") + " • " + (n.validation_status || "وضعیت نامشخص"));
      b.type = "button";
      b.addEventListener("click", () => { areaName.value = n.canonical_name; areaSuggestions.replaceChildren(); });
      areaSuggestions.append(b);
    }
    if (!matches.length) areaSuggestions.append(make("small", "muted", "در داده‌های بارگذاری‌شده نتیجه‌ای نیست؛ می‌توانی نام محدوده را دستی وارد کنی."));
  });
  
  const newReportPanel=make("section","crm-new-report-panel");
  const newReportLaunch=make("button","primary crm-new-report-launch","＋ ثبت گزارش ویزیت • فرم دو‌بخشی");
  newReportLaunch.type="button";
  newReportLaunch.disabled=true;
  const dailyFormNotice=make("p","workflow-read-warning crm-daily-form-status","");
  dailyFormNotice.hidden=true;
  const reportDialog=make("section","crm-new-report-window");reportDialog.hidden=true;reportDialog.setAttribute("role","dialog");reportDialog.setAttribute("aria-modal","true");
  const reportDialogHead=make("header","crm-new-report-window-head");reportDialogHead.append(make("h3","","ثبت گزارش جدید"));
  const activeCrmReportKey="alfa-dragon-taj-crm-active-report-v1";
  const clearActiveCrmReport=()=>{try{localStorage.removeItem(activeCrmReportKey);}catch(_){}};
  const markActiveCrmReport=()=>{try{localStorage.setItem(activeCrmReportKey,JSON.stringify({userId:state.session?.user?.id||null,moduleKey:"taj.crm",draftId:draftId||null,openedAt:Date.now()}));}catch(_){}};
  const reportClose=make("button","crm-new-report-window-close","×");reportClose.type="button";reportClose.setAttribute("aria-label","بستن فرم گزارش");reportClose.addEventListener("click",()=>{void saveDraftSnapshot({silent:true});reportDialog.hidden=true;clearActiveCrmReport();});
  reportDialogHead.append(reportClose);
  const reportDialogBody=make("div","crm-new-report-window-body");
  const draftList=make("section","crm-saved-drafts");
  const draftStatus=make("p","crm-draft-status","تغییرات فرم به‌صورت خودکار ذخیره می‌شوند.");
  const saveDraftButton=make("button","ghost crm-save-draft-button","ذخیره پیش‌نویس");saveDraftButton.type="button";
  const exportReportButton=make("button","ghost crm-export-report-button","خروجی PDF گزارش‌های ویزیت");exportReportButton.type="button";exportReportButton.disabled=!orgId;
  const exportReportMessage=make("small","data-meta","");
  const dialogFooter=make("footer","crm-report-dialog-footer");
  dialogFooter.append(draftStatus,exportReportButton,exportReportMessage);
  reportDialog.append(reportDialogHead,reportDialogBody,dialogFooter);
  reportDialogBody.append(draftList);
  reportDialog.addEventListener("click",event=>{if(event.target===reportDialog){void saveDraftSnapshot({silent:true});reportDialog.hidden=true;clearActiveCrmReport();}});
  newReportLaunch.addEventListener("click",async()=>{
    if(!dailyFormStatusReady){showMessage(dailyFormStatusError || "وضعیت فرم روزانه هنوز از سرور تأیید نشده است.");return;}
    if(dailyFormLockedToday){showMessage("فرم روزانه امروز نهایی شده است؛ از تاریخچه بازبینی کن.");return;}
    if(!reportDialog.hidden)return;
    markActiveCrmReport();
    if(draftId||rowStates.some(row=>rowHasData(row))||areaName.value.trim()){
      await saveDraftSnapshot({silent:true});
      resetCurrentDraftForm();
    }
    await renderDraftList();
    reportDialog.hidden=false;reportDialog.scrollTop=0;
    markActiveCrmReport();
  });
  newReportPanel.append(newReportLaunch,dailyFormNotice,reportDialog);
  reportDialogBody.append(areaPanel);

  // Section 3 — twenty independent profile + visit-report rows.
  const listPanel = make("section", "crm-rows-panel");
  listPanel.append(make("h4", "", "فرم گزارش ویزیت — ۲۰ ردیف"));
  listPanel.append(make("p", "muted", "هر ردیف اطلاعات مشتری و گزارش همان ویزیت را نگه می‌دارد. می‌توانی گزارش را مستقل ثبت کنی، به پرونده موجود وصل کنی یا برای مشتری واقعاً جدید پرونده خودکار بسازی."));
  const form = document.createElement("form");
  form.className = "crm-form crm-twenty-form";
  const rowStates = [];
  const statusOptions = [
    ["active","در حال همکاری"],["negotiation","در حال مذاکره"],["near_purchase","نزدیک به خرید"],
    ["temporarily_paused","توقف موقت"],["unsuccessful","همکاری ناموفق"]
  ];
  const latestReport = cafeId => allReports.filter(r => r.cafe_id === cafeId && r.status === "final")
    .sort((a,b) => String(b.visit_date || b.finalized_at || b.created_at || "").localeCompare(String(a.visit_date || a.finalized_at || a.created_at || "")))[0];
  const primaryContact = cafeId => contacts.find(c => c.cafe_id === cafeId && c.is_primary) || contacts.find(c => c.cafe_id === cafeId);
  const normalizePhone = value => String(value||"").replace(/[۰-۹]/g,d=>String("۰۱۲۳۴۵۶۷۸۹".indexOf(d))).replace(/[٠-٩]/g,d=>String("٠١٢٣٤٥٦٧٨٩".indexOf(d))).replace(/\D/g,"").replace(/^0098/,"0").replace(/^98/,"0");
  for (let i=0;i<20;i++) {
    const card = make("section", "crm-row-card");
    const rowToggle = make("button", "crm-row-heading", "ردیف " + String(i+1).padStart(2,"0") + "  ▾");
    rowToggle.type = "button";
    const firstRow = i === 0;
    rowToggle.setAttribute("aria-expanded", String(firstRow));
    rowToggle.textContent = "ردیف " + String(i+1).padStart(2,"0") + (firstRow ? "  ▴" : "  ▾");
    const rowBody = make("div", "crm-row-body" + (firstRow ? "" : " hidden"));
    const profileAction=make("button","ghost crm-row-profile-action","انتخاب / ثبت پروفایل");
    profileAction.type="button";
    profileAction.addEventListener("click",()=>{
      pendingProfileRow=row;
      if(!profileChooserDialog.open)profileChooserDialog.showModal();
    });
    const rowHeader=make("div","crm-row-header");
    rowHeader.style.display="flex";rowHeader.style.alignItems="center";rowHeader.style.gap="8px";
    rowToggle.style.flex="1 1 auto";profileAction.style.flex="0 0 auto";
    rowHeader.append(rowToggle,profileAction);
    rowToggle.addEventListener("click", () => {
      const shouldOpen = rowBody.classList.contains("hidden");
      rowStates.forEach(other => {
        other.body.classList.add("hidden");
        other.toggle.setAttribute("aria-expanded", "false");
        other.toggle.textContent = "ردیف " + String(other.index+1).padStart(2,"0") + "  ▾";
      });
      if (shouldOpen) {
        rowBody.classList.remove("hidden");
        rowToggle.setAttribute("aria-expanded", "true");
        rowToggle.textContent = "ردیف " + String(i+1).padStart(2,"0") + "  ▴";
      }
      scheduleDraftAutosave();
    });
    card.append(rowHeader, rowBody);
    const name = addField(rowBody, "نام کافه", "cafe_name_" + i, "text", false);
    name.placeholder = "نام مشتری را وارد کن";
    const suggestions = make("div", "crm-suggestions");
    rowBody.append(suggestions);
    const profile = make("div", "crm-profile-preview");
    const profileTitle = make("b", "", "پروفایل مشتری");
    const profileMeta = make("p", "muted", "هنوز مشتری انتخاب نشده است.");
    const address = addField(profile, "آدرس", "address_" + i);
    const phone = addField(profile, "شماره موبایل", "phone_" + i, "tel");
    const consumption = addField(profile, "مصرف ماهانه (کیلوگرم)", "consumption_" + i, "number");
    const supplier = addField(profile, "تأمین‌کننده فعلی", "supplier_" + i);
    const needs = addField(profile, "لاین / نیاز مصرفی", "needs_" + i, "textarea");
    const contactName = addField(profile, "نام مدیر", "manager_" + i);
    const contactPhone = addField(profile, "شماره ثابت / تماس دوم", "manager_phone_" + i, "tel");
    const keyInsight = make("p", "crm-key-insight", "نکته کلیدی از سوابق: —");
    profile.prepend(profileTitle, profileMeta);
    profile.append(keyInsight);
    rowBody.append(profile);
    const linkProfileWrap = make("label", "crm-profile-link-toggle");
    const linkProfile = document.createElement("input");
    linkProfile.type = "checkbox";
    linkProfile.checked = false;
    const linkProfileText = make("span", "", "اتصال به پرونده موجود / ساخت خودکار پرونده فقط برای مشتری جدید");
    linkProfileWrap.append(linkProfile, linkProfileText);
    rowBody.append(linkProfileWrap);
    const reportBox = make("div", "crm-report-entry");
    reportBox.append(make("b", "", "ثبت گزارش ویزیت"));
    const report = addField(reportBox, "خلاصه مذاکره و نتیجه ویزیت", "report_" + i, "textarea");
    report.rows = 4;
    const conversionProbability = addField(reportBox, "احتمال تبدیل مشتری", "conversion_probability_" + i, "select", false, [
      {value:"near_purchase",label:"نزدیک به خرید"},
      {value:"low_interest",label:"تمایل کم"},
      {value:"unknown",label:"نامشخص"}
    ]);
    const cafeGrade = addField(reportBox,"سطح کافه","cafe_grade_"+i,"select",false,["A+","A","B+","B","C"].map(x=>({value:x,label:x})));
    const gradeNotice=make("small","muted","سطح انتخاب‌شده همراه همین گزارش ذخیره می‌شود و به‌تنهایی پروفایل مشتری را تغییر نمی‌دهد.");
    cafeGrade.parentElement.append(gradeNotice);
    linkProfileWrap.hidden = true;
    const cooperation = addField(reportBox, "نوع احراز کافه / وضعیت پیگیری", "cooperation_" + i, "select", false, [
      {value:"active",label:"مشتری فعال"},
      {value:"near_purchase",label:"نزدیک به خرید • پیگیری خیلی جدی"},
      {value:"negotiation",label:"در حال مذاکره • پیگیری نامشخص"},
      {value:"unsuccessful",label:"عدم همکاری"}
    ]);
    const noCooperationDelay = addField(reportBox,"فاصله پیگیری بعدی در صورت عدم همکاری","no_cooperation_delay_"+i,"select",false,[
      {value:"30",label:"۱ ماه • ۳۰ روز"},{value:"90",label:"۳ ماه • ۹۰ روز"},{value:"180",label:"۶ ماه • ۱۸۰ روز"}
    ]);
    noCooperationDelay.classList.add("crm-no-cooperation-delay","hidden");
    noCooperationDelay.disabled = true;
    cooperation.addEventListener("change",()=>{
      const inactive=cooperation.value==="unsuccessful";
      noCooperationDelay.disabled=!inactive;
      noCooperationDelay.classList.toggle("hidden",!inactive);
      if(inactive&&!noCooperationDelay.value) noCooperationDelay.value="30";
      if(inactive&&!followupDate.value){
        followupDate.value=tehranDateAfterDays(Number(noCooperationDelay.value||30));
      }
      syncFollowupDetailsVisibility();
    });
    noCooperationDelay.addEventListener("change",()=>{
      if(cooperation.value!=="unsuccessful")return;
      followupDate.value=tehranDateAfterDays(Number(noCooperationDelay.value||30));
      syncFollowupDetailsVisibility();
    });
    const followupDate = addField(reportBox, "تاریخ مراجعه بعدی — تقویم شمسی تهران", "followup_" + i, "date");
    const registerFollowupButton = make("button","ghost crm-register-followup","افزودن موعد به مأموریت‌ها");
    registerFollowupButton.type = "button";
    const followupDetails = addField(reportBox, "اقدام بعدی / جزئیات پیگیری", "followup_details_" + i, "textarea");
    reportBox.append(registerFollowupButton);
    for (const field of [consumption,supplier,cafeGrade,cooperation,noCooperationDelay,followupDetails]) {
      if (field?.parentElement) field.parentElement.hidden = true;
    }
    const syncFollowupDetailsVisibility = () => {
      if (followupDetails.parentElement) followupDetails.parentElement.hidden = !followupDate.value;
    };
    syncFollowupDetailsVisibility();
    rowBody.append(reportBox);
    const addNextButton=make("button","crm-add-row-button","＋ افزودن ردیف بعدی");
    addNextButton.type="button";
    addNextButton.hidden=true;
    card.append(addNextButton);
    const row = { index:i, card, toggle:rowToggle, body:rowBody, name, suggestions, profile, profileMeta, linkProfile, address, phone, consumption, supplier, needs, contactName, contactPhone, keyInsight, report, conversionProbability, cafeGrade, cooperation, noCooperationDelay, followupDate, followupDetails, registerFollowupButton, followupRegistered:false, addNextButton, cafe:null, temporaryId:null, contact:null, knownWithoutProfile:false, operationId:null, finalized:false };
    addNextButton.addEventListener("click",()=>{
      const next=rowStates[i+1];
      if(!next)return;
      rowStates.forEach(other=>{other.body.classList.add("hidden");other.toggle.setAttribute("aria-expanded","false");other.toggle.textContent="ردیف "+String(other.index+1).padStart(2,"0")+"  ▾";});
      next.body.classList.remove("hidden");next.toggle.setAttribute("aria-expanded","true");next.toggle.textContent="ردیف "+String(next.index+1).padStart(2,"0")+"  ▴";
      next.name.focus();
      scheduleDraftAutosave();
    });
    registerFollowupButton.addEventListener("click",()=>{
      try {
        if(!followupDate.value)throw new Error("ابتدا تاریخ شمسی مراجعه بعدی را انتخاب کن.");
        const iso=parseJalaliDateInput(followupDate,"date");
        if(iso<todayIso)throw new Error("تاریخ مراجعه بعدی نمی‌تواند قبل از امروز تهران باشد.");
        row.followupRegistered=true;
        syncFollowupDetailsVisibility();
        registerFollowupButton.textContent="موعد برای ثبت مأموریت آماده شد";
        scheduleDraftAutosave();
      } catch(error) {
        formMessage.textContent=error.message||"تاریخ مراجعه بعدی معتبر نیست.";
      }
    });
    const clearFollowupRegistration=()=>{
      row.followupRegistered=false;
      syncFollowupDetailsVisibility();
      registerFollowupButton.textContent="افزودن موعد به مأموریت‌ها";
      scheduleDraftAutosave();
    };
    followupDate.addEventListener("input",clearFollowupRegistration);
    followupDate.addEventListener("change",clearFollowupRegistration);
    rowStates.push(row);
    const setNew = ({preserveIdentity=false}={}) => {
      row.cafe = null; row.contact = null; row.knownWithoutProfile = false; row.identityNeedsDecision=false; linkProfile.disabled = false; linkProfile.checked = true;
      if (!row.temporaryId) row.temporaryId = crypto.randomUUID();
      row.profileMeta.textContent = "کافه جدید • شناسه موقت پیش‌نویس: " + row.temporaryId + " • شناسه دائمی هنگام ثبت نهایی به‌صورت خودکار ساخته می‌شود.";
      for (const f of [address,phone,consumption,supplier,needs,contactName,contactPhone]) {
        f.readOnly = false;
        if(!preserveIdentity)f.value = "";
      }
      keyInsight.textContent = "کافه جدید؛ پس از ثبت نهایی پروفایل مستقل با شناسه جدید ساخته و گزارش به آن متصل می‌شود.";
      scheduleDraftAutosave();
    };
    row.setNew=setNew;
    const selectExistingCafe = c => {
      row.knownWithoutProfile = false; row.identityNeedsDecision=false; linkProfile.disabled = false;
      row.cafe = c;
      row.contact = primaryContact(c.id);
      linkProfile.checked = true;
      row.temporaryId = null;
      name.value = c.name || "";
      suggestions.replaceChildren();
      profileMeta.textContent = "شناسه مشتری: " + (c.cafe_code || "کد نمایشی ثبت نشده") + " • UUID: " + c.id;
      rowToggle.textContent = "ردیف " + String(i+1).padStart(2,"0") + " • " + (c.name || "مشتری انتخاب‌شده") + "  ▾";
      address.value = c.address || "";
      const storedContacts=contacts.filter(item=>item.cafe_id===c.id);
      const storedNumbers=[...new Set([c.phone,...storedContacts.map(item=>item.phone)].filter(Boolean))];
      phone.value = storedNumbers[0] || "";
      contactPhone.value = storedNumbers.find(number=>number!==phone.value) || "";
      consumption.value = c.monthly_consumption_kg ?? ""; supplier.value = c.current_supplier || "";
      needs.value = c.needs_summary || "";
      contactName.value = row.contact?.full_name || "";
      for (const f of [address,phone,consumption,supplier,needs,contactName,contactPhone]) f.readOnly = true;
      const last = latestReport(c.id);
      keyInsight.textContent = "نکته کلیدی از آخرین گزارش نهایی: " + (last?.needs_snapshot || last?.report_text || c.notes || "در سوابق موجود نکته‌ای ثبت نشده است.");
      scheduleDraftAutosave();
    };
    row.selectExistingCafe=selectExistingCafe;
    const markKnownWithoutProfile = message => {
      row.knownWithoutProfile = true; row.identityNeedsDecision=true; row.cafe = null; row.contact = null;
      linkProfile.checked = false; linkProfile.disabled = true;
      row.profileMeta.textContent = message;
      suggestions.append(make("small","muted",message));
    };
    const matchExistingHistory = predicate => {
      const history = allReports.filter(report => predicate(report) && report.status !== "deleted");
      const ids = [...new Set(history.map(report => report.cafe_id).filter(Boolean))];
      if(ids.length===1){
        const matched = cafes.find(cafe => cafe.id===ids[0]);
        if(matched){selectExistingCafe(matched);return true;}
        markKnownWithoutProfile("سابقه قبلی برای این مشتری پیدا شد، اما پرونده فعلی در فهرست قابل‌دسترسی نیست؛ برای جلوگیری از ساخت مشتری تکراری، پرونده جدید ساخته نمی‌شود.");
        return true;
      }
      if(ids.length>1){
        markKnownWithoutProfile("چند پرونده در سوابق با این مشخصات پیدا شد؛ برای جلوگیری از اتصال اشتباه، مشتری جدید ساخته نمی‌شود. ابتدا پرونده درست را از نتایج انتخاب کن.");
        return true;
      }
      if(history.length){
        markKnownWithoutProfile("سابقه گزارش قبلی برای این مشتری پیدا شد، اما هنوز به پروفایل وصل نیست؛ گزارش جدید مستقل ذخیره می‌شود تا مشتری تکراری ساخته نشود.");
        return true;
      }
      return false;
    };
    let identityMatchTimer=null;
    name.addEventListener("input", () => {
      row.cafe = null; row.contact = null; row.temporaryId = null; row.knownWithoutProfile = false; row.identityNeedsDecision=false; linkProfile.disabled = false; linkProfile.checked = false;
      if(identityMatchTimer)clearTimeout(identityMatchTimer);
      if(pendingIdentityMatchRow===row){pendingIdentityMatchRow=null;pendingIdentityCandidates=[];if(identityMatchDialog.open)identityMatchDialog.close();}
      const q = name.value.trim();
      const normalizedQuery=normalizeCustomerSearch(q);
      suggestions.replaceChildren();
      rowToggle.textContent = "ردیف " + String(i+1).padStart(2,"0") + " • " + (q || "مشتری جدید") + "  ▾";
      if (!normalizedQuery) { row.profileMeta.textContent = "هنوز مشتری انتخاب نشده است."; rowToggle.textContent = "ردیف " + String(i+1).padStart(2,"0") + "  ▾"; return; }
      const cafeMatches=cafes.filter(c=>cafeNameMatches(q,c.name)||normalizeCustomerSearch(c.cafe_code||"").includes(normalizedQuery));
      const historicalIds=[...new Set(allReports.filter(report=>report.status!=="deleted"&&cafeNameMatches(q,report.cafe_name_snapshot)).map(report=>report.cafe_id).filter(Boolean))];
      const historicalProfiles=historicalIds.map(id=>cafes.find(cafe=>cafe.id===id)).filter(Boolean);
      const inaccessibleHistoricalIds=historicalIds.filter(id=>!cafes.some(cafe=>cafe.id===id));
      const candidates=[...new Map([...cafeMatches,...historicalProfiles].map(cafe=>[cafe.id,cafe])).values()];
      if(inaccessibleHistoricalIds.length){
        markKnownWithoutProfile("گزارش قبلی به شناسه مشتری موجود "+inaccessibleHistoricalIds.join("، ")+" متصل است، اما پروفایل آن در داده‌های مجاز فعلی قابل‌خواندن نیست. برای جلوگیری از ساخت شناسه تکراری، ثبت این ردیف تا بازیابی همان پروفایل متوقف شد.");
      }else if(candidates.length){
        linkProfile.checked=false;linkProfile.disabled=true;row.identityNeedsDecision=true;
        row.profileMeta.textContent="پروفایل مشابه پیدا شد؛ تأیید هویت برای اتصال گزارش الزامی است.";
        suggestions.append(make("small","muted","در حال نمایش اطلاعات هویتی پروفایل‌های مشابه…"));
        const queryAtOpen=q;
        identityMatchTimer=setTimeout(()=>{
          if(name.value.trim()!==queryAtOpen||!row.identityNeedsDecision)return;
          showIdentityMatch(row,candidates);
        },650);
      }else{
        setNew({preserveIdentity:true});
        suggestions.append(make("small","muted","پروفایل مشابهی پیدا نشد؛ پس از تکمیل گزارش، شناسه و پروفایل جدید به‌صورت خودکار ساخته می‌شود."));
      }
    });
    phone.addEventListener("change", () => {
      if(row.cafe || !phone.value.trim())return;
      const phoneKey=normalizePhone(phone.value);
      if(!phoneKey)return;
      const matches=cafes.filter(cafe=>normalizePhone(cafe.phone)===phoneKey);
      if(matches.length===1){selectExistingCafe(matches[0]);return;}
      if(matches.length>1){
        row.knownWithoutProfile=true;linkProfile.checked=false;linkProfile.disabled=true;
        row.profileMeta.textContent="چند پروفایل با این شماره پیدا شد؛ برای جلوگیری از ساخت شناسه تکراری، ابتدا پرونده درست را انتخاب کن.";
        suggestions.replaceChildren();
        for(const cafe of matches){const button=make("button","crm-suggestion",cafe.name+" • "+(cafe.cafe_code||cafe.id));button.type="button";button.addEventListener("click",()=>selectExistingCafe(cafe));suggestions.append(button);}
        suggestions.append(make("small","muted","چند پروفایل با این شماره پیدا شد؛ یکی را انتخاب کن."));
        return;
      }
      if(allReports.some(report=>normalizePhone(report.phone_snapshot)===phoneKey&&report.status!=="deleted")){
        suggestions.replaceChildren();
        matchExistingHistory(report=>normalizePhone(report.phone_snapshot)===phoneKey);
      }
    });
    rowBody.append(make("div", "crm-row-footnote", "اگر مشتری در پروفایل‌ها یا سوابق قبلی پیدا شود، گزارش به همان مشتری متصل می‌شود و شناسه تکراری ساخته نمی‌شود؛ فقط برای مشتری واقعاً جدید پروفایل خودکار ساخته می‌شود. در صورت نیاز می‌توانی گزینه اتصال/ساخت را خاموش کنی."));
    form.append(card);
  }
  const revealNextVisitRow=()=>{
    const nextIndex=rowStates.findIndex(row=>row.card.hidden);
    if(nextIndex<0){
      const last=rowStates[19]?.addNextButton;
      if(last){last.disabled=true;last.textContent="حداکثر ۲۰ ردیف";}
      return;
    }
    const next=rowStates[nextIndex];
    next.card.hidden=false;
    rowStates.forEach(row=>{
      row.body.classList.add("hidden");
      row.toggle.setAttribute("aria-expanded","false");
      row.toggle.textContent="ردیف "+String(row.index+1).padStart(2,"0")+"  ▾";
      row.addNextButton?.remove();
    });
    next.body.classList.remove("hidden");
    next.toggle.setAttribute("aria-expanded","true");
    next.toggle.textContent="ردیف "+String(next.index+1).padStart(2,"0")+"  ▴";
    const rowAdd=make("button","crm-add-row-button",nextIndex===19?"۲۰/۲۰":"＋");
    rowAdd.type="button";
    rowAdd.disabled=nextIndex===19;
    rowAdd.setAttribute("aria-label",nextIndex===19?"حداکثر ۲۰ ردیف":"افزودن ردیف بعدی");
    rowAdd.title=nextIndex===19?"حداکثر ۲۰ ردیف":"افزودن ردیف بعدی";
    rowAdd.addEventListener("click",revealNextVisitRow);
    next.card.append(rowAdd);
    next.addNextButton=rowAdd;
    next.name.focus();
  };
  rowStates.forEach((row,index)=>{
    row.card.hidden=index>0;
    if(index===0){
      const rowAdd=make("button","crm-add-row-button","＋");
      rowAdd.type="button";
      rowAdd.setAttribute("aria-label","افزودن ردیف بعدی");
      rowAdd.title="افزودن ردیف بعدی";
      rowAdd.addEventListener("click",revealNextVisitRow);
      row.card.append(rowAdd);
      row.addNextButton=rowAdd;
    }
  });
  const previewButton = make("button", "ghost", "پیش‌نمایش گزارش‌های تکمیل‌شده");
  previewButton.type = "submit";
  const formMessage = make("p", "message", "");
  const preview = make("section", "crm-review hidden");
  const previewText = make("pre", "", "");
  const confirm = make("button", "primary", "تأیید نهایی و ثبت گزارش‌ها");
  confirm.type = "button";
  confirm.disabled = true;
  preview.append(make("h4", "", "پیش‌نمایش نهایی"), previewText,confirm);
  form.append(previewButton, formMessage, preview);
  dialogFooter.append(saveDraftButton);
  let pendingRows = [];
  let draftId=null;
  let draftCreatedAt=null;
  let restoringDraft=false;
  let autosaveTimer=null;
  const rowHasData=row=>[row.name,row.address,row.phone,row.needs,row.contactName,row.contactPhone,row.report,row.conversionProbability,row.followupDate].some(field=>String(field?.value||"").trim()!=="");
  const rowDraftValue=row=>({
    name:row.name.value,address:row.address.value,phone:row.phone.value,consumption:row.consumption.value,
    supplier:row.supplier.value,needs:row.needs.value,contactName:row.contactName.value,contactPhone:row.contactPhone.value,
    report:row.report.value,conversionProbability:row.conversionProbability.value,followupDate:row.followupDate.value,followupDetails:row.followupDetails.value,followupRegistered:row.followupRegistered,
    cafeId:row.cafe?.id||null,linkProfile:row.linkProfile.checked,knownWithoutProfile:row.knownWithoutProfile,identityNeedsDecision:row.identityNeedsDecision,
    temporaryId:row.temporaryId,operationId:row.operationId,finalized:row.finalized
  });
  const rowCount=()=>rowStates.filter(row=>rowHasData(row)&&!row.finalized).length;
  const updateAddRowButtons=()=>{
    rowStates.forEach((row,index)=>{
      row.addNextButton.hidden=index===rowStates.length-1||!rowHasData(row)||row.finalized;
    });
  };
  const draftTitle=payload=>payload.area||payload.rows.find(row=>row.name)?.name||"گزارش جدید بدون نام مشتری";
  const renderDraftList=async()=>{
    draftList.replaceChildren();
    try{
      const drafts=(await listLocalCrmDrafts(orgId)).filter(item=>item.kind!=="customer-profile"&&item.kind!=="workspace");
      if(!drafts.length){draftList.append(make("p","empty-state","پیش‌نویس ذخیره‌شده‌ای وجود ندارد. هر گزارش نیمه‌کاره اینجا باقی می‌ماند."));return;}
      draftList.append(make("h5","","پیش‌نویس‌های ذخیره‌شده • "+drafts.length));
      drafts.forEach(item=>{
        const card=make("article","crm-saved-draft-card");
        const open=make("button","crm-resume-draft","ادامه پیش‌نویس: "+(item.title||"گزارش جدید"));
        open.type="button";
        open.addEventListener("click",()=>restoreDraft(item));
        const meta=make("small","",formatPersianDate(item.updated_at||item.created_at,false)+" • "+(item.pending_rows??0)+" ردیف ناتمام");
        card.append(open,meta);
        draftList.append(card);
      });
    }catch(error){
      draftList.append(make("p","workflow-read-warning","خواندن پیش‌نویس‌های محلی ناموفق بود: "+(error.message||"خطای ذخیره‌سازی")));
    }
  };
  const saveDraftSnapshot=async({silent=false}={})=>{
    if(restoringDraft)return false;
    const payload={
      area:areaName.value.trim(),
      boundaries:{north:north.value,south:south.value,east:east.value,west:west.value},
      visit_date:todayIso||null,visit_date_label:today,
      rows:rowStates.map(rowDraftValue),
      open_row:rowStates.findIndex(row=>!row.body.classList.contains("hidden")),
      preview_visible:!preview.classList.contains("hidden")
    };
    const hasContent=Boolean(payload.area||Object.values(payload.boundaries).some(value=>String(value||"").trim())||payload.rows.some(row=>Object.values(row).some(value=>value!==null&&value!==false&&value!==""&&value!==undefined)));
    if(!hasContent){if(!silent)draftStatus.textContent="برای ذخیره، ابتدا محدوده یا بخشی از اطلاعات گزارش را وارد کن.";return false;}
    const now=new Date().toISOString();
    draftId=draftId||crypto.randomUUID();
    const record={id:draftId,organization_id:orgId||null,user_id:state.session?.user?.id||null,title:draftTitle(payload),created_at:draftCreatedAt||now,updated_at:now,pending_rows:payload.rows.filter(row=>row.name||row.report||row.phone||row.address||row.needs).filter(row=>!row.finalized).length,payload};
    try{
      await saveLocalCrmDraft(record);
      draftCreatedAt=record.created_at;
      if(!reportDialog.hidden)markActiveCrmReport();
      if(!silent)draftStatus.textContent="پیش‌نویس ذخیره شد؛ با خروج موقت یا بستن برنامه باقی می‌ماند.";
      else draftStatus.textContent="ذخیره خودکار پیش‌نویس انجام شد.";
      await renderDraftList();
      return true;
    }catch(error){
      try{
        const key="alfa-dragon-crm-drafts-fallback";
        const existing=JSON.parse(localStorage.getItem(key)||"[]").filter(item=>item.id!==record.id);
        localStorage.setItem(key,JSON.stringify([...existing,record]));
        if(!silent)draftStatus.textContent="پیش‌نویس در حافظه محلی جایگزین ذخیره شد.";
        return true;
      }catch(_){
        draftStatus.textContent="ذخیره پیش‌نویس ناموفق بود؛ فضای ذخیره‌سازی دستگاه را بررسی کن.";
        console.error("TAJ CRM local draft save failed",error);
        return false;
      }
    }
  };
  exportReportButton.addEventListener("click",()=>generateSectionPdf(module,"visit_reports",orgId,exportReportButton,exportReportMessage));
  const resetCurrentDraftForm=()=>{
    restoringDraft=true;
    draftId=null;draftCreatedAt=null;pendingRows=[];restoredVisitDateIso=null;
    if(serverTodayIso){todayIso=serverTodayIso;today=serverTodayLabel;dateValue.textContent="تاریخ گزارش: "+today;}
    areaName.value="";areaSuggestions.replaceChildren();
    for(const field of [north,south,east,west])field.value="";
    rowStates.forEach((row,index)=>{
      row.cafe=null;row.contact=null;row.temporaryId=null;row.knownWithoutProfile=false;row.identityNeedsDecision=false;row.operationId=null;row.finalized=false;
      row.name.value="";row.address.value="";row.phone.value="";row.consumption.value="";row.supplier.value="";row.needs.value="";
      row.contactName.value="";row.contactPhone.value="";row.report.value="";row.conversionProbability.value="";row.cafeGrade.value="";row.cooperation.value="";
      row.noCooperationDelay.value="";row.noCooperationDelay.disabled=true;row.noCooperationDelay.classList.add("hidden");
      row.followupDate.value="";row.followupRegistered=false;row.registerFollowupButton.textContent="افزودن موعد به مأموریت‌ها";row.followupDetails.value="";if(row.followupDetails.parentElement)row.followupDetails.parentElement.hidden=true;row.linkProfile.checked=false;row.linkProfile.disabled=false;
      for(const field of [row.address,row.phone,row.consumption,row.supplier,row.needs,row.contactName,row.contactPhone])field.readOnly=false;
      row.profileMeta.textContent="هنوز مشتری انتخاب نشده است.";row.keyInsight.textContent="نکته کلیدی از سوابق: —";row.suggestions.replaceChildren();
      row.body.classList.toggle("hidden",index!==0);row.toggle.setAttribute("aria-expanded",String(index===0));row.toggle.textContent="ردیف "+String(index+1).padStart(2,"0")+(index===0?"  ▴":"  ▾");
    });
    preview.classList.add("hidden");previewText.textContent="";confirm.disabled=true;formMessage.textContent="";
    draftStatus.textContent="گزارش جدید آماده است؛ ذخیره خودکار فعال است.";
    updateAddRowButtons();
    restoringDraft=false;
  };
  const restoreDraft=async item=>{
    const payload=item?.payload||{};
    restoringDraft=true;
    resetCurrentDraftForm();
    restoringDraft=true;
    draftId=item.id;draftCreatedAt=item.created_at||item.updated_at||null;
    if(payload.visit_date){restoredVisitDateIso=payload.visit_date;todayIso=payload.visit_date;today=payload.visit_date_label||today;dateValue.textContent="تاریخ گزارش: "+today;}
    areaName.value=payload.area||"";
    north.value=payload.boundaries?.north||"";south.value=payload.boundaries?.south||"";
    east.value=payload.boundaries?.east||"";west.value=payload.boundaries?.west||"";
    (payload.rows||[]).forEach((saved,index)=>{
      const row=rowStates[index];if(!row)return;
      row.name.value=saved.name||"";
      if(saved.cafeId){
        const cafe=cafes.find(entry=>entry.id===saved.cafeId);
        if(cafe)row.selectExistingCafe(cafe);
      }else if(row.name.value){
        row.name.dispatchEvent(new Event("input",{bubbles:true}));
      }
      row.address.value=saved.address||row.address.value;
      row.phone.value=saved.phone||row.phone.value;
      row.consumption.value=saved.consumption||row.consumption.value;
      row.supplier.value=saved.supplier||row.supplier.value;
      row.needs.value=saved.needs||row.needs.value;
      row.contactName.value=saved.contactName||row.contactName.value;
      row.contactPhone.value=saved.contactPhone||row.contactPhone.value;
      row.report.value=saved.report||"";
      row.conversionProbability.value=saved.conversionProbability||"";
      row.followupDate.value=saved.followupDate||"";
      row.followupDetails.value=saved.followupDetails||"";
      if(row.followupDetails.parentElement)row.followupDetails.parentElement.hidden=!row.followupDate.value;
      row.followupRegistered=Boolean(saved.followupRegistered);
      row.registerFollowupButton.textContent=row.followupRegistered?"موعد برای ثبت مأموریت آماده شد":"افزودن موعد به مأموریت‌ها";
      row.linkProfile.checked=Boolean(saved.linkProfile);
      row.knownWithoutProfile=Boolean(saved.knownWithoutProfile);
      row.identityNeedsDecision=false;
      row.temporaryId=saved.temporaryId||null;
      row.operationId=saved.operationId||null;
      row.finalized=Boolean(saved.finalized);
    });
    const activeIndex=Number.isInteger(payload.open_row)&&payload.open_row>=0?payload.open_row:Math.max(0,rowStates.findIndex(row=>rowHasData(row)));
    rowStates.forEach((row,index)=>{
      const open=index===activeIndex;
      row.body.classList.toggle("hidden",!open);row.toggle.setAttribute("aria-expanded",String(open));
      row.toggle.textContent="ردیف "+String(index+1).padStart(2,"0")+(open?"  ▴":"  ▾");
    });
    if(payload.preview_visible&&rowStates.some(row=>rowHasData(row)))form.requestSubmit();
    updateAddRowButtons();
    restoringDraft=false;
    reportDialog.hidden=false;reportDialog.scrollTop=0;
    draftStatus.textContent="پیش‌نویس قبلی بازیابی شد؛ ادامه بده.";
  };
  const scheduleDraftAutosave=()=>{
    if(restoringDraft)return;
    updateAddRowButtons();
    if(!reportDialog.hidden)markActiveCrmReport();
    if(!preview.classList.contains("hidden")){
      preview.classList.add("hidden");
      confirm.disabled=true;
      formMessage.textContent="اطلاعات گزارش تغییر کرد؛ برای تأیید نهایی، پیش‌نمایش را دوباره بساز.";
    }
    if(autosaveTimer)clearTimeout(autosaveTimer);
    autosaveTimer=setTimeout(()=>{void saveDraftSnapshot({silent:true});},350);
  };
  form.addEventListener("input",scheduleDraftAutosave);
  form.addEventListener("change",scheduleDraftAutosave);
  areaPanel.addEventListener("input",scheduleDraftAutosave);
  areaPanel.addEventListener("change",scheduleDraftAutosave);
  document.addEventListener("visibilitychange",()=>{if(document.visibilityState==="hidden"&&form.isConnected)void saveDraftSnapshot({silent:true});});
  window.addEventListener("pagehide",()=>{if(form.isConnected)void saveDraftSnapshot({silent:true});});
  saveDraftButton.addEventListener("click",()=>{void saveDraftSnapshot({silent:false});});
  let activeReportRestore=null;
  try{activeReportRestore=JSON.parse(localStorage.getItem(activeCrmReportKey)||"null");}catch(_){}
  if(activeReportRestore?.moduleKey==="taj.crm"&&activeReportRestore.userId===state.session?.user?.id&&Date.now()-Number(activeReportRestore.openedAt||0)<30*86400000){
    reportDialog.hidden=false;
    void (async()=>{
      await renderDraftList();
      const savedDrafts=await listLocalCrmDrafts(orgId);
      const activeDraft=activeReportRestore.draftId?savedDrafts.find(item=>item.id===activeReportRestore.draftId):null;
      const latest=activeDraft||savedDrafts.find(item=>item.kind!=="workspace"&&item.kind!=="customer-profile");
      if(latest)await restoreDraft(latest);
    })();
  }else void renderDraftList();
  form.addEventListener("submit", event => {
    event.preventDefault();
    if(!dailyFormStatusReady || dailyFormLockedToday){formMessage.textContent=dailyFormStatusError || "فرم روزانه امروز نهایی شده است؛ فقط تاریخچه قابل بازبینی است.";return;}
    const area = areaName.value.trim();
    if (!visitDateReady) { formMessage.textContent = "تا دریافت تاریخ رسمی سرور تهران، ثبت گزارش مجاز نیست."; return; }
    if (!area) { formMessage.textContent = "ابتدا نام محدوده را وارد یا از پیشنهادها انتخاب کن."; areaName.focus(); return; }
    const active = rowStates.filter(r => !r.finalized && (r.name.value.trim() || r.report.value.trim()));
    if (!active.length) { formMessage.textContent = "حداقل یک ردیف شامل نام مشتری و گزارش ویزیت لازم است."; return; }
    const unresolvedIdentity = active.filter(r=>r.identityNeedsDecision||r.knownWithoutProfile||(!r.cafe&&!r.linkProfile.checked));
    if(unresolvedIdentity.length){formMessage.textContent="هویت کافه در ردیف‌های "+unresolvedIdentity.map(r=>r.index+1).join("، ")+" هنوز تأیید نشده است؛ تأیید پروفایل موجود یا عدم تأیید و ساخت پروفایل مستقل را انتخاب کن.";return;}
    const incomplete = active.filter(r => !r.name.value.trim() || !r.report.value.trim() || !r.conversionProbability.value);
    if (incomplete.length) { formMessage.textContent = "ردیف‌های " + incomplete.map(r=>r.index+1).join("، ") + " ناقص‌اند؛ نام، خلاصه مذاکره و احتمال تبدیل را تکمیل کن."; return; }
    const unregisteredFollowups = active.filter(r => r.followupDate.value && !r.followupRegistered);
    if (unregisteredFollowups.length) { formMessage.textContent = "برای ردیف‌های " + unregisteredFollowups.map(r=>r.index+1).join("، ") + " تاریخ مراجعه را با دکمه «افزودن موعد به مأموریت‌ها» تأیید کن."; return; }
    const invalidFollowups = active.filter(r => r.followupDate.value && !parseJalaliDateInput(r.followupDate,"date"));
    if (invalidFollowups.length) { formMessage.textContent = "تاریخ مراجعه بعدی در ردیف‌های " + invalidFollowups.map(r=>r.index+1).join("، ") + " معتبر نیست؛ از تقویم شمسی انتخاب کن."; return; }
    const pastFollowups = active.filter(r => r.followupDate.value && parseJalaliDateInput(r.followupDate,"date") < todayIso);
    if (pastFollowups.length) { formMessage.textContent = "تاریخ مراجعه بعدی در ردیف‌های " + pastFollowups.map(r=>r.index+1).join("، ") + " نمی‌تواند قبل از تاریخ امروز تهران باشد."; return; }
    pendingRows = active.map(r => ({
      row:r,
      cafe_id:r.linkProfile.checked ? (r.cafe?.id || null) : null,
      create_profile:r.linkProfile.checked && !r.cafe && !r.knownWithoutProfile,
      cafe:{
        name:r.name.value.trim(), address:r.address.value.trim(), phone:r.phone.value.trim(),
        monthly_consumption_kg:r.consumption.value.trim(), current_supplier:r.supplier.value.trim(),
        needs_summary:r.needs.value.trim(), neighborhood:area, city:"تهران"
      },
      contact:(r.contactName.value.trim() || r.contactPhone.value.trim()) ? {
        full_name:r.contactName.value.trim(), phone:r.contactPhone.value.trim(),
        role_title:"مدیر / مخاطب", contact_role:"manager", is_decision_maker:false
      } : null,
      contact_id:r.linkProfile.checked && r.cafe ? r.contact?.id || null : null,
      visit:{
        visit_type:r.cafe ? "existing" : "new",
        report_text:r.report.value.trim(),
        conversion_probability:r.conversionProbability.value,
        follow_up_at:r.followupDate.value && r.followupRegistered ? new Date(parseJalaliDateInput(r.followupDate,"date")+"T10:00:00+03:30").toISOString() : null
      },
      followup:r.followupDate.value && r.followupRegistered ? {
        due_at:new Date(parseJalaliDateInput(r.followupDate,"date")+"T10:00:00+03:30").toISOString(),
        title:"پیگیری " + r.name.value.trim(),
        details:r.followupDetails.value.trim()
      } : null
    }));
    const boundaryText = "شمال: " + north.value + " | جنوب: " + south.value + " | شرق: " + east.value + " | غرب: " + west.value;
    previewText.textContent = "سازمان: " + (org?.name || orgId) + "\nمحدوده: " + area + "\n" + boundaryText +
      "\nتاریخ: " + today + "\nتعداد گزارش‌های آماده ثبت: " + pendingRows.length + "\n\n" +
      pendingRows.map((p,i)=>(i+1)+". "+p.cafe.name+" • "+(p.cafe_id ? "متصل به پرونده موجود — "+p.cafe_id : p.create_profile ? "ساخت پرونده جدید" : "گزارش مستقل بدون پرونده مشتری")+"\nاحتمال تبدیل: "+({near_purchase:"نزدیک به خرید",low_interest:"تمایل کم",unknown:"نامشخص"}[p.visit.conversion_probability]||"—")+"\n"+p.visit.report_text+(p.followup?"\nمراجعه بعدی: "+jalali(p.followup.due_at).label+"\nتوضیحات مراجعه بعدی: "+(p.followup.details||"—"):"")).join("\n\n");
    preview.classList.remove("hidden");
    void saveDraftSnapshot({silent:true});
    confirm.disabled = !orgId || !historySchemaReady || !readiness.ready || !visitDateReady;
    formMessage.textContent = !orgId
      ? "پیش‌نمایش آماده است؛ ثبت نهایی تا دریافت سازمان مجاز قفل می‌ماند."
      : !readiness.ready
        ? "پیش‌نمایش آماده است؛ ثبت نهایی تا بازگشت همه منابع ضروری قفل می‌ماند."
        : historySchemaReady
          ? "این پیش‌نمایش فقط در همین فرم است؛ هنوز هیچ رکوردی ثبت نشده است."
          : "پیش‌نمایش آماده است؛ ثبت نهایی تا تکمیل ساختار ذخیره‌سازی و بازخوانی ستون‌های جدید از دیتابیس غیرفعال است.";
  });
  confirm.addEventListener("click", async () => {
    if (!pendingRows.length || confirm.disabled || !visitDateReady || !dailyFormStatusReady || dailyFormLockedToday) return;
    confirm.disabled = true; previewButton.disabled = true;
    const formId = draftId || crypto.randomUUID();
    draftId = formId;
    draftCreatedAt = draftCreatedAt || new Date().toISOString();
    const territoryId = territories.find(t => t.name === areaName.value.trim() && t.organization_id === orgId)?.id || null;
    const batchRows = pendingRows.map(p => {
      const operationId = p.row.operationId || (p.row.operationId = crypto.randomUUID());
      return {
        operation_id: operationId,
        cafe_id: p.cafe_id,
        create_profile: p.create_profile,
        cafe: p.cafe,
        contact_id: p.contact_id,
        contact: p.contact,
        visit: p.visit,
        followup: p.followup,
        events: [{
          stage_key:"confirm",
          event_type:"crm_visit_committed",
          result_status:"succeeded",
          payload:{source:"crm_three_section_workspace",row:p.row.index+1,form_id:formId}
        }]
      };
    });
    await saveDraftSnapshot({silent:true});
    formMessage.textContent = "پیش‌نمایش تأیید شد؛ ثبت حداکثر ۲۰ ردیف در یک تراکنش اتمیک آغاز شد.";
    try {
      const result = await api({
        action:"crm_daily_form_commit",
        module_key:"taj.crm",
        confirm_final_write:true,
        organization_id:orgId,
        form_id:formId,
        report_date:serverTodayIso,
        territory_id:territoryId,
        territory:{
          name:areaName.value.trim(),
          north_boundary:north.value.trim(),
          south_boundary:south.value.trim(),
          east_boundary:east.value.trim(),
          west_boundary:west.value.trim()
        },
        rows:batchRows
      });
      const savedData = result.data || {};
      const savedRows = Array.isArray(savedData.rows) ? savedData.rows : [];
      if (!result.saved || !savedData.saved || Number(savedData.row_count) !== batchRows.length || savedRows.length !== batchRows.length) {
        throw new Error("تأیید نهایی فرم روزانه از سرور کامل برنگشت.");
      }
      const verified = await Promise.all(savedRows.map(async (savedRow, index) => {
        if (!savedRow.visit_report_id) throw new Error("شناسه گزارش ردیف " + (index+1) + " دریافت نشد.");
        const p = pendingRows[index];
        const requests = [
          api({action:"read",module_key:"taj.crm",table:"visit_reports",filters:{id:savedRow.visit_report_id},limit:1})
        ];
        if (savedRow.cafe_id) requests.push(api({action:"read",module_key:"taj.crm",table:"cafes",filters:{id:savedRow.cafe_id},limit:1}));
        if (p.followup) requests.push(api({action:"read",module_key:"taj.crm",table:"customer_followups",filters:{visit_report_id:savedRow.visit_report_id},limit:5}));
        const results = await Promise.all(requests);
        const reportRow = results[0].rows?.[0];
        if (!reportRow || reportRow.cafe_id !== (savedRow.cafe_id || null) || String(reportRow.visit_date || "").slice(0,10) !== todayIso) {
          throw new Error("بازخوانی گزارش ردیف " + (index+1) + " تأیید نشد.");
        }
        if (savedRow.cafe_id && !results[1].rows?.length) throw new Error("بازخوانی پرونده مشتری ردیف " + (index+1) + " تأیید نشد.");
        if (p.followup) {
          const followups = results[savedRow.cafe_id ? 2 : 1].rows || [];
          if (!followups.length || followups.some(f => f.visit_report_id !== savedRow.visit_report_id || f.cafe_id !== (savedRow.cafe_id || null))) {
            throw new Error("بازخوانی پیگیری ردیف " + (index+1) + " تأیید نشد.");
          }
        }
        return true;
      }));
      if (verified.length !== batchRows.length) throw new Error("تطبیق نهایی همه ردیف‌ها کامل نشد.");
      pendingRows.forEach(p => { p.row.finalized = true; });
      formMessage.textContent = savedRows.length + " ردیف در یک تراکنش ثبت و همه شناسه‌ها دوباره از Supabase خوانده شدند.";
      if(draftId){await deleteLocalCrmDraft(draftId).catch(()=>{});draftId=null;draftCreatedAt=null;await renderDraftList();}
      pendingRows = [];
      clearActiveCrmReport();
      workspaceRestoreSuppressedFor=module.module_key;
      await openModule(module);
      showMessage("CRM: فرم روزانه به‌صورت اتمیک نهایی و همه ردیف‌ها بازخوانی شدند.");
    } catch (error) {
      await saveDraftSnapshot({silent:true});
      const dailyLocked = String(error?.message || error).includes("DAILY_FORM_ALREADY_FINAL");
      formMessage.textContent = dailyLocked
        ? "برای امروز قبلاً فرم نهایی ثبت شده است؛ فرم جدید مجاز نیست. گزارش نهایی را از تاریخچه بازبینی کن."
        : "ثبت یکپارچه انجام نشد یا بازخوانی کامل نبود: " + (error?.message || error) + ". پیش‌نویس و شناسه فرم حفظ شد؛ تکرار امن با همان شناسه انجام می‌شود.";
      confirm.disabled = dailyLocked;
      previewButton.disabled = dailyLocked;
      showMessage(dailyLocked ? "فرم روزانه امروز قبلاً نهایی شده است." : "ثبت فرم روزانه تأیید نشد؛ پیش‌نویس حفظ شد.");
    } finally {
      if (!formMessage.textContent.includes("قبلاً فرم نهایی")) {
        confirm.disabled = false;
        previewButton.disabled = false;
      }
    }
  });
  reportDialogBody.append(listPanel);
  section.append(newReportPanel);
  const rowSummary = make("p","crm-row-summary","۲۰ ردیف آماده‌اند؛ برای مشاهده جزئیات هر ردیف، دکمه همان ردیف را باز کن. در هر لحظه فقط یک ردیف باز می‌ماند.");
  listPanel.append(rowSummary,form);
  content.append(section);
}


function createProductsWorkspace(content, module, results, readiness={ready:true,failures:[]}) {
  const productResult = results.find(item => item.table === "products")?.result;
  const priceResult = results.find(item => item.table === "product_price_versions")?.result;
  const products = Array.isArray(productResult?.rows) ? productResult.rows : [];
  const organizations = results.find(item => item.table === "organizations")?.result?.rows || [];
  const orgIds = [...new Set([...organizations.map(row => row.id),...products.map(row=>row.organization_id)].filter(Boolean))];
  const orgId = orgIds.length===1?orgIds[0]:null;
  const section = make("section", "operational-workspace");
  section.dataset.entryTable="products";
  section.append(make("h3", "", "مدیریت محصولات — ثبت محصول جدید"));
  section.append(make("p", "message", "فرم فقط پیش‌نویس محلی می‌سازد. تا پیش‌نمایش و فشردن دکمه تأیید نهایی، هیچ داده‌ای در پایگاه ثبت نمی‌شود."));
  if (!orgId) section.append(make("p","workflow-read-warning",orgIds.length>1?"چند سازمان مجاز دیده می‌شود؛ انتخاب سازمان باید پیش از ثبت مشخص شود.":"سازمان مجاز از نشست و داده‌های قابل مشاهده پیدا نشد؛ فرم در حالت پیش‌نویس می‌ماند و ثبت نهایی قفل است."));
  const form = make("form", "operational-form");
  const fields = {};
  const addField = (key, label, type="text", options=null, required=false) => {
    const wrap = make("label", "form-field");
    wrap.append(make("span", "", label));
    let input;
    if (options) {
      input = make("select", "");
      input.append(new Option("انتخاب…", ""));
      options.forEach(([value,text]) => input.append(new Option(text,value)));
    } else {
      input = make(type === "textarea" ? "textarea" : "input", "");
      if (type !== "textarea") input.type = type;
    }
    input.name = key;
    input.required = required;
    if (type === "number") { input.step = "any"; input.min = "0"; }
    wrap.append(input);
    form.append(wrap);
    fields[key] = input;
  };
  addField("name","نام محصول","text",null,true);
  addField("group_code","گروه محصول",null,[["coffee","قهوه"],["powder","پودر"],["tea","چای"]],true);
  addField("product_type","نوع محصول",null,[["single_origin","تک‌خاستگاه"],["blend","ترکیبی"],["powder","پودر"],["tea","چای"]],true);
  addField("sku","کد محصول");
  addField("species","گونه",null,[["","بدون تعیین"],["arabica","عربیکا"],["robusta","روبوستا"]]);
  addField("origin_name","نام خاستگاه");
  addField("origin_country","کشور مبدأ");
  addField("arabica_percent","درصد عربیکا","number");
  addField("robusta_percent","درصد روبوستا","number");
  addField("grade","درجه",null,[["","بدون تعیین"],["A","A"],["B","B"],["AB","AB"]]);
  addField("default_unit","واحد پیش‌فرض",null,[["kg","کیلوگرم"]],true);
  fields.default_unit.value="kg";
  addField("description","توضیحات","textarea");
  const message = make("p","message","");
  const preview = make("pre","operational-preview hidden","");
  const previewButton = make("button","ghost","پیش‌نمایش محصول");
  previewButton.type = "submit";
  const confirmButton = make("button","primary","تأیید نهایی و ثبت محصول");
  confirmButton.type = "button";
  confirmButton.disabled = true;
  form.append(previewButton,message,preview,confirmButton);
  let pending = null;
  form.addEventListener("submit",event=>{
    event.preventDefault();
    const name=fields.name.value.trim(), group=fields.group_code.value, type=fields.product_type.value;
    if (!name || !group || !type) { message.textContent="نام، گروه و نوع محصول الزامی است."; return; }
    if ((group==="coffee" && !["single_origin","blend"].includes(type)) || (group==="powder" && type!=="powder") || (group==="tea" && type!=="tea")) {
      message.textContent="ترکیب گروه و نوع محصول معتبر نیست."; return;
    }
    const a=fields.arabica_percent.value===""?null:Number(fields.arabica_percent.value);
    const r=fields.robusta_percent.value===""?null:Number(fields.robusta_percent.value);
    if ((a===null)!==(r===null) || (a!==null && (a+r!==100 || a<0 || r<0))) {
      message.textContent="برای ترکیب قهوه، هر دو درصد باید وارد شوند و مجموع آن‌ها دقیقاً ۱۰۰ باشد."; return;
    }
    if (type==="blend" && a===null) { message.textContent="برای محصول ترکیبی، درصد عربیکا و روبوستا الزامی است."; return; }
    pending={
      ...(orgId?{organization_id:orgId}:{}),name,group_code:group,product_type:type,
      sku:fields.sku.value.trim()||null,species:fields.species.value||null,
      origin_name:fields.origin_name.value.trim()||null,origin_country:fields.origin_country.value.trim()||null,
      arabica_percent:a,robusta_percent:r,grade:fields.grade.value||null,
      default_unit:fields.default_unit.value,description:fields.description.value.trim()||null,
      is_active:true
    };
    preview.textContent=Object.entries(pending).filter(([k,v])=>v!==null && v!=="").map(([k,v])=>k+": "+v).join("\n");
    preview.classList.remove("hidden");
    confirmButton.disabled=!(orgId&&!productResult?.error);
    message.textContent=confirmButton.disabled
      ? "پیش‌نمایش آماده است؛ ثبت تا دسترسی سازمان و جدول محصولات قفل است."
      : "پیش‌نمایش آماده است. هنوز هیچ تغییری در Supabase انجام نشده است.";
  });
  confirmButton.addEventListener("click",async()=>{
    if(!pending || confirmButton.disabled) return;
    confirmButton.disabled=true; previewButton.disabled=true;
    message.textContent="در حال ثبت با نشست احراز هویت‌شده و RLS…";
    try{
      const saved=await api({action:"write",module_key:module.module_key,table:"products",operation:"insert",record:pending,confirm_final_write:true});
      const id=saved.data?.id;
      if(!id) throw new Error("شناسه محصول از API دریافت نشد.");
      const check=await api({action:"read",module_key:module.module_key,table:"products",filters:{id},limit:1});
      if(!check.rows?.length) throw new Error("بازخوانی محصول ثبت‌شده تأیید نشد.");
      message.textContent="محصول ثبت و با همان شناسه از Supabase بازخوانی شد.";
      showMessage("محصول جدید ثبت و صحت آن بازخوانی شد.");
      workspaceRestoreSuppressedFor=module.module_key;
      await openModule(module);
    }catch(error){
      message.textContent="ثبت انجام نشد یا بازخوانی قابل تأیید نیست: "+error.message;
      confirmButton.disabled=false; previewButton.disabled=false;
    }
  });
  section.append(form);
  content.append(section);

  const priceRows=Array.isArray(priceResult?.rows)?priceResult.rows:[];
  const priceSection=make("section","operational-workspace");
  priceSection.dataset.entryTable="product_price_versions";
  priceSection.append(make("h3","","ثبت یا به‌روزرسانی نسخه قیمت محصول"));
  priceSection.append(make("p","message","هر تغییر قیمت به‌صورت نسخه جدید ثبت می‌شود؛ نسخه جاری قبلی به‌طور اتمیک بسته می‌شود و تاریخچه حذف یا بازنویسی نمی‌شود."));
  if(!products.length){
    priceSection.append(make("p","empty-state","برای ثبت قیمت ابتدا یک محصول ایجاد کن."));
  }else{
    const pf=make("form","operational-form"), pfv={};
    const pfield=(key,label,type="text",opts=null,required=false)=>{
      const w=make("label","form-field");w.append(make("span","",label));let el;
      if(opts){el=make("select","");el.append(new Option("انتخاب…",""));opts.forEach(([v,l])=>el.append(new Option(l,v)));}
      else if(type==="date"||type==="datetime-local"){el=createJalaliDateInput(type,type==="date"?tehranDateValue():new Date().toISOString());}
      else{el=make("input","");el.type=type;}
      el.name=key;el.required=required;if(key==="unit")el.value="kg";if(type==="number"){el.min="0";el.step="any";}
      w.append(el);pf.append(w);pfv[key]=el;
    };
    pfield("product_id","محصول","text",products.map(x=>[x.id,x.name]),true);
    pfield("price_label","عنوان قیمت","text",null,true);
    pfield("unit","مبنای قیمت","text",[["kg","کیلوگرم"]],true);
    pfield("currency","ارز","text",[["TOMAN","تومان"],["IRR","ریال"],["USD","دلار"],["EUR","یورو"]],true);
    pfield("price","قیمت","number",null,true);
    pfield("effective_from","شروع اعتبار","date",null,true);
    pfield("notes","توضیحات","text");
    const pm=make("p","message",""), pp=make("pre","operational-preview hidden","");
    const pr=make("button","ghost","پیش‌نمایش قیمت");pr.type="submit";
    const pc=make("button","primary","تأیید نهایی و ثبت قیمت");pc.type="button";pc.disabled=true;
    pf.append(pr,pm,pp,pc);let pricePending=null;
    pf.addEventListener("submit",e=>{
      e.preventDefault();
      const record={organization_id:orgId,product_id:pfv.product_id.value,price_label:pfv.price_label.value.trim(),unit:pfv.unit.value,currency:pfv.currency.value,price:Number(pfv.price.value),effective_from:parseJalaliDateInput(pfv.effective_from,"date"),is_current:true,notes:pfv.notes.value.trim()||null};
      if(!record.product_id||!record.price_label||!record.unit||!record.currency||!pfv.price.value||!record.effective_from||!Number.isFinite(record.price)||record.price<=0){pm.textContent="همه فیلدهای الزامی را با مقدار معتبر و قیمت مثبت تکمیل کن.";return;}
      const previous=priceRows.filter(x=>x.product_id===record.product_id&&x.price_label===record.price_label&&x.unit===record.unit&&(x.currency||"")===record.currency&&x.is_current);
      pricePending=record;
      const previousText=previous.length?previous.map(x=>"نسخه جاری قبلی: "+x.price+" "+(x.currency||"")+" • شروع اعتبار "+formatPersianDate(x.effective_from,false)).join("\n"):"نسخه جاری قبلی برای این ترکیب پیدا نشد.";
      pp.textContent=previousText+"\n\nنسخه جدید پیشنهادی:\n"+JSON.stringify({...record,effective_from:formatPersianDate(record.effective_from,false)},null,2)+"\n\nبا تأیید نهایی، نسخه قبلی بسته و نسخه جدید فعال می‌شود؛ هر دو در تاریخچه باقی می‌مانند.";
      pp.classList.remove("hidden");pc.disabled=!(orgId&&!priceResult?.error&&products.some(x=>x.id===record.product_id));pm.textContent=pc.disabled?"پیش‌نمایش آماده است؛ ثبت قیمت تا دسترسی سازمان، محصول و جدول قیمت قفل است.":"پیش‌نمایش آماده است؛ هنوز هیچ نسخه‌ای ثبت یا بسته نشده است.";
    });
    pc.addEventListener("click",async()=>{
      if(!pricePending)return;pc.disabled=true;pr.disabled=true;pm.textContent="در حال ثبت و بازخوانی قیمت…";
      try{
        const {data:priceId,error:priceError}=await supabase.rpc("alfa_dragon_commit_product_price_version",{
          p_organization_id:orgId,
          p_product_id:pricePending.product_id,
          p_price_label:pricePending.price_label,
          p_unit:pricePending.unit,
          p_currency:pricePending.currency,
          p_price:pricePending.price,
          p_effective_from:pricePending.effective_from,
          p_notes:pricePending.notes,
          p_confirm_final_write:true
        });
        if(priceError)throw priceError;
        const id=typeof priceId==="string"?priceId:priceId?.id;
        if(!id)throw new Error("شناسه نسخه قیمت از عملیات اتمیک برنگشت.");
        const check=await api({action:"read",module_key:module.module_key,table:"product_price_versions",filters:{id},limit:1});
        if(!check.rows?.length||check.rows[0].is_current!==true)throw new Error("بازخوانی نسخه قیمت جاری تأیید نشد.");
        pm.textContent="نسخه جدید ثبت شد، نسخه قبلی بسته شد و رکورد جدید با همان شناسه بازخوانی شد.";workspaceRestoreSuppressedFor=module.module_key;
      await openModule(module);
      }catch(err){pm.textContent="ثبت قیمت ناموفق بود: "+err.message;pc.disabled=false;pr.disabled=false;}
    });
    priceSection.append(pf);
  }
  content.append(priceSection);
}


function tehranParts(value=new Date()){
  const parts=new Intl.DateTimeFormat("en-GB",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit",hour:"2-digit",minute:"2-digit",hourCycle:"h23"}).formatToParts(value);
  return Object.fromEntries(parts.map(p=>[p.type,p.value]));
}
function tehranDateValue(){const p=tehranParts();return p.year+"-"+p.month+"-"+p.day;}
function tehranDateTimeValue(){const p=tehranParts();return p.year+"-"+p.month+"-"+p.day+"T"+p.hour+":"+p.minute;}
function tehranDateTimeFromIso(value){if(!value)return "";const p=tehranParts(new Date(value));return p.year+"-"+p.month+"-"+p.day+"T"+p.hour+":"+p.minute;}
function tehranInputToIso(value){return jalaliDateTimeInputToIso(value);}

const OPERATIONAL_FORMS = {
  products:{title:"ویرایش مشخصات محصول",fields:[
    ["name","نام محصول","text",true],["group_code","گروه محصول","select",true,[["coffee","قهوه"],["powder","پودر"],["tea","چای"]]],["product_type","نوع محصول","select",true,[["single_origin","تک‌خاستگاه"],["blend","ترکیبی"],["powder","پودر"],["tea","چای"]]],["sku","کد محصول","text"],["species","گونه","select",false,[["arabica","عربیکا"],["robusta","روبوستا"]]],["origin_name","خاستگاه","text"],["origin_country","کشور مبدأ","text"],["arabica_percent","درصد عربیکا","number"],["robusta_percent","درصد روبوستا","number"],["grade","درجه","select",false,[["A","A"],["B","B"],["AB","AB"]]],["default_unit","واحد","select",true,[["kg","کیلوگرم"]]],["description","توضیحات","textarea"],["is_active","فعال","checkbox"]
  ]},
  alfa_accounts: {title:"پرونده سازمان",fields:[
    ["account_name","نام سازمان","text",true],["account_type","نوع سازمان","select",true,[["organization","سازمان"],["company","شرکت"],["contractor","پیمانکار"],["individual","شخص"]]],
    ["industry","صنعت","text"],["national_id","شناسه ملی","text"],["website","وب‌سایت","url"],["province","استان","text"],["city","شهر","text"],["address","نشانی","textarea"],["primary_contact_name","نام مخاطب اصلی","text"],["primary_contact_role","سمت مخاطب اصلی","text"],["primary_contact_phone","تلفن مخاطب اصلی","tel"],["primary_contact_email","ایمیل مخاطب اصلی","email"],
    ["contact_status","وضعیت ارتباط","select",true,[["uncontacted","تماس‌نگرفته"],["contacted","تماس‌گرفته"],["qualified","واجد شرایط"],["active","فعال"],["inactive","غیرفعال"]]],
    ["estimated_monthly_consumption_kg","مصرف ماهانه تخمینی (کیلوگرم)","number"],["estimated_monthly_spend","هزینه ماهانه تخمینی","number"],["priority_score","امتیاز اولویت","number"],["source_url","نشانی منبع","url"],["source_notes","یادداشت منبع","textarea"],["next_action_at","زمان اقدام بعدی","datetime-local"],["notes","یادداشت","textarea"]
  ]},
  alfa_opportunities:{title:"فرصت تجاری",fields:[
    ["account_id","سازمان مرتبط","relation",true,"alfa_accounts","account_name"],["title","عنوان فرصت","text",true],["opportunity_type","نوع فرصت","select",true,[["supply_contract","قرارداد تأمین"],["service","خدمات"],["partnership","مشارکت"],["other","سایر"]]],
    ["stage","مرحله","select",true,[["research","تحقیق"],["qualification","ارزیابی"],["proposal","پیشنهاد"],["negotiation","مذاکره"],["won","موفق"],["lost","ناموفق"]]],
    ["estimated_invoice_value","ارزش تخمینی","number"],["currency","واحد پول","select",true,[["TOMAN","تومان"],["IRR","ریال"],["USD","دلار"],["EUR","یورو"]]],["probability_percent","احتمال موفقیت (%)","number",true],
    ["expected_decision_date","تاریخ تصمیم مورد انتظار","date"],["source_url","نشانی منبع","url"],["source_reference","شناسه منبع","text"],["evidence_quality","کیفیت شواهد","select",true,[["unverified","تأییدنشده"],["partial","نسبی"],["verified","تأییدشده"]]],
    ["competitor_or_incumbent","رقیب یا تأمین‌کننده فعلی","text"],["next_step","گام بعدی","textarea"],["next_action_at","زمان اقدام بعدی","datetime-local"],["notes","یادداشت","textarea"]
  ]},
  alfa_followups:{title:"ثبت پیگیری",fields:[
    ["account_id","سازمان","relation",true,"alfa_accounts","account_name"],["opportunity_id","فرصت مرتبط","relation",false,"alfa_opportunities","title"],
    ["contact_name","نام مخاطب","text"],["contact_role","سمت مخاطب","text"],["channel","کانال ارتباط","select",true,[["call","تماس"],["email","ایمیل"],["meeting","جلسه"],["message","پیام"],["other","سایر"]]],
    ["interaction_at","زمان تعامل","datetime-local"],["outcome","نتیجه","textarea"],["objection","مانع یا اعتراض","textarea"],["commitment","تعهد طرف مقابل","textarea"],["next_action","اقدام بعدی","textarea"],["next_action_at","زمان اقدام بعدی","datetime-local"]
  ]},
  alfa_evidence:{title:"ثبت سند و شواهد",fields:[
    ["account_id","سازمان مرتبط","relation",true,"alfa_accounts","account_name"],["opportunity_id","فرصت مرتبط","relation",false,"alfa_opportunities","title"],
    ["evidence_type","نوع مدرک","select",true,[["purchase_record","سابقه خرید"],["public_source","منبع عمومی"],["quotation","استعلام قیمت"],["meeting_note","یادداشت جلسه"],["other","سایر"]]],
    ["title","عنوان مدرک","text",true],["source_url","نشانی منبع","url"],["document_reference","شناسه سند","text"],["evidence_date","تاریخ مدرک","date"],["observed_products","محصولات مشاهده‌شده","textarea"],["observed_supplier","تأمین‌کننده مشاهده‌شده","text"],["observed_quantity","مقدار","number"],["observed_value","ارزش","number"],["currency","واحد پول","text"],["verification_status","وضعیت راستی‌آزمایی","select",true,[["unverified","تأییدنشده"],["partial","نسبی"],["verified","تأییدشده"],["rejected","ردشده"]]],["evidence_summary","خلاصه شواهد","textarea"]
  ]},
  alfa_suppliers:{title:"پرونده تأمین‌کننده",fields:[
    ["supplier_name","نام تأمین‌کننده","text",true],["supplier_type","نوع تأمین‌کننده","select",true,[["manufacturer","تولیدکننده"],["distributor","توزیع‌کننده"],["service_provider","ارائه‌دهنده خدمات"],["other","سایر"]]],
    ["product_categories","دسته‌های محصول (با ویرگول جدا شود)","array",true],["province","استان","text"],["city","شهر","text"],["contact_name","نام مخاطب","text"],["contact_phone","تلفن","tel"],["website","وب‌سایت","url"],["capacity_notes","ظرفیت","textarea"],["verification_status","وضعیت بررسی","select",true,[["unverified","تأییدنشده"],["pending","در انتظار"],["verified","تأییدشده"],["rejected","ردشده"]]],["payment_terms","شرایط پرداخت","textarea"],["delivery_terms","شرایط تحویل","textarea"],["notes","یادداشت","textarea"]
  ]},
  alfa_supplier_quotes:{title:"ثبت استعلام تأمین",fields:[
    ["supplier_id","تأمین‌کننده","relation",true,"alfa_suppliers","supplier_name"],["opportunity_id","فرصت مرتبط","relation",false,"alfa_opportunities","title"],["product_or_service","محصول یا خدمت","text",true],["specification","مشخصات","textarea"],["unit","واحد","select",true,[["kg","کیلوگرم"]]],["unit_price","قیمت واحد","number",true],["currency","واحد پول","text"],["minimum_order_quantity","حداقل سفارش","number"],["lead_time_days","زمان تحویل (روز)","number"],["quote_valid_until","اعتبار تا","date"],["shipping_cost","هزینه حمل","number"],["payment_terms","شرایط پرداخت","textarea"],["source_reference","مرجع استعلام","text"],["quote_status","وضعیت","select",true,[["received","دریافت‌شده"],["reviewing","در بررسی"],["accepted","پذیرفته‌شده"],["rejected","ردشده"],["expired","منقضی"]]],["notes","یادداشت","textarea"]
  ]},
  alfa_requirements:{title:"ثبت نیازمندی",fields:[
    ["opportunity_id","فرصت مرتبط","relation",true,"alfa_opportunities","title"],["product_category","دسته محصول","text",true],["product_specification","مشخصات محصول","textarea"],["estimated_monthly_quantity","مقدار ماهانه","number"],["unit","واحد","select",true,[["kg","کیلوگرم"]]],["estimated_unit_price","قیمت واحد تخمینی","number"],["target_unit_price","قیمت هدف","number"],["delivery_frequency","تناوب تحویل","text"],["packaging_requirements","بسته‌بندی","textarea"],["quality_or_brand_requirements","کیفیت یا برند","textarea"],["certainty","قطعیت","select",true,[["estimated","تخمینی"],["confirmed","تأییدشده"],["unknown","نامشخص"]]],["notes","یادداشت","textarea"]
  ]},
  alfa_proposals:{title:"پیشنهاد تجاری",fields:[
    ["opportunity_id","فرصت مرتبط","relation",true,"alfa_opportunities","title"],["proposal_code","کد پیشنهاد","text"],["proposal_type","نوع پیشنهاد","select",true,[["commercial","تجاری"],["technical","فنی"],["combined","فنی و تجاری"]]],["total_value","ارزش کل","number"],["currency","واحد پول","text"],["gross_margin_percent","حاشیه سود (%)","number"],["validity_until","اعتبار تا","date"],["delivery_terms","شرایط تحویل","textarea"],["payment_terms","شرایط پرداخت","textarea"],["document_ref","مرجع سند","text"],["status","وضعیت","select",true,[["draft","پیش‌نویس"],["review","در بررسی"],["approved","تأییدشده"],["sent","ارسال‌شده"]]],["notes","یادداشت","textarea"]
  ]},
  alfa_contracts:{title:"ثبت قرارداد و تعهدات",fields:[
    ["opportunity_id","فرصت تجاری مبنا","relation",true,"alfa_opportunities","title"],
    ["contract_title","عنوان قرارداد","text",true],["contract_code","شماره/کد قرارداد","text"],
    ["counterparty_reference","شناسه طرف قرارداد","text"],
    ["status","وضعیت قرارداد","select",true,[["draft","پیش‌نویس"],["review","در بررسی"],["approved","تأیید داخلی"],["signed","امضاشده"],["active","فعال"],["completed","تکمیل‌شده"],["terminated","خاتمه‌یافته"]]],
    ["contract_value","ارزش قرارداد","number"],["currency","واحد پول","select",true,[["TOMAN","تومان"],["IRR","ریال"],["USD","دلار"],["EUR","یورو"]]],
    ["signed_at","تاریخ امضا","date"],["starts_at","تاریخ شروع","date"],["ends_at","تاریخ پایان","date"],["renewal_notice_days","مهلت اعلام تمدید (روز)","number"],
    ["delivery_schedule","برنامه تحویل","textarea"],["payment_schedule","برنامه پرداخت","textarea"],["performance_guarantee","مبلغ تضمین عملکرد","number"],["penalty_terms","شرایط جریمه و خسارت","textarea"],["document_ref","مرجع سند قرارداد","text"],["owner_notes","یادداشت مالک قرارداد","textarea"]
  ]},
  growth_finance_entries:{title:"ثبت درآمد یا هزینه",fields:[
    ["entry_date","تاریخ","date",true],["entry_type","نوع تراکنش","select",true,[["income","درآمد"],["expense","هزینه"]]],["category","دسته‌بندی","text",true],["amount","مبلغ","number",true],["currency","واحد پول","select",true,[["TOMAN","تومان"],["IRR","ریال"],["USD","دلار"],["EUR","یورو"]]],["description","شرح","textarea"]
  ]},
  growth_goals:{title:"تعریف هدف",fields:[
    ["title","عنوان هدف","text",true],["area","حوزه هدف","select",true,[["finance","مالی"],["fitness","ورزش"],["health","سلامت"],["learning","یادگیری"],["career","شغلی"],["personal","شخصی"]]],["target_value","مقدار هدف","number"],["current_value","مقدار فعلی","number"],["unit","واحد","text"],["starts_on","تاریخ شروع","date",true],["target_date","تاریخ هدف","date"],["status","وضعیت","select",true,[["active","فعال"],["paused","متوقف"],["completed","تکمیل‌شده"]]],["notes","یادداشت","textarea"]
  ]},
  growth_habits:{title:"تعریف عادت",fields:[
    ["name","نام عادت","text",true],["category","دسته‌بندی","text"],["target_per_week","دفعات در هفته","number",true],["sort_order","ترتیب","number"],["starts_on","شروع","date",true],["ends_on","پایان","date"],["notes","یادداشت","textarea"]
  ]},
  growth_health_logs:{title:"ثبت وضعیت سلامت روزانه",fields:[
    ["log_date","تاریخ","date",true],["energy_score","امتیاز انرژی (۱ تا ۱۰)","number"],["sleep_hours","مدت خواب (ساعت)","number"],["water_ml","آب مصرفی (میلی‌لیتر)","number"],["morning_mobility_done","حرکات صبحگاهی انجام شد","checkbox"],["exercise_done","ورزش انجام شد","checkbox"],["notes","یادداشت","textarea"]
  ]},
  growth_workouts:{title:"ثبت جلسه تمرین",fields:[
    ["workout_date","تاریخ تمرین","date",true],["workout_type","نوع تمرین","text",true],["duration_minutes","مدت (دقیقه)","number"],["intensity","شدت","select",false,[["low","کم"],["moderate","متوسط"],["high","زیاد"]]],["exercises","تمرین‌ها (JSON آرایه‌ای)","json"],["result_text","نتیجه","textarea"],["notes","یادداشت","textarea"]
  ]},
  growth_learning_sessions:{title:"ثبت جلسه یادگیری",fields:[
    ["session_date","تاریخ","date",true],["skill","مهارت","text",true],["topic","موضوع","text"],["duration_minutes","مدت (دقیقه)","number"],["learning_method","روش یادگیری","text"],["outcome","نتیجه","textarea"],["next_step","گام بعدی","textarea"],["notes","یادداشت","textarea"]
  ]},
  growth_days:{title:"ثبت روز برنامه رشد",fields:[
    ["growth_date","تاریخ","date",true],["challenge_day","شماره روز","number"],["title","عنوان روز","text"],["reflection","بازنگری روزانه","textarea"],["daily_progress_percent","درصد پیشرفت","number"],["status","وضعیت","select",true,[["planned","برنامه‌ریزی‌شده"],["in_progress","در حال انجام"],["completed","تکمیل‌شده"]]]
  ]},
  growth_habit_logs:{title:"ثبت انجام عادت",fields:[
    ["habit_id","عادت","relation",true,"growth_habits","name"],["log_date","تاریخ","date",true],["status","وضعیت","select",true,[["done","انجام شد"],["skipped","انجام نشد"],["partial","نیمه‌کاره"]]],["notes","یادداشت","textarea"]
  ]},
  daily_tasks:{title:"افزودن وظیفه روزانه",fields:[
    ["task_date","تاریخ","date",true],["title","عنوان وظیفه","text",true],["description","شرح","textarea"],["category","دسته‌بندی","text"],["sort_order","ترتیب","number"]
  ]},
  alfa_contracts:{title:"ثبت قرارداد",fields:[
    ["opportunity_id","فرصت مرتبط","relation",true,"alfa_opportunities","title"],["contract_code","کد قرارداد","text"],["contract_title","عنوان قرارداد","text",true],["counterparty_reference","شناسه طرف قرارداد","text"],["status","وضعیت","select",true,[["draft","پیش‌نویس"],["review","در بررسی"],["signed","امضاشده"],["active","فعال"],["expired","منقضی"]]],["contract_value","ارزش قرارداد","number"],["currency","واحد پول","text"],["signed_at","تاریخ امضا","date"],["starts_at","شروع","date"],["ends_at","پایان","date"],["renewal_notice_days","مهلت اعلام تمدید (روز)","number"],["delivery_schedule","برنامه تحویل","textarea"],["payment_schedule","برنامه پرداخت","textarea"],["performance_guarantee","ضمانت اجرا","number"],["penalty_terms","شرایط جریمه","textarea"],["document_ref","مرجع سند","text"],["owner_notes","یادداشت","textarea"]
  ]},
  daily_missions:{title:"ایجاد مأموریت روزانه",fields:[
    ["mission_date","تاریخ مأموریت","date",true],["territory_id","محدوده","relation",false,"territories","name"],["territory_name_snapshot","نام محدوده","text"],["north_boundary","مرز شمالی","text"],["south_boundary","مرز جنوبی","text"],["east_boundary","مرز شرقی","text"],["west_boundary","مرز غربی","text"],["route_notes","یادداشت مسیر","textarea"],["status","وضعیت","select",true,[["planned","برنامه‌ریزی‌شده"],["in_progress","در حال اجرا"],["completed","تکمیل‌شده"],["cancelled","لغوشده"]]]
  ]},
  mission_stops:{title:"افزودن توقف به مأموریت",fields:[
    ["mission_id","مأموریت","relation",true,"daily_missions","mission_date"],["stop_number","شماره توقف (۱ تا ۲۰)","number",true],["cafe_id","مشتری","relation",false,"cafes","name"],["stop_type","نوع مشتری","select",true,[["new","جدید"],["existing","قبلی"]]],["status","وضعیت توقف","select",true,[["pending","در انتظار"],["visited","ویزیت شد"],["skipped","رد شد"]]],["notes","یادداشت","textarea"]
  ]},
  customer_followups:{title:"زمان‌بندی پیگیری مشتری",fields:[
    ["cafe_id","مشتری","relation",false,"cafes","name"],["visit_report_id","گزارش ویزیت مرتبط","relation",false,"visit_reports","cafe_name_snapshot"],["due_at","زمان پیگیری","datetime-local",true],["title","عنوان پیگیری","text",true],["details","جزئیات","textarea"],["status","وضعیت","select",true,[["open","باز"],["done","تکمیل‌شده"],["cancelled","لغوشده"]]]
  ]},
  growth_actions:{title:"افزودن اقدام به روز رشد",fields:[
    ["growth_day_id","روز برنامه","relation",true,"growth_days","growth_date"],["title","عنوان اقدام","text",true],["details","جزئیات","textarea"],["sort_order","ترتیب","number"],["scheduled_at","زمان‌بندی","datetime-local"]
  ]},
  invoices:{title:"ایجاد پیش‌نویس فاکتور",fields:[
    ["invoice_number","شماره فاکتور","number",true],["cafe_id","مشتری","relation",false,"cafes","name"],["customer_name_snapshot","نام مشتری","text",true],["manager_name_snapshot","نام مدیر","text"],["phone_snapshot","تلفن","tel"],["issue_date","تاریخ صدور","date",true],["delivery_date","تاریخ تحویل","date",true],["status","وضعیت","select",true,[["draft","پیش‌نویس"]]],["currency","واحد پول","text"],["discount","تخفیف","number"],["tax","مالیات","number"],["notes","یادداشت","textarea"]
  ]},
  operational_missions:{title:"ثبت و مدیریت مأموریت مرکزی",fields:[
    ["title","عنوان مأموریت","text",true],["description","شرح مأموریت","textarea"],
    ["allocated_minutes","مدت تخصیص‌یافته (دقیقه)","number",true],
    ["required_items","موارد موردنیاز","textarea"],["expected_achievements","خروجی مورد انتظار","textarea"],
    ["status","وضعیت اولیه","select",true,[["planned","برنامه‌ریزی‌شده"],["in_progress","در حال اجرا"]]],
    ["planned_start_at","زمان برنامه‌ریزی‌شده شروع","datetime-local"],["started_at","زمان واقعی شروع","datetime-local"],
    ["deadline_at","مهلت پایان","datetime-local",true],["follow_up_at","موعد پیگیری بعدی","datetime-local"],
    ["achieved_items","موارد انجام‌شده","textarea"],["remaining_items","موارد باقی‌مانده","textarea"],["result_text","نتیجه / توضیح تعیین تکلیف","textarea"]
  ]},
  invoice_items:{title:"افزودن ردیف به فاکتور",fields:[
    ["invoice_id","فاکتور","relation",true,"invoices","invoice_number"],["product_id","محصول","relation",false,"products","name"],["product_name_snapshot","نام محصول","text",true],["quantity","مقدار","number",true],["unit","واحد","select",true,[["kg","کیلوگرم"]]],["unit_price","قیمت واحد","number",true],["sort_order","ترتیب","number"]
  ]}
};


function renderAlfaAccountsWorkspace(content,module,workflow,results){
  const tables=Object.fromEntries(results.map(x=>[x.table,x.result.rows||[]]));
  const accounts=tables.alfa_accounts||[];
  const contacts=tables.alfa_account_contacts||tables.alfa_contacts||tables.account_contacts||[];
  const followups=tables.operation_events||[];
  const section=make("section","alfa-accounts-workspace");
  const head=make("div","alfa-accounts-head");
  const copy=make("div","");
  copy.append(make("span","alfa-kicker","ALFA • ACCOUNTS"),make("h3","","مدیریت حساب‌ها و ارتباطات تجاری"),make("p","muted","پرونده‌های زنده از منابع مجاز؛ انتخاب هر حساب، پنجرهٔ شناور جزئیات را باز می‌کند."));
  const count=make("span","alfa-count",new Intl.NumberFormat("fa-IR").format(accounts.length)+" حساب");
  head.append(copy,count);section.append(head);
  const browser=make("div","alfa-accounts-browser");
  const controls=make("div","alfa-account-controls");
  const search=make("input","");search.type="search";search.placeholder="جست‌وجوی نام، صنعت، شهر یا مسئول ارتباط…";search.setAttribute("aria-label","جست‌وجوی حساب‌ها");
  const status=make("select","");status.append(new Option("همه وضعیت‌ها",""));
  [["uncontacted","تماس‌نگرفته"],["contacted","تماس‌گرفته"],["qualified","واجد شرایط"],["active","فعال"],["inactive","غیرفعال"]].forEach(([v,l])=>status.append(new Option(l,v)));
  controls.append(search,status);browser.append(controls);
  const grid=make("div","alfa-account-grid");
  const initials=name=>String(name||"؟").trim().split(/\s+/).slice(0,2).map(x=>x[0]||"").join("").toLocaleUpperCase("fa");
  const labelStatus=value=>({uncontacted:"تماس‌نگرفته",contacted:"تماس‌گرفته",qualified:"واجد شرایط",active:"فعال",inactive:"غیرفعال"})[value]||value||"وضعیت نامشخص";
  const safe=(obj,keys)=>{for(const key of keys){if(obj?.[key]!==undefined&&obj[key]!==null&&String(obj[key]).trim())return String(obj[key]);}return "—";};
  const openProfile=(account,trigger)=>{
    let overlay=document.querySelector(".alfa-profile-overlay");
    if(!overlay){overlay=make("div","alfa-profile-overlay");overlay.addEventListener("click",e=>{if(e.target===overlay)closeProfile();});document.body.append(overlay);}
    overlay.replaceChildren();
    const dialog=make("section","alfa-profile-dialog");dialog.setAttribute("role","dialog");dialog.setAttribute("aria-modal","true");dialog.setAttribute("aria-labelledby","alfa-profile-title");dialog.tabIndex=-1;
    const close=make("button","alfa-profile-close","×");close.type="button";close.setAttribute("aria-label","بستن پنجره");close.addEventListener("click",closeProfile);
    const hero=make("div","alfa-profile-hero");
    const avatar=make("div","alfa-profile-avatar",initials(account.account_name));avatar.setAttribute("aria-hidden","true");
    const identity=make("div","alfa-profile-identity");
    const profileTitle=make("h3","",""+safe(account,["account_name"]));profileTitle.id="alfa-profile-title";
    identity.append(make("span","alfa-kicker","ACCOUNT PROFILE"),profileTitle,make("p","",safe(account,["industry","account_type"])));
    hero.append(avatar,identity,close);dialog.append(hero);
    const facts=make("div","alfa-profile-facts");
    [["وضعیت ارتباط",labelStatus(account.contact_status)],["مخاطب اصلی",safe(account,["primary_contact_name"])],["سمت مخاطب",safe(account,["primary_contact_role"])],["تلفن مخاطب",safe(account,["primary_contact_phone"])],["ایمیل مخاطب",safe(account,["primary_contact_email"])],["شهر / استان",[account.city,account.province].filter(Boolean).join("، ")||"—"],["وب‌سایت",safe(account,["website"])],["شناسه ملی",safe(account,["national_id"])],["مصرف ماهانه تخمینی",account.estimated_monthly_consumption_kg!=null?String(account.estimated_monthly_consumption_kg)+" کیلوگرم":"—"],["اقدام بعدی",formatPersianDate(account.next_action_at)],["نشانی",safe(account,["address"])],["یادداشت",safe(account,["notes"]) ]].forEach(([k,v])=>{const item=make("div","alfa-profile-fact");item.append(make("small","",k),make("span","",v));facts.append(item);});
    dialog.append(facts);
    const linked=contacts.filter(c=>c.account_id===account.id);
    const contactBlock=make("section","alfa-profile-section");contactBlock.append(make("h4","","اشخاص و مخاطبان مرتبط"));
    if(linked.length){linked.forEach(c=>{const row=make("div","alfa-related-row");row.append(make("b","",safe(c,["full_name","contact_name","name"])),make("span","",safe(c,["role","job_title","position"])),make("span","",safe(c,["phone","email"])));contactBlock.append(row);});}
    else contactBlock.append(make("p","empty-state","مخاطب مرتبطی در منابع بارگذاری‌شده وجود ندارد."));
    dialog.append(contactBlock);
    const history=make("section","alfa-profile-section");history.append(make("h4","","تاریخچه تعاملات"));
    const related=followups.filter(f=>f.entity_table==="alfa_accounts"&&f.entity_id===account.id).sort((a,b)=>String(b.occurred_at||"").localeCompare(String(a.occurred_at||"")));
    if(related.length){related.forEach((f,i)=>{const details=make("details","alfa-history-item");const summary=make("summary","",formatPersianDate(f.occurred_at)+" • "+safe(f,["event_type","stage_key"]));details.append(summary,make("p","",typeof f.payload==="object"?JSON.stringify(formatNestedDateValues(f.payload)):safe(f,["payload"])),make("p","muted","وضعیت: "+safe(f,["result_status"])));history.append(details);});}
    else history.append(make("p","empty-state","تعامل ثبت‌شده‌ای برای این حساب در منابع بارگذاری‌شده وجود ندارد."));
    dialog.append(history);
    const footer=make("div","alfa-profile-footer");
    footer.append(make("span","", "آخرین اقدام: "+formatPersianDate(account.next_action_at)));
    const edit=make("button","ghost","ویرایش پرونده");edit.type="button";
    edit.addEventListener("click",()=>{
      closeProfile();
      const tableCard=content.querySelector('.data-table-card[data-table-name="alfa_accounts"]');
      const rowIndex=accounts.findIndex(item=>String(item.id)===String(account.id));
      const editButton=tableCard&&rowIndex>=0?[...tableCard.querySelectorAll("button")].find(button=>button.textContent==="ویرایش ردیف "+(rowIndex+1)):null;
      if(editButton)editButton.click();
      else showMessage("ویرایش این حساب در فهرست ۲۰ ردیف قابل‌ویرایش نیست؛ رکورد در فهرست زنده باقی می‌ماند و هیچ ردیف دیگری انتخاب نشد.");
    });
    footer.append(edit);dialog.append(footer);overlay.append(dialog);
    document.body.classList.add("alfa-modal-open");
    const onKey=e=>{if(e.key==="Escape")closeProfile();};
    overlay._keyHandler=onKey;document.addEventListener("keydown",onKey);
    overlay._returnFocus=trigger;dialog.focus();
  };
  function closeProfile(){const overlay=document.querySelector(".alfa-profile-overlay");if(!overlay)return;document.removeEventListener("keydown",overlay._keyHandler);overlay.remove();document.body.classList.remove("alfa-modal-open");overlay._returnFocus?.focus?.();}
  function renderCards(){
    grid.replaceChildren();
    const q=search.value.trim().toLocaleLowerCase("fa");
    const filtered=accounts.filter(a=>{
      const hay=[a.account_name,a.industry,a.city,a.province,a.contact_status,a.primary_contact_name,a.primary_contact_role,a.primary_contact_phone,a.primary_contact_email,a.notes].filter(Boolean).join(" ").toLocaleLowerCase("fa");
      return (!q||hay.includes(q))&&(!status.value||a.contact_status===status.value);
    });
    filtered.forEach(account=>{
      const card=make("button","alfa-account-card");card.type="button";card.dataset.accountId=String(account.id);
      const avatar=make("span","alfa-account-avatar",initials(account.account_name));
      const body=make("span","alfa-account-card-body");
      body.append(make("strong","",safe(account,["account_name"])),make("span","",safe(account,["industry","account_type"])),make("small","",safe(account,["city","province"])));
      const badge=make("span","alfa-account-status",labelStatus(account.contact_status));
      card.append(avatar,body,badge);card.addEventListener("click",()=>openProfile(account,card));grid.append(card);
    });
    if(!filtered.length)grid.append(make("p","empty-state","حسابی با این فیلتر پیدا نشد."));
    count.textContent=new Intl.NumberFormat("fa-IR").format(filtered.length)+" از "+new Intl.NumberFormat("fa-IR").format(accounts.length)+" حساب";
  }
  search.addEventListener("input",renderCards);status.addEventListener("change",renderCards);
  browser.append(grid);
  if(!accounts.length)browser.append(make("p","empty-state","در داده‌های قابل‌دسترسی، حسابی برای نمایش وجود ندارد. این وضعیت به معنی خطای دسترسی نیست؛ وضعیت هر جدول در بخش منابع مشخص شده است."));
  section.append(browser);
  content.append(section);renderCards();
}

function createTajSalesWorkspace(content,module,workflow,results,readiness={ready:true,failures:[]}){
  const tables=Object.fromEntries(results.map(item=>[item.table,item.result.rows||[]]));
  const cafes=(tables.cafes||[]).filter(row=>!row.archived_at);
  const products=(tables.products||[]).filter(row=>row.is_active!==false);
  const prices=tables.product_price_versions||[];
  const organizations=tables.organizations||[];
  const orgIds=[...new Set([...cafes,...products,...prices].map(row=>row.organization_id).filter(Boolean))];
  const orgId=orgIds.length===1?orgIds[0]:(organizations.length===1?organizations[0].id:null);
  const invoices=tables.invoices||[];
  const invoiceItems=tables.invoice_items||[];
  let historyInvoices=invoices.slice();
  let historyInvoiceItems=invoiceItems.slice();
  let historyLoaded=false;
  const section=make("section","taj-sales-workspace");
  section.dataset.entryTable="invoices";
  const hero=make("header","taj-sales-hero");
  hero.append(make("span","taj-sales-kicker","TAJ / SALES WORKSPACE"),make("h3","","فروش و فاکتور TAJ"),make("p","muted","ثبت فاکتور و مشاهده گزارش فروش در پنجره‌های مستقل."));
  const actionBar=make("div","taj-sales-actions");
  const invoiceLaunch=make("button","primary taj-sales-open-invoice","＋ ثبت فاکتور جدید");invoiceLaunch.type="button";
  const reportLaunch=make("button","ghost taj-sales-open-report","مشاهده گزارش فروش");reportLaunch.type="button";
  actionBar.append(invoiceLaunch,reportLaunch);
  const invoiceDialog=document.createElement("dialog");invoiceDialog.className="taj-sales-dialog taj-sales-invoice-dialog";invoiceDialog.setAttribute("aria-label","ثبت فاکتور جدید");
  const invoiceShell=make("section","taj-sales-dialog-shell");
  const invoiceHead=make("header","taj-sales-dialog-head");invoiceHead.append(make("h4","","ثبت فاکتور جدید"));
  const invoiceClose=make("button","ghost","بستن");invoiceClose.type="button";invoiceClose.addEventListener("click",()=>invoiceDialog.close());
  invoiceHead.append(invoiceClose);const invoiceBody=make("div","taj-sales-dialog-body");
  invoiceShell.append(invoiceHead,invoiceBody);invoiceDialog.append(invoiceShell);
  invoiceLaunch.addEventListener("click",()=>{if(!invoiceDialog.open)invoiceDialog.showModal();});
  const reportDialog=document.createElement("dialog");reportDialog.className="taj-sales-dialog taj-sales-report-dialog";reportDialog.setAttribute("aria-label","گزارش فروش");
  const reportShell=make("section","taj-sales-dialog-shell");
  const reportHead=make("header","taj-sales-dialog-head");reportHead.append(make("h4","","گزارش فروش TAJ"));
  const reportClose=make("button","ghost","بستن");reportClose.type="button";reportClose.addEventListener("click",()=>reportDialog.close());
  reportHead.append(reportClose);const reportBody=make("div","taj-sales-dialog-body");
  reportShell.append(reportHead,reportBody);reportDialog.append(reportShell);
  reportLaunch.addEventListener("click",async()=>{
    if(!reportDialog.open)reportDialog.showModal();
    if(historyLoaded)return;
    reportMessage.textContent="در حال دریافت همه فاکتورهای واقعی سال ۱۴۰۵…";
    try{await loadSalesArchive();reportMessage.textContent="آرشیو سال ۱۴۰۵ از منابع زنده خوانده شد.";}
    catch(error){reportMessage.textContent="خواندن آرشیو فروش ناموفق بود: "+(error.message||"خطای نامشخص");}
  });
  section.append(hero,actionBar,invoiceDialog,reportDialog);
  if(!readiness.ready) section.append(make("p","workflow-read-warning","منابع لازم برای فروش کامل در دسترس نیستند؛ ثبت تا رفع خطا قفل است: "+(readiness.failures||[]).join("، ")));
  if(!orgId) section.append(make("p","workflow-read-warning","سازمان مجاز از نشست و RLS مشخص نشد؛ فاکتور قابل ثبت نیست."));
  if(!cafes.length) section.append(make("p","workflow-read-warning","برای ثبت فروش، ابتدا باید مشتری واقعی در CRM وجود داشته باشد."));
  if(!products.length||!prices.length) section.append(make("p","workflow-read-warning","محصول یا نسخه قیمت معتبر در دسترس نیست؛ قیمت حدسی وارد نمی‌شود."));
  section.append(make("p","taj-sales-policy","قیمت هر ردیف از نسخه جاری معتبر در تاریخ صدور خوانده می‌شود. قیمت دستی، واحد غیرکیلوگرمی و ویرایش فاکتور نهایی مجاز نیست."));
  const form=make("form","taj-sales-form");
  const addSalesField=(parent,label,name,type,required=false,options=[])=>{
    const wrap=make("label","crm-field");
    wrap.append(make("span","",label));
    const input=type==="date"?createJalaliDateInput("date"):type==="textarea"?make("textarea","crm-input"):type==="select"?make("select","crm-input"):make("input","crm-input");
    if(type==="number"){input.type="number";input.min="0";input.step="0.01";}
    if(type==="select"){
      input.append(new Option("انتخاب…",""));
      options.forEach(option=>input.append(new Option(option.label,option.value)));
    }
    input.name=name;input.required=required;wrap.append(input);parent.append(wrap);
    if(type==="date")attachJalaliCalendarPicker(input,wrap);
    return input;
  };
  const reportForm=make("form","taj-sales-report-range");
  const reportFrom=addSalesField(reportForm,"از تاریخ — شمسی تهران","sales_report_from","date",true);
  const reportTo=addSalesField(reportForm,"تا تاریخ — شمسی تهران","sales_report_to","date",true);
  const reportRun=make("button","primary","محاسبه گزارش فروش");reportRun.type="submit";
  const reportMessage=make("p","message","");
  const reportResults=make("section","taj-sales-report-results");
  reportForm.append(reportRun,reportMessage);
  const archive=make("section","taj-sales-history");
  archive.append(make("h5","","آرشیو فاکتورهای سال ۱۴۰۵"));
  const monthGrid=make("div","taj-sales-month-grid");
  const archiveDetail=make("section","taj-sales-history-detail");
  archive.append(monthGrid,archiveDetail);
  const customerInvoiceDialog=document.createElement("dialog");customerInvoiceDialog.className="taj-sales-dialog taj-sales-customer-invoice-dialog";customerInvoiceDialog.setAttribute("aria-label","فاکتورهای مشتری در روز انتخاب‌شده");
  const customerInvoiceShell=make("section","taj-sales-dialog-shell");
  const customerInvoiceHead=make("header","taj-sales-dialog-head");customerInvoiceHead.append(make("h4","","فاکتورهای مشتری"));
  const customerInvoiceClose=make("button","ghost","بستن");customerInvoiceClose.type="button";customerInvoiceClose.addEventListener("click",()=>customerInvoiceDialog.close());
  customerInvoiceHead.append(customerInvoiceClose);const customerInvoiceBody=make("div","taj-sales-dialog-body");
  customerInvoiceShell.append(customerInvoiceHead,customerInvoiceBody);customerInvoiceDialog.append(customerInvoiceShell);
  reportBody.append(reportForm,reportResults,archive,customerInvoiceDialog);
  const salesMonthNames=["فروردین","اردیبهشت","خرداد","تیر","مرداد","شهریور","مهر","آبان","آذر","دی","بهمن","اسفند"];
  const faDigits=value=>String(value).replace(/[0-9]/g,d=>"۰۱۲۳۴۵۶۷۸۹"[Number(d)]);
  const readAllSalesRows=async(table,rangeFilters=null)=>{
    const rows=[];let offset=0;
    for(let page=0;page<1000;page++){
      const request={action:"read",module_key:"taj.sales",table,filters:table==="invoices"?{status:"final"}:{},limit:500,offset,order_by:table==="invoices"?"issue_date":undefined,ascending:false};
      if(rangeFilters)request.range_filters=rangeFilters;
      const result=await api(request);
      rows.push(...(result.rows||[]));
      if(result.next_offset===null||result.next_offset===undefined)break;
      offset=result.next_offset;
    }
    return rows;
  };
  const loadSalesArchive=async()=>{
    const from=jalaliInputToIso("1405/01/01"),to=jalaliInputToIso("1406/01/01");
    if(!from||!to)throw new Error("تقویم سال ۱۴۰۵ قابل محاسبه نیست.");
    const [rows,items]=await Promise.all([
      readAllSalesRows("invoices",{issue_date:{gte:from,lt:to}}),
      readAllSalesRows("invoice_items")
    ]);
    historyInvoices=rows;historyInvoiceItems=items;historyLoaded=true;showSalesMonths();
  };
  const invoicesForDay=iso=>historyInvoices.filter(invoice=>invoice.status==="final"&&invoice.issue_date===iso);
  const showSalesMonth=month=>{
    archiveDetail.replaceChildren();
    const back=make("button","ghost orbit-back","بازگشت به ماه‌ها");back.type="button";back.addEventListener("click",showSalesMonths);
    archiveDetail.append(back,make("h6","",salesMonthNames[month-1]+" ۱۴۰۵"));
    const days=make("div","taj-sales-day-grid");
    let count=0,firstIso="",lastIso="";
    for(let day=1;day<=31;day++){
      const iso=jalaliInputToIso("1405/"+String(month).padStart(2,"0")+"/"+String(day).padStart(2,"0"));
      if(!iso)break;
      count++;if(!firstIso)firstIso=iso;lastIso=iso;
      const dayInvoices=invoicesForDay(iso);
      const button=make("button","taj-sales-history-day"+(dayInvoices.length?" has-orders":" no-orders"));
      button.type="button";
      button.append(make("b","", "روز "+faDigits(day)),make("small","",dayInvoices.length?faDigits(dayInvoices.length)+" فاکتور":"هیچ سفارشی ثبت نشده"));
      button.addEventListener("click",()=>showSalesDay(iso,month,day));
      days.append(button);
    }
    archiveDetail.append(days);
    if(!count)archiveDetail.append(make("p","empty-state","روزهای این ماه قابل محاسبه نیستند."));
    const monthInvoices=historyInvoices.filter(invoice=>invoice.status==="final"&&invoice.issue_date>=firstIso&&invoice.issue_date<=lastIso);
    if(firstIso&&lastIso&&monthInvoices.length){
      const monthPdfButton=make("button","primary taj-sales-month-pdf","ساخت PDF فروش این ماه");monthPdfButton.type="button";
      const monthPdfMessage=make("p","data-meta taj-sales-month-pdf-message","");
      const monthTotal=monthInvoices.reduce((sum,invoice)=>sum+Number(invoice.total||0),0);
      monthPdfButton.addEventListener("click",()=>openPdfScopeConfirmation("پیش‌نمایش PDF فروش ماهانه",salesMonthNames[month-1]+" ۱۴۰۵",()=>void generateScopedPdf("request_taj_sales_report_pdf",{p_organization_id:orgId,p_from_date:firstIso,p_to_date:lastIso,p_cafe_id:null},monthPdfButton,monthPdfMessage),"تعداد فاکتورهای نهایی: "+monthInvoices.length+" • جمع کل: "+formatFieldForUi("total",monthTotal)));
      archiveDetail.append(monthPdfButton,monthPdfMessage);
    }
  };
  const showSalesMonths=()=>{
    monthGrid.replaceChildren();
    archiveDetail.replaceChildren();
    salesMonthNames.forEach((name,index)=>{
      const button=make("button","taj-sales-history-month",name);button.type="button";
      button.addEventListener("click",()=>showSalesMonth(index+1));monthGrid.append(button);
    });
  };
  const showSalesDay=(iso,month,day)=>{
    archiveDetail.replaceChildren();
    const back=make("button","ghost orbit-back","بازگشت به روزهای ماه");back.type="button";back.addEventListener("click",()=>showSalesMonth(month));
    const dayInvoices=invoicesForDay(iso);
    archiveDetail.append(back,make("h6","", "فاکتورهای "+salesMonthNames[month-1]+" "+faDigits(day)+" ۱۴۰۵"));
    if(!dayInvoices.length){archiveDetail.append(make("p","empty-state","هیچ سفارشی ثبت نشده"));return;}
    const totals=new Map();
    dayInvoices.forEach(invoice=>{const currency=String(invoice.currency||"TOMAN");totals.set(currency,(totals.get(currency)||0)+Number(invoice.total||0));});
    const summary=make("div","taj-sales-report-summary");
    [...totals.entries()].forEach(([currency,total])=>summary.append(make("strong","", "جمع فروش روز: "+total.toLocaleString("fa-IR")+" "+(currency==="TOMAN"||currency==="IRT"?"تومان":currency==="IRR"?"ریال":currency))));
    archiveDetail.append(summary);
    const groups=new Map();
    dayInvoices.forEach(invoice=>{
      const key=invoice.cafe_id||invoice.customer_name_snapshot||invoice.id;
      if(!groups.has(key))groups.set(key,[]);
      groups.get(key).push(invoice);
    });
    const customerGrid=make("div","taj-sales-day-customers");
    groups.forEach((group,key)=>{
      const first=group[0],cafe=cafes.find(row=>row.id===first.cafe_id);
      const customerButton=make("button","taj-sales-day-customer",(cafe?.name||first.customer_name_snapshot||"مشتری")+" • "+faDigits(group.length)+" فاکتور");
      customerButton.type="button";
      customerButton.addEventListener("click",()=>{
        customerInvoiceBody.replaceChildren(make("p","muted","مشتری: "+(cafe?.name||first.customer_name_snapshot||"مشتری")+" • "+formatPersianDate(iso,false)));
        group.forEach(invoice=>{
          const block=make("article","taj-sales-customer-invoice");
          block.append(make("h6","", "فاکتور "+faDigits(invoice.invoice_number??"—")+" • "+formatPersianDate(invoice.issue_date,false)));
          block.append(make("p","", "مدیر: "+(invoice.manager_name_snapshot||"ثبت نشده")+" • تماس: "+(invoice.phone_snapshot||"ثبت نشده")));
          const items=historyInvoiceItems.filter(item=>item.invoice_id===invoice.id).sort((x,y)=>Number(x.sort_order||0)-Number(y.sort_order||0));
          items.forEach(item=>block.append(make("div","taj-sales-customer-invoice-line",(item.product_name_snapshot||"محصول")+" • "+faDigits(item.quantity)+" "+(item.unit||"")+" × "+Number(item.unit_price||0).toLocaleString("fa-IR")+" = "+Number(item.line_total||0).toLocaleString("fa-IR"))));
          block.append(make("strong","", "جمع فاکتور: "+Number(invoice.total||0).toLocaleString("fa-IR")+" "+(invoice.currency==="IRR"?"ریال":"تومان")));
          if(invoice.status==="final"){
            const pdfButton=make("button","ghost taj-sales-invoice-pdf","ساخت PDF و دانلود همین فاکتور");
            pdfButton.type="button";
            const pdfMessage=make("small","data-meta taj-sales-invoice-pdf-message","");
            pdfButton.addEventListener("click",()=>generateInvoicePdf(module,invoice,pdfButton,pdfMessage));
            block.append(pdfButton,pdfMessage);
          }
          customerInvoiceBody.append(block);
        });
        const customerPdfButton=make("button","primary taj-sales-customer-day-pdf","ساخت PDF فاکتورهای همین مشتری در این روز");customerPdfButton.type="button";
        const customerPdfMessage=make("p","data-meta taj-sales-customer-day-pdf-message","");
        customerPdfButton.addEventListener("click",()=>openPdfScopeConfirmation("پیش‌نمایش PDF فاکتورهای مشتری",((cafe?.name||first.customer_name_snapshot||"مشتری")+" • "+formatPersianDate(iso,false)),()=>void generateScopedPdf("request_taj_sales_report_pdf",{p_organization_id:orgId,p_from_date:iso,p_to_date:iso,p_cafe_id:first.cafe_id||null},customerPdfButton,customerPdfMessage),"تعداد فاکتورهای همین مشتری: "+group.length+" • جمع کل: "+formatFieldForUi("total",group.reduce((sum,invoice)=>sum+Number(invoice.total||0),0))));
        customerInvoiceBody.append(customerPdfButton,customerPdfMessage);
        if(!customerInvoiceDialog.open)customerInvoiceDialog.showModal();
      });
      customerGrid.append(customerButton);
    });
    archiveDetail.append(customerGrid);
    const dayPdfButton=make("button","primary taj-sales-day-pdf","ساخت PDF فروش همین روز");dayPdfButton.type="button";
    const dayPdfMessage=make("p","data-meta taj-sales-day-pdf-message","");
    dayPdfButton.addEventListener("click",()=>openPdfScopeConfirmation("پیش‌نمایش PDF فروش روزانه",formatPersianDate(iso,false),()=>void generateScopedPdf("request_taj_sales_report_pdf",{p_organization_id:orgId,p_from_date:iso,p_to_date:iso,p_cafe_id:null},dayPdfButton,dayPdfMessage),"تعداد فاکتورهای نهایی این روز: "+dayInvoices.length+" • جمع کل: "+formatFieldForUi("total",dayInvoices.reduce((sum,invoice)=>sum+Number(invoice.total||0),0))));
    archiveDetail.append(dayPdfButton,dayPdfMessage);
  };
  const reportDateInputs=[reportFrom,reportTo];
  reportDateInputs.forEach(input=>{input.value="";});
  showSalesMonths();
  reportForm.addEventListener("submit",async event=>{
    event.preventDefault();reportResults.replaceChildren();reportRun.disabled=true;
    let fromIso="",toIso="";
    try{fromIso=parseJalaliDateInput(reportFrom,"date");toIso=parseJalaliDateInput(reportTo,"date");}
    catch(error){reportMessage.textContent=error.message;reportRun.disabled=false;return;}
    if(!fromIso||!toIso||toIso<fromIso){reportMessage.textContent="بازه تاریخ معتبر انتخاب کن؛ تاریخ شروع نباید بعد از پایان باشد.";reportRun.disabled=false;return;}
    let matched=[],reportItems=[];
    try{
      [matched,reportItems]=await Promise.all([
        readAllSalesRows("invoices",{issue_date:{gte:fromIso,lte:toIso}}),
        readAllSalesRows("invoice_items")
      ]);
    }catch(error){reportMessage.textContent="دریافت داده‌های بازه ناموفق بود: "+(error.message||"خطای نامشخص");reportRun.disabled=false;return;}
    matched=matched.sort((x,y)=>String(y.issue_date).localeCompare(String(x.issue_date))||Number(y.invoice_number||0)-Number(x.invoice_number||0));
    if(!matched.length){reportMessage.textContent="در بازه انتخاب‌شده فاکتور نهایی ثبت‌شده‌ای وجود ندارد.";reportResults.append(make("p","empty-state","هیچ فروش ثبت‌شده‌ای در این بازه پیدا نشد."));reportRun.disabled=false;return;}
    const totals=new Map();
    matched.forEach(invoice=>{const currency=String(invoice.currency||"TOMAN");totals.set(currency,(totals.get(currency)||0)+Number(invoice.total||0));});
    reportMessage.textContent=matched.length.toLocaleString("fa-IR")+" فاکتور نهایی از داده‌های واقعی در بازه انتخاب‌شده.";
    const summary=make("div","taj-sales-report-summary");    [...totals.entries()].forEach(([currency,total])=>summary.append(make("strong","", "جمع فروش "+(currency==="TOMAN"||currency==="IRT"?"تومان":currency==="IRR"?"ریال":currency)+": "+total.toLocaleString("fa-IR"))));
    summary.append(make("span","", "تعداد فاکتور: "+matched.length.toLocaleString("fa-IR")));reportResults.append(summary);
    const rangePdfButton=make("button","primary taj-sales-range-pdf","ساخت PDF گزارش همین بازه");rangePdfButton.type="button";
    const rangePdfMessage=make("p","data-meta taj-sales-range-pdf-message","");
    rangePdfButton.addEventListener("click",()=>openPdfScopeConfirmation("پیش‌نمایش PDF گزارش فروش",formatPersianDate(fromIso,false)+" تا "+formatPersianDate(toIso,false),()=>void generateScopedPdf("request_taj_sales_report_pdf",{p_organization_id:orgId,p_from_date:fromIso,p_to_date:toIso,p_cafe_id:null},rangePdfButton,rangePdfMessage),"تعداد فاکتورهای نهایی: "+matched.length+" • جمع کل: "+formatFieldForUi("total",matched.reduce((sum,invoice)=>sum+Number(invoice.total||0),0))));
    reportResults.append(rangePdfButton,rangePdfMessage);
    const dayGroups=new Map();
    matched.forEach(invoice=>{const key=invoice.issue_date;if(!dayGroups.has(key))dayGroups.set(key,[]);dayGroups.get(key).push(invoice);});
    dayGroups.forEach((dayInvoices,day)=>{
      const group=make("section","taj-sales-report-day");
      const dayTotal=new Map();
      dayInvoices.forEach(invoice=>{const currency=String(invoice.currency||"TOMAN");dayTotal.set(currency,(dayTotal.get(currency)||0)+Number(invoice.total||0));});
      group.append(make("h5","",formatPersianDate(day,false)+" • "+dayInvoices.length.toLocaleString("fa-IR")+" فاکتور"));
      [...dayTotal.entries()].forEach(([currency,total])=>group.append(make("small","", "جمع روز: "+total.toLocaleString("fa-IR")+" "+(currency==="TOMAN"||currency==="IRT"?"تومان":currency==="IRR"?"ریال":currency))));
      dayInvoices.forEach(invoice=>{
        const cafe=cafes.find(row=>row.id===invoice.cafe_id);
        const card=make("article","taj-sales-report-invoice");
        card.append(make("b","",(cafe?.name||invoice.customer_name_snapshot||"مشتری ثبت‌شده")+" • فاکتور "+(invoice.invoice_number??"—")));
        card.append(make("span","",Number(invoice.total||0).toLocaleString("fa-IR")+" "+(invoice.currency==="IRR"?"ریال":"تومان")));
        const items=reportItems.filter(item=>item.invoice_id===invoice.id).sort((x,y)=>Number(x.sort_order||0)-Number(y.sort_order||0));
        items.forEach(item=>card.append(make("small","",(item.product_name_snapshot||"محصول")+" • "+item.quantity+" "+(item.unit||"")+" × "+Number(item.unit_price||0).toLocaleString("fa-IR"))));
        group.append(card);
      });
      reportResults.append(group);
    });
    reportRun.disabled=false;
  });
  const customer=addSalesField(form,"مشتری از پرونده‌های CRM","sales_cafe_id","select",true,cafes.map(row=>({value:row.id,label:row.name+" • "+(row.neighborhood||row.address||"تهران")})));
  const preselectedCafeId=state.pendingSalesCafeId;
  if(preselectedCafeId&&cafes.some(row=>String(row.id)===String(preselectedCafeId)))customer.value=String(preselectedCafeId);
  state.pendingSalesCafeId=null;
  const issueDate=addSalesField(form,"تاریخ صدور — شمسی تهران","sales_issue_date","date",true);
  const deliveryDate=addSalesField(form,"تاریخ تحویل — شمسی تهران","sales_delivery_date","date",true);
  issueDate.value=isoToJalaliInput(tehranDateValue());
  deliveryDate.value=isoToJalaliInput(tehranDateValue());
  const linesPanel=make("section","taj-sales-lines");
  const linesHead=make("div","taj-sales-lines-head");
  linesHead.append(make("strong","","اقلام سفارش"),make("span","","واحد ثابت: کیلوگرم (kg)"));
  const lines=make("div","taj-sales-line-list");
  const addLineButton=make("button","ghost taj-sales-add-line","＋ افزودن قلم محصول");addLineButton.type="button";
  linesPanel.append(linesHead,lines,addLineButton);form.append(linesPanel);
  const adjustments=make("div","taj-sales-adjustments");
  const discount=addSalesField(adjustments,"تخفیف (مبلغ)","sales_discount","number");
  const tax=addSalesField(adjustments,"مالیات / هزینه (مبلغ)","sales_tax","number");
  discount.value="0";tax.value="0";
  const notes=addSalesField(form,"توضیحات فاکتور","sales_notes","textarea");
  form.append(adjustments);
  const totals=make("section","taj-sales-totals");
  const currencyText=make("span","taj-sales-currency","ارز: پس از انتخاب قیمت مشخص می‌شود");
  const subtotalText=make("span","","جمع اقلام: —");
  const totalText=make("strong","","مبلغ نهایی: —");
  totals.append(currencyText,subtotalText,totalText);form.append(totals);
  const message=make("p","message",""),preview=make("pre","operational-preview hidden","");
  const review=make("button","ghost","پیش‌نمایش کامل فاکتور");review.type="submit";
  const confirm=make("button","primary","تأیید نهایی و ثبت فاکتور");confirm.type="button";confirm.disabled=true;
  form.append(review,message,preview,confirm);invoiceBody.append(form);content.append(section);
  const lineStates=[];
  let pending=null,operationId=null;
  const priceById=new Map(prices.map(price=>[String(price.id),price]));
  const productById=new Map(products.map(product=>[String(product.id),product]));
  const currencyLabel=value=>(value==="IRT"||value==="TOMAN")?"تومان":value==="IRR"?"ریال":value||"—";
  const dateValid=(price,date)=>price&&price.unit==="kg"&&price.is_current===true&&String(price.effective_from||"")<=date&&(!price.effective_to||String(price.effective_to)>=date);
  const getIssueIso=()=>parseJalaliDateInput(issueDate,"date");
  const refreshLine=(state)=>{
    const productId=state.product.value;
    const issueIso=getIssueIso();
    const available=prices.filter(price=>String(price.product_id)===String(productId)&&dateValid(price,issueIso));
    const selectedBefore=state.price.value;
    state.price.replaceChildren(new Option("انتخاب قیمت معتبر…",""));
    available.sort((a,b)=>String(b.effective_from||"").localeCompare(String(a.effective_from||"")));
    available.forEach(price=>state.price.append(new Option(Number(price.price).toLocaleString("fa-IR")+" "+currencyLabel(price.currency)+" / kg • از "+formatPersianDate(price.effective_from,false),String(price.id))));
    if(available.some(price=>String(price.id)===selectedBefore))state.price.value=selectedBefore;
    else if(available.length)state.price.value=String(available[0].id);
    const price=priceById.get(String(state.price.value));
    state.priceMeta.textContent=price?"قیمت معتبر: "+Number(price.price).toLocaleString("fa-IR")+" "+currencyLabel(price.currency)+" به‌ازای هر کیلو":"برای این محصول در تاریخ صدور قیمت جاری معتبر پیدا نشد.";
    updateTotals();
  };
  const roundMoney=value=>Math.round((Number(value)+Number.EPSILON)*100);
  const formatMoneyCents=cents=>((Number(cents)||0)/100).toLocaleString("fa-IR",{minimumFractionDigits:0,maximumFractionDigits:2});
  const updateTotals=()=>{
    let subtotalCents=0;const currencies=new Set();let invalidLine=false;
    for(const state of lineStates){
      const price=priceById.get(String(state.price.value));
      const rawQuantity=String(state.quantity.value??"").trim();
      const quantity=rawQuantity===""?NaN:Number(rawQuantity);
      const valid=!!price&&Number.isFinite(quantity)&&quantity>0&&Number.isFinite(Number(price.price))&&Number(price.price)>=0;
      const lineCents=valid?Math.round(quantity*roundMoney(price.price)):null;
      if(valid){subtotalCents+=lineCents;currencies.add(price.currency);}
      else if(state.product.value||rawQuantity!=="")invalidLine=true;
      state.priceMeta.textContent=price
        ?"قیمت پایه: "+formatMoneyCents(roundMoney(price.price))+" "+currencyLabel(price.currency)+" به‌ازای هر kg"
        :"برای این محصول قیمت معتبر در تاریخ صدور انتخاب نشده است.";
      state.total.textContent=lineCents===null
        ?"جمع ردیف: —"
        :"جمع ردیف: "+formatMoneyCents(lineCents)+" "+currencyLabel(price.currency);
      state.row.dataset.lineTotalCents=lineCents===null?"":String(lineCents);
    }
    const currency=currencies.size===1?[...currencies][0]:null;
    const discountValue=Number(discount.value||0),taxValue=Number(tax.value||0);
    const discountCents=roundMoney(discountValue),taxCents=roundMoney(taxValue);
    const mixedCurrencies=currencies.size>1;
    const invalidAdjustments=!Number.isFinite(discountValue)||!Number.isFinite(taxValue)||discountValue<0||taxValue<0||discountCents>subtotalCents;
    currencyText.textContent=mixedCurrencies
      ?"خطا: ارز اقلام یکسان نیست"
      :"ارز محاسبه: "+currencyLabel(currency);
    subtotalText.textContent="جمع اقلام: "+formatMoneyCents(subtotalCents)+" "+currencyLabel(currency);
    if(mixedCurrencies){
      totalText.textContent="مبلغ نهایی: قابل محاسبه نیست؛ ارز اقلام متفاوت است.";
      totalText.dataset.totalCents="";
    }else if(invalidLine||invalidAdjustments){
      totalText.textContent=invalidAdjustments?"مبلغ نهایی: تخفیف/مالیات نامعتبر است.":"مبلغ نهایی: در انتظار تکمیل تعداد و قیمت پایه…";
      totalText.dataset.totalCents="";
    }else{
      const totalCents=subtotalCents-discountCents+taxCents;
      totalText.textContent="مبلغ نهایی: "+formatMoneyCents(totalCents)+" "+currencyLabel(currency);
      totalText.dataset.totalCents=String(totalCents);
    }
    totals.dataset.subtotalCents=String(subtotalCents);
  };
  const invalidate=()=>{pending=null;operationId=null;confirm.disabled=true;preview.classList.add("hidden");};
  const addLine=()=>{
    const row=make("article","taj-sales-line");
    const productWrap=make("label","form-field");productWrap.append(make("span","","محصول"));
    const product=make("select","");product.append(new Option("انتخاب محصول…",""));
    products.forEach(item=>product.append(new Option(item.name,String(item.id))));
    productWrap.append(product);
    const priceWrap=make("label","form-field");priceWrap.append(make("span","","نسخه قیمت معتبر"));
    const price=make("select","");price.append(new Option("ابتدا محصول را انتخاب کن",""));priceWrap.append(price);
    const quantityWrap=make("label","form-field");quantityWrap.append(make("span","","مقدار (کیلوگرم)"));
    const quantity=make("input","");quantity.type="number";quantity.min="0.001";quantity.step="0.001";quantity.value="1";quantity.required=true;quantityWrap.append(quantity);
    const priceMeta=make("small","taj-sales-price-meta","قیمت برحسب kg");
    const total=make("strong","taj-sales-line-total","جمع: —");
    const remove=make("button","ghost taj-sales-remove-line","حذف قلم");remove.type="button";
    row.append(productWrap,priceWrap,quantityWrap,priceMeta,total,remove);lines.append(row);
    const state={row,product,price,quantity,priceMeta,total};
    lineStates.push(state);
    product.addEventListener("change",()=>{refreshLine(state);invalidate();});
    price.addEventListener("change",()=>{refreshLine(state);invalidate();});
    quantity.addEventListener("input",()=>{updateTotals();invalidate();});
    remove.addEventListener("click",()=>{if(lineStates.length<=1){message.textContent="فاکتور باید حداقل یک قلم داشته باشد.";return;}lineStates.splice(lineStates.indexOf(state),1);row.remove();updateTotals();invalidate();});
    refreshLine(state);
  };
  addLineButton.addEventListener("click",()=>{addLine();invalidate();});
  issueDate.addEventListener("change",()=>{lineStates.forEach(refreshLine);invalidate();});
  for(const field of [customer,deliveryDate,discount,tax,notes])field.addEventListener("input",()=>{updateTotals();invalidate();});
  for(const field of [customer,deliveryDate,discount,tax,notes])field.addEventListener("change",()=>{updateTotals();invalidate();});
  addLine();
  form.addEventListener("submit",event=>{
    event.preventDefault();
    const cafeId=customer.value,issueIso=getIssueIso(),deliveryIso=parseJalaliDateInput(deliveryDate,"date");
    if(!orgId||!readiness.ready){message.textContent="تا دسترسی کامل به سازمان و منابع لازم، ثبت فاکتور قفل است.";return;}
    if(!cafes.some(cafe=>String(cafe.id)===String(cafeId))){message.textContent="یک مشتری واقعی از CRM انتخاب کن.";return;}
    if(!issueIso||!deliveryIso||deliveryIso<issueIso){message.textContent="تاریخ صدور و تحویل نامعتبر است؛ تاریخ تحویل نباید قبل از صدور باشد.";return;}
    if(!lineStates.length){message.textContent="حداقل یک قلم محصول لازم است.";return;}
    const items=[];const currencies=new Set();
    for(const state of lineStates){
      const price=priceById.get(String(state.price.value)),product=productById.get(String(state.product.value)),quantity=Number(state.quantity.value);
      if(!product||!price||!dateValid(price,issueIso)||String(price.product_id)!==String(product.id)||!Number.isFinite(quantity)||quantity<=0){message.textContent="برای هر ردیف، محصول، قیمت معتبر در تاریخ صدور و مقدار مثبت برحسب kg لازم است.";return;}
      currencies.add(price.currency);
      items.push({product_id:product.id,price_version_id:price.id,quantity});
    }
    if(currencies.size!==1){message.textContent="همه اقلام فاکتور باید یک ارز یکسان داشته باشند.";return;}
    const discountValue=Number(discount.value||0),taxValue=Number(tax.value||0);
    const subtotal=items.reduce((sum,item)=>sum+Math.round(item.quantity*Number(priceById.get(String(item.price_version_id)).price)*100)/100,0);
    if(!Number.isFinite(discountValue)||!Number.isFinite(taxValue)||discountValue<0||taxValue<0||discountValue>subtotal){message.textContent="تخفیف و مالیات باید معتبر باشند و تخفیف از جمع اقلام بیشتر نباشد.";return;}
    pending={organization_id:orgId,cafe_id:cafeId,issue_date:issueIso,delivery_date:deliveryIso,discount:discountValue,tax:taxValue,notes:notes.value.trim()||null,items};
    operationId=crypto.randomUUID();
    const currency=[...currencies][0];
    const linesPreview=items.map((item,index)=>{const price=priceById.get(String(item.price_version_id));const product=productById.get(String(item.product_id));return (index+1)+". "+product.name+" • "+item.quantity+" kg × "+Number(price.price).toLocaleString("fa-IR")+" "+currencyLabel(currency)+" = "+(Math.round(item.quantity*Number(price.price)*100)/100).toLocaleString("fa-IR");});
    preview.textContent=[
      "مشتری: "+cafes.find(cafe=>String(cafe.id)===String(cafeId)).name,
      "تاریخ صدور: "+formatPersianDate(issueIso,false),
      "تاریخ تحویل: "+formatPersianDate(deliveryIso,false),
      "اقلام:",...linesPreview,
      "جمع اقلام: "+subtotal.toLocaleString("fa-IR")+" "+currencyLabel(currency),
      "تخفیف: "+discountValue.toLocaleString("fa-IR")+" "+currencyLabel(currency),
      "مالیات / هزینه: "+taxValue.toLocaleString("fa-IR")+" "+currencyLabel(currency),
      "مبلغ نهایی: "+(subtotal-discountValue+taxValue).toLocaleString("fa-IR")+" "+currencyLabel(currency),
      "شماره فاکتور: تخصیص خودکار و یکتا توسط سرور",
      "قیمت‌ها از نسخه معتبر تاریخ صدور گرفته شده‌اند؛ واحد تمام اقلام kg است."
    ].join("\n");
    preview.classList.remove("hidden");confirm.disabled=false;message.textContent="پیش‌نمایش آماده است؛ هنوز فاکتور یا قلمی ذخیره نشده است.";
  });
  confirm.addEventListener("click",async()=>{
    if(!pending||!operationId||confirm.disabled)return;
    confirm.disabled=true;review.disabled=true;message.textContent="در حال ثبت اتمیک فاکتور و اقلام با نشست کاربر و RLS…";
    try{
      const saved=await api({action:"sales_commit_invoice",module_key:"taj.sales",confirm_final_write:true,...pending,operation_id:operationId});
      const invoice=saved.data?.invoice;
      if(!invoice?.id||invoice.status!=="final")throw new Error("شناسه یا وضعیت نهایی فاکتور از سرور تأیید نشد.");
      const [invoiceCheck,itemCheck]=await Promise.all([
        api({action:"read",module_key:"taj.sales",table:"invoices",filters:{id:invoice.id},limit:1}),
        api({action:"read",module_key:"taj.sales",table:"invoice_items",filters:{invoice_id:invoice.id},limit:100})
      ]);
      const verifiedInvoice=invoiceCheck.rows?.[0],verifiedItems=itemCheck.rows||[];
      if(!verifiedInvoice||verifiedInvoice.status!=="final"||verifiedItems.length!==pending.items.length)throw new Error("بازخوانی فاکتور نهایی یا تعداد اقلام با پیش‌نمایش مطابقت ندارد.");
      if(verifiedItems.some(item=>item.unit!=="kg"||!item.price_version_id)||Math.abs(Number(verifiedInvoice.total)-Number(saved.data.invoice.total))>0.01)throw new Error("واحد، نسخه قیمت یا جمع نهایی فاکتور در بازخوانی مغایرت دارد.");
      message.textContent="فاکتور شماره "+verifiedInvoice.invoice_number+" با "+verifiedItems.length+" قلم ثبت و بازخوانی شد. PDF خودکار ساخته نمی‌شود؛ برای دریافت آن دکمه «ساخت PDF و دانلود همین فاکتور» را بزن.";
      showMessage("ثبت فاکتور "+verifiedInvoice.invoice_number+" و بازخوانی اقلام موفق بود.");
      confirm.disabled=true;review.disabled=false;pending=null;operationId=null;
      workspaceRestoreSuppressedFor=module.module_key;
      await openModule(module);
    }catch(error){message.textContent="ثبت یا بازخوانی فاکتور کامل نشد: "+error.message+"؛ با همان پیش‌نمایش می‌توانی دوباره تلاش کنی.";confirm.disabled=false;review.disabled=false;}
  });
}
function createOperationalWorkspace(content,module,workflow,results,readiness={ready:true,failures:[]}){
  const contract=workflow.workflow?.operational_contract||{};
  const table=contract.entry_table;
  const config=OPERATIONAL_FORMS[table];
  if(!config) return false;
  const rows=Object.fromEntries(results.map(x=>[x.table,x.result.rows||[]]));
  const orgs=rows.organizations||[];
  const section=make("section","operational-workspace");
  section.dataset.entryTable=table;
  section.append(make("h3","",config.title));
  section.append(make("p","message","پیش‌نویس محلی → پیش‌نمایش کامل → تأیید نهایی. هیچ داده‌ای پیش از تأیید ذخیره نمی‌شود."));
  if(table==="alfa_accounts")section.append(make("p","alfa-module-note","اطلاعات مخاطب اصلی در همان پرونده حساب ذخیره می‌شود؛ ثبت همچنان تابع پیش‌نمایش، تأیید نهایی و RLS سازمان است."));
  if(!orgs.length) section.append(make("p","workflow-read-warning","سازمان مجاز از نشست و RLS دریافت نشد؛ فرم برای آماده‌سازی پیش‌نویس نمایش داده می‌شود، اما ثبت نهایی تا دسترسی معتبر قفل است."));
  const form=make("form","operational-form"), fields={};
  const add=(spec)=>{
    const [key,label,type="text",required=false,opts,display]=spec;
    const wrap=make("label","form-field");wrap.append(make("span","",label));
    let input;
    if(type==="select"||type==="relation"){
      input=make("select","");input.append(new Option("انتخاب…",""));
      let choices=type==="select"?(opts||[]):(rows[opts]||[]).map(r=>[r.id,r[display]||r.name||r.title||r.id]);
      choices.forEach(([v,l])=>input.append(new Option(l,v)));
    }else if(type==="textarea"||type==="json"){input=make("textarea","");input.rows=type==="json"?4:2;}
    else if(type==="date"||type==="datetime-local"){
      const initial=type==="date"?tehranDateValue():"";
      input=createJalaliDateInput(type,initial);
    }else{input=make("input","");input.type=type==="array"?"text":type;}
    input.name=key;input.required=!!required;
    if(type==="number"){input.step="any";input.min="0";}
    if(type==="checkbox") input.checked=false;
    if(type==="json") input.value="[]";
    wrap.append(input);form.append(wrap);fields[key]={input,type};
  };
  config.fields.forEach(add);
  const orgSelect=make("label","form-field");orgSelect.append(make("span","","سازمان مجاز از نشست کاربر"));
  const orgInput=make("select","");orgInput.append(new Option("انتخاب سازمان مجاز…",""));
  orgs.forEach(o=>orgInput.append(new Option(o.name||o.slug,o.id)));
  if(orgs.length===1) orgInput.value=orgs[0].id;
  if(module.module_key.startsWith("alfa.") && orgs.length===1){
    orgSelect.append(make("span","organization-context-value",orgs[0].name||orgs[0].slug||"سازمان فعال نشست"));
    orgInput.disabled=true;
  }else{
    orgSelect.append(orgInput);
    if(orgs.length>1) orgSelect.append(make("small","muted","فقط سازمان‌هایی که نشست احراز‌شده و RLS مجاز کرده‌اند در این فهرست دیده می‌شوند."));
  }
  form.append(orgSelect);
  const message=make("p","message","");const preview=make("pre","operational-preview hidden","");
  const review=make("button","ghost","پیش‌نمایش");review.type="submit";
  const confirm=make("button","primary","تأیید نهایی و ثبت");confirm.type="button";confirm.disabled=true;
  form.append(review,message,preview,confirm);
  let pending=null;
  form.addEventListener("submit",e=>{
    e.preventDefault();
    const organization_id=orgs.length===1?orgs[0].id:orgInput.value;
    const record={};
    if(organization_id) record.organization_id=organization_id;
    try{
      for(const [key,meta] of Object.entries(fields)){
        const {input,type}=meta;let v;
        if(type==="checkbox") v=input.checked;
        else v=input.value.trim();
        if(v==="" ){if(input.required){message.textContent="فیلد الزامی تکمیل نشده: "+key;return;}continue;}
        if(type==="number"){v=Number(v);if(!Number.isFinite(v)||v<0){message.textContent="مقدار عددی نامعتبر است: "+key;return;}}
        if(type==="array") v=v.split(",").map(x=>x.trim()).filter(Boolean);
        if(type==="json"){v=JSON.parse(v);if(!Array.isArray(v)&&typeof v!=="object")throw new Error("ساختار JSON نامعتبر است.");}
        if(type==="date"||type==="datetime-local") v=parseJalaliDateInput(input,type);
        record[key]=v;
      }
    }catch(err){message.textContent="خطا در اعتبارسنجی: "+err.message;return;}
    if(table==="growth_health_logs" && record.energy_score!==undefined && (record.energy_score<1||record.energy_score>10)){message.textContent="امتیاز انرژی باید بین ۱ تا ۱۰ باشد.";return;}
    if(table==="operational_missions"){
      record.source_module=String(module.module_key||"").split(".")[0];
      record.source_submodule=module.module_key;
    }
    if(table==="alfa_opportunities" && record.probability_percent!==undefined && record.probability_percent>100){message.textContent="احتمال موفقیت حداکثر ۱۰۰ است.";return;}
    if(table==="mission_stops" && (!Number.isInteger(record.stop_number)||record.stop_number<1||record.stop_number>20)){message.textContent="شماره توقف باید عدد صحیح بین ۱ تا ۲۰ باشد.";return;}
    if(table==="invoice_items" && record.quantity<=0){message.textContent="مقدار ردیف فاکتور باید بیشتر از صفر باشد.";return;}
    if(table==="invoices" && (!Number.isInteger(record.invoice_number)||record.invoice_number<=0)){message.textContent="شماره فاکتور باید عدد صحیح مثبت باشد.";return;}
    if(table==="operational_missions"){
      record.source_module=String(module.module_key||"").split(".")[0];
      record.source_submodule=module.module_key;
      if(!["taj","alfa","growth"].includes(record.source_module)){message.textContent="این ماژول مجاز به ایجاد مأموریت نیست.";return;}
      if(!Number.isInteger(record.allocated_minutes)||record.allocated_minutes<=0){message.textContent="مدت تخصیص‌یافته باید عدد صحیح مثبت باشد.";return;}
      if(!record.deadline_at){message.textContent="مهلت پایان مأموریت الزامی است.";return;}
    }
    if(table==="growth_days" && record.daily_progress_percent!==undefined && record.daily_progress_percent>100){message.textContent="درصد پیشرفت حداکثر ۱۰۰ است.";return;}
    if(table==="alfa_suppliers" && (!Array.isArray(record.product_categories)||!record.product_categories.length)){message.textContent="حداقل یک دسته محصول وارد کن.";return;}
    if(table==="alfa_opportunities" && record.probability_percent!==undefined && record.probability_percent>100){message.textContent="احتمال موفقیت حداکثر ۱۰۰ است.";return;}
    pending=record;
    preview.textContent=JSON.stringify(formatRecordPreview(record,fields),null,2);
    preview.classList.remove("hidden");
    const dependencies=[table,...config.fields.filter(spec=>spec[2]==="relation").map(spec=>spec[4])];
    const missing=dependencies.filter(name=>!results.some(item=>item.table===name&&!item.result.error));
    confirm.disabled=!(!!organization_id&&missing.length===0);
    message.textContent=confirm.disabled
      ? "پیش‌نمایش آماده است؛ ثبت تا دسترسی سازمان و منابع مرجع قفل می‌ماند"+(missing.length?" • منابع ناموجود: "+missing.join("، "):"")+"."
      : "پیش‌نمایش آماده است. هنوز چیزی ذخیره نشده است.";
  });
  confirm.addEventListener("click",async()=>{
    if(!pending)return;
    confirm.disabled=true;review.disabled=true;message.textContent="در حال ثبت و بازخوانی…";
    try{
      const saved=await api({action:"write",module_key:module.module_key,table,operation:"insert",record:pending,confirm_final_write:true});
      const id=saved.data?.id;if(!id)throw new Error("شناسه رکورد برنگشت.");
      const check=await api({action:"read",module_key:module.module_key,table,filters:{id},limit:1});
      if(!check.rows?.length)throw new Error("بازخوانی رکورد ثبت‌شده تأیید نشد.");
      message.textContent="ثبت و بازخوانی رکورد با موفقیت تأیید شد.";
      showMessage("ثبت در "+table+" موفق بود.");
      workspaceRestoreSuppressedFor=module.module_key;
      await openModule(module);
    }catch(err){message.textContent="ثبت یا تأیید بازخوانی ناموفق بود: "+err.message;confirm.disabled=false;review.disabled=false;}
  });
  section.append(form);content.append(section);return true;
}


let learningPreviewTimer=null;
function jalaliLearningDate(value){
  if(!value) return "—";
  const d=new Date(value+"T12:00:00+03:30");
  return Number.isNaN(d.getTime())?"—":new Intl.DateTimeFormat("fa-IR-u-ca-persian",{year:"numeric",month:"long",day:"numeric",timeZone:"Asia/Tehran"}).format(d);
}
function learningStepRow(list){
  const row=make("div","learning-step-editor");
  const title=make("input",""); title.placeholder="عنوان مرحله"; title.maxLength=180; title.required=true;
  const criteria=make("input",""); criteria.placeholder="معیار پذیرش / خروجی قابل بررسی"; criteria.maxLength=1000; criteria.required=true;
  const remove=make("button","learning-step-remove","×"); remove.type="button"; remove.setAttribute("aria-label","حذف مرحله");
  remove.addEventListener("click",()=>{if(list.children.length>1)row.remove();else{title.value="";criteria.value="";}});
  row.append(title,criteria,remove); list.append(row);
}
function renderGrowthLearningWorkspace(content,module,results){
  const section=make("section","learning-command-center");
  const hero=make("div","learning-hero");
  hero.append(make("div","learning-eyebrow","GROWTH / LEARNING SYSTEM"),make("h2","","مرکز فرمان یادگیری و توسعه مهارت"),make("p","","هر مهارت به مأموریت زمان‌دار و مرحله‌به‌مرحله تبدیل می‌شود. پیشرفت فقط با تأیید خروجی واقعی هر مرحله افزایش می‌یابد."));
  section.append(hero);
  const goals=results.find(x=>x.table==="growth_goals")?.result.rows||[];
  const sessions=results.find(x=>x.table==="growth_learning_sessions")?.result.rows||[];
  const missions=results.find(x=>x.table==="growth_learning_mission_progress")?.result.rows||[];
  const steps=results.find(x=>x.table==="growth_learning_mission_steps")?.result.rows||[];
  const orgRows=results.find(x=>x.table==="organizations")?.result.rows||[];
  const stats=make("div","learning-stat-grid");
  const activeCount=missions.filter(x=>x.status==="active").length;
  const acceptedCount=steps.filter(x=>x.status==="accepted").length;
  [[goals.length,"هدف ثبت‌شده","سوابق واقعی"],[sessions.length,"جلسه یادگیری","سوابق واقعی"],[activeCount,"مأموریت فعال",acceptedCount+" مرحله تأییدشده"]].forEach(x=>{
    const c=make("article","learning-stat-card");c.append(make("span","learning-stat-value",String(x[0])),make("b","",x[1]),make("small","",x[2]));stats.append(c);
  });
  section.append(stats);

  const active=make("section","learning-missions-section");
  active.append(make("div","learning-section-head","مأموریت‌های مهارتی و وضعیت اجرا"));
  if(!missions.length){
    const empty=make("div","learning-empty-state");
    empty.append(make("div","learning-empty-moon"),make("h3","","هنوز مأموریت مهارتی ثبت نشده است"),make("p","","در این فهرست فقط مأموریت‌های واقعی پایگاه داده نمایش داده می‌شوند."));
    active.append(empty);
  } else {
    missions.sort((a,b)=>String(a.deadline_on||"").localeCompare(String(b.deadline_on||"")));
    missions.forEach(mission=>{
      const card=make("article","learning-mission-card");
      const head=make("div","learning-mission-card-head");
      const titleBox=make("div","");titleBox.append(make("h3","",mission.title||"مأموریت بدون عنوان"),make("p","learning-muted",(mission.skill||"مهارت نامشخص")+" • "+(mission.status==="completed"?"تکمیل‌شده":mission.status==="paused"?"متوقف":mission.status==="abandoned"?"رهاشده":"در حال اجرا")));
      const missionSteps=steps.filter(x=>x.mission_id===mission.id).sort((a,b)=>a.step_order-b.step_order);
      const acceptedSteps=missionSteps.filter(x=>x.status==="accepted").length;
      const progress=missionSteps.length ? acceptedSteps/missionSteps.length*100 : Number(mission.progress_percent||0);
      const orb=make("div","learning-orb learning-progress-orb");orb.style.setProperty("--progress",progress+"%");
      orb.append(make("span","learning-orb-value",new Intl.NumberFormat("fa-IR",{maximumFractionDigits:0}).format(progress)+"٪"),make("small","","پیشرفت تأییدشده"));
      head.append(titleBox,orb);card.append(head);
      const progressTrack=make("div","learning-mission-progress-track");
      const progressFill=make("span","learning-mission-progress-fill");
      progressFill.style.width=Math.max(0,Math.min(100,progress))+"%";
      progressTrack.append(progressFill);
      card.append(progressTrack,make("small","learning-mission-progress-caption",acceptedSteps+" از "+missionSteps.length+" مرحله تأییدشده"));

      const meta=make("div","learning-mission-meta");
      meta.append(make("span","","شروع: "+jalaliLearningDate(String(mission.starts_on||"").slice(0,10))),make("span","","پایان: "+jalaliLearningDate(String(mission.deadline_on||"").slice(0,10))),make("span","","مدت: "+mission.duration_days+" روز"));
      card.append(meta);
      const timer=make("div","learning-live-deadline");
      timer.append(make("span","","زمان باقی‌مانده"),make("strong","learning-countdown","—"));
      timer.querySelector("strong").dataset.deadline=mission.deadline_on||"";
      card.append(timer);
      card.append(make("p","learning-mission-result",mission.expected_result||""));
      const stepList=make("div","learning-mission-step-list");
      missionSteps.forEach(step=>{
        const row=make("article","learning-mission-step");
        const statusLabels={pending:"در انتظار شروع",in_progress:"در حال اجرا",submitted:"ارسال‌شده برای بررسی",accepted:"تأییدشده",rejected:"ردشده"};
        const info=make("div","learning-step-info");
        info.append(make("b","","مرحله "+step.step_order+" — "+step.title),make("small","",statusLabels[step.status]||step.status),make("p","",step.acceptance_criteria||""));
        if(step.status==="rejected"&&step.rejection_reason) info.append(make("p","learning-rejection-reason","علت رد: "+step.rejection_reason));
        row.append(info);
        const actions=make("div","learning-step-actions");
        const run=async(action,rejectionReason)=>{
          const promptText=action==="start"?"شروع این مرحله را ثبت کنم؟":action==="submit"?"این مرحله برای بررسی ارسال شود؟":action==="accept"?"خروجی این مرحله تأیید شود؟":"مرحله با علت رد وارد چرخه اصلاح شود؟";
          if(!window.confirm(promptText))return;
          try{
            await api({action:"growth_learning_step_action",module_key:"growth.learning",confirm_final_write:true,step_id:step.id,step_action:action,rejection_reason:rejectionReason||null});
            workspaceRestoreSuppressedFor=module.module_key;
      await openModule(module);
            showMessage("وضعیت مرحله با موفقیت به‌روزرسانی شد.");
          }catch(error){showMessage("ثبت وضعیت مرحله ناموفق بود: "+error.message);}
        };
        if(step.status==="pending"||step.status==="rejected"){
          const b=make("button","learning-step-action","شروع مرحله");b.type="button";b.addEventListener("click",()=>run("start"));actions.append(b);
        } else if(step.status==="in_progress"){
          const b=make("button","learning-step-action","ارسال برای بررسی");b.type="button";b.addEventListener("click",()=>run("submit"));actions.append(b);
        } else if(step.status==="submitted"){
          const accept=make("button","learning-step-action is-approve","تأیید مرحله");accept.type="button";accept.addEventListener("click",()=>run("accept"));actions.append(accept);
          const reason=make("textarea","learning-rejection-input");reason.rows=2;reason.placeholder="در صورت رد، علت دقیق را بنویس…";
          const reject=make("button","learning-step-action is-reject","رد و درخواست اصلاح");reject.type="button";reject.addEventListener("click",()=>{if(reason.value.trim().length<3){showMessage("برای رد مرحله، علت حداقل سه نویسه‌ای لازم است.");reason.focus();return;}run("reject",reason.value.trim());});
          actions.append(reason,reject);
        }
        row.append(actions);stepList.append(row);
      });
      card.append(make("h4","","چک‌لیست اجرا و تأیید"),stepList);
      active.append(card);
    });
  }
  section.append(active);

  const builder=make("section","learning-builder");
  builder.dataset.entryTable="growth_learning_missions";
  builder.append(make("div","learning-section-head","طراحی مأموریت یادگیری جدید"),make("p","learning-muted","پیش‌نمایش محلی است؛ ذخیره فقط با تأیید صریح انجام می‌شود. معیار پذیرش هر مرحله باید قابل مشاهده و سنجش باشد."));
  const form=make("form","learning-mission-form");
  const addField=(label,type,required=false)=>{
    const w=make("label","learning-field");w.append(make("span","",label));
    const i=make("input","");i.type=type;i.required=required;w.append(i);form.append(w);return i;
  };
  const title=addField("موضوع / عنوان مأموریت","text",true);
  const skill=addField("مهارت مورد توسعه","text",true);
  const currentLevel=addField("سطح فعلی یا نقطه شروع","text");
  const orgWrap=make("label","learning-field learning-field-wide");orgWrap.append(make("span","","سازمان / فضای کاری"));
  const orgSelect=make("select","");orgSelect.required=true;
  orgRows.forEach(org=>{const option=make("option","",org.name||org.title||org.id);option.value=org.id;orgSelect.append(option);});
  if(!orgRows.length){const option=make("option","","سازمان قابل‌دسترسی پیدا نشد");option.value="";orgSelect.append(option);}
  orgWrap.append(orgSelect);form.append(orgWrap);
  const expectedWrap=make("label","learning-field learning-field-wide");expectedWrap.append(make("span","","نتیجه مورد انتظار"));
  const expected=make("textarea","");expected.rows=3;expected.required=true;expected.placeholder="نتیجه قابل سنجش و خروجی نهایی مورد انتظار";expectedWrap.append(expected);form.append(expectedWrap);
  const dates=make("div","learning-date-grid");
  const sw=make("label","learning-field");sw.append(make("span","","تاریخ شروع (شمسی)"));const start=make("input","");start.type="text";start.inputMode="numeric";start.placeholder="۱۴۰۵/۰۹/۲۸";start.autocomplete="off";start.required=true;start.value=isoToJalaliInput(tehranDateValue());start.setAttribute("aria-label","تاریخ شروع به تقویم شمسی");sw.append(start);
  let startIso=jalaliInputToIso(start.value);
  start.addEventListener("input",()=>{startIso="";start.setCustomValidity("");});
  start.addEventListener("change",()=>{startIso=jalaliInputToIso(start.value);start.setCustomValidity(startIso?"":"تاریخ شمسی معتبر وارد کن؛ قالب: سال/ماه/روز");});
  const dw=make("label","learning-field");dw.append(make("span","","مدت موردنیاز (روز)"));const duration=make("input","");duration.type="number";duration.min="1";duration.max="3650";duration.required=true;duration.value="14";dw.append(duration);
  const ew=make("div","learning-field learning-end-preview");ew.append(make("span","","تاریخ پایان خودکار"),make("strong","","—"),make("small","","شروع + مدت - یک روز"));
  dates.append(sw,dw,ew);form.append(dates);
  const isoEnd=()=>{const n=Number(duration.value);if(!startIso||!Number.isInteger(n)||n<1)return "";const d=new Date(startIso+"T00:00:00Z");d.setUTCDate(d.getUTCDate()+n-1);return d.toISOString().slice(0,10);};
  const updateEnd=()=>{ew.querySelector("strong").textContent=jalaliLearningDate(isoEnd());};
  start.addEventListener("change",updateEnd);duration.addEventListener("input",updateEnd);updateEnd();
  const stepsBlock=make("div","learning-steps-builder");stepsBlock.append(make("div","learning-steps-head","مراحل اجرا و معیار پذیرش"),make("p","learning-muted","برای هر مرحله، عنوان و معیار پذیرش مشخص کن. پیشرفت فقط بعد از تأیید مرحله محاسبه می‌شود."));
  const stepList=make("div","learning-step-list");learningStepRow(stepList);stepsBlock.append(stepList);
  const add=make("button","learning-add-step","＋ افزودن مرحله");add.type="button";add.addEventListener("click",()=>learningStepRow(stepList));stepsBlock.append(add);form.append(stepsBlock);
  const preview=make("div","learning-draft-preview hidden");
  const message=make("p","learning-form-message","");
  const submit=make("button","learning-preview-button","ساخت پیش‌نمایش");submit.type="submit";form.append(submit,message,preview);
  let draft=null;
  form.addEventListener("submit",event=>{
    event.preventDefault();
    const stepRows=[...stepList.querySelectorAll(".learning-step-editor")];
    const draftSteps=stepRows.map(row=>({title:row.children[0].value.trim(),acceptance_criteria:row.children[1].value.trim()}));
    if(!draftSteps.length||draftSteps.some(x=>x.title.length<2||x.acceptance_criteria.length<3)){message.textContent="عنوان و معیار پذیرش تمام مراحل را کامل کن.";return;}
    if(!orgSelect.value){message.textContent="برای ذخیره مأموریت، سازمان قابل‌دسترسی لازم است.";return;}
    startIso=jalaliInputToIso(start.value);if(!startIso){start.setCustomValidity("تاریخ شمسی معتبر وارد کن؛ قالب: سال/ماه/روز");start.reportValidity();message.textContent="تاریخ شروع را به‌صورت شمسی معتبر وارد کن.";return;}start.setCustomValidity("");
    draft={organization_id:orgSelect.value,title:title.value.trim(),skill:skill.value.trim(),current_level:currentLevel.value.trim(),expected_result:expected.value.trim(),starts_on:startIso,duration_days:Number(duration.value),steps:draftSteps};
    const iso=isoEnd();
    preview.replaceChildren(make("h3","","پیش‌نمایش مأموریت — هنوز ذخیره نشده"));
    const dl=make("dl","learning-preview-grid");
    [["موضوع",draft.title],["مهارت",draft.skill],["سطح شروع",draft.current_level||"ثبت نشده"],["نتیجه مورد انتظار",draft.expected_result],["شروع",jalaliLearningDate(draft.starts_on)],["مدت",draft.duration_days+" روز"],["پایان",jalaliLearningDate(iso)]].forEach(pair=>dl.append(make("dt","",pair[0]),make("dd","",pair[1])));
    const ol=make("ol","learning-preview-steps");
    draftSteps.forEach((x,i)=>{const li=make("li","");li.append(make("b","",x.title),make("p","",x.acceptance_criteria));ol.append(li);});
    const save=make("button","learning-save-button","تأیید نهایی و ذخیره مأموریت");save.type="button";
    save.disabled=!orgRows.length;
    save.addEventListener("click",async()=>{
      if(!window.confirm("مأموریت و "+draft.steps.length+" مرحله آن با همین مشخصات در پایگاه داده ثبت شود؟"))return;
      save.disabled=true;save.textContent="در حال ذخیره امن…";
      try{
        const result=await api({action:"growth_learning_create_mission",module_key:"growth.learning",confirm_final_write:true,...draft});
        message.textContent="مأموریت با موفقیت ثبت شد. شناسه: "+(result.mission_id||"ثبت‌شده");
        workspaceRestoreSuppressedFor=module.module_key;
      await openModule(module);
        showMessage("مأموریت یادگیری ثبت و دوباره از پایگاه داده خوانده شد.");
      }catch(error){message.textContent="ذخیره مأموریت ناموفق بود: "+error.message;save.disabled=false;save.textContent="تأیید نهایی و ذخیره مأموریت";}
    });
    preview.append(dl,make("h4","","مراحل و معیارهای پذیرش"),ol,save);preview.classList.remove("hidden");
    message.textContent="پیش‌نمایش آماده است. تا تأیید نهایی، هیچ داده‌ای ذخیره نمی‌شود.";
  });
  builder.append(form);section.append(builder);

  const history=make("section","learning-history");history.append(make("div","learning-section-head","سوابق جلسات یادگیری"));
  if(!sessions.length)history.append(make("p","learning-muted","جلسه یادگیری قابل‌دسترسی ثبت نشده است."));
  else sessions.slice(0,20).forEach(item=>{
    const row=make("article","learning-history-row");
    row.append(make("b","",item.skill||"مهارت"),make("span","",item.topic||"بدون موضوع"),make("small","",item.session_date?jalaliLearningDate(String(item.session_date).slice(0,10)):"تاریخ نامشخص"),make("p","",item.outcome||"خروجی ثبت نشده"));
    history.append(row);
  });
  section.append(history);content.append(section);

  if(learningPreviewTimer)clearInterval(learningPreviewTimer);
  const updateMissionCountdowns=()=>{
    section.querySelectorAll(".learning-countdown[data-deadline]").forEach(el=>{
      const deadline=el.dataset.deadline;
      const left=new Date(deadline+"T23:59:59+03:30").getTime()-Date.now();
      if(!deadline||!Number.isFinite(left)){el.textContent="—";return;}
      if(left<=0){el.textContent="مهلت پایان‌یافته";return;}
      const days=Math.floor(left/86400000),hours=Math.floor(left%86400000/3600000),mins=Math.floor(left%3600000/60000),secs=Math.floor(left%60000/1000);
      el.textContent=new Intl.NumberFormat("fa-IR").format(days)+" روز "+String(hours).padStart(2,"0")+":"+String(mins).padStart(2,"0")+":"+String(secs).padStart(2,"0");
    });
  };
  updateMissionCountdowns();
  if(missions.length)learningPreviewTimer=setInterval(updateMissionCountdowns,1000);
}
const DOMAIN_WORKSPACE_CONFIG = {
  "taj.crm": {eyebrow:"TAJ / CUSTOMER INTELLIGENCE",title:"میزکار مدیریت مشتری و ویزیت",purpose:"از شناسایی مشتری تا پروفایل، گزارش بازدید، پیگیری و تاریخچه رابطه.",stages:["جست‌وجوی مشتری و تشخیص مشابه","انتخاب مشتری جدید یا قبلی","تکمیل پروفایل و تصمیم‌گیر","ثبت گزارش ویزیت و نیاز مصرف","تعیین گام بعدی و موعد پیگیری","بازبینی و تأیید نهایی"],metrics:[["cafes","پرونده مشتری"],["visit_reports","گزارش ویزیت"],["customer_followups","پیگیری باز"]],entry:"cafes"},
  "taj.actions": {eyebrow:"TAJ / ACTION & FOLLOW-UP CENTER",title:"مرکز اقدامات و پیگیری‌های TAJ",purpose:"فهرست متمرکز مأموریت‌ها و پیگیری‌های موعدگذشته، گروه‌بندی‌شده بر اساس محدوده و مشتری؛ فقط خواندنی و متصل به پرونده اصلی.",stages:["خواندن موعدهای واقعی از منابع TAJ","تشخیص موارد باز و موعدگذشته","گروه‌بندی بر اساس محدوده و مشتری","نمایش جزئیات و سابقه اقدام","رفتن به پرونده مالک برای تکمیل گزارش"],metrics:[["customer_followups","پیگیری مشتری"],["operational_missions","مأموریت عملیاتی"],["daily_missions","مأموریت روزانه"],["mission_stops","توقف انجام‌نشده"]],entry:"",readOnly:true},
  "taj.products": {eyebrow:"TAJ / PRODUCT INTELLIGENCE",title:"میزکار کاتالوگ و قیمت‌گذاری",purpose:"کنترل مشخصات ترکیب، نوع محصول، آسیاب، بسته‌بندی و نسخه‌های معتبر قیمت.",stages:["جست‌وجو و انتخاب محصول","کنترل ترکیب و مشخصات","بررسی قیمت جاری و اعتبار","ساخت نسخه جدید قیمت","بازبینی سازگاری و پیش‌نمایش","تأیید و بازخوانی"],metrics:[["products","محصول فعال"],["product_price_versions","نسخه قیمت"],["operation_events","رویداد ثبت‌شده"]],entry:"products"},
  "taj.sales": {eyebrow:"TAJ / SALES OPERATIONS",title:"میزکار سفارش و فاکتور",purpose:"تبدیل نیاز مشتری به سفارش دقیق با قیمت معتبر، اقلام و شرایط قابل پیگیری.",stages:["انتخاب مشتری تأییدشده","بررسی اعتبار قیمت و محصول","افزودن اقلام و مقدار","محاسبه جمع و شرایط","پیش‌نمایش فاکتور","تأیید نهایی و بازخوانی"],metrics:[["invoices","فاکتور"],["invoice_items","قلم فاکتور"],["products","محصول مرجع"]],entry:"invoices"},
  "taj.missions": {eyebrow:"TAJ / FIELD EXECUTION",title:"میزکار مأموریت میدانی",purpose:"برنامه‌ریزی تور فروش، ترتیب توقف‌ها، اجرای ویزیت و پیگیری بعد از بازدید.",stages:["تعیین هدف، تاریخ و محدوده مأموریت","انتخاب محدوده جغرافیایی و مرزها","چیدن توقف‌ها با مشتری واقعی","اجرای بازدید و پیش‌نویس گزارش","ثبت نتیجه و پیگیری زمان‌دار","مرور مسیر و تأیید مأموریت"],metrics:[["daily_missions","مأموریت روزانه"],["mission_stops","توقف مسیر"],["visit_reports","گزارش ویزیت"]],entry:"daily_missions"},
  "taj.reports": {eyebrow:"TAJ / PERFORMANCE",title:"میزکار تحلیل عملکرد فروش",purpose:"تحلیل KPI ویزیت، فروش، پیگیری و عملکرد منطقه‌ای بدون تغییر داده‌های منبع.",stages:["انتخاب بازه و فیلتر منطقه","محاسبه شاخص‌ها با مخرج معتبر","مقایسه روند و نرخ تبدیل","بررسی استثناها و داده ناقص","رفتن از KPI به رکورد مبنا","تهیه گزارش قابل استناد"],metrics:[["visit_reports","گزارش ویزیت"],["invoices","فاکتور"],["customer_followups","پیگیری"]],entry:"visit_reports",readOnly:true},
  "alfa.accounts": {eyebrow:"ALFA / ACCOUNT MANAGEMENT",title:"میزکار پرونده سازمان‌ها",purpose:"مدیریت هویت سازمان، ذی‌نفعان، وضعیت رابطه و اقدام بعدی.",stages:["جست‌وجو و تطبیق سازمان","تشخیص پرونده تکراری","تکمیل هویت و اشخاص کلیدی","ارزیابی وضعیت و تناسب همکاری","اتصال شواهد و فرصت‌ها","پیش‌نمایش و تأیید پرونده"],metrics:[["alfa_accounts","پرونده سازمان"],["organizations","سازمان مرجع"],["alfa_opportunities","فرصت مرتبط"]],entry:"alfa_accounts"},
  "alfa.opportunities": {eyebrow:"ALFA / OPPORTUNITY PIPELINE",title:"میزکار قیف فرصت تجاری",purpose:"مدیریت فرصت از کشف تا صلاحیت، ارزش‌گذاری، احتمال و نتیجه.",stages:["ثبت منبع و مسئله فرصت","اتصال به سازمان معتبر","احراز نیاز و قدرت تصمیم‌گیری","تخمین ارزش و احتمال مستند","تعیین مرحله و اقدام بعدی","بازبینی و تأیید"],metrics:[["alfa_opportunities","فرصت"],["alfa_accounts","سازمان مرتبط"],["alfa_followups","اقدام بعدی"]],entry:"alfa_opportunities"},
  "alfa.requirements": {eyebrow:"ALFA / NEEDS ASSESSMENT",title:"میزکار نیازسنجی و برآورد مصرف",purpose:"تبدیل درخواست خام به نیاز فنی و تجاری با مقدار، تناوب و مفروضات روشن.",stages:["ثبت درخواست و منبع نیاز","تعیین مشخصات فنی/تجاری","برآورد مقدار و دوره مصرف","ثبت مفروضات و سطح اطمینان","اتصال تأمین‌کننده و شواهد","بازبینی و تأیید"],metrics:[["alfa_requirements","نیاز ثبت‌شده"],["alfa_opportunities","فرصت مرتبط"],["alfa_evidence","شاهد مرتبط"]],entry:"alfa_requirements"},
  "alfa.evidence": {eyebrow:"ALFA / EVIDENCE CONTROL",title:"میزکار اسناد و شواهد",purpose:"ثبت منبع، طبقه‌بندی، راستی‌آزمایی و اتصال شواهد به سازمان یا فرصت.",stages:["ثبت سند و منبع","تعیین صادرکننده و تاریخ","کنترل تکراری و کامل بودن فراداده","ارزیابی اعتبار و تازگی","اتصال به سازمان/فرصت/نیاز","بازبینی و تأیید"],metrics:[["alfa_evidence","سند و شاهد"],["alfa_accounts","پرونده مرتبط"],["alfa_opportunities","فرصت مرتبط"]],entry:"alfa_evidence"},
  "alfa.suppliers": {eyebrow:"ALFA / SUPPLIER NETWORK",title:"میزکار شبکه تأمین‌کنندگان",purpose:"ساخت بانک تأمین‌کننده و ارزیابی هویت، ظرفیت، دسته کالا و شرایط همکاری.",stages:["ثبت هویت و راه ارتباطی","احراز منبع و اعتبار اطلاعات","ثبت دسته کالا و ظرفیت","ثبت محدوده جغرافیایی و شرایط","ارزیابی عملکرد و ریسک","بازبینی و تأیید"],metrics:[["alfa_suppliers","تأمین‌کننده"],["alfa_supplier_quotes","استعلام قیمت"],["alfa_evidence","مدرک احراز"]],entry:"alfa_suppliers"},
  "alfa.quotes": {eyebrow:"ALFA / PROCUREMENT QUOTES",title:"میزکار استعلام و مقایسه قیمت",purpose:"دریافت و مقایسه پیشنهاد تأمین بر اساس قیمت، اعتبار، زمان و شرایط.",stages:["انتخاب نیاز و مشخصات یکسان","انتخاب تأمین‌کنندگان واجد شرایط","ثبت قیمت و واحد قابل مقایسه","ثبت اعتبار، حمل و شرایط پرداخت","مقایسه هزینه کل و ریسک","ثبت نتیجه و مبنای انتخاب"],metrics:[["alfa_supplier_quotes","پیشنهاد قیمت"],["alfa_suppliers","تأمین‌کننده"],["alfa_opportunities","فرصت مرتبط"]],entry:"alfa_supplier_quotes"},
  "alfa.proposals": {eyebrow:"ALFA / COMMERCIAL PROPOSALS",title:"میزکار پیشنهاد تجاری و قرارداد",purpose:"تدوین پیشنهاد نسخه‌دار با دامنه، قیمت، تعهدات، استثناها و کنترل ریسک.",stages:["انتخاب فرصت واجد صلاحیت","تدوین راهکار و دامنه کار","اتصال قیمت و شواهد مبنا","تعریف تعهدات، زمان و استثناها","کنترل حاشیه و ریسک قراردادی","بازبینی و تأیید نسخه"],metrics:[["alfa_proposals","پیشنهاد"],["alfa_contracts","قرارداد"],["alfa_opportunities","فرصت مبنا"]],entry:"alfa_proposals"},
  "alfa.followups": {eyebrow:"ALFA / RELATIONSHIP FOLLOW-UP",title:"میزکار مذاکره و پیگیری",purpose:"ثبت تعاملات، تصمیم‌ها، تعهدات، موانع و اقدام بعدی موعددار.",stages:["مرتب‌سازی صف پیگیری بر اساس موعد","انتخاب سازمان یا فرصت","ثبت کانال و خلاصه تعامل","ثبت نتیجه و تعهدات طرفین","تعیین مسئول، موعد و اولویت","مرور و تأیید پیگیری"],metrics:[["alfa_followups","پیگیری"],["alfa_opportunities","فرصت باز"],["alfa_accounts","سازمان"]],entry:"alfa_followups"},
  "alfa.analytics": {eyebrow:"ALFA / COMMERCIAL INTELLIGENCE",title:"میزکار تحلیل تجاری",purpose:"تحلیل قیف، نرخ تبدیل، ارزش، ماندگاری مرحله و اولویت حساب‌ها.",stages:["انتخاب بازه و فیلتر","محاسبه قیف و نرخ تبدیل","تحلیل زمان ماندگاری در مرحله","رتبه‌بندی حساب‌ها با شواهد","بررسی استثنا و کیفیت داده","استخراج اقدام بعدی"],metrics:[["alfa_pipeline_summary","شاخص قیف"],["alfa_priority_accounts","حساب اولویت‌دار"],["alfa_opportunities","فرصت مبنا"]],entry:"alfa_pipeline_summary",readOnly:true},
  "growth.health": {eyebrow:"GROWTH / HEALTH & ENERGY",title:"میزکار پایش سلامت و انرژی",purpose:"ثبت روند روزانه انرژی، خواب، آب، تحرک و بازیابی؛ بدون تشخیص پزشکی.",stages:["ثبت وضعیت روزانه و زمینه","ثبت خواب و کیفیت استراحت","ثبت انرژی و نشانه‌های بازیابی","ثبت آب و تحرک","مقایسه روند با خط پایه شخصی","بازبینی و انتخاب اقدام کم‌ریسک"],metrics:[["growth_health_logs","ثبت روزانه"],["growth_goals","هدف مرتبط"],["growth_actions","اقدام بازیابی"]],entry:"growth_health_logs"},
  "growth.fitness": {eyebrow:"GROWTH / FITNESS",title:"میزکار تمرین و آمادگی جسمانی",purpose:"برنامه‌ریزی تمرین، ثبت جلسه، بار تمرین و پیگیری پیشرفت.",stages:["تعیین هدف و سطح شروع","برنامه‌ریزی جلسه و نوع تمرین","ثبت ست، تکرار، زمان یا مسافت","ثبت شدت و ریکاوری","مقایسه روند با جلسات قبلی","تنظیم جلسه بعد"],metrics:[["growth_workouts","جلسه تمرین"],["growth_goals","هدف ورزشی"],["growth_health_logs","روند بازیابی"]],entry:"growth_workouts"},
  "growth.routine": {eyebrow:"GROWTH / DAILY EXECUTION",title:"میزکار برنامه روزانه و نظم",purpose:"تبدیل اولویت‌ها به برنامه زمان‌بندی‌شده، وظایف قابل اجرا و جمع‌بندی روز.",stages:["تعیین سه اولویت اصلی روز","تقسیم کار به وظایف کوچک","زمان‌بندی و کنترل ظرفیت","اجرای وظایف و ثبت مانع","بازبینی پیشرفت و کارهای معوق","جمع‌بندی و برنامه فردا"],metrics:[["growth_days","روز برنامه‌ریزی‌شده"],["daily_tasks","وظیفه"],["growth_actions","اقدام"],["daily_missions","مأموریت روزانه"]],entry:"growth_days"},
  "growth.finance": {eyebrow:"GROWTH / PERSONAL FINANCE",title:"میزکار جریان نقدی و پس‌انداز",purpose:"ثبت درآمد و هزینه، بودجه‌بندی، تعهدات و سنجش تحقق هدف پس‌انداز.",stages:["ثبت تراکنش با تاریخ و دسته","تفکیک درآمد، هزینه و انتقال","مرور جریان نقدی دوره","مقایسه بودجه با عملکرد","محاسبه فاصله تا هدف پس‌انداز","تعیین اقدام اصلاحی"],metrics:[["growth_finance_entries","تراکنش"],["growth_goals","هدف مالی"],["organizations","فضای کاری"]],entry:"growth_finance_entries"},
  "growth.habits": {eyebrow:"GROWTH / HABIT SYSTEM",title:"میزکار ساخت و استمرار عادت",purpose:"تعریف عادت با محرک و حداقل رفتار، ثبت روزانه و تحلیل استمرار.",stages:["تعریف رفتار مشخص و کوچک","تعیین محرک و زمان اجرا","تعیین حداقل نسخه عادت","ثبت انجام یا عدم انجام روزانه","تحلیل زنجیره و موانع","تنظیم محرک یا دشواری"],metrics:[["growth_habits","عادت فعال"],["growth_habit_logs","ثبت روزانه"],["growth_goals","هدف مرتبط"]],entry:"growth_habits"},
  "growth.learning": {eyebrow:"GROWTH / LEARNING MISSIONS",title:"میزکار مأموریت یادگیری",purpose:"ساخت مأموریت مهارتی با معیار پذیرش، زمان‌بندی و تأیید مرحله‌ای.",stages:["تعریف مهارت و نتیجه سنجش‌پذیر","تقسیم به مراحل و معیار پذیرش","تعیین زمان شروع و پایان","اجرای مرحله و ارسال برای بررسی","تأیید یا رد همراه علت","محاسبه پیشرفت واقعی"],metrics:[["growth_learning_missions","مأموریت"],["growth_learning_mission_steps","مرحله"],["growth_learning_sessions","جلسه یادگیری"]],entry:"growth_learning_missions"},
  "smart.overview": {eyebrow:"SMART / EXECUTIVE OVERVIEW",title:"نمای کلان مدیریتی",purpose:"نمایش وضعیت چهار ماژول بر اساس شاخص‌های واقعی و قابل ردیابی؛ بدون نوشتن داده.",stages:["خواندن منابع فعال و معتبر","محاسبه شاخص‌های هر ماژول","تفکیک داده خالی از خطای دسترسی","نمایش روند و انحراف","رفتن به منبع هر شاخص"],metrics:[["daily_missions","مأموریت TAJ"],["alfa_opportunities","فرصت ALFA"],["growth_goals","هدف GROWTH"],["operation_events","رویداد عملیاتی"]],entry:"",readOnly:true},
  "smart.cross_analysis": {eyebrow:"SMART / CROSS-MODULE ANALYSIS",title:"تحلیل ارتباط بین ماژول‌ها",purpose:"تحلیل رابطه شاخص‌ها و اثر متقابل عملکرد TAJ، ALFA و GROWTH با ذکر منبع.",stages:["هم‌ترازسازی بازه‌های زمانی","انتخاب شاخص‌های قابل مقایسه","بررسی هم‌حرکتی و تأخیر زمانی","تفکیک همبستگی از علت","نمایش شواهد و محدودیت‌ها","ارجاع به ماژول مالک"],metrics:[["operation_events","رویداد مشترک"],["daily_missions","فعالیت TAJ"],["alfa_opportunities","فرصت ALFA"],["growth_goals","هدف GROWTH"]],entry:"",readOnly:true},
  "smart.risks": {eyebrow:"SMART / RISK RADAR",title:"رادار ریسک و هشدار عملیاتی",purpose:"کشف موعدهای ازدست‌رفته، توقف قیف و افت روند؛ هر هشدار با منبع و شدت.",stages:["خواندن موعدها و وضعیت‌ها","شناسایی تأخیر و رکود","سنجش شدت و اثر","تطبیق با شواهد منبع","تفکیک قطعی از احتمالی","ارجاع به ماژول مالک"],metrics:[["customer_followups","پیگیری TAJ"],["alfa_followups","پیگیری ALFA"],["followup_notifications","اعلان موعد"],["operation_events","شواهد رویداد"]],entry:"",readOnly:true},
  "smart.priorities": {eyebrow:"SMART / PRIORITY QUEUE",title:"صف اولویت و مأموریت‌های SMART",purpose:"تبدیل فرصت‌ها و تعهدهای واقعی به مأموریت‌های اولویت‌دار با معیار اثر، فوریت، وابستگی و ظرفیت؛ داده‌های ماژول مالک بدون تغییر می‌مانند.",stages:["جمع‌آوری اقدام‌ها و موعدهای واقعی","حذف موارد تکراری و بسته‌شده","امتیازدهی شفاف اثر، فوریت، هزینه و اعتماد","کنترل ظرفیت و وابستگی","ساخت مأموریت SMART با مسئول و موعد","ارجاع اقدام تخصصی به ماژول مالک"],metrics:[["customer_followups","اقدام TAJ"],["alfa_followups","اقدام ALFA"],["growth_actions","اقدام GROWTH"],["daily_tasks","وظیفه روزانه"]],entry:"operational_missions",readOnly:false}
};


function renderAlfaOpportunitiesWorkspace(content,module,workflow,results){
 const t=Object.fromEntries(results.map(x=>[x.table,Array.isArray(x.result.rows)?x.result.rows:[]])),os=t.alfa_opportunities||[],as=t.alfa_accounts||[],ev=t.operation_events||[],am=new Map(as.map(a=>[a.id,a]));
 const stages=[["research","تحقیق"],["qualification","ارزیابی"],["proposal","پیشنهاد"],["negotiation","مذاکره"],["won","موفق"],["lost","ناموفق"]],fmt=n=>new Intl.NumberFormat("fa-IR",{maximumFractionDigits:0}).format(Number(n)||0),money=(n,c)=>n==null?"نامشخص":fmt(n)+" "+({TOMAN:"تومان",IRR:"ریال",USD:"دلار",EUR:"یورو"}[c]||c||"");
 const sec=make("section","alfa-opportunities-workspace"),head=make("div","alfa-opportunities-header"),intro=make("div","");
 intro.append(make("span","alfa-kicker","ALFA • OPPORTUNITY INTELLIGENCE"),make("h3","","مرکز فرماندهی فرصت‌های تجاری"),make("p","muted","ترکیب قیف، ارزش وزنی، پرونده فرصت و صف اقدام؛ مبتنی بر داده‌های واقعی."));
 head.append(intro,make("span","alfa-count",fmt(os.length)+" فرصت"));sec.append(head);
 const weightedRows=os.filter(o=>!["won","lost"].includes(o.stage)&&o.estimated_invoice_value!=null),weightedCurrencies=[...new Set(weightedRows.map(o=>o.currency||"بدون ارز"))],weighted=weightedCurrencies.length>1?"چندارزی":fmt(weightedRows.reduce((n,o)=>n+Number(o.estimated_invoice_value||0)*Number(o.probability_percent||0)/100,0))+(weightedCurrencies[0]&&weightedCurrencies[0]!=="بدون ارز"?" "+weightedCurrencies[0]:""),open=os.filter(o=>!["won","lost"].includes(o.stage)).length,late=os.filter(o=>o.next_action_at&&new Date(o.next_action_at)<new Date()&&!["won","lost"].includes(o.stage)).length;
 const mg=make("div","alfa-opportunity-metrics");[[fmt(os.length),"کل فرصت‌ها"],[fmt(open),"فرصت‌های باز"],[weighted,"ارزش وزنی (بدون تبدیل ارز)"],[fmt(late),"اقدام سررسیدگذشته"]].forEach(([v,l])=>{const c=make("article","alfa-opportunity-metric");c.append(make("strong","",v),make("span","",l));mg.append(c);});sec.append(mg);
 const funnel=make("section","alfa-opportunity-funnel");funnel.append(make("h4","","قیف مرحله‌ای"));const fg=make("div","alfa-opportunity-stage-grid");
 stages.forEach(([k,l])=>{const rr=os.filter(o=>o.stage===k),c=make("div","alfa-opportunity-stage-card"),groups={};rr.forEach(o=>{const cur=o.currency||"بدون ارز";groups[cur]=(groups[cur]||0)+(Number(o.estimated_invoice_value)||0);});const totalText=Object.entries(groups).map(([cur,val])=>fmt(val)+(cur==="بدون ارز"?"":" "+cur)).join(" • ");c.append(make("b","",l),make("strong","",fmt(rr.length)),make("small","","فرصت"),make("small","",rr.length?totalText:"بدون رکورد"));fg.append(c);});funnel.append(fg);sec.append(funnel);
 const queue=make("section","alfa-opportunity-queue");queue.append(make("h4","","صف اقدام‌های فوری"));const urgent=os.filter(o=>o.next_action_at&&!["won","lost"].includes(o.stage)).sort((a,b)=>String(a.next_action_at).localeCompare(String(b.next_action_at))).slice(0,8);
 if(urgent.length)urgent.forEach(o=>{const r=make("article","alfa-opportunity-queue-row");r.append(make("b","",o.title||"فرصت بدون عنوان"),make("span","",am.get(o.account_id)?.account_name||"سازمان نامشخص"),make("small","","موعد: "+formatPersianDate(o.next_action_at)));r.addEventListener("click",()=>showOpportunityProfile(o));queue.append(r);});else queue.append(make("p","empty-state","اقدام زمان‌دار بازی وجود ندارد."));sec.append(queue);
 const list=make("section","alfa-opportunity-list"),lh=make("div","alfa-opportunity-list-head");lh.append(make("h4","","پرونده فرصت‌ها"));const search=make("input","");search.type="search";search.placeholder="جست‌وجوی عنوان یا سازمان…";lh.append(search);list.append(lh);const cards=make("div","alfa-opportunity-card-grid");list.append(cards);sec.append(list);
 function showOpportunityProfile(o){let ov=document.querySelector(".alfa-opportunity-overlay");if(!ov){ov=make("div","alfa-opportunity-overlay");document.body.append(ov);}const prev=document.activeElement,close=()=>{ov.classList.remove("is-open");document.body.classList.remove("dialog-open");document.removeEventListener("keydown",ov._keyHandler);prev?.focus?.();};ov.onclick=e=>{if(e.target===ov)close();};document.removeEventListener("keydown",ov._keyHandler);ov._keyHandler=e=>{if(e.key==="Escape")close();};document.addEventListener("keydown",ov._keyHandler);ov.replaceChildren();const d=make("section","alfa-opportunity-dialog");d.setAttribute("role","dialog");d.setAttribute("aria-modal","true");d.setAttribute("aria-label","جزئیات فرصت");d.tabIndex=-1;const a=am.get(o.account_id),top=make("div","alfa-opportunity-dialog-head"),av=make("div","alfa-profile-avatar",String(a?.account_name||"?").split(/\s+/).slice(0,2).map(x=>x[0]).join("")),id=make("div","");id.append(make("span","alfa-kicker","OPPORTUNITY CASEFILE"),make("h3","",""+(o.title||"فرصت بدون عنوان")),make("p","",""+(a?.account_name||"سازمان نامشخص")));const x=make("button","alfa-profile-close","×");x.type="button";x.addEventListener("click",close);top.append(av,id,x);d.append(top);
 const facts=make("div","alfa-profile-facts");[["سازمان",a?.account_name||"—"],["مرحله",stages.find(z=>z[0]===o.stage)?.[1]||o.stage||"—"],["نوع",o.opportunity_type||"—"],["ارزش",money(o.estimated_invoice_value,o.currency)],["احتمال",o.probability_percent==null?"—":fmt(o.probability_percent)+"٪"],["ارزش وزنی",o.estimated_invoice_value==null?"—":money(Number(o.estimated_invoice_value)*Number(o.probability_percent||0)/100,o.currency)],["تصمیم مورد انتظار",formatPersianDate(o.expected_decision_date,false)],["کیفیت شواهد",o.evidence_quality||"—"],["رقیب/تأمین‌کننده فعلی",o.competitor_or_incumbent||"—"],["گام بعدی",o.next_step||"—"],["موعد اقدام",formatPersianDate(o.next_action_at)],["منبع",o.source_url||o.source_reference||"—"],["یادداشت",o.notes||"—"]].forEach(([k,v])=>{const f=make("div","alfa-profile-fact");f.append(make("small","",k),make("span","",String(v)));facts.append(f);});d.append(facts);
 const hist=make("section","alfa-profile-section");hist.append(make("h4","","رویدادهای ثبت‌شده"));const related=ev.filter(e=>e.entity_table==="alfa_opportunities"&&e.entity_id===o.id).sort((a,b)=>String(b.occurred_at||"").localeCompare(String(a.occurred_at||"")));if(related.length)related.forEach(e=>{const q=make("details","alfa-history-item");q.append(make("summary","",formatPersianDate(e.occurred_at)+" • "+(e.event_type||e.stage_key||"رویداد")),make("p","",typeof e.payload==="object"?JSON.stringify(formatNestedDateValues(e.payload)):String(e.payload||"")));hist.append(q);});else hist.append(make("p","empty-state","رویدادی برای این فرصت در منبع بارگذاری‌شده وجود ندارد."));d.append(hist);ov.append(d);ov.classList.add("is-open");document.body.classList.add("dialog-open");d.focus();}
 function draw(){cards.replaceChildren();const q=search.value.trim().toLocaleLowerCase(),filtered=os.filter(o=>!q||String(o.title||"").toLocaleLowerCase().includes(q)||String(am.get(o.account_id)?.account_name||"").toLocaleLowerCase().includes(q));filtered.forEach(o=>{const a=am.get(o.account_id),c=make("button","alfa-opportunity-card");c.type="button";const top=make("div","alfa-opportunity-card-top");top.append(make("span","alfa-opportunity-stage-pill",stages.find(z=>z[0]===o.stage)?.[1]||o.stage||"—"),make("span","alfa-opportunity-probability",fmt(o.probability_percent)+"٪"));c.append(top,make("b","",""+(o.title||"فرصت بدون عنوان")),make("span","",a?.account_name||"سازمان نامشخص"),make("strong","",money(o.estimated_invoice_value,o.currency)),make("small","","اقدام بعدی: "+(o.next_action_at?formatPersianDate(o.next_action_at):"تعیین نشده")));c.addEventListener("click",()=>open(o));cards.append(c);});if(!filtered.length)cards.append(make("p","empty-state",os.length?"نتیجه‌ای برای جست‌وجو پیدا نشد.":"در منابع مجاز هنوز فرصتی ثبت نشده است."));}
 search.addEventListener("input",draw);if(!os.length)sec.append(make("p","empty-state","قیف فعلاً خالی است؛ داده نمونه یا ساختگی نمایش داده نمی‌شود."));content.append(sec);draw();
}

function renderAlfaAdditionalWorkspace(content,module,results){
  const key=module.module_key;
  const rows=Object.fromEntries(results.map(x=>[x.table,Array.isArray(x.result.rows)?x.result.rows:[]]));
  const section=make("section","alfa-module-workspace");
  const heading=make("div","alfa-module-workspace-head");
  const titles={
    "alfa.requirements":["NEEDS & REQUIREMENTS","ماتریس نیاز فنی و تجاری","مقدار، واحد، تناوب، سطح قطعیت و شکاف اطلاعات بر اساس نیازهای ثبت‌شده."],
    "alfa.evidence":["EVIDENCE CHAIN","زنجیره شواهد و اسناد","اتصال هر مدرک به سازمان و فرصت، همراه با وضعیت راستی‌آزمایی و تاریخچه."],
    "alfa.suppliers":["SUPPLIER INTELLIGENCE","مرکز ارزیابی تأمین‌کننده","ظرفیت، احراز، دسته کالا، شرایط تحویل و سابقه استعلام."],
    "alfa.quotes":["QUOTE COMPARISON","مقایسه پیشنهادهای تأمین","مقایسه فقط میان پیشنهادهای هم‌مبنا از نظر محصول، واحد و ارز."],
    "alfa.proposals":["PROPOSAL BUILDER","میزکار پیشنهاد تجاری","مرور نسخه‌های پیشنهاد، ارزش، اعتبار، شروط و قراردادهای متصل."],
    "alfa.followups":["FOLLOW-UP COMMAND","مرکز فرماندهی پیگیری","صف موعددار تعاملات با تفکیک سررسیدگذشته، امروز و آینده."],
    "alfa.analytics":["COMMERCIAL ANALYTICS","داشبورد تحلیل مدیریتی","شاخص‌های قیف، نرخ تبدیل، ارزش وزنی و روند ثبت فرصت‌ها؛ فقط خواندنی."]
  };
  const meta=titles[key];if(!meta)return false;
  heading.append(make("span","alfa-kicker",meta[0]),make("h3","",meta[1]),make("p","",meta[2]));section.append(heading);
  const cardGrid=make("div","alfa-module-card-grid");
  const addCard=(title,main,sub)=>{
    const card=make("article","alfa-module-card");
    card.append(make("small","",title),make("strong","",String(main)),make("span","",sub||""));
    cardGrid.append(card);
  };
  const fmt=n=>new Intl.NumberFormat("fa-IR",{maximumFractionDigits:2}).format(Number(n)||0);
  const money=(n,c)=>n==null?"—":fmt(n)+" "+({TOMAN:"تومان",IRR:"ریال",USD:"دلار",EUR:"یورو"}[c]||c||"");
  const accountMap=new Map((rows.alfa_accounts||[]).map(x=>[x.id,x]));
  const opportunityMap=new Map((rows.alfa_opportunities||[]).map(x=>[x.id,x]));
  if(key==="alfa.requirements"){
    const items=rows.alfa_requirements||[];
    addCard("نیازهای ثبت‌شده",items.length,"رکورد واقعی");
    addCard("فرصت‌های مرتبط",(rows.alfa_opportunities||[]).length,"از منبع مجاز");
    addCard("نیازهای با اطلاعات ناقص",items.filter(x=>!x.estimated_monthly_quantity||!x.unit||!x.delivery_frequency||!x.certainty).length,"بر اساس فیلدهای خالی");
    section.append(cardGrid);
    const list=make("div","alfa-module-record-list");
    items.forEach(item=>{
      const gaps=[];
      if(item.estimated_monthly_quantity==null)gaps.push("مقدار ماهانه");
      if(!item.unit)gaps.push("واحد");
      if(!item.delivery_frequency)gaps.push("تناوب");
      if(!item.product_specification)gaps.push("مشخصات فنی");
      if(!item.certainty)gaps.push("سطح قطعیت");
      const card=make("article","alfa-module-record");
      card.append(make("b","",item.product_category||"نیاز بدون دسته"),make("span","",opportunityMap.get(item.opportunity_id)?.title||"فرصت نامشخص"));
      card.append(make("p","",[(item.product_specification||"مشخصات ثبت نشده"),(item.estimated_monthly_quantity==null?"مقدار نامشخص":fmt(item.estimated_monthly_quantity)+" "+(item.unit||"")), (item.delivery_frequency||"تناوب نامشخص"),("قطعیت: "+(item.certainty||"نامشخص"))].join(" • ")));
      card.append(make("small",gaps.length?"alfa-gap":"alfa-ok",gaps.length?"شکاف اطلاعات: "+gaps.join("، "):"فیلدهای پایه تکمیل شده‌اند."));
      list.append(card);
    });
    if(!items.length)list.append(make("p","empty-state","هنوز نیاز ثبت‌شده‌ای در منبع مجاز وجود ندارد."));
    section.append(list,make("p","alfa-module-note","فیلد منبع مستقل برای هر مقدار در جدول نیازمندی وجود ندارد؛ مفروضات و شکاف‌ها نمایش داده می‌شوند، اما ادعای تأیید منبع بدون رکورد شواهد مرتبط انجام نمی‌شود."));
  }else if(key==="alfa.evidence"){
    const items=rows.alfa_evidence||[];
    addCard("اسناد و شواهد",items.length,"رکورد واقعی");
    addCard("تأییدشده",items.filter(x=>x.verification_status==="verified").length,"وضعیت راستی‌آزمایی");
    addCard("در انتظار بررسی",items.filter(x=>["unverified","partial"].includes(x.verification_status)).length,"نیازمند بازبینی");
    section.append(cardGrid);
    const list=make("div","alfa-module-record-list");
    items.forEach(item=>{
      const card=make("article","alfa-module-record");
      card.append(make("b","",item.title||"مدرک بدون عنوان"),make("span","",item.evidence_type||"نوع نامشخص"));
      card.append(make("p","",["سازمان: "+(accountMap.get(item.account_id)?.account_name||"نامشخص"),"فرصت: "+(opportunityMap.get(item.opportunity_id)?.title||"نامشخص"),"تاریخ: "+formatPersianDate(item.evidence_date,false),"وضعیت: "+(item.verification_status||"ثبت نشده")].join(" • ")));
      card.append(make("small","",item.source_url||item.document_reference||"منبع/شناسه سند ثبت نشده"));
      if(item.evidence_summary)card.append(make("p","",item.evidence_summary));
      list.append(card);
    });
    if(!items.length)list.append(make("p","empty-state","هنوز سند یا شاهدی در منبع مجاز ثبت نشده است."));
    section.append(list);
    section.append(make("p","alfa-module-note","اتصال مستقیم به نیازمندی در ساختار فعلی ستون مستقل ندارد؛ پیوند نیاز از مسیر فرصت مرتبط نمایش داده می‌شود. برای پیوند مستقیم به نیاز، ابتدا باید تغییر ساختار جداگانه بررسی و تأیید شود."));
  }else if(key==="alfa.suppliers"){
    const items=rows.alfa_suppliers||[],quotes=rows.alfa_supplier_quotes||[];
    addCard("تأمین‌کنندگان",items.length,"پرونده ثبت‌شده");
    addCard("احراز تأییدشده",items.filter(x=>x.verification_status==="verified").length,"از کل تأمین‌کنندگان");
    addCard("استعلام‌های متصل",quotes.length,"تاریخچه قیمت");
    section.append(cardGrid);
    const list=make("div","alfa-module-record-list");
    items.forEach(item=>{
      const related=quotes.filter(q=>q.supplier_id===item.id);
      const card=make("article","alfa-module-record");      card.append(make("b","",item.supplier_name||"تأمین‌کننده بدون نام"),make("span","",item.verification_status||"احراز نامشخص"));
      card.append(make("p","",[(item.supplier_type||"نوع نامشخص"),(item.city||"شهر نامشخص"),(Array.isArray(item.product_categories)?item.product_categories.join("، "):"دسته ثبت نشده")].join(" • ")));
      card.append(make("small","", "ظرفیت: "+(item.capacity_notes||"ثبت نشده")+" • شرایط تحویل: "+(item.delivery_terms||"ثبت نشده")+" • استعلام مرتبط: "+fmt(related.length)));
      list.append(card);
    });
    if(!items.length)list.append(make("p","empty-state","هنوز تأمین‌کننده‌ای در منبع مجاز ثبت نشده است."));
    section.append(list,make("p","alfa-module-note","ارزیابی کیفیت مستقل و اتصال مستقیم مدرک به شناسه تأمین‌کننده در ساختار فعلی وجود ندارد؛ وضعیت احراز و مدارک قابل‌دسترسی نمایش داده می‌شود. برای امتیاز کیفیت ساختاریافته، تغییر دیتابیس جداگانه لازم است."));
  }else if(key==="alfa.quotes"){
    const items=rows.alfa_supplier_quotes||[],suppliers=new Map((rows.alfa_suppliers||[]).map(x=>[x.id,x]));
    addCard("پیشنهادهای قیمت",items.length,"رکورد واقعی");
    addCard("تأمین‌کنندگان",suppliers.size,"در فهرست مجاز");
    addCard("پیشنهادهای منقضی",items.filter(x=>x.quote_valid_until&&new Date(x.quote_valid_until+"T23:59:59")<new Date()).length,"بر اساس تاریخ اعتبار");
    section.append(cardGrid);
    const groups=new Map();
    items.forEach(item=>{
      const k=[item.product_or_service||"",item.unit||"",item.currency||""].join("|");
      if(!groups.has(k))groups.set(k,[]);groups.get(k).push(item);
    });
    groups.forEach((group,k)=>{
      const [product,unit,currency]=k.split("|");
      const block=make("section","alfa-quote-group");
      block.append(make("h4","",product+" • "+unit+" • "+currency));
      group.sort((a,b)=>Number(a.unit_price||Infinity)-Number(b.unit_price||Infinity));
      const table=make("div","alfa-quote-table");
      const header=make("div","alfa-quote-row is-head");["تأمین‌کننده","قیمت واحد","MOQ","تحویل","اعتبار","حمل","وضعیت"].forEach(v=>header.append(make("span","",v)));table.append(header);
      group.forEach(q=>{
        const row=make("div","alfa-quote-row");
        [suppliers.get(q.supplier_id)?.supplier_name||"تأمین‌کننده نامشخص",money(q.unit_price,q.currency),q.minimum_order_quantity==null?"—":fmt(q.minimum_order_quantity)+" "+unit,q.lead_time_days==null?"—":fmt(q.lead_time_days)+" روز",formatPersianDate(q.quote_valid_until,false),money(q.shipping_cost,q.currency),q.quote_status||"—"].forEach(v=>row.append(make("span","",String(v))));
        table.append(row);
      });
      block.append(table,make("small","alfa-module-note","مقایسه فقط در همین گروه هم‌واحد و هم‌ارز انجام شده؛ نرخ تبدیل ارز یا هزینه حمل سرشکن‌شده فرض نشده است."));
      section.append(block);
    });
    if(!items.length)section.append(make("p","empty-state","استعلام قیمتی برای مقایسه وجود ندارد."));
    section.append(make("p","alfa-module-note","پیوند مستقیم استعلام به شناسه نیازمندی در جدول فعلی وجود ندارد؛ ارتباط از مسیر فرصت تجاری حفظ می‌شود. مقایسه فقط برای محصول، واحد و ارز یکسان انجام می‌شود."));
  }else if(key==="alfa.proposals"){
    const items=rows.alfa_proposals||[],contracts=rows.alfa_contracts||[];
    addCard("پیشنهادها",items.length,"نسخه‌های ثبت‌شده");
    addCard("قراردادها",contracts.length,"رکورد مرتبط");
    addCard("پیشنهادهای ارسال‌شده",items.filter(x=>x.status==="sent").length,"وضعیت ثبت‌شده");
    section.append(cardGrid);
    const list=make("div","alfa-module-record-list");
    items.slice().sort((a,b)=>String(b.created_at||"").localeCompare(String(a.created_at||""))).forEach(item=>{
      const related=contracts.filter(c=>c.opportunity_id===item.opportunity_id);
      const card=make("article","alfa-module-record");
      card.append(make("b","",item.proposal_code||"پیشنهاد بدون کد"),make("span","",item.status||"وضعیت نامشخص"));
      card.append(make("p","",["فرصت: "+(opportunityMap.get(item.opportunity_id)?.title||"نامشخص"),"ارزش: "+money(item.total_value,item.currency),"اعتبار تا: "+formatPersianDate(item.validity_until,false),"حاشیه سود: "+(item.gross_margin_percent==null?"—":fmt(item.gross_margin_percent)+"٪")].join(" • ")));
      card.append(make("small","", "قراردادهای مرتبط: "+fmt(related.length)+" • ایجاد: "+formatPersianDate(item.created_at)+" • آخرین تغییر: "+formatPersianDate(item.updated_at)));
      if(item.delivery_terms||item.payment_terms)card.append(make("p","",["تحویل: "+(item.delivery_terms||"—"),"پرداخت: "+(item.payment_terms||"—")].join(" • ")));
      list.append(card);
    });
    if(!items.length)list.append(make("p","empty-state","پیشنهادی ثبت نشده است؛ فرم پایین صفحه برای پیش‌نویس جدید در دسترس است."));
    section.append(list);
    section.append(make("p","alfa-module-note","نسخه‌بندی فعلی بر اساس کد پیشنهاد و رکوردهای مستقل متصل به فرصت قابل مشاهده است؛ شماره نسخه خودکار در ساختار دیتابیس موجود نیست."));
  }else if(key==="alfa.followups"){
    const items=(rows.alfa_followups||[]).slice().sort((a,b)=>String(a.next_action_at||"9999").localeCompare(String(b.next_action_at||"9999")));
    const now=new Date(),tehranToday=new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).format(now),overdue=items.filter(x=>x.next_action_at&&new Date(x.next_action_at)<now),today=items.filter(x=>x.next_action_at&&new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).format(new Date(x.next_action_at))===tehranToday);
    addCard("کل پیگیری‌ها",items.length,"ثبت‌شده");
    addCard("سررسیدگذشته",overdue.length,"موعد گذشته");
    addCard("موعد امروز",today.length,"بر اساس زمان دستگاه");
    section.append(cardGrid);
    const list=make("div","alfa-module-record-list");
    items.forEach(item=>{
      const overdueNow=item.next_action_at&&new Date(item.next_action_at)<now;
      const card=make("article","alfa-module-record");
      card.append(make("b","",item.next_action||"پیگیری بدون عنوان"),make("span",overdueNow?"alfa-gap":"",overdueNow?"سررسیدگذشته":(item.next_action_at?formatPersianDate(item.next_action_at):"بدون موعد")));
      card.append(make("p","",["سازمان: "+(accountMap.get(item.account_id)?.account_name||"نامشخص"),"فرصت: "+(opportunityMap.get(item.opportunity_id)?.title||"—"),"مخاطب: "+(item.contact_name||"—"),"کانال: "+(item.channel||"—")].join(" • ")));
      card.append(make("small","", "تعامل: "+formatPersianDate(item.interaction_at)+" • نتیجه: "+(item.outcome||"ثبت نشده")));
      if(item.objection||item.commitment)card.append(make("p","",["مانع: "+(item.objection||"—"),"تعهد: "+(item.commitment||"—")].join(" • ")));
      list.append(card);
    });
    if(!items.length)list.append(make("p","empty-state","پیگیری‌ای ثبت نشده است."));
    section.append(list);
    section.append(make("p","alfa-module-note","اولویت صف از روی موعد واقعی محاسبه می‌شود؛ فیلد اولویت مستقل یا ارسال یادآور خودکار در جدول فعلی وجود ندارد."));
  }else if(key==="alfa.analytics"){
    const opps=rows.alfa_opportunities||[],active=opps.filter(x=>!["won","lost"].includes(x.stage)),won=opps.filter(x=>x.stage==="won").length,lost=opps.filter(x=>x.stage==="lost").length,closed=won+lost;
    const currencies=[...new Set(active.filter(x=>x.estimated_invoice_value!=null).map(x=>x.currency||"بدون ارز"))];
    const weighted=currencies.length>1?"چندارزی":money(active.reduce((sum,x)=>sum+Number(x.estimated_invoice_value||0)*Number(x.probability_percent||0)/100,0),currencies[0]);
    addCard("کل فرصت‌ها",opps.length,"داده واقعی");
    addCard("فرصت‌های باز",active.length,"در قیف");
    addCard("ارزش وزنی",weighted,"بدون تبدیل ارز");
    addCard("نرخ برد",closed?fmt(won/closed*100)+"٪":"—",closed?"برد ÷ فرصت‌های بسته‌شده":"داده بسته‌شده کافی نیست");
    section.append(cardGrid);
    const funnel=make("section","alfa-analytics-block");funnel.append(make("h4","","توزیع مرحله‌ای قیف"));
    const stages=[["research","تحقیق"],["qualification","ارزیابی"],["proposal","پیشنهاد"],["negotiation","مذاکره"],["won","موفق"],["lost","ناموفق"]];
    stages.forEach(([stage,label])=>{
      const n=opps.filter(x=>x.stage===stage).length,row=make("div","alfa-analytics-bar-row");
      row.append(make("span","",label),make("div","alfa-analytics-track"));
      const track=row.querySelector(".alfa-analytics-track"),bar=make("i","");bar.style.width=(opps.length?Math.max(0,n/opps.length*100):0)+"%";track.append(bar);
      row.append(make("b","",fmt(n)));funnel.append(row);
    });
    section.append(funnel);
    const months=new Map();
    opps.forEach(x=>{if(!x.created_at)return;const d=new Date(x.created_at);if(Number.isNaN(d.getTime()))return;const k=new Intl.DateTimeFormat("fa-IR-u-ca-persian",{timeZone:"Asia/Tehran",year:"numeric",month:"long"}).format(d);months.set(k,(months.get(k)||0)+1);});
    const trend=make("section","alfa-analytics-block");trend.append(make("h4","","روند ایجاد فرصت‌ها بر اساس تاریخ ثبت"));
    if(months.size){const max=Math.max(...months.values(),1);[...months.entries()].sort((a,b)=>a[0].localeCompare(b[0])).slice(-6).forEach(([month,n])=>{const row=make("div","alfa-analytics-bar-row");row.append(make("span","",month),make("div","alfa-analytics-track"));const bar=make("i","");bar.style.width=(n/max*100)+"%";row.querySelector(".alfa-analytics-track").append(bar);row.append(make("b","",fmt(n)));trend.append(row);});}
    else trend.append(make("p","empty-state","داده تاریخ‌دار کافی برای محاسبه روند وجود ندارد."));
    section.append(trend);
    const priority=make("section","alfa-analytics-block");priority.append(make("h4","","حساب‌های اولویت‌دار"));
    const priorityRows=rows.alfa_priority_accounts||[];
    priorityRows.slice().sort((a,b)=>Number(b.priority_score||0)-Number(a.priority_score||0)).slice(0,10).forEach(x=>{const row=make("div","alfa-module-record");row.append(make("b","",x.account_name||"حساب بدون نام"),make("span","", "امتیاز "+fmt(x.priority_score)));row.append(make("small","",[(x.city||"شهر نامشخص"),(x.contact_status||"وضعیت نامشخص"),(x.next_action_at?formatPersianDate(x.next_action_at):"بدون موعد")].join(" • ")));priority.append(row);});
    if(!priorityRows.length)priority.append(make("p","empty-state","حساب اولویت‌داری در منبع مجاز برنگشته است."));
    section.append(priority);
    section.append(make("p","alfa-module-note","این نما فقط خواندنی است. نرخ برد فقط از فرصت‌های بسته‌شده محاسبه می‌شود؛ ارزش‌های چندارزی با هم جمع نمی‌شوند. روند بر اساس created_at رکوردهاست."));
  }
  content.append(section);
  return true;
}


function renderTajReportsWorkspace(content,module,workflow,results){
  const fmt=n=>new Intl.NumberFormat("fa-IR",{maximumFractionDigits:0}).format(Number(n)||0);
  const rows=Object.fromEntries(results.map(item=>[item.table,Array.isArray(item.result.rows)?item.result.rows:[]]));
  const cafes=rows.cafes||[],visits=rows.visit_reports||[],invoices=rows.invoices||[],followups=rows.customer_followups||[],missions=rows.daily_missions||[],territories=rows.territories||[];
  const cafeMap=new Map(cafes.map(x=>[x.id,x]));
  const toDate=value=>{const d=value?new Date(value):null;return d&&!Number.isNaN(d.getTime())?d:null;};
  const dayKey=value=>{const d=toDate(value);return d?new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).format(d):"";};
  const labelDate=value=>{const d=toDate(value);return d?new Intl.DateTimeFormat("fa-IR-u-ca-persian",{timeZone:"Asia/Tehran",day:"numeric",month:"short"}).format(d):"—";};
  const root=make("section","taj-reports-workspace");
  const head=make("div","taj-reports-head");
  head.append(make("span","eyebrow","TAJ • SALES INTELLIGENCE"),make("h3","","داشبورد عملکرد فروش"),make("p","muted","شاخص‌ها از سوابق واقعی و در محدوده دسترسی حساب محاسبه می‌شوند؛ داده ناقص به‌عنوان صفر نمایش داده نمی‌شود."));
  root.append(head);
  const filters=make("div","taj-reports-filters");
  const range=make("div","taj-report-range");
  const periods=[["7","۷ روز"],["30","۳۰ روز"],["90","۹۰ روز"],["all","کل دوره"]];
  let activeRange="30",activeTerritory="";
  const territorySelect=make("select","taj-report-territory");
  territorySelect.append(new Option("همه محدوده‌ها",""));
  territories.slice().sort((a,b)=>String(a.name||"").localeCompare(String(b.name||""),"fa")).forEach(t=>territorySelect.append(new Option(t.name||"محدوده",t.id)));
  filters.append(range,territorySelect);root.append(filters);
  const kpis=make("div","taj-report-kpis");
  const chartGrid=make("div","taj-report-chart-grid");
  const trendDetails=make("details","taj-report-details");
  const territoryDetails=make("details","taj-report-details");
  const activityDetails=make("details","taj-report-details");
  trendDetails.open=false;territoryDetails.open=false;activityDetails.open=false;
  trendDetails.append(make("summary","","روند روزانه ویزیت‌ها"));
  territoryDetails.append(make("summary","","عملکرد محدوده‌ها و وضعیت همکاری"));
  activityDetails.append(make("summary","","آخرین فاکتورها و فعالیت‌های فروش"));
  root.append(kpis,chartGrid,trendDetails,territoryDetails,activityDetails);
  const metric=(label,value,sub,kind="")=>{
    const card=make("article","taj-report-kpi "+kind);
    card.append(make("small","",label),make("strong","",String(value)),make("span","",sub||""));
    return card;
  };
  const barRow=(label,value,max,detail)=>{
    const row=make("div","taj-report-bar-row");
    row.append(make("span","taj-report-bar-label",label),make("div","taj-report-bar-track"));
    const fill=make("i","");fill.style.width=(max?Math.max(0,Math.min(100,value/max*100)):0)+"%";
    row.querySelector(".taj-report-bar-track").append(fill);
    row.append(make("b","",String(fmt(value))),make("small","",detail||""));
    return row;
  };
  const render=()=>{
    const now=new Date();
    const cutoff=activeRange==="all"?null:new Date(now.getTime()-Number(activeRange)*86400000);
    const cafeAllowed=cafe=>!activeTerritory||cafe?.territory_id===activeTerritory;
    const inRange=value=>{const d=toDate(value);return !!d&&(!cutoff||d>=cutoff);};
    const scopedVisits=visits.filter(v=>inRange(v.created_at)&&cafeAllowed({territory_id:v.territory_id||cafeMap.get(v.cafe_id)?.territory_id}));
    const scopedInvoices=invoices.filter(v=>inRange(v.issue_date||v.created_at)&&cafeAllowed(cafeMap.get(v.cafe_id)));
    const scopedFollowups=followups.filter(v=>inRange(v.created_at||v.due_at)&&cafeAllowed(cafeMap.get(v.cafe_id)));
    const openFollowups=scopedFollowups.filter(v=>!["completed","cancelled","closed"].includes(String(v.status||"").toLowerCase()));
    const overdue=openFollowups.filter(v=>{const d=toDate(v.due_at);return d&&d<now;});
    const currencies=[...new Set(scopedInvoices.map(v=>v.currency).filter(Boolean))];
    const revenue=currencies.length>1?"چندارزی":currencies.length===1?new Intl.NumberFormat("fa-IR").format(scopedInvoices.reduce((s,v)=>s+Number(v.total||0),0))+" "+currencies[0]:"—";
    const visitsLabel=scopedVisits.length?fmt(scopedVisits.length):"—";
    kpis.replaceChildren(
      metric("گزارش ویزیت",visitsLabel,scopedVisits.length?"رکورد قابل مشاهده":"داده‌ای در این بازه نیست"),
      metric("فاکتور صادرشده",scopedInvoices.length?fmt(scopedInvoices.length):"—",scopedInvoices.length?"فاکتورهای این بازه":"بدون رکورد"),
      metric("مبلغ فروش",revenue,currencies.length>1?"جمع چند ارز محاسبه نمی‌شود":scopedInvoices.length?"بر اساس مبلغ فاکتور":"بدون داده مالی"),
      metric("پیگیری باز",openFollowups.length?fmt(openFollowups.length):"—",overdue.length?fmt(overdue.length)+" مورد معوق":"بدون پیگیری معوق",overdue.length?"is-warning":"")
    );
    chartGrid.replaceChildren();
    const trend=make("section","taj-report-chart-card");
    trend.append(make("h4","","تعداد ویزیت در ۷ روز اخیر"));
    const dayItems=[];
    for(let i=6;i>=0;i--){const d=new Date(now.getTime()-i*86400000);dayItems.push({key:dayKey(d.toISOString()),label:labelDate(d.toISOString()),count:0});}
    const dayMap=new Map(dayItems.map(x=>[x.key,x]));
    scopedVisits.forEach(v=>{const key=dayKey(v.created_at);if(dayMap.has(key))dayMap.get(key).count++;});
    const maxVisit=Math.max(1,...dayItems.map(x=>x.count));
    dayItems.forEach(x=>trend.append(barRow(x.label,x.count,maxVisit,"")));
    if(!scopedVisits.length)trend.append(make("p","empty-state","برای این بازه و محدوده، گزارش ویزیت قابل‌مشاهده‌ای وجود ندارد."));
    chartGrid.append(trend);
    const funnel=make("section","taj-report-chart-card");
    funnel.append(make("h4","","وضعیت همکاری در گزارش‌ها"));
    const statuses=[["active","همکار"],["prospect","در حال بررسی"],["not_interested","فعلاً نامناسب"],["needs_followup","نیازمند پیگیری"]];
    const statusRows=statuses.map(([key,label])=>({key,label,count:scopedVisits.filter(v=>v.cooperation_status===key).length}));
    const maxStatus=Math.max(1,...statusRows.map(x=>x.count));
    statusRows.forEach(x=>funnel.append(barRow(x.label,x.count,maxStatus,"")));
    if(!scopedVisits.length)funnel.append(make("p","empty-state","هنوز وضعیت همکاری قابل محاسبه نیست."));
    chartGrid.append(funnel);
    trendDetails.replaceChildren(make("summary","","روند روزانه ویزیت‌ها"));
    dayItems.forEach(x=>trendDetails.append(barRow(x.label,x.count,maxVisit,"")));
    territoryDetails.replaceChildren(make("summary","","عملکرد محدوده‌ها و وضعیت همکاری"));
    const territoryCounts=new Map();
    scopedVisits.forEach(v=>{const name=v.territory_name_snapshot||territories.find(t=>t.id===v.territory_id)?.name||cafeMap.get(v.cafe_id)?.neighborhood||"محدوده نامشخص";territoryCounts.set(name,(territoryCounts.get(name)||0)+1);});
    const top=[...territoryCounts.entries()].sort((a,b)=>b[1]-a[1]).slice(0,8);
    if(top.length){const max=Math.max(1,...top.map(x=>x[1]));top.forEach(([name,count])=>territoryDetails.append(barRow(name,count,max,"ویزیت")));}else territoryDetails.append(make("p","empty-state","داده منطقه‌ای کافی وجود ندارد."));
    activityDetails.replaceChildren(make("summary","","آخرین فعالیت‌ها"));
    const activity=scopedInvoices.map(v=>({kind:"فاکتور",title:"فاکتور "+(v.invoice_number||""),detail:(v.customer_name_snapshot||"مشتری")+" • "+new Intl.NumberFormat("fa-IR").format(Number(v.total||0))+" "+(v.currency||""),date:v.created_at||v.issue_date}))
      .sort((a,b)=>(toDate(b.date)?.getTime()||0)-(toDate(a.date)?.getTime()||0)).slice(0,10);
    if(activity.length){activity.forEach(item=>{const row=make("article","taj-report-timeline-item");row.append(make("span","taj-report-timeline-kind",item.kind),make("b","",item.title),make("p","",item.detail),make("small","",formatPersianDate(item.date,true)));activityDetails.append(row);});}
    else activityDetails.append(make("p","empty-state","فعالیتی در بازه انتخاب‌شده وجود ندارد."));
  };
  periods.forEach(([value,label])=>{const b=make("button","taj-report-range-button"+(value===activeRange?" is-active":""),label);b.type="button";b.addEventListener("click",()=>{activeRange=value;range.querySelectorAll("button").forEach(x=>x.classList.toggle("is-active",x.dataset.range===value));render();});b.dataset.range=value;range.append(b);});
  territorySelect.addEventListener("change",()=>{activeTerritory=territorySelect.value;render();});
  render();
  content.append(root);
}
function renderMissionProgressAnalytics(section,rows){
  const operational=rows.operational_missions||[],requirements=rows.mission_requirements||[];
  const daily=rows.daily_missions||[],stops=rows.mission_stops||[];
  const learning=rows.growth_learning_missions||[],learningSteps=rows.growth_learning_mission_steps||[];
  const records=[];
  operational.forEach(m=>{
    const req=requirements.filter(x=>x.operational_mission_id===m.id);
    const done=req.filter(x=>x.is_completed===true).length;
    const measurable=req.length>0;
    const pct=measurable?Math.round(done/req.length*100):(m.status==="completed"?100:null);
    records.push({id:m.id,title:m.title||"مأموریت عملیاتی",family:"مأموریت عملیاتی",pct,done,total:req.length,status:m.status});
  });
  daily.forEach(m=>{
    const ss=stops.filter(x=>x.mission_id===m.id),done=ss.filter(x=>x.status==="visited").length;
    const pct=ss.length?Math.round(done/ss.length*100):(m.status==="completed"?100:null);
    records.push({id:m.id,title:m.territory_name_snapshot||"مأموریت میدانی",family:"مأموریت میدانی",pct,done,total:ss.length,status:m.status});
  });
  learning.forEach(m=>{
    const ss=learningSteps.filter(x=>x.mission_id===m.id),done=ss.filter(x=>x.status==="accepted").length;
    const pct=ss.length?Math.round(done/ss.length*100):(m.status==="completed"?100:null);
    records.push({id:m.id,title:m.title||"مأموریت یادگیری",family:"یادگیری",pct,done,total:ss.length,status:m.status});
  });
  if(!records.length)return;
  const measured=records.filter(x=>x.pct!==null),average=measured.length?Math.round(measured.reduce((n,x)=>n+x.pct,0)/measured.length):null;
  const completed=records.filter(x=>x.pct===100).length;
  const block=make("section","mission-progress-analytics");
  block.append(make("h4","","تحلیل یکپارچه پیشرفت مأموریت‌ها"));
  const summary=make("div","mission-progress-summary");
  [[String(records.length),"کل مأموریت‌ها"],[average===null?"—":average+"٪","میانگین پیشرفت قابل‌محاسبه"],[String(completed),"تکمیل‌شده"]].forEach(([v,l])=>{
    const card=make("article","mission-progress-stat");card.append(make("strong","",v),make("span","",l));summary.append(card);
  });
  block.append(summary);
  const familyCounts=[["مأموریت عملیاتی",operational.length],["مأموریت میدانی",daily.length],["یادگیری",learning.length]].filter(x=>x[1]);
  const family=make("div","mission-progress-family");
  familyCounts.forEach(([label,n])=>family.append(make("span","",label+" • "+n)));
  block.append(family);
  const list=make("div","mission-progress-list");
  records.slice().sort((a,b)=>(a.pct??-1)-(b.pct??-1)).slice(0,20).forEach(item=>{
    const row=make("article","mission-progress-row"),top=make("div","mission-progress-row-head");
    top.append(make("b","",item.title),make("span","",item.pct===null?"بدون معیار درصد":item.pct+"٪"));
    const track=make("div","mission-progress-track"),fill=make("i","");
    fill.style.width=(item.pct===null?0:item.pct)+"%";track.append(fill);
    row.append(top,make("small","",item.family+" • "+(item.total?item.done+" از "+item.total+" مرحله":"پیشرفت مرحله‌ای ثبت نشده")),track);
    list.append(row);
  });
  block.append(list);
  block.append(make("p","mission-progress-note","محاسبه فقط از مراحل تأییدشده، توقف‌های ویزیت‌شده و معیارهای ثبت‌شده انجام می‌شود. برای مأموریتی که مرحله یا توقف ندارد، درصد ساختگی نمایش داده نمی‌شود."));
  section.append(block);
}
function renderNotificationCenter(content,module,results){
  if(content.querySelector(".module-notification-center"))return;
  const item=results.find(result=>result.table==="notifications");
  if(!item)return;
  const rootKey=String(module.module_key||"").split(".")[0];
  const rows=(item.result.rows||[]).filter(row=>rootKey==="smart"||!row.source_module||row.source_module===rootKey||String(row.source_module).startsWith(rootKey+".")||row.source_module===module.module_key)
    .sort((a,b)=>String(b.scheduled_at||b.created_at||"").localeCompare(String(a.scheduled_at||a.created_at||"")));
  const section=make("section","module-notification-center");
  section.dataset.moduleKey=module.module_key;
  const pending=rows.filter(row=>!row.is_read&&!row.is_dismissed);
  section.append(make("h3","","یادآورها و اعلان‌های عملیاتی"));
  section.append(make("p","message","یادآوری شروع مأموریت، سررسید و پیگیری از زمان‌بند مرکزی سامانه دریافت می‌شود. این بخش فقط اعلان‌های واقعی قابل‌دسترسی با RLS را نمایش می‌دهد."));
  const metrics=make("div","notification-summary");
  metrics.append(make("strong","",new Intl.NumberFormat("fa-IR").format(pending.length)),make("span","","اعلان باز"),make("small","",new Intl.NumberFormat("fa-IR").format(rows.length)+" اعلان قابل مشاهده"));
  section.append(metrics);
  if(item.result.error){
    section.append(make("p","workflow-read-warning","منبع اعلان‌ها در دسترس نیست: "+item.result.error));
  }else if(!rows.length){
    section.append(make("p","empty-state","در حال حاضر اعلان یا یادآور قابل مشاهده‌ای برای این ماژول وجود ندارد."));
  }else{
    const list=make("div","notification-card-list");
    rows.slice(0,30).forEach(row=>{
      const card=make("article","notification-card");
      const stateLabel=row.is_read?"خوانده‌شده":row.is_dismissed?"بسته‌شده":row.delivery_status==="queued"?"در صف ارسال":row.delivery_status==="sent"?"ارسال‌شده":row.delivery_status==="in_app"?"اعلان داخل برنامه":"باز";
      const sourceKey=String(row.source_module||"").split(".")[0];
      const moduleLabel=({taj:"TAJ",alfa:"ALFA",growth:"GROWTH",smart:"SMART"})[sourceKey]||sourceKey.toUpperCase()||"SMART";
      card.append(make("small","notification-card-module",moduleLabel));
      card.append(make("div","notification-card-head",row.title||"اعلان عملیاتی"),make("span","notification-card-state",stateLabel));
      if(row.body)card.append(make("p","",row.body));
      const when=row.scheduled_at||row.created_at;
      card.append(make("small","",(when?formatPersianDate(when,true):"زمان نامشخص")+" • "+(row.notification_type||"اعلان")));
      if(row.record_id&&String(row.record_type||"").includes("operational_mission")){
        const action=make("button","primary notification-card-action","برو به تکمیل و ثبت گزارش مأموریت");
        action.type="button";action.addEventListener("click",()=>openMissionHub("missions",row.record_id));
        card.append(action);
      }
      list.append(card);
    });
    section.append(list);
    if(rows.length>30)section.append(make("small","data-meta","۳۰ اعلان اخیر نمایش داده شده‌اند."));
  }
  content.append(section);
}

function renderExecutionReportWorkspace(content,module,results){
  if(content.querySelector(".operation-event-workspace"))return;
  const rows=Object.fromEntries(results.map(item=>[item.table,Array.isArray(item.result.rows)?item.result.rows:[]]));
  const rootKey=String(module.module_key||"").split(".")[0];
  const missions=(rows.operational_missions||[]).filter(row=>!row.source_module||row.source_module===rootKey||String(row.source_module).startsWith(rootKey+".")||row.source_submodule===module.module_key);
  const organizations=rows.organizations||[];
  const orgIds=[...new Set(organizations.map(row=>row.id).filter(Boolean))];
  const orgId=orgIds.length===1?orgIds[0]:null;
  const source=results.find(item=>item.table==="operation_events");
  const section=make("section","operational-workspace operation-event-workspace");
  section.dataset.operationRole="execution-report";
  section.append(make("h3","","ثبت گزارش اجرا، نتیجه و اقدام بعدی"));
  section.append(make("p","message","این بخش برای ثبت پیشرفت واقعی، مانع، نتیجه و اقدام بعدی هر مأموریت است. گزارش فقط پس از پیش‌نمایش و تأیید نهایی ثبت می‌شود."));
  if(!missions.length)section.append(make("p","workflow-read-warning","هنوز مأموریت ثبت‌شده‌ای برای انتخاب وجود ندارد؛ ابتدا از بخش «برنامه‌ریزی و مأموریت‌های اجرایی» یک مأموریت بساز."));
  if(!orgId)section.append(make("p","workflow-read-warning","سازمان مجاز از نشست و RLS قابل دریافت نیست؛ ثبت گزارش تا دریافت سازمان معتبر قفل است."));
  if(source?.result?.error)section.append(make("p","workflow-read-warning","منبع سوابق رویداد در دسترس نیست؛ فرم فقط برای مشاهده ساختار نمایش داده می‌شود."));
  const missionControls=make("section","mission-lifecycle-controls");
  missionControls.append(make("h4","","کنترل چرخه مأموریت"));
  const lifecycleSelect=make("select","");lifecycleSelect.name="mission_lifecycle_select";lifecycleSelect.append(new Option("انتخاب مأموریت…",""));
  missions.forEach(row=>lifecycleSelect.append(new Option((row.title||"مأموریت")+" — "+(row.status||"نامشخص"),row.id)));
  missionControls.append(make("label","form-field","مأموریت فعال"),lifecycleSelect);
  const lifecyclePreview=make("pre","operational-preview hidden","");
  const startPreview=make("button","ghost","پیش‌نمایش شروع مأموریت");startPreview.type="button";
  const startConfirm=make("button","primary","تأیید شروع و فعال‌سازی زمان‌سنج");startConfirm.type="button";startConfirm.disabled=true;
  const outcome=make("select","");outcome.name="mission_outcome";outcome.append(new Option("نتیجه نهایی…",""),new Option("تکمیل موفق و بستن","success"),new Option("ناموفق؛ نیازمند پیگیری","failure_followup"),new Option("ناموفق؛ بستن نهایی","failure_closed"));
  const explanation=make("textarea","");explanation.name="mission_completion_explanation";explanation.rows=3;explanation.placeholder="نتیجه واقعی، علت عدم موفقیت یا شرح تعیین تکلیف را بنویس…";
  const completionPreview=make("button","ghost","پیش‌نمایش تعیین تکلیف نهایی");completionPreview.type="button";
  const completionConfirm=make("button","primary","تأیید نهایی و بستن چرخه مأموریت");completionConfirm.type="button";completionConfirm.disabled=true;
  const lifecycleMessage=make("p","message","");
  missionControls.append(startPreview,startConfirm,make("label","form-field","نتیجه مأموریت"),outcome,make("label","form-field","شرح نتیجه"),explanation,completionPreview,lifecycleMessage,lifecyclePreview,completionConfirm);
  let startDraft=null,completionDraft=null;
  const selectedMission=()=>missions.find(row=>row.id===lifecycleSelect.value);
  startPreview.addEventListener("click",()=>{
    const row=selectedMission();if(!row){lifecycleMessage.textContent="ابتدا مأموریت واقعی را انتخاب کن.";return;}
    if(["completed","cancelled","needs_followup"].includes(row.status)){lifecycleMessage.textContent="این مأموریت قبلاً تعیین تکلیف شده است؛ شروع مجدد خودکار مجاز نیست.";return;}
    startDraft={id:row.id,status:"in_progress",started_at:new Date().toISOString()};
    lifecyclePreview.textContent="مأموریت: "+(row.title||row.id)+"\nوضعیت فعلی: "+(row.status||"نامشخص")+"\nوضعیت پیشنهادی: در حال اجرا\nزمان شروع: "+formatPersianDate(startDraft.started_at,true)+"\nبا تأیید، زمان‌سنج فعال و رویداد شروع در سامانه اعلان ثبت می‌شود.";
    lifecyclePreview.classList.remove("hidden");startConfirm.disabled=false;lifecycleMessage.textContent="پیش‌نمایش شروع آماده است؛ هنوز تغییری ثبت نشده.";
  });
  startConfirm.addEventListener("click",async()=>{
    if(!startDraft)return;startConfirm.disabled=true;startPreview.disabled=true;lifecycleMessage.textContent="در حال فعال‌سازی مأموریت…";
    try{
      await api({action:"write",module_key:module.module_key,table:"operational_missions",operation:"update",filters:{id:startDraft.id},record:{status:"in_progress",started_at:startDraft.started_at},confirm_final_write:true});
      const check=await api({action:"read",module_key:module.module_key,table:"operational_missions",filters:{id:startDraft.id},limit:1});
      if(check.rows?.[0]?.status!=="in_progress")throw new Error("وضعیت شروع از پایگاه داده بازخوانی نشد.");
      lifecycleMessage.textContent="مأموریت شروع شد و وضعیت آن بازخوانی شد.";workspaceRestoreSuppressedFor=module.module_key;await openModule(module);
    }catch(error){lifecycleMessage.textContent="شروع مأموریت ناموفق بود: "+error.message;startConfirm.disabled=false;startPreview.disabled=false;}
  });
  completionPreview.addEventListener("click",()=>{
    const row=selectedMission();if(!row||!outcome.value||explanation.value.trim().length<3){lifecycleMessage.textContent="مأموریت، نتیجه و شرح واقعی حداقل سه‌حرفی الزامی است.";return;}
    if(["completed","cancelled"].includes(row.status)){lifecycleMessage.textContent="این مأموریت قبلاً بسته شده است.";return;}
    if(outcome.value==="failure_followup"&&!row.follow_up_at){lifecycleMessage.textContent="برای مسیر نیازمند پیگیری، ابتدا در فرم مأموریت «موعد پیگیری بعدی» را ثبت کن تا یادآور واقعی ساخته شود.";return;}
    completionDraft={id:row.id,outcome:outcome.value,explanation:explanation.value.trim()};
    const outcomeLabel=outcome.value==="success"?"تکمیل موفق و بستن":outcome.value==="failure_closed"?"ناموفق؛ بستن نهایی":"ناموفق؛ نیازمند پیگیری";
    lifecyclePreview.textContent="مأموریت: "+(row.title||row.id)+"\nنتیجه: "+outcomeLabel+"\nشرح تعیین تکلیف: "+completionDraft.explanation+"\nاین اقدام وضعیت مأموریت را نهایی می‌کند و اعلان مرتبط را فعال می‌سازد.";
    lifecyclePreview.classList.remove("hidden");completionConfirm.disabled=false;lifecycleMessage.textContent="پیش‌نمایش تعیین تکلیف آماده است؛ هنوز تغییری ثبت نشده.";
  });
  completionConfirm.addEventListener("click",async()=>{
    if(!completionDraft)return;completionConfirm.disabled=true;completionPreview.disabled=true;lifecycleMessage.textContent="در حال تعیین تکلیف نهایی…";
    try{
      const rpcName=completionDraft.outcome==="failure_closed"?"mission_hub_close_failed":"mission_hub_confirm_completion";
      const rpcArgs=completionDraft.outcome==="failure_closed"
        ? {p_mission_id:completionDraft.id,p_explanation:completionDraft.explanation,p_confirm:true}
        : {p_mission_id:completionDraft.id,p_outcome:completionDraft.outcome==="failure_followup"?"failure":completionDraft.outcome,p_explanation:completionDraft.explanation,p_confirm:true};
      const {data,error}=await supabase.rpc(rpcName,rpcArgs);
      if(error)throw error;
      const expected=completionDraft.outcome==="failure_followup"?"needs_followup":"completed";
      const check=await api({action:"read",module_key:module.module_key,table:"operational_missions",filters:{id:completionDraft.id},limit:1});
      if(check.rows?.[0]?.status!==expected)throw new Error("وضعیت نهایی مأموریت بازخوانی و تأیید نشد.");
      lifecycleMessage.textContent="تعیین تکلیف نهایی ثبت شد و وضعیت از پایگاه داده بازخوانی شد.";workspaceRestoreSuppressedFor=module.module_key;await openModule(module);
    }catch(error){lifecycleMessage.textContent="تعیین تکلیف ناموفق بود: "+error.message;completionConfirm.disabled=false;completionPreview.disabled=false;}
  });
  section.append(missionControls);
  const form=make("form","operational-form operation-event-form");
  const addSelect=(key,label,options,required=true)=>{
    const wrap=make("label","form-field");wrap.append(make("span","",label));
    const input=make("select","");input.name=key;input.required=required;input.append(new Option("انتخاب…",""));
    options.forEach(([value,title])=>input.append(new Option(title,value)));
    wrap.append(input);form.append(wrap);return input;
  };
  const mission=addSelect("operation_id","مأموریت مرتبط",missions.map(row=>[row.id,row.title||row.source_submodule||"مأموریت"]));
  const stage=addSelect("stage_key","مرحله اجرا",[["planning","برنامه‌ریزی"],["execution","اجرا"],["review","بازبینی"],["handoff","تحویل"],["closure","تعیین تکلیف نهایی"]]);
  const eventType=addSelect("event_type","نوع گزارش",[["progress_update","گزارش پیشرفت"],["blocker","ثبت مانع"],["result_recorded","ثبت نتیجه"],["followup_required","نیازمند پیگیری"],["completion","تکمیل مأموریت"]]);
  const status=addSelect("result_status","وضعیت نتیجه",[["recorded","ثبت‌شده"],["succeeded","موفق"],["failed","ناموفق"],["cancelled","لغوشده"]]);
  const summaryWrap=make("label","form-field");summaryWrap.append(make("span","","شرح اتفاق، کار انجام‌شده یا نتیجه"));
  const summary=make("textarea","");summary.name="summary";summary.rows=4;summary.required=true;summaryWrap.append(summary);form.append(summaryWrap);
  const nextWrap=make("label","form-field");nextWrap.append(make("span","","اقدام بعدی / مانع باقی‌مانده"));
  const nextAction=make("textarea","");nextAction.name="next_action";nextAction.rows=2;nextWrap.append(nextAction);form.append(nextWrap);
  const dueWrap=make("label","form-field");dueWrap.append(make("span","","موعد اقدام بعدی — شمسی، تهران"));
  const due=createJalaliDateInput("datetime-local","");due.name="next_action_at";dueWrap.append(due);form.append(dueWrap);
  const preview=make("pre","operational-preview hidden","");
  const message=make("p","message","");
  const review=make("button","ghost","پیش‌نمایش گزارش اجرا");review.type="submit";
  const confirm=make("button","primary","تأیید نهایی و ثبت گزارش");confirm.type="button";confirm.disabled=true;
  form.append(review,message,preview,confirm);
  let pending=null;
  form.addEventListener("submit",event=>{
    event.preventDefault();
    if(!orgId||!mission.value||!summary.value.trim()){message.textContent="سازمان، مأموریت و شرح گزارش الزامی است؛ مأموریت واقعی را انتخاب کن.";return;}
    let dueIso=null;
    try{if(due.value.trim())dueIso=parseJalaliDateInput(due,"datetime-local");}
    catch(error){message.textContent=error.message;return;}
    pending={organization_id:orgId,operation_id:mission.value,stage_key:stage.value,event_type:eventType.value,result_status:status.value,payload:{summary:summary.value.trim(),next_action:nextAction.value.trim()||null,next_action_at:dueIso,reported_at:new Date().toISOString()}};
    preview.textContent=JSON.stringify({...pending,reported_at:formatPersianDate(pending.payload.reported_at,true),payload:{...pending.payload,next_action_at:dueIso?formatPersianDate(dueIso,true):null}},null,2);
    preview.classList.remove("hidden");
    confirm.disabled=!!source?.result?.error;
    message.textContent=confirm.disabled?"پیش‌نمایش آماده است؛ ثبت تا رفع خطای منبع رویداد قفل است.":"پیش‌نمایش آماده است؛ هنوز گزارشی ثبت نشده است.";
  });
  confirm.addEventListener("click",async()=>{
    if(!pending||confirm.disabled)return;
    confirm.disabled=true;review.disabled=true;message.textContent="در حال ثبت و بازخوانی گزارش…";
    try{
      const saved=await api({action:"event",module_key:module.module_key,organization_id:pending.organization_id,operation_id:pending.operation_id,stage_key:pending.stage_key,event_type:pending.event_type,result_status:pending.result_status,payload:pending.payload});
      if(!saved.saved||!saved.event?.id)throw new Error("شناسه رویداد از API دریافت نشد.");
      const check=await api({action:"read",module_key:module.module_key,table:"operation_events",filters:{id:saved.event.id},limit:1});
      if(!check.rows?.some(row=>row.id===saved.event.id))throw new Error("بازخوانی گزارش ثبت‌شده تأیید نشد.");
      message.textContent="گزارش اجرا ثبت و با همان شناسه بازخوانی شد.";
      workspaceRestoreSuppressedFor=module.module_key;
      await openModule(module);
    }catch(error){message.textContent="ثبت گزارش ناموفق بود: "+error.message;confirm.disabled=false;review.disabled=false;}
  });
  section.append(form);
  content.append(section);
}


function renderGrowthDomainWorkspace(content,module,results){
  const key=module.module_key;
  if(!key.startsWith("growth.")||key==="growth.learning")return;
  const rows=Object.fromEntries(results.map(x=>[x.table,Array.isArray(x.result.rows)?x.result.rows:[]]));
  const section=make("section","growth-domain-workspace");
  section.dataset.moduleKey=key;
  const titles={
    "growth.health":["GROWTH / WELLBEING","پایش روزانه سلامت و انرژی","ثبت و مرور روند شخصی؛ این نما ابزار ثبت و مشاهده است، نه تشخیص پزشکی."],
    "growth.fitness":["GROWTH / TRAINING","میزکار تمرین و آمادگی جسمانی","برنامه، جلسات انجام‌شده، بار تمرین و روند استمرار."],
    "growth.routine":["GROWTH / DAILY EXECUTION","مرکز اجرای برنامه روزانه","اولویت‌ها، کارهای زمان‌دار، اقدامات و جمع‌بندی روز."],
    "growth.finance":["GROWTH / CASH FLOW","داشبورد جریان نقدی شخصی","درآمد و هزینه به تفکیک ارز؛ مبالغ چندارزی با هم جمع نمی‌شوند."],
    "growth.habits":["GROWTH / HABIT SYSTEM","مرکز پایش عادت‌ها","ثبت روزانه، استمرار هفتگی و شناسایی عادت‌های متوقف‌شده."]
  };
  const meta=titles[key];if(!meta)return;
  const head=make("div","growth-domain-head");
  head.append(make("span","growth-domain-eyebrow",meta[0]),make("h3","",meta[1]),make("p","",meta[2]));
  section.append(head);
  const grid=make("div","growth-domain-metrics");
  const addMetric=(label,value,note)=>{const card=make("article","growth-domain-metric");card.append(make("small","",label),make("strong","",String(value)),make("span","",note||"داده قابل‌مشاهده"));grid.append(card);};
  const fmt=n=>new Intl.NumberFormat("fa-IR",{maximumFractionDigits:1}).format(Number(n)||0);
  const now=new Date();
  const dayKey=value=>{const d=value?new Date(value):null;return d&&!Number.isNaN(d.getTime())?new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).format(d):"";};
  const today=dayKey(now),weekAgo=new Date(now.getTime()-7*86400000);
  const inWeek=value=>{const d=value?new Date(value):null;return d&&!Number.isNaN(d.getTime())&&d>=weekAgo&&d<=now;};
  const latest=(items,field)=>items.slice().sort((a,b)=>String(b[field]||"").localeCompare(String(a[field]||"")))[0]||null;
  if(key==="growth.health"){
    const logs=rows.growth_health_logs||[],goals=rows.growth_goals||[];
    const todayLog=logs.find(x=>dayKey(x.log_date)===today)||latest(logs,"log_date");
    const week=logs.filter(x=>inWeek(x.log_date));
    const avg=field=>{const values=week.filter(x=>x[field]!==null&&x[field]!==undefined&&x[field]!=="").map(x=>Number(x[field])).filter(Number.isFinite);return values.length?fmt(values.reduce((a,b)=>a+b,0)/values.length):"—";};
    addMetric("ثبت‌های روزانه",logs.length,"رکورد سلامت");
    addMetric("میانگین انرژی",avg("energy_score"),"از ۱۰ • هفت روز اخیر");
    addMetric("میانگین خواب",avg("sleep_hours"),"ساعت • هفت روز اخیر");
    addMetric("هدف‌های مرتبط",goals.filter(x=>x.area==="health"&&x.status==="active").length,"هدف فعال");    section.append(grid);
    const panel=make("div","growth-domain-detail");
    panel.append(make("h4","","آخرین ثبت قابل‌مشاهده"));
    panel.append(make("p","",todayLog?["تاریخ: "+formatPersianDate(todayLog.log_date,false),"انرژی: "+(todayLog.energy_score??"—"),"خواب: "+(todayLog.sleep_hours??"—")+" ساعت","آب: "+(todayLog.water_ml??"—")+" میلی‌لیتر"].join(" • "):"هنوز ثبت روزانه‌ای وجود ندارد."));
    if(todayLog?.notes)panel.append(make("small","",todayLog.notes));
    section.append(panel);
  }else if(key==="growth.fitness"){
    const workouts=rows.growth_workouts||[],goals=(rows.growth_goals||[]).filter(x=>x.area==="fitness");
    const week=workouts.filter(x=>inWeek(x.workout_date||x.created_at));
    const minutes=week.reduce((n,x)=>n+Number(x.duration_minutes||0),0);
    const recent=latest(workouts,"workout_date");
    addMetric("کل جلسات",workouts.length,"جلسه ثبت‌شده");
    addMetric("جلسات این هفته",week.length,"۷ روز اخیر");
    addMetric("زمان تمرین",fmt(minutes),"دقیقه • ۷ روز اخیر");
    addMetric("هدف ورزشی",goals.length,"هدف ثبت‌شده");
    section.append(grid);
    const list=make("div","growth-domain-records");list.append(make("h4","","آخرین جلسات تمرین"));
    workouts.slice().sort((a,b)=>String(b.workout_date||"").localeCompare(String(a.workout_date||""))).slice(0,6).forEach(x=>list.append(make("article","growth-domain-record",((x.workout_type||"تمرین")+" • "+formatPersianDate(x.workout_date,false)+" • "+(x.duration_minutes?fmt(x.duration_minutes)+" دقیقه":"مدت ثبت نشده")))));
    if(!recent)list.append(make("p","empty-state","هنوز جلسه تمرینی ثبت نشده است."));
    section.append(list);
  }else if(key==="growth.routine"){
    const days=rows.growth_days||[],tasks=rows.daily_tasks||[],actions=rows.growth_actions||[];
    const todayDay=days.find(x=>dayKey(x.growth_date)===today)||latest(days,"growth_date");
    const todayTasks=tasks.filter(x=>dayKey(x.scheduled_at||x.due_at||x.created_at)===today);
    const done=todayTasks.filter(x=>["completed","done","closed"].includes(String(x.status||"").toLowerCase())).length+actions.filter(x=>todayDay&&x.growth_day_id===todayDay.id&&x.is_completed===true).length;
    addMetric("روزهای برنامه‌ریزی‌شده",days.length,"سوابق برنامه");
    addMetric("کارهای امروز",todayTasks.length,"از جدول وظایف");
    addMetric("تکمیل امروز",done,"وظیفه/اقدام انجام‌شده");
    addMetric("اقدام‌های ثبت‌شده",actions.length,"جزئیات برنامه");
    section.append(grid);
    const panel=make("div","growth-domain-detail");
    panel.append(make("h4","","وضعیت برنامه امروز"));
    panel.append(make("p","",todayDay?("برنامه: "+(todayDay.title||"روز برنامه‌ریزی‌شده")+" • پیشرفت ثبت‌شده: "+(todayDay.daily_progress_percent??"—")+"٪ • وضعیت: "+(todayDay.status||"نامشخص")):"برای امروز هنوز برنامه‌ای ثبت نشده است."));
    if(todayTasks.length)todayTasks.slice(0,8).forEach(x=>panel.append(make("small","growth-domain-task",(x.title||"وظیفه")+" • "+(x.status||"وضعیت نامشخص"))));
    section.append(panel);
  }else if(key==="growth.finance"){
    const entries=rows.growth_finance_entries||[],goals=(rows.growth_goals||[]).filter(x=>x.area==="finance");
    const currencies=[...new Set(entries.map(x=>x.currency||"بدون ارز"))];
    currencies.forEach(currency=>{
      const group=entries.filter(x=>(x.currency||"بدون ارز")===currency);
      const income=group.filter(x=>x.entry_type==="income").reduce((n,x)=>n+Number(x.amount||0),0);
      const expense=group.filter(x=>x.entry_type==="expense").reduce((n,x)=>n+Number(x.amount||0),0);
      const label=({TOMAN:"تومان",IRR:"ریال",USD:"دلار",EUR:"یورو"})[currency]||currency;
      addMetric("خالص جریان نقدی • "+label,fmt(income-expense),"درآمد "+fmt(income)+" − هزینه "+fmt(expense));
    });
    addMetric("ثبت‌های مالی",entries.length,"تراکنش");
    addMetric("هدف‌های مالی",goals.length,"هدف ثبت‌شده");
    section.append(grid);
    const categories=new Map();
    entries.filter(x=>x.entry_type==="expense").forEach(x=>{const k=(x.currency||"بدون ارز")+" • "+(x.category||"بدون دسته");categories.set(k,(categories.get(k)||0)+Number(x.amount||0));});
    const panel=make("div","growth-domain-detail");panel.append(make("h4","","بیشترین دسته‌های هزینه"));
    [...categories.entries()].sort((a,b)=>b[1]-a[1]).slice(0,5).forEach(([k,v])=>panel.append(make("p","",k+" • "+fmt(v))));
    if(!categories.size)panel.append(make("p","empty-state","هزینه دسته‌بندی‌شده‌ای برای تحلیل وجود ندارد."));
    section.append(panel,make("p","growth-domain-note","مانده حساب بانکی یا بدهی از این جدول قابل استنتاج نیست؛ فقط تراکنش‌هایی که در این ماژول ثبت شده‌اند تحلیل می‌شوند."));
  }else if(key==="growth.habits"){
    const habits=rows.growth_habits||[],logs=rows.growth_habit_logs||[];
    const week=logs.filter(x=>inWeek(x.log_date));
    const completed=week.filter(x=>["completed","done","success","done_successfully"].includes(String(x.status||"").toLowerCase()));
    const active=habits.filter(x=>x.is_active!==false);
    addMetric("عادت‌های فعال",active.length,"در فهرست");
    addMetric("ثبت‌های هفتگی",week.length,"هفت روز اخیر");
    addMetric("انجام‌شده",completed.length,"از ثبت‌های هفتگی");
    addMetric("نرخ انجام",week.length?fmt(completed.length/week.length*100)+"٪":"—","فقط با ثبت‌های موجود");
    section.append(grid);
    const byHabit=new Map(habits.map(x=>[x.id,{habit:x,total:0,done:0}]));
    week.forEach(x=>{const item=byHabit.get(x.habit_id);if(item){item.total++;if(["completed","done","success","done_successfully"].includes(String(x.status||"").toLowerCase()))item.done++;}});
    const list=make("div","growth-domain-records");list.append(make("h4","","استمرار عادت‌ها در هفت روز اخیر"));
    [...byHabit.values()].forEach(x=>list.append(make("article","growth-domain-record",(x.habit.name||"عادت")+" • "+x.done+" از "+x.total+" ثبت موفق")));
    if(!habits.length)list.append(make("p","empty-state","هنوز عادتی تعریف نشده است."));
    section.append(list);
  }
  content.append(section);
}

function openMissionCompletionDialog(mission,module){
  if(mission.deadline_at){
    const tehranKey=value=>new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).format(new Date(value));
    if(tehranKey(mission.deadline_at)>tehranKey(new Date())){
      showMessage("این مأموریت برای روز دیگری برنامه‌ریزی شده است و در تاریخ مقرر فعال می‌شود.");
      return;
    }
  }
  document.getElementById("ad-mission-completion-dialog")?.remove();
  const dialog=make("dialog","mission-completion-dialog");dialog.id="ad-mission-completion-dialog";dialog.dir="rtl";
  const shell=make("section","mission-completion-shell");
  const head=make("header","mission-completion-head");
  head.append(make("div","","گزارش انجام مأموریت"),make("button","ghost","بستن"));head.lastChild.type="button";head.lastChild.addEventListener("click",()=>dialog.close());
  shell.append(head);
  shell.append(make("h3","",mission.title||"مأموریت عملیاتی"));
  const moduleName=({taj:"TAJ",alfa:"ALFA",growth:"GROWTH",smart:"SMART"})[String(mission.source_module||"").split(".")[0]]||String(mission.source_module||"").toUpperCase();
  shell.append(make("p","mission-completion-meta","ماژول "+moduleName+" • موعد: "+(mission.deadline_at?formatPersianDate(mission.deadline_at,false):"ثبت نشده")+" • ثبت‌کننده: "+(state.session?.user?.email||"مدیر")));
  if(mission.description)shell.append(make("p","mission-completion-description",mission.description));
  const reportWrap=make("label","mission-completion-field");reportWrap.append(make("span","","گزارش: شرح کاری که شخصاً انجام دادی، نتیجه و شواهد"));
  const report=make("textarea","");report.name="mission_completion_report";report.rows=6;report.required=true;report.placeholder="گزارش واقعی اجرای مأموریت را بنویس…";reportWrap.append(report);shell.append(reportWrap);
  const missionDraftKey="alfa-dragon-mission-completion-draft:"+String(state.session?.user?.id||"anonymous")+":"+module.module_key+":"+mission.id;
  let restoredMissionDraft=false;
  try{
    const saved=JSON.parse(localStorage.getItem(missionDraftKey)||"null");
    if(saved?.text){report.value=saved.text;restoredMissionDraft=true;}
  }catch(_){}
  let missionDraftTimer=null;
  let missionDraftFinalized=false;
  const missionDraftEvents=new AbortController();
  const writeMissionDraft=()=>{
    if(missionDraftTimer)clearTimeout(missionDraftTimer);
    try{
      if(missionDraftFinalized){localStorage.removeItem(missionDraftKey);return;}
      if(report.value.trim())localStorage.setItem(missionDraftKey,JSON.stringify({text:report.value,updated_at:new Date().toISOString()}));
      else localStorage.removeItem(missionDraftKey);
    }catch(error){console.warn("Mission report draft could not be saved",error);}
  };
  const persistMissionDraft=()=>{
    if(missionDraftTimer)clearTimeout(missionDraftTimer);
    missionDraftTimer=setTimeout(writeMissionDraft,200);
  };
  report.addEventListener("input",persistMissionDraft,{signal:missionDraftEvents.signal});
  document.addEventListener("visibilitychange",()=>{if(document.visibilityState==="hidden")writeMissionDraft();},{signal:missionDraftEvents.signal});
  window.addEventListener("pagehide",writeMissionDraft,{signal:missionDraftEvents.signal});
  dialog.addEventListener("close",()=>{writeMissionDraft();missionDraftEvents.abort();},{once:true});
  const preview=make("pre","mission-completion-preview hidden","");
  const message=make("p","message",restoredMissionDraft?"پیش‌نویس گزارش مأموریت بازیابی شد؛ با ادامه نوشتن خودکار ذخیره می‌شود.":"گزارش فقط پس از پیش‌نمایش و تأیید نهایی ثبت می‌شود.");
  const actions=make("div","mission-completion-actions");
  const previewButton=make("button","ghost","پیش‌نمایش گزارش");previewButton.type="button";
  const confirm=make("button","primary","تأیید نهایی و ثبت گزارش");confirm.type="button";confirm.disabled=true;
  actions.append(previewButton,confirm);shell.append(preview,message,actions);dialog.append(shell);document.body.append(dialog);
  previewButton.addEventListener("click",()=>{
    if(report.value.trim().length<3){message.textContent="گزارش واقعی حداقل سه حرف داشته باشد.";return;}
    preview.textContent="مأموریت: "+(mission.title||mission.id)+"\nماژول: "+moduleName+"\nثبت‌کننده: "+(state.session?.user?.email||"مدیر")+"\nگزارش: "+report.value.trim()+"\n\nبا تأیید، گزارش و وضعیت تکمیل مأموریت در یک تراکنش ثبت می‌شوند.";
    preview.classList.remove("hidden");confirm.disabled=false;message.textContent="پیش‌نمایش آماده است؛ هنوز چیزی ذخیره نشده.";
  });
  confirm.addEventListener("click",async()=>{
    if(confirm.disabled||report.value.trim().length<3)return;
    confirm.disabled=true;previewButton.disabled=true;message.textContent="در حال ثبت اتمیک گزارش و تکمیل مأموریت…";
    try{
      const {data,error}=await supabase.rpc("mission_hub_complete_with_report",{p_mission_id:mission.id,p_report_text:report.value.trim(),p_confirm:true});
      if(error)throw error;
      if(!data?.saved||!data?.event_id)throw new Error("شناسه گزارش ثبت‌شده دریافت نشد.");
      const [missionCheck,eventCheck]=await Promise.all([
        api({action:"read",module_key:"smart.priorities",table:"operational_missions",filters:{id:mission.id},limit:1}),
        api({action:"read",module_key:"smart.priorities",table:"operation_events",filters:{id:data.event_id},limit:1})
      ]);
      if(missionCheck.rows?.[0]?.status!=="completed"||!eventCheck.rows?.[0])throw new Error("بازخوانی گزارش یا وضعیت تکمیل مأموریت تأیید نشد.");
      message.textContent="گزارش از طرف حساب مدیر ثبت و تکمیل مأموریت از پایگاه داده تأیید شد.";
      showMessage("گزارش مأموریت ثبت شد و وضعیت آن تکمیل‌شده است.");
      missionDraftFinalized=true;localStorage.removeItem(missionDraftKey);workspaceRestoreSuppressedFor=module.module_key;dialog.close();dialog.remove();await openModule(module);
    }catch(error){message.textContent="ثبت گزارش ناموفق بود: "+error.message;confirm.disabled=false;previewButton.disabled=false;}
  });
  if(typeof dialog.showModal==="function")dialog.showModal();else dialog.setAttribute("open","");
}
function renderSmartInsightsWorkspace(content,module,results){
  if(!module.module_key.startsWith("smart."))return;
  const key=module.module_key;
  const rows=Object.fromEntries(results.map(x=>[x.table,Array.isArray(x.result.rows)?x.result.rows:[]]));
  const section=make("section","smart-insights-workspace");
  section.dataset.moduleKey=key;
  const titles={
    "smart.overview":["SMART / EXECUTIVE INTELLIGENCE","نمای مدیریتی چهار ماژول","شاخص‌های زنده و مسیر رسیدن از عدد به رکورد مبنا."],
    "smart.cross_analysis":["SMART / CROSS-MODULE INTELLIGENCE","تحلیل جریان کار بین ماژول‌ها","مقایسه خروجی‌های عملیاتی؛ هم‌زمانی داده به‌معنای رابطه علّی نیست."],
    "smart.risks":["SMART / RISK RADAR","رادار ریسک و موعدهای ازدست‌رفته","فقط مواردی نمایش داده می‌شوند که از تاریخ و وضعیت واقعی رکورد قابل اثبات باشند."],
    "smart.priorities":["SMART / PRIORITY QUEUE","صف اقدام‌های اولویت‌دار","مرتب‌سازی زمان‌محور با ذکر منبع؛ اقدام تخصصی در ماژول مالک انجام می‌شود."]
  };
  const meta=titles[key];if(!meta)return;  const head=make("div","smart-insights-head");head.append(make("span","smart-insights-eyebrow",meta[0]),make("h3","",meta[1]),make("p","",meta[2]));section.append(head);
  const fmt=n=>new Intl.NumberFormat("fa-IR",{maximumFractionDigits:1}).format(Number(n)||0);
  const now=new Date(),dayKey=value=>{const d=value?new Date(value):null;return d&&!Number.isNaN(d.getTime())?new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).format(d):"";};
  const metrics=make("div","smart-insights-metrics");
  const metric=(label,value,note)=>{const c=make("article","smart-insights-metric");c.append(make("small","",label),make("strong","",String(value)),make("span","",note||"داده زنده"));metrics.append(c);};
  const openStatus=x=>!["completed","cancelled","closed","won","lost","terminated"].includes(String(x.status||"").toLowerCase());
  const overdue=(date,status)=>date&&new Date(date)<now&&openStatus({status});
  const riskItems=[];
  (rows.customer_followups||[]).filter(x=>overdue(x.due_at,x.status)).forEach(x=>riskItems.push({source:"TAJ CRM",title:x.title||"پیگیری مشتری",date:x.due_at,owner:"taj.crm",detail:x.details||"پیگیری موعدگذشته"}));
  (rows.alfa_followups||[]).filter(x=>overdue(x.next_action_at,"open")).forEach(x=>riskItems.push({source:"ALFA",title:x.next_action||"اقدام بعدی مذاکره",date:x.next_action_at,owner:"alfa.followups",detail:x.outcome||x.objection||"پیگیری موعدگذشته"}));
  (rows.operational_missions||[]).filter(x=>overdue(x.deadline_at,x.status)).forEach(x=>riskItems.push({source:"مأموریت",title:x.title||"مأموریت عملیاتی",date:x.deadline_at,owner:x.source_submodule||"smart.priorities",detail:x.description||"مهلت مأموریت گذشته است.",mission:x}));
  (rows.growth_goals||[]).filter(x=>x.target_date&&dayKey(x.target_date)<dayKey(now)&&String(x.status||"active")!=="completed").forEach(x=>riskItems.push({source:"GROWTH",title:x.title||"هدف رشد",date:x.target_date,owner:"growth.routine",detail:"تاریخ هدف گذشته و وضعیت تکمیل نشده است."}));
  if(key==="smart.overview"){
    const activeOpps=(rows.alfa_opportunities||[]).filter(x=>!["won","lost"].includes(String(x.stage||"").toLowerCase()));
    const activeGoals=(rows.growth_goals||[]).filter(x=>x.status==="active");
    const openFollowups=riskItems.filter(x=>x.source==="TAJ CRM"||x.source==="ALFA").length;
    metric("مأموریت‌های TAJ",(rows.daily_missions||[]).length,"از داده‌های مجاز");
    metric("مشتریان TAJ",(rows.cafes||[]).length,"پرونده‌های قابل‌مشاهده");
    metric("فرصت‌های باز ALFA",activeOpps.length,"وضعیت غیرنهایی");
    metric("هدف‌های فعال GROWTH",activeGoals.length,"هدف‌های ثبت‌شده");
    metric("پیگیری‌های معوق",openFollowups,"از تاریخ‌های واقعی");
    section.append(metrics);
    const latestRows=results.flatMap(x=>(x.result.rows||[]).map(r=>r.updated_at||r.created_at||r.occurred_at||r.created_on).filter(Boolean));
    const latestDate=latestRows.map(x=>new Date(x)).filter(x=>!Number.isNaN(x.getTime())).sort((a,b)=>b-a)[0];
    section.append(make("p","smart-insights-note",latestDate?"آخرین زمان ثبت/به‌روزرسانی قابل‌مشاهده: "+formatPersianDate(latestDate.toISOString(),true):"زمان ثبت قابل‌مقایسه‌ای در داده‌های فعلی برنگشته است."));
  }else if(key==="smart.cross_analysis"){
    const visits=(rows.daily_missions||[]).length+(rows.mission_stops||[]).filter(x=>x.status==="visited").length;
    const opportunities=(rows.alfa_opportunities||[]).length;
    const growthActions=(rows.growth_actions||[]).length;
    const goals=(rows.growth_goals||[]).length;
    metric("فعالیت میدانی TAJ",visits,"مأموریت + توقف ویزیت‌شده");
    metric("فرصت‌های ALFA",opportunities,"کل فرصت‌های قابل‌مشاهده");
    metric("اقدام‌های GROWTH",growthActions,"اقدام‌های ثبت‌شده");
    metric("هدف‌های GROWTH",goals,"هدف‌های قابل‌مشاهده");
    section.append(metrics);
    const events=rows.operation_events||[];
    const byModule=new Map();events.forEach(x=>{const k=x.module_key||"نامشخص";byModule.set(k,(byModule.get(k)||0)+1);});
    const panel=make("div","smart-insights-detail");panel.append(make("h4","","توزیع رویدادهای ثبت‌شده بر اساس ماژول"));
    [...byModule.entries()].sort((a,b)=>b[1]-a[1]).forEach(([k,v])=>panel.append(make("p","",k+" • "+fmt(v)+" رویداد")));
    if(!events.length)panel.append(make("p","empty-state","رویداد مشترک کافی برای مقایسه در دسترس نیست."));
    section.append(panel,make("p","smart-insights-note","این اعداد مقایسه حجم فعالیت‌اند، نه نرخ تبدیل یا رابطه علّی. برای محاسبه نرخ‌ها باید شناسه‌ها و بازه‌های زمانی هم‌تراز باشند."));
  }else if(key==="smart.risks"){
    metric("کل موارد نیازمند بررسی",riskItems.length,"بر اساس موعد و وضعیت");
    metric("پیگیری مشتری معوق",riskItems.filter(x=>x.source==="TAJ CRM").length,"TAJ CRM");
    metric("پیگیری تجاری معوق",riskItems.filter(x=>x.source==="ALFA").length,"ALFA");
    metric("مأموریت/هدف معوق",riskItems.filter(x=>x.source==="مأموریت"||x.source==="GROWTH").length,"عملیات و رشد");
    section.append(metrics);
    const list=make("div","smart-insights-risk-list");
    riskItems.sort((a,b)=>String(a.date).localeCompare(String(b.date))).forEach(item=>{
      const card=make("article","smart-insights-risk-card");
      card.append(make("div","smart-insights-risk-head",item.source+" • "+formatPersianDate(item.date,true)),make("b","",item.title),make("p","",item.detail));
      const button=make("button","ghost smart-insights-open","بازکردن ماژول مالک");button.type="button";button.addEventListener("click",()=>{const target=state.modules.find(x=>x.module_key===item.owner);if(target)openModule(target);else showMessage("ماژول مالک این رکورد در رجیستری فعال نیست.");});
      card.append(button);list.append(card);
    });
    if(!riskItems.length)list.append(make("p","empty-state","بر اساس داده‌های فعلی، موعد معوقِ قابل‌اثباتی پیدا نشد."));
    section.append(list);
  }else if(key==="smart.priorities"){
    const items=riskItems.map(x=>({...x,priority:100,reason:"موعد گذشته"}));
    (rows.customer_followups||[]).filter(x=>x.due_at&&dayKey(x.due_at)===dayKey(now)&&openStatus(x)).forEach(x=>items.push({source:"TAJ CRM",title:x.title||"پیگیری امروز",date:x.due_at,owner:"taj.crm",detail:x.details||"",priority:80,reason:"موعد امروز"}));
    (rows.alfa_followups||[]).filter(x=>x.next_action_at&&dayKey(x.next_action_at)===dayKey(now)).forEach(x=>items.push({source:"ALFA",title:x.next_action||"اقدام امروز",date:x.next_action_at,owner:"alfa.followups",detail:x.outcome||"",priority:80,reason:"موعد امروز"}));
    (rows.operational_missions||[]).filter(x=>x.deadline_at&&openStatus(x)).forEach(x=>{if(!items.some(item=>item.mission?.id===x.id)){const missionDay=dayKey(x.deadline_at),todayKey=dayKey(now),priority=missionDay<todayKey?100:missionDay===todayKey?80:60;items.push({source:({taj:"TAJ",alfa:"ALFA",growth:"GROWTH",smart:"SMART"})[String(x.source_module||"").split(".")[0]]||String(x.source_module||"SMART").toUpperCase(),title:x.title||"مأموریت برنامه‌ریزی‌شده",date:x.deadline_at,owner:x.source_submodule||"smart.priorities",detail:x.description||"",priority,reason:priority===100?"موعد گذشته":priority===80?"موعد امروز":"موعد آینده",mission:x});}});
    items.sort((a,b)=>b.priority-a.priority||String(a.date).localeCompare(String(b.date)));
    metric("اقدام‌های اولویت‌دار",items.length,"موعدگذشته و امروز");
    metric("فوریت بحرانی",items.filter(x=>x.priority===100).length,"موعد گذشته");
    metric("موعد امروز",items.filter(x=>x.priority===80).length,"نیازمند اقدام");
    metric("موعد آینده",items.filter(x=>x.priority===60).length,"برنامه‌ریزی‌شده");
    metric("مأموریت‌های SMART", (rows.operational_missions||[]).filter(x=>x.source_module==="smart"||x.source_submodule==="smart.priorities").length,"در صف اجرا");
    section.append(metrics);
    const list=make("div","smart-insights-priority-list");
    items.slice(0,20).forEach(item=>{
      const card=make("article","smart-insights-priority-card");
      card.append(make("span","smart-insights-priority-score","فوریت "+item.priority),make("b","",item.title),make("small","",item.source+" • "+item.reason+" • "+formatPersianDate(item.date,true)));
      if(item.detail)card.append(make("p","smart-insights-priority-detail",item.detail));
      const missionDue=!item.mission||!item.mission.deadline_at||dayKey(item.mission.deadline_at)<=dayKey(now);
      const button=make("button",item.mission?"primary smart-insights-open":"ghost smart-insights-open",item.mission?(missionDue?"انجام مأموریت":"برنامه‌ریزی‌شده"):"ارجاع به ماژول مالک");button.type="button";button.disabled=!!item.mission&&!missionDue;button.addEventListener("click",()=>{if(item.mission){if(!missionDue)return;openMissionCompletionDialog(item.mission,module);return;}const target=state.modules.find(x=>x.module_key===item.owner);if(target)openModule(target);});
      card.append(button);list.append(card);
    });
    if(!items.length)list.append(make("p","empty-state","اقدام موعددار فوری برای صف اولویت‌ها وجود ندارد."));
    section.append(list,make("p","smart-insights-note","امتیاز فقط فوریت زمانی را نشان می‌دهد؛ اثر مالی، هزینه اجرا و اعتماد به داده تا وقتی فیلد معتبر ندارند، وارد امتیاز نشده‌اند."));
  }
  content.append(section);
  if(key==="smart.priorities"&&state.focusMissionId){const mission=(rows.operational_missions||[]).find(x=>x.id===state.focusMissionId);state.focusMissionId=null;if(mission)openMissionCompletionDialog(mission,module);else showMessage("مأموریت موردنظر در فهرست مجاز این سازمان پیدا نشد.");}
}

function renderOperationalCockpit(content,module,workflow,results){
  const cfg=DOMAIN_WORKSPACE_CONFIG[module.module_key];
  if(!cfg)return;
  const rows=Object.fromEntries(results.map(item=>[item.table,Array.isArray(item.result.rows)?item.result.rows:[]]));
  const section=make("section","domain-operational-cockpit");
  section.dataset.moduleKey=module.module_key;
  const head=make("div","domain-cockpit-head");
  head.append(make("span","domain-cockpit-eyebrow",cfg.eyebrow),make("h3","",""+cfg.title),make("p","",cfg.purpose));
  const status=make("span","domain-cockpit-mode",cfg.readOnly||workflow.write_policy==="read_only"?"تحلیل و مشاهده":"گردش کار با ثبت تأییدمحور");
  head.append(status);section.append(head);
  const metricGrid=make("div","domain-cockpit-metrics");
  cfg.metrics.forEach(([table,label])=>{
    const item=results.find(x=>x.table===table);
    const count=item&&!item.result.error?item.result.total_count??item.result.rows?.length??0:null;
    const card=make("article","domain-cockpit-metric");
    card.append(make("strong","",count===null?"—":new Intl.NumberFormat("fa-IR").format(count)),make("span","",label),make("small","",item?.result.error?"خطای خواندن":item?"داده زنده":"منبع در این گردش کار تعریف نشده"));
    metricGrid.append(card);
  });
  section.append(metricGrid);
  renderMissionProgressAnalytics(section,rows);
  const metricValues=cfg.metrics.map(([table,label])=>{
    const item=results.find(x=>x.table===table);
    const count=item&&!item.result.error?(item.result.total_count??item.result.rows?.length??0):null;
    return {table,label,count,error:!!item?.result.error};
  });
  const metricDetails=make("details","domain-cockpit-visuals");
  metricDetails.append(make("summary","","مقایسه شاخص‌های واقعی"));
  const validMetrics=metricValues.filter(x=>x.count!==null);
  const maxMetric=Math.max(1,...validMetrics.map(x=>x.count));
  validMetrics.forEach(item=>{
    const row=make("div","domain-cockpit-visual-row");
    row.append(make("span","",item.label),make("div","domain-cockpit-visual-track"));
    const fill=make("i","");fill.style.width=(item.count/maxMetric*100)+"%";
    row.querySelector(".domain-cockpit-visual-track").append(fill);
    row.append(make("b","",new Intl.NumberFormat("fa-IR").format(item.count)));
    metricDetails.append(row);
  });
  if(!validMetrics.length)metricDetails.append(make("p","empty-state","شاخص قابل‌محاسبه در منابع مجاز وجود ندارد."));
  section.append(metricDetails);
  const events=(rows.operation_events||[]).slice().sort((a,b)=>String(b.occurred_at||"").localeCompare(String(a.occurred_at||""))).slice(0,8);
  const activityDetails=make("details","domain-cockpit-activity");
  activityDetails.append(make("summary","","آخرین رویدادهای ثبت‌شده"));
  if(events.length){
    events.forEach(event=>{
      const item=make("article","domain-cockpit-event");
      item.append(make("b","",event.event_type||event.stage_key||"رویداد عملیاتی"),make("span","",event.result_status||"ثبت‌شده"),make("small","",String(event.module_key||module.module_key)+" • "+formatPersianDate(event.occurred_at,true)));
      activityDetails.append(item);
    });
  }else activityDetails.append(make("p","empty-state","رویداد عملیاتی قابل‌مشاهده‌ای در این بازه وجود ندارد."));
  section.append(activityDetails);
  const stages=make("div","domain-cockpit-stages");
  stages.append(make("h4","","مسیر اجرای تخصصی"));
  const list=make("ol","domain-cockpit-stage-list");
  cfg.stages.forEach((stage,index)=>{
    const li=make("li","domain-cockpit-stage");
    li.append(make("span","domain-cockpit-stage-number",String(index+1).padStart(2,"0")),make("span","",stage));
    list.append(li);
  });
  stages.append(list);section.append(stages);
  const actions=make("div","domain-cockpit-actions");
  const entryTable=cfg.entry||workflow.workflow?.operational_contract?.entry_table||"";
  if(entryTable&&!cfg.readOnly&&workflow.write_policy==="confirm"){
    const primary=make("button","domain-cockpit-primary","رفتن به عملیات ثبت");
    primary.type="button";
    primary.addEventListener("click",()=>{
      const target=content.querySelector('[data-entry-table="'+entryTable+'"]')||content.querySelector('[data-table-name="'+entryTable+'"]');
      if(target){revealWorkspaceTarget(target,{behavior:"smooth",block:"center"});target.classList.add("domain-cockpit-target");setTimeout(()=>target.classList.remove("domain-cockpit-target"),1300);}
      else showMessage("فرم عملیاتی این بخش به دلیل نبود سازمان یا داده مرجع در حالت ثبت فعال نیست.");
    });
    actions.append(primary);
  }
  const source=make("button","domain-cockpit-secondary","مشاهده منابع و سوابق");
  source.type="button";
  source.addEventListener("click",()=>{
    const target=content.querySelector(".data-table-card");
    if(target)revealWorkspaceTarget(target,{behavior:"smooth",block:"start"});
    else showMessage("برای این بخش جدول منبع قابل نمایش وجود ندارد.");
  });
  actions.append(source);
  const related=Array.isArray(workflow.workflow?.specialized_flow?.related_modules)?workflow.workflow.specialized_flow.related_modules:[];
  [...new Set(related)].slice(0,4).forEach(key=>{
    const target=state.modules.find(x=>x.module_key===key&&x.is_enabled);
    if(!target||target.module_key===module.module_key)return;
    const b=make("button","domain-cockpit-link","ارتباط: "+(target.title||key));
    b.type="button";
    b.addEventListener("click",()=>openModule(target));
    actions.append(b);
  });
  section.append(actions);
  const pdfGroup=make("div","domain-cockpit-pdf");
  cfg.metrics.forEach(([table,label])=>{
    const sourceRows=rows[table]||[];
    const orgId=sourceRows.find(row=>row.organization_id)?.organization_id;
    if(orgId&&sourceRows.length&&PDF_SECTION_TABLES.has(table)){
      const exportButton=make("button","ghost section-pdf-button","PDF شاخص: "+label);exportButton.type="button";
      const note=make("p","data-meta section-pdf-message","");
      exportButton.addEventListener("click",()=>generateSectionPdf(module,table,orgId,exportButton,note));
      pdfGroup.append(exportButton,note);
    }
  });
  if(pdfGroup.childElementCount)section.append(pdfGroup);
  const rules=workflow.workflow?.specialized_flow?.validation_rules||[];
  if(rules.length){
    const checks=make("div","domain-cockpit-guards");
    checks.append(make("h4","","دروازه‌های کنترل کیفیت"));
    const ul=make("ul","");
    rules.slice(0,5).forEach(rule=>ul.append(make("li","",rule)));
    checks.append(ul);section.append(checks);
  }
  content.append(section);
}

function applyModuleBackdrop(module, workflow) {
  const presentation = workflow?.workflow?.ui_presentation || workflow?.ui_presentation || {};
  const requestedPhoto = presentation.background_image;
  const isBundled = value => typeof value === "string" && (/^\.\/assets\/photos\//.test(value) || /^\/assets\/photos\//.test(value));
  const uploadedPhotoPaths = new Set(["./assets/photos/products.jpg","./assets/photos/reports.jpg","./assets/photos/health.jpg","./assets/photos/fitness.jpg","/assets/photos/products.jpg","/assets/photos/reports.jpg","/assets/photos/health.jpg","/assets/photos/fitness.jpg"]);
  const localPhoto = uploadedPhotoPaths.has(requestedPhoto) ? requestedPhoto : moduleArt(module)[2];
  const photoIsBundled = typeof localPhoto === "string" && (/^\.\/assets\//.test(localPhoto) || /^\/assets\//.test(localPhoto));
  const panel = $("module-panel");
  panel.classList.add("has-module-backdrop");
  panel.style.setProperty("--module-backdrop-image", photoIsBundled ? 'url("' + localPhoto + '")' : "none");
  panel.dataset.backgroundAssetStatus = photoIsBundled ? "bundled" : "missing-local-asset";
  panel.style.setProperty("--module-accent", presentation.accent || "#9dffcf");
  panel.dataset.visualKey = module.module_key;
  panel.dataset.workspacePattern = presentation.workspace_pattern || "profile_workbench";
}

function renderSpecializedFlow(content, module, workflow) {
  content.querySelectorAll(".specialized-flow").forEach(node => node.remove());
  const flow = workflow.workflow?.specialized_flow || workflow.specialized_flow || {};
  const workflowStages = Array.isArray(workflow.workflow?.stages) ? workflow.workflow.stages : [];
  if ((!flow || flow.contract_version !== "1.0.0") && !workflowStages.length) return;
  const section = make("section", "specialized-flow");
  section.dataset.moduleKey = module.module_key;
  const heading = make("div", "specialized-flow-heading");
  heading.append(
    make("div", "specialized-flow-kicker", "SPECIALIZED WORKFLOW"),
    make("h3", "specialized-flow-title", "گردش‌کار تخصصی"),
    make("p", "specialized-flow-purpose", safeText(flow.purpose))
  );
  section.append(heading);

  const policyText = workflow.write_policy === "read_only"
    ? "این زیرماژول فقط خواندنی است؛ هیچ تغییری در داده‌ها ثبت نمی‌شود."
    : "سیاست ثبت تأییدمحور است؛ هر تغییر ابتدا پیش‌نمایش می‌شود و بدون تأیید نهایی ذخیره نخواهد شد.";
  section.append(make("p", "specialized-flow-policy", policyText));

  const sequence = Array.isArray(flow.execution_sequence) ? flow.execution_sequence : [];
  const stageDefinitions = workflowStages.length > 1 ? workflowStages :
    (sequence.length ? sequence.map((label,index)=>({id:"sequence_"+(index+1),label,interaction:"in_place"})) : workflowStages);
  const usesSequenceAsStages = workflowStages.length <= 1 && sequence.length > 1;
  if (stageDefinitions.length) {
    const navigator = make("section","workflow-stage-navigator");
    navigator.append(make("h4","","مسیر عملیاتی این زیرماژول"));
    const rail = make("div","workflow-stage-rail");
    const detail = make("div","workflow-stage-detail");
    const progressMeta=make("div","workflow-stage-progress-meta");
    const progressLabel=make("span","","مرحله ۱ از "+stageDefinitions.length);
    const progressTrack=make("div","workflow-stage-progress-track");
    const progressFill=make("span","workflow-stage-progress-fill");
    progressTrack.append(progressFill);progressMeta.append(progressLabel,progressTrack);
    const detailTitle = make("b","","");
    const detailText = make("p","","");
    const detailMeta = make("small","","");
    const controls = make("div","workflow-stage-controls");
    const jump = make("button","ghost workflow-stage-jump","رفتن به بخش مرتبط");
    jump.type="button";
    const previous = make("button","ghost workflow-stage-previous","مرحله قبل");
    previous.type="button";
    const next = make("button","primary workflow-stage-next","مرحله بعد ←");
    next.type="button";
    controls.append(previous,jump,next);
    detail.append(progressMeta,detailTitle,detailText,detailMeta,controls);
    let activeStage = 0;
    const stageIcon = label => {
      const value=String(label||"").toLocaleLowerCase("fa");
      if(/جست|انتخاب|فهرست|ورود/.test(value))return "⌕";
      if(/پروفایل|سازمان|مشتری|تماس|ذی.?نفع/.test(value))return "♙";
      if(/ویزیت|بازدید|جلسه|گزارش/.test(value))return "▤";
      if(/قیمت|محصول|اقلام|استعلام|هزینه/.test(value))return "◇";
      if(/پیگیری|موعد|زمان|برنامه|مأموریت/.test(value))return "◷";
      if(/پیش.?نمایش|بازبینی|مرور|کنترل/.test(value))return "◉";
      if(/تأیید|نهایی|ثبت|ذخیره/.test(value))return "✓";
      if(/تحلیل|گزارش|شاخص|مقایسه/.test(value))return "⌁";
      return "◆";
    };
    const stageButtons = stageDefinitions.map((stage,index)=>{
      const button=make("button","workflow-stage-chip");
      button.type="button";
      button.append(make("span","workflow-stage-icon",stageIcon(stage.label||stage.id)),make("small","","مرحله "+String(index+1).padStart(2,"0")),make("b","",stage.label||stage.id||("مرحله "+(index+1))));
      button.addEventListener("click",()=>selectStage(index));
      rail.append(button);
      return button;
    });
    // One source-table mapping per approved execution step. Every entry is drawn from
    // that submodule's required_source_tables contract; no unrelated table is invented.
    const stageResourceMap = {
      "taj.crm":["cafes","cafes","customer_contacts","visit_reports","cafes","customer_followups","visit_reports","visit_reports"],
      "taj.products":["products","products","product_price_versions","product_price_versions","products","product_price_versions","product_price_versions"],
      "taj.sales":["cafes","product_price_versions","invoice_items","invoice_items","products","invoices","invoices","invoices"],
      "taj.missions":["daily_missions","daily_missions","mission_stops","mission_stops","visit_reports","customer_followups","daily_missions","daily_missions"],
      "taj.reports":["visit_reports","visit_reports","cafes","visit_reports","operation_events","daily_operation_reports"],
      "alfa.accounts":["alfa_accounts","alfa_accounts","alfa_accounts","alfa_accounts","alfa_accounts","alfa_accounts","alfa_accounts","alfa_accounts"],
      "alfa.opportunities":["alfa_accounts","alfa_opportunities","alfa_opportunities","alfa_opportunities","alfa_opportunities","alfa_opportunities","alfa_opportunities","alfa_opportunities"],
      "alfa.requirements":["alfa_opportunities","alfa_requirements","alfa_requirements","alfa_requirements","alfa_evidence","alfa_requirements","alfa_requirements","alfa_requirements"],
      "alfa.evidence":["alfa_evidence","alfa_evidence","alfa_evidence","alfa_accounts","alfa_opportunities","alfa_evidence","alfa_evidence"],
      "alfa.suppliers":["alfa_suppliers","alfa_suppliers","alfa_evidence","alfa_suppliers","alfa_suppliers","alfa_suppliers","alfa_suppliers"],
      "alfa.quotes":["alfa_requirements","alfa_suppliers","alfa_supplier_quotes","alfa_supplier_quotes","alfa_supplier_quotes","alfa_supplier_quotes","alfa_supplier_quotes","alfa_supplier_quotes"],
      "alfa.proposals":["alfa_opportunities","alfa_proposals","alfa_supplier_quotes","alfa_proposals","alfa_proposals","alfa_proposals","alfa_proposals","alfa_contracts"],
      "alfa.followups":["alfa_followups","alfa_accounts","alfa_followups","alfa_followups","alfa_followups","alfa_followups","alfa_followups"],
      "alfa.analytics":["alfa_pipeline_summary","alfa_pipeline_summary","alfa_opportunities","alfa_priority_accounts","alfa_pipeline_summary","alfa_priority_accounts","alfa_pipeline_summary"],
      "growth.health":["growth_health_logs","growth_health_logs","growth_health_logs","growth_health_logs","growth_health_logs","growth_health_logs","growth_health_logs"],
      "growth.fitness":["growth_goals","growth_workouts","growth_workouts","growth_workouts","growth_workouts","growth_workouts","growth_workouts","growth_workouts"],
      "growth.routine":["growth_days","growth_actions","daily_tasks","daily_tasks","daily_tasks","growth_days","operation_events"],
      "growth.finance":["growth_finance_entries","growth_finance_entries","growth_finance_entries","growth_finance_entries","growth_finance_entries","growth_goals","growth_finance_entries","growth_finance_entries"],
      "growth.learning":["growth_learning_sessions","growth_goals","growth_learning_sessions","growth_learning_sessions","growth_learning_sessions","growth_learning_sessions","growth_learning_sessions","growth_learning_sessions"],
      "growth.habits":["growth_habits","growth_habits","growth_habit_logs","growth_habit_logs","growth_habit_logs","growth_habits","growth_habits"],
      "smart.overview":["alfa_pipeline_summary","operation_events","alfa_accounts","operation_events","visit_reports","growth_goals"],
      "smart.cross_analysis":["operation_events","operation_events","cafes","visit_reports","alfa_opportunities","growth_goals","operation_events"],
      "smart.risks":["customer_followups","followup_notifications","daily_missions","alfa_followups","alfa_opportunities","growth_habit_logs","operation_events"],
      "smart.priorities":["customer_followups","daily_missions","alfa_priority_accounts","alfa_opportunities","growth_goals","growth_actions","operation_events"]
    };
    function stageOperationHint(value) {
      const label=String(value||"").toLocaleLowerCase("fa");
      if(/جست.?وجو|فهرست/.test(label))return "جست‌وجوی زنده در منبع همان زیرماژول؛ موارد مشابه را پیش از ساخت رکورد تازه بررسی کن.";
      if(/تشخیص مشابه|تکرار/.test(label))return "تطبیق شناسه، نام و اطلاعات تماس؛ رکورد قدیمی را بدون تأیید به مورد جدید متصل نکن.";
      if(/انتخاب مشتری|انتخاب سازمان|انتخاب فرصت|انتخاب تأمین/.test(label))return "انتخاب رکورد معتبر و نگهداری شناسه مرجع برای تمام مراحل بعدی.";
      if(/پروفایل|ذی.?نفع|مشخصات/.test(label))return "تکمیل مشخصات هویتی و تصمیم‌گیر؛ داده نامعلوم را حدس نزن و خالی/نامشخص نگه دار.";
      if(/گزارش ویزیت|گزارش بازدید|ثبت گزارش/.test(label))return "ثبت گزارش در فرم مالک، اتصال به شناسه مشتری و حفظ تاریخ/محدوده واقعی.";
      if(/نیاز|مصرف|مقدار|تناوب|استاندارد/.test(label))return "ثبت مقدار، واحد، دوره و منبع؛ داده مشاهده‌شده را از برآورد و فرضیه جدا کن.";
      if(/قیمت|نسخه جاری/.test(label))return "کنترل نسخه معتبر، ارز، واحد و تاریخ اعتبار؛ نسخه‌های قبلی را حفظ کن.";
      if(/اقلام|محاسبه|جمع|شرایط/.test(label))return "محاسبه ردیف و جمع کل با واحد/ارز یکسان؛ تخفیف و مالیات را اعتبارسنجی کن.";
      if(/مسیر|توقف/.test(label))return "چیدن ترتیب توقف‌ها و اتصال هر توقف به مشتری واقعی؛ توقف تکراری را هشدار بده.";
      if(/پیگیری|موعد|گام بعدی/.test(label))return "تعیین مسئول، موعد تهران و اقدام قابل سنجش؛ مأموریت و اعلان را به همان شناسه وصل کن.";
      if(/بازه|فیلتر/.test(label))return "انتخاب بازه و فیلترهای صریح؛ منبع و زمان خواندن را همراه نتیجه نگه دار.";
      if(/تجمیع|شاخص|قیف|نرخ تبدیل/.test(label))return "محاسبه فقط از رکوردهای برگشتی؛ مخرج، واحد و منبع هر شاخص را مشخص کن.";
      if(/مقایسه|نرمال.?سازی/.test(label))return "یکسان‌سازی بازه، واحد و ارز پیش از مقایسه؛ داده ناکافی را رتبه‌بندی نکن.";
      if(/جزئیات رکورد|drill.?down|رکورد مبنا/.test(label))return "رفتن از نتیجه به رکورد منبع و نمایش شناسه/فیلترهای مؤثر.";
      if(/کامل بودن داده|کیفیت داده|اعتبارسنجی/.test(label))return "تفکیک داده ناقص، جدول خالی و خطای دسترسی؛ صفر را از نبود داده جدا کن.";
      if(/شواهد|سند|فراداده/.test(label))return "ثبت منبع، مالک، تاریخ و نوع سند؛ اعتبار اثبات‌نشده را قطعی نمایش نده.";
      if(/تأمین‌کننده|ظرفیت|احراز/.test(label))return "بررسی هویت، حوزه، ظرفیت، اعتبار مدارک و ریسک وابستگی.";
      if(/استعلام|پیشنهاد هر تأمین/.test(label))return "ثبت پیشنهاد واقعی و نرمال‌سازی واحد، ارز، حمل، مالیات و مهلت اعتبار.";
      if(/پیشنهاد تجاری|قرارداد|تعهدات/.test(label))return "اتصال قیمت و شواهد به نسخه پیشنهاد؛ دامنه، تعهد، زمان و استثناها را کنترل کن.";
      if(/سلامت|انرژی|خواب|بازیابی/.test(label))return "ثبت فقط داده شخصی ارائه‌شده با واحد و زمان؛ خروجی تشخیصی تولید نکن.";
      if(/تمرین|عملکرد واقعی|ریکاوری/.test(label))return "ثبت عملکرد واقعی و شدت؛ برنامه را از اجرا جدا و ریکاوری را بررسی کن.";
      if(/درآمد|هزینه|بودجه|مازاد|جریان نقدی/.test(label))return "تفکیک درآمد، هزینه و انتقال؛ مازاد را فقط از تراکنش‌های ثبت‌شده محاسبه کن.";
      if(/عادت|استمرار/.test(label))return "ثبت انجام یا عدم انجام و مانع؛ استمرار را فقط از روزهای ثبت‌شده محاسبه کن.";
      if(/یادگیری|مهارت|جلسه|آزمون/.test(label))return "ثبت مهارت، منبع، زمان و خروجی قابل سنجش؛ پیشرفت بدون شواهد ادعا نشود.";
      if(/روز|وظیفه|زمان.?بندی|اولویت/.test(label))return "تطبیق تعهدات با ظرفیت روز؛ کار انجام‌نشده را خودکار تکمیل نکن.";
      if(/ریسک|شدت|هشدار/.test(label))return "ثبت شدت، دلیل، منبع و مالک؛ هشدار احتمالی را از قطعی جدا کن.";
      if(/اولویت|رتبه.?بندی|ظرفیت/.test(label))return "امتیازدهی شفاف اثر، فوریت، هزینه و اطمینان؛ ظرفیت و وابستگی را لحاظ کن.";
      if(/پیش.?نمایش|بازبینی|مرور/.test(label))return "مرور کامل داده، ارتباط‌ها و نتیجه؛ خطاها را پیش از ثبت اصلاح کن.";
      if(/تأیید|نهایی|ثبت/.test(label))return "ثبت فقط پس از تأیید صریح؛ سپس همان رکورد و ارتباط‌های وابسته را دوباره بخوان.";
      if(/خروجی|گزارش/.test(label))return "خروجی فقط از داده واقعی و فیلترشده؛ ردیف خالی یا ساختگی اضافه نکن.";
      return "اجرای این گام در فرم تخصصی همین زیرماژول؛ داده و شناسه مرجع را در تمام انتقال‌ها حفظ کن.";
    }
    function stageTarget(stage,index) {
      const id=String(stage.id||"").toLowerCase();
      const label=String(stage.label||stage.title||stage.description||"").toLocaleLowerCase("fa");
      const intent=id+" "+label;
      const entry=workflow.workflow?.operational_contract?.entry_table;
      const resources=stageResourceMap[module.module_key]||flow.required_source_tables||[];
      const resourceIndex=Math.min(Math.max(0,resources.length-1),Math.floor(index*resources.length/Math.max(1,stageDefinitions.length)));
      const table=resources[resourceIndex]||flow.required_source_tables?.[0]||entry||"";
      const visible=node=>!!node&&!node.hidden&&!node.classList.contains("hidden")&&node.getClientRects().length>0&&!node.closest(".hidden,[hidden]");
      const nodes=Array.from(content.querySelectorAll("[data-entry-table],[data-table-name]"));
      const byTable=table?nodes.find(node=>(node.dataset.entryTable===table||node.dataset.tableName===table)&&visible(node))||null:null;
      const first=selectors=>Array.from(content.querySelectorAll(selectors)).find(visible)||null;
      if(byTable&&visible(byTable))return byTable;
      const intentTargets=[
        [/history|archive|timeline|سوابق|تاریخچه|آرشیو/,".crm-history-panel,.data-table-card[data-table-name='visit_reports'],.data-table-card[data-table-name='invoices'],.data-table-card[data-table-name='operation_events'],.data-table-card[data-table-name='customer_followups']"],
        [/customer|profile|contact|account|مشتری|پروفایل|تماس|سازمان|حساب/,".crm-row-profile-action,.record-profile-grid,.crm-history-panel,.alfa-accounts-workspace,.alfa-account-grid"],
        [/visit|meeting|area|territory|route|stop|ویزیت|بازدید|جلسه|محدوده|مسیر|توقف/,".crm-area-panel,.crm-rows-panel,.taj-mission-planner"],
        [/product|catalog|blend|grind|محصول|کاتالوگ|ترکیب|آسیاب/,".taj-products-action-grid,.taj-products-workspace"],
        [/price|cost|قیمت|هزینه/,".taj-products-workspace,.taj-sales-workspace"],
        [/invoice|order|sales|فاکتور|سفارش|فروش/,".taj-sales-workspace"],
        [/opportunit|فرصت/,".alfa-opportunities-workspace"],
        [/requirement|need|نیاز|نیازسنجی/,".alfa-additional-workspace"],
        [/evidence|document|file|مدرک|شواهد|سند/,".alfa-additional-workspace"],
        [/supplier|تأمین‌کننده|تامین‌کننده/,".alfa-additional-workspace"],
        [/quote|استعلام|مقایسه قیمت/,".alfa-additional-workspace"],
        [/proposal|contract|پیشنهاد|قرارداد/,".alfa-additional-workspace"],
        [/follow.?up|negotiat|پیگیری|مذاکره|گام بعدی/,".alfa-additional-workspace"],
        [/habit|عادت/,".domain-operational-cockpit"],
        [/health|energy|سلامت|انرژی/,".domain-operational-cockpit"],
        [/fitness|workout|تمرین|ورزش/,".domain-operational-cockpit"],
        [/finance|income|expense|مالی|درآمد|هزینه/,".domain-operational-cockpit"],
        [/learning|study|یادگیری|مطالعه|مهارت/,".growth-learning-workspace,.domain-operational-cockpit"],
        [/routine|task|day|روزانه|وظیفه|برنامه/,".domain-operational-cockpit"],
        [/mission|reminder|alert|مأموریت|یادآور|اعلان/,".module-notification-center,.taj-mission-planner"],
        [/report|analytics|metric|analysis|گزارش|تحلیل|شاخص/,".taj-reports-workspace,.domain-operational-cockpit,.smart-insights-workspace"]
      ];
      for(const [pattern,selectors] of intentTargets){if(pattern.test(intent)){const target=first(selectors);if(target)return target;}}
      return first(".operational-workspace,.domain-operational-cockpit,.crm-workspace,.data-table-card")||null;
    }
    function selectStage(index) {
      activeStage=Math.max(0,Math.min(index,stageDefinitions.length-1));
      stageButtons.forEach((button,i)=>button.classList.toggle("is-active",i===activeStage));
      const stage=stageDefinitions[activeStage]||{};
      detailTitle.textContent=stage.label||stage.id||"مرحله";
      const from=Math.floor(activeStage*sequence.length/Math.max(1,stageDefinitions.length));
      const to=Math.max(from+1,Math.floor((activeStage+1)*sequence.length/Math.max(1,stageDefinitions.length)));
      const mapped=sequence.slice(from,to);
      const detailParts=[];
      const resources=stageResourceMap[module.module_key]||flow.required_source_tables||[];
      const resourceIndex=Math.min(Math.max(0,resources.length-1),Math.floor(activeStage*resources.length/Math.max(1,stageDefinitions.length)));
      const resource=resources[resourceIndex]||flow.required_source_tables?.[0]||workflow.workflow?.operational_contract?.entry_table||"منبع عملیاتی تعریف‌شده در قرارداد زیرماژول";
      const interactionContract=flow.interaction_contract||{};
      if(stage.description)detailParts.push("هدف: "+stage.description);
      if(Array.isArray(stage.inputs)&&stage.inputs.length)detailParts.push("ورودی‌های لازم: "+stage.inputs.join("، "));
      if(Array.isArray(stage.operations)&&stage.operations.length)detailParts.push("عملیات این مرحله: "+stage.operations.join("، "));
      else detailParts.push("عملیات این مرحله: "+(stage.label||"اجرای گام جاری")+"؛ ورود به بخش مرتبط و تکمیل اقدام ثبت‌شده در همان فرم.");
      if(Array.isArray(stage.validation)&&stage.validation.length)detailParts.push("اعتبارسنجی: "+stage.validation.join("؛ "));
      else if(Array.isArray(flow.validation_rules)&&flow.validation_rules.length)detailParts.push("قواعد اعتبارسنجی زیرماژول: "+flow.validation_rules.join("؛ "));
      if(Array.isArray(stage.outputs)&&stage.outputs.length)detailParts.push("خروجی مورد انتظار: "+stage.outputs.join("، "));
      else if(Array.isArray(flow.outputs)&&flow.outputs.length)detailParts.push("خروجی نهایی زیرماژول: "+flow.outputs.join("، "));
      if(Array.isArray(stage.api_operations)&&stage.api_operations.length)detailParts.push("عملیات API: "+stage.api_operations.join("، "));
      if(Array.isArray(stage.events)&&stage.events.length)detailParts.push("رویدادهای ثبت: "+stage.events.join("، "));
      if(mapped.length){
        detailParts.push("توالی مصوب مرتبط: "+mapped.join(" ← "));
        detailParts.push("راهنمای عملیات این گام: "+mapped.map(stageOperationHint).join(" "));
      }else detailParts.push("راهنمای عملیات: "+stageOperationHint(stage.label||stage.id));
      detailText.textContent=detailParts.join("\n");
      const sourceTables=Array.isArray(stage.source_tables)&&stage.source_tables.length?stage.source_tables:[resource];
      const handoff=Array.isArray(flow.handoff_rules)&&flow.handoff_rules.length?flow.handoff_rules.join(" ← "):"انتقال فقط به ماژول مرتبط طبق قرارداد زیرماژول";
      detailMeta.textContent="منبع داده: "+sourceTables.join("، ")+". امنیت: "+(interactionContract.security||"JWT/RLS طبق قرارداد موجود")+". بازخوانی پس از ثبت: "+(interactionContract.verify_after_write||"طبق قرارداد ثبت")+". سیاست ثبت: "+(workflow.write_policy||interactionContract.write_policy||"سیاست مجاز زیرماژول")+". انتقال مرحله داده‌ای را ثبت نمی‌کند؛ عملیات واقعی فقط از فرم و پس از اعتبارسنجی و تأیید اجرا می‌شود. مسیر ارتباطی: "+handoff+".";
      const target=stageTarget(stage,activeStage);
      jump.disabled=!target;
      jump.textContent=target?"↗ رفتن به عملیات مرتبط":"بخش اجرایی این مرحله در این صفحه موجود نیست";
      progressLabel.textContent="مرحله "+String(activeStage+1)+" از "+stageDefinitions.length;
      progressFill.style.width=((activeStage+1)/stageDefinitions.length*100)+"%";
      previous.disabled=activeStage===0;
      next.disabled=activeStage===stageDefinitions.length-1;
    }
    jump.addEventListener("click",()=>{
      const target=stageTarget(stageDefinitions[activeStage]||{},activeStage);
      if(!target)return;
      revealWorkspaceTarget(target,{behavior:"smooth",block:"center"});
      target.classList.add("workflow-stage-target");
      setTimeout(()=>target.classList.remove("workflow-stage-target"),1500);
    });
    previous.addEventListener("click",()=>selectStage(activeStage-1));
    next.addEventListener("click",()=>selectStage(activeStage+1));
    navigator.append(rail,detail);
    section.append(navigator);
    selectStage(0);
  }

  const stages = usesSequenceAsStages ? [] : sequence;
  if (stages.length) {
    const block = make("div", "specialized-flow-block");
    block.append(make("h4", "", "مراحل اجرا"));
    const list = make("ol", "specialized-flow-steps");
    stages.forEach(stage => list.append(make("li", "", stage)));
    block.append(list);
    section.append(block);
  }

  const grid = make("div", "specialized-flow-grid");
  const addListBlock = (title, items, className) => {
    if (!Array.isArray(items) || !items.length) return;
    const block = make("div", "specialized-flow-block " + (className || ""));
    block.append(make("h4", "", title));
    const list = make("ul", "specialized-flow-list");
    items.forEach(item => list.append(make("li", "", item)));
    block.append(list);
    grid.append(block);
  };
  addListBlock("کنترل‌های تخصصی", flow.validation_rules, "is-validation");
  addListBlock("خروجی‌های مورد انتظار", flow.outputs, "is-output");
  if (grid.childElementCount) section.append(grid);

  const related = Array.isArray(flow.related_modules) ? flow.related_modules : [];
  if (related.length) {
    const block = make("div", "specialized-flow-block specialized-flow-related");
    block.append(make("h4", "", "ارتباط با زیرماژول‌های مرتبط"));
    const links = make("div", "specialized-flow-links");
    related.forEach(key => {
      const target = state.modules.find(item => item.module_key === key && item.is_enabled);
      if (!target || target.module_key === module.module_key) return;
      const button = make("button", "workflow-link", target.title || key);
      button.type = "button";
      button.addEventListener("click", () => {
        const hasChildren = state.modules.some(item => item.parent_key === target.module_key && item.is_enabled);
        if (hasChildren) renderModules(target);
        else openModule(target);
      });
      links.append(button);
    });
    if (links.childElementCount) {
      block.append(links);
      section.append(block);
    }
  }
  content.append(section);
}

function revealWorkspaceTarget(target,options={behavior:"smooth",block:"center"}) {
  if(!target)return false;
  let parent=target.parentElement;
  while(parent && parent!==document.body){
    if(parent.tagName==="DETAILS")parent.open=true;
    parent=parent.parentElement;
  }
  target.scrollIntoView(options);
  return true;
}

function buildTajProductsActionHub(content){
  if(content.querySelector(".taj-products-action-grid"))return;
  const back=content.querySelector(".orbit-back");
  const productForm=content.querySelector('[data-entry-table="products"]');
  const priceForm=content.querySelector('[data-entry-table="product_price_versions"]');
  const missionForm=content.querySelector('[data-entry-table="operational_missions"]');
  const reportForm=content.querySelector(".operation-event-workspace");
  const notificationCenter=content.querySelector(".module-notification-center");
  const productRecords=content.querySelector('[data-table-name="products"]');
  const priceHistory=content.querySelector('[data-table-name="product_price_versions"]');
  const actions=[
    ["کاتالوگ و جست‌وجوی محصولات","☕",productRecords,"فهرست زنده محصولات و پرونده‌های قابل مشاهده."],
    ["ثبت محصول جدید","＋",productForm,"فرم کامل تعریف محصول؛ ثبت فقط پس از پیش‌نمایش و تأیید."],
    ["سازنده ترکیب قهوه","◈",productForm,"تعریف درصد عربیکا و روبوستا با کنترل جمع ۱۰۰ درصد."],
    ["مشخصات و تنوع محصول","▤",productRecords,"مرور مشخصات، گونه، خاستگاه، واحد و وضعیت محصول."],
    ["ثبت نسخه جدید قیمت","＄",priceForm,"ثبت نسخه تازه قیمت بدون بازنویسی نسخه‌های قبلی."],
    ["تاریخچه و اعتبار قیمت‌ها","▥",priceHistory,"مشاهده نسخه‌های قیمت و تاریخ اعتبار."],
    ["برنامه‌ریزی مأموریت و یادآورها","⌖",[missionForm,notificationCenter],"ساخت مأموریت و مشاهده یادآورهای زمان‌بندی‌شده."],
    ["ثبت گزارش اجرا و پیگیری","↻",[reportForm,notificationCenter],"ثبت پیشرفت، مانع، نتیجه و مشاهده اعلان‌های مرتبط."]
  ];
  const menu=make("section","taj-products-action-grid");
  menu.append(make("h3","","مرکز عملیات محصولات TAJ"),make("p","muted","هر عملیات را مستقیم انتخاب کن؛ فرم‌ها و سوابق در همین صفحه باز می‌شوند."));
  const grid=make("div","taj-products-actions");
  const active=make("section","taj-products-active-view hidden");
  const backButton=make("button","ghost taj-products-back","← بازگشت به عملیات محصولات");backButton.type="button";
  actions.forEach(([label,icon,target,description],index)=>{
    const button=make("button","taj-products-action-card");
    button.type="button";button.dataset.actionKey="product-action-"+(index+1);
    button.append(make("span","taj-products-action-icon",icon),make("strong","",label),make("small","",description));
    button.addEventListener("click",()=>{
      active.replaceChildren(backButton);
      const targets=Array.isArray(target)?target:[target];
      const available=targets.filter(Boolean);
      if(available.length)available.forEach(node=>{node.classList.remove("hidden");active.append(node);});
      else active.append(make("p","empty-state","این منبع در گردش‌کار فعلی ثبت نشده است؛ هیچ داده‌ای ساخته یا حدس زده نمی‌شود."));
      menu.classList.add("hidden");active.classList.remove("hidden");
      backButton.focus();
    });
    grid.append(button);
  });
  menu.append(grid);
  backButton.addEventListener("click",()=>{
    active.replaceChildren();active.classList.add("hidden");menu.classList.remove("hidden");
  });
  content.replaceChildren();
  if(back)content.append(back);
  content.append(menu,active);
  content.dataset.tajProductsHub="true";
}
function organizeModuleWorkspace(content,module,workflow) {
  // TAJ Products has a dedicated eight-action, single-surface workspace.
  if(module.module_key==="taj.products"){
    content.dataset.workspaceModule=module.module_key;
    content.dataset.workspacePolicy=workflow.write_policy||"read_only";
    return;
  }
  const children=Array.from(content.children);
  const back=children.find(node=>node.classList?.contains("orbit-back"));
  const salesWorkspace=children.find(node=>node.matches?.(".taj-sales-workspace"));
  const invoiceHistory=children.filter(node=>node.matches?.('.data-table-card[data-table-name="invoices"]'));
  const nodes=children.filter(node=>node!==back&&node!==salesWorkspace&&!invoiceHistory.includes(node));
  if(salesWorkspace){
    if(back&&back.parentNode===content)content.insertBefore(salesWorkspace,back.nextSibling);
    else content.insertBefore(salesWorkspace,content.firstChild);
  }
  if(!nodes.length)return;
  const priority=node=>node.matches?.(".crm-workspace")?0:node.matches?.(".taj-sales-workspace")?0.5:node.dataset?.entryTable==="operational_missions"?1:node.matches?.(".operation-event-workspace")?2:node.matches?.(".module-notification-center")?3:node.matches?.(".operational-workspace")?4:node.matches?.(".domain-operational-cockpit")?5:node.matches?.(".specialized-flow")?6:7;
  nodes.sort((a,b)=>priority(a)-priority(b));
  const titleFor=(node,fallback)=>{
    if(node.matches?.(".crm-workspace"))return "مشتریان و گزارش‌های ویزیت";
    if(node.matches?.(".taj-sales-workspace"))return "ثبت سفارش و فاکتور";
    if(node.matches?.(".operation-event-workspace"))return "ثبت گزارش اجرا و پیگیری";
    if(node.matches?.(".module-notification-center"))return "یادآورها و اعلان‌های عملیاتی";
    if(node.dataset?.entryTable==="operational_missions")return "برنامه‌ریزی و مأموریت‌های اجرایی";
    if(node.matches?.(".crm-history-panel"))return "سوابق و تاریخچه مشتریان";
    if(node.matches?.(".crm-new-report-panel"))return "ثبت گزارش جدید";
    if(node.matches?.(".crm-area-panel"))return "محدوده و مرزهای بازدید";
    if(node.matches?.(".crm-rows-panel"))return "فرم گزارش ویزیت";
    if(node.matches?.(".crm-review"))return "بازبینی و تأیید گزارش";
    if(node.matches?.(".specialized-flow-policy"))return "سیاست دسترسی و ثبت";
    if(node.matches?.(".workflow-stage-navigator"))return "مسیر عملیاتی و مراحل اجرا";
    if(node.matches?.(".specialized-flow-outputs"))return "خروجی‌های مورد انتظار";
    if(node.matches?.(".specialized-flow-guards"))return "قواعد و کنترل کیفیت";
    if(node.matches?.(".domain-cockpit-actions"))return "عملیات و انتقال سریع";
    if(node.matches?.(".domain-cockpit-stages"))return "مراحل اجرای عملیات";
    if(node.matches?.(".domain-cockpit-metrics"))return "شاخص‌ها و وضعیت";
    if(node.matches?.(".domain-cockpit-activity"))return "فعالیت‌های اخیر";
    if(node.matches?.(".domain-cockpit-visuals"))return "نمایش تحلیلی";
    if(node.matches?.(".domain-cockpit-pdf"))return "گزارش‌ها و خروجی PDF";
    if(node.matches?.(".alfa-account-controls"))return "جست‌وجو و فیلتر سازمان‌ها";
    if(node.matches?.(".alfa-account-grid"))return "کارت‌های پرونده سازمان‌ها";
    if(node.matches?.(".data-table-card")){
      const tableLabels={cafes:"پرونده مشتریان",customer_contacts:"اطلاعات تماس مشتریان",customer_followups:"پیگیری مشتریان",visit_reports:"گزارش‌های بازدید",products:"کاتالوگ محصولات",product_price_versions:"نسخه‌های قیمت",invoices:"فاکتورها",invoice_items:"اقلام فاکتور",daily_missions:"مأموریت‌های روزانه",mission_stops:"توقف‌های مأموریت",alfa_accounts:"پرونده سازمان‌ها",alfa_opportunities:"فرصت‌های تجاری",alfa_requirements:"نیازمندی‌ها",alfa_evidence:"اسناد و شواهد",alfa_suppliers:"تأمین‌کنندگان",alfa_supplier_quotes:"استعلام‌های تأمین",alfa_proposals:"پیشنهادها",alfa_followups:"پیگیری‌ها",growth_goals:"اهداف رشد",growth_habits:"عادت‌ها",growth_learning_sessions:"جلسات یادگیری",operation_events:"رویدادهای عملیاتی"};
      const label=tableLabels[node.dataset.tableName];
      if(label)return label;
    }
    const heading=node.querySelector?.("h1,h2,h3,h4,h5,h6,legend,.card-kicker,.card-title,.data-table-head b,.data-table-head h3,strong,b");
    return heading?.textContent?.trim()||node.getAttribute?.("aria-label")||fallback;
  };
  const iconFor=(label,node)=>{
    const s=String(label||"").toLocaleLowerCase("fa");    if(/crm|مشتری|ویزیت|گزارش/.test(s))return "▤";
    if(/محصول|کاتالوگ|قیمت|ترکیب/.test(s))return "☕";
    if(/فاکتور|سفارش|فروش/.test(s))return "▧";
    if(/مأموریت|مسیر|توقف/.test(s))return "⌖";
    if(/پیگیری|یادآور/.test(s))return "↻";
    if(/تحلیل|عملکرد|شاخص|نمودار/.test(s))return "▥";
    if(/سابقه|تاریخچه|آرشیو|جدول/.test(s))return "▦";
    if(/راهنما|گردش‌کار|کنترل/.test(s))return "◇";
    if(/سازمان|حساب|مخاطب/.test(s))return "⌂";
    if(/فرصت|پیشنهاد|استعلام/.test(s))return "✧";
    if(/هدف|رشد|یادگیری|مهارت/.test(s))return "✦";
    if(/مالی|هزینه|درآمد/.test(s))return "◈";
    if(node.matches?.(".read-summary,.domain-operational-cockpit"))return "▥";
    if(node.matches?.(".data-table-card"))return "▦";
    if(node.matches?.(".specialized-flow"))return "◇";
    return "◉";
  };
  const buildInternalHub=(node,kind)=>{
    if(node.dataset.workspaceSectionsReady==="true")return;
    // CRM is intentionally kept as one visible work surface: its two primary
    // actions (history and new report) must never be buried behind nested cards.
    if(node.matches?.(".crm-workspace")||node.matches?.(".taj-sales-workspace")){
      node.dataset.workspaceSectionsReady="true";
      node.dataset.workspaceNavigation=node.matches?.(".crm-workspace")?"crm-direct-access":"sales-direct-access";
      return;
    }
    if(node.matches?.(".operation-event-workspace")||node.matches?.(".module-notification-center")||node.matches?.(".smart-insights-workspace")||node.dataset?.entryTable==="operational_missions"){
      node.dataset.workspaceSectionsReady="true";
      node.dataset.workspaceNavigation="direct-operational-form";
      return;
    }
    const kids=Array.from(node.children);
    if(kids.length<2)return;
    const header=[],sections=[];
    let keptHeading=false,keptIntro=false;
    for(const child of kids){
      const isKicker=child.matches?.(".card-kicker,.panel-head,.domain-cockpit-head,.specialized-flow-heading,.data-table-head,.alfa-module-workspace-head,.alfa-accounts-head");
      const isHeading=!keptHeading&&child.matches?.("h1,h2,h3");
      const isIntro=child.matches?.(".alfa-module-note")||(!keptIntro&&child.matches?.("p.muted,.message,.workspace-intro,.module-description"));
      if(isKicker||isHeading||isIntro){
        header.push(child);
        if(isHeading||isKicker)keptHeading=true;
        if(isIntro)keptIntro=true;
      }else sections.push(child);
    }
    if(sections.length<2)return;
    const hub=make("section","workspace-internal-hub");
    const grid=make("div","workspace-action-grid");
    const stage=make("div","workspace-action-stage hidden");
    const backButton=make("button","ghost workspace-inline-back","← بازگشت به همه بخش‌ها");
    backButton.type="button";
    const records=[];
    sections.forEach((child,index)=>{
      const label=titleFor(child,"بخش اجرایی "+new Intl.NumberFormat("fa-IR").format(index+1));
      const button=make("button","workspace-action-card");
      button.type="button";
      button.append(make("span","workspace-action-icon",iconFor(label,child)),make("strong","",label),make("small","",child.matches?.(".data-table-card")?"مشاهده سوابق و داده‌ها":"ورود به بخش عملیاتی"));
      const id="internal-"+index;
      button.dataset.target=id;
      grid.append(button);
      records.push({id,button,node:child});
      button.addEventListener("click",()=>{
        grid.classList.add("hidden");
        stage.classList.remove("hidden");
        stage.replaceChildren(backButton,child);
        backButton.focus();
      });
    });
    backButton.addEventListener("click",()=>{
      stage.replaceChildren();
      stage.classList.add("hidden");
      grid.classList.remove("hidden");
    });
    hub.append(grid,stage);
    node.replaceChildren(...header,hub);
    node.dataset.workspaceSectionsReady="true";
    // Continue organizing nested workspaces so every operational section is reachable
    // without exposing unrelated sections or stacking long forms below the menu.
    const nestedWorkspaceSelector=".crm-workspace,.alfa-module-workspace,.alfa-accounts-workspace,.alfa-opportunities-workspace,.alfa-additional-workspace,.growth-learning-workspace,.taj-reports-workspace,.taj-products-workspace,.operational-workspace,.domain-operational-cockpit,.specialized-flow,.read-summary,[data-entry-table]";
    sections.forEach(child=>{
      if(child.matches?.(nestedWorkspaceSelector))buildInternalHub(child,"operations");
    });
  };

  const relatedNav=make("nav","workspace-related-quick-links");
  const relatedKeys=workflow.workflow?.specialized_flow?.related_modules||workflow.specialized_flow?.related_modules||[];
  relatedKeys.forEach(key=>{
    const target=state.modules.find(item=>item.module_key===key&&item.is_enabled);
    if(!target||target.module_key===module.module_key)return;
    const link=make("button","workspace-related-link","↗ "+(target.title||key));
    link.type="button";
    link.addEventListener("click",()=>{
      const nested=state.modules.some(item=>item.parent_key===target.module_key&&item.is_enabled);
      if(nested)renderModules(target);else openModule(target);
    });
    relatedNav.append(link);
  });
  const grid=make("div","workspace-action-grid workspace-module-action-grid");
  const stage=make("div","workspace-action-stage hidden");
  const backButton=make("button","ghost workspace-inline-back","← بازگشت به همه بخش‌های این زیرماژول");
  backButton.type="button";
  const records=[];
  nodes.forEach((node,index)=>{
    const fallback=node.matches?.(".specialized-flow")?"راهنمای گردش‌کار":
      node.matches?.(".read-summary,.domain-operational-cockpit")?"نمای کلی و شاخص‌ها":
      node.matches?.(".data-table-card")?"سوابق و داده‌ها":"بخش اجرایی";
    const label=titleFor(node,fallback+" "+new Intl.NumberFormat("fa-IR").format(index+1));
    const button=make("button","workspace-action-card");
    button.type="button";
    button.append(make("span","workspace-action-icon",iconFor(label,node)),make("strong","",label),make("small","",node.matches?.(".data-table-card")?"مشاهده رکوردها و خروجی‌ها":"ورود به فضای عملیاتی"));
    grid.append(button);
    records.push({button,node,label});
    button.addEventListener("click",()=>{
      const inner=node.querySelector(".workspace-internal-hub");
      inner?.querySelector(".workspace-action-stage")?.replaceChildren();
      inner?.querySelector(".workspace-action-stage")?.classList.add("hidden");
      inner?.querySelector(".workspace-action-grid")?.classList.remove("hidden");
      grid.classList.add("hidden");
      stage.classList.remove("hidden");
      stage.replaceChildren(backButton,node);
      backButton.focus();
    });
    const nestedSelector=".crm-workspace,.alfa-module-workspace,.alfa-accounts-workspace,.alfa-opportunities-workspace,.alfa-additional-workspace,.growth-learning-workspace,.taj-reports-workspace,.taj-products-workspace,.operational-workspace,.domain-operational-cockpit,.specialized-flow,.read-summary,[data-entry-table]";
    if(node.matches?.(nestedSelector))buildInternalHub(node,"operations");
  });
  backButton.addEventListener("click",()=>{
    stage.replaceChildren();
    stage.classList.add("hidden");
    grid.classList.remove("hidden");
  });
  content.replaceChildren();
  if(back)content.append(back);
  if(salesWorkspace)content.append(salesWorkspace);
  invoiceHistory.forEach(node=>content.append(node));
  if(relatedNav.childElementCount)content.append(relatedNav);
  content.append(grid,stage);  content.dataset.workspaceModule=module.module_key;
  content.dataset.workspacePolicy=workflow.write_policy||"read_only";
  content.dataset.workspaceNavigation="single-surface-v2";
}
function navigateBackOneLevel(moduleKey = $("module-panel").dataset.moduleKey) {
  // Unwind the deepest visible workspace first. The global back control must
  // never skip an open dialog or nested action stage and jump two levels.
  const isVisible = node => !!node && !node.hidden && !node.classList.contains("hidden") &&
    getComputedStyle(node).display !== "none" && getComputedStyle(node).visibility !== "hidden";
  const dialogs = Array.from(document.querySelectorAll('[role="dialog"][aria-modal="true"]')).filter(isVisible);
  const activeDialog = dialogs[dialogs.length - 1];
  if (activeDialog) {
    const close = activeDialog.querySelector(
      'button[aria-label^="بستن"],button[aria-label^="Close"],.crm-new-report-window-close,.crm-customer-profile-close,.ad-visual-editor-close,.modal-close'
    );
    if (close) close.click();
    else activeDialog.hidden = true;
    return;
  }

  const activeStage = Array.from(document.querySelectorAll(
    ".taj-products-active-view:not(.hidden)"
  )).filter(isVisible).pop();
  if (activeStage) {
    const back = activeStage.querySelector(".taj-products-back");
    if (back) { back.click(); return; }
  }

  const historyBack = Array.from(document.querySelectorAll(
    ".crm-history-panel.is-open .orbit-back,.crm-history-panel.is-open button"
  )).filter(node => isVisible(node) && (node.classList.contains("orbit-back") || /بازگشت/.test(node.textContent || "")));
  if (historyBack.length) { historyBack[historyBack.length - 1].click(); return; }

  state.requestId++;
  const current = state.modules.find(item => item.module_key === moduleKey);
  const parent = current ? state.modules.find(item => item.module_key === current.parent_key) : null;
  if (parent) {
    renderModules(parent);
    $("root-grid").scrollIntoView({ behavior: "smooth", block: "start" });
    return;
  }
  showRootChoices();
  $("root-grid").scrollIntoView({ behavior: "smooth", block: "start" });
}

async function readAllModuleRows(moduleKey,table,orderBy=undefined){
  const rows=[];let offset=0,lastResult=null;
  for(let page=0;page<1000;page++){
    const result=await api({action:"read",module_key:moduleKey,table,limit:500,offset,order_by:orderBy});
    lastResult=result;
    rows.push(...(result.rows||[]));
    if(result.next_offset===null||result.next_offset===undefined)break;
    const next=Number(result.next_offset);
    if(!Number.isFinite(next)||next<=offset)throw new Error("صفحه‌بندی داده‌های "+table+" متوقف شد؛ از نمایش ناقص داده جلوگیری شد.");
    offset=next;
    if(page===999)throw new Error("تعداد صفحات داده‌های "+table+" از سقف ایمن عبور کرد.");
  }
  return {...(lastResult||{}),rows,total_count:Math.max(Number(lastResult?.total_count)||0,rows.length),next_offset:null};
}

async function openModule(module) {
  setNavigationPath(module.module_key);
  if (state.accessProfile === "taj_operator" && module.module_key !== "taj" && !module.module_key.startsWith("taj.")) {
    showMessage("دسترسی این زیرماژول برای حساب فعلی مجاز نیست.");
    return;
  }
  document.querySelector(".command-dock")?.classList.add("hidden");
  const grid=$("root-grid"), panel=$("module-panel");
  const previousModuleKey=panel.dataset.moduleKey;
  const content=$("module-content");
  if(previousModuleKey&&previousModuleKey!==module.module_key)await saveWorkspaceFormSnapshot(previousModuleKey,content);
  grid.replaceChildren();
  grid.className="root-grid dashboard-inplace-workspace";
  grid.classList.remove("hidden");
  $("app-view").classList.add("dashboard-root-view");
  grid.append(panel);
  panel.dataset.moduleKey = module.module_key;
  panel.classList.remove("hidden");
  delete content.dataset.tajProductsHub;
  content.replaceChildren();
  const loading = make("div", "loading", "در حال خواندن جداول منبع با نشست کاربر…");
  content.append(loading);
  $("module-title").textContent = module.title || module.module_key;
  const backButton = make("button", "ghost orbit-back", "← بازگشت یک مرحله");
  backButton.type = "button";
  backButton.addEventListener("click", () => navigateBackOneLevel(module.module_key));
  content.append(backButton);
  if(module.module_key.startsWith("taj." )||module.module_key==="taj"){applyTajVisualSettings();renderTajVisualSettingsControl(content);}
  const workflow = state.workflows.find(w => w.module_key === module.module_key);
  if (!workflow || workflow.module_key !== module.module_key) {
    loading.remove();
    content.append(make("p", "message", "Workflow دقیق این زیرماژول پیدا نشد؛ برای جلوگیری از نمایش دادهٔ بخش دیگر، بارگذاری متوقف شد."));
    showMessage("تطبیق کلید زیرماژول و Workflow ناموفق بود؛ هیچ عملیات نوشتنی اجرا نشد.");
    return;
  }
  applyModuleBackdrop(module, workflow);
  const policyLabel = workflow.write_policy === "read_only" ? "فقط خواندنی" : "ثبت با تأیید نهایی";
  const contractVersion = workflow.workflow?.specialized_flow?.contract_version || workflow.specialized_flow?.contract_version || "بدون قرارداد تخصصی";
  $("module-subtitle").textContent = "Workflow v" + workflow.workflow_version + " • قرارداد " + contractVersion + " • سیاست: " + policyLabel;
  renderSpecializedFlow(content, module, workflow);

  const sourceTables=Array.isArray(workflow.source_tables)?[...workflow.source_tables]:[];
  // The overdue-action center is read-only and has a fixed, explicit source contract.
  // Keep it operational even if an older registry snapshot omits source_tables.
  if(module.module_key==="taj.actions"){
    for(const table of ["cafes","customer_followups","operational_missions","daily_missions","mission_stops","notifications","organizations"]){
      if(!sourceTables.includes(table))sourceTables.push(table);
    }
  }
  if(module.module_key==="taj.missions"||module.module_key==="taj.actions"){
    const visitIndex=sourceTables.indexOf("visit_reports");
    if(visitIndex>=0)sourceTables.splice(visitIndex,1);
  }
  const allowedWriteTables=workflow.workflow?.operational_contract?.write_tables||[];
  if(module.module_key.startsWith("alfa.")&&allowedWriteTables.some(table=>OPERATIONAL_FORMS[table])&&!sourceTables.includes("organizations"))sourceTables.push("organizations");
  if (!sourceTables.length) {
    loading.remove();
    content.append(make("p", "empty-state", "برای این Workflow جدول منبع ثبت نشده است؛ راهنمای تخصصی بالا در دسترس است."));
    organizeModuleWorkspace(content,module,workflow);
    return;
  }
  const requestId = ++state.requestId;
  const results = [];
  for (let offset = 0; offset < sourceTables.length; offset += 6) {
    const batch = await Promise.all(sourceTables.slice(offset, offset + 6).map(async table => {
      try {
        const result = module.module_key.startsWith("taj.") && table !== "generated_documents"
          ? await readAllModuleRows(module.module_key,table,table === "taj_neighborhood_catalog" ? "canonical_name" : undefined)
          : await api({ action: "read", module_key: module.module_key, table, limit: 50, offset: 0 });
        return { table, result };
      } catch (error) {
        return { table, result: { error: error.message, code: error.code || "" } };
      }
    }));
    results.push(...batch);
  }
  if (requestId !== state.requestId && ($("module-panel").dataset.moduleKey !== module.module_key || $("module-panel").classList.contains("hidden"))) return;
  content.replaceChildren(backButton);
  renderSpecializedFlow(content, module, workflow);
  if(module.module_key.startsWith("taj.")||module.module_key==="taj"){applyTajVisualSettings();renderTajVisualSettingsControl(content);}
  const summary = make("div", "read-summary");
  const okCount = results.filter(x => !x.result.error).length;
  const emptyCount = results.filter(x => !x.result.error && (x.result.total_count ?? 0) === 0).length;
  const errorCount = results.filter(x => x.result.error).length;
  const workflowErrors=results.filter(x=>x.table!=="organizations"&&x.result.error);
  summary.append(
    make("b", "", "نتیجه خواندن زنده"),
    make("span", "", "موفق: " + okCount + " • خالی: " + emptyCount + " • خطا: " + errorCount),
    make("small", "", "زمان دریافت: " + new Date().toLocaleString("fa-IR",{timeZone:"Asia/Tehran",calendar:"persian",numberingSystem:"arabext"}))
  );
  content.append(summary);
  renderOperationalCockpit(content,module,workflow,results);
  renderGrowthDomainWorkspace(content,module,results);
  renderSmartInsightsWorkspace(content,module,results);
  const requiredTables = workflow.workflow?.specialized_flow?.required_source_tables || [];
  const requiredFailures = requiredTables.filter(table => !results.some(item => item.table === table && !item.result.error));
  const workflowReady = requiredTables.length ? requiredFailures.length === 0 : workflowErrors.length === 0;
  if (!workflowReady) {
    const blocked = make("section","workflow-read-warning");
    blocked.append(make("b","","بخشی از منابع ضروری در دسترس نیست"));
    blocked.append(make("p","","فرم‌های ثبت تا زمان دسترسی کامل به منابع ضروری قفل می‌مانند؛ نمایش سوابق و جداول سالم ادامه دارد."));
    if (requiredFailures.length) blocked.append(make("small","", "منابع ضروری ناموفق: " + requiredFailures.join("، ")));
    content.append(blocked);
  }
  if (module.module_key === "growth.learning" && workflowReady) {
    renderGrowthLearningWorkspace(content,module,results);
    for (const item of results) content.append(renderReadTable(item.table,item.result,module,workflow,results));
  }
  else if (module.module_key === "taj.crm") createCrmWorkspace(content, module, results, { ready: workflowReady, failures: requiredFailures });
  else if (module.module_key === "taj.actions") renderTajActionsWorkspace(content,module,results);
  else if (module.module_key === "taj.reports") {
    renderTajReportsWorkspace(content,module,workflow,results);
    // Visit report forms and their archive are canonical only in TAJ CRM.
    // The performance desk may use visit data for aggregate KPIs, but never renders a second visit history/table.
    for (const item of results) if (item.table !== "visit_reports") content.append(renderReadTable(item.table,item.result,module,workflow,results));
  }
  else if (module.module_key === "taj.products") { if(state.accessProfile!=="taj_operator") createProductsWorkspace(content, module, results, {ready:workflowReady,failures:requiredFailures}); for (const item of results) if (item.table !== "organizations") content.append(renderReadTable(item.table,item.result,module,workflow,results)); }
  else if (module.module_key === "taj.sales") { createTajSalesWorkspace(content,module,workflow,results,{ready:workflowReady,failures:requiredFailures}); const readOnlySalesWorkflow={...workflow,workflow:{...workflow.workflow,operational_contract:{...(workflow.workflow?.operational_contract||{}),write_tables:[]}}}; for (const item of results) if (item.table !== "organizations") content.append(renderReadTable(item.table,item.result,module,readOnlySalesWorkflow,results)); }
  else if (module.module_key === "alfa.opportunities") {
    renderAlfaOpportunitiesWorkspace(content,module,workflow,results);
    const allowedForms=(workflow.workflow?.operational_contract?.write_tables||[]).filter(table=>OPERATIONAL_FORMS[table]);
    for(const table of allowedForms){const scoped={...workflow,workflow:{...workflow.workflow,operational_contract:{...workflow.workflow.operational_contract,entry_table:table}}};createOperationalWorkspace(content,module,scoped,results);}
    for (const item of results) if(item.table!=="organizations")content.append(renderReadTable(item.table,item.result,module,workflow,results));
  }
  else if (module.module_key === "alfa.accounts") {
    renderAlfaAccountsWorkspace(content,module,workflow,results);
    const allowedForms=(workflow.workflow?.operational_contract?.write_tables||[]).filter(table=>OPERATIONAL_FORMS[table]);
    for(const table of allowedForms){
      const scoped={...workflow,workflow:{...workflow.workflow,operational_contract:{...workflow.workflow.operational_contract,entry_table:table}}};
      createOperationalWorkspace(content,module,scoped,results,{ready:workflowReady,failures:requiredFailures});
    }
    for (const item of results) if(item.table!=="organizations")content.append(renderReadTable(item.table,item.result,module,workflow,results));
  }
  else if (module.module_key.startsWith("alfa.") && !["alfa.accounts","alfa.opportunities"].includes(module.module_key)) {
    renderAlfaAdditionalWorkspace(content,module,results);
    const allowedForms=(workflow.workflow?.operational_contract?.write_tables||[]).filter(table=>OPERATIONAL_FORMS[table]);
    for(const table of allowedForms){
      const scoped={...workflow,workflow:{...workflow.workflow,operational_contract:{...workflow.workflow.operational_contract,entry_table:table}}};
      createOperationalWorkspace(content,module,scoped,results,{ready:workflowReady,failures:requiredFailures});
    }
    for (const item of results) if(item.table!=="organizations")content.append(renderReadTable(item.table,item.result,module,workflow,results));
  }
  else if (workflow.write_policy === "confirm" && state.accessProfile!=="taj_operator") {
    const allowedForms=(workflow.workflow?.operational_contract?.write_tables||[]).filter(table=>OPERATIONAL_FORMS[table]&&table!=="visit_reports");
    let rendered=false;
    for(const table of allowedForms){
      const scoped={...workflow,workflow:{...workflow.workflow,operational_contract:{...workflow.workflow.operational_contract,entry_table:table}}};
      rendered=createOperationalWorkspace(content,module,scoped,results,{ready:workflowReady,failures:requiredFailures})||rendered;
    }
    if(!rendered) for(const item of results) content.append(renderReadTable(item.table,item.result,module,workflow,results));
    else for(const item of results) if(item.table!=="organizations") content.append(renderReadTable(item.table,item.result,module,workflow,results));
  }
  else for (const item of results) content.append(renderReadTable(item.table, item.result,module,workflow,results));
  if(workflow.write_policy==="confirm"&&state.accessProfile!=="taj_operator"){
    const missionExists=!!content.querySelector('[data-entry-table="operational_missions"]');
    if(!missionExists){
      const missionWorkflow={...workflow,workflow:{...workflow.workflow,operational_contract:{...(workflow.workflow?.operational_contract||{}),entry_table:"operational_missions"}}};
      createOperationalWorkspace(content,module,missionWorkflow,results,{ready:workflowReady,failures:requiredFailures});
    }
    renderExecutionReportWorkspace(content,module,results);
  }
  renderNotificationCenter(content,module,results);
  // TAJ Products keeps its full eight-action workspace in products-mobile.js.
  organizeModuleWorkspace(content,module,workflow);
  if(workspaceRestoreSuppressedFor===module.module_key){await deleteWorkspaceFormSnapshot(module.module_key);workspaceRestoreSuppressedFor=null;}
  else {
    await loadWorkspaceFormSnapshot(module.module_key,content);
    let savedWorkspaceDraft=null;
    try{
      const db=await openCrmDraftDb();
      savedWorkspaceDraft=await new Promise((resolve,reject)=>{
        const tx=db.transaction(CRM_DRAFT_STORE,"readonly");
        const request=tx.objectStore(CRM_DRAFT_STORE).get(workspaceSnapshotId(module.module_key));
        request.onsuccess=()=>resolve(request.result||null);
        request.onerror=()=>reject(request.error);
      });
    }catch(error){console.warn("Workspace draft indicator unavailable",error);}
    renderWorkspaceDraftControl(module.module_key,content,savedWorkspaceDraft);
    if(savedWorkspaceDraft){
      // Nested action panels are lazy-mounted; restore only controls not seen in earlier stages.
      content.addEventListener("click",event=>{
        const target=event.target instanceof Element?event.target:null;
        if(!target?.closest(".workspace-action-card"))return;
        window.setTimeout(()=>{void loadWorkspaceFormSnapshot(module.module_key,content);},0);
      },true);
    }
  }
  if (errorCount) showMessage("برخی جداول با محدودیت دسترسی یا خطای خواندن مواجه شدند؛ خطاها جداگانه مشخص شده‌اند.");
  else showMessage("");
}

async function loadDashboard({forceRefresh=false} = {}) {
  setConnection("در حال بررسی نشست و ساختار");
  showMessage("");
  let result=null;
  if(!forceRefresh){
    try{
      const cached=localStorage.getItem(REGISTRY_CACHE_KEY);
      if(cached){
        const parsed=JSON.parse(cached);
        if(parsed.version===REGISTRY_CACHE_KEY && Array.isArray(parsed.modules) && Array.isArray(parsed.workflows)) result={modules:parsed.modules,workflows:parsed.workflows,ready:true,table_checks:[]};
      }
    }catch(error){ try{localStorage.removeItem(REGISTRY_CACHE_KEY);}catch{} }
  }
  if(!result){
    result=await api({action:"bootstrap"});
    if(!Array.isArray(result.modules)||!Array.isArray(result.workflows)) throw new Error("پاسخ bootstrap ناقص است.");
    try{localStorage.setItem(REGISTRY_CACHE_KEY,JSON.stringify({version:REGISTRY_CACHE_KEY,cached_at:new Date().toISOString(),modules:result.modules,workflows:result.workflows}));}
    catch(error){console.warn("ذخیرهٔ ساختار در حافظهٔ محلی ناموفق بود:",error);}
  }
  if(!Array.isArray(result.modules)||!Array.isArray(result.workflows)) throw new Error("نسخهٔ ذخیره‌شدهٔ ساختار داشبورد معتبر نیست.");
  state.bootstrap=result;
  state.modules=result.modules.filter(m=>m.is_enabled);
  state.workflows=result.workflows.filter(w=>w.is_enabled);
  const roots=rootModules().map(m=>m.module_key);
  const expectedVisibleRoots=state.accessProfile==="taj_operator"?["taj"]:EXPECTED_ROOTS;
  const validRoots=roots.length===expectedVisibleRoots.length&&expectedVisibleRoots.every(k=>roots.includes(k));
  if(!validRoots) throw new Error("ساختار ریشه با چهار ماژول TAJ، ALFA، GROWTH و SMART تطبیق ندارد.");
  if(!restoreNavigationState()) renderRoots();
  const missionDeepLink=new URLSearchParams(window.location.search).get("mission");
  if(missionDeepLink){window.history.replaceState(null,"",window.location.pathname+window.location.hash);openMissionHub("missions",missionDeepLink);}
  if(typeof registerCurrentDeviceForActiveOrganizations === "function") {
    registerCurrentDeviceForActiveOrganizations().catch(error => console.warn("Device registration skipped:", error));
  }
  const checks=result.table_checks||[];
  const knownStatuses=new Set(["ok","empty","rls_filtered","rls_filtered_empty","empty_or_rls_filtered"]);
  const tableErrors=checks.filter(t=>!knownStatuses.has(t.status));
  const ambiguousEmptyCount=checks.filter(t=>t.status==="empty_or_rls_filtered").length;
  const emptyCount=checks.filter(t=>t.status==="empty").length;
  const rlsLimitedCount=checks.filter(t=>t.status==="rls_filtered"||t.status==="rls_filtered_empty").length;
  if(result.ready===true&&tableErrors.length===0){
    setConnection("ساختار نسخه بارگذاری شد",true);
    showMessage("ساختار و گردش‌کار بارگذاری شد؛ جدول خالی: "+emptyCount+" • بدون ردیف قابل‌مشاهده یا محدود به RLS: "+ambiguousEmptyCount+" • محدودیت RLS تأییدشده: "+rlsLimitedCount+".");
  }else{
    setConnection("ساختار محلی؛ وضعیت اولیه ناقص",false);
    showMessage("ساختار نسخه بارگذاری شد، اما بررسی اولیهٔ جدول‌ها "+tableErrors.length+" خطا داشته است. سوابق عملیاتی همچنان با نشست کاربر و RLS خوانده می‌شوند.");
  }
}

$("forgot-owner-password").addEventListener("click", async () => {
  const email=$("email").value.trim();
  const message=$("login-message");
  const button=$("forgot-owner-password");
  if(!email){message.textContent="ابتدا ایمیل حساب را وارد کن."; $("email").focus(); return;}
  button.disabled=true;
  message.textContent="در حال ارسال لینک امن بازیابی…";
  try{
    const {error}=await supabase.auth.resetPasswordForEmail(email,{redirectTo:resolveAuthRedirectUrl()});
    if(error)throw error;
    message.textContent="اگر حسابی با این ایمیل ثبت شده باشد، لینک بازیابی ارسال می‌شود. صندوق ورودی و هرزنامه را بررسی کن.";
  }catch(error){
    message.textContent="ارسال لینک بازیابی ناموفق بود: "+(error.message||"خطای نامشخص");
  }finally{button.disabled=false;}
});

function showPasswordRecovery(){
  state.passwordRecovery = true;
  $("login-view").classList.remove("hidden");
  $("login-form").classList.add("hidden");
  $("password-recovery-view").classList.remove("hidden");
  $("app-view").classList.add("hidden");
  $("logout").classList.add("hidden");
  setConnection("بازیابی رمز");
}

$("password-recovery-form").addEventListener("submit",async(event)=>{
  event.preventDefault();
  const password=$("recovery-password").value;
  const confirmation=$("recovery-password-confirm").value;
  const message=$("password-recovery-message");
  const button=$("password-recovery-form").querySelector("button[type=submit]");
  if(password.length<12){message.textContent="رمز باید حداقل ۱۲ نویسه داشته باشد.";return;}
  if(password!==confirmation){message.textContent="دو رمز یکسان نیستند.";return;}
  button.disabled=true;
  message.textContent="در حال ثبت رمز جدید در Supabase Auth…";
  try{
    const {error}=await supabase.auth.updateUser({password});
    if(error)throw error;
    $("recovery-password").value="";
    $("recovery-password-confirm").value="";
    message.textContent="رمز جدید ثبت شد. در حال بازگشت به صفحه ورود…";
    await supabase.auth.signOut({scope:"local"});
    history.replaceState(null,document.title,window.location.pathname+window.location.search);
    showLogin();
    $("login-message").textContent="رمز اختصاصی با موفقیت تغییر کرد؛ اکنون با رمز جدید وارد شو.";
  }catch(error){
    message.textContent="ثبت رمز جدید انجام نشد: "+(error.message||"خطای نامشخص");
  }finally{button.disabled=false;}
});

$("owner-password-login-button").addEventListener("click", async () => {
  const input=$("owner-password-login"), message=$("password-login-message"), button=$("owner-password-login-button");
  const password=input.value;
  if(!password){message.textContent="رمز اختصاصی را وارد کن.";input.focus();return;}
  button.disabled=true; message.textContent="در حال بررسی رمز…";
  try{
    const {data,error}=await supabase.auth.signInWithPassword({email:"alfazeus161@gmail.com",password});
    if(error)throw error;
    input.value=""; message.textContent="";
    showApp(data.session);
  }catch(error){
    message.textContent="ورود با رمز ناموفق بود؛ رمز را بررسی کن.";
    setConnection("ورود ناموفق");
  }finally{button.disabled=false;}
});

$("owner-password-setup").addEventListener("submit", async (event) => {
  event.preventDefault();
  const password=$("owner-password-new").value, confirmation=$("owner-password-confirm").value;
  const message=$("owner-password-setup-message"), button=$("owner-password-setup").querySelector("button[type=submit]");
  if(password.length<12){message.textContent="رمز باید حداقل ۱۲ نویسه داشته باشد.";return;}
  if(password!==confirmation){message.textContent="دو رمز یکسان نیستند.";return;}
  button.disabled=true; message.textContent="در حال ثبت امن رمز در Supabase Auth…";
  try{
    await api({action:"set_owner_password",new_password:password});
    $("owner-password-new").value=""; $("owner-password-confirm").value="";
    message.textContent="رمز اختصاصی ثبت شد. ورود ایمیلی همچنان فعال است؛ برای آزمون ورود با رمز، خارج شو.";
  }catch(error){message.textContent="ثبت رمز انجام نشد: "+(error.message||"خطای نامشخص");}
  finally{button.disabled=false;}
});

$("login-form").addEventListener("submit", async (event) => {
  event.preventDefault();
  const button = $("login-form").querySelector("button[type=submit]");
  const message = $("login-message");
  const email = $("email").value.trim();
  if (!email) { message.textContent = "ایمیل حساب را وارد کن."; $("email").focus(); return; }
  button.disabled = true;
  button.textContent = "در حال ارسال لینک…";
  message.textContent = "";
  try {
    const { error } = await supabase.auth.signInWithOtp({
      email,
      options: { emailRedirectTo: resolveAuthRedirectUrl(), shouldCreateUser: false }
    });
    if (error) throw error;
    message.textContent = "لینک ورود به ایمیل ارسال شد. صندوق ورودی و پوشه هرزنامه را بررسی کن؛ لینک فقط برای حساب موجود است.";
  } catch (error) {
    message.textContent = "ارسال لینک ورود ناموفق بود: " + (error.message || "خطای ناشناخته");
    setConnection("ارسال لینک ناموفق");
  } finally {
    button.disabled = false;
    button.innerHTML = 'ارسال لینک ورود <span>←</span>';
  }
});

$("logout").addEventListener("click", async () => {
  await supabase.auth.signOut();
  showLogin();
});
$("back-home").addEventListener("click", () => navigateBackOneLevel());

async function refreshTajOperatorInviteControl(session) {
  const button=$("taj-operator-invite");
  if(!button)return;
  button.classList.add("hidden");
  state.isOrgOwner=false;
  if(!session?.user?.id || session.user.app_metadata?.dashboard_role==="taj_operator")return;
  const {data,error}=await supabase.from("organization_members")
    .select("role,status")
    .eq("user_id",session.user.id)
    .eq("role","owner")
    .eq("status","active")
    .limit(1);
  if(error) return;
  state.isOrgOwner=Array.isArray(data)&&data.length>0;
  if(state.isOrgOwner)button.classList.remove("hidden");
}

$("taj-operator-invite").addEventListener("click",async()=>{
  const button=$("taj-operator-invite");
  if(!state.session||!state.isOrgOwner)return;
  if(!window.confirm("دعوت‌نامه ورود با دسترسی محدود به TAJ برای Zahramirsaeedi82@gmail.com ارسال شود؟"))return;
  button.disabled=true;
  const previous=button.textContent;
  button.textContent="در حال ارسال دعوت‌نامه…";
  try{
    const {data,error}=await supabase.functions.invoke("alfa-taj-operator-invite",{body:{action:"invite"}});
    if(error)throw error;
    if(data?.error)throw new Error(data.error);
    showMessage(data?.message||"درخواست دعوت اجرا شد؛ وضعیت را بررسی کن.");
    button.textContent=data?.status==="invitation_sent"?"دعوت‌نامه ارسال شد":"همگام‌سازی حساب انجام شد";
  }catch(error){
    showMessage("ارسال دعوت‌نامه ناموفق بود: "+(error.message||"خطای نامشخص"));
    button.textContent=previous;
  }finally{
    button.disabled=false;
  }
});

let authLoadInProgress = false;
supabase.auth.onAuthStateChange((event, session) => {
  if(event==="PASSWORD_RECOVERY" && session){showPasswordRecovery();return;}
  if (!session) { showLogin(); return; }
  showApp(session);
  if (event === "SIGNED_IN" && !authLoadInProgress) {
    authLoadInProgress = true;
    queueMicrotask(() => loadDashboard().catch(error => {
      showMessage("بارگذاری داشبورد ناموفق بود: " + error.message);
      setConnection("خطای API / Bootstrap");
    }).finally(() => { authLoadInProgress = false; }));
  }
});

const { data: initial, error: initialError } = await supabase.auth.getSession();
if (initialError) {
  showLogin();
  showMessage("خواندن نشست ناموفق بود: " + initialError.message);
} else if (initial.session && state.passwordRecovery) {
  showPasswordRecovery();
} else if (initial.session) {
  showApp(initial.session);
  try { await loadDashboard(); }
  catch (error) { showMessage("بارگذاری داشبورد ناموفق بود: " + error.message); setConnection("خطای API / Bootstrap"); }
} else {
  showLogin();
}

if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => navigator.serviceWorker.register("./sw.js").catch(() => {}));
}


/* Global tactile + ripple + quiet audio feedback for all interactive controls. */
(() => {
  const interactiveSelector = [
    "button:not(:disabled)", "a[href]", "[role='button']", "[tabindex]:not([tabindex='-1'])",
    "summary", "input[type='button']", "input[type='submit']", "input[type='reset']",
    ".dashboard-root-card", ".dashboard-child-card", ".module-orbit-circle",
    ".orbit-back", ".dashboard-level-back", ".workflow-stage-chip",
    ".dashboard-quick-card", ".workspace-action-card", ".action-card",
    ".dashboard-command-card", "[data-action]", "[data-clickable='true']"
  ].join(",");
  const storageKey = "alfa-dragon-ui-sound-enabled";
  let soundEnabled = true;
  try { const saved=localStorage.getItem(storageKey); if(saved!==null) soundEnabled=saved==="1"; } catch (_) {}
  let audioContext=null, lastSoundAt=0;

  const soundToggle=document.createElement("button");
  soundToggle.type="button";
  soundToggle.className="ui-sound-toggle";
  soundToggle.setAttribute("aria-label","خاموش کردن صدای رابط کاربری");
  soundToggle.setAttribute("aria-pressed","true");
  soundToggle.innerHTML='<span aria-hidden="true">♫</span><span class="ui-sound-label">صدا روشن</span>';
  document.body.append(soundToggle);

  const syncToggle=()=>{
    soundToggle.classList.toggle("is-muted",!soundEnabled);
    soundToggle.setAttribute("aria-pressed",String(soundEnabled));
    soundToggle.setAttribute("aria-label",soundEnabled?"خاموش کردن صدای رابط کاربری":"روشن کردن صدای رابط کاربری");
    soundToggle.querySelector(".ui-sound-label").textContent=soundEnabled?"صدا روشن":"صدا خاموش";
  };
  syncToggle();

  function playSoftTick(){
    if(!soundEnabled)return;
    const now=performance.now();
    if(now-lastSoundAt<65)return;
    lastSoundAt=now;    try{
      const AudioContextClass=window.AudioContext||window.webkitAudioContext;
      if(!AudioContextClass)return;
      audioContext ||= new AudioContextClass();
      if(audioContext.state==="suspended") audioContext.resume();
      const oscillator=audioContext.createOscillator(),gain=audioContext.createGain(),time=audioContext.currentTime;
      oscillator.type="sine";
      oscillator.frequency.setValueAtTime(1080,time);
      oscillator.frequency.exponentialRampToValueAtTime(720,time+0.04);
      gain.gain.setValueAtTime(0.0001,time);
      gain.gain.exponentialRampToValueAtTime(0.026,time+0.006);
      gain.gain.exponentialRampToValueAtTime(0.0001,time+0.058);
      oscillator.connect(gain);gain.connect(audioContext.destination);
      oscillator.start(time);oscillator.stop(time+0.062);
    }catch(_){}
  }

  function ripple(target,event){
    if(!(target instanceof HTMLElement)||target.matches("input,textarea,select"))return;
    const rect=target.getBoundingClientRect();
    const dot=document.createElement("span");
    dot.className="ui-touch-ripple";
    dot.style.left=(event.clientX-rect.left)+"px";
    dot.style.top=(event.clientY-rect.top)+"px";
    target.append(dot);
    window.setTimeout(()=>dot.remove(),460);
  }

  document.addEventListener("pointerdown",event=>{
    if(event.pointerType==="mouse"&&event.button!==0)return;
    const target=event.target instanceof Element?event.target.closest(interactiveSelector):null;
    if(!target||target.disabled||target.getAttribute("aria-disabled")==="true")return;
    target.classList.remove("ui-press-feedback");
    void target.offsetWidth;
    target.classList.add("ui-press-feedback");
    window.setTimeout(()=>target.classList.remove("ui-press-feedback"),190);
    ripple(target,event);
    playSoftTick();
  },{capture:true,passive:true});

  document.addEventListener("click",event=>{
    const target=event.target instanceof Element?event.target.closest(interactiveSelector):null;
    if(!target||target.disabled||target.getAttribute("aria-disabled")==="true")return;
    // Keyboard and assistive-technology activation has no preceding pointerdown.
    if(event.detail===0)playSoftTick();
  },true);

  soundToggle.addEventListener("click",()=>{
    soundEnabled=!soundEnabled;
    try{localStorage.setItem(storageKey,soundEnabled?"1":"0");}catch(_){}
    syncToggle();
  });
})();

/* Intentional-touch guard for module navigation; scrolling never selects a nearby card. */
(() => {
  const selector=".module-orbit-circle,.dashboard-root-card,.dashboard-child-card,.dashboard-module-card,.root-card,.module-card,.workflow-stage-chip";
  let touch=null;
  document.addEventListener("pointerdown",event=>{
    if(!["touch","pen"].includes(event.pointerType))return;
    const target=event.target instanceof Element?event.target.closest(selector):null;
    if(!target)return;
    touch={target,x:event.clientX,y:event.clientY,moved:false,at:performance.now(),pointerId:event.pointerId};
  },{capture:true,passive:true});
  document.addEventListener("pointermove",event=>{
    if(!touch||!["touch","pen"].includes(event.pointerType))return;
    if(touch.pointerId!==undefined&&event.pointerId!==undefined&&touch.pointerId!==event.pointerId)return;
    if(Math.hypot(event.clientX-touch.x,event.clientY-touch.y)>10)touch.moved=true;
  },{capture:true,passive:true});
  document.addEventListener("pointercancel",event=>{
    if(!touch||(touch.pointerId!==undefined&&event.pointerId!==undefined&&touch.pointerId!==event.pointerId))return;
    touch=null;
  },{capture:true,passive:true});
  document.addEventListener("click",event=>{
    if(!touch||performance.now()-touch.at>900)return;
    const target=event.target instanceof Element?event.target.closest(selector):null;
    if(!target||!(target===touch.target||touch.target.contains(target)))return;
    const rect=target.getBoundingClientRect();
    const x=event.detail===0||!event.clientX?touch.x:event.clientX;
    const y=event.detail===0||!event.clientY?touch.y:event.clientY;
    const marginX=rect.width*.07,marginY=rect.height*.07;
    const outside=x<rect.left+marginX||x>rect.right-marginX||
      y<rect.top+marginY||y>rect.bottom-marginY;
    if(touch.moved||outside){
      event.preventDefault();event.stopImmediatePropagation();
    }
    touch=null;
  },true);
  document.addEventListener("pointerup",event=>{
    if(!touch||(touch.pointerId!==undefined&&event.pointerId!==undefined&&touch.pointerId!==event.pointerId))return;
    const completedTouch=touch;
    setTimeout(()=>{if(touch===completedTouch)touch=null;},950);
  },{capture:true,passive:true});
})();