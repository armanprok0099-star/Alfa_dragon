package com.alfadragon.app

import androidx.compose.ui.platform.LocalContext

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.ui.window.Dialog
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate
import java.time.ZoneId
import java.time.temporal.ChronoUnit

@Composable
internal fun NativeCrmCalendar(
    dailyForms: JSONArray,
    reports: List<JSONObject>,
    store: SecureSessionStore,
    userId: String,
    organizationId: String?,
    canManage: Boolean,
    api: ApiClient,
    onResumeDraft: () -> Unit,
    onRefresh: () -> Unit,
    onRequestPdf: (fromDate: String, toDate: String) -> Unit
) {
    val today = LocalDate.now(ZoneId.of("Asia/Tehran"))
    val todayIso = today.toString()
    val currentArchiveYear = JalaliCalendar.fromGregorian(today).substringBefore("/").toInt()
    val months = listOf("فروردین", "اردیبهشت", "خرداد", "تیر", "مرداد", "شهریور", "مهر", "آبان", "آذر", "دی", "بهمن", "اسفند")
    var selectedYear by remember { mutableStateOf(currentArchiveYear) }
    val archiveYearLabel = selectedYear.toString().map { digit ->
        if (digit in '0'..'9') ('۰'.code + digit.code - '0'.code).toChar() else digit
    }.joinToString("")
    var archiveOpen by remember { mutableStateOf(false) }
    var selectedMonth by remember { mutableStateOf<Int?>(null) }
    var selectedDate by remember { mutableStateOf<String?>(null) }
    var selectedStatus by remember { mutableStateOf("none") }
    var selectedDraftCount by remember { mutableStateOf(0) }
    var selectedReports by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var loading by remember { mutableStateOf(false) }
    var selectedMessage by remember { mutableStateOf("") }
    var archiveEvents by remember { mutableStateOf(dailyForms) }
    var archiveReports by remember { mutableStateOf(reports) }
    var archiveLoading by remember { mutableStateOf(false) }
    var editorDate by remember { mutableStateOf<String?>(null) }
    var editorReports by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var editorDraft by remember { mutableStateOf<String?>(null) }
    var editorDailyForms by remember { mutableStateOf(dailyForms) }
    val scope = rememberCoroutineScope()

    // RLS already limits operation_events to the active organization. Do not filter by actor:
    // daily uniqueness is organization + Tehran date, not one form per individual user.
    val finalDates = remember(archiveEvents, archiveReports) {
        buildSet {
            for (index in 0 until archiveEvents.length()) {
                val event = archiveEvents.optJSONObject(index) ?: continue
                if (event.optString("entity_table") != "taj_crm_daily_forms" ||
                    event.optString("event_type") != "taj_crm_daily_form_finalized"
                ) continue
                val date = event.optJSONObject("payload")?.optString("report_date").orEmpty()
                if (date.isNotBlank()) add(date)
            }
            archiveReports.forEach { report ->
                if (report.optString("status") == "final") {
                    val date = report.optString("visit_date").take(10)
                    if (date.isNotBlank()) add(date)
                }
            }
        }
    }

    val localDraftKeys = store.nativeDraftKeys(userId, "taj-daily-form:")
    val archiveYears = remember(finalDates, localDraftKeys, currentArchiveYear) {
        buildSet {
            add(currentArchiveYear)
            finalDates.forEach { iso ->
                runCatching { JalaliCalendar.fromGregorian(LocalDate.parse(iso.take(10))).substringBefore("/").toInt() }
                    .getOrNull()?.let { add(it) }
            }
            localDraftKeys.forEach { key ->
                val iso = key.substringAfter("taj-daily-form:", "")
                runCatching { JalaliCalendar.fromGregorian(LocalDate.parse(iso.take(10))).substringBefore("/").toInt() }
                    .getOrNull()?.let(::add)
            }
        }.sortedDescending()
    }

    fun dateFor(month: Int, day: Int): LocalDate =
        JalaliCalendar.toGregorian("$selectedYear/${month.toString().padStart(2, '0')}/${day.toString().padStart(2, '0')}")

    fun dayCount(month: Int): Int {
        val start = dateFor(month, 1)
        val next = if (month == 12) JalaliCalendar.toGregorian("${selectedYear + 1}/01/01") else dateFor(month + 1, 1)
        return ChronoUnit.DAYS.between(start, next).toInt()
    }

    fun openDay(iso: String) {
        selectedDate = iso
        selectedReports = emptyList()
        selectedMessage = ""
        selectedDraftCount = 0
        if (finalDates.contains(iso)) {
            selectedStatus = "final"
            loading = true
            scope.launch {
                try {
                    val dayRows = api.readAll("taj.crm", "visit_reports", 500, JSONObject().put("visit_date", iso))
                    selectedReports = (0 until dayRows.length()).mapNotNull { dayRows.optJSONObject(it) }
                        .filter { it.optString("status") == "final" }
                        .sortedBy { it.optInt("visit_number", 0) }
                } catch (e: Exception) {
                    selectedMessage = e.message ?: "خواندن گزارش‌های این روز ناموفق بود."
                } finally {
                    loading = false
                }
            }
        } else {
            val saved = store.nativeDraft(userId, "taj-daily-form:$iso")
            if (!saved.isNullOrBlank()) {
                selectedStatus = "draft"
                selectedDraftCount = runCatching {
                    JSONObject(saved).optJSONArray("rows")?.length() ?: 0
                }.getOrDefault(0)
            } else {
                selectedStatus = "none"
            }
        }
    }

    fun openManagerEditor(iso: String) {
        if (!canManage) return
        loading = true
        selectedMessage = ""
        scope.launch {
            try {
                val dayRows = api.readAll("taj.crm", "visit_reports", 500, JSONObject().put("visit_date", iso))
                editorReports = (0 until dayRows.length()).mapNotNull { dayRows.optJSONObject(it) }
                    .filter { it.optString("status") == "final" }
                    .sortedBy { it.optString("created_at") }
                editorDraft = store.nativeDraft(userId, "taj-daily-form:$iso")
                editorDailyForms = api.readAll("taj.crm", "operation_events", 500, JSONObject()
                    .put("entity_table", "taj_crm_daily_forms")
                    .put("event_type", "taj_crm_daily_form_finalized"))
                editorDate = iso
            } catch (e: Exception) {
                selectedMessage = e.message ?: "خواندن فرم روزانه برای ویرایش ناموفق بود."
            } finally { loading = false }
        }
    }

    Column(Modifier.fillMaxWidth()) {
        Button(onClick = {
            archiveOpen = true
            selectedYear = currentArchiveYear
            selectedMonth = null
            selectedDate = null
            archiveLoading = true
            selectedMessage = ""
            scope.launch {
                try {
                    val loadedReports = api.readAll("taj.crm", "visit_reports", 500, JSONObject())
                    archiveReports = (0 until loadedReports.length()).mapNotNull { loadedReports.optJSONObject(it) }
                    archiveEvents = api.readAll("taj.crm", "operation_events", 500, JSONObject()
                        .put("entity_table", "taj_crm_daily_forms")
                        .put("event_type", "taj_crm_daily_form_finalized"))
                } catch (e: Exception) {
                    selectedMessage = e.message ?: "خواندن آرشیو گزارش ویزیت ناموفق بود."
                } finally { archiveLoading = false }
            }
        }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-crm-calendar-button-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
            Text("مشاهده سوابق گزارشات")
        }
        if (archiveOpen) Dialog(onDismissRequest = { archiveOpen = false }) {
            Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "crm-calendar-card-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                Column(
                    Modifier.fillMaxWidth().heightIn(max = 700.dp).verticalScroll(rememberScrollState()).padding(12.dp),
                    verticalArrangement = Arrangement.spacedBy(9.dp)
                ) {
            if (archiveLoading) Text("در حال دریافت سوابق واقعی گزارش و پیش‌نویس‌ها…")
            if (selectedMessage.isNotBlank()) Text(selectedMessage, color = MaterialTheme.colorScheme.error)
            if (selectedMonth == null) {
                Text("سوابق گزارش ویزیت • انتخاب سال", fontWeight = FontWeight.SemiBold)
                archiveYears.forEach { year ->
                    val yearLabel = year.toString().map { digit -> if (digit in '0'..'9') ('۰'.code + digit.code - '0'.code).toChar() else digit }.joinToString("")
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-crm-calendar-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedYear = year; selectedMonth = null; selectedDate = null }) {
                        Text(if (year == selectedYear) "✓ سال $yearLabel" else "سال $yearLabel")
                    }
                }
                Text("ماه‌های سال $archiveYearLabel", fontWeight = FontWeight.SemiBold)
                months.forEachIndexed { index, month ->
                    val monthNumber = index + 1
                    val count = (1..dayCount(monthNumber)).count { day ->
                        val iso = dateFor(monthNumber, day).toString()
                        finalDates.contains(iso) || !store.nativeDraft(userId, "taj-daily-form:$iso").isNullOrBlank()
                    }
                    Row(
                        Modifier.fillMaxWidth().background(
                            Brush.horizontalGradient(listOf(Color(0xFFEAF9FC), Color(0xFFC9EAF1), Color(0xFFF9FCFD))),
                            RoundedCornerShape(10.dp)
                        ).clickable { selectedMonth = monthNumber },
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(Modifier.weight(1f).padding(horizontal = 12.dp, vertical = 10.dp)) {
                            Text("$month $archiveYearLabel", fontWeight = FontWeight.Bold, color = Color(0xFF173B49))
                            Text(if (count == 0) "اطلاعاتی وجود ندارد" else "$count روز دارای گزارش یا پیش‌نویس", style = MaterialTheme.typography.labelSmall, color = Color(0xFF47636D))
                        }
                        Text("›", modifier = Modifier.padding(horizontal = 14.dp), color = Color(0xFF1C7187))
                    }
                }
            } else {
                val month = selectedMonth!!
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-crm-calendar-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedMonth = null; selectedDate = null }) { Text("‹ بازگشت به ماه‌ها") }
                Text("${months[month - 1]} $archiveYearLabel • انتخاب یک روز", fontWeight = FontWeight.SemiBold)
                if (selectedDate == null) {
                    (1..dayCount(month)).forEach { day ->
                        val iso = dateFor(month, day).toString()
                        val isFinal = finalDates.contains(iso)
                        val draft = store.nativeDraft(userId, "taj-daily-form:$iso")
                        val isDraft = !isFinal && !draft.isNullOrBlank()
                        val area = archiveReports.firstOrNull { it.optString("visit_date").take(10) == iso }
                            ?.optString("territory_name_snapshot").orEmpty()
                        val dayColor = when {
                            isFinal -> Color(0xFF32BD70)
                            isDraft -> Color(0xFFFFD84D)
                            else -> Color(0xFFE05252)
                        }
                        val dayTextColor = if (isFinal || isDraft) Color(0xFF172D22) else Color.White
                        val labelDate = JalaliCalendar.fromGregorian(dateFor(month, day))
                        Row(
                            Modifier.fillMaxWidth().background(dayColor, RoundedCornerShape(9.dp))
                                .padding(horizontal = 11.dp, vertical = 7.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Column(Modifier.weight(1f).clickable { openDay(iso) }.padding(vertical = 3.dp), horizontalAlignment = Alignment.Start) {
                                Text("$day ${months[month - 1]}  •  $labelDate", modifier = Modifier.fillMaxWidth(), color = dayTextColor, fontWeight = FontWeight.Bold, textAlign = TextAlign.Start)
                                Text(area.ifBlank { if (isFinal) "گزارش نهایی" else if (isDraft) "پیش‌نویس" else "" }, modifier = Modifier.fillMaxWidth(), color = dayTextColor, style = MaterialTheme.typography.labelSmall, textAlign = TextAlign.Start)
                            }
                            if (canManage) {
                                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-crm-calendar-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { openManagerEditor(iso) }) {
                                    Text(if (isFinal || isDraft) "✎" else "＋", color = Color(0xFF172D32), fontWeight = FontWeight.Bold)
                                }
                            } else {
                                Text("›", color = Color(0xFF172D32), fontWeight = FontWeight.Bold)
                            }
                        }
                    }
                    val monthStart = dateFor(month, 1).toString()
                    val monthEnd = dateFor(month, dayCount(month)).toString()
                    val monthHasFinalReports = archiveReports.any {
                        it.optString("status") == "final" && it.optString("visit_date").take(10) in monthStart..monthEnd
                    }
                    if (monthHasFinalReports) {
                        Button(
                            onClick = { onRequestPdf(monthStart, monthEnd) },
                            modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-crm-calendar-button-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)),
                            shape = RoundedCornerShape(10.dp),
                            colors = ButtonDefaults.buttonColors(containerColor = Color(0xFFE0E4E8), contentColor = Color(0xFFD63384))
                        ) { Text("PDF", fontWeight = FontWeight.Black) }
                    }
                } else {
                    val iso = selectedDate!!
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-crm-calendar-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedDate = null; selectedReports = emptyList(); selectedMessage = "" }) { Text("‹ بازگشت به روزهای ماه") }
                    Text("گزارش روز ${JalaliCalendar.fromGregorian(LocalDate.parse(iso))}", fontWeight = FontWeight.Bold)
                    when {
                        loading -> Text("در حال دریافت گزارش‌های این روز…")
                        selectedStatus == "final" -> {
                            if (selectedReports.isEmpty()) {
                                Text(selectedMessage.ifBlank { "فرم نهایی ثبت شده، اما ردیفی برای نمایش دریافت نشد." }, style = MaterialTheme.typography.bodySmall)
                            } else {
                                val first = selectedReports.first()
                                Text("محدوده: ${first.optString("territory_name_snapshot").ifBlank { "ثبت نشده" }}", fontWeight = FontWeight.SemiBold)
                                Text("مرز شمال: ${first.optString("north_boundary_snapshot").ifBlank { "ثبت نشده" }}")
                                Text("مرز جنوب: ${first.optString("south_boundary_snapshot").ifBlank { "ثبت نشده" }}")
                                Text("مرز شرق: ${first.optString("east_boundary_snapshot").ifBlank { "ثبت نشده" }}")
                                Text("مرز غرب: ${first.optString("west_boundary_snapshot").ifBlank { "ثبت نشده" }}")
                                (0 until 20).forEach { index ->
                                    val report = selectedReports.getOrNull(index)
                                    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "crm-calendar-card-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                                        Column(Modifier.padding(10.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                                            Text("ردیف ${index + 1}", fontWeight = FontWeight.Bold)
                                            Text(report?.optString("cafe_name_snapshot").orEmpty(), fontWeight = FontWeight.SemiBold)
                                            Text("مدیر: ${report?.optString("manager_name_snapshot").orEmpty()}")
                                            Text("آدرس: ${report?.optString("address_snapshot").orEmpty()}")
                                            Text("تماس: ${report?.optString("phone_snapshot").orEmpty()}")
                                            Text("لاین مصرفی: ${report?.optString("needs_snapshot").orEmpty()}")
                                            Text("گزارش مذاکره: ${report?.optString("report_text").orEmpty()}")
                                        }
                                    }
                                }
                                Button(
                                    onClick = { onRequestPdf(iso, iso) },
                                    modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-crm-calendar-button-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)),
                                    shape = RoundedCornerShape(10.dp),
                                    colors = ButtonDefaults.buttonColors(containerColor = Color(0xFFE0E4E8), contentColor = Color(0xFFD63384))
                                ) { Text("PDF", fontWeight = FontWeight.Black) }
                            }
                        }
                        selectedStatus == "draft" -> {
                            Text("پیش‌نویس این روز: $selectedDraftCount ردیف", style = MaterialTheme.typography.bodySmall)
                            if (iso == todayIso) Button(onClick = onResumeDraft, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-crm-calendar-button-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) { Text("ادامه پیش‌نویس امروز") }
                            Button(
                                onClick = {},
                                enabled = false,
                                modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-crm-calendar-button-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)),
                                shape = RoundedCornerShape(10.dp),
                                colors = ButtonDefaults.buttonColors(disabledContainerColor = Color(0xFFE0E4E8), disabledContentColor = Color(0xFFD63384))
                            ) { Text("PDF", fontWeight = FontWeight.Black) }
                            Text("این مورد پیش‌نویس است؛ PDF نهایی پس از ثبت نهایی فعال می‌شود.", style = MaterialTheme.typography.labelSmall)
                        }
                        else -> Text("هیچ موردی برای تاریخ انتخابی ثبت نشده است.", style = MaterialTheme.typography.bodySmall)
                    }
                }
                }
            }
        }
        }
    }
    editorDate?.let { iso ->
        NativeHistoricalDailyFormDialog(
            dateIso = iso,
            reports = editorReports,
            dailyForms = editorDailyForms,
            localDraftJson = editorDraft,
            organizationId = organizationId,
            userId = userId,
            api = api,
            onDismiss = { editorDate = null },
            onSaved = { refreshed ->
                selectedDate = iso
                selectedStatus = "final"
                selectedReports = refreshed
                selectedDraftCount = 0
                store.clearNativeDraft(userId, "taj-daily-form:$iso")
                editorDate = null
                onRefresh()
            }
        )
    }
}
