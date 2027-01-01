package com.alfadragon.app

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import kotlinx.coroutines.launch
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.platform.LocalContext
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

private class NativeHistoricalRow(report: JSONObject? = null, draft: JSONObject? = null) {
    val reportId = report?.optString("id")?.takeIf { it.isNotBlank() }
    val operationId = report?.optString("operation_id")?.takeIf { it.isNotBlank() }
        ?: draft?.optString("operation_id")?.takeIf { it.isNotBlank() }
        ?: UUID.randomUUID().toString()
    val cafeId = report?.optString("cafe_id")?.takeIf { it.isNotBlank() && it != "null" }
        ?: draft?.optString("cafe_id")?.takeIf { it.isNotBlank() && it != "null" }
    private val cafe = draft?.optJSONObject("cafe") ?: JSONObject()
    private val contact = draft?.optJSONObject("contact") ?: JSONObject()
    private val visit = draft?.optJSONObject("visit") ?: JSONObject()
    var cafeName by mutableStateOf(report?.optString("cafe_name_snapshot").orEmpty().ifBlank { cafe.optString("name") })
    var managerName by mutableStateOf(report?.optString("manager_name_snapshot").orEmpty().ifBlank { contact.optString("full_name") })
    var address by mutableStateOf(report?.optString("address_snapshot").orEmpty().ifBlank { cafe.optString("address") })
    var phone by mutableStateOf(report?.optString("phone_snapshot").orEmpty().ifBlank { contact.optString("phone").ifBlank { cafe.optString("phone") } })
    var needs by mutableStateOf(report?.optString("needs_snapshot").orEmpty().ifBlank { cafe.optString("needs_summary") })
    var reportText by mutableStateOf(report?.optString("report_text").orEmpty().ifBlank { visit.optString("report_text") })
    val cooperationStatus = report?.optString("cooperation_status").orEmpty().ifBlank { visit.optString("cooperation_status").ifBlank { "negotiation" } }
    val cafeGrade = report?.optString("cafe_grade_snapshot").orEmpty().ifBlank { visit.optString("cafe_grade") }

    fun toJson(): JSONObject {
        val hasData = cafeName.isNotBlank() || reportText.isNotBlank() || managerName.isNotBlank() ||
            address.isNotBlank() || phone.isNotBlank() || needs.isNotBlank()
        return JSONObject()
            .put("report_id", reportId ?: JSONObject.NULL)
            .put("operation_id", operationId)
            .put("cafe_id", cafeId ?: JSONObject.NULL)
            .put("cafe_name_snapshot", cafeName.trim())
            .put("manager_name_snapshot", managerName.trim())
            .put("address_snapshot", address.trim())
            .put("phone_snapshot", phone.trim())
            .put("needs_snapshot", needs.trim())
            .put("report_text", reportText.trim())
            .put("cooperation_status", cooperationStatus)
            .put("cafe_grade_snapshot", if (cafeGrade.isBlank()) JSONObject.NULL else cafeGrade)
            .put("_has_data", hasData)
    }
}

@Composable
internal fun NativeHistoricalDailyFormDialog(
    dateIso: String,
    reports: List<JSONObject>,
    dailyForms: JSONArray,
    localDraftJson: String?,
    organizationId: String?,
    userId: String,
    api: ApiClient,
    onDismiss: () -> Unit,
    onSaved: (List<JSONObject>) -> Unit
) {
    val scope = rememberCoroutineScope()
    val first = reports.firstOrNull()
    val draft = runCatching { localDraftJson?.let { JSONObject(it) } }.getOrNull()
    val draftTerritory = draft?.optJSONObject("territory") ?: JSONObject()
    val event = (0 until dailyForms.length()).mapNotNull { dailyForms.optJSONObject(it) }.firstOrNull {
        it.optString("entity_table") == "taj_crm_daily_forms" &&
            it.optString("event_type") == "taj_crm_daily_form_finalized" &&
            it.optJSONObject("payload")?.optString("report_date") == dateIso
    }
    val formId = remember(dateIso, event?.optString("entity_id"), draft?.optString("form_id")) {
        event?.optString("entity_id")?.takeIf { it.isNotBlank() }
            ?: event?.optJSONObject("payload")?.optString("form_id")?.takeIf { it.isNotBlank() }
            ?: draft?.optString("form_id")?.takeIf { it.isNotBlank() }
            ?: UUID.randomUUID().toString()
    }
    val territoryId = first?.optString("territory_id")?.takeIf { it.isNotBlank() && it != "null" }
        ?: event?.optJSONObject("payload")?.optString("territory_id")?.takeIf { it.isNotBlank() && it != "null" }
        ?: draft?.optString("territory_id")?.takeIf { it.isNotBlank() && it != "null" }
    var territoryName by remember(dateIso) { mutableStateOf(first?.optString("territory_name_snapshot").orEmpty().ifBlank { draftTerritory.optString("name").ifBlank { event?.optJSONObject("payload")?.optString("territory_name").orEmpty() } }) }
    var north by remember(dateIso) { mutableStateOf(first?.optString("north_boundary_snapshot").orEmpty().ifBlank { draftTerritory.optString("north_boundary") }) }
    var south by remember(dateIso) { mutableStateOf(first?.optString("south_boundary_snapshot").orEmpty().ifBlank { draftTerritory.optString("south_boundary") }) }
    var east by remember(dateIso) { mutableStateOf(first?.optString("east_boundary_snapshot").orEmpty().ifBlank { draftTerritory.optString("east_boundary") }) }
    var west by remember(dateIso) { mutableStateOf(first?.optString("west_boundary_snapshot").orEmpty().ifBlank { draftTerritory.optString("west_boundary") }) }
    val rows = remember(dateIso) {
        val source = reports.sortedBy { it.optString("created_at") }
        val savedDraftRows = draft?.optJSONArray("rows") ?: JSONArray()
        mutableStateListOf<NativeHistoricalRow>().apply {
            for (index in 0 until 20) {
                val report = source.getOrNull(index)
                val draftRow = if (report == null) savedDraftRows.optJSONObject(index) else null
                add(NativeHistoricalRow(report, draftRow))
            }
        }
    }
    var previewReady by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }

    Dialog(onDismissRequest = { if (!busy) onDismiss() }) {
        Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "historical-form-card-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
            Column(
                Modifier.fillMaxWidth().heightIn(max = 720.dp).verticalScroll(rememberScrollState()).padding(12.dp),
                verticalArrangement = Arrangement.spacedBy(7.dp)
            ) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("فرم روزانه ویزیت • ${JalaliCalendar.fromGregorian(java.time.LocalDate.parse(dateIso))}", fontWeight = FontWeight.Bold)
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-historical-form-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy, onClick = onDismiss) { Text("× بستن") }
                }
                Text("بخش ثابت محدوده و مرزها", fontWeight = FontWeight.SemiBold)
                OutlinedTextField(territoryName, { territoryName = it; previewReady = false }, label = { Text("نام محدوده / محله") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(north, { north = it; previewReady = false }, label = { Text("مرز شمالی") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(south, { south = it; previewReady = false }, label = { Text("مرز جنوبی") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(east, { east = it; previewReady = false }, label = { Text("مرز شرقی") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(west, { west = it; previewReady = false }, label = { Text("مرز غربی") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                Text("بخش متغیر • ۲۰ ردیف", fontWeight = FontWeight.SemiBold)
                rows.forEachIndexed { index, row ->
                    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "historical-form-card-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                        Column(Modifier.padding(9.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                            Text("ردیف ${index + 1}", fontWeight = FontWeight.Bold)
                            OutlinedTextField(row.cafeName, { row.cafeName = it; previewReady = false }, label = { Text("نام کافه") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                            OutlinedTextField(row.managerName, { row.managerName = it; previewReady = false }, label = { Text("نام مدیر") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                            OutlinedTextField(row.address, { row.address = it; previewReady = false }, label = { Text("آدرس") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                            OutlinedTextField(row.phone, { row.phone = it; previewReady = false }, label = { Text("شماره تماس") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                            OutlinedTextField(row.needs, { row.needs = it; previewReady = false }, label = { Text("لاین‌های مصرفی") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                            OutlinedTextField(row.reportText, { row.reportText = it; previewReady = false }, label = { Text("گزارش مذاکره") }, modifier = Modifier.fillMaxWidth(), minLines = 3)
                        }
                    }
                }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Button(enabled = !busy && territoryName.isNotBlank(), onClick = {
                    val payloadRows = JSONArray()
                    var invalid = false
                    rows.forEach { row ->
                        val json = row.toJson()
                        val hasData = json.optBoolean("_has_data")
                        json.remove("_has_data")
                        if (hasData) {
                            if (json.isNull("report_id") && (json.optString("cafe_name_snapshot").isBlank() || json.optString("report_text").length < 3)) invalid = true
                            payloadRows.put(json)
                        }
                    }
                    if (payloadRows.length() == 0 || invalid) {
                        error = if (invalid) "هر ردیف جدید باید نام کافه و حداقل سه نویسه گزارش مذاکره داشته باشد." else "حداقل یک ردیف دارای اطلاعات لازم است."
                        previewReady = false
                    } else {
                        error = "پیش‌نمایش ${payloadRows.length()} ردیف آماده است. برای ذخیره دوباره تأیید کن."
                        previewReady = true
                    }
                }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-historical-form-button-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) { Text("پیش‌نمایش فرم روزانه") }
                Button(enabled = previewReady && !busy, onClick = {
                    busy = true
                    error = ""
                    scope.launch {
                        try {
                            require(!organizationId.isNullOrBlank()) { "سازمان فعال در دسترس نیست." }
                            val payloadRows = JSONArray()
                            rows.forEach { row ->
                                val json = row.toJson()
                                val hasData = json.optBoolean("_has_data")
                                json.remove("_has_data")
                                if (hasData) payloadRows.put(json)
                            }
                            val result = api.rpc("taj_crm_manager_daily_form_commit", JSONObject()
                                .put("p_organization_id", organizationId)
                                .put("p_form_id", formId)
                                .put("p_report_date", dateIso)
                                .put("p_territory_id", territoryId ?: JSONObject.NULL)
                                .put("p_territory", JSONObject().put("name", territoryName.trim())
                                    .put("north_boundary", north.trim()).put("south_boundary", south.trim())
                                    .put("east_boundary", east.trim()).put("west_boundary", west.trim()))
                                .put("p_rows", payloadRows)
                                .put("p_confirm", true))
                            if (!result.optBoolean("saved")) throw IllegalStateException("ذخیره فرم روزانه از سرور تأیید نشد.")
                            val readback = api.readAll("taj.crm", "visit_reports", 500, JSONObject().put("visit_date", dateIso))
                            val refreshed = (0 until readback.length()).mapNotNull { readback.optJSONObject(it) }
                                .filter { it.optString("status") == "final" }
                            if (refreshed.isEmpty()) throw IllegalStateException("بازخوانی گزارش‌های نهایی این روز ناموفق بود.")
                            onSaved(refreshed)
                        } catch (e: Exception) {
                            error = e.message ?: "ذخیره فرم روزانه ناموفق بود."
                        } finally { busy = false }
                    }
                }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-historical-form-button-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) { Text(if (busy) "در حال ذخیره…" else "تأیید نهایی و ذخیره فرم روزانه") }
            }
        }
    }
}
