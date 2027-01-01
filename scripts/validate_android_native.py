from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
manifest = (ROOT / "app/src/main/AndroidManifest.xml").read_text(encoding="utf-8")
activity = (ROOT / "app/src/main/java/com/alfadragon/app/MainActivity.kt").read_text(encoding="utf-8")
worker = (ROOT / "app/src/main/java/com/alfadragon/app/BackgroundSyncWorker.kt").read_text(encoding="utf-8")
pdf_worker = (ROOT / "supabase/functions/taj-pdf-worker/index.ts").read_text(encoding="utf-8")
store = (ROOT / "app/src/main/java/com/alfadragon/app/SecureSessionStore.kt").read_text(encoding="utf-8")
device_state = (ROOT / "app/src/main/java/com/alfadragon/app/DeviceBackgroundState.kt").read_text(encoding="utf-8")
settings_helper = (ROOT / "app/src/main/java/com/alfadragon/app/DeviceBackgroundSettings.kt").read_text(encoding="utf-8")
api = (ROOT / "app/src/main/java/com/alfadragon/app/ApiClient.kt").read_text(encoding="utf-8")
edge = (ROOT / "supabase/functions/alfa-dragon-api/index.ts").read_text(encoding="utf-8")
device_migration = (ROOT / "supabase/migrations/20261228211830_android_native_device_consent.sql").read_text(encoding="utf-8")
gradle = (ROOT / "app/build.gradle.kts").read_text(encoding="utf-8")
workflow = (ROOT / ".github/workflows/android-native-build.yml").read_text(encoding="utf-8")
smoke = (ROOT / "app/src/androidTest/java/com/alfadragon/app/MainActivitySmokeTest.kt").read_text(encoding="utf-8")
device_test = (ROOT / "app/src/androidTest/java/com/alfadragon/app/NativeDeviceStateTest.kt").read_text(encoding="utf-8")
workflow_workspace = (ROOT / "app/src/main/java/com/alfadragon/app/NativeWorkflowWorkspace.kt").read_text(encoding="utf-8")
layout_customization = (ROOT / "app/src/main/java/com/alfadragon/app/NativeLayoutCustomization.kt").read_text(encoding="utf-8")
daily_crm = (ROOT / "app/src/main/java/com/alfadragon/app/NativeDailyCrmForm.kt").read_text(encoding="utf-8")
mission_planner = (ROOT / "app/src/main/java/com/alfadragon/app/NativeMissionPlanner.kt").read_text(encoding="utf-8")
sales_archive = (ROOT / "app/src/main/java/com/alfadragon/app/NativeSalesArchive.kt").read_text(encoding="utf-8")
crm_calendar = (ROOT / "app/src/main/java/com/alfadragon/app/NativeCrmCalendar.kt").read_text(encoding="utf-8")
historical_crm = (ROOT / "app/src/main/java/com/alfadragon/app/NativeHistoricalDailyFormDialog.kt").read_text(encoding="utf-8")

# TAJ CRM profile actions must retain customer identity when starting a new invoice;
# CRM history must load beyond the bootstrap preview and remain searchable.
assert 'onNewInvoice = { cafe ->' in activity
assert 'preselectedCafeId = pendingInvoiceCafeId' in activity
assert 'initialCafeId = preselectedCafeId' in activity
assert 'صدور فاکتور برای همین مشتری' in activity
assert 'api.readAll("taj.crm", "visit_reports", 500, JSONObject())' in activity
assert 'val filteredReports = reportList.filter' in activity
assert 'NativeCrmCalendar(' in activity
assert 'mutableStateOf("")' in sales_archive[sales_archive.index("var fromJalali"):sales_archive.index("var rangeResults")]
assert 'Dialog(onDismissRequest = { selectedCafeId = null })' not in sales_archive
assert 'nativeLayoutModifier' in sales_archive and 'sales-archive-card-' in sales_archive
assert 'فاکتور مشتری • ${jalaliFor(iso)}' in sales_archive
assert 'خروجی PDF فاکتورهای همین مشتری در این روز' in sales_archive
assert 'onRequestPdf: (fromDate: String, toDate: String) -> Unit' in crm_calendar
assert 'onRequestPdf(monthStart, monthEnd)' in crm_calendar
assert 'fun requestCrmDayPdf(fromDateIso: String, toDateIso: String)' in activity
assert 'const byDay=new Map<string,any[]>();' in pdf_worker
assert 'type === "invoice" ? data.issue_date : new Date().toISOString().slice(0, 10)' in pdf_worker
assert 'payload.module==="taj.crm"' in pdf_worker and 'const actualRows=ordered.filter' in pdf_worker and 'Array.from({length:20}' not in pdf_worker
assert 'row.cafe_name_snapshot' in pdf_worker and 'row.manager_name_snapshot' in pdf_worker
assert 'row.address_snapshot' in pdf_worker and 'row.phone_snapshot' in pdf_worker
assert 'row.needs_snapshot' in pdf_worker and 'row.report_text' in pdf_worker
assert 'مشاهده سوابق گزارشات' in (ROOT / "app/src/main/java/com/alfadragon/app/NativeCrmCalendar.kt").read_text(encoding="utf-8")
assert 'Dialog(onDismissRequest' in (ROOT / "app/src/main/java/com/alfadragon/app/NativeCrmCalendar.kt").read_text(encoding="utf-8")
calendar_source = (ROOT / "app/src/main/java/com/alfadragon/app/NativeCrmCalendar.kt").read_text(encoding="utf-8")
assert 'val currentArchiveYear = JalaliCalendar.fromGregorian(today).substringBefore("/").toInt()' in calendar_source
assert 'var selectedYear by remember { mutableStateOf(currentArchiveYear) }' in calendar_source
assert 'JalaliCalendar.toGregorian("$selectedYear/' in calendar_source
assert '${selectedYear + 1}/01/01' in calendar_source
assert 'store.nativeDraftKeys(userId, "taj-daily-form:")' in calendar_source
assert 'archiveYears.forEach' in calendar_source
assert 'TextAlign.Start' in calendar_source
assert 'Color(0xFF32BD70)' in calendar_source and 'Color(0xFFFFD84D)' in calendar_source and 'Color(0xFFE05252)' in calendar_source
assert 'disabledContainerColor = Color(0xFFE0E4E8)' in calendar_source
assert 'area.ifBlank { if (isFinal) "گزارش نهایی" else if (isDraft) "پیش‌نویس" else "" }' in calendar_source
assert '.put("p_confirm", true)' in activity
assert 'cell(row.mobile_phone_snapshot)' in pdf_worker and 'cell(row.landline_phone_snapshot)' in pdf_worker
assert 'ثبت پروفایل مشتری جدید' in activity
assert 'مشاهده لیست مشتریان' in activity
assert 'alfa_dragon_create_customer_profile' in activity
assert 'نیمه‌فعال' in activity and 'غیرفعال' in activity and 'فعال' in activity
assert 'crm-customer-status-strip' not in activity
assert 'reportJalaliMonth(report)' in activity
assert 'private fun CustomerEditDialog(' in activity
assert 'canEditCustomerProfile = accessProfile != "taj_operator"' in activity
assert 'ویرایش اطلاعات مشتری' in activity
assert 'api.write("taj.crm", "cafes", "update", payload, filters)' in activity
assert 'api.read("taj.crm", "cafes", 2, filters)' in activity
assert 'customer-profile:' in activity
assert 'monthly_consumption_kg' in activity and 'بازخوانی مشتری پس از ذخیره انجام نشد' in activity
assert 'private fun parseNativeDecimal(value: String)' in activity
assert '.replace("٫", ".")' in activity
assert 'savedMonthly.compareTo(monthlyValue) != 0' in activity
assert '(monthlyValue == null && monthly.isBlank() && savedMonthly != null)' in activity
assert 'var cooperationStatus by rememberNativeDraftText' in activity
assert '.put("cooperation_status", cooperationStatus)' in activity
assert 'updated.optString("cooperation_status") != cooperationStatus' in activity
assert 'selectedCooperationKey' in activity
assert 'Color(0xFF0B9B68)' in activity and 'Color(0xFFD59A00)' in activity and 'Color(0xFFC63848)' in activity

# A finalized daily form is organization/day scoped, never actor-filtered in the client.
assert '.put("event_type", "taj_crm_daily_form_finalized")' in daily_crm
assert '.put("actor_id", userId)' not in daily_crm
# The native form adds rows progressively with a plus control after the last row, up to 20.
assert 'if (index == rows.lastIndex && rows.size < 20)' in daily_crm
assert 'OutlinedButton(' in daily_crm and 'showRowEditor = true' in daily_crm
assert 'rows.isNotEmpty()' in daily_crm and 'پیش‌نمایش نهایی' in daily_crm
assert 'sharedTerritory: JSONObject? = null' in activity
assert 'sharedTerritoryId: String? = null' in activity
# A next-visit date must resolve to a real daily mission and stop, not a legacy customer_followups surrogate.
assert 'follow_up_at' in daily_crm
assert '.put("followup", payload.optJSONObject("followup") ?: JSONObject.NULL)' in daily_crm
assert 'expectedFollowupDetails' in daily_crm and 'missionStop.optString("notes") != expectedFollowupDetails' in daily_crm
assert 'OutlinedTextField(\n                    followupDetails' in activity
assert 'mission_id' in daily_crm and 'mission_stop_id' in daily_crm
assert '"daily_missions"' in daily_crm and '"mission_stops"' in daily_crm
assert 'taj_mission_plan_commit' in mission_planner
assert 'operational_missions' in mission_planner and 'source_record_type' in mission_planner
assert '.put("p_confirm", true)' in mission_planner
assert 'بازخوانی توقف مأموریت' in daily_crm and 'بازخوانی مأموریت' in daily_crm

assert 'android.permission.INTERNET' in manifest
assert 'android.permission.POST_NOTIFICATIONS' in manifest
assert 'android.permission.SYSTEM_ALERT_WINDOW' not in manifest
assert 'android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS' not in manifest
assert 'android:allowBackup="false"' in manifest
assert 'android:usesCleartextTraffic="false"' in manifest
assert "WebView" not in activity, "The Android client must be native Compose, not a web wrapper."

# Existing Native domain records must be editable through scoped, confirmed updates.
assert 'NativeDomainRecordCard(moduleKey = moduleKey, record = record, table = primaryTable, api = api, onSaved = onSaved)' in workflow_workspace
assert 'api.write(moduleKey, table, "update", payload, filters)' in workflow_workspace
assert 'api.readPage(moduleKey, table, 5, JSONObject().put("id", record.optString("id")))' in workflow_workspace
assert 'تأیید نهایی و ذخیرهٔ تغییرات' in workflow_workspace
assert "در حال انتقال به Native" not in workflow_workspace
assert "در نسخه نهایی باید" not in workflow_workspace
assert "هیچ داده‌ای بدون اقدام فرم" in workflow_workspace
assert 'filters.put("organization_id", it)' in workflow_workspace
assert 'مالکیت پرونده پس از ذخیره تأیید نشد' in workflow_workspace

# Native workflow navigator must expose each stage's execution contract and handoffs.
assert 'گردش‌کار اجرایی اختصاصی' in workflow_workspace
assert 'required_source_tables' in workflow_workspace
assert 'validation_rules' in workflow_workspace
assert 'handoff_rules' in workflow_workspace
assert 'منبع داده:' in workflow_workspace
assert 'امنیت:' in workflow_workspace and 'verify_after_write' in workflow_workspace
assert 'رفتن به عملیات' in workflow_workspace
assert 'rememberLazyListState' in workflow_workspace
assert 'execution.optString(index)' in workflow_workspace
assert 'nativeWorkflowStepHint' in workflow_workspace
assert 'راهنمای اجرای گام' in workflow_workspace
# TAJ's six Native submodules use the compact approved visual workflow:
# no explanatory subcolumns, with gold framed quick connections and stage controls.
assert 'internal fun NativeTajGoldAction(' in activity
assert 'NativeTajGoldAction(' in activity
assert 'NativeBlackSilverAction("تنظیم رمز"' in activity
assert 'NativeBlackSilverAction("خروج"' in activity
assert 'NativeBlackSilverAction("افزودن تصویر"' in activity
assert 'NativeBlackSilverAction("＋ تصویر"' in activity
assert 'NativeBlackSilverAction("＋ تصویر"' in workflow_workspace
assert 'NativeBlackSilverAction("＋ افزودن تصویر"' in workflow_workspace
assert 'NativeTajGoldAction("← بازگشت"' in workflow_workspace
assert 'NativeRootWorkflowNavigator(rootKey, children, onOpenModule)' not in workflow_workspace
assert 'NativeImageChoiceRow("اعمال تصویر پروفایل")' in activity
assert 'NativeImageChoiceRow("اعمال تصویر پس‌زمینه")' in activity
assert 'NativeDeviceBackgroundImage' in activity and 'NativeDeviceBackgroundImage' in workflow_workspace
assert 'nativeLayoutModifier' in activity and 'nativeLayoutModifier' in workflow_workspace
assert all('nativeLayoutModifier' in source for source in [daily_crm, mission_planner, sales_archive, crm_calendar, historical_crm])
assert 'set_owner_password' in api and 'password_updated' in api
assert 'text_outline' in activity and 'tajVisualTextColor' in activity
assert 'tajVisualFrame' in activity and 'tajVisualPink' in activity and 'tajVisualBackground' in activity
assert 'LocalNativeGlowColor provides' in activity and 'colorScheme = tajVisualScheme' in activity
assert 'defaultHeightDp' in layout_customization and 'detectDragGestures' in layout_customization
assert 'drawWithContent' in layout_customization and 'dragMode == "resize"' in layout_customization
assert 'LocalNativeLayoutEditMode.current' in activity and 'gold-button-' in activity
assert 'nativeProfileImageFile(context, userA, "customer", recordId, "background")' in device_test
assert 'relatedTargets' in activity and 'onOpenRelated(target)' in activity
assert 'LocalNativeGlowColor' in activity and '#FF168D' in activity and '#FF7417' in activity
assert 'MaterialTheme.colorScheme.surface' in activity and 'MaterialTheme.colorScheme.surfaceVariant' in activity
assert 'راهنمای اجرای گام' not in activity
assert 'عملیات:' not in activity and 'منبع داده:' not in activity

# Canonical live registry coverage: four roots plus twenty-five submodules.
CANONICAL_MODULE_KEYS = ["taj","taj.products","taj.crm","taj.sales","taj.missions","taj.reports","taj.actions","alfa","alfa.accounts","alfa.opportunities","alfa.requirements","alfa.evidence","alfa.suppliers","alfa.quotes","alfa.proposals","alfa.followups","alfa.analytics","growth","growth.health","growth.fitness","growth.routine","growth.finance","growth.learning","growth.habits","smart","smart.overview","smart.cross_analysis","smart.risks","smart.priorities"]
for module_key in CANONICAL_MODULE_KEYS:
    assert f'"{module_key}"' in activity or f'"{module_key}"' in workflow_workspace, f"Native routing is missing registry key: {module_key}"

assert 'PeriodicWorkRequestBuilder<BackgroundSyncWorker>(15, TimeUnit.MINUTES)' in worker
assert 'ExistingPeriodicWorkPolicy.UPDATE' in worker
assert 'cancelUniqueWork' in worker
assert 'areNotificationsEnabled()' in worker
assert 'DeviceBackgroundState.isBackgroundRestricted(applicationContext)' in worker
assert 'backgroundStatus = "restricted"' in worker
assert 'cancelUniqueWork(WORK_NAME)' in worker
assert 'return Result.success()' in worker
assert 'suspend fun schedule(context: Context): Boolean' in worker
assert 'getWorkInfosForUniqueWork(WORK_NAME)' in worker
assert 'putExtra("open_module", openModule)' in worker
assert 'putExtra("record_id", recordId)' in worker

assert 'fun backgroundConsent(userId: String)' in store
assert 'fun setBackgroundConsent(userId: String' in store
assert 'fun setupCompleted(userId: String)' in store
assert 'fun setSetupCompleted(userId: String' in store
assert 'fun lastModule(userId: String)' in store
assert 'fun setLastModule(userId: String' in store

assert 'notificationPermissionGranted(context)' in activity
assert 'NotificationManagerCompat.from(context).areNotificationsEnabled()' in activity
assert 'onNewIntent(intent: Intent)' in activity
assert 'val persistDeviceSetup: (String, Boolean) -> Unit' in activity
assert 'if (!setupCompleted) setupDialog = true' not in activity
assert 'تنظیمات اجرای پس‌زمینه این دستگاه' in activity
assert 'store.deviceIdentity().take(8)' in activity
assert 'DeviceBackgroundState.isBackgroundRestricted(context)' in activity
assert 'ActivityManager' in device_state and 'isBackgroundRestricted' in device_state
assert 'PowerManager' in device_state and 'isIgnoringBatteryOptimizations' in device_state
assert 'ACTION_APPLICATION_DETAILS_SETTINGS' in settings_helper
assert 'batteryOptimizationExempt' in activity
assert 'فعال‌کردن اعلان‌ها (اختیاری)' in activity
assert 'if (consent && notificationGranted)' not in activity
assert 'تنظیم همگام‌سازی این دستگاه' in activity
assert 'val permissionGranted = notificationPermissionGranted(context)' in activity
setup_flow = activity[activity.index('val persistDeviceSetup:'):activity.index('val notificationPermissionLauncher')]
assert setup_flow.index('api.registerDevice(') < setup_flow.index('BackgroundSyncWorker.schedule(context)')
assert 'if (consent && !backgroundRestricted)' in setup_flow
assert 'BackgroundSyncWorker.cancel(context)' in setup_flow
assert 'onNotificationHandled' in activity
assert 'BackgroundSyncWorker.cancel(context)' in activity
assert 'notificationModule' in activity
assert 'highlightedRecordId' in activity
assert 'device_type' in api and 'android_native' in api
assert 'background_sync_consent' in api
assert 'permission_setup_completed' in api
assert 'response.optBoolean("registered")' in api
assert 'device.optString("device_type") != "android_native"' in api
assert 'device.has("background_sync_consent")' in api
assert 'device.has("permission_setup_completed")' in api
assert 'backgroundStatus != null && device.optString("background_sync_status") != backgroundStatus' in api
assert 'consent: Boolean?' in api
assert 'if (consent != null) payload.put("background_sync_consent", consent)' in api
assert 'if (backgroundStatus != null) payload.put("background_sync_status", backgroundStatus)' in api
assert 'serverSetupCompleted' in api
resume_flow = activity[activity.index('DisposableEffect(lifecycleOwner, activeSession)'):activity.index('LaunchedEffect(session?.userId)')]
assert resume_flow.index('api.registerDevice(if (completed) consent else null') < resume_flow.index('BackgroundSyncWorker.schedule(context)')
assert 'BackgroundSyncWorker.cancel(context)' in resume_flow
assert 'bootstrap.optJSONArray("workflows")' in activity
assert 'NativeRootPanelScreen(' in activity
assert 'NativeWorkflowWorkspaceScreen(' in activity
assert 'NativeRootWorkflowNavigator(' not in workflow_workspace
assert 'مسیر اجرای ماژول' not in workflow_workspace
# Dedicated TAJ native screens must all consume the same server workflow registry.
for key in ["taj.crm","taj.products","taj.sales","taj.missions","taj.reports","taj.actions"]:
    assert f'NativeSpecializedWorkflowNavigator("{key}", workflow, store, userId, onOpenRelated)' in activity, f"Native workflow navigator missing for {key}"
assert 'handoff_rules' in workflow_workspace and 'required_source_tables' in workflow_workspace
assert 'related_modules' in activity and 'onOpenRelated(target)' in activity
assert 'workflow-stage:' in activity and 'مرحله' in activity
assert 'NativeDomainRecordCard(' in workflow_workspace
assert 'NativeWorkflowDraftResumeButton' in workflow_workspace
assert 'ادامه پیش‌نویس ذخیره‌شده' in workflow_workspace
assert 'growth.finance' in workflow_workspace
assert 'growth.fitness' in workflow_workspace
assert 'growth.habits' in workflow_workspace
assert 'growth.health' in workflow_workspace
assert 'growth.learning' in workflow_workspace
assert 'growth.routine' in workflow_workspace
assert 'moduleKey.startsWith("smart.")' in workflow_workspace
assert 'smart.overview' in workflow_workspace
assert 'smart.priorities' in workflow_workspace
assert 'smart.risks' in workflow_workspace
assert 'smart.cross_analysis' in workflow_workspace
assert 'نمای زندهٔ داده‌های فرماندهی' in workflow_workspace
assert 'alfa.accounts' in workflow_workspace
assert 'NativeAlfaAccountsCreateForm(' in workflow_workspace
assert 'api.write("alfa.accounts", "alfa_accounts", "insert", payload)' in workflow_workspace
assert 'تأیید نهایی و ثبت' in workflow_workspace
assert 'api.readPage("alfa.accounts", "alfa_accounts"' in workflow_workspace
assert 'nextActionValid' in workflow_workspace
assert 'بازخوانی پرونده و سازمان مالک آن تأیید نشد' in workflow_workspace
assert 'stageProbabilityValid' in workflow_workspace
assert 'observedQuantity' in workflow_workspace and 'observedValue' in workflow_workspace
assert 'شناسه ملی' in workflow_workspace
assert 'NativeAlfaOpportunitiesCreateForm(' in workflow_workspace
assert 'api.write("alfa.opportunities", "alfa_opportunities", "insert", payload)' in workflow_workspace
assert 'api.readPage("alfa.opportunities", "alfa_opportunities"' in workflow_workspace
assert 'NativeAlfaRequirementsCreateForm(' in workflow_workspace
assert 'api.write("alfa.requirements", "alfa_requirements", "insert", payload)' in workflow_workspace
assert 'api.readPage("alfa.requirements", "alfa_requirements"' in workflow_workspace
assert 'NativeAlfaEvidenceCreateForm(' in workflow_workspace
assert 'api.write("alfa.evidence", "alfa_evidence", "insert", payload)' in workflow_workspace
assert 'api.readPage("alfa.evidence", "alfa_evidence"' in workflow_workspace
assert 'NativeAlfaSuppliersCreateForm(' in workflow_workspace
assert 'api.write("alfa.suppliers", "alfa_suppliers", "insert", payload)' in workflow_workspace
assert 'api.readPage("alfa.suppliers", "alfa_suppliers"' in workflow_workspace
assert 'NativeAlfaQuotesCreateForm(' in workflow_workspace
assert 'api.write("alfa.quotes", "alfa_supplier_quotes", "insert", payload)' in workflow_workspace
assert 'api.readPage("alfa.quotes", "alfa_supplier_quotes"' in workflow_workspace
assert 'NativeAlfaProposalsCreateForm(' in workflow_workspace
assert 'api.write("alfa.proposals", "alfa_proposals", "insert", payload)' in workflow_workspace
assert 'api.readPage("alfa.proposals", "alfa_proposals"' in workflow_workspace
assert 'NativeAlfaFollowupsCreateForm(' in workflow_workspace
assert 'NativeAlfaAnalyticsPanel(' in workflow_workspace
assert 'api.write("alfa.followups", "alfa_followups", "insert", payload)' in workflow_workspace
assert 'api.readPage("alfa.followups", "alfa_followups"' in workflow_workspace
assert 'NativeGrowthFinanceCreateForm(' in workflow_workspace
assert 'api.write("growth.finance", "growth_finance_entries", "insert", payload)' in workflow_workspace
assert 'NativeGrowthFitnessCreateForm(' in workflow_workspace
assert 'api.write("growth.fitness", "growth_workouts", "insert", payload)' in workflow_workspace
assert 'NativeGrowthHabitsCreateForm(' in workflow_workspace
assert 'api.write("growth.habits", "growth_habits", "insert", payload)' in workflow_workspace
assert 'NativeGrowthHabitLogCreateForm(' in workflow_workspace
assert 'api.write("growth.habits", "growth_habit_logs", "insert", payload)' in workflow_workspace
assert 'NativeGrowthHealthCreateForm(' in workflow_workspace
assert 'api.write("growth.health", "growth_health_logs", "insert", payload)' in workflow_workspace
assert 'checkinsValid' in workflow_workspace
assert 'وضعیت تحرک صبحگاهی و تمرین را صریحاً' in workflow_workspace
assert 'stepTitles.zip(stepCriteria).all { it.first.length in 2..240 && it.second.length in 3..2000 }' in workflow_workspace
assert 'NativeGrowthRoutineCreateForm(' in workflow_workspace
assert 'api.write("growth.routine", "daily_tasks", "insert", payload)' in workflow_workspace
assert 'NativeGrowthRoutineTaskActions(' in workflow_workspace
assert 'api.write(' in workflow_workspace and '"daily_tasks"' in workflow_workspace and '"update"' in workflow_workspace
assert 'بازخوانی وضعیت انجام وظیفه تأیید نشد' in workflow_workspace
assert 'NativeGrowthLearningCreateForm(' in workflow_workspace
assert 'growth_learning_create_mission' in workflow_workspace
assert 'api.readPage("growth.learning", "growth_learning_mission_steps"' in workflow_workspace
assert 'NativeGrowthLearningStepActions(' in workflow_workspace
assert 'growth_learning_step_action' in workflow_workspace
assert 'NativeGrowthLearningSessionCreateForm(' in workflow_workspace
assert 'api.write("growth.learning", "growth_learning_sessions", "insert", payload)' in workflow_workspace
assert 'NativeGrowthGoalCreateForm(' in workflow_workspace
assert 'api.write(if (area == "finance") "growth.finance" else "growth.fitness", "growth_goals", "insert", payload)' in workflow_workspace
assert 'NativeGrowthRoutineDayCreateForm(' in workflow_workspace
assert 'api.write("growth.routine", "growth_days", "insert", payload)' in workflow_workspace
assert 'NativeGrowthRoutineActionCreateForm(' in workflow_workspace
assert 'api.write("growth.routine", "growth_actions", "insert", payload)' in workflow_workspace
assert 'NativeGrowthRoutineActionCompletion(' in workflow_workspace
assert 'api.write("growth.routine", "growth_actions", "update", payload' in workflow_workspace
assert 'بازخوانی تکمیل اقدام تأیید نشد' in workflow_workspace
assert '@Composable\nprivate fun NativeGrowthRoutineTaskActions(' in workflow_workspace
assert 'NativeGrowthGoalCreateForm(' in workflow_workspace
assert 'api.write(if (area == "finance") "growth.finance" else "growth.fitness", "growth_goals", "insert", payload)' in workflow_workspace
assert '@Composable\nprivate fun NativeGrowthRoutineTaskActions(' in workflow_workspace
assert 'NativeGrowthRoutineDayCreateForm(' in workflow_workspace
assert 'api.write("growth.routine", "growth_days", "insert", payload)' in workflow_workspace
assert 'NativeGrowthRoutineActionCreateForm(' in workflow_workspace
assert 'api.write("growth.routine", "growth_actions", "insert", payload)' in workflow_workspace
assert 'step_action", selectedAction' in workflow_workspace
assert '"submitted" -> "review"' in workflow_workspace
assert 'selectedAction = "accept"' in workflow_workspace
assert 'selectedAction == "reject"' in workflow_workspace
assert 'rejection_reason' in workflow_workspace
assert 'private fun nativeJalaliDateOrNull' in workflow_workspace
assert 'ZoneId.of("Asia/Tehran")' in workflow_workspace
assert 'nativeTodayJalali()' in workflow_workspace
assert 'nativeDisplayWorkflowValue' in workflow_workspace
assert 'nativeJalaliDateTimeToInstantOrNull' in workflow_workspace
assert 'HH:mm، تهران' in workflow_workspace
assert 'ISO 8601' not in workflow_workspace
assert 'operationalContract.optString("entry_table").isNotBlank()' in workflow_workspace
assert 'writeTables.length() > 0' in workflow_workspace
assert 'operationalMode in setOf("read_only", "disabled", "none")' in workflow_workspace
assert 'operationalWritePolicy in setOf("read_only", "disabled", "none")' in workflow_workspace
assert 'workflow == null || policy != "confirm"' in workflow_workspace
assert 'operationalContract.length() == 0' in workflow_workspace
assert '&& !readOnly && requiredFailures.isEmpty()' in workflow_workspace
assert 'if (moduleKey == "alfa.analytics")' in workflow_workspace
assert 'ثبت نوشتنی در این پنل قفل است' in workflow_workspace
assert 'hasNativeWriteFlow' in workflow_workspace
assert '"growth.learning", "growth.routine"' in workflow_workspace
assert 'YYYY-MM-DD' not in workflow_workspace
assert workflow_workspace.count('if (moduleKey == "alfa.followups" && !readOnly && requiredFailures.isEmpty())') == 1
assert 'product_or_service' in workflow_workspace
assert 'quote_valid_until' in workflow_workspace
assert 'growth_habit_logs' in workflow_workspace
assert 'منبع اعداد / مبنای برآورد' in workflow_workspace
assert 'NativeAlfaSuppliersCreateForm(' in workflow_workspace
assert 'api.write("alfa.suppliers", "alfa_suppliers", "insert", payload)' in workflow_workspace
assert 'api.readPage("alfa.suppliers", "alfa_suppliers"' in workflow_workspace
assert '"roaster"' in workflow_workspace and '"importer"' in workflow_workspace
assert '"approved"' in workflow_workspace and '"blocked"' in workflow_workspace
assert 'جست‌وجو در پرونده‌ها' in workflow_workspace
assert 'قرارداد نوشتن سرور تأیید نشده، فرم تخصصی آماده نیست یا منبع ضروری در دسترس نیست' in workflow_workspace
assert 'currentModule.contains(".")' in activity
assert 'Intent.ACTION_VIEW' not in activity
assert 'NativeHeaderSquare("bell", Color(0xFFFFD166))' in activity
assert 'NativeHeaderSquare("reticle", Color(0xFFFF3030))' in activity
assert 'مرکز مأموریت‌ها' in activity
assert 'missionIsDue(mission.optString("deadline_at"))' in activity
assert 'mission_hub_record_outcome' in activity
assert 'taj_crm_record_followup_outcome' in activity
assert 'followup_notifications' in activity
assert 'followup-outcome:' in activity
assert 'complete_failure' in activity
assert 'گزارش دقیق مأموریت' in activity
assert 'گزارش‌های ثبت‌شده مأموریت‌ها' in activity
assert 'operation_events' in activity
assert 'customer_contacts' in activity
assert 'area' in activity and 'محدوده: ' in activity
assert 'NativeDialogTitle("گزارش دقیق مأموریت", onClose' in activity
assert 'CreateDocument("application/pdf")' in activity
assert 'buildTajReportPdf' in activity
assert 'PdfDocument' in activity
assert 'optJSONArray("source_tables")' in workflow_workspace
assert 'final_confirmation' in workflow_workspace
assert 'قرارداد نوشتن سرور تأیید نشده، فرم تخصصی آماده نیست یا منبع ضروری در دسترس نیست' in workflow_workspace
assert 'background_sync_consent' in edge
assert 'permission_setup_completed' in edge
assert 'android_native' in edge
assert 'background_sync_consent_at' in device_migration
assert 'background_execution_allowed' in device_migration
assert 'background_restricted' in device_migration
assert 'battery_optimization_exempt' in device_migration
assert 'background_execution_allowed' in edge
assert 'background_restricted' in edge
assert 'battery_optimization_exempt' in edge
assert 'background_execution_allowed' in api
assert 'background_restricted' in api
assert 'battery_optimization_exempt' in api
assert 'permission_setup_completed_at' in device_migration

# The Native TAJ CRM must preserve the approved one-form-per-Tehran-day,
# up-to-20-row workflow with local draft recovery and atomic server commit.
assert 'val rows = remember { mutableStateListOf<JSONObject>() }' in daily_crm
assert 'formKey = "taj-daily-form:$todayIso"' in daily_crm
assert 'store.nativeDraft(userId, formKey)' in daily_crm
assert 'store.setNativeDraft(userId, formKey, payload.toString())' in daily_crm
assert 'rows.size < 20' in daily_crm
assert 'تعداد ردیف‌ها: ${rows.size}/20' in daily_crm
assert 'taj_crm_daily_form_finalized' in daily_crm
assert 'payload.optString("report_date") == todayIso' in daily_crm
assert 'crm_daily_form_commit' in daily_crm
assert 'confirm_final_write", true' in daily_crm
assert 'data.optInt("row_count") != rows.size' in daily_crm
assert 'api.read("taj.crm", "visit_reports"' in daily_crm
assert 'store.clearNativeDraft(userId, formKey)' in daily_crm
assert 'if (finalized || formKey.isBlank() || userId.isBlank() || todayIso.isBlank()) return' in daily_crm
assert 'Lifecycle.Event.ON_STOP' in daily_crm
assert 'LocalLifecycleOwner.current' in daily_crm
assert 'north_boundary", "south_boundary", "east_boundary", "west_boundary").forEach { boundary' not in daily_crm
assert '.put("north_boundary", "")' in daily_crm and '.put("west_boundary", "")' in daily_crm
assert 'else if (territoryId == null)' in daily_crm
assert 'territoryId = payload.opt("territory_id")?.toString()?.takeIf' in daily_crm
assert 'شناسه فرم:' not in daily_crm
assert 'NativeSalesArchive(' in activity
assert 'relatedReportRows' not in activity
assert 'گزارش‌های ویزیت مرتبط' not in activity
assert 'آخرین گزارش‌های ویزیت' not in activity
missions_start = activity.find('"taj.missions" -> listOf(')
assert missions_start >= 0
missions_end = activity.find(')', missions_start)
assert 'visit_reports' not in activity[missions_start:missions_end]
assert 'request_taj_sales_report_pdf' in activity
assert 'invoice_items' in sales_archive
assert 'مشاهده سوابق فاکتورها' in sales_archive
assert 'مشاهده گزارش فروش' in sales_archive
assert 'خروجی PDF فروش همین روز' in sales_archive
assert 'خروجی PDF فروش ماه' in sales_archive
assert 'خروجی PDF فاکتورهای همین مشتری در این روز' in sales_archive
assert 'archiveYear' in sales_archive and 'dayCount(month)' in sales_archive
assert 'ZoneId.of("Asia/Tehran")' in sales_archive
assert 'Dialog(onDismissRequest' in crm_calendar
assert 'event.optString("entity_table") != "taj_crm_daily_forms"' in crm_calendar
assert 'taj_crm_manager_daily_form_commit' in historical_crm
assert 'NativeHistoricalDailyFormDialog(' in crm_calendar
assert "onRequestPdf(iso, iso)" in crm_calendar
assert 'Text("PDF", fontWeight = FontWeight.Black)' in crm_calendar
assert 'onRequestPdf = { fromDate, toDate -> requestCrmDayPdf(fromDate, toDate) }' in activity
assert 'request_taj_crm_report_pdf' in activity
assert 'canManage' in crm_calendar
assert 'taj_crm_manager_daily_form_commit' in historical_crm
assert '۲۰ ردیف' in historical_crm
assert 'p_confirm", true' in historical_crm
assert 'store.clearNativeDraft(userId, "taj-daily-form:$iso")' in crm_calendar

assert 'testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"' in gradle
assert 'ANDROID_KEYSTORE_BASE64' in workflow
assert 'assembleRelease' in workflow
assert '@RunWith(AndroidJUnit4::class)' in smoke
assert 'freshInstallShowsNativeLoginScreen' in smoke
assert 'deviceIdentityIsStableAndBackgroundWorkerCanBeScheduledAndCancelled' in device_test
assert 'runBlocking' in device_test
assert 'BackgroundSyncWorker.schedule(context)' in device_test
assert 'getWorkInfosForUniqueWork' in device_test
assert 'deviceIdentity()' in device_test

# Native TAJ mission planning must create a real daily route and real customer stops,
# persist resumable progress, use server time, and verify source rows plus central sync.
mission_planner = (ROOT / "app/src/main/java/com/alfadragon/app/NativeMissionPlanner.kt").read_text(encoding="utf-8")
assert "NativeMissionPlanDialog(" in activity
assert 'api.function(JSONObject().put("action", "server_time")' in mission_planner
assert 'api.rpc(' in mission_planner
assert '"taj_mission_plan_commit"' in mission_planner
assert '.put("p_confirm", true)' in mission_planner
assert 'api.write("taj.missions", "daily_missions", "insert"' not in mission_planner
assert 'api.write("taj.missions", "mission_stops", "insert"' not in mission_planner
assert 'api.readAll("taj.missions", "mission_stops"' in mission_planner
assert 'api.read("taj.missions", "operational_missions"' in mission_planner
assert 'store.setNativeDraft(userId, formKey, draftJson())' in mission_planner
assert 'store.setNativeDraft(userId, "$formKey:_touched", "true")' in mission_planner
assert 'store.clearNativeDrafts(userId, "$formKey:")' in mission_planner
assert "تأیید نهایی و ثبت مأموریت" in mission_planner
assert "stops.size > 20" in mission_planner
assert "stop_number" in mission_planner and "mission_id" in mission_planner
assert 'territories = data["territories"] ?: JSONArray()' in activity
assert '"territories"' in activity[missions_start:missions_end]
assert "OffsetDateTime.parse" in mission_planner
assert "Lifecycle.Event.ON_STOP" in mission_planner
assert "LocalLifecycleOwner.current" in mission_planner

print("Native Android validation passed: permissions, per-device consent, WorkManager, deep links, signing, TAJ mission planning and emulator smoke test.")


# Native TAJ visual identity must be independent from the web shell and persist on-device.
assert 'alfa_dragon_taj_visual_v1' in activity
assert 'tajVisualPrefs.getString("background", "#FF7417")' in activity
assert 'tajVisualPrefs.getString("silver", "#777F89")' in activity
assert 'tajVisualPrefs.getString("pink", "#FF168D")' in activity
assert 'tajVisualPrefs.getString("font", "condensed")' in activity
assert 'tajVisualPrefs.getString("outline", "thick")' in activity
assert 'tajVisualPrefs.getString("glow", "high")' in activity
assert 'tajVisualPrefs.getString("mark", "dragon")' in activity
assert 'persistTajVisualSettings()' in activity
assert 'showTajVisualSettings' in activity
assert 'tajVisualScheme' in activity
assert 'Brush.verticalGradient(listOf(Color.White' in activity
assert 'tajVisualPink' in activity and 'tajVisualSilver' in activity
