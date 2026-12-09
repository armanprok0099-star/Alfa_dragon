const fail = (message) => { throw new Error(message); };
const required = ["GITHUB_TOKEN","GITHUB_REPOSITORY","ISSUE_NUMBER","ISSUE_BODY","ISSUE_AUTHOR","ISSUE_TITLE","SUPABASE_URL","SUPABASE_PUBLISHABLE_KEY","SUPABASE_USER_ACCESS_TOKEN"];
for (const key of required) if (!process.env[key]) fail(`Missing required configuration: ${key}`);

if (process.env.ISSUE_AUTHOR !== "armanprok0099-star") fail("Unauthorized GitHub issue author");
if (!/^\[ALFA-DRAGON\]\s+READ\s+/i.test(process.env.GITHUB_EVENT_NAME === "issues" ? (process.env.ISSUE_TITLE || "") : "")) {
  // The workflow title gate is authoritative; body validation below remains strict.
}

let request;
try { request = JSON.parse(process.env.ISSUE_BODY); }
catch { fail("Issue body must contain a JSON request."); }

const allowedKeys = new Set(["action","module_key","table","limit","offset","filters"]);
if (!request || typeof request !== "object" || Array.isArray(request)) fail("Request must be a JSON object.");
for (const key of Object.keys(request)) if (!allowedKeys.has(key)) fail(`Unsupported request field: ${key}`);
if (request.action !== "read") fail("Only read-only requests are enabled in this bridge phase.");
if (typeof request.module_key !== "string" || !/^[a-z]+(?:\.[a-z]+)?$/.test(request.module_key)) fail("Invalid module_key.");
if (typeof request.table !== "string" || !/^[a-z_]+$/.test(request.table)) fail("Invalid table.");
const limit = request.limit ?? 20;
const offset = request.offset ?? 0;
if (!Number.isInteger(limit) || limit < 1 || limit > 50) fail("limit must be an integer from 1 to 50.");
if (!Number.isInteger(offset) || offset < 0 || offset > 5000) fail("offset must be an integer from 0 to 5000.");
if (request.filters !== undefined && (!request.filters || typeof request.filters !== "object" || Array.isArray(request.filters))) fail("filters must be a JSON object.");
const filters = request.filters ?? {};
if (Object.keys(filters).length > 8) fail("Too many filters.");
for (const [key,value] of Object.entries(filters)) {
  if (!/^[a-z_]+$/.test(key) || !["string","number","boolean"].includes(typeof value)) fail("Invalid filter.");
}

const base = process.env.SUPABASE_URL.replace(/\/$/, "");
const response = await fetch(`${base}/functions/v1/alfa-dragon-api`, {
  method: "POST",
  headers: {
    "content-type": "application/json",
    "apikey": process.env.SUPABASE_PUBLISHABLE_KEY,
    "authorization": `Bearer ${process.env.SUPABASE_USER_ACCESS_TOKEN}`
  },
  body: JSON.stringify({action:"read",module_key:request.module_key,table:request.table,limit,offset,filters})
});
const raw = await response.text();
let result;
try { result = JSON.parse(raw); } catch { result = { error: "API returned a non-JSON response", status: response.status }; }
if (!response.ok) result = { error: result.error || "Supabase API request failed", code: result.code || response.status, details: result.details || null };

const safeResult = JSON.stringify(result, (key,value) => {
  if (/token|secret|password|authorization|cookie/i.test(key)) return "[REDACTED]";
  return value;
}, 2).slice(0, 12000);
const comment = [
  "## ALFA DRAGON command result",
  "",
  `Status: ${response.ok ? "completed" : "failed"}`,
  `Module: ${request.module_key}`,
  `Table: ${request.table}`,
  "",
  "```json",
  safeResult,
  "```",
  "",
  "_Read-only bridge phase. No database writes are enabled._"
].join("\n");
const [owner,repo] = process.env.GITHUB_REPOSITORY.split("/");
const commentResponse = await fetch(`https://api.github.com/repos/${owner}/${repo}/issues/${process.env.ISSUE_NUMBER}/comments`, {
  method:"POST",
  headers:{
    "authorization":`Bearer ${process.env.GITHUB_TOKEN}`,
    "accept":"application/vnd.github+json",
    "x-github-api-version":"2022-11-28",
    "content-type":"application/json"
  },
  body:JSON.stringify({body:comment})
});
if (!commentResponse.ok) fail(`Could not publish result comment (HTTP ${commentResponse.status}).`);
console.log("Command result published to the originating GitHub issue.");
