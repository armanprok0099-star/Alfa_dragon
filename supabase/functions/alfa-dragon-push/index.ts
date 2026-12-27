import webpush from "npm:web-push@3.6.7";
import { createClient } from "npm:@supabase/supabase-js@2.95.0";
const corsHeaders={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, apikey, content-type, x-client-info, x-push-worker-token","Access-Control-Allow-Methods":"POST, OPTIONS","Cache-Control":"no-store","X-Content-Type-Options":"nosniff"};
const tehranGregorianFormatter=new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"});
const tehranJalaliFormatter=new Intl.DateTimeFormat("en-US-u-ca-persian-nu-latn",{timeZone:"Asia/Tehran",year:"numeric",month:"numeric",day:"numeric"});
function dateParts(formatter:Intl.DateTimeFormat,date:Date){
 return Object.fromEntries(formatter.formatToParts(date).map(part=>[part.type,part.value]));
}
function currentTehranJalaliMonth(now=new Date()){
 const greg=dateParts(tehranGregorianFormatter,now);
 const base=Date.UTC(Number(greg.year),Number(greg.month)-1,Number(greg.day),12);
 const current=dateParts(tehranJalaliFormatter,now);
 const key=String(current.year)+"-"+String(current.month);
 let first:number|null=null,last:number|null=null;
 for(let offset=-35;offset<=35;offset++){
  const parts=dateParts(tehranJalaliFormatter,new Date(base+offset*86400000));
  if(String(parts.year)+"-"+String(parts.month)===key){if(first===null)first=offset;last=offset;}
 }
 const isoAt=(offset:number)=>{
  const p=dateParts(tehranGregorianFormatter,new Date(base+offset*86400000));
  return p.year+"-"+p.month+"-"+p.day;
 };
 return {year:Number(current.year),month:Number(current.month),day:Number(current.day),daysInMonth:(last??0)-(first??0)+1,daysRemaining:Math.max(0,last??0),start:isoAt(first??0),next:isoAt((last??0)+1)};
}
async function enqueueTajSalesTargetReminders(admin:any){
 const month=currentTehranJalaliMonth();
 const isMonthDayTwenty=month.day===20;
 const isLastFiveDays=month.day>=month.daysInMonth-4;
 if(!isMonthDayTwenty&&!isLastFiveDays)return 0;
 const {data:targets,error:targetError}=await admin.from("taj_sales_targets")
  .select("id,organization_id,user_id,target_amount_toman")
  .eq("is_enabled",true).eq("jalali_year",month.year).eq("jalali_month",month.month).limit(500);
 if(targetError)throw targetError;
 let queued=0;
 for(const target of targets||[]){
  const invoices:any[]=[];
  for(let offset=0;offset<100000;offset+=1000){
   const {data:page,error:invoiceError}=await admin.from("invoices")
    .select("total,currency,cafe_id").eq("organization_id",target.organization_id).eq("status","final")
    .not("cafe_id","is",null).gte("issue_date",month.start).lt("issue_date",month.next).range(offset,offset+999);
   if(invoiceError)throw invoiceError;
   invoices.push(...(page||[]));
   if(!page||page.length<1000)break;
  }
  const sold=invoices.reduce((sum:number,invoice:any)=>{
   const currency=String(invoice.currency||"TOMAN").toUpperCase(),amount=Number(invoice.total||0);
   return sum+(currency==="IRR"?amount/10:currency==="TOMAN"||currency==="IRT"?amount:0);
  },0);
  const targetAmount=Number(target.target_amount_toman||0),remaining=Math.max(0,targetAmount-sold);
  if(!targetAmount||remaining<=0)continue;
  const percent=Math.min(100,remaining/targetAmount*100);
  const toman=(value:number)=>new Intl.NumberFormat("fa-IR",{maximumFractionDigits:0}).format(Math.round(value))+" تومان";
  const remainingDays=Math.max(1,month.daysInMonth-month.day+1);
  const body=isMonthDayTwenty
   ? "فقط ده روز تا پایان ماه مانده و هنوز "+toman(remaining)+" (معادل "+Math.round(percent)+"٪) تا تکمیل تارگت فروش محصولات TAJ باقی مانده است. نیاز به برنامه‌ریزی و بررسی مأموریت‌ها و پیگیری‌ها داری؟"
   : "فقط "+new Intl.NumberFormat("fa-IR").format(remainingDays)+" روز تا پایان ماه مانده و هنوز "+toman(remaining)+" معادل "+Math.round(percent)+"٪ از تارگت فروش باقی مانده؛ پرقدرت ادامه بده، تو می‌تونی!";
  const dedupeKey="taj-sales-target:"+target.id+":"+month.year+"-"+month.month+"-"+month.day;
  const {error:insertError}=await admin.from("notifications").upsert({
   dedupe_key:dedupeKey,source_module:"taj",record_type:"taj_sales_target_reminder",record_id:target.id,
   title:"یادآوری تارگت فروش TAJ",body,notification_type:"reminder",scheduled_at:new Date().toISOString(),
   is_read:false,is_dismissed:false,organization_id:target.organization_id,created_by:null,
   recipient_id:target.user_id,delivery_status:"queued"
  },{onConflict:"dedupe_key",ignoreDuplicates:true});
  if(insertError)throw insertError;
  queued++;
 }
 return queued;
}

Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response(null,{status:204,headers:corsHeaders});
 if(req.method!=="POST")return new Response("Method not allowed",{status:405,headers:corsHeaders});
 try{
  const url=Deno.env.get("SUPABASE_URL"),secretMap=JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS")||"{}"),serviceKey=secretMap.default;
  if(!url||!serviceKey)throw new Error("Supabase service configuration missing");
  const admin=createClient(url,serviceKey,{auth:{persistSession:false,autoRefreshToken:false}});
  const {data:config,error:configError}=await admin.rpc("get_push_vapid_config");
  if(configError||!config?.worker_token||!config?.public_key||!config?.private_key||!config?.subject)throw new Error("Push worker configuration unavailable");
  if(req.headers.get("x-push-worker-token")!==config.worker_token)return new Response(JSON.stringify({error:"Unauthorized"}),{status:401,headers:{...corsHeaders,"Content-Type":"application/json"}});
  webpush.setVapidDetails(config.subject,config.public_key,config.private_key);
  const targetRemindersQueued=await enqueueTajSalesTargetReminders(admin);
  const {data:queue,error:queueError}=await admin.from("notifications").select("id,organization_id,recipient_id,title,body,source_module,record_type,record_id").eq("delivery_status","queued").not("recipient_id","is",null).order("created_at",{ascending:true}).limit(100);
  if(queueError)throw queueError;
  let sent=0,keptInApp=0,failed=0,processed=0;
  for(const notice of queue||[]){
   const {data:subscriptions,error:subError}=await admin.from("push_subscriptions").select("id,subscription").eq("organization_id",notice.organization_id).eq("user_id",notice.recipient_id);
   if(subError){await admin.from("notifications").update({delivery_status:"failed",delivery_error:"Subscription lookup failed"}).eq("id",notice.id);failed++;processed++;continue;}
   if(!subscriptions?.length){await admin.from("notifications").update({delivery_status:"in_app",delivery_error:"No device subscription registered"}).eq("id",notice.id);keptInApp++;processed++;continue;}
   let delivered=0,lastError="";
   const missionUrl=String(notice.record_type||"").includes("operational_mission")&&notice.record_id?"./?mission="+encodeURIComponent(notice.record_id):"./";
   const payload=JSON.stringify({title:notice.title||"ALFA DRAGON",body:notice.body||"اعلان جدید در سامانه ثبت شده است.",tag:"alfa-"+notice.id,url:missionUrl,data:{notification_id:notice.id,record_type:notice.record_type,record_id:notice.record_id,url:missionUrl}});
   for(const sub of subscriptions){try{await webpush.sendNotification(sub.subscription,payload,{TTL:86400});delivered++;}catch(error){const code=Number((error as {statusCode?:number})?.statusCode||0);lastError=code===404||code===410?"Push endpoint expired":"Push delivery failed";}}
   await admin.from("notifications").update({delivery_status:delivered?"delivered":"in_app",delivered_at:delivered?new Date().toISOString():null,delivery_error:delivered?null:(lastError||"No push delivery succeeded")}).eq("id",notice.id);
   if(delivered)sent++;else keptInApp++;processed++;
  }
  return new Response(JSON.stringify({ok:true,processed,sent,in_app:keptInApp,failed,target_reminders_queued:targetRemindersQueued}),{headers:{...corsHeaders,"Content-Type":"application/json","Cache-Control":"no-store"}});
 }catch(error){
  const message=error instanceof Error?error.message:String(error);
  return new Response(JSON.stringify({ok:false,error:message}),{status:500,headers:{...corsHeaders,"Content-Type":"application/json"}});
 }
});
