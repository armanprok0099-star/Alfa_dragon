package com.alfadragon.app

import androidx.compose.ui.platform.LocalContext

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate
import java.time.temporal.ChronoUnit
import java.time.ZoneId

@Composable
internal fun NativeSalesArchive(
    cafes: JSONArray,
    invoicesPreview: JSONArray,
    invoiceItemsPreview: JSONArray,
    api: ApiClient,
    onRequestPdf: (fromDate: String, toDate: String, cafeId: String?) -> Unit
) {
    val months = listOf("فروردین", "اردیبهشت", "خرداد", "تیر", "مرداد", "شهریور", "مهر", "آبان", "آذر", "دی", "بهمن", "اسفند")
    val cafeList = remember(cafes) { (0 until cafes.length()).mapNotNull { cafes.optJSONObject(it) } }
    val archiveYear = remember { JalaliCalendar.fromGregorian(LocalDate.now(ZoneId.of("Asia/Tehran"))).substringBefore("/").toInt() }
    var showReport by remember { mutableStateOf(false) }
    var showArchive by remember { mutableStateOf(false) }
    var loading by remember { mutableStateOf(false) }
    var archiveLoaded by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var invoices by remember { mutableStateOf((0 until invoicesPreview.length()).mapNotNull { invoicesPreview.optJSONObject(it) }.filter { it.optString("status") == "final" }) }
    var invoiceItems by remember { mutableStateOf((0 until invoiceItemsPreview.length()).mapNotNull { invoiceItemsPreview.optJSONObject(it) }) }
    var selectedMonth by remember { mutableStateOf<Int?>(null) }
    var selectedDate by remember { mutableStateOf<String?>(null) }
    var selectedCafeId by remember { mutableStateOf<String?>(null) }
    var fromJalali by remember { mutableStateOf("") }
    var toJalali by remember { mutableStateOf("") }
    var rangeResults by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var rangeCalculated by remember { mutableStateOf(false) }
    val scope = rememberCoroutineScope()

    LaunchedEffect(invoicesPreview, invoiceItemsPreview) {
        invoices = (0 until invoicesPreview.length()).mapNotNull { invoicesPreview.optJSONObject(it) }
            .filter { it.optString("status") == "final" }
        invoiceItems = (0 until invoiceItemsPreview.length()).mapNotNull { invoiceItemsPreview.optJSONObject(it) }
        archiveLoaded = false
    }

    fun dayCount(month: Int): Int {
        val start = JalaliCalendar.toGregorian("${archiveYear}/${month.toString().padStart(2, '0')}/01")
        val next = if (month == 12) JalaliCalendar.toGregorian("${archiveYear + 1}/01/01")
            else JalaliCalendar.toGregorian("${archiveYear}/${(month + 1).toString().padStart(2, '0')}/01")
        return ChronoUnit.DAYS.between(start, next).toInt()
    }
    fun isoFor(month: Int, day: Int): String =
        JalaliCalendar.toGregorian("${archiveYear}/${month.toString().padStart(2, '0')}/${day.toString().padStart(2, '0')}").toString()
    fun jalaliFor(iso: String): String = JalaliCalendar.fromGregorian(LocalDate.parse(iso))
    fun dayInvoices(iso: String) = invoices.filter { it.optString("issue_date").take(10) == iso && it.optString("status") == "final" }
    fun cafeName(invoice: JSONObject): String =
        cafeList.firstOrNull { it.optString("id") == invoice.optString("cafe_id") }?.optString("name")
            ?.ifBlank { invoice.optString("customer_name_snapshot") }
            ?: invoice.optString("customer_name_snapshot").ifBlank { "مشتری" }

    fun decimalSum(rows: List<JSONObject>, field: String): java.math.BigDecimal =
        rows.fold(java.math.BigDecimal.ZERO) { total, row ->
            total.add(row.optString(field).toBigDecimalOrNull() ?: java.math.BigDecimal.ZERO)
        }

    fun loadArchive() {
        if (archiveLoaded || loading) return
        loading = true
        error = ""
        scope.launch {
            try {
                val loadedInvoices = api.readAll("taj.sales", "invoices", 500, JSONObject().put("status", "final"))
                val loadedItems = api.readAll("taj.sales", "invoice_items", 500)
                invoices = (0 until loadedInvoices.length()).mapNotNull { loadedInvoices.optJSONObject(it) }
                    .filter { it.optString("status") == "final" }
                invoiceItems = (0 until loadedItems.length()).mapNotNull { loadedItems.optJSONObject(it) }
                archiveLoaded = true
            } catch (e: Exception) {
                error = e.message ?: "خواندن آرشیو فروش ناموفق بود."
            } finally { loading = false }
        }
    }

    Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Button(onClick = {
            showReport = true
            rangeCalculated = false
            rangeResults = emptyList()
            if (!archiveLoaded) loadArchive()
        }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-sales-archive-button-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) { Text("مشاهده گزارش فروش • انتخاب بازه") }
        OutlinedButton(onClick = {
            showArchive = true
            selectedMonth = null
            selectedDate = null
            selectedCafeId = null
            if (!archiveLoaded) loadArchive()
        }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-sales-archive-outlinedbutton-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) { Text("مشاهده سوابق فاکتورها • سال $archiveYear") }
    }

    if (showReport) Dialog(onDismissRequest = { showReport = false }) {
        Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "sales-archive-card-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
            Column(Modifier.fillMaxWidth().heightIn(max = 700.dp).verticalScroll(rememberScrollState()).padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("گزارش فروش TAJ", fontWeight = FontWeight.Bold)
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-sales-archive-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { showReport = false }) { Text("× بستن") }
                }
                Text("بازه را با تاریخ شمسی تهران مشخص کن.", style = MaterialTheme.typography.bodySmall)
                OutlinedTextField(fromJalali, { fromJalali = it; rangeCalculated = false }, label = { Text("از تاریخ (سال/ماه/روز)") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(toJalali, { toJalali = it; rangeCalculated = false }, label = { Text("تا تاریخ (سال/ماه/روز)") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                Button(enabled = !loading && archiveLoaded, onClick = {
                    try {
                        val from = JalaliCalendar.toGregorian(fromJalali).toString()
                        val to = JalaliCalendar.toGregorian(toJalali).toString()
                        require(to >= from) { "تاریخ شروع نباید بعد از تاریخ پایان باشد." }
                        rangeResults = invoices.filter { it.optString("issue_date").take(10) in from..to }
                        rangeCalculated = true
                        error = ""
                    } catch (e: Exception) { error = e.message ?: "بازه تاریخ معتبر نیست." }
                }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-sales-archive-button-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) { Text("محاسبه گزارش فروش") }
                if (loading) Text("در حال دریافت فاکتورهای نهایی…")
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                if (rangeCalculated) {
                    if (rangeResults.isEmpty()) {
                        Text("در بازه انتخاب‌شده فاکتور نهایی ثبت‌شده‌ای وجود ندارد.")
                    } else {
                        val totals = rangeResults.groupBy { it.optString("currency", "TOMAN") }
                        totals.forEach { (currency, rows) ->
                            Text("جمع فروش: ${decimalSum(rows, "total").toPlainString()} ${if (currency == "IRR") "ریال" else "تومان"}", fontWeight = FontWeight.Bold)
                        }
                        Text("تعداد فاکتور: ${rangeResults.size}")
                        totals.forEach { (currency, rows) ->
                            val currencyLabel = if (currency == "IRR") "ریال" else "تومان"
                            Text("میانگین مبلغ هر فاکتور ($currencyLabel): ${decimalSum(rows, "total").divide(java.math.BigDecimal.valueOf(rows.size.toLong()), 2, java.math.RoundingMode.HALF_UP).toPlainString()}", style = MaterialTheme.typography.bodySmall)
                        }
                        val selectedIds = rangeResults.map { it.optString("id") }.toSet()
                        val productGroups = invoiceItems.filter { it.optString("invoice_id") in selectedIds }
                            .groupBy { it.optString("product_name_snapshot").ifBlank { "محصول ثبت‌شده" } to it.optString("unit").ifBlank { "واحد ثبت‌نشده" } }
                        if (productGroups.isNotEmpty()) {
                            Text("تحلیل اقلام فروخته‌شده در بازه", fontWeight = FontWeight.SemiBold)
                            productGroups.forEach { (productKey, items) ->
                                Text("${productKey.first} • مقدار: ${items.fold(java.math.BigDecimal.ZERO) { total, item -> total.add(item.optString("quantity").toBigDecimalOrNull() ?: java.math.BigDecimal.ZERO) }.toPlainString()} ${productKey.second} • مبلغ: ${decimalSum(items, "line_total").toPlainString()}", style = MaterialTheme.typography.bodySmall)
                            }
                        }
                        rangeResults.sortedBy { it.optString("issue_date") }.forEach { invoice ->
                            Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "sales-archive-card-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                                Column(Modifier.padding(9.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                                    Text(cafeName(invoice), fontWeight = FontWeight.SemiBold)
                                    Text("تاریخ: ${jalaliFor(invoice.optString("issue_date").take(10))}")
                                    invoiceItems.filter { it.optString("invoice_id") == invoice.optString("id") }.sortedBy { it.optInt("sort_order", 0) }.forEach { item ->
                                        Text("${item.optString("product_name_snapshot")} • ${item.optString("quantity")} ${item.optString("unit")} × ${item.optString("unit_price")} = ${item.optString("line_total")}", style = MaterialTheme.typography.bodySmall)
                                    }
                                    Text("جمع فاکتور: ${invoice.optString("total")} ${invoice.optString("currency")}", fontWeight = FontWeight.Bold)
                                }
                            }
                        }
                        Button(onClick = {
                            val from = JalaliCalendar.toGregorian(fromJalali).toString()
                            val to = JalaliCalendar.toGregorian(toJalali).toString()
                            onRequestPdf(from, to, null)
                        }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-sales-archive-button-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) { Text("خروجی PDF همین بازه") }
                    }
                }
            }
        }
    }

    if (showArchive) Dialog(onDismissRequest = { showArchive = false }) {
        Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "sales-archive-card-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
            Column(Modifier.fillMaxWidth().heightIn(max = 700.dp).verticalScroll(rememberScrollState()).padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("سوابق فاکتورها • $archiveYear", fontWeight = FontWeight.Bold)
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-sales-archive-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { showArchive = false }) { Text("× بستن") }
                }
                if (loading) Text("در حال دریافت سوابق واقعی فروش…")
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                if (selectedMonth == null) {
                    for ((index, month) in months.withIndex()) {
                        Row(
                            Modifier.fillMaxWidth().background(Brush.horizontalGradient(listOf(Color(0xFFE9F9FC), Color(0xFFBDE7EE), Color(0xFFF9FCFD))), RoundedCornerShape(10.dp))
                                .clickable { selectedMonth = index + 1; selectedDate = null; selectedCafeId = null }
                                .padding(12.dp),
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Text("$month $archiveYear", fontWeight = FontWeight.SemiBold)
                            Text("${invoices.count { it.optString("issue_date").take(7).let { date -> date.isNotBlank() && runCatching { JalaliCalendar.fromGregorian(LocalDate.parse(date + "-01")).substring(5, 7).toInt() == index + 1 }.getOrDefault(false) } }} فاکتور")
                        }
                    }
                } else if (selectedDate == null) {
                    val month = selectedMonth!!
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-sales-archive-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedMonth = null }) { Text("‹ بازگشت به ماه‌ها") }
                    Text("${months[month - 1]} $archiveYear", fontWeight = FontWeight.SemiBold)
                    for (day in 1..dayCount(month)) {
                        val iso = isoFor(month, day)
                        val rows = dayInvoices(iso)
                        val color = if (rows.isEmpty()) listOf(Color(0xFF25282B), Color(0xFFD34C58), Color(0xFFFFB8BE))
                            else listOf(Color(0xFF176D7B), Color(0xFF53D8C8), Color(0xFFB9FFE0))
                        Row(
                            Modifier.fillMaxWidth().background(Brush.horizontalGradient(color), RoundedCornerShape(9.dp))
                                .clickable { selectedDate = iso; selectedCafeId = null }
                                .padding(10.dp),
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Text("${day} ${months[month - 1]} • ${jalaliFor(iso)}", color = Color(0xFF172A30), fontWeight = FontWeight.SemiBold)
                            Text(if (rows.isEmpty()) "هیچ سفارشی ثبت نشده" else "${rows.size} فاکتور", color = Color(0xFF172A30))
                        }
                    }
                    val monthStart = isoFor(month, 1)
                    val monthEnd = isoFor(month, dayCount(month))
                    val monthRows = invoices.filter { it.optString("issue_date").take(10) in monthStart..monthEnd }
                    if (monthRows.isNotEmpty()) {
                        Button(onClick = { onRequestPdf(monthStart, monthEnd, null) }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-sales-archive-button-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                            Text("خروجی PDF فروش ماه ${months[month - 1]}")
                        }
                    }
                } else if (selectedCafeId == null) {
                    val iso = selectedDate!!
                    val rows = dayInvoices(iso)
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-sales-archive-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedDate = null }) { Text("‹ بازگشت به روزهای ماه") }
                    Text("فاکتورهای ${jalaliFor(iso)}", fontWeight = FontWeight.Bold)
                    if (rows.isEmpty()) Text("هیچ سفارشی ثبت نشده است.")
                    rows.groupBy { it.optString("cafe_id").ifBlank { it.optString("customer_name_snapshot") } }.forEach { (customerId, customerRows) ->
                        val first = customerRows.first()
                        Button(onClick = { selectedCafeId = customerId }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-sales-archive-button-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                            Text("${cafeName(first)} • ${customerRows.size} فاکتور")
                        }
                    }
                    if (rows.isNotEmpty()) {
                        val totals = rows.groupBy { it.optString("currency", "TOMAN") }
                        totals.forEach { (currency, group) -> Text("جمع فروش روز: ${group.sumOf { it.optDouble("total", 0.0) }.toLong()} ${if (currency == "IRR") "ریال" else "تومان"}", fontWeight = FontWeight.Bold) }
                        Button(onClick = { onRequestPdf(iso, iso, null) }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-sales-archive-button-6", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) { Text("خروجی PDF فروش همین روز") }
                    }
                } else {
                    val iso = selectedDate!!
                    val rows = dayInvoices(iso).filter { it.optString("cafe_id").ifBlank { it.optString("customer_name_snapshot") } == selectedCafeId }
                    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "sales-archive-card-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                            Column(Modifier.fillMaxWidth().heightIn(max = 680.dp).verticalScroll(rememberScrollState()).padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                                    Text("فاکتور مشتری • ${jalaliFor(iso)}", fontWeight = FontWeight.Bold)
                                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-sales-archive-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { selectedCafeId = null }) { Text("× بستن") }
                                }
                                rows.forEach { invoice ->
                                    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "sales-archive-card-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                                        Column(Modifier.padding(10.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                            Text(cafeName(invoice), fontWeight = FontWeight.Bold)
                                            Text("تاریخ سفارش: ${jalaliFor(iso)}")
                                            val items = invoiceItems.filter { it.optString("invoice_id") == invoice.optString("id") }.sortedBy { it.optInt("sort_order", 0) }
                                            Text("اقلام سفارش • تعداد/واحد • قیمت واحد • جمع ردیف", fontWeight = FontWeight.SemiBold)
                                            items.forEachIndexed { index, item ->
                                                Text("${index + 1}. ${item.optString("product_name_snapshot")} • ${item.optString("quantity")} ${item.optString("unit")} • ${item.optString("unit_price")} • ${item.optString("line_total")}")
                                            }
                                            Text("قیمت کل فاکتور: ${invoice.optString("total")} ${invoice.optString("currency")}", fontWeight = FontWeight.Bold)
                                        }
                                    }
                                }
                                val cafeUuid = rows.firstOrNull { it.optString("cafe_id").isNotBlank() }?.optString("cafe_id")
                                Button(enabled = !cafeUuid.isNullOrBlank(), onClick = { onRequestPdf(iso, iso, cafeUuid) }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-sales-archive-button-7", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) { Text("خروجی PDF فاکتورهای همین مشتری در این روز") }
                            }
                        }
                }
            }
        }
    }
}
