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
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import org.json.JSONArray
import org.json.JSONObject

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
    onBack: () -> Unit
) {
    var selectedStage by remember(moduleKey, workflow?.optInt("workflow_version", 0)) { mutableIntStateOf(0) }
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
