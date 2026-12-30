package com.alfadragon.app

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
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
    api: ApiClient,
    onResumeDraft: () -> Unit
) {
    val today = LocalDate.now(ZoneId.of("Asia/Tehran"))
    val todayIso = today.toString()
    val currentJalali = JalaliCalendar.fromGregorian(today)
    var monthKey by remember { mutableStateOf(currentJalali.substringBeforeLast("/")) }
    var selectedDate by remember { mutableStateOf<String?>(null) }
    var selectedStatus by remember { mutableStateOf("none") }
    var selectedDraftCount by remember { mutableStateOf(0) }
    var selectedReports by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var loading by remember { mutableStateOf(false) }
    var selectedMessage by remember { mutableStateOf("") }
    val scope = rememberCoroutineScope()

    val finalDates = remember(dailyForms, reports, userId) {
        buildSet {
            for (index in 0 until dailyForms.length()) {
                val event = dailyForms.optJSONObject(index) ?: continue
                if (event.optString("actor_id") != userId ||
                    event.optString("entity_table") != "taj_crm_daily_forms" ||
                    event.optString("event_type") != "taj_crm_daily_form_finalized"
                ) continue
                val date = event.optJSONObject("payload")?.optString("report_date").orEmpty()
                if (date.isNotBlank()) add(date)
            }
            reports.forEach { report ->
                if (report.optString("status") == "final") {
                    val date = report.optString("visit_date").take(10)
                    if (date.isNotBlank()) add(date)
                }
            }
        }
    }

    val year = monthKey.substringBefore("/").toInt()
    val month = monthKey.substringAfter("/").toInt()
    val monthStart = JalaliCalendar.toGregorian("$year/${month.toString().padStart(2, '0')}/01")
    val nextYear = if (month == 12) year + 1 else year
    val nextMonth = if (month == 12) 1 else month + 1
    val nextMonthStart = JalaliCalendar.toGregorian("$nextYear/${nextMonth.toString().padStart(2, '0')}/01")
    val daysInMonth = ChronoUnit.DAYS.between(monthStart, nextMonthStart).toInt()
    val leadingCells = (monthStart.dayOfWeek.value + 1) % 7
    val cells = buildList<Int?> {
        repeat(leadingCells) { add(null) }
        repeat(daysInMonth) { add(it + 1) }
    }
    val draftDates = remember(monthKey, daysInMonth, userId) {
        buildSet {
            for (day in 1..daysInMonth) {
                val iso = JalaliCalendar.toGregorian("$year/${month.toString().padStart(2, '0')}/${day.toString().padStart(2, '0')}").toString()
                if (!store.nativeDraft(userId, "taj-daily-form:$iso").isNullOrBlank()) add(iso)
            }
        }
    }
    val monthLabel = JalaliCalendar.fromGregorian(monthStart).substringBeforeLast("/")

    fun shiftMonth(delta: Int) {
        val total = year * 12 + (month - 1) + delta
        val shiftedYear = Math.floorDiv(total, 12)
        val shiftedMonth = Math.floorMod(total, 12) + 1
        monthKey = "$shiftedYear/${shiftedMonth.toString().padStart(2, '0')}"
        selectedDate = null
        selectedStatus = "none"
        selectedReports = emptyList()
        selectedMessage = ""
    }

    Card(Modifier.fillMaxWidth()) {
        Column(
            Modifier.fillMaxWidth().padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Row(
                Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(4.dp)
            ) {
                Text("تقویم ماهانه گزارش‌های TAJ", fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
                TextButton(onClick = { shiftMonth(-1) }) { Text("‹") }
                Text(monthLabel, fontWeight = FontWeight.Bold)
                TextButton(onClick = { shiftMonth(1) }) { Text("›") }
            }
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                listOf("ش", "ی", "د", "س", "چ", "پ", "ج").forEach { label ->
                    Text(label, modifier = Modifier.weight(1f), textAlign = TextAlign.Center, style = MaterialTheme.typography.labelSmall)
                }
            }
            cells.chunked(7).forEach { week ->
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    week.forEach { day ->
                        if (day == null) {
                            Spacer(Modifier.weight(1f).height(34.dp))
                        } else {
                            val iso = JalaliCalendar.toGregorian("$year/${month.toString().padStart(2, '0')}/${day.toString().padStart(2, '0')}").toString()
                            val isFinal = finalDates.contains(iso)
                            val isDraft = draftDates.contains(iso)
                            val background = when {
                                isFinal -> Color(0xFF2E7D32)
                                isDraft -> Color(0xFFFFC107)
                                else -> MaterialTheme.colorScheme.surfaceVariant
                            }
                            val foreground = when {
                                isFinal -> Color.White
                                isDraft -> Color.Black
                                else -> MaterialTheme.colorScheme.onSurfaceVariant
                            }
                            Button(
                                onClick = {
                                    selectedDate = iso
                                    selectedReports = emptyList()
                                    selectedMessage = ""
                                    selectedDraftCount = 0
                                    if (isFinal) {
                                        selectedStatus = "final"
                                        loading = true
                                        scope.launch {
                                            try {
                                                val dayRows = api.readAll("taj.crm", "visit_reports", 500, JSONObject().put("visit_date", iso))
                                                selectedReports = (0 until dayRows.length()).mapNotNull { dayRows.optJSONObject(it) }
                                                    .sortedByDescending { it.optString("created_at") }
                                            } catch (e: Exception) {
                                                selectedMessage = e.message ?: "خواندن گزارش‌های این روز ناموفق بود."
                                            } finally {
                                                loading = false
                                            }
                                        }
                                    } else if (isDraft) {
                                        selectedStatus = "draft"
                                        val saved = store.nativeDraft(userId, "taj-daily-form:$iso")
                                        selectedDraftCount = runCatching {
                                            JSONObject(saved ?: "{}").optJSONArray("rows")?.length() ?: 0
                                        }.getOrDefault(0)
                                    } else {
                                        selectedStatus = "none"
                                    }
                                },
                                modifier = Modifier.weight(1f).height(34.dp),
                                contentPadding = PaddingValues(0.dp),
                                shape = RoundedCornerShape(8.dp),
                                colors = ButtonDefaults.buttonColors(containerColor = background, contentColor = foreground)
                            ) {
                                Text(day.toString(), style = MaterialTheme.typography.labelSmall)
                            }
                        }
                    }
                    repeat(7 - week.size) { Spacer(Modifier.weight(1f).height(34.dp)) }
                }
            }
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Text("● نهایی", color = Color(0xFF2E7D32), style = MaterialTheme.typography.labelSmall)
                Text("● پیش‌نویس", color = Color(0xFFFFC107), style = MaterialTheme.typography.labelSmall)
                Text("خالی", color = MaterialTheme.colorScheme.onSurfaceVariant, style = MaterialTheme.typography.labelSmall)
            }
            selectedDate?.let { iso ->
                Text("روز انتخاب‌شده: ${JalaliCalendar.fromGregorian(LocalDate.parse(iso))}", fontWeight = FontWeight.SemiBold)
                when {
                    loading -> Text("در حال دریافت گزارش‌های این روز…")
                    selectedStatus == "final" -> {
                        if (selectedReports.isEmpty()) {
                            Text(selectedMessage.ifBlank { "برای این روز فرم نهایی ثبت شده، اما ردیفی برای نمایش دریافت نشد." }, style = MaterialTheme.typography.bodySmall)
                        } else {
                            Text("${selectedReports.size} گزارش نهایی", style = MaterialTheme.typography.labelSmall)
                            selectedReports.take(20).forEach { report ->
                                Card(Modifier.fillMaxWidth()) {
                                    Column(Modifier.padding(10.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                                        Text(report.optString("cafe_name_snapshot", "گزارش مستقل"), fontWeight = FontWeight.SemiBold)
                                        Text(report.optString("report_text"), style = MaterialTheme.typography.bodySmall)
                                    }
                                }
                            }
                        }
                    }
                    selectedStatus == "draft" -> {
                        Text("پیش‌نویس محلی: $selectedDraftCount ردیف", style = MaterialTheme.typography.bodySmall)
                        if (iso == todayIso) {
                            Button(onClick = onResumeDraft, modifier = Modifier.fillMaxWidth()) { Text("ادامه پیش‌نویس امروز") }
                        } else {
                            Text("این پیش‌نویس متعلق به روز دیگری است و از اینجا فقط قابل بازبینی است.", style = MaterialTheme.typography.bodySmall)
                        }
                    }
                    else -> Text("برای این روز گزارش یا پیش‌نویس ثبت‌شده‌ای وجود ندارد.", style = MaterialTheme.typography.bodySmall)
                }
            }
        }
    }
}
