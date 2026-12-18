import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { strToU8, zipSync, unzipSync, strFromU8 } from "npm:fflate@0.8.2";
const headers = { "content-type": "application/json" };
const sha256Bytes=async(data:Uint8Array)=>{
  const copy=new Uint8Array(data);
  return new Uint8Array(await crypto.subtle.digest("SHA-256",copy.buffer as ArrayBuffer));
};
const digest=async(data:Uint8Array)=>[...await sha256Bytes(data)].map(b=>b.toString(16).padStart(2,"0")).join("");
const dropboxContentHash=async(data:Uint8Array)=>{const blockSize=4*1024*1024;const hashes:Uint8Array[]=[];for(let offset=0;offset<data.length;offset+=blockSize){hashes.push(await sha256Bytes(data.subarray(offset,Math.min(offset+blockSize,data.length))));}const joined=new Uint8Array(hashes.length*32);hashes.forEach((h,i)=>joined.set(h,i*32));return digest(joined);};
const tehranDay=(now:Date)=>{const parts=new Intl.DateTimeFormat("en-CA",{timeZone:"Asia/Tehran",year:"numeric",month:"2-digit",day:"2-digit"}).formatToParts(now);const get=(t:string)=>parts.find(p=>p.type===t)?.value||"00";return `${get("year")}-${get("month")}-${get("day")}`;};
Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("Method not allowed", { status:405 });
  const url=Deno.env.get("SUPABASE_URL"), key=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if(!url||!key) return new Response(JSON.stringify({error:"Missing Supabase runtime configuration"}),{status:500,headers});
  const supabase=createClient(url,key,{auth:{persistSession:false,autoRefreshToken:false}});
  const supplied=req.headers.get("x-alfa-backup-token")||"";
  const {data:authorized,error:authError}=await supabase.rpc("alfa_dragon_validate_backup_token",{p_token:supplied});
  if(authError||authorized!==true) return new Response(JSON.stringify({error:"Unauthorized"}),{status:401,headers});
  const body=await req.json().catch(()=>({}));
  const now=new Date(),day=tehranDay(now);
  if(body.mode==="dropbox"){
    const {data:credentials,error:credentialsError}=await supabase.rpc("alfa_dragon_get_dropbox_credentials");
    if(credentialsError||!credentials?.app_key||!credentials?.refresh_token) return new Response(JSON.stringify({error:"Dropbox OAuth is not connected. Configure the app key and authorize Dropbox first."}),{status:409,headers});
    const form=new URLSearchParams({grant_type:"refresh_token",refresh_token:credentials.refresh_token,client_id:credentials.app_key});
    const tokenResponse=await fetch("https://api.dropboxapi.com/oauth2/token",{method:"POST",headers:{"content-type":"application/x-www-form-urlencoded"},body:form});
    const tokenData=await tokenResponse.json().catch(()=>({}));
    if(!tokenResponse.ok||!tokenData.access_token) return new Response(JSON.stringify({error:"Dropbox token refresh failed. Reauthorize the Dropbox connection."}),{status:502,headers});
    const accessToken=tokenData.access_token;
    const {data:archives,error:archivesError}=await supabase.rpc("alfa_dragon_list_pending_dropbox_archives");
    if(archivesError) throw archivesError;
    const uploaded:any[]=[],failed:any[]=[];
    const folders=new Set<string>();
    for(const archive of (archives||[])){
      try{
        const folder=`/${archive.archive_date}`;
        if(!folders.has(folder)){
          const folderResponse=await fetch("https://api.dropboxapi.com/2/files/create_folder_v2",{method:"POST",headers:{Authorization:`Bearer ${accessToken}`,"content-type":"application/json"},body:JSON.stringify({path:folder,autorename:false})});
          if(!folderResponse.ok&&folderResponse.status!==409) throw new Error("Could not create Dropbox archive folder");
          folders.add(folder);
        }
        const {data:blob,error:downloadError}=await supabase.storage.from("alfa-dragon-backups").download(archive.storage_path);
        if(downloadError||!blob) throw downloadError||new Error("Could not download Supabase archive");
        const bytes=new Uint8Array(await blob.arrayBuffer());
        if(await digest(bytes)!==archive.sha256) throw new Error("Supabase archive checksum does not match its catalog record");
        const remotePath=`${folder}/${archive.file_name}`;
        const uploadResponse=await fetch("https://content.dropboxapi.com/2/files/upload",{method:"POST",headers:{Authorization:`Bearer ${accessToken}`,"Dropbox-API-Arg":JSON.stringify({path:remotePath,mode:"add",autorename:false,mute:true}),"content-type":"application/octet-stream"},body:bytes});
        const uploadData=await uploadResponse.json().catch(()=>({}));
        if(!uploadResponse.ok) throw new Error("Dropbox file upload failed");
        const expectedDropboxHash=await dropboxContentHash(bytes);
        if(Number(uploadData.size)!==bytes.length||uploadData.content_hash!==expectedDropboxHash) throw new Error("Dropbox upload content-hash verification failed");
        const {error:registerError}=await supabase.rpc("alfa_dragon_register_dropbox_copy",{
          p_archive_id:archive.archive_id,p_remote_path:uploadData.path_display||remotePath,
          p_remote_file_id:uploadData.id||null,p_remote_content_hash:uploadData.content_hash||null
        });
        if(registerError) throw registerError;
        uploaded.push({archive_id:archive.archive_id,archive_type:archive.archive_type,path:uploadData.path_display||remotePath,size:bytes.length});
      }catch(e){
        failed.push({archive_id:archive.archive_id,archive_type:archive.archive_type,error:String(e).slice(0,300)});
      }
    }
    const reportDay=new Date(day+"T12:00:00Z");
    reportDay.setUTCDate(reportDay.getUTCDate()-1);
    const reportDate=reportDay.toISOString().slice(0,10);
    const {data:reports,error:reportsError}=await supabase.from("daily_operation_reports")
      .select("organization_id,report_date,status,pdf_path,zip_path,pdf_sha256,zip_sha256,manifest")
      .eq("report_date",reportDate).eq("status","complete");
    if(reportsError) throw reportsError;
    if(!reports?.length) failed.push({archive_id:null,archive_type:"daily_operational_report",error:"NO_COMPLETE_REPORT_FOR_PREVIOUS_TEHRAN_DAY"});
    const reportFolder="/"+reportDate;
    if(reports?.length&&!folders.has(reportFolder)){
      const folderResponse=await fetch("https://api.dropboxapi.com/2/files/create_folder_v2",{method:"POST",headers:{Authorization:`Bearer ${accessToken}`,"content-type":"application/json"},body:JSON.stringify({path:reportFolder,autorename:false})});
      if(!folderResponse.ok&&folderResponse.status!==409) throw new Error("Could not create Dropbox operational-report folder");
      folders.add(reportFolder);
    }
    for(const report of (reports||[])){
      const reportFiles=[
        {type:"daily_operational_report_pdf",name:"operations.pdf",path:report.pdf_path,sha256:report.pdf_sha256},
        {type:"daily_operational_report_zip",name:"operations.zip",path:report.zip_path,sha256:report.zip_sha256}
      ];
      const reportUploadedFiles:any[]=[];
      let reportUploadFailed=false;
      for(const file of reportFiles){
        try{
          if(!file.path||!file.sha256) throw new Error("Report file path or SHA-256 is missing");
          const {data:blob,error:downloadError}=await supabase.storage.from("alfa-dragon-operational-reports").download(file.path);
          if(downloadError||!blob) throw downloadError||new Error("Could not download operational report from Supabase Storage");
          const bytes=new Uint8Array(await blob.arrayBuffer());
          if(await digest(bytes)!==file.sha256) throw new Error("Operational report SHA-256 does not match its report record");
          const remotePath=`${reportFolder}/${report.organization_id}-${file.name}`;
          const uploadResponse=await fetch("https://content.dropboxapi.com/2/files/upload",{method:"POST",headers:{Authorization:`Bearer ${accessToken}`,"Dropbox-API-Arg":JSON.stringify({path:remotePath,mode:"add",autorename:false,mute:true}),"content-type":"application/octet-stream"},body:bytes});
          const uploadData=await uploadResponse.json().catch(()=>({}));
          if(!uploadResponse.ok) throw new Error("Dropbox operational-report upload failed");
          const expectedDropboxHash=await dropboxContentHash(bytes);
          if(Number(uploadData.size)!==bytes.length||uploadData.content_hash!==expectedDropboxHash) throw new Error("Dropbox operational-report content-hash verification failed");
          const path=uploadData.path_display||remotePath;
          const fileRecord={type:file.type,name:file.name,path,file_id:uploadData.id||null,content_hash:uploadData.content_hash,size_bytes:bytes.length};
          reportUploadedFiles.push(fileRecord);
          uploaded.push({archive_id:null,archive_type:file.type,report_date:reportDate,path,size:bytes.length});
        }catch(e){
          reportUploadFailed=true;
          failed.push({archive_id:null,archive_type:file.type,report_date:reportDate,error:String(e).slice(0,300)});
        }
      }
      if(!reportUploadFailed&&reportUploadedFiles.length===2){
        const nextManifest={...(report.manifest||{}),dropbox:{provider:"dropbox",verified_at:new Date().toISOString(),files:reportUploadedFiles}};
        const {error:manifestError}=await supabase.from("daily_operation_reports").update({manifest:nextManifest,updated_at:new Date().toISOString()})
          .eq("organization_id",report.organization_id).eq("report_date",reportDate);
        if(manifestError) failed.push({archive_id:null,archive_type:"daily_operational_report_manifest",report_date:reportDate,error:String(manifestError).slice(0,300)});
      }
    }
    return new Response(JSON.stringify({status:failed.length?"partial":"verified",provider:"dropbox",report_date:reportDate,uploaded_count:uploaded.length,failed_count:failed.length,uploaded,failed}),{status:failed.length?207:200,headers});
  }
  if(body.mode==="verify_existing"){
    const {data:credentials,error:credentialsError}=await supabase.rpc("alfa_dragon_get_dropbox_credentials");
    if(credentialsError||!credentials?.app_key||!credentials?.refresh_token) return new Response(JSON.stringify({error:"Dropbox OAuth is not connected."}),{status:409,headers});
    const form=new URLSearchParams({grant_type:"refresh_token",refresh_token:credentials.refresh_token,client_id:credentials.app_key});
    const tokenResponse=await fetch("https://api.dropboxapi.com/oauth2/token",{method:"POST",headers:{"content-type":"application/x-www-form-urlencoded"},body:form});
    const tokenData=await tokenResponse.json().catch(()=>({}));
    if(!tokenResponse.ok||!tokenData.access_token) return new Response(JSON.stringify({error:"Dropbox token refresh failed."}),{status:502,headers});
    const accessToken=tokenData.access_token;
    const {data:archives,error:archivesError}=await supabase.rpc("alfa_dragon_list_unverified_dropbox_archives");
    if(archivesError) throw archivesError;
    const verified:any[]=[],failed:any[]=[];
    for(const archive of (archives||[])){
      try{
        const {data:blob,error:downloadError}=await supabase.storage.from("alfa-dragon-backups").download(archive.storage_path);
        if(downloadError||!blob) throw downloadError||new Error("LOCAL_ARCHIVE_DOWNLOAD_FAILED");
        const bytes=new Uint8Array(await blob.arrayBuffer());
        if(bytes.length!==Number(archive.size_bytes)||await digest(bytes)!==archive.sha256) throw new Error("LOCAL_ARCHIVE_CHECKSUM_MISMATCH");
        const remotePath=`/${archive.archive_date}/${archive.file_name}`;
        const metaResponse=await fetch("https://api.dropboxapi.com/2/files/get_metadata",{method:"POST",headers:{Authorization:`Bearer ${accessToken}`,"content-type":"application/json"},body:JSON.stringify({path:remotePath,include_deleted:false})});
        const meta=await metaResponse.json().catch(()=>({}));
        if(!metaResponse.ok||meta[".tag"]!=="file") throw new Error("DROPBOX_FILE_NOT_FOUND_IN_APP_FOLDER");
        const expectedHash=await dropboxContentHash(bytes);
        if(Number(meta.size)!==bytes.length||meta.content_hash!==expectedHash) throw new Error("REMOTE_CONTENT_HASH_MISMATCH");
        const {error:registerError}=await supabase.rpc("alfa_dragon_register_dropbox_copy",{
          p_archive_id:archive.archive_id,p_remote_path:meta.path_display||remotePath,
          p_remote_file_id:meta.id||null,p_remote_content_hash:meta.content_hash
        });
        if(registerError) throw registerError;
        verified.push({archive_id:archive.archive_id,archive_date:archive.archive_date,archive_type:archive.archive_type,path:meta.path_display||remotePath,size:bytes.length});
      }catch(e){
        failed.push({archive_id:archive.archive_id,archive_date:archive.archive_date,archive_type:archive.archive_type,error:String(e).slice(0,250)});
      }
    }
    return new Response(JSON.stringify({status:failed.length?"partial":"verified",mode:"verify_existing",checked_count:(archives||[]).length,verified_count:verified.length,failed_count:failed.length,verified,failed}),{status:failed.length?207:200,headers});
  }
  if(body.mode==="database"){
    const {data:snapshot,error:snapshotError}=await supabase.rpc("alfa_dragon_export_database_snapshot");
    if(snapshotError||!snapshot) throw snapshotError||new Error("Database snapshot RPC returned no data");
    const publicTables=new Map<string,any[]>();
    for(const table of snapshot.tables||[]){
      if(table.schema==="public") publicTables.set(table.table,Array.isArray(table.rows)?table.rows:[]);
    }
    const registryTables=["dashboard_config","dashboard_modules","dashboard_workflows"];
    const registryModules=publicTables.get("dashboard_modules")||[];
    const registryWorkflows=publicTables.get("dashboard_workflows")||[];
    const enabledModules=registryModules.filter((m:any)=>m.is_enabled===true);
    const enabledWorkflows=registryWorkflows.filter((w:any)=>w.is_enabled===true);
    const rootKeys=enabledModules.filter((m:any)=>m.parent_key===null).map((m:any)=>String(m.module_key)).sort();
    const expectedRootKeys=["alfa","growth","smart","taj"];
    const moduleKeys=new Set(enabledModules.map((m:any)=>String(m.module_key)));
    const workflowKeys=new Set(enabledWorkflows.map((w:any)=>String(w.module_key)));
    const registryCoverage={
      schema_version:1,
      source_tables:registryTables,
      table_row_counts:Object.fromEntries(registryTables.map(name=>[name,(publicTables.get(name)||[]).length])),
      root_keys:rootKeys,
      expected_root_keys:expectedRootKeys,
      root_registry_valid:rootKeys.join("|")===expectedRootKeys.join("|"),
      enabled_module_count:enabledModules.length,
      enabled_workflow_count:enabledWorkflows.length,
      missing_workflows:enabledModules.filter((m:any)=>!workflowKeys.has(String(m.module_key))).map((m:any)=>m.module_key),
      orphan_workflows:enabledWorkflows.filter((w:any)=>!moduleKeys.has(String(w.module_key))).map((w:any)=>w.module_key),
      workflows:enabledWorkflows.map((w:any)=>({
        module_key:w.module_key,
        workflow_version:w.workflow_version,
        write_policy:w.write_policy,
        source_tables:Array.isArray(w.source_tables)?w.source_tables:[]
      })).sort((a:any,b:any)=>String(a.module_key).localeCompare(String(b.module_key)))
    };
    snapshot.module_coverage={...(snapshot.module_coverage||{}),registry:registryCoverage};
    const tableCount=Array.isArray(snapshot.tables)?snapshot.tables.length:0;
    const totalRows=(snapshot.tables||[]).reduce((n:number,t:any)=>n+Number(t.row_count||0),0);
    const manifest={product:"ALFA DRAGON",archive_type:"logical_database_snapshot",snapshot_format:snapshot.format,schema_version:2,module_registry_schema_version:1,created_at:now.toISOString(),table_count:tableCount,view_count:Array.isArray(snapshot.views)?snapshot.views.length:0,total_rows:totalRows,excluded_objects:snapshot.excluded_objects,module_coverage:snapshot.module_coverage,verification:"SHA-256, ZIP integrity, table count, row count and module/workflow registry coverage checked"};
    const snapshotJson=JSON.stringify(snapshot);
    const zipped=zipSync({"manifest.json":strToU8(JSON.stringify(manifest,null,2)),"database_snapshot.json":strToU8(snapshotJson)},{level:6});
    const sha256=await digest(zipped),filename=`alfa-dragon-database-${day}-${now.getTime()}.zip`,path=`database/${day}/${filename}`;
    const {error:uploadError}=await supabase.storage.from("alfa-dragon-backups").upload(path,zipped,{contentType:"application/zip",upsert:true});
    if(uploadError)throw uploadError;
    const {data:download,error:downloadError}=await supabase.storage.from("alfa-dragon-backups").download(path);
    if(downloadError||!download)throw downloadError||new Error("Could not read uploaded database snapshot");
    const uploadedBytes=new Uint8Array(await download.arrayBuffer());
    if(await digest(uploadedBytes)!==sha256)throw new Error("Database snapshot SHA-256 verification failed");
    const unpacked=unzipSync(uploadedBytes);
    const restoredSnapshotBytes=unpacked["database_snapshot.json"]||new Uint8Array();
    if(await digest(restoredSnapshotBytes)!==await digest(strToU8(snapshotJson))) throw new Error("Database snapshot extraction verification failed");
    const restoredSnapshot=JSON.parse(strFromU8(restoredSnapshotBytes));
    const restoredTableCount=(restoredSnapshot.tables||[]).length;
    const restoredRows=(restoredSnapshot.tables||[]).reduce((n:number,t:any)=>n+Number(t.row_count||0),0);
    if(restoredTableCount!==tableCount||restoredRows!==totalRows)throw new Error("Database snapshot verification failed: table/row count mismatch");
    const {data:archiveId,error:registerError}=await supabase.rpc("alfa_dragon_register_database_archive",{
      p_archive_date:day,p_file_name:filename,p_storage_path:path,p_size_bytes:zipped.length,p_sha256:sha256,p_manifest:manifest
    });
    if(registerError)throw registerError;
    return new Response(JSON.stringify({status:"verified",restore_test:"passed",archive_id:archiveId,archive_type:"logical_database_snapshot",storage_path:path,table_count:tableCount,total_rows:totalRows,archive_size_bytes:zipped.length,sha256,excluded_objects:snapshot.excluded_objects}),{status:200,headers});
  }
  if(body.mode==="storage"){
    const sourceBucket="alfa-dragon-documents";
    const files:Record<string,Uint8Array>={};
    const fileManifest:any[]=[];
    async function walk(prefix:string){
      let offset=0;
      while(true){
        const {data,error}=await supabase.storage.from(sourceBucket).list(prefix,{limit:1000,offset,sortBy:{column:"name",order:"asc"}});
        if(error) throw error;
        const items=data||[];
        for(const item of items){
          const objectPath=prefix?`${prefix}/${item.name}`:item.name;
          if(!item.id) await walk(objectPath);
          else {
            const {data:blob,error:downloadError}=await supabase.storage.from(sourceBucket).download(objectPath);
            if(downloadError||!blob) throw downloadError||new Error(`Could not download ${objectPath}`);
            const bytes=new Uint8Array(await blob.arrayBuffer());
            files[`files/${objectPath}`]=bytes;
            fileManifest.push({path:objectPath,size_bytes:bytes.length,content_type:item.metadata?.mimetype||null});
          }
        }
        if(items.length<1000) break;
        offset+=items.length;
      }
    }
    await walk("");
    const manifest={product:"ALFA DRAGON",archive_type:"storage_objects",source_bucket:sourceBucket,schema_version:1,created_at:now.toISOString(),file_count:fileManifest.length,total_size_bytes:fileManifest.reduce((n,f)=>n+f.size_bytes,0),files:fileManifest,format:"Original file bytes in ZIP; SHA-256 and ZIP entry count verified after upload"};
    files["manifest.json"]=strToU8(JSON.stringify(manifest,null,2));
    const zipped=zipSync(files,{level:6}),sha256=await digest(zipped);
    const filename=`alfa-dragon-storage-${day}-${now.getTime()}.zip`,path=`storage/${day}/${filename}`;
    const {error:uploadError}=await supabase.storage.from("alfa-dragon-backups").upload(path,zipped,{contentType:"application/zip",upsert:true});
    if(uploadError) throw uploadError;
    const {data:download,error:downloadError}=await supabase.storage.from("alfa-dragon-backups").download(path);
    if(downloadError||!download) throw downloadError||new Error("Could not read uploaded storage archive");
    const uploadedBytes=new Uint8Array(await download.arrayBuffer());
    if(await digest(uploadedBytes)!==sha256) throw new Error("Storage archive SHA-256 verification failed");
    const unpacked=unzipSync(uploadedBytes);
    const restoredManifest=JSON.parse(strFromU8(unpacked["manifest.json"]||new Uint8Array()));
    for(const [archivePath,originalBytes] of Object.entries(files)){
      const extractedBytes=unpacked[archivePath];
      if(!extractedBytes||extractedBytes.length!==originalBytes.length||await digest(extractedBytes)!==await digest(originalBytes)) throw new Error(`Storage extraction verification failed: ${archivePath}`);
    }
    const restoredFileCount=Object.keys(unpacked).filter(k=>k.startsWith("files/")).length;
    if(restoredFileCount!==fileManifest.length||restoredManifest.file_count!==fileManifest.length) throw new Error("Storage ZIP verification failed: file count mismatch");
    const {data:archiveId,error:registerError}=await supabase.rpc("alfa_dragon_register_storage_archive",{
      p_archive_date:day,p_file_name:filename,p_storage_path:path,p_size_bytes:zipped.length,p_sha256:sha256,p_manifest:manifest
    });
    if(registerError) throw registerError;
    return new Response(JSON.stringify({status:"verified",restore_test:"passed",archive_id:archiveId,source_bucket:sourceBucket,storage_bucket:"alfa-dragon-backups",storage_path:path,file_count:fileManifest.length,total_source_bytes:manifest.total_size_bytes,archive_size_bytes:zipped.length,sha256}),{status:200,headers});
  }
  const to=now;
  let from:Date;
  if(body.mode==="initial") from=new Date("1970-01-01T00:00:00.000Z");
  else {
    const {data:cursor,error:cursorError}=await supabase.rpc("alfa_dragon_latest_backup_cursor");
    if(cursorError) throw cursorError;
    const candidate=cursor?new Date(cursor):new Date(now.getTime()-24*60*60*1000);
    from=candidate<now?candidate:new Date(now.getTime()-24*60*60*1000);
  }
  const events:any[]=[];let offset=0;
  while(true){
    const {data,error}=await supabase.rpc("alfa_dragon_export_backup_events",{p_from:from.toISOString(),p_to:to.toISOString(),p_limit:5000,p_offset:offset});
    if(error)throw error;
    const page=data?.events||[];events.push(...page);
    if(page.length<5000||offset+page.length>=Number(data?.total_count||0))break;
    offset+=page.length;
  }
  const tables=[...new Set(events.map((e:any)=>e.table_name))].sort();
  const manifest={product:"ALFA DRAGON",archive_type:"operational_events",schema_version:1,created_at:now.toISOString(),range_from:from.toISOString(),range_to:to.toISOString(),event_count:events.length,table_count:tables.length,tables,format:"JSON in ZIP; SHA-256 and ZIP contents verified after upload"};
  const eventsJson=JSON.stringify(events);
  const zipped=zipSync({"manifest.json":strToU8(JSON.stringify(manifest,null,2)),"events.json":strToU8(eventsJson)},{level:6});
  const sha256=await digest(zipped),filename=`alfa-dragon-events-${day}-${now.getTime()}.zip`,path=`daily/${day}/${filename}`;
  const {error:uploadError}=await supabase.storage.from("alfa-dragon-backups").upload(path,zipped,{contentType:"application/zip",upsert:true});
  if(uploadError)throw uploadError;
  const {data:download,error:downloadError}=await supabase.storage.from("alfa-dragon-backups").download(path);
  if(downloadError||!download)throw downloadError||new Error("Could not read uploaded archive for verification");
  const uploadedBytes=new Uint8Array(await download.arrayBuffer()),verifiedHash=await digest(uploadedBytes);
  if(verifiedHash!==sha256)throw new Error("SHA-256 verification failed after upload");
  const unpacked=unzipSync(uploadedBytes);
  const restoredManifest=JSON.parse(strFromU8(unpacked["manifest.json"]||new Uint8Array()));
  const restoredEventsBytes=unpacked["events.json"]||new Uint8Array();
  if(await digest(restoredEventsBytes)!==await digest(strToU8(eventsJson)))throw new Error("Events extraction verification failed");
  const restoredEvents=JSON.parse(strFromU8(restoredEventsBytes));
  if(restoredEvents.length!==events.length||restoredManifest.event_count!==events.length)throw new Error("ZIP restore validation failed: event count mismatch");
  const {data:archiveId,error:regError}=await supabase.rpc("alfa_dragon_register_backup_archive",{
    p_archive_date:day,p_file_name:filename,p_storage_path:path,p_size_bytes:zipped.length,p_sha256:sha256,
    p_event_count:events.length,p_table_count:tables.length,p_first_event_at:events.length?events[0].occurred_at:null,
    p_last_event_at:events.length?events[events.length-1].occurred_at:null,p_manifest:manifest
  });
  if(regError)throw regError;
  return new Response(JSON.stringify({status:"verified",restore_test:"passed",archive_id:archiveId,storage_bucket:"alfa-dragon-backups",storage_path:path,size_bytes:zipped.length,sha256,event_count:events.length,table_count:tables.length,range_from:from.toISOString(),range_to:to.toISOString()}),{status:200,headers});
});