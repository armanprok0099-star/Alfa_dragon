package com.alfadragon.app

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.material3.Card
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import org.json.JSONArray
import org.json.JSONObject
import kotlinx.coroutines.launch

@Composable
internal fun NativeRootPanelScreen(
    rootKey: String,
    modules: List<ModuleItem>,
    userId: String,
    visualPhotoRefresh: Int,
    visualPhotoMessage: String,
    onPickImage: (kind: String, targetId: String) -> Unit,
    onBack: () -> Unit,
    onOpenModule: (ModuleItem) -> Unit
) {
    val rootTitle = when (rootKey) {
        "taj" -> "TAJ"
        "alfa" -> "ALFA"
        "growth" -> "GROWTH"
        "smart" -> "SMART"
        else -> rootKey.uppercase()
    }
    val description = when (rootKey) {
        "taj" -> "فروش، مشتریان و عملیات میدانی"
        "alfa" -> "مدیریت کسب‌وکار، سازمان‌ها و قراردادها"
        "growth" -> "اهداف، عادت‌ها، سلامت و یادگیری"
        "smart" -> "تحلیل یکپارچه، اولویت‌ها و ریسک‌ها"
        else -> "زیرماژول‌های فعال"
    }
    Column(Modifier.fillMaxSize()) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Row(Modifier.weight(1f), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                NativeDeviceProfileImage(userId, "module", rootKey, visualPhotoRefresh)
                Column(Modifier.weight(1f)) {
                    Text(rootTitle, style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
                    Text(description, style = MaterialTheme.typography.bodySmall)
                }
                TextButton(onClick = { onPickImage("module", rootKey) }) { Text("＋ تصویر") }
            }
            TextButton(onClick = onBack) { Text("بازگشت به چهار پنل") }
        }
        if (visualPhotoMessage.isNotBlank()) Text(visualPhotoMessage, style = MaterialTheme.typography.labelSmall)
        Spacer(Modifier.height(12.dp))
        LazyColumn(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            items(modules.filter { it.parent == rootKey }.sortedBy { it.sortOrder }, key = { it.key }) { module ->
                Card(
                    Modifier.fillMaxWidth().clickable { onOpenModule(module) }
                ) {
                    Row(Modifier.fillMaxWidth().padding(12.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        NativeDeviceProfileImage(userId, "submodule", module.key, visualPhotoRefresh)
                        Column(Modifier.weight(1f)) {
                            Text(module.title, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                            Text(module.key, style = MaterialTheme.typography.labelSmall)
                        }
                        TextButton(onClick = { onPickImage("submodule", module.key) }) { Text("＋ تصویر") }
                    }
                }
            }
        }
    }
}

@Composable
internal fun NativeWorkflowWorkspaceScreen(
    moduleKey: String,
    moduleTitle: String,
    workflow: JSONObject?,
    tables: Map<String, JSONArray>,
    tableErrors: Map<String, String>,
    api: ApiClient,
    organizationId: String?,
    onSaved: () -> Unit,
    onBack: () -> Unit
) {
    var selectedStage by remember(moduleKey, workflow?.optInt("workflow_version", 0)) { mutableIntStateOf(0) }
    var searchQuery by remember(moduleKey) { mutableStateOf("") }
    val workflowBody = workflow?.optJSONObject("workflow") ?: JSONObject()
    val stages = workflowBody.optJSONArray("stages") ?: JSONArray()
    val sourceTables = workflow?.optJSONArray("source_tables") ?: JSONArray()
    val policy = workflow?.optString("write_policy", "unknown") ?: "unavailable"
    val readOnly = policy == "read_only"
    val specialized = workflowBody.optJSONObject("specialized_flow") ?: JSONObject()
    val purpose = specialized.optString("purpose").takeIf { it.isNotBlank() }
    val execution = specialized.optJSONArray("execution_sequence") ?: JSONArray()
    val required = specialized.optJSONArray("required_source_tables") ?: JSONArray()
    val requiredFailures = (0 until required.length()).map { required.optString(it) }
        .filter { tableErrors.containsKey(it) || !tables.containsKey(it) }

    LazyColumn(
        modifier = Modifier.fillMaxSize(),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        item {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                Column(Modifier.weight(1f)) {
                    Text(moduleTitle, style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
                    Text(moduleKey, style = MaterialTheme.typography.labelSmall)
                }
                TextButton(onClick = onBack) { Text("بازگشت یک مرحله") }
            }
            Text(
                "Workflow نسخه ${workflow?.optInt("workflow_version", 0) ?: 0} • ${if (readOnly) "فقط خواندنی" else "ثبت نیازمند تأیید نهایی"}",
                style = MaterialTheme.typography.bodySmall
            )
            if (!purpose.isNullOrBlank()) {
                Spacer(Modifier.height(4.dp))
                Text(purpose, style = MaterialTheme.typography.bodyMedium)
            }
        }
        if (stages.length() > 0) {
            item {
                Text("مراحل گردش‌کار", fontWeight = FontWeight.SemiBold)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    items(stages.length()) { index ->
                        val stage = stages.optJSONObject(index) ?: JSONObject()
                        val label = stage.optString("label", stage.optString("id", "مرحله ${index + 1}"))
                        Card(Modifier.clickable { selectedStage = index }) {
                            Text(
                                label,
                                modifier = Modifier.padding(horizontal = 12.dp, vertical = 10.dp),
                                color = if (selectedStage == index) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurface
                            )
                        }
                    }
                }
                val current = stages.optJSONObject(selectedStage) ?: JSONObject()
                Text(
                    current.optString("label", "مرحله گردش‌کار"),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold
                )
                Text(
                    if (current.optString("interaction") == "final_confirmation")
                        "این مرحله در نسخه نهایی باید با پیش‌نمایش و تأیید صریح انجام شود."
                    else "ساختار این مرحله از رجیستری سرور دریافت شده است؛ تعاملات تخصصی آن در حال انتقال به Native است.",
                    style = MaterialTheme.typography.bodySmall
                )
            }
        }
        if ((moduleKey.startsWith("alfa.") && moduleKey != "alfa.analytics") || moduleKey.startsWith("growth.")) {
            val primaryTable = when (moduleKey) {
                "alfa.accounts" -> "alfa_accounts"
                "alfa.opportunities" -> "alfa_opportunities"
                "alfa.requirements" -> "alfa_requirements"
                "alfa.evidence" -> "alfa_evidence"
                "alfa.suppliers" -> "alfa_suppliers"
                "alfa.quotes" -> "alfa_supplier_quotes"
                "alfa.proposals" -> "alfa_proposals"
                "alfa.followups" -> "alfa_followups"
                "growth.finance" -> "growth_finance_entries"
                "growth.fitness" -> "growth_workouts"
                "growth.habits" -> "growth_habits"
                "growth.health" -> "growth_health_logs"
                "growth.learning" -> "growth_learning_missions"
                "growth.routine" -> "daily_tasks"
                else -> ""
            }
            val records = tables[primaryTable] ?: JSONArray()
            val filteredRecords = (0 until records.length()).mapNotNull { records.optJSONObject(it) }
                .filter { row ->
                    searchQuery.isBlank() || row.toString().contains(searchQuery.trim(), ignoreCase = true)
                }
            if (moduleKey == "alfa.accounts") {
                item { NativeAlfaAccountsCreateForm(records, api, organizationId, onSaved) }
            }
            item {
                Text("پرونده‌های واقعی این بخش", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                Text("${filteredRecords.size} از ${records.length()} رکورد", style = MaterialTheme.typography.bodySmall)
                OutlinedTextField(
                    value = searchQuery,
                    onValueChange = { searchQuery = it },
                    modifier = Modifier.fillMaxWidth(),
                    singleLine = true,
                    label = { Text("جست‌وجو در پرونده‌ها") }
                )
            }
            items(filteredRecords, key = { it.optString("id") }) { record ->
                NativeDomainRecordCard(moduleKey = moduleKey, record = record)
            }
        }
        if (moduleKey.startsWith("smart.")) {
            val smartTables = when (moduleKey) {
                "smart.overview" -> listOf("alfa_pipeline_summary", "alfa_priority_accounts", "cafes", "daily_missions", "growth_goals", "invoices", "visit_reports")
                "smart.priorities" -> listOf("alfa_opportunities", "alfa_priority_accounts", "customer_followups", "daily_missions", "growth_actions", "growth_goals", "operational_missions")
                "smart.risks" -> listOf("alfa_followups", "alfa_opportunities", "customer_followups", "daily_missions", "followup_notifications", "growth_habit_logs", "growth_health_logs", "notifications", "operational_missions")
                "smart.cross_analysis" -> listOf("alfa_opportunities", "cafes", "daily_missions", "growth_actions", "growth_goals", "visit_reports")
                else -> emptyList()
            }
            item {
                Text("نمای زندهٔ داده‌های فرماندهی", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                Text("این نما فقط داده‌های برگشتی از جداول منبع را خلاصه می‌کند؛ شاخص یا توصیهٔ محاسبه‌نشده نمایش داده نمی‌شود.", style = MaterialTheme.typography.bodySmall)
            }
            items(smartTables) { table ->
                val rows = tables[table] ?: JSONArray()
                val failure = tableErrors[table]
                Card(Modifier.fillMaxWidth()) {
                    Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(table, fontWeight = FontWeight.SemiBold)
                        if (failure != null) {
                            Text("خطای خواندن: $failure", color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                        } else {
                            Text("${rows.length()} رکورد واقعی", style = MaterialTheme.typography.bodySmall)
                            for (index in 0 until minOf(rows.length(), 4)) {
                                val row = rows.optJSONObject(index) ?: continue
                                val summary = listOf("account_name", "title", "cafe_name_snapshot", "stage", "status", "growth_date", "mission_date", "issue_date", "id")
                                    .firstNotNullOfOrNull { key -> row.optString(key).takeIf { it.isNotBlank() && it != "null" } }
                                if (summary != null) Text(summary, style = MaterialTheme.typography.bodySmall)
                            }
                        }
                    }
                }
            }
        }
        if (execution.length() > 0) {
            item {
                Text("توالی اجرایی تعریف‌شده", fontWeight = FontWeight.SemiBold)
                for (index in 0 until execution.length()) {
                    Text("• ${execution.optString(index)}", style = MaterialTheme.typography.bodySmall)
                }
            }
        }
        if (requiredFailures.isNotEmpty()) {
            item {
                Card {
                    Column(Modifier.padding(12.dp)) {
                        Text("منابع ضروری در دسترس نیستند", color = MaterialTheme.colorScheme.error, fontWeight = FontWeight.Bold)
                        requiredFailures.forEach { Text(it, style = MaterialTheme.typography.bodySmall) }
                        Text("عملیات ثبت تا رفع خطای منابع ضروری قفل می‌ماند.", style = MaterialTheme.typography.bodySmall)
                    }
                }
            }
        }
        if (!readOnly) {
            item {
                Card {
                    Column(Modifier.padding(12.dp)) {
                        Text("حالت امن خواندن", fontWeight = FontWeight.SemiBold)
                        Text(
                            "فرم تخصصی این گردش‌کار هنوز در حال انتقال به Native است. تا تکمیل و آزمون آن، هیچ فرم عمومی یا عملیات نوشتنی جایگزین نمی‌شود.",
                            style = MaterialTheme.typography.bodySmall
                        )
                    }
                }
            }
        }
        if (sourceTables.length() == 0) {
            item { Text("برای این پنل جدول منبع مستقیمی تعریف نشده است.", style = MaterialTheme.typography.bodySmall) }
        } else {
            items(sourceTables.length()) { index ->
                val table = sourceTables.optString(index)
                val rows = tables[table] ?: JSONArray()
                val failure = tableErrors[table]
                Card(Modifier.fillMaxWidth()) {
                    Column(Modifier.padding(12.dp)) {
                        Text(table, fontWeight = FontWeight.SemiBold)
                        if (failure != null) {
                            Text("خطای خواندن: $failure", color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                        } else {
                            Text("${rows.length()} رکورد قابل مشاهده با نشست فعلی", style = MaterialTheme.typography.bodySmall)
                            for (rowIndex in 0 until minOf(rows.length(), 8)) {
                                val row = rows.optJSONObject(rowIndex) ?: continue
                                val summary = listOf("title", "name", "account_name", "cafe_name_snapshot", "full_name", "status", "stage", "id")
                                    .firstNotNullOfOrNull { key -> row.optString(key).takeIf { it.isNotBlank() && it != "null" } }
                                    ?: "رکورد بدون عنوان"
                                Text(summary, modifier = Modifier.padding(top = 5.dp), style = MaterialTheme.typography.bodySmall)
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun NativeAlfaAccountsCreateForm(records: JSONArray, api: ApiClient, organizationId: String?, onSaved: () -> Unit) {
    val values = remember { mutableStateMapOf<String, String>() }
    val scope = rememberCoroutineScope()
    var stage by remember { mutableIntStateOf(0) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }
    val keys = listOf("account_name", "national_id", "website", "province", "city", "address", "industry", "primary_contact_name", "primary_contact_role", "primary_contact_phone", "primary_contact_email", "source_url", "source_notes", "estimated_monthly_consumption_kg", "estimated_monthly_spend", "priority_score", "next_action_at", "notes")
    val labels = listOf("نام سازمان", "شناسه ملی", "وب‌سایت", "استان", "شهر", "نشانی", "حوزه فعالیت", "نام مخاطب", "سمت مخاطب", "تلفن", "ایمیل", "منبع", "یادداشت منبع", "مصرف ماهانه (کیلوگرم)", "هزینه ماهانه", "امتیاز اولویت (۰ تا ۱۰۰)", "موعد اقدام بعدی (ISO 8601)", "یادداشت پرونده")
    val name = values["account_name"].orEmpty().trim()
    val nationalId = values["national_id"].orEmpty().trim()
    val numericValid = listOf("estimated_monthly_consumption_kg", "estimated_monthly_spend").all { key ->
        values[key].isNullOrBlank() || values[key]?.toDoubleOrNull()?.let { it >= 0 } == true
    }
    val priorityValid = values["priority_score"].isNullOrBlank() || values["priority_score"]?.toIntOrNull()?.let { it in 0..100 } == true
    val duplicate = (0 until records.length()).mapNotNull { records.optJSONObject(it) }.firstOrNull {
        (name.isNotBlank() && it.optString("account_name").equals(name, true)) ||
            (nationalId.isNotBlank() && it.optString("national_id") == nationalId) ||
            (values["website"].orEmpty().isNotBlank() && it.optString("website").equals(values["website"], true))
    }
    Card(Modifier.fillMaxWidth()) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("ایجاد پرونده سازمان", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            if (stage == 0) {
                Text("پرونده‌های موجود: " + records.length())
                TextButton(onClick = {
                    values.clear()
                    values["account_type"] = "organization"
                    values["contact_status"] = "uncontacted"
                    values["priority_score"] = "0"
                    stage = 1
                }) { Text("＋ پرونده جدید") }
            } else if (stage == 1) {
                Text("نوع حساب", fontWeight = FontWeight.SemiBold)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("organization", "contractor", "distributor", "hotel_group", "catering", "government", "private_company", "other")) { option ->
                        TextButton(onClick = { values["account_type"] = option }) {
                            Text(if (values["account_type"] == option) "✓ " + option else option)
                        }
                    }
                }
                keys.forEachIndexed { index, key ->
                    OutlinedTextField(value = values[key].orEmpty(), onValueChange = { values[key] = it }, modifier = Modifier.fillMaxWidth(), label = { Text(labels[index]) })
                }
                Text("وضعیت ارتباط", fontWeight = FontWeight.SemiBold)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(listOf("uncontacted", "identified", "contacted", "qualified", "disqualified", "active_customer")) { option ->
                        TextButton(onClick = { values["contact_status"] = option }) {
                            Text(if (values["contact_status"] == option) "✓ " + option else option)
                        }
                    }
                }
                if (duplicate != null) Text("رکورد مشابه: " + duplicate.optString("account_name"), color = MaterialTheme.colorScheme.error)
                if (organizationId.isNullOrBlank()) Text("شناسه سازمان در نشست موجود نیست.", color = MaterialTheme.colorScheme.error)
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(onClick = { stage = 0 }) { Text("انصراف") }
                    TextButton(onClick = { stage = 2 }, enabled = name.length >= 2 && duplicate == null && !organizationId.isNullOrBlank() && numericValid && priorityValid) { Text("پیش‌نمایش") }
                }
            } else {
                Text("پیش‌نمایش نهایی")
                Text("نام سازمان: " + name)
                keys.forEachIndexed { index, key -> values[key]?.takeIf { it.isNotBlank() }?.let { Text(labels[index] + ": " + it) } }
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    TextButton(onClick = { stage = 1 }, enabled = !busy) { Text("اصلاح") }
                    TextButton(onClick = {
                        busy = true
                        val payload = JSONObject().put("organization_id", organizationId).put("account_name", name)
                             .put("account_type", values["account_type"] ?: "organization")
                            .put("contact_status", values["contact_status"] ?: "uncontacted")
                            .put("priority_score", values["priority_score"]?.toIntOrNull() ?: 0)
                        keys.forEach { key ->
                            val value = values[key]?.trim().orEmpty()
                            if (value.isNotBlank()) {
                                when (key) {
                                    "estimated_monthly_consumption_kg", "estimated_monthly_spend" -> value.toDoubleOrNull()?.let { payload.put(key, it) }
                                    "priority_score" -> value.toIntOrNull()?.let { payload.put(key, it) }
                                    else -> payload.put(key, value)
                                }
                            }
                        }
                        scope.launch {
                            try {
                                val result = api.write("alfa.accounts", "alfa_accounts", "insert", payload)
                                val saved = result.optJSONObject("data") ?: result.optJSONArray("data")?.optJSONObject(0)
                                    ?: throw IllegalStateException("پاسخ ثبت فاقد رکورد است.")
                                val id = saved.optString("id")
                                if (id.isBlank()) throw IllegalStateException("شناسه پرونده دریافت نشد.")
                                val reread = api.readPage("alfa.accounts", "alfa_accounts", 5, JSONObject().put("id", id))
                                val rows = reread.optJSONArray("rows") ?: JSONArray()
                                if ((0 until rows.length()).none { rows.optJSONObject(it)?.optString("id") == id }) throw IllegalStateException("بازخوانی پرونده ثبت‌شده تأیید نشد.")
                                values.clear()
                                stage = 0
                                onSaved()
                            } catch (e: Exception) { error = e.message ?: "ثبت ناموفق بود." }
                            finally { busy = false }
                        }
                    }, enabled = !busy && duplicate == null && !organizationId.isNullOrBlank() && numericValid && priorityValid) { Text(if (busy) "در حال ثبت…" else "تأیید نهایی و ثبت") }
                }
                if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
            }
        }
    }
}

@Composable
private fun NativeDomainRecordCard(moduleKey: String, record: JSONObject) {
    var expanded by remember(record.optString("id")) { mutableStateOf(false) }
    val title = when (moduleKey) {
        "alfa.accounts" -> record.optString("account_name")
        "alfa.opportunities" -> record.optString("title")
        "alfa.requirements" -> record.optString("requirement_title", record.optString("title"))
        "alfa.evidence" -> record.optString("title")
        "alfa.suppliers" -> record.optString("supplier_name", record.optString("name"))
        "alfa.quotes" -> record.optString("quote_title", record.optString("supplier_name"))
        "alfa.proposals" -> record.optString("proposal_title", record.optString("title"))
        "alfa.followups" -> record.optString("next_action", record.optString("contact_name"))
        "growth.finance" -> record.optString("description", record.optString("category"))
        "growth.fitness" -> record.optString("workout_type")
        "growth.habits" -> record.optString("name")
        "growth.health" -> record.optString("log_date")
        "growth.learning" -> record.optString("title")
        "growth.routine" -> record.optString("title")
        else -> record.optString("title")
    }.ifBlank { "پرونده بدون عنوان" }
    val fields = when (moduleKey) {
        "alfa.accounts" -> listOf("account_type", "industry", "province", "city", "contact_status", "primary_contact_name", "primary_contact_role", "primary_contact_phone", "primary_contact_email", "estimated_monthly_consumption_kg", "priority_score", "next_action_at", "notes")
        "alfa.opportunities" -> listOf("stage", "opportunity_type", "probability_percent", "estimated_invoice_value", "currency", "expected_decision_date", "evidence_quality")
        "alfa.requirements" -> listOf("requirement_type", "description", "quantity", "unit", "priority", "status", "needed_by")
        "alfa.evidence" -> listOf("evidence_type", "verification_status", "evidence_date", "observed_supplier", "observed_products", "observed_quantity", "observed_value", "currency", "evidence_summary", "source_url")
        "alfa.suppliers" -> listOf("supplier_type", "category", "country", "city", "status", "verification_status", "primary_contact_name", "primary_contact_phone", "website", "notes")
        "alfa.quotes" -> listOf("status", "currency", "total_amount", "valid_until", "delivery_days", "payment_terms", "notes")
        "alfa.proposals" -> listOf("status", "version", "currency", "total_value", "valid_until", "commercial_terms", "notes")
        "alfa.followups" -> listOf("contact_name", "contact_role", "channel", "interaction_at", "outcome", "objection", "commitment", "next_action_at")
        "growth.finance" -> listOf("entry_date", "entry_type", "category", "amount", "currency", "description")
        "growth.fitness" -> listOf("workout_date", "workout_type", "duration_minutes", "intensity", "result_text", "notes")
        "growth.habits" -> listOf("category", "target_per_week", "is_active", "starts_on", "ends_on", "notes")
        "growth.health" -> listOf("log_date", "energy_score", "sleep_hours", "water_ml", "morning_mobility_done", "exercise_done")
        "growth.learning" -> listOf("skill", "current_level", "expected_result", "starts_on", "duration_days", "deadline_on", "status")
        "growth.routine" -> listOf("task_date", "category", "description", "is_completed", "sort_order")
        else -> emptyList()
    }
    val visible = fields.mapNotNull { key ->
        val value = record.opt(key)
        if (value == null || value == JSONObject.NULL || value.toString().isBlank() || value.toString() == "null") null
        else key to value.toString()
    }
    Card(Modifier.fillMaxWidth().clickable { expanded = !expanded }) {
        Column(Modifier.fillMaxWidth().padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(title, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
            visible.take(3).forEach { (key, value) ->
                Text("$key: $value", style = MaterialTheme.typography.bodySmall)
            }
            Text(if (expanded) "بستن جزئیات" else "مشاهده جزئیات", color = MaterialTheme.colorScheme.primary, style = MaterialTheme.typography.labelMedium)
            if (expanded) {
                visible.drop(3).forEach { (key, value) ->
                    Text("$key: $value", style = MaterialTheme.typography.bodySmall)
                }
                Text("شناسه: ${record.optString("id")}", style = MaterialTheme.typography.labelSmall)
            }
        }
    }
}

