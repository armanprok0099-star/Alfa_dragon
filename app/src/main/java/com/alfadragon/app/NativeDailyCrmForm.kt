package com.alfadragon.app

import androidx.compose.ui.platform.LocalContext

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.foundation.BorderStroke
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.ui.graphics.Color
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import kotlinx.coroutines.launch
import kotlinx.coroutines.delay
import org.json.JSONArray
import org.json.JSONObject
import java.time.OffsetDateTime
import java.time.ZoneId
import java.util.UUID

@Composable
internal fun NativeDailyCrmReportDialog(
    existingCafe: JSONObject?,
    organizationId: String?,
    store: SecureSessionStore,
    userId: String,
    territories: JSONArray,
    territoryNeighborhoods: JSONArray,
    contacts: JSONArray,
    reports: JSONArray,
    cafes: JSONArray,
    api: ApiClient,
    onDismiss: () -> Unit,
    onSaved: () -> Unit
) {
    val scope = rememberCoroutineScope()
    val rows = remember { mutableStateListOf<JSONObject>() }
    val finalRows = remember { mutableStateListOf<JSONObject>() }
    var todayIso by remember { mutableStateOf("") }
    var todayJalali by remember { mutableStateOf("") }
    var formKey by remember { mutableStateOf("") }
    var formId by remember { mutableStateOf(UUID.randomUUID().toString()) }
    var territoryId by remember { mutableStateOf<String?>(null) }
    var territory by remember { mutableStateOf<JSONObject?>(null) }
    var selectedCafeForNext by remember { mutableStateOf(existingCafe) }
    var cafeSearch by remember { mutableStateOf(existingCafe?.optString("name").orEmpty()) }
    var showCafeMatches by remember { mutableStateOf(false) }
    var showProfileChooser by remember { mutableStateOf(false) }
    var showExistingCafePicker by remember { mutableStateOf(false) }
    var showRowEditor by remember { mutableStateOf(false) }
    var showPreview by remember { mutableStateOf(false) }
    var loading by remember { mutableStateOf(true) }
    var statusChecked by remember { mutableStateOf(false) }
    var finalized by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var finalizedHeader by remember { mutableStateOf<JSONObject?>(null) }

    fun persistDraft() {
        if (finalized || formKey.isBlank() || userId.isBlank() || todayIso.isBlank()) return
        val rowArray = JSONArray()
        rows.forEach { rowArray.put(it) }
        val payload = JSONObject()
            .put("form_id", formId)
            .put("report_date", todayIso)
            .put("territory_id", territoryId ?: JSONObject.NULL)
            .put("territory", territory ?: JSONObject.NULL)
            .put("rows", rowArray)
        store.setNativeDraft(userId, formKey, payload.toString())
    }

    fun updateTerritoryField(key: String, value: String) {
        val updated = JSONObject(territory?.toString() ?: "{}").put(key, value)
        territory = updated
        if (key == "name") {
            val matched = (0 until territories.length()).mapNotNull { territories.optJSONObject(it) }
                .firstOrNull { it.optString("name").trim().equals(value.trim(), ignoreCase = true) }
            territoryId = matched?.optString("id")?.takeIf { it.isNotBlank() }
            // The selected area may identify an existing territory, but boundaries
            // are always entered manually on a new daily form.
            if (matched != null) territory = updated
        }
        persistDraft()
    }

    fun territoryReady(): Boolean {
        val header = territory ?: return false
        return listOf("name", "north_boundary", "south_boundary", "east_boundary", "west_boundary")
            .all { header.optString(it).isNotBlank() }
    }

    fun sameTerritory(left: JSONObject, right: JSONObject): Boolean {
        val fields = listOf("name", "north_boundary", "south_boundary", "east_boundary", "west_boundary")
        return fields.all { key ->
            left.optString(key).trim().replace(Regex("\\s+"), " ")
                .equals(right.optString(key).trim().replace(Regex("\\s+"), " "), ignoreCase = true)
        }
    }

    fun loadFinalizedRows(header: JSONObject) {
        scope.launch {
            runCatching {
                val payload = header.optJSONObject("payload") ?: JSONObject()
                val savedRows = payload.optJSONArray("rows") ?: JSONArray()
                for (index in 0 until savedRows.length()) {
                    val id = savedRows.optJSONObject(index)?.optString("visit_report_id").orEmpty()
                    if (id.isBlank()) continue
                    val reportRows = api.read("taj.crm", "visit_reports", 1, JSONObject().put("id", id))
                    reportRows.optJSONObject(0)?.let { finalRows.add(it) }
                }
            }.onFailure { error = it.message ?: "خواندن گزارش نهایی ناموفق بود." }
        }
    }

    LaunchedEffect(userId, organizationId) {
        loading = true
        statusChecked = false
        try {
            require(userId.isNotBlank()) { "نشست کاربر معتبر نیست." }
            require(!organizationId.isNullOrBlank()) { "سازمان فعال حساب مشخص نیست." }
            val server = api.function(JSONObject().put("action", "server_time"))
            val instant = OffsetDateTime.parse(server.getString("server_now")).toInstant()
            val date = instant.atZone(ZoneId.of("Asia/Tehran")).toLocalDate()
            todayIso = date.toString()
            todayJalali = JalaliCalendar.fromGregorian(date)
            formKey = "taj-daily-form:$todayIso"

            val savedDraft = store.nativeDraft(userId, formKey)
            if (!savedDraft.isNullOrBlank()) {
                val draft = JSONObject(savedDraft)
                formId = draft.optString("form_id").takeIf { it.isNotBlank() } ?: formId
                territoryId = draft.optString("territory_id").takeIf { it.isNotBlank() && it != "null" }
                territory = draft.optJSONObject("territory")
                val draftRows = draft.optJSONArray("rows") ?: JSONArray()
                for (index in 0 until draftRows.length()) draftRows.optJSONObject(index)?.let { rows.add(it) }
                if (rows.isNotEmpty()) selectedCafeForNext = null
            }

            val headers = api.readAll(
                "taj.crm",
                "operation_events",
                500,
                JSONObject()
                    .put("entity_table", "taj_crm_daily_forms")
                    .put("event_type", "taj_crm_daily_form_finalized")
            )
            for (index in 0 until headers.length()) {
                val candidate = headers.optJSONObject(index) ?: continue
                val payload = candidate.optJSONObject("payload") ?: continue
                if (payload.optString("report_date") == todayIso) {
                    finalizedHeader = candidate
                    finalized = true
                    formId = payload.optString("form_id").takeIf { it.isNotBlank() } ?: formId
                    loadFinalizedRows(candidate)
                    break
                }
            }
            statusChecked = true
            if (!finalized && rows.isEmpty() && existingCafe != null) {
                val cafeTerritory = (0 until territories.length()).mapNotNull { territories.optJSONObject(it) }
                    .firstOrNull { it.optString("id") == existingCafe.optString("territory_id") }
                if (territory == null && cafeTerritory != null) {
                    territory = JSONObject()
                        .put("name", cafeTerritory.optString("name"))
                        .put("north_boundary", "")
                        .put("south_boundary", "")
                        .put("east_boundary", "")
                        .put("west_boundary", "")
                    territoryId = cafeTerritory.optString("id")
                }
                showRowEditor = true
            }
        } catch (e: Exception) {
            error = e.message ?: "وضعیت فرم روزانه از سرور تأیید نشد."
        } finally {
            loading = false
        }
    }

    fun normalizeCafeSearch(value: String): String =
        value.trim().lowercase().replace('ي','ی').replace('ك','ک')
            .replace(Regex("[\\u064B-\\u065F\\u0670]"), "")
            .replace(Regex("[\\u200c\\u200f\\u200eـ\\s]+"), "")

    fun editDistanceAtMostOne(left: String, right: String): Boolean {
        val a = normalizeCafeSearch(left)
        val b = normalizeCafeSearch(right)
        if (a.isBlank() || b.isBlank() || kotlin.math.abs(a.length - b.length) > 1) return false
        var i = 0
        var j = 0
        var edits = 0
        while (i < a.length && j < b.length) {
            if (a[i] == b[j]) { i++; j++; continue }
            if (++edits > 1) return false
            if (a.length > b.length) i++ else if (b.length > a.length) j++ else { i++; j++ }
        }
        if (i < a.length || j < b.length) edits++
        return edits <= 1
    }

    val draftRowsSignature = rows.joinToString("\n") { it.toString() }
    val lifecycleOwner = LocalLifecycleOwner.current
    LaunchedEffect(userId, formKey, todayIso, territoryId, territory?.toString(), draftRowsSignature, statusChecked, finalized) {
        if (statusChecked && !finalized && formKey.isNotBlank()) {
            delay(180)
            persistDraft()
        }
    }
    DisposableEffect(lifecycleOwner, userId, formKey) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_STOP) persistDraft()
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose {
            persistDraft()
            lifecycleOwner.lifecycle.removeObserver(observer)
        }
    }

    val cafeMatches = (0 until cafes.length()).mapNotNull { cafes.optJSONObject(it) }
        .filter { cafe ->
            cafeSearch.isNotBlank() && (
                normalizeCafeSearch(cafe.optString("name")).contains(normalizeCafeSearch(cafeSearch)) ||
                editDistanceAtMostOne(cafeSearch, normalizeCafeSearch(cafe.optString("name")).take(normalizeCafeSearch(cafeSearch).length)) ||
                (normalizeCafeSearch(cafeSearch).length >= 4 && editDistanceAtMostOne(cafeSearch, cafe.optString("name"))) ||
                cafe.optString("phone").contains(cafeSearch)
            )
        }.take(6)
    val priorReportMatches = (0 until reports.length()).mapNotNull { reports.optJSONObject(it) }
        .filter { report ->
            report.optString("status") != "deleted" &&
                report.isNull("cafe_id") &&
                cafeSearch.isNotBlank() &&
                (normalizeCafeSearch(report.optString("cafe_name_snapshot")).contains(normalizeCafeSearch(cafeSearch)) || editDistanceAtMostOne(cafeSearch, report.optString("cafe_name_snapshot")))
        }.distinctBy { it.optString("cafe_name_snapshot") }.take(6)

    Dialog(
        onDismissRequest = { if (!busy && !showRowEditor && !showProfileChooser && !showExistingCafePicker) onDismiss() },
        properties = DialogProperties(usePlatformDefaultWidth = false)
    ) {
        Surface(
            modifier = Modifier.fillMaxWidth(0.96f).heightIn(max = 760.dp),
            shape = RoundedCornerShape(22.dp),
            color = AlfaDragonTokens.Color.TajOrange,
            tonalElevation = 12.dp
        ) {
            Column(Modifier.fillMaxWidth().padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Text("گزارش روزانه ویزیت TAJ", style = MaterialTheme.typography.titleLarge)
                if (todayJalali.isNotBlank()) {
                    Text("تاریخ رسمی تهران: $todayJalali", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.primary)
                }
                when {
                    loading -> Text("در حال دریافت تاریخ رسمی و وضعیت فرم روزانه از سرور…")
                    !statusChecked -> Text(error.ifBlank { "وضعیت فرم روزانه تأیید نشد؛ ثبت غیرفعال است." }, color = MaterialTheme.colorScheme.error)
                    finalized -> {
                        Text("فرم امروز نهایی شده است؛ فرم جدید برای همین روز مجاز نیست.", color = MaterialTheme.colorScheme.primary)
                        LazyColumn(Modifier.weight(1f, fill = false), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            itemsIndexed(finalRows) { index, report ->
                                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "daily-crm-card-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                                    Column(Modifier.padding(12.dp)) {
                                        Text("${index + 1}. ${report.optString("cafe_name_snapshot").ifBlank { "گزارش مستقل" }}", style = MaterialTheme.typography.titleSmall)
                                        Text(report.optString("report_text"), style = MaterialTheme.typography.bodySmall)
                                    }
                                }
                            }
                        }
                    }
                    else -> {
                        NativeTajGlassPanel("مشخصات محدوده و سربرگ گزارش", "تاریخ شمسی خودکار • حداکثر ۲۰ ردیف • ثبت یکپارچه") {
                        Text("حداکثر ۲۰ ردیف؛ تمام ردیف‌ها با یک تأیید و در یک تراکنش ثبت می‌شوند.")
                        Text("مشخصات محدودهٔ مشترک فرم", fontWeight = androidx.compose.ui.text.font.FontWeight.SemiBold)
                        Text("نام محدوده و هر چهار مرز باید در همین فرم دستی تکمیل شوند؛ انتخاب محدوده مرزها را پر نمی‌کند.", style = MaterialTheme.typography.bodySmall)
                        OutlinedTextField(
                            value = territory?.optString("name").orEmpty(),
                            onValueChange = { updateTerritoryField("name", it); error = "" },
                            modifier = Modifier.fillMaxWidth(),
                            label = { Text("نام محدوده") },
                            singleLine = true,
                            colors = OutlinedTextFieldDefaults.colors(focusedTextColor = Color.White, unfocusedTextColor = Color.White, focusedLabelColor = Color.White, unfocusedLabelColor = Color(0xFFE0E4E8), focusedBorderColor = Color(0xFFFF168D), unfocusedBorderColor = Color(0xFFCAD0D7)),
                            enabled = rows.isEmpty() && !busy
                        )
                        listOf("north_boundary" to "مرز شمالی", "south_boundary" to "مرز جنوبی", "east_boundary" to "مرز شرقی", "west_boundary" to "مرز غربی").forEach { (key, label) ->
                            OutlinedTextField(
                                value = territory?.optString(key).orEmpty(),
                                onValueChange = { updateTerritoryField(key, it); error = "" },
                                modifier = Modifier.fillMaxWidth(),
                                label = { Text(label) },
                                singleLine = true,
                                colors = OutlinedTextFieldDefaults.colors(focusedTextColor = Color.White, unfocusedTextColor = Color.White, focusedLabelColor = Color.White, unfocusedLabelColor = Color(0xFFE0E4E8), focusedBorderColor = Color(0xFFFF168D), unfocusedBorderColor = Color(0xFFCAD0D7)),
                                enabled = rows.isEmpty() && !busy
                            )
                        }
                        if (rows.isEmpty()) {
                            Button(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-daily-crm-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                                onClick = {
                                    if (!territoryReady()) error = "نام محدوده و هر چهار مرز شمال، جنوب، شرق و غرب را تکمیل کن."
                                    else showProfileChooser = true
                                },
                                enabled = statusChecked && !busy
                            ) { Text("افزودن ردیف اول و انتخاب پروفایل") }
                        }
                        }
                        if (showExistingCafePicker) {
                            OutlinedTextField(
                                value = cafeSearch,
                                onValueChange = { cafeSearch = it; showCafeMatches = true },
                                modifier = Modifier.fillMaxWidth(),
                                label = { Text("جست‌وجوی مشتری موجود برای همین ردیف") },
                                singleLine = true
                            )
                            if (showCafeMatches && (cafeMatches.isNotEmpty() || priorReportMatches.isNotEmpty())) {
                                Column(Modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                                    cafeMatches.forEach { cafe ->
                                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-daily-crm-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                                            selectedCafeForNext = cafe
                                            cafeSearch = cafe.optString("name")
                                            showCafeMatches = false
                                            showExistingCafePicker = false
                                            showRowEditor = true
                                        }) {
                                            Text("${cafe.optString("name")}  •  ${cafe.optString("phone")}")
                                        }
                                    }
                                    priorReportMatches.forEach { report ->
                                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-daily-crm-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                                            error = "سابقه گزارش بدون شناسه پروفایل پیدا شد؛ برای جلوگیری از ساخت مشتری تکراری، ابتدا باید سابقه به یک پروفایل معتبر متصل شود."
                                        }) {
                                            Text("${report.optString("cafe_name_snapshot")}  •  سابقه گزارش قبلی")
                                        }
                                    }
                                }
                            }
                            TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-daily-crm-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { showExistingCafePicker = false; showProfileChooser = true }) {
                                Text("بازگشت به انتخاب مسیر پروفایل")
                            }
                        }
                        NativeTajGlassPanel("فهرست کافه‌ها و گزارش‌های ویزیت", "هر ردیف یک بازدید مستقل در همین گزارش روزانه است") {
                        LazyColumn(Modifier.weight(1f, fill = true), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            itemsIndexed(rows) { index, row ->
                                val cafe = row.optJSONObject("cafe") ?: JSONObject()
                                val contact = row.optJSONObject("contact") ?: JSONObject()
                                Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "daily-crm-card-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), colors = CardDefaults.cardColors(containerColor = Color(0xDD29292F)), border = BorderStroke(1.dp, Color(0xFFFF168D))) {
                                    Column(Modifier.padding(10.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                        Text("${index + 1}. ${cafe.optString("name").ifBlank { "گزارش مستقل" }}", style = MaterialTheme.typography.titleSmall, color = Color.White)
                                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                                                Text("نام مدیر", color = Color(0xFFFFC08F), style = MaterialTheme.typography.labelSmall)
                                                Text(contact.optString("full_name").ifBlank { "ثبت نشده" }, color = Color.White, style = MaterialTheme.typography.bodySmall)
                                            }
                                            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
                                                Text("شماره تماس", color = Color(0xFFFFC08F), style = MaterialTheme.typography.labelSmall)
                                                Text(contact.optString("phone").ifBlank { cafe.optString("phone").ifBlank { "ثبت نشده" } }, color = Color.White, style = MaterialTheme.typography.bodySmall)
                                            }
                                        }
                                        Text("شرح: " + row.optJSONObject("visit")?.optString("report_text").orEmpty(), style = MaterialTheme.typography.bodySmall, maxLines = 2, color = Color(0xFFE0E4E8))
                                        TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-daily-crm-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                                            rows.removeAt(index)
                                            persistDraft()
                                        }, enabled = !busy) { Text("حذف ردیف") }
                                    }
                                }
                                if (index == rows.lastIndex && rows.size < 20) {
                                    OutlinedButton(
                                        onClick = {
                                            selectedCafeForNext = null
                                            cafeSearch = ""
                                            if (!territoryReady()) error = "ابتدا سربرگ محدوده و چهار مرز آن را کامل کن."
                                            else showProfileChooser = true
                                        },
                                        enabled = statusChecked && !busy,
                                        modifier = Modifier.align(Alignment.End).size(44.dp).then(nativeLayoutModifier(LocalContext.current, "existing-daily-crm-outlinedbutton-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)),
                                        shape = CircleShape
                                    ) { Text("＋") }
                                }
                            }
                        }
                        }
                        if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                            Button(
                                onClick = { showPreview = true },
                                enabled = statusChecked && !busy && rows.isNotEmpty() && territory != null,
                                modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-daily-crm-button-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))
                            ) { Text("پیش‌نمایش نهایی") }
                        }
                    }
                }
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-daily-crm-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = onDismiss, enabled = !busy && !showRowEditor && !showProfileChooser && !showExistingCafePicker) { Text("بستن") }
                }
            }
        }
    }

    if (showProfileChooser && !finalized) {
        AlertDialog(
            onDismissRequest = { showProfileChooser = false },
            title = { Text("انتخاب مسیر پروفایل مشتری") },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Text("برای همین ردیف، یکی از دو مسیر را انتخاب کن.")
                    if (priorReportMatches.isNotEmpty()) {
                        Text("سابقه گزارش بدون پروفایل مشابه پیدا شده است؛ برای جلوگیری از ساخت مشتری تکراری، ابتدا باید سابقه به یک پروفایل معتبر متصل شود.", color = MaterialTheme.colorScheme.error)
                    }
                }
            },
            confirmButton = {
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-daily-crm-6", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = {
                    showProfileChooser = false
                    showExistingCafePicker = true
                    cafeSearch = ""
                    showCafeMatches = false
                }) { Text("انتخاب مشتری موجود") }
            },
            dismissButton = {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-daily-crm-7", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                        onClick = {
                            showProfileChooser = false
                            selectedCafeForNext = null
                            showRowEditor = true
                        },
                        enabled = priorReportMatches.isEmpty()
                    ) { Text("ثبت اطلاعات اولیه مشتری جدید") }
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-daily-crm-8", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { showProfileChooser = false }) { Text("بستن") }
                }
            }
        )
    }

    if (showRowEditor && !finalized) {
        VisitReportDialog(
            existingCafe = selectedCafeForNext,
            organizationId = organizationId,
            store = store,
            userId = userId,
            territories = territories,
            sharedTerritory = territory,
            sharedTerritoryId = territoryId,
            territoryNeighborhoods = territoryNeighborhoods,
            contacts = contacts,
            reports = reports,
            cafes = cafes,
            api = api,
            onDismiss = { showRowEditor = false },
            onSaved = {},
            onPrepared = { payload ->
                val rowTerritory = payload.optJSONObject("territory") ?: throw IllegalArgumentException("محدودهٔ گزارش مشخص نیست.")
                if (rows.isNotEmpty() && territory != null && !sameTerritory(territory!!, rowTerritory)) {
                    throw IllegalArgumentException("تمام ردیف‌های یک فرم روزانه باید در یک محدودهٔ مشترک باشند.")
                }
                if (rows.isEmpty()) {
                    territory = rowTerritory
                    territoryId = payload.opt("territory_id")?.toString()?.takeIf { it.isNotBlank() && it != "null" }
                } else if (territoryId == null) {
                    territoryId = payload.opt("territory_id")?.toString()?.takeIf { it.isNotBlank() && it != "null" }
                }
                val row = JSONObject()
                    .put("operation_id", payload.optString("operation_id"))
                    .put("cafe_id", payload.opt("cafe_id") ?: JSONObject.NULL)
                    .put("create_profile", payload.optBoolean("create_profile"))
                    .put("cafe", payload.optJSONObject("cafe") ?: JSONObject())
                    .put("contact_id", payload.opt("contact_id") ?: JSONObject.NULL)
                    .put("contact", payload.opt("contact") ?: JSONObject.NULL)
                    .put("visit", payload.optJSONObject("visit") ?: JSONObject())
                    .put("followup", payload.optJSONObject("followup") ?: JSONObject.NULL)
                    .put("events", payload.optJSONArray("events") ?: JSONArray())
                rows.add(row)
                persistDraft()
                selectedCafeForNext = null
                cafeSearch = ""
                error = ""
                showRowEditor = false
            }
        )
    }

    if (showPreview && !finalized) {
        val rowNames = rows.mapIndexed { index, row ->
            "${index + 1}. ${row.optJSONObject("cafe")?.optString("name").orEmpty().ifBlank { "گزارش مستقل" }}"
        }.joinToString("\n")
        AlertDialog(
            onDismissRequest = { if (!busy) showPreview = false },
            title = { Text("تأیید نهایی فرم روزانه") },
            text = { Text("تاریخ: $todayJalali\nتعداد ردیف‌ها: ${rows.size}/20\n$rowNames\n\nپس از ثبت، فرم دیگری برای همین روز پذیرفته نمی‌شود.") },
            confirmButton = {
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-daily-crm-9", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), 
                    onClick = {
                        if (busy) return@TextButton
                        scope.launch {
                            busy = true
                            error = ""
                            try {
                                persistDraft()
                                val rowArray = JSONArray()
                                rows.forEach { rowArray.put(it) }
                                val result = api.function(
                                    JSONObject()
                                        .put("action", "crm_daily_form_commit")
                                        .put("module_key", "taj.crm")
                                        .put("confirm_final_write", true)
                                        .put("organization_id", organizationId)
                                        .put("form_id", formId)
                                        .put("report_date", todayIso)
                                        .put("territory_id", territoryId ?: JSONObject.NULL)
                                        .put("territory", territory ?: JSONObject())
                                        .put("rows", rowArray)
                                )
                                val data = result.optJSONObject("data") ?: throw IllegalStateException("پاسخ ثبت فرم روزانه ناقص است.")
                                val savedRows = data.optJSONArray("rows") ?: JSONArray()
                                if (!result.optBoolean("saved") || !data.optBoolean("saved") || data.optInt("row_count") != rows.size || savedRows.length() != rows.size) {
                                    throw IllegalStateException("سرور تعداد ردیف‌های ثبت‌شده را تأیید نکرد.")
                                }
                                for (index in 0 until savedRows.length()) {
                                    val savedRow = savedRows.optJSONObject(index) ?: throw IllegalStateException("شناسه ردیف ثبت‌شده معتبر نیست.")
                                    val reportId = savedRow.optString("visit_report_id")
                                    if (reportId.isBlank()) throw IllegalStateException("شناسه گزارش ردیف ${index + 1} برنگشت.")
                                    val reportRows = api.read("taj.crm", "visit_reports", 1, JSONObject().put("id", reportId))
                                    val report = reportRows.optJSONObject(0) ?: throw IllegalStateException("بازخوانی گزارش ردیف ${index + 1} تأیید نشد.")
                                    if (report.optString("visit_date").take(10) != todayIso) throw IllegalStateException("تاریخ گزارش ردیف ${index + 1} با تاریخ رسمی تهران تطبیق ندارد.")
                                    val cafeId = savedRow.optString("cafe_id").takeIf { it.isNotBlank() && it != "null" }
                                    if (cafeId != null && api.read("taj.crm", "cafes", 1, JSONObject().put("id", cafeId)).length() == 0) {
                                        throw IllegalStateException("بازخوانی پرونده مشتری ردیف ${index + 1} تأیید نشد.")
                                    }
                                    val nextVisitAt = rows[index].optJSONObject("visit")?.optString("follow_up_at").orEmpty()
                                    if (nextVisitAt.isNotBlank() && nextVisitAt != "null") {
                                        val missionId = savedRow.optString("mission_id").takeIf { it.isNotBlank() && it != "null" }
                                            ?: throw IllegalStateException("شناسه مأموریت مراجعه بعدی ردیف ${index + 1} برنگشت.")
                                        val missionStopId = savedRow.optString("mission_stop_id").takeIf { it.isNotBlank() && it != "null" }
                                            ?: throw IllegalStateException("شناسه توقف مأموریت ردیف ${index + 1} برنگشت.")
                                        val mission = api.read("taj.missions", "daily_missions", 1, JSONObject().put("id", missionId)).optJSONObject(0)
                                            ?: throw IllegalStateException("بازخوانی مأموریت ردیف ${index + 1} تأیید نشد.")
                                        val missionStop = api.read("taj.missions", "mission_stops", 1, JSONObject().put("id", missionStopId)).optJSONObject(0)
                                            ?: throw IllegalStateException("بازخوانی توقف مأموریت ردیف ${index + 1} تأیید نشد.")
                                        val expectedFollowupDetails = rows[index].optJSONObject("followup")?.optString("details").orEmpty()
                                        if (mission.optString("organization_id") != organizationId ||
                                            mission.optString("mission_date").take(10) != savedRow.optString("mission_date").take(10) ||
                                            missionStop.optString("mission_id") != missionId ||
                                            (if (cafeId == null) !missionStop.isNull("cafe_id") else missionStop.optString("cafe_id") != cafeId) ||
                                            missionStop.optString("status") != "pending" ||
                                            (expectedFollowupDetails.isNotBlank() && missionStop.optString("notes") != expectedFollowupDetails)
                                        ) throw IllegalStateException("اتصال مأموریت، توقف، مشتری و جزئیات پیگیری ردیف ${index + 1} با دادهٔ مورد انتظار تطبیق ندارد.")
                                    }
                                }
                                finalized = true
                                store.clearNativeDraft(userId, formKey)
                                showPreview = false
                                onSaved()
                                onDismiss()
                            } catch (e: Exception) {
                                error = e.message ?: "ثبت یکپارچه فرم روزانه ناموفق بود."
                                showPreview = false
                            } finally {
                                busy = false
                            }
                        }
                    },
                    enabled = !busy
                ) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت همه") }
            },
            dismissButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-daily-crm-10", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { showPreview = false }, enabled = !busy) { Text("بازگشت") } }
        )
    }
}
