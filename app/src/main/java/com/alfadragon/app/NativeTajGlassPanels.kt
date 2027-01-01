package com.alfadragon.app

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import org.json.JSONObject
import java.time.LocalDate
import java.time.ZoneId
import java.time.YearMonth
import java.time.DayOfWeek
import java.time.Instant
import java.time.OffsetDateTime

private val GlassWhite = Color(0xFFF7F8FA)
private val GlassPink = Color(0xFFFF168D)
private val GlassOrange = Color(0xFFFF7417)

@Composable
internal fun NativeTajGlassPanel(title: String, subtitle: String? = null, content: @Composable ColumnScope.() -> Unit) {
    val shape = RoundedCornerShape(22.dp)
    Column(
        Modifier.fillMaxWidth().shadow(12.dp, shape).clip(shape)
            .background(Brush.linearGradient(listOf(Color(0xFF858D97), Color(0xE8171717), Color(0xFF25252B))))
            .border(BorderStroke(1.dp, Brush.linearGradient(listOf(GlassPink, Color(0xFFCAD0D7), GlassPink))), shape)
            .padding(14.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        Text(title, color = GlassWhite, fontWeight = FontWeight.Bold, fontSize = 16.sp)
        if (!subtitle.isNullOrBlank()) Text(subtitle, color = Color(0xFFE0E4E8), fontSize = 11.sp)
        content()
    }
}

@Composable
private fun GlassMetric(label: String, value: String, modifier: Modifier = Modifier) {
    Column(modifier.clip(RoundedCornerShape(14.dp)).background(Color(0xAA171717))
        .border(1.dp, Color(0x88FF168D), RoundedCornerShape(14.dp)).padding(10.dp)) {
        Text(label, color = Color(0xFFE0E4E8), fontSize = 10.sp)
        Text(value, color = Color.White, fontSize = 21.sp, fontWeight = FontWeight.Black)
    }
}

@Composable
internal fun NativeTajHistoryAnalytics(reports: List<JSONObject>) {
    var search by remember { mutableStateOf("") }
    var month by remember { mutableStateOf("همه") }
    var fromDate by remember { mutableStateOf("") }
    var toDate by remember { mutableStateOf("") }
    var region by remember { mutableStateOf("همه") }
    var expanded by remember { mutableStateOf("") }
    var trendMode by remember { mutableStateOf("روزانه") }
    var visibleCount by remember { mutableStateOf(25) }
    val today = remember { LocalDate.now(ZoneId.of("Asia/Tehran")) }
    fun date(row: JSONObject) = runCatching { LocalDate.parse(row.optString("visit_date").take(10)) }.getOrNull()
    fun jalaliMonth(row: JSONObject) = date(row)?.let { JalaliCalendar.fromGregorian(it).take(7) } ?: "بدون تاریخ"
    val months = reports.map { jalaliMonth(it) }.distinct().sortedDescending().take(6)
    val regions = reports.map { it.optString("territory_name_snapshot").ifBlank { "بدون محدوده" } }.distinct().sorted()
    val fromGregorian = fromDate.takeIf { it.isNotBlank() }?.let { runCatching { JalaliCalendar.toGregorian(it) }.getOrNull() }
    val toGregorian = toDate.takeIf { it.isNotBlank() }?.let { runCatching { JalaliCalendar.toGregorian(it) }.getOrNull() }
    val dateRangeInvalid = (fromDate.isNotBlank() && fromGregorian == null) ||
        (toDate.isNotBlank() && toGregorian == null) ||
        (fromGregorian != null && toGregorian != null && fromGregorian.isAfter(toGregorian))
    val filtered = reports.filter { row ->
        val term = search.trim()
        val matches = term.isBlank() || listOf("cafe_name_snapshot","manager_name_snapshot","phone_snapshot","report_text","territory_name_snapshot","address_snapshot").any { row.optString(it).contains(term, true) }
        val visitDay = date(row)
        val dateMatches = (fromGregorian == null || visitDay?.isBefore(fromGregorian) == false) &&
            (toGregorian == null || visitDay?.isAfter(toGregorian) == false)
        matches && !dateRangeInvalid && dateMatches && (month == "همه" || jalaliMonth(row) == month) &&
            (region == "همه" || row.optString("territory_name_snapshot").ifBlank { "بدون محدوده" } == region)
    }
    val daily = filtered.count { date(it) == today }
    val weekly = filtered.count { date(it)?.let { d -> !d.isAfter(today) && !d.isBefore(today.minusDays(6)) } == true }
    val monthly = filtered.count { date(it)?.let { d -> d.year == today.year && d.month == today.month } == true }
    val trendLabels: List<String>
    val trendCounts: List<Int>
    when (trendMode) {
        "هفتگی" -> {
            val starts = (5 downTo 0).map { today.minusWeeks(it.toLong()).with(DayOfWeek.MONDAY) }
            trendLabels = starts.map { JalaliCalendar.fromGregorian(it).takeLast(5) }
            trendCounts = starts.map { start -> filtered.count { row -> date(row)?.let { !it.isBefore(start) && it.isBefore(start.plusWeeks(1)) } == true } }
        }
        "ماهانه" -> {
            val monthsRange = (5 downTo 0).map { YearMonth.from(today).minusMonths(it.toLong()) }
            trendLabels = monthsRange.map { JalaliCalendar.fromGregorian(it.atDay(1)).take(7) }
            trendCounts = monthsRange.map { monthKey -> filtered.count { row -> date(row)?.let { YearMonth.from(it) == monthKey } == true } }
        }
        else -> {
            val days = (6 downTo 0).map { today.minusDays(it.toLong()) }
            trendLabels = days.map { JalaliCalendar.fromGregorian(it).takeLast(5) }
            trendCounts = days.map { day -> filtered.count { date(it) == day } }
        }
    }
    NativeTajGlassPanel("تاریخچه و تحلیل عملکرد TAJ", "آمار، نمودار، مقایسه محدوده‌ها و فهرست گزارش‌ها با فیلترهای هماهنگ") {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            GlassMetric("امروز", daily.toString(), Modifier.weight(1f))
            GlassMetric("۷ روز اخیر", weekly.toString(), Modifier.weight(1f))
            GlassMetric("ماه جاری", monthly.toString(), Modifier.weight(1f))
        }
        GlassMetric("محدوده‌های پوشش‌داده‌شده", filtered.map { it.optString("territory_name_snapshot").ifBlank { "بدون محدوده" } }.distinct().count { it != "بدون محدوده" }.toString(), Modifier.fillMaxWidth())
        Text("نمودار روند فعالیت", color = Color.White, fontWeight = FontWeight.SemiBold)
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
            listOf("روزانه","هفتگی","ماهانه").forEach { mode ->
                FilterChip(selected = trendMode == mode, onClick = { trendMode = mode }, label = { Text(mode) })
            }
        }
        Row(Modifier.fillMaxWidth().height(100.dp), horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.Bottom) {
            val maxCount = (trendCounts.maxOrNull() ?: 0).coerceAtLeast(1)
            trendLabels.forEachIndexed { index, label ->
                Column(Modifier.weight(1f), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Bottom) {
                    Text(trendCounts[index].toString(), color = Color.White, fontSize = 9.sp)
                    Box(Modifier.fillMaxWidth(0.62f).height((trendCounts[index].toFloat() / maxCount * 58f).coerceAtLeast(4f).dp)
                        .clip(RoundedCornerShape(topStart = 6.dp, topEnd = 6.dp))
                        .background(Brush.verticalGradient(listOf(GlassPink, GlassOrange))))
                    Text(label, color = Color(0xFFE0E4E8), fontSize = 8.sp)
                }
            }
        }
        Text("مقایسه محدوده‌ها", color = Color.White, fontWeight = FontWeight.SemiBold)
        val counts = filtered.groupingBy { it.optString("territory_name_snapshot").ifBlank { "بدون محدوده" } }.eachCount().entries.sortedByDescending { it.value }.take(5)
        counts.forEach { entry ->
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text(entry.key, color = Color.White, modifier = Modifier.weight(1f), fontSize = 11.sp)
                Text(entry.value.toString(), color = Color(0xFFFFC08F), fontWeight = FontWeight.Bold)
            }
        }
        OutlinedTextField(search, { search = it }, Modifier.fillMaxWidth(),  label = { Text("جست‌وجوی مشتری یا موضوع") }, singleLine = true, colors = OutlinedTextFieldDefaults.colors(focusedTextColor = Color.White, unfocusedTextColor = Color.White, focusedLabelColor = Color.White, unfocusedLabelColor = Color(0xFFE0E4E8), focusedBorderColor = GlassPink, unfocusedBorderColor = Color(0xFFCAD0D7)))
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(7.dp)) {
            OutlinedTextField(fromDate, { fromDate = it }, Modifier.weight(1f), label = { Text("از تاریخ شمسی") }, placeholder = { Text("۱۴۰۵/۱۰/۰۱") }, singleLine = true, colors = OutlinedTextFieldDefaults.colors(focusedTextColor = Color.White, unfocusedTextColor = Color.White, focusedLabelColor = Color.White, unfocusedLabelColor = Color(0xFFE0E4E8), focusedBorderColor = GlassPink, unfocusedBorderColor = Color(0xFFCAD0D7)))
            OutlinedTextField(toDate, { toDate = it }, Modifier.weight(1f), label = { Text("تا تاریخ شمسی") }, placeholder = { Text("۱۴۰۵/۱۰/۳۰") }, singleLine = true, colors = OutlinedTextFieldDefaults.colors(focusedTextColor = Color.White, unfocusedTextColor = Color.White, focusedLabelColor = Color.White, unfocusedLabelColor = Color(0xFFE0E4E8), focusedBorderColor = GlassPink, unfocusedBorderColor = Color(0xFFCAD0D7)))
        }
        if (dateRangeInvalid) Text("بازه تاریخ شمسی معتبر نیست؛ قالب سال/ماه/روز را بررسی کن.", color = Color(0xFFFF7777), fontSize = 10.sp)
        Text("فیلتر ماه شمسی", color = Color.White, fontWeight = FontWeight.SemiBold)
        Row(Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
            (listOf("همه") + months).forEach { value -> FilterChip(selected = month == value, onClick = { month = value }, label = { Text(value) }) }
        }
        Text("فیلتر محدوده", color = Color.White, fontWeight = FontWeight.SemiBold)
        Row(Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
            (listOf("همه") + regions).forEach { value -> FilterChip(selected = region == value, onClick = { region = value }, label = { Text(value) }) }
        }
        Text("گزارش‌ها (" + filtered.size + ")", color = Color.White, fontWeight = FontWeight.SemiBold)
        filtered.sortedByDescending { it.optString("visit_date") }.take(visibleCount).forEach { row ->
            val id = row.optString("id")
            val isExpanded = expanded == id
            Card(Modifier.fillMaxWidth(), shape = RoundedCornerShape(14.dp),
                colors = CardDefaults.cardColors(containerColor = Color(0xAA171717)),
                border = BorderStroke(1.dp, Color(0x88BFC6CE))) {
                Column(Modifier.padding(10.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text(row.optString("cafe_name_snapshot").ifBlank { "گزارش مستقل" }, color = Color.White, fontWeight = FontWeight.Bold)
                    val rawDate = row.optString("visit_date").take(10)
                    val shownDate = runCatching { JalaliCalendar.fromGregorian(LocalDate.parse(rawDate)) }.getOrDefault(rawDate)
                    Text(shownDate + " • " + row.optString("territory_name_snapshot"), color = Color(0xFFFFC08F), fontSize = 10.sp)
                    Text("مدیر: " + row.optString("manager_name_snapshot").ifBlank { "ثبت نشده" } + " • تلفن: " + row.optString("phone_snapshot").ifBlank { "ثبت نشده" }, color = Color(0xFFE0E4E8), fontSize = 10.sp)
                    if (isExpanded) {
                        Text("شرح: " + row.optString("report_text").ifBlank { "ثبت نشده" }, color = Color.White, fontSize = 11.sp)
                        Text("آدرس: " + row.optString("address_snapshot").ifBlank { "ثبت نشده" }, color = Color.White, fontSize = 11.sp)
                        Text("نیازها: " + row.optString("needs_snapshot").ifBlank { "ثبت نشده" }, color = Color.White, fontSize = 11.sp)
                        Text("وضعیت: " + row.optString("status") + " • همکاری: " + row.optString("cooperation_status"), color = Color.White, fontSize = 10.sp)
                    }
                    TextButton(onClick = { expanded = if (isExpanded) "" else id }) { Text(if (isExpanded) "بستن جزئیات" else "مشاهده جزئیات کامل") }
                }
            }
        }
        if (visibleCount < filtered.size) {
            TextButton(onClick = { visibleCount = (visibleCount + 25).coerceAtMost(filtered.size) }) {
                Text("نمایش گزارش‌های بیشتر • " + (filtered.size - visibleCount) + " باقی‌مانده")
            }
        }
        if (filtered.isEmpty()) Text("با فیلترهای فعلی گزارشی پیدا نشد.", color = Color.White)
    }
}

private fun formatTajGlassDate(value: String): String {
    if (value.isBlank()) return "—"
    val zone = ZoneId.of("Asia/Tehran")
    val day = runCatching { OffsetDateTime.parse(value).atZoneSameInstant(zone).toLocalDate() }
        .recoverCatching { Instant.parse(value).atZone(zone).toLocalDate() }
        .recoverCatching { LocalDate.parse(value.take(10)) }.getOrNull() ?: return value
    return JalaliCalendar.fromGregorian(day)
}

@Composable
internal fun NativeTajFollowupCommandCenter(followups: List<JSONObject>, cafes: List<JSONObject>, onOpenMissions: () -> Unit, onOpen: (JSONObject) -> Unit) {
    var search by remember { mutableStateOf("") }
    var lane by remember { mutableStateOf("همه") }
    var area by remember { mutableStateOf("همه محدوده‌ها") }
    val now = System.currentTimeMillis()
    fun due(row: JSONObject) = runCatching { Instant.parse(row.optString("due_at")).toEpochMilli() }
        .recoverCatching { OffsetDateTime.parse(row.optString("due_at")).toInstant().toEpochMilli() }
        .recoverCatching { LocalDate.parse(row.optString("due_at").take(10)).atStartOfDay(ZoneId.of("Asia/Tehran")).toInstant().toEpochMilli() }
        .getOrNull()
    fun isFinal(row: JSONObject) = row.optString("status") in setOf("done","completed","cancelled","closed","failed")
    val open = followups.filterNot { isFinal(it) }
    val areas = cafes.map { it.optString("area").ifBlank { it.optString("neighborhood") } }.filter { it.isNotBlank() }.distinct().sorted()
    val overdueRows = open.filter { due(it)?.let { t -> t < now } == true }
    val upcomingRows = open.filter { due(it)?.let { t -> t in now..(now + 3L * 86400000) } == true }
    val scheduledRows = open.filter { due(it)?.let { t -> t > now + 3L * 86400000 } == true }
    val unscheduledRows = open.filter { due(it) == null }
    val overdue = open.count { due(it)?.let { t -> t < now } == true }
    val upcoming = open.count { due(it)?.let { t -> t in now..(now + 3L * 86400000) } == true }
    val filtered = open.filter { row ->
        val cafe = cafes.firstOrNull { it.optString("id") == row.optString("cafe_id") }
        val term = search.trim()
        val textMatch = term.isBlank() || row.optString("title").contains(term, true) ||
            row.optString("details").contains(term, true) || cafe?.optString("name").orEmpty().contains(term, true)
        val time = due(row)
        val areaMatch = area == "همه محدوده‌ها" || cafe?.optString("area").orEmpty().ifBlank { cafe?.optString("neighborhood").orEmpty() } == area
        textMatch && areaMatch && when (lane) {
            "عقب‌افتاده" -> time != null && time < now
            "سه روز آینده" -> time != null && time in now..(now + 3L * 86400000)
            "برنامه‌ریزی‌شده" -> time != null && time > now + 3L * 86400000
            "بدون موعد" -> time == null
            else -> true
        }
    }.sortedBy { due(it) ?: Long.MAX_VALUE }
    NativeTajGlassPanel("مرکز فرماندهی پیگیری‌ها", "خط زمانی هوشمند • فرصت مشتری • اولویت‌بندی • برنامه‌ریز فروش میدانی") {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            GlassMetric("باز", open.size.toString(), Modifier.weight(1f))
            GlassMetric("عقب‌افتاده", overdue.toString(), Modifier.weight(1f))
            GlassMetric("۳ روز آینده", upcoming.toString(), Modifier.weight(1f))
        }
        TextButton(onClick = onOpenMissions, modifier = Modifier.fillMaxWidth()) {
            Text("بازکردن برنامه‌ریز فروش میدانی و زمان‌بندی مأموریت‌ها")
        }
        OutlinedTextField(search, { search = it }, Modifier.fillMaxWidth(), label = { Text("جست‌وجوی مشتری یا موضوع") }, singleLine = true, colors = OutlinedTextFieldDefaults.colors(focusedTextColor = Color.White, unfocusedTextColor = Color.White, focusedLabelColor = Color.White, unfocusedLabelColor = Color(0xFFE0E4E8), focusedBorderColor = GlassPink, unfocusedBorderColor = Color(0xFFCAD0D7)))
        Row(Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
            listOf("همه","عقب‌افتاده","سه روز آینده","برنامه‌ریزی‌شده","بدون موعد").forEach { value -> FilterChip(selected = lane == value, onClick = { lane = value }, label = { Text(value) }) }
        }
        Text("برنامه‌ریز فروش میدانی • فیلتر محدوده", color = Color.White, fontWeight = FontWeight.SemiBold)
        Row(Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
            (listOf("همه محدوده‌ها") + areas).forEach { value -> FilterChip(selected = area == value, onClick = { area = value }, label = { Text(value) }) }
        }
        Text("خط زمانی و کارت فرصت مشتری", color = Color.White, fontWeight = FontWeight.SemiBold)
        filtered.take(20).forEach { row ->
            val cafe = cafes.firstOrNull { it.optString("id") == row.optString("cafe_id") }
            val late = due(row)?.let { it < now } == true
            Card(Modifier.fillMaxWidth(), shape = RoundedCornerShape(14.dp),
                colors = CardDefaults.cardColors(containerColor = Color(0xAA171717)),
                border = BorderStroke(1.dp, if (late) Color(0xFFFF5B5B) else Color(0x88BFC6CE))) {
                Row(Modifier.fillMaxWidth().padding(10.dp), verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                        Text(cafe?.optString("name").orEmpty().ifBlank { row.optString("title") }, color = Color.White, fontWeight = FontWeight.Bold)
                        Text(row.optString("title"), color = Color(0xFFFFC08F), fontSize = 11.sp)
                        Text("موعد: " + formatTajGlassDate(row.optString("due_at")) + " • " + if (late) "عقب‌افتاده" else "در برنامه", color = if (late) Color(0xFFFF7777) else Color(0xFFE0E4E8), fontSize = 10.sp)
                        Text("تماس: " + cafe?.optString("phone").orEmpty().ifBlank { "ثبت نشده" } + " • محدوده: " + cafe?.optString("area").orEmpty().ifBlank { cafe?.optString("neighborhood").orEmpty().ifBlank { "ثبت نشده" } }, color = Color(0xFFE0E4E8), fontSize = 10.sp)
                        Text(row.optString("details").ifBlank { row.optString("notes") }, color = Color(0xFFE0E4E8), fontSize = 10.sp, maxLines = 2)
                    }
                    TextButton(onClick = { onOpen(row) }) { Text("اقدام") }
                }
            }
        }
        Text("تخته اولویت‌بندی • Kanban", color = Color.White, fontWeight = FontWeight.SemiBold)
        Row(Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            listOf("عقب‌افتاده" to overdueRows, "نزدیک موعد" to upcomingRows, "برنامه‌ریزی‌شده" to scheduledRows, "بدون موعد" to unscheduledRows).forEach { (title, items) ->
                Column(Modifier.width(176.dp).clip(RoundedCornerShape(14.dp)).background(Color(0xAA171717))
                    .border(1.dp, Color(0x88BFC6CE), RoundedCornerShape(14.dp)).padding(8.dp),
                    verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Text(title + " • " + items.size, color = Color.White, fontWeight = FontWeight.Bold, fontSize = 11.sp)
                    items.take(4).forEach { item ->
                        val customer = cafes.firstOrNull { it.optString("id") == item.optString("cafe_id") }?.optString("name").orEmpty()
                        Text(customer.ifBlank { item.optString("title") }, color = Color(0xFFFFC08F), fontSize = 10.sp, maxLines = 2)
                        TextButton(onClick = { onOpen(item) }) { Text("بازکردن اقدام") }
                    }
                }
            }
        }
        if (filtered.isEmpty()) Text("پیگیری بازی با این فیلتر وجود ندارد.", color = Color.White)
        Text("تخته اولویت‌بندی: " + overdueRows.size + " عقب‌افتاده • " + upcomingRows.size + " نزدیک موعد • " + scheduledRows.size + " برنامه‌ریزی‌شده • " + unscheduledRows.size + " بدون موعد", color = Color(0xFFE0E4E8), fontSize = 10.sp)
    }
}
