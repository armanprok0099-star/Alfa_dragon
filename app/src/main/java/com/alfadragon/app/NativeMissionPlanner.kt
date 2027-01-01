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
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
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
import androidx.compose.ui.Modifier
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.launch
import kotlinx.coroutines.delay
import org.json.JSONArray
import org.json.JSONObject
import java.time.OffsetDateTime
import java.time.LocalDate
import java.time.ZoneId
import java.util.UUID

private data class NativeMissionStopDraft(
    val id: String = UUID.randomUUID().toString(),
    val cafeId: String = "",
    val stopType: String = "existing",
    val notes: String = "",
    val saved: Boolean = false
)

@Composable
internal fun NativeMissionPlanDialog(
    organizationId: String?,
    territories: JSONArray,
    cafes: JSONArray,
    store: SecureSessionStore,
    userId: String,
    api: ApiClient,
    onDismiss: () -> Unit,
    onSaved: () -> Unit
) {
    val scope = rememberCoroutineScope()
    val formKey = "taj-mission-plan-v1"
    val territoryRows = remember(territories) {
        (0 until territories.length()).mapNotNull { territories.optJSONObject(it) }
    }
    val cafeRows = remember(cafes) {
        (0 until cafes.length()).mapNotNull { cafes.optJSONObject(it) }
    }
    var missionDate by remember { mutableStateOf("") }
    var defaultMissionDate by remember { mutableStateOf("") }
    var serverTodayIso by remember { mutableStateOf("") }
    var territoryId by remember { mutableStateOf("") }
    var territoryName by remember { mutableStateOf("") }
    var north by remember { mutableStateOf("") }
    var south by remember { mutableStateOf("") }
    var east by remember { mutableStateOf("") }
    var west by remember { mutableStateOf("") }
    var routeNotes by remember { mutableStateOf("") }
    var missionId by remember { mutableStateOf("") }
    var territoryMenu by remember { mutableStateOf(false) }
    var preview by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var restored by remember { mutableStateOf(false) }
    var completed by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    var message by remember { mutableStateOf("پیش‌نویس به‌صورت رمزگذاری‌شده روی همین دستگاه نگهداری می‌شود.") }
    val stops = remember { mutableStateListOf<NativeMissionStopDraft>() }

    fun draftJson(): String = JSONObject()
        .put("mission_date", missionDate)
        .put("territory_id", territoryId)
        .put("territory_name", territoryName)
        .put("north", north)
        .put("south", south)
        .put("east", east)
        .put("west", west)
        .put("route_notes", routeNotes)
        .put("mission_id", missionId)
        .put("stops", JSONArray().apply {
            stops.forEach { stop ->
                put(JSONObject()
                    .put("id", stop.id)
                    .put("cafe_id", stop.cafeId)
                    .put("stop_type", stop.stopType)
                    .put("notes", stop.notes)
                    .put("saved", stop.saved))
            }
        }).toString()

    fun persistDraft() {
        if (completed || userId.isBlank()) return
        val hasContent = missionId.isNotBlank() ||
            territoryName.isNotBlank() ||
            listOf(north, south, east, west, routeNotes).any { it.isNotBlank() } ||
            (missionDate.isNotBlank() && missionDate != defaultMissionDate) ||
            stops.any { it.cafeId.isNotBlank() || it.notes.isNotBlank() }
        if (!hasContent) {
            store.clearNativeDrafts(userId, "$formKey:")
            store.clearNativeDraft(userId, formKey)
            return
        }
        store.setNativeDraft(userId, formKey, draftJson())
        store.setNativeDraft(userId, "$formKey:_touched", "true")
    }

    LaunchedEffect(userId, organizationId) {
        try {
            val server = api.function(JSONObject().put("action", "server_time").put("module_key", "taj.missions"))
            val now = OffsetDateTime.parse(server.getString("server_now")).toInstant()
            val serverToday = LocalDate.ofInstant(now, ZoneId.of("Asia/Tehran"))
            serverTodayIso = serverToday.toString()
            defaultMissionDate = JalaliCalendar.fromGregorian(serverToday)
            if (!restored) missionDate = defaultMissionDate
        } catch (e: Exception) {
            error = "دریافت تاریخ رسمی تهران از سرور ناموفق بود: ${e.message ?: "خطای نامشخص"}"
        }
        val raw = store.nativeDraft(userId, formKey)
        if (!raw.isNullOrBlank()) {
            runCatching {
                val draft = JSONObject(raw)
                missionDate = draft.optString("mission_date", missionDate)
                territoryId = draft.optString("territory_id")
                territoryName = draft.optString("territory_name")
                north = draft.optString("north")
                south = draft.optString("south")
                east = draft.optString("east")
                west = draft.optString("west")
                routeNotes = draft.optString("route_notes")
                missionId = draft.optString("mission_id")
                stops.clear()
                val savedStops = draft.optJSONArray("stops") ?: JSONArray()
                for (i in 0 until savedStops.length()) {
                    val item = savedStops.optJSONObject(i) ?: continue
                    stops.add(NativeMissionStopDraft(
                        id = item.optString("id").ifBlank { UUID.randomUUID().toString() },
                        cafeId = item.optString("cafe_id"),
                        stopType = item.optString("stop_type").ifBlank { "existing" },
                        notes = item.optString("notes"),
                        saved = item.optBoolean("saved")
                    ))
                }
                message = if (missionId.isBlank()) "پیش‌نویس برنامه مأموریت بازیابی شد." else "برنامه مأموریت نیمه‌کاره بازیابی شد؛ ثبت‌های تأییدشده تکرار نمی‌شوند."
            }.onFailure { error = "بازیابی پیش‌نویس مأموریت ناموفق بود: ${it.message}" }
        }
        restored = true
        if (stops.isEmpty()) stops.add(NativeMissionStopDraft())
    }

    val lifecycleOwner = LocalLifecycleOwner.current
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

    val stopsSignature = stops.joinToString("|") { "${it.id}:${it.cafeId}:${it.stopType}:${it.notes}:${it.saved}" }
    LaunchedEffect(missionDate, territoryId, territoryName, north, south, east, west, routeNotes, missionId, stopsSignature, restored) {
        if (restored && !completed) {
            delay(180)
            persistDraft()
        }
    }

    fun cafeName(id: String): String = cafeRows.firstOrNull { it.optString("id") == id }?.optString("name").orEmpty()

    fun validate(): String? {
        if (organizationId.isNullOrBlank()) return "سازمان فعال حساب مشخص نیست؛ ثبت مأموریت قفل است."
        if (serverTodayIso.isBlank()) return "تاریخ رسمی تهران از سرور دریافت نشده است."
        val date = runCatching { JalaliCalendar.toGregorian(missionDate.trim()) }.getOrNull()
            ?: return "تاریخ مأموریت را به شکل سال/ماه/روز شمسی وارد کن."
        if (date.toString() < serverTodayIso) return "تاریخ مأموریت نمی‌تواند قبل از امروز رسمی تهران باشد."
        if (territoryName.isBlank()) return "محدوده مأموریت را انتخاب یا وارد کن."
        if (listOf(north, south, east, west).any { it.isBlank() }) return "هر چهار مرز شمال، جنوب، شرق و غرب محدوده باید مشخص باشند."
        if (stops.isEmpty() || stops.size > 20) return "مأموریت باید بین ۱ تا ۲۰ توقف داشته باشد."
        if (stops.any { it.cafeId.isBlank() || cafeName(it.cafeId).isBlank() }) return "برای تمام توقف‌ها باید یک مشتری واقعی از فهرست مشتریان انتخاب شود."
        if (stops.map { it.cafeId }.distinct().size != stops.size) return "یک مشتری بیش از یک بار در مسیر انتخاب شده است؛ توقف تکراری را اصلاح کن."
        return null
    }

    suspend fun commitMission() {
        val validation = validate()
        if (validation != null) { error = validation; return }
        busy = true
        error = ""
        try {
            val dateIso = JalaliCalendar.toGregorian(missionDate.trim()).toString()
            if (missionId.isBlank()) {
                missionId = UUID.randomUUID().toString()
                persistDraft()
            }
            val stopPayload = JSONArray().apply {
                stops.forEachIndexed { index, stop ->
                    put(JSONObject()
                        .put("id", stop.id)
                        .put("stop_number", index + 1)
                        .put("cafe_id", stop.cafeId)
                        .put("stop_type", stop.stopType)
                        .put("notes", stop.notes.trim()))
                }
            }
            val result = api.rpc(
                "taj_mission_plan_commit",
                JSONObject()
                    .put("p_organization_id", organizationId)
                    .put("p_mission_id", missionId)
                    .put("p_mission_date", dateIso)
                    .put("p_territory_id", territoryId.takeIf { it.isNotBlank() } ?: JSONObject.NULL)
                    .put("p_territory", JSONObject()
                        .put("name", territoryName.trim())
                        .put("north_boundary", north.trim())
                        .put("south_boundary", south.trim())
                        .put("east_boundary", east.trim())
                        .put("west_boundary", west.trim()))
                    .put("p_route_notes", routeNotes.trim())
                    .put("p_stops", stopPayload)
                    .put("p_confirm", true)
            )
            if (!result.optBoolean("saved") ||
                result.optString("mission_id") != missionId ||
                result.optInt("stop_count") != stops.size
            ) throw IllegalStateException("پاسخ RPC ثبت مأموریت با پیش‌نمایش مطابقت ندارد؛ پیش‌نویس حفظ شد.")
            message = if (result.optBoolean("idempotent_replay")) {
                "ثبت قبلی مأموریت شناسایی و بدون ایجاد رکورد تکراری بازخوانی شد."
            } else {
                "مأموریت و تمام توقف‌ها در یک تراکنش ثبت شدند؛ در حال بازخوانی…"
            }
            persistDraft()

            val missionRows = api.read("taj.missions", "daily_missions", 1, JSONObject().put("id", missionId))
            val savedMission = missionRows.optJSONObject(0)
                ?: throw IllegalStateException("مأموریت روزانه پس از ثبت از سرور بازخوانی نشد؛ شناسه برای جلوگیری از ثبت تکراری حفظ شد.")
            if (savedMission.optString("organization_id") != organizationId ||
                savedMission.optString("mission_date").take(10) != dateIso ||
                savedMission.optString("territory_name_snapshot") != territoryName.trim()
            ) throw IllegalStateException("رکورد مأموریت بازخوانی‌شده با پیش‌نمایش مطابقت ندارد.")

            val verifiedStops = api.readAll("taj.missions", "mission_stops", 100, JSONObject().put("mission_id", missionId))
            if (verifiedStops.length() != stops.size) {
                throw IllegalStateException("تعداد توقف‌های بازخوانی‌شده با مسیر تأییدشده برابر نیست؛ پیش‌نویس برای ادامه حفظ شد.")
            }
            stops.forEachIndexed { index, stop ->
                val verified = (0 until verifiedStops.length()).mapNotNull { verifiedStops.optJSONObject(it) }
                    .firstOrNull { it.optString("id") == stop.id }
                    ?: throw IllegalStateException("توقف شماره ${index + 1} از سرور بازخوانی نشد.")
                if (verified.optString("mission_id") != missionId ||
                    verified.optString("cafe_id") != stop.cafeId ||
                    verified.optInt("stop_number") != index + 1
                ) throw IllegalStateException("توقف شماره ${index + 1} با پیش‌نمایش مطابقت ندارد.")
            }
            val linkedMission = api.read("taj.missions", "operational_missions", 1,
                JSONObject().put("source_record_type", "daily_missions").put("source_record_id", missionId))
            if (linkedMission.length() == 0) {
                throw IllegalStateException("مأموریت و توقف‌ها ثبت شدند، اما همگام‌سازی خودکار با مرکز مأموریت تأیید نشد. پیش‌نویس حفظ شد.")
            }
            completed = true
            store.clearNativeDrafts(userId, "$formKey:")
            store.clearNativeDraft(userId, formKey)
            message = "مأموریت، ${stops.size} توقف و اتصال مرکز مأموریت با موفقیت بازخوانی شدند."
            onSaved()
        } catch (e: Exception) {
            error = e.message ?: "ثبت مأموریت ناموفق بود."
            message = "پیش‌نویس و شناسه‌های ثبت‌شده حفظ شده‌اند؛ برای ادامه از همین فرم استفاده کن."
            persistDraft()
        } finally {
            busy = false
        }
    }

    Dialog(onDismissRequest = { if (!busy) { persistDraft(); onDismiss() } }, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(shape = MaterialTheme.shapes.large, tonalElevation = 6.dp, modifier = Modifier.fillMaxWidth(0.96f).heightIn(max = 760.dp)) {
            Column(Modifier.verticalScroll(rememberScrollState()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(9.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("برنامه‌ریزی مأموریت TAJ", style = MaterialTheme.typography.titleLarge)
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-mission-planner-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = !busy, onClick = { persistDraft(); onDismiss() }) { Text("× بستن") }
                }
                Text("تاریخ رسمی از سرور تهران دریافت می‌شود. ثبت مسیر فقط پس از پیش‌نمایش و تأیید نهایی انجام می‌شود.", style = MaterialTheme.typography.bodySmall)
                if (missionId.isNotBlank()) Text("شناسه ثبت برای جلوگیری از مأموریت تکراری حفظ شده است؛ تاریخ، محدوده و توقف‌ها قفل‌اند و فقط همان درخواست قبلی دوباره ارسال و بازخوانی می‌شود.", style = MaterialTheme.typography.labelSmall)
                OutlinedTextField(missionDate, { missionDate = it; preview = false }, enabled = missionId.isBlank() && !busy, label = { Text("تاریخ مأموریت شمسی (سال/ماه/روز)") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Column(Modifier.weight(1f)) {
                        OutlinedButton(enabled = missionId.isBlank() && !busy, onClick = { territoryMenu = true }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-mission-planner-outlinedbutton-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                            Text(territoryName.ifBlank { "انتخاب محدوده" })
                        }
                        DropdownMenu(expanded = territoryMenu, onDismissRequest = { territoryMenu = false }) {
                            territoryRows.forEach { area ->
                                DropdownMenuItem(text = { Text(area.optString("name", "محدوده")) }, onClick = {
                                    territoryId = area.optString("id")
                                    territoryName = area.optString("name")
                                    north = area.optString("north_boundary")
                                    south = area.optString("south_boundary")
                                    east = area.optString("east_boundary")
                                    west = area.optString("west_boundary")
                                    territoryMenu = false
                                    preview = false
                                })
                            }
                        }
                    }
                    OutlinedButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "button-mission-planner-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = missionId.isBlank() && !busy, onClick = { territoryId = ""; territoryName = ""; preview = false }) { Text("پاک‌کردن") }
                }
                if (territoryRows.isEmpty()) {
                    OutlinedTextField(territoryName, { territoryName = it; preview = false }, enabled = missionId.isBlank() && !busy, label = { Text("نام محدوده") }, modifier = Modifier.fillMaxWidth())
                }
                OutlinedTextField(north, { north = it; preview = false }, enabled = missionId.isBlank() && !busy, label = { Text("مرز شمالی") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(south, { south = it; preview = false }, enabled = missionId.isBlank() && !busy, label = { Text("مرز جنوبی") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(east, { east = it; preview = false }, enabled = missionId.isBlank() && !busy, label = { Text("مرز شرقی") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(west, { west = it; preview = false }, enabled = missionId.isBlank() && !busy, label = { Text("مرز غربی") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(routeNotes, { routeNotes = it; preview = false }, enabled = missionId.isBlank() && !busy, label = { Text("یادداشت مسیر و هدف روز") }, modifier = Modifier.fillMaxWidth(), minLines = 2)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("توقف‌های مسیر: ${stops.size}/20", fontWeight = androidx.compose.ui.text.font.FontWeight.SemiBold)
                    TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-mission-planner-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = stops.size < 20 && missionId.isBlank() && !busy, onClick = { stops.add(NativeMissionStopDraft()); preview = false }) { Text("＋ افزودن توقف") }
                }
                stops.forEachIndexed { index, stop ->
                    NativeMissionStopEditor(
                        index = index,
                        stop = stop,
                        cafes = cafeRows,
                        enabled = missionId.isBlank() && !busy,
                        onChange = { next -> stops[index] = next; preview = false },
                        onRemove = { if (!stop.saved && missionId.isBlank() && !busy) { stops.removeAt(index); preview = false } }
                    )
                }
                if (preview) {
                    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "mission-planner-card-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                        Column(Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                            Text("پیش‌نمایش نهایی مأموریت", fontWeight = androidx.compose.ui.text.font.FontWeight.Bold)
                            Text("تاریخ: $missionDate • محدوده: $territoryName")
                            Text("مرزها: شمال $north | جنوب $south | شرق $east | غرب $west")
                            Text("توقف‌ها: ${stops.size}")
                            stops.forEachIndexed { index, stop ->
                                Text("${index + 1}. ${cafeName(stop.cafeId)} • ${if (stop.stopType == "new") "مشتری جدید" else "مشتری قبلی"} • ${if (stop.saved) "قبلاً ثبت شده" else "آماده ثبت"}")
                            }
                            if (missionId.isNotBlank()) Text("شناسه مأموریت قبلاً ایجاد شده؛ ثبت مجدد انجام نمی‌شود.", style = MaterialTheme.typography.bodySmall)
                        }
                    }
                }
                if (message.isNotBlank()) Text(message, style = MaterialTheme.typography.bodySmall)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                if (!preview) {
                    Button(enabled = !busy, onClick = {
                        error = validate().orEmpty()
                        if (error.isBlank()) preview = true
                    }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-mission-planner-button-1", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) { Text("پیش‌نمایش مسیر و توقف‌ها") }
                } else {
                    Button(enabled = !busy, onClick = { scope.launch { commitMission() } }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-mission-planner-button-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                        Text(if (busy) "در حال ثبت و بازخوانی…" else "تأیید نهایی و ثبت مأموریت")
                    }
                    OutlinedButton(enabled = !busy, onClick = { preview = false }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-mission-planner-outlinedbutton-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) { Text("بازگشت و اصلاح") }
                }
            }
        }
    }
}

@Composable
private fun NativeMissionStopEditor(
    index: Int,
    stop: NativeMissionStopDraft,
    cafes: List<JSONObject>,
    enabled: Boolean,
    onChange: (NativeMissionStopDraft) -> Unit,
    onRemove: () -> Unit
) {
    var pickerOpen by remember(stop.id) { mutableStateOf(false) }
    var search by remember(stop.id) { mutableStateOf("") }
    var typeMenu by remember(stop.id) { mutableStateOf(false) }
    val selected = cafes.firstOrNull { it.optString("id") == stop.cafeId }
    val filtered = remember(search, cafes) {
        cafes.filter { cafe ->
            val term = search.trim()
            term.isBlank() || listOf(cafe.optString("name"), cafe.optString("phone"), cafe.optString("neighborhood"), cafe.optString("address"))
                .any { it.contains(term, ignoreCase = true) }
        }.take(100)
    }
    Card(Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "mission-planner-card-2", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
        Column(Modifier.padding(10.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                Text("توقف ${index + 1}" + if (stop.saved) " • ثبت‌شده" else "", fontWeight = androidx.compose.ui.text.font.FontWeight.SemiBold)
                TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-mission-planner-3", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), enabled = enabled && !stop.saved, onClick = onRemove) { Text("حذف از پیش‌نویس") }
            }
            OutlinedButton(enabled = enabled, onClick = { pickerOpen = true }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-mission-planner-outlinedbutton-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                Text(selected?.optString("name")?.ifBlank { "انتخاب مشتری واقعی" } ?: "انتخاب مشتری واقعی")
            }
            OutlinedButton(enabled = enabled, onClick = { typeMenu = true }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-mission-planner-outlinedbutton-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                Text(if (stop.stopType == "new") "نوع: مشتری جدید" else "نوع: مشتری قبلی")
            }
            DropdownMenu(expanded = typeMenu, onDismissRequest = { typeMenu = false }) {
                DropdownMenuItem(text = { Text("مشتری جدید") }, onClick = { onChange(stop.copy(stopType = "new")); typeMenu = false })
                DropdownMenuItem(text = { Text("مشتری قبلی") }, onClick = { onChange(stop.copy(stopType = "existing")); typeMenu = false })
            }
            OutlinedTextField(stop.notes, { onChange(stop.copy(notes = it)) }, enabled = enabled, label = { Text("یادداشت توقف") }, modifier = Modifier.fillMaxWidth(), minLines = 1)
            if (pickerOpen) {
                AlertDialog(
                    onDismissRequest = { pickerOpen = false },
                    title = { Text("انتخاب مشتری واقعی") },
                    text = {
                        Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            OutlinedTextField(search, { search = it }, label = { Text("جست‌وجوی نام، تلفن یا محدوده") }, modifier = Modifier.fillMaxWidth())
                            LazyColumn(Modifier.heightIn(max = 340.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                itemsIndexed(filtered) { _, cafe ->
                                    TextButton(onClick = {
                                        onChange(stop.copy(cafeId = cafe.optString("id")))
                                        pickerOpen = false
                                    }, modifier = Modifier.fillMaxWidth().then(nativeLayoutModifier(LocalContext.current, "existing-mission-planner-textbutton-4", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current))) {
                                        Column(Modifier.fillMaxWidth()) {
                                            Text(cafe.optString("name", "مشتری بدون نام"))
                                            Text(cafe.optString("phone").ifBlank { cafe.optString("neighborhood") }, style = MaterialTheme.typography.labelSmall)
                                        }
                                    }
                                }
                            }
                            if (filtered.isEmpty()) Text("مشتری واقعی مطابق جست‌وجو پیدا نشد.")
                        }
                    },
                    confirmButton = { TextButton(modifier = Modifier.then(nativeLayoutModifier(LocalContext.current, "text-button-mission-planner-5", LocalNativeLayoutRevision.current, LocalNativeLayoutEditMode.current)), onClick = { pickerOpen = false }) { Text("بستن") } }
                )
            }
        }
    }
}
