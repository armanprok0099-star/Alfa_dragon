import { test } from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

test("TAJ daily PDF uses one faithful data table without synthetic identity or metadata tables", async () => {
  const source = await readFile(new URL("../../supabase/functions/taj-pdf-worker/index.ts", import.meta.url), "utf8");
  const start = source.indexOf("if(isTajVisitTable){");
  const end = source.indexOf("const content:any[]=isTajVisitTable", start);
  assert.notEqual(start, -1, "TAJ daily PDF branch must exist");
  assert.notEqual(end, -1, "TAJ daily PDF branch must close before generic section reports");
  const branch = source.slice(start, end);
  assert.equal((branch.match(/table:\s*\{/g) || []).length, 1, "exactly one table is allowed in a daily TAJ PDF");
  assert.match(branch, /\.\.\.ordered\.map\(\(row:any\)=>\[/, "one PDF data row must be produced for every stored row");
  for (const column of ["نام کافه", "نام مدیر", "آدرس", "شماره موبایل", "شماره ثابت", "لاین‌های مصرفی", "گزارش مذاکره"]) {
    assert.ok(branch.includes(column), "missing original daily form column: " + column);
  }
  assert.doesNotMatch(branch, /جناب آقای|In the name of God|fixedRows|relatedTables|رکورد مرتبط/, "identity and extra data sections are prohibited");
  assert.match(branch, /value===null\|\|value===undefined\?"":fa\(value\)/, "blank source fields must remain blank");
  assert.match(branch, /cell\(row\.mobile_phone_snapshot\)/, "mobile number must come only from the stored mobile field");
  assert.doesNotMatch(branch, /mobile_phone_snapshot\|\|row\.phone_snapshot/, "legacy generic phone must not be reclassified as mobile");
});
